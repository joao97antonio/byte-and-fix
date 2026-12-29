extends Node
## Núcleo do jogo: estado, ciclo de expediente, salvamento e transição de telas.

signal phase_changed(phase: String)
signal subphase_changed(subphase: String)
signal time_changed(minutos: int)
signal customer_changed(caso: Dictionary)
signal day_started(dia: int)
signal day_ended(relatorio: Dictionary)
signal game_over(reason: String, titulo: String, descricao: String)

const SAVE_PATH := "user://byte_and_fix_save.json"
const SAVE_VERSION := 1

const PHASE_MENU := "MENU"
const PHASE_WORKSHOP := "WORKSHOP"
const PHASE_SHOP := "SHOP"
const PHASE_INVENTORY := "INVENTORY"
const PHASE_FINANCE := "FINANCE"
const PHASE_REPORT := "REPORT"
const PHASE_PREP := "PREP"
const PHASE_GAME_OVER := "GAME_OVER"

const SUB_NO_CUSTOMER := "SEM_CLIENTE"
const SUB_BALCAO := "BALCAO"
const SUB_BANCADA := "BANCADA"
const SUB_RESULTADO := "RESULTADO"

var state: Dictionary = {}
var phase: String = PHASE_MENU
var subphase: String = SUB_NO_CUSTOMER

var minutes_left: int = 480
var day_total_minutes: int = 480
var customers_today: int = 3
var customers_done: int = 0
var current_case: Dictionary = {}
var last_result: Dictionary = {}
var caso_resolvido: bool = false
var dia_abortado: bool = false
var day_closed: bool = false

var day_revenue: float = 0.0
var day_parts_cost: float = 0.0
var day_loan_payment: float = 0.0
var day_rep_delta: float = 0.0
var day_jobs_ok: int = 0
var day_jobs_bad: int = 0
var day_complaints: Array = []
var day_log: Array = []
var last_report: Dictionary = {}
var game_over_reason: String = ""
var game_over_titulo: String = ""
var game_over_descricao: String = ""

func _ready() -> void:
	randomize()
	state = _estado_inicial()

func _estado_inicial() -> Dictionary:
	return {
		"versao": SAVE_VERSION,
		"day": 1,
		"next_day_pending": false,
		"money": 120.0,
		"loan": {},
		"reputation": 10.0,
		"tools": [],
		"parts": {},
		"upgrades": [],
		"seen_cases": [],
		"vitoria": false,
		"stats": {"revenue": 0.0, "expenses": 0.0, "parts": 0.0, "jobs_ok": 0, "jobs_bad": 0, "complaints": 0, "customers": 0},
		"history": []
	}

func novo_jogo() -> void:
	state = _estado_inicial()
	InventoryManager.reset_initial()
	_zerar_dia()
	iniciar_dia()
	ir_para(PHASE_WORKSHOP)

func tem_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func continuar_jogo() -> void:
	if not tem_save():
		novo_jogo()
		return
	var arquivo := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if arquivo == null:
		novo_jogo()
		return
	var parsed: Variant = JSON.parse_string(arquivo.get_as_text())
	arquivo.close()
	if not (parsed is Dictionary) or int(parsed.get("versao", 0)) != SAVE_VERSION:
		novo_jogo()
		return
	state = parsed
	if not state.has("next_day_pending"):
		state["next_day_pending"] = false
	_zerar_dia()
	if bool(state.get("next_day_pending", false)):
		day_closed = true
		ir_para(PHASE_PREP)
	else:
		iniciar_dia()
		ir_para(PHASE_WORKSHOP)

func salvar() -> void:
	var arquivo := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if arquivo == null:
		push_warning("GameManager: não foi possível salvar em " + SAVE_PATH)
		return
	arquivo.store_string(JSON.stringify(state, "\t"))
	arquivo.close()

func apagar_save() -> void:
	if tem_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

func ir_para(nova_phase: String) -> void:
	if nova_phase == PHASE_PREP and (not day_closed or not bool(state.get("next_day_pending", false))):
		return
	if nova_phase == PHASE_SHOP and day_closed and bool(state.get("next_day_pending", false)):
		nova_phase = PHASE_PREP
	if nova_phase == PHASE_WORKSHOP and day_closed and bool(state.get("next_day_pending", false)):
		return
	phase = nova_phase
	phase_changed.emit(phase)

func _set_subphase(nova: String) -> void:
	subphase = nova
	subphase_changed.emit(subphase)

func _zerar_dia() -> void:
	day_revenue = 0.0
	day_parts_cost = 0.0
	day_loan_payment = 0.0
	day_rep_delta = 0.0
	day_jobs_ok = 0
	day_jobs_bad = 0
	day_complaints = []
	day_log = []
	dia_abortado = false
	day_closed = false
	last_result = {}
	current_case = {}
	caso_resolvido = false

func iniciar_dia() -> void:
	_zerar_dia()
	day_total_minutes = ProgressionManager.minutos_por_dia()
	minutes_left = day_total_minutes
	customers_today = ProgressionManager.clientes_por_dia()
	customers_done = 0
	CustomerManager.preparar_dia()
	time_changed.emit(minutes_left)
	day_started.emit(int(state["day"]))
	day_log.append("Expediente iniciado. %d cliente(s) na agenda." % customers_today)
	proximo_cliente()

func proximo_cliente() -> void:
	if dia_abortado or minutes_left <= 0 or customers_done >= customers_today:
		encerrar_dia()
		return
	var caso := CustomerManager.proximo_caso()
	if caso.is_empty():
		encerrar_dia()
		return
	current_case = caso
	caso_resolvido = false
	DiagnosticSystem.iniciar_caso(caso)
	RepairSystem.iniciar_caso()
	customer_changed.emit(caso)
	_set_subphase(SUB_BALCAO)

func levar_a_bancada() -> void:
	if subphase == SUB_BALCAO:
		_set_subphase(SUB_BANCADA)

func definir_resultado_e_avancar(valor_cobrado: float, correto: bool, reparo_id: String, qualidade: String, resgatar_dados: bool) -> void:
	var resultado := ProgressionManager.avaliar_atendimento(
		current_case,
		reparo_id,
		qualidade,
		valor_cobrado,
		correto,
		RepairSystem.tentativas_no_caso,
		resgatar_dados
	)
	var hipotese := String(DiagnosticSystem.hipotese)
	if hipotese != "":
		var hipotese_correta := hipotese == String(current_case.get("falha", ""))
		var delta_hipotese := 2.0 if hipotese_correta else -1.0
		resultado["hipotese"] = hipotese
		resultado["hipotese_correta"] = hipotese_correta
		resultado["reputacao"] = float(resultado["reputacao"]) + delta_hipotese
		resultado["avaliacao"] = String(resultado["avaliacao"]) + (" | Diagnóstico confirmado" if hipotese_correta else " | Hipótese incorreta")
	EconomyManager.receber(float(resultado["pagamento"]))
	ProgressionManager.add_reputation(float(resultado["reputacao"]))
	last_result = resultado
	var stats: Dictionary = state["stats"]
	stats["customers"] = int(stats.get("customers", 0)) + 1
	if correto:
		day_jobs_ok += 1
		stats["jobs_ok"] = int(stats.get("jobs_ok", 0)) + 1
	else:
		day_jobs_bad += 1
		stats["jobs_bad"] = int(stats.get("jobs_bad", 0)) + 1
	if bool(resultado["reclamacao"]):
		day_complaints.append("%s: %s" % [String(current_case.get("nome_cliente", "Cliente")), String(resultado["avaliacao"])])
		stats["complaints"] = int(stats.get("complaints", 0)) + 1
	day_log.append("%s — %s | Cobrado R$ %.0f | Rep %+.1f" % [
		String(current_case.get("nome_cliente", "Cliente")),
		String(resultado["avaliacao"]),
		valor_cobrado,
		float(resultado["reputacao"])
	])
	customers_done += 1
	_set_subphase(SUB_RESULTADO)

func fazer_pergunta() -> String:
	if subphase != SUB_BALCAO or bool(current_case.get("info_revelada", false)):
		return ""
	if not GameManager.consumir_tempo(10):
		return "Não há tempo para perguntas; o cliente precisa ir embora."
	current_case["info_revelada"] = true
	return String(current_case.get("info_extra", "O cliente não soube acrescentar nada."))

func recusar_cliente() -> void:
	day_log.append("%s — serviço recusado (reputação -3)" % String(current_case.get("nome_cliente", "Cliente")))
	ProgressionManager.add_reputation(-3.0)
	customers_done += 1
	proximo_cliente()

func consumir_tempo(minutos: int) -> bool:
	if minutos <= 0:
		return true
	if minutes_left < minutos:
		return false
	minutes_left -= minutos
	time_changed.emit(minutes_left)
	return true

func hora_formatada() -> String:
	var decorrido: int = maxi(0, day_total_minutes - minutes_left)
	var hora: int = 8 + decorrido / 60
	var minuto: int = decorrido % 60
	return "%02d:%02d" % [hora, minuto]

func add_day_revenue(v: float) -> void:
	day_revenue += v
	var stats: Dictionary = state["stats"]
	stats["revenue"] = float(stats.get("revenue", 0.0)) + v

func add_day_expense(v: float) -> void:
	var stats: Dictionary = state["stats"]
	stats["expenses"] = float(stats.get("expenses", 0.0)) + v

func add_day_part_cost(v: float) -> void:
	day_parts_cost += v
	var stats: Dictionary = state["stats"]
	stats["parts"] = float(stats.get("parts", 0.0)) + v

func add_day_rep_delta(v: float) -> void:
	day_rep_delta += v

func encerrar_dia() -> void:
	if day_closed or phase == PHASE_REPORT or phase == PHASE_GAME_OVER:
		return
	day_closed = true
	dia_abortado = true
	var aluguel := EconomyManager.despesa_fixa_diaria()
	var rep_before := ProgressionManager.reputacao()
	EconomyManager.cobrar_despesa_diaria()
	var saldo_final := EconomyManager.saldo()
	var parcela_emprestimo := EconomyManager.cobrar_parcela_emprestimo()
	saldo_final = EconomyManager.saldo()
	var relatorio := {
		"day": int(state["day"]),
		"atendidos": customers_done,
		"total_clientes": customers_today,
		"receita": day_revenue,
		"pecas": day_parts_cost,
		"despesa_fixa": aluguel,
		"parcela_emprestimo": parcela_emprestimo,
		"lucro": day_revenue - aluguel - day_parts_cost - parcela_emprestimo,
		"reputacao_antes": rep_before,
		"reputacao_depois": ProgressionManager.reputacao(),
		"reputacao_delta": day_rep_delta,
		"servicos_ok": day_jobs_ok,
		"servicos_erro": day_jobs_bad,
		"reclamacoes": day_complaints.duplicate(),
		"log": day_log.duplicate(),
		"saldo": saldo_final
	}
	last_report = relatorio
	var history: Array = state.get("history", [])
	history.append({
		"day": relatorio["day"],
		"receita": relatorio["receita"],
		"lucro": relatorio["lucro"],
		"reputacao": relatorio["reputacao_depois"]
	})
	state["history"] = history
	state["next_day_pending"] = true

	if saldo_final < 0.0:
		_emitir_game_over("falencia", "OFICINA FECHADA", "As dívidas acumuladas superaram o limite. O banco tomou o imóvel e a bancada foi desmontada.")
		return
	if ProgressionManager.reputacao() <= 0.0 and int(state["stats"].get("complaints", 0)) >= 4:
		_emitir_game_over("reputacao", "SEM CLIENTES", "As reclamações se espalharam pelo bairro. Ninguém mais confia na BYTE & FIX.")
		return
	if not bool(state.get("vitoria", false)) and int(state["day"]) >= 10 and ProgressionManager.reputacao() >= 75.0 and saldo_final >= 2000.0:
		state["vitoria"] = true
		_emitir_game_over("vitoria", "OFICINA DE REFERÊNCIA", "Dez dias de trabalho, reputação impecável e caixa saudável. A BYTE & FIX virou o nome mais respeitado do bairro!")
		return
	salvar()
	day_ended.emit(relatorio)
	ir_para(PHASE_REPORT)

func _emitir_game_over(reason: String, titulo: String, descricao: String) -> void:
	game_over_reason = reason
	game_over_titulo = titulo
	game_over_descricao = descricao
	salvar()
	game_over.emit(reason, titulo, descricao)
	ir_para(PHASE_GAME_OVER)

func proximo_dia() -> void:
	if not day_closed or not bool(state.get("next_day_pending", false)):
		return
	state["day"] = int(state["day"]) + 1
	state["next_day_pending"] = false
	salvar()
	iniciar_dia()
	ir_para(PHASE_WORKSHOP)

func continuar_apos_vitoria() -> void:
	state["next_day_pending"] = true
	day_closed = true
	ir_para(PHASE_PREP)

func voltar_da_loja() -> void:
	if bool(state.get("next_day_pending", false)):
		ir_para(PHASE_PREP)
	else:
		ir_para(PHASE_WORKSHOP)
