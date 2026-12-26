class_name CustomerPanel
extends PanelContainer
## Balcão: retrato, fala do cliente e ordem de serviço.

class Portrait extends Control:
	var seed_val: int = 0
	var pal: Dictionary = {}
	func _draw() -> void:
		PixelArt.draw_portrait(self, Rect2(Vector2.ZERO, size), seed_val, pal)

var _portrait: Portrait
var _v: VBoxContainer
var _lbl_nome: Label
var _lbl_titulo: Label
var _lbl_fala: Label
var _lbl_sintoma: Label
var _lbl_info: Label
var _lbl_config: Label
var _lbl_orcamento: Label
var _lbl_status: Label
var _btn_pergunta: Button
var _btn_recusar: Button
var _btn_bancada: Button

func _ready() -> void:
	add_theme_stylebox_override("panel", UIKit.box(UIKit.PANEL_DARK, UIKit.BORDER, 2, 10))
	custom_minimum_size = Vector2(272, 0)
	_v = UIKit.vbox(9)
	var scroll := UIKit.scroll(_v, 80.0)
	add_child(scroll)
	_v.add_child(UIKit.title("BALCÃO DE ATENDIMENTO", 14))
	_v.add_child(UIKit.separator())

	var topo := UIKit.hbox(10)
	_v.add_child(topo)
	_portrait = Portrait.new()
	_portrait.custom_minimum_size = Vector2(96, 96)
	topo.add_child(_portrait)
	var ident := UIKit.vbox(4)
	ident.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(ident)
	_lbl_nome = UIKit.label("", 16, UIKit.CREAM)
	_lbl_titulo = UIKit.label("", 11, UIKit.AMBER)
	_lbl_status = UIKit.label("", 11, UIKit.MUTED)
	ident.add_child(_lbl_nome)
	ident.add_child(_lbl_titulo)
	ident.add_child(_lbl_status)

	_v.add_child(UIKit.title("RELATO DO CLIENTE", 12, UIKit.CYAN))
	_lbl_fala = UIKit.label("", 12, UIKit.CREAM, true)
	_v.add_child(_lbl_fala)

	var os := UIKit.panel(Color("#DDD3B8"), Color("#A39276"), 10)
	_v.add_child(os)
	var ov := UIKit.vbox(7)
	os.add_child(ov)
	ov.add_child(UIKit.label("ORDEM DE SERVIÇO  •  BYTE & FIX", 11, Color("#3B322A"), false))
	ov.add_child(UIKit.separator(1))
	_lbl_config = UIKit.label("", 11, Color("#2B2621"), true)
	ov.add_child(_lbl_config)
	ov.add_child(UIKit.label("SINTOMAS RELATADOS:", 11, Color("#6B482F"), false))
	_lbl_sintoma = UIKit.label("", 12, Color("#241F1B"), true)
	ov.add_child(_lbl_sintoma)
	_lbl_info = UIKit.label("", 11, Color("#4B4138"), true)
	ov.add_child(_lbl_info)
	_lbl_orcamento = UIKit.label("", 11, Color("#6B482F"), true)
	ov.add_child(_lbl_orcamento)

	_btn_pergunta = UIKit.button("FAZER PERGUNTA (10 min)", UIKit.BTN_NEUTRAL, 12)
	_btn_bancada = UIKit.button("LEVAR À BANCADA  ▶", UIKit.BTN_PRIMARY, 13)
	_btn_recusar = UIKit.button("RECUSAR SERVIÇO", UIKit.BTN_DANGER, 11)
	_btn_pergunta.pressed.connect(_ao_perguntar)
	_btn_bancada.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.levar_a_bancada())
	_btn_recusar.pressed.connect(_ao_recusar)
	_v.add_child(_btn_pergunta)
	_v.add_child(_btn_bancada)
	_v.add_child(_btn_recusar)

	GameManager.customer_changed.connect(_on_caso)
	GameManager.subphase_changed.connect(_on_subphase)
	_atualizar()

func _exit_tree() -> void:
	if GameManager.customer_changed.is_connected(_on_caso):
		GameManager.customer_changed.disconnect(_on_caso)
	if GameManager.subphase_changed.is_connected(_on_subphase):
		GameManager.subphase_changed.disconnect(_on_subphase)

func _on_caso(_caso: Dictionary) -> void:
	_atualizar()

func _on_subphase(_s: String = "") -> void:
	_atualizar()

func _atualizar() -> void:
	if _lbl_nome == null:
		return
	var caso: Dictionary = GameManager.current_case
	if caso.is_empty():
		_lbl_nome.text = "—"
		_lbl_titulo.text = "Sem cliente no balcão"
		_lbl_status.text = ""
		_lbl_fala.text = ""
		_lbl_config.text = ""
		_lbl_sintoma.text = "Aguardando o próximo cliente..."
		_lbl_info.text = ""
		_lbl_orcamento.text = ""
		_btn_pergunta.disabled = true
		_btn_recusar.disabled = true
		_btn_bancada.disabled = true
		return
	var dados := CustomerManager.dados_cliente(caso)
	_portrait.seed_val = int(caso.get("retrato_seed", 0))
	_portrait.pal = dados.get("paleta", {})
	_portrait.queue_redraw()
	_lbl_nome.text = String(caso.get("nome_cliente", "Cliente"))
	_lbl_titulo.text = String(caso.get("titulo_cliente", ""))
	var dif := int(caso.get("dificuldade", 1))
	_lbl_status.text = "Dificuldade %d  •  %s" % [dif, String(DataDB.faults.get(caso["falha"], {}).get("categoria", ""))]
	_lbl_fala.text = "\"%s\"" % String(caso.get("frase_entrada", ""))
	var m: Dictionary = caso.get("maquina", {})
	_lbl_config.text = "Ano: %s  |  SO: %s\nCPU: %s\nVídeo: %s\nMemória: %s\nDisco: %s\nFonte: %s  |  Placa: %s" % [
		m.get("ano", "?"), m.get("os", "?"), m.get("cpu", "?"), m.get("gpu", "?"),
		m.get("ram", "?"), m.get("storage", "?"), m.get("psu", "?"), m.get("mobo", "?")
	]
	_lbl_sintoma.text = String(caso.get("sintoma", ""))
	var revelada := bool(caso.get("info_revelada", false))
	_lbl_info.text = ("Informação extra: " + String(caso.get("info_extra", ""))) if revelada else "[Ainda não perguntou detalhes ao cliente]"
	var orc := EconomyManager.orcamento_cliente(caso)
	var faixa := "baixo" if orc < 140 else ("médio" if orc < 280 else "alto")
	_lbl_orcamento.text = "Perfil de orçamento do cliente: %s." % faixa

	var no_balcao := GameManager.subphase == GameManager.SUB_BALCAO
	_btn_pergunta.disabled = not no_balcao or revelada
	_btn_pergunta.text = "FAZER PERGUNTA (10 min)" if not revelada else "INFORMAÇÃO OBTIDA"
	_btn_recusar.disabled = not no_balcao
	_btn_bancada.disabled = not no_balcao

func _ao_perguntar() -> void:
	UIManager.play_sfx("click")
	var resposta := GameManager.fazer_pergunta()
	if resposta == "":
		return
	UIManager.toast("Informação extra registrada na ordem de serviço.", "ok")
	_atualizar()

func _ao_recusar() -> void:
	UIManager.confirmar("RECUSAR SERVIÇO", "O cliente irá embora insatisfeito e a oficina perderá 3 pontos de reputação. Confirmar?", func():
		UIManager.play_sfx("error")
		GameManager.recusar_cliente()
	)
