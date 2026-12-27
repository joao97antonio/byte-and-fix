extends SceneTree
## Teste automatizado headless do ciclo completo de jogo.

var falhas: Array = []
var GameManager: Node
var DataDB: Node
var InventoryManager: Node
var EconomyManager: Node
var ProgressionManager: Node
var CustomerManager: Node
var DiagnosticSystem: Node
var RepairSystem: Node
var UIManager: Node

func _initialize() -> void:
	GameManager = root.get_node("GameManager")
	DataDB = root.get_node("DataDB")
	InventoryManager = root.get_node("InventoryManager")
	EconomyManager = root.get_node("EconomyManager")
	ProgressionManager = root.get_node("ProgressionManager")
	CustomerManager = root.get_node("CustomerManager")
	DiagnosticSystem = root.get_node("DiagnosticSystem")
	RepairSystem = root.get_node("RepairSystem")
	UIManager = root.get_node("UIManager")
	call_deferred("_rodar")

func _assert(cond: bool, msg: String) -> void:
	if not cond:
		falhas.append(msg)
		print("FALHA: ", msg)

func _rodar() -> void:
	print("=== INICIANDO TESTES BYTE & FIX ===")
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	_assert(UIManager.current_screen != null, "Tela inicial não carregou")
	_assert(DataDB.cases.size() == 30, "A coleção de 30 casos existentes mudou")
	_assert(DataDB.tools.size() == 13, "A coleção de ferramentas existentes mudou")
	_assert(DataDB.faults.size() >= 11, "Falhas insuficientes")
	_assert(GameManager.phase == GameManager.PHASE_MENU, "Fase inicial deveria ser MENU")

	GameManager.novo_jogo()
	await process_frame
	_assert(GameManager.phase == GameManager.PHASE_WORKSHOP, "novo_jogo não entrou na oficina")
	_assert(GameManager.state["money"] == 120.0, "Saldo inicial incorreto")
	_assert(InventoryManager.tools_owned().size() == 4, "Ferramentas iniciais incorretas")
	_assert(GameManager.subphase == GameManager.SUB_BALCAO, "Primeiro cliente não chegou ao balcão")

	var clientes: int = int(GameManager.customers_today)
	var total_diag := 0
	var total_repairs := 0
	for i in range(clientes):
		var caso: Dictionary = GameManager.current_case
		_assert(not caso.is_empty(), "Caso %d vazio" % i)
		var falha_id := String(caso["falha"])
		_assert(DataDB.faults.has(falha_id), "Falha inexistente no caso: " + falha_id)
		assert_sintoma_nao_revela(falha_id, String(caso["sintoma"]))

		var pergunta: String = String(GameManager.fazer_pergunta())
		_assert(pergunta != "", "Pergunta não retornou informação extra")
		GameManager.levar_a_bancada()
		_assert(GameManager.subphase == GameManager.SUB_BANCADA, "Não foi para a bancada")

		# Teste de POST e abertura do gabinete
		var r_post: Dictionary = DiagnosticSystem.aplicar("power_on", "psu")
		_assert(bool(r_post["ok"]), "Teste POST falhou: " + String(r_post["msg"]))
		if bool(r_post["ok"]):
			var evidencia: Dictionary = r_post["entradas"][0]
			_assert(String(evidencia.get("ferramenta_id", "")) == "power_on", "Evidência não identifica ferramenta")
			_assert(String(evidencia.get("atendimento_id", "")) != "", "Evidência não identifica atendimento")
			_assert(int(evidencia.get("ordem", 0)) == 1, "Ordem da evidência incorreta")
			_assert(String(evidencia.get("texto", "")) != falha_id, "Teste revelou o ID da falha")
		var r_open: Dictionary = DiagnosticSystem.aplicar("screwdriver", "mobo")
		_assert(bool(r_open["ok"]) and DiagnosticSystem.aberto, "Gabinete não abriu")
		if i == 0:
			var alternativa := "ram_defect" if falha_id != "ram_defect" else "psu_failure"
			DiagnosticSystem.definir_hipotese(alternativa)
			DiagnosticSystem.definir_hipotese(falha_id)
			_assert(DiagnosticSystem.hipotese == falha_id, "Hipótese não pôde ser alterada")
			DiagnosticSystem.definir_hipotese(alternativa)
		total_diag += 2

		# Ferramenta específica da falha (compra se necessário e reputação permitir)
		var tools_da_falha: Array = DataDB.faults[falha_id]["pistas"].keys()
		for tid in tools_da_falha:
			if tid in ["power_on", "screwdriver", "inspection", "flashlight"]:
				continue
			if not InventoryManager.has_tool(String(tid)):
				if float(DataDB.tools[tid]["reputacao_min"]) > ProgressionManager.reputacao():
					continue
				GameManager.state["money"] = maxf(GameManager.state["money"], 1500.0)
				var compra: Dictionary = InventoryManager.buy_tool(String(tid))
				_assert(bool(compra["ok"]), "Falha ao comprar ferramenta " + tid)
				if not bool(compra["ok"]):
					continue
			var alvo := String(DataDB.tools[tid]["alvo"])
			if alvo == "qualquer":
				alvo = "mobo"
			var res: Dictionary = DiagnosticSystem.aplicar(String(tid), alvo)
			_assert(bool(res["ok"]), "Falha ao aplicar %s em %s: %s" % [tid, alvo, String(res["msg"])])
			total_diag += 1
			break

		# Reparo correto: garante peça em estoque
		var corr := String(DataDB.faults[falha_id]["reparos"][0])
		var rep_data: Dictionary = DataDB.repairs[corr]
		var peca := String(rep_data.get("peca", ""))
		var qual := "standard" if bool(rep_data.get("peca_obrigatoria", false)) else ""
		if peca != "" and InventoryManager.part_total(peca) == 0:
			GameManager.state["money"] = maxf(GameManager.state["money"], 1500.0)
			var compra_p: Dictionary = InventoryManager.buy_part(peca, qual, 1)
			_assert(bool(compra_p["ok"]), "Falha ao comprar peça " + peca)
		if peca != "" and InventoryManager.part_total(peca) == 0:
			qual = ""
		var r_rep: Dictionary = RepairSystem.executar(corr, qual, false)
		_assert(bool(r_rep["ok"]) and bool(r_rep["correto"]), "Reparo correto falhou: %s (%s)" % [String(r_rep["msg"]), corr])
		total_repairs += 1
		var ref: float = float(EconomyManager.valor_referencia(caso, corr, qual, false))
		var justo: float = minf(ref, float(EconomyManager.orcamento_cliente(caso)))
		GameManager.definir_resultado_e_avancar(justo, true, corr, qual, false)
		_assert(GameManager.last_result["satisfeito"] == true, "Cliente deveria ficar satisfeito com preço justo")
		_assert(GameManager.phase == GameManager.PHASE_WORKSHOP, "Saiu da oficina inesperadamente")
		GameManager.proximo_cliente()

	_assert(GameManager.phase == GameManager.PHASE_REPORT, "Após todos os clientes deveria ir ao relatório")
	_assert(GameManager.last_report["servicos_ok"] == clientes, "Nem todos os serviços foram contabilizados como corretos")
	_assert(GameManager.tem_save(), "Save não foi criado")
	print("Dia 1 concluído: diagnósticos=%d reparos=%s saldo=%.0f reputação=%.1f" % [
		total_diag, str(total_repairs), EconomyManager.saldo(), ProgressionManager.reputacao()
	])

	# Testa telas e navegação
	for sc in ["MainMenu", "Workshop", "Shop", "Inventory", "Report", "GameOver"]:
		var packed: PackedScene = load("res://scenes/%s.tscn" % sc)
		_assert(packed != null, "Cena ausente: " + sc)
		var inst := packed.instantiate()
		root.add_child(inst)
		await process_frame
		await process_frame
		inst.queue_free()
		await process_frame
		print("Tela OK: ", sc)

	# Testa economia: compra de melhoria, peças, avaliação de erro e abuso de preço
	GameManager.state["money"] = 2000.0
	GameManager.state["reputation"] = 50.0
	var up: Dictionary = InventoryManager.buy_upgrade("bancada")
	_assert(bool(up["ok"]), "Não comprou melhoria bancada")
	_assert(ProgressionManager.minutos_por_dia() == 570, "Bancada não aumentou minutos")
	var p: Dictionary = InventoryManager.buy_part("psu", "premium", 2)
	_assert(bool(p["ok"]) and InventoryManager.part_stock("psu", "premium") == 2, "Estoque de peças inconsistente")

	var caso_test: Dictionary = DataDB.cases[0]
	var aval_abuso: Dictionary = ProgressionManager.avaliar_atendimento(caso_test, "replace_psu", "premium", 9999.0, true, 1, false)
	_assert(aval_abuso["reputacao"] < 0 and aval_abuso["reclamacao"], "Cobrança abusiva não gerou reclamação")
	var aval_erro: Dictionary = ProgressionManager.avaliar_atendimento(caso_test, "replace_psu", "standard", 100.0, false, 1, false)
	_assert(aval_erro["reputacao"] < 0 and not aval_erro["satisfeito"], "Reparo errado não penalizou")
	var aval_ok: Dictionary = ProgressionManager.avaliar_atendimento(caso_test, "replace_psu", "standard", 100.0, true, 1, false)
	_assert(aval_ok["satisfeito"] and aval_ok["reputacao"] > 0, "Atendimento correto não recompensou")
	# Resultado de alvo inválido registra uma evidência observada sem expor o defeito.
	GameManager.state["tools"].append("multimeter")
	GameManager.minutes_left = 100
	DiagnosticSystem.iniciar_caso(DataDB.cases[0])
	DiagnosticSystem.aberto = true
	var leitura_invalida: Dictionary = DiagnosticSystem.aplicar("multimeter", "storage")
	_assert(bool(leitura_invalida["ok"]), "Teste em alvo inválido não foi registrado")
	if bool(leitura_invalida["ok"]):
		var evidencia_invalida: Dictionary = leitura_invalida["entradas"][0]
		_assert(String(evidencia_invalida["texto"]).begins_with("Sem leitura anormal"), "Alvo inválido não recebeu resultado neutro")
		_assert(String(evidencia_invalida["atendimento_id"]) != "", "Evidência de alvo inválido perdeu o atendimento")

	# Testa continuar jogo e encerramento por falência
	GameManager.continuar_jogo()
	_assert(GameManager.phase == GameManager.PHASE_WORKSHOP, "continuar_jogo falhou")
	GameManager.state["money"] = -150.0
	GameManager.encerrar_dia()
	_assert(GameManager.phase == GameManager.PHASE_GAME_OVER and GameManager.game_over_reason == "falencia", "Falência não detectada")

	if falhas.is_empty():
		print("=== TODOS OS TESTES PASSARAM ===")
	else:
		print("=== %d FALHA(S) ===" % falhas.size())
		for f in falhas:
			print(" - ", f)
	quit(0 if falhas.is_empty() else 1)

func assert_sintoma_nao_revela(falha_id: String, sintoma: String) -> void:
	var nome := String(DataDB.faults[falha_id]["nome"]).to_lower()
	var s := sintoma.to_lower()
	# Verifica se o texto do sintoma não contém o nome completo da falha
	_assert(not s.contains(nome), "Sintoma revela diretamente a falha '%s': %s" % [falha_id, sintoma])
