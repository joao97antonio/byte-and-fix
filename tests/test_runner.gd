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
	_assert(DataDB.cases.size() >= 80, "A coleção deve conter ao menos 80 casos")
	var ids_casos: Dictionary = {}
	for caso_validacao: Dictionary in DataDB.cases:
		var cid := String(caso_validacao.get("id", ""))
		_assert(cid != "" and not ids_casos.has(cid), "ID de caso ausente ou repetido: " + cid)
		ids_casos[cid] = true
		_assert(int(caso_validacao.get("dificuldade", 0)) >= 1 and int(caso_validacao.get("dificuldade", 0)) <= 3, "Dificuldade inválida em " + cid)
		_assert(DataDB.faults.has(caso_validacao.get("falha", "")), "Falha inválida em " + cid)
		_assert(DataDB.customers.has(caso_validacao.get("cliente", "")), "Cliente inválido em " + cid)
		_assert(caso_validacao.get("maquina", {}) is Dictionary and String(caso_validacao.get("sintoma", "")) != "" and String(caso_validacao.get("info_extra", "")) != "", "Caso incompleto: " + cid)
	_assert(DataDB.tools.size() == 13, "A coleção de ferramentas existentes mudou")
	_assert(DataDB.faults.size() == 20, "O catálogo deve conter 20 tipos de falha")
	_assert(DataDB.parts.has("cmos_battery"), "Bateria CMOS não está disponível na loja")
	_assert(DataDB.repairs.has("replace_cmos_battery"), "Reparo de bateria CMOS ausente")
	_assert(DataDB.repairs.has("run_antivirus"), "Reparo de antivírus ausente")
	_assert(DataDB.faults["cmos_battery_failure"]["reparos"].has("replace_cmos_battery"), "Falha CMOS não aceita troca da bateria")
	_assert(DataDB.faults["malware_infection"]["reparos"].has("run_antivirus"), "Malware não aceita antivírus offline")
	_assert(GameManager.phase == GameManager.PHASE_MENU, "Fase inicial deveria ser MENU")

	GameManager.novo_jogo()
	await process_frame
	_assert(GameManager.phase == GameManager.PHASE_WORKSHOP, "novo_jogo não entrou na oficina")
	_assert(GameManager.state["money"] == 120.0, "Saldo inicial incorreto")
	_assert(InventoryManager.tools_owned().size() == 4, "Ferramentas iniciais incorretas")
	_assert(GameManager.subphase == GameManager.SUB_BALCAO, "Primeiro cliente não chegou ao balcão")
	var compra_no_expediente: Dictionary = InventoryManager.buy_tool("post_speaker")
	_assert(not bool(compra_no_expediente["ok"]), "Compra fora da tela da loja foi aceita")
	GameManager.ir_para(GameManager.PHASE_SHOP)
	_assert(GameManager.phase == GameManager.PHASE_SHOP, "Não foi possível abrir a loja durante o expediente")
	var compra_na_loja: Dictionary = InventoryManager.buy_tool("post_speaker")
	_assert(bool(compra_na_loja["ok"]) and InventoryManager.has_tool("post_speaker"), "Compra na loja durante o expediente falhou")
	GameManager.voltar_da_loja()
	_assert(GameManager.phase == GameManager.PHASE_WORKSHOP, "Retorno da loja não voltou ao expediente")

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
				# Disponibiliza ferramenta no inventário de simulação sem comprar durante o expediente.
				GameManager.state["tools"].append(String(tid))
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
			var chave_peca := peca + ":" + qual
			var estoque_test: Dictionary = GameManager.state["parts"]
			estoque_test[chave_peca] = 1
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
	GameManager.ir_para(GameManager.PHASE_WORKSHOP)
	_assert(GameManager.phase == GameManager.PHASE_REPORT, "Foi possível ignorar a preparação e abrir o expediente")
	print("Dia 1 concluído: diagnósticos=%d reparos=%s saldo=%.0f reputação=%.1f" % [
		total_diag, str(total_repairs), EconomyManager.saldo(), ProgressionManager.reputacao()
	])

	# Testa telas e navegação
	for sc in ["MainMenu", "Workshop", "Shop", "Inventory", "Finance", "Report", "GameOver"]:
		var packed: PackedScene = load("res://scenes/%s.tscn" % sc)
		_assert(packed != null, "Cena ausente: " + sc)
		var inst := packed.instantiate()
		root.add_child(inst)
		await process_frame
		await process_frame
		inst.queue_free()
		await process_frame
		print("Tela OK: ", sc)

	GameManager.ir_para(GameManager.PHASE_PREP)
	# A preparação permite compras, cobra saldo e salva equipamentos adquiridos.
	_assert(GameManager.phase == GameManager.PHASE_PREP, "Fim do expediente deve abrir preparação")
	GameManager.state["money"] = 2000.0
	GameManager.state["reputation"] = 50.0
	GameManager.state["tools"].erase("post_speaker")
	var up: Dictionary = InventoryManager.buy_upgrade("bancada")
	_assert(bool(up["ok"]), "Não comprou melhoria bancada")
	_assert(EconomyManager.saldo() < 2000.0, "Compra não deduziu o saldo")
	var compra_tool: Dictionary = InventoryManager.buy_tool("post_speaker")
	_assert(bool(compra_tool["ok"]) and InventoryManager.has_tool("post_speaker"), "Equipamento comprado não foi adicionado ao inventário")
	var p: Dictionary = InventoryManager.buy_part("psu", "premium", 2)
	_assert(bool(p["ok"]) and InventoryManager.part_stock("psu", "premium") == 2, "Estoque de peças inconsistente")
	GameManager.state["loan"] = {}
	GameManager.state["money"] = 0.0
	var loan: Dictionary = EconomyManager.solicitar_emprestimo(250.0)
	_assert(bool(loan["ok"]) and is_equal_approx(EconomyManager.saldo(), 250.0), "Empréstimo não creditou o principal")
	_assert(is_equal_approx(float(EconomyManager.emprestimo_ativo().get("total", 0)), 325.0) and is_equal_approx(float(EconomyManager.emprestimo_ativo().get("parcela", 0)), 65.0), "Juros ou parcela do empréstimo incorretos")
	var parcela: float = EconomyManager.cobrar_parcela_emprestimo()
	_assert(is_equal_approx(parcela, 65.0) and int(EconomyManager.emprestimo_ativo().get("parcelas_restantes", 0)) == 4, "Cobrança da parcela não atualizou o contrato")
	GameManager.state["loan"] = {}
	_assert(GameManager.tem_save(), "Compra não persistiu save")
	GameManager.continuar_jogo()
	_assert(GameManager.phase == GameManager.PHASE_PREP and InventoryManager.has_tool("post_speaker") and InventoryManager.has_upgrade("bancada") and InventoryManager.part_stock("psu", "premium") == 2, "Preparação, ferramentas, melhorias ou estoque não persistiram após carregar save")
	_assert(ProgressionManager.minutos_por_dia() == 570, "Bancada não aumentou minutos")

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

	# Abrir a oficina incrementa exatamente um dia e volta ao fluxo normal.
	var dia_anterior := int(GameManager.state["day"])
	GameManager.proximo_dia()
	_assert(GameManager.phase == GameManager.PHASE_WORKSHOP and int(GameManager.state["day"]) == dia_anterior + 1, "Abertura da oficina não iniciou o próximo dia")
	GameManager.state["next_day_pending"] = false
	GameManager.day_closed = false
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
