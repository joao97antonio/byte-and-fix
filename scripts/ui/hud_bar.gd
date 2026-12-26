class_name HudBar
extends PanelContainer
## Barra superior persistente com dia, relógio, saldo, reputação e navegação.

func _ready() -> void:
	add_theme_stylebox_override("panel", UIKit.box(UIKit.BG_DARK, UIKit.BORDER, 0, 0))
	custom_minimum_size = Vector2(0, 48)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	GameManager.time_changed.connect(_atualizar)
	GameManager.customer_changed.connect(_atualizar)
	GameManager.day_started.connect(_atualizar)
	EconomyManager.money_changed.connect(_atualizar)
	ProgressionManager.reputation_changed.connect(_atualizar)
	_instalar()

func _exit_tree() -> void:
	if GameManager.time_changed.is_connected(_atualizar):
		GameManager.time_changed.disconnect(_atualizar)
	if GameManager.customer_changed.is_connected(_atualizar):
		GameManager.customer_changed.disconnect(_atualizar)
	if GameManager.day_started.is_connected(_atualizar):
		GameManager.day_started.disconnect(_atualizar)
	if EconomyManager.money_changed.is_connected(_atualizar):
		EconomyManager.money_changed.disconnect(_atualizar)
	if ProgressionManager.reputation_changed.is_connected(_atualizar):
		ProgressionManager.reputation_changed.disconnect(_atualizar)

var _lbl_dia: Label
var _lbl_hora: Label
var _lbl_money: Label
var _lbl_rep: Label
var _lbl_clientes: Label
var _btn_fim: Button

func _instalar() -> void:
	var h := UIKit.hbox(12)
	h.add_theme_constant_override("separation", 10)
	self.add_child(h)
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(8, 0)
	h.add_child(pad)
	_lbl_dia = UIKit.label("", 15, UIKit.CREAM)
	_lbl_hora = UIKit.label("", 15, UIKit.AMBER)
	_lbl_money = UIKit.label("", 15, UIKit.GREEN)
	_lbl_rep = UIKit.label("", 13, UIKit.CYAN)
	_lbl_clientes = UIKit.label("", 13, UIKit.MUTED)
	for l in [_lbl_dia, _lbl_hora, _lbl_money, _lbl_rep, _lbl_clientes]:
		h.add_child(l)
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(esp)
	var b_inv := UIKit.button("ESTOQUE", UIKit.BTN_NEUTRAL, 12, 92)
	var b_loja := UIKit.button("LOJA", UIKit.BTN_NEUTRAL, 12, 72)
	_btn_fim = UIKit.button("ENCERRAR DIA", UIKit.BTN_DANGER, 12, 128)
	var b_menu := UIKit.button("MENU", UIKit.BTN_GHOST, 12, 68)
	b_inv.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.ir_para(GameManager.PHASE_INVENTORY))
	b_loja.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.ir_para(GameManager.PHASE_SHOP))
	_btn_fim.pressed.connect(_ao_fim)
	b_menu.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.ir_para(GameManager.PHASE_MENU))
	for b in [b_inv, b_loja, _btn_fim, b_menu]:
		h.add_child(b)
	var pad2 := Control.new()
	pad2.custom_minimum_size = Vector2(8, 0)
	h.add_child(pad2)
	_atualizar()

func _ao_fim() -> void:
	UIManager.play_sfx("click")
	if GameManager.day_closed:
		GameManager.ir_para(GameManager.PHASE_REPORT)
		return
	_confirmar_fim()

func _confirmar_fim() -> void:
	UIManager.play_sfx("click")
	var restantes := GameManager.customers_today - GameManager.customers_done
	var texto := "Deseja encerrar o expediente agora?"
	if restantes > 0:
		texto += "\nAinda há %d cliente(s) aguardando e eles irão embora sem atendimento." % restantes
	UIManager.confirmar("ENCERRAR EXPEDIENTE", texto, func(): GameManager.encerrar_dia())

func _atualizar(_arg: Variant = null) -> void:
	if _lbl_dia == null:
		return
	_lbl_dia.text = "DIA %02d" % int(GameManager.state.get("day", 1))
	_lbl_hora.text = "⏱ " + GameManager.hora_formatada()
	_lbl_money.text = "R$ %.0f" % EconomyManager.saldo()
	_lbl_rep.text = "★ %.0f  %s" % [ProgressionManager.reputacao(), ProgressionManager.tier()]
	_lbl_clientes.text = "CLIENTES %d/%d" % [GameManager.customers_done, GameManager.customers_today]
	if _btn_fim != null:
		_btn_fim.text = "RELATÓRIO" if GameManager.day_closed else "ENCERRAR DIA"
