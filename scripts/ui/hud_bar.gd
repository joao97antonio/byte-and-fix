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
	get_viewport().size_changed.connect(_organizar)
	_organizar()

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_organizar):
		get_viewport().size_changed.disconnect(_organizar)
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
var _linha: HBoxContainer
var _linha_navegacao: HBoxContainer
var _botoes: Array[Button] = []

func _instalar() -> void:
	var conteudo := UIKit.vbox(2)
	add_child(conteudo)
	_linha = UIKit.hbox(10)
	conteudo.add_child(_linha)
	_linha_navegacao = UIKit.hbox(8)
	_linha_navegacao.alignment = BoxContainer.ALIGNMENT_END
	conteudo.add_child(_linha_navegacao)
	var pad := Control.new()
	pad.custom_minimum_size = Vector2(8, 0)
	_linha.add_child(pad)
	_lbl_dia = UIKit.label("", 15, UIKit.CREAM)
	_lbl_hora = UIKit.label("", 15, UIKit.AMBER)
	_lbl_money = UIKit.label("", 15, UIKit.GREEN)
	_lbl_rep = UIKit.label("", 13, UIKit.CYAN)
	_lbl_clientes = UIKit.label("", 13, UIKit.MUTED)
	for l in [_lbl_dia, _lbl_hora, _lbl_money, _lbl_rep, _lbl_clientes]:
		_linha.add_child(l)
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_linha.add_child(esp)
	var b_inv := UIKit.button("ESTOQUE", UIKit.BTN_NEUTRAL, 12, 92)
	var b_loja := UIKit.button("LOJA", UIKit.BTN_NEUTRAL, 12, 72)
	var b_fin := UIKit.button("FINANÇAS", UIKit.BTN_NEUTRAL, 12, 92)
	_btn_fim = UIKit.button("ENCERRAR DIA", UIKit.BTN_DANGER, 12, 128)
	var b_menu := UIKit.button("MENU", UIKit.BTN_GHOST, 12, 68)
	b_inv.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.ir_para(GameManager.PHASE_INVENTORY))
	b_loja.pressed.connect(_ao_loja)
	b_fin.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.ir_para(GameManager.PHASE_FINANCE))
	_btn_fim.pressed.connect(_ao_fim)
	b_menu.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.ir_para(GameManager.PHASE_MENU))
	for b in [b_inv, b_loja, b_fin, _btn_fim, b_menu]:
		_botoes.append(b)
		_linha.add_child(b)
	var pad2 := Control.new()
	pad2.custom_minimum_size = Vector2(8, 0)
	_linha.add_child(pad2)
	_linha_navegacao.visible = false
	_atualizar()

func _organizar() -> void:
	var compacto := get_viewport_rect().size.x < 1160.0
	_linha_navegacao.visible = compacto
	custom_minimum_size.y = 84.0 if compacto else 48.0
	if compacto:
		for b in _botoes:
			if b.get_parent() == _linha:
				_linha.remove_child(b)
				_linha_navegacao.add_child(b)
	else:
		for b in _botoes:
			if b.get_parent() == _linha_navegacao:
				_linha_navegacao.remove_child(b)
				_linha.add_child(b)

func _ao_fim() -> void:
	UIManager.play_sfx("click")
	if GameManager.day_closed:
		GameManager.ir_para(GameManager.PHASE_REPORT)
		return
	_confirmar_fim()

func _ao_loja() -> void:
	UIManager.play_sfx("click")
	GameManager.ir_para(GameManager.PHASE_SHOP)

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
