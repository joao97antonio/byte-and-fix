class_name CheckoutPanel
extends CanvasLayer
## Faturamento: decisão de preço inspirada na conferência de documentos.

signal concluido

var _lbl_resumo: Label
var _lbl_valor: Label
var _valor: float = 100.0
var _repair_id: String = ""
var _qualidade: String = ""
var _resgatar: bool = false

func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.size = get_viewport().get_visible_rect().size
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	root.add_child(dim)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	root.add_child(center)
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	var caixa := UIKit.panel(UIKit.PANEL_DARK, UIKit.GREEN, 18)
	caixa.custom_minimum_size = Vector2(490, 0)
	center.add_child(caixa)
	var v := UIKit.vbox(12)
	caixa.add_child(v)
	v.add_child(UIKit.title("FATURAMENTO DO SERVIÇO", 17, UIKit.GREEN))
	v.add_child(UIKit.separator())
	_lbl_resumo = UIKit.label("", 12, UIKit.CREAM, true)
	v.add_child(_lbl_resumo)
	var faixa := UIKit.panel(UIKit.PANEL_MID, UIKit.BORDER_DIM, 10)
	v.add_child(faixa)
	_lbl_valor = UIKit.label("R$ 0", 30, UIKit.AMBER, false)
	_lbl_valor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	faixa.add_child(_lbl_valor)
	var controles := UIKit.hbox(6)
	controles.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(controles)
	for d in [-20, -5, 5, 20]:
		var b := UIKit.button("%s%d" % ["-" if d < 0 else "+", absi(d)], UIKit.BTN_NEUTRAL, 13, 62)
		b.pressed.connect(func(): _ajustar(float(d)))
		controles.add_child(b)
	var presets := UIKit.hbox(6)
	presets.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(presets)
	var btn_justo := UIKit.button("PREÇO JUSTO", UIKit.BTN_NEUTRAL, 11)
	var btn_max := UIKit.button("LIMITE DO CLIENTE", UIKit.BTN_NEUTRAL, 11)
	var btn_cort := UIKit.button("CORTESIA", UIKit.BTN_NEUTRAL, 11)
	btn_justo.pressed.connect(func(): _definir(_ref))
	btn_max.pressed.connect(func(): _definir(EconomyManager.orcamento_cliente(GameManager.current_case)))
	btn_cort.pressed.connect(func(): _definir(0.0))
	for b in [btn_justo, btn_max, btn_cort]:
		presets.add_child(b)
	var botoes := UIKit.hbox(8)
	botoes.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(botoes)
	var btn_ok := UIKit.button("COBRAR E CONCLUIR  ▶", UIKit.BTN_PRIMARY, 14, 230)
	btn_ok.pressed.connect(_confirmar)
	botoes.add_child(btn_ok)

func abrir(repair_id: String, qualidade: String, resgatar: bool) -> void:
	_repair_id = repair_id
	_qualidade = qualidade
	_resgatar = resgatar
	_ref = EconomyManager.valor_referencia(GameManager.current_case, repair_id, qualidade, resgatar)
	var orc := EconomyManager.orcamento_cliente(GameManager.current_case)
	var rep: Dictionary = DataDB.repairs.get(repair_id, {})
	var peca := String(rep.get("peca", ""))
	var linha_peca := "Nenhuma peça do estoque utilizada."
	if peca != "" and qualidade != "":
		linha_peca = "Peça: %s (%s) — custo de estoque R$ %.0f" % [
			DataDB.parts[peca]["nome"],
			String(DataDB.NOME_QUALIDADES.get(qualidade, qualidade)),
			InventoryManager.part_unit_cost(peca, qualidade)
		]
	if resgatar:
		linha_peca += "\n+ Recuperação de dados (serviço extra)"
	_lbl_resumo.text = "Cliente: %s\nReparo: %s\n%s\n\nFaixa justa de mercado: R$ %.0f – R$ %.0f\nLimite estimado de orçamento: R$ %.0f" % [
		String(GameManager.current_case.get("nome_cliente", "")),
		String(rep.get("nome", "")),
		linha_peca,
		_ref * 0.85, _ref * 1.15, orc
	]
	_definir(_ref)

var _ref: float = 100.0

func _ajustar(delta: float) -> void:
	_definir(_valor + delta)

func _definir(v: float) -> void:
	_valor = maxf(0.0, roundf(v / 5.0) * 5.0)
	_lbl_valor.text = "R$ %.0f" % _valor
	UIManager.play_sfx("click")

func _confirmar() -> void:
	UIManager.play_sfx("cash")
	GameManager.definir_resultado_e_avancar(_valor, true, _repair_id, _qualidade, _resgatar)
	concluido.emit()
	queue_free()
