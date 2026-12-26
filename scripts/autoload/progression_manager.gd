extends Node
## Reputação, desbloqueios de dificuldade e avaliação do atendimento.

signal reputation_changed(nova: float)

const TIERS := [
	{"min": 0, "nome": "Oficina desconhecida"},
	{"min": 15, "nome": "Bancada de bairro"},
	{"min": 30, "nome": "Oficina confiável"},
	{"min": 50, "nome": "Técnico requisitado"},
	{"min": 75, "nome": "Referência da cidade"}
]

func reputacao() -> float:
	return float(GameManager.state.get("reputation", 0.0))

func tier() -> String:
	var r := reputacao()
	var nome := TIERS[0]["nome"]
	for t in TIERS:
		if r >= float(t["min"]):
			nome = String(t["nome"])
	return nome

func add_reputation(delta: float) -> void:
	var novo := clampf(reputacao() + delta, 0.0, 100.0)
	GameManager.state["reputation"] = roundf(novo * 10.0) / 10.0
	GameManager.add_day_rep_delta(delta)
	reputation_changed.emit(reputacao())

func max_difficulty() -> int:
	if reputacao() >= 30.0 or (reputacao() >= 22.0 and InventoryManager.has_upgrade("site")):
		return 3
	if reputacao() >= 8.0 or GameManager.state.get("day", 1) >= 3:
		return 2
	return 1

func clientes_por_dia() -> int:
	var dia := int(GameManager.state.get("day", 1))
	var n := 3 + mini(int(dia / 3), 2)
	if InventoryManager.has_upgrade("recepcao"):
		n += 1
	if InventoryManager.has_upgrade("site") and reputacao() >= 50.0:
		n += 1
	return mini(n, 7)

func minutos_por_dia() -> int:
	return 480 + (90 if InventoryManager.has_upgrade("bancada") else 0)

func avaliar_atendimento(
	caso: Dictionary,
	reparo_id: String,
	qualidade: String,
	valor_cobrado: float,
	correto: bool,
	tentativas: int,
	rescata_dados: bool
) -> Dictionary:
	var cliente: Dictionary = DataDB.customers.get(caso.get("cliente", ""), {})
	var falha: Dictionary = DataDB.faults.get(caso.get("falha", ""), {})
	var ref := EconomyManager.valor_referencia(caso, reparo_id, qualidade, rescata_dados)
	var orcamento := EconomyManager.orcamento_cliente(caso)
	var paciencia := float(cliente.get("paciencia", 0.7))
	var sensibilidade := float(cliente.get("sensibilidade_preco", 0.8))
	var fator_erro := 0.6 if InventoryManager.has_upgrade("tapete") else 1.0
	var fator_rep := 1.35 if InventoryManager.has_upgrade("site") else 1.0

	if not correto:
		var taxa := 0.0
		if tentativas <= 2 and paciencia >= 0.5:
			taxa = EconomyManager.TAXA_DIAGNOSTICO
		var perda := -(10.0 + (1.0 - paciencia) * 10.0) * fator_erro
		return {
			"pagamento": taxa,
			"reputacao": perda,
			"satisfeito": false,
			"reclamacao": true,
			"comentario": _frase(cliente, "insatisfeito"),
			"avaliacao": "Reparo incorreto — o defeito persistiu",
			"referencia": ref
		}

	var ratio := valor_cobrado / maxf(ref, 1.0)
	var rep_base := (5.0 + float(falha.get("dificuldade", 1)) * 1.5) * fator_rep
	if InventoryManager.has_upgrade("tapete"):
		rep_base += 2.0
	var fiabilidade := InventoryManager.part_reliability(DataDB.repairs.get(reparo_id, {}).get("peca", ""), qualidade)
	var reclamacao := false
	var pagamento := valor_cobrado
	var rep_delta := 0.0
	var avaliacao := ""
	var satisfeito := true

	if valor_cobrado > orcamento * 1.35 or ratio > 1.45:
		pagamento = roundf(minf(ref * 1.10, orcamento) / 5.0) * 5.0
		rep_delta = -(9.0 + sensibilidade * 5.0) * fator_erro
		avaliacao = "Cobrança abusiva — cliente pagou apenas parte e reclamou"
		satisfeito = false
		reclamacao = true
	elif valor_cobrado > orcamento * 1.05 or ratio > 1.25:
		pagamento = roundf(minf(valor_cobrado, orcamento) / 5.0) * 5.0
		rep_delta = -(2.0 + sensibilidade * 4.0) * fator_erro
		avaliacao = "Acima do orçamento — cliente pagou o que pôde"
		satisfeito = false
		reclamacao = ratio > 1.35 or valor_cobrado > orcamento * 1.2
	elif ratio <= 0.85:
		rep_delta = rep_base + 4.0
		avaliacao = "Preço honesto — cliente muito satisfeito"
	elif ratio <= 1.15:
		rep_delta = rep_base
		avaliacao = "Preço justo — serviço aprovado"
	else:
		rep_delta = rep_base * 0.35 - 3.0 * sensibilidade
		avaliacao = "Um pouco caro — cliente pagou, mas reclamou"
		satisfeito = rep_delta >= 0

	if fiabilidade < 0.85:
		rep_delta -= 2.0
		if fiabilidade < 0.80 and randf() < 0.15:
			rep_delta -= 4.0
			reclamacao = true
			avaliacao += " / peça econômica retornou com problema"
	elif fiabilidade >= 0.98:
		rep_delta += 2.0

	if rescata_dados and falha.get("alvo", "") == "storage":
		rep_delta += 3.0

	return {
		"pagamento": maxf(0.0, roundf(pagamento)),
		"reputacao": rep_delta,
		"satisfeito": satisfeito,
		"reclamacao": reclamacao,
		"comentario": _frase(cliente, "satisfeito" if satisfeito else "insatisfeito"),
		"avaliacao": avaliacao,
		"referencia": ref
	}

func _frase(cliente: Dictionary, chave: String) -> String:
	var linhas: Array = cliente.get(chave, [])
	if linhas.is_empty():
		return ""
	return String(linhas[randi() % linhas.size()])
