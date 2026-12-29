extends Control
## Tela financeira: histórico do caixa e contratação de empréstimos.

var _conteudo: VBoxContainer

func _ready() -> void:
	var root := UIKit.vbox(0)
	add_child(root)
	UIKit.full_rect(root)
	root.add_child(HudBar.new())
	var cab := UIKit.hbox(10)
	cab.add_theme_constant_override("margin_left", 14)
	cab.add_theme_constant_override("margin_top", 10)
	root.add_child(cab)
	cab.add_child(UIKit.title("FINANCEIRO", 18, UIKit.AMBER))
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(esp)
	var voltar := UIKit.button("VOLTAR À OFICINA  ◀", UIKit.BTN_PRIMARY, 13)
	voltar.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.voltar_da_loja())
	cab.add_child(voltar)
	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 14)
	margem.add_theme_constant_override("margin_right", 14)
	margem.add_theme_constant_override("margin_top", 10)
	margem.add_theme_constant_override("margin_bottom", 12)
	margem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(margem)
	_conteudo = UIKit.vbox(12)
	margem.add_child(UIKit.scroll(_conteudo, 180.0))
	_atualizar()
	EconomyManager.money_changed.connect(_atualizar)

func _exit_tree() -> void:
	if EconomyManager.money_changed.is_connected(_atualizar):
		EconomyManager.money_changed.disconnect(_atualizar)

func _atualizar(_saldo: Variant = null) -> void:
	if _conteudo == null:
		return
	for c in _conteudo.get_children():
		c.queue_free()
	var stats: Dictionary = GameManager.state.get("stats", {})
	var grid := GridContainer.new()
	grid.columns = 3 if get_viewport_rect().size.x >= 1000.0 else 1
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_conteudo.add_child(grid)
	grid.add_child(_caixa("SALDO ATUAL", "R$ %.0f" % EconomyManager.saldo(), UIKit.GREEN if EconomyManager.saldo() >= 0 else UIKit.RED))
	grid.add_child(_caixa("TOTAL RECEBIDO", "R$ %.0f" % float(stats.get("revenue", 0.0)), UIKit.GREEN))
	grid.add_child(_caixa("TOTAL GASTO", "R$ %.0f" % float(stats.get("expenses", 0.0)), UIKit.RED))
	var loan := EconomyManager.emprestimo_ativo()
	var painel := UIKit.panel(UIKit.PANEL_DARK, UIKit.BORDER, 12)
	_conteudo.add_child(painel)
	var pv := UIKit.vbox(8)
	painel.add_child(pv)
	pv.add_child(UIKit.title("EMPRÉSTIMO FINANCEIRO", 15, UIKit.CYAN))
	if loan.is_empty():
		pv.add_child(UIKit.label("Escolha um valor. O contrato tem 30% de juros e é pago em 5 parcelas no fim de cada expediente.", 12, UIKit.CREAM, true))
		var linha := UIKit.hbox(10)
		pv.add_child(linha)
		for valor in EconomyManager.EMPRESTIMOS:
			var total: float = float(valor) * (1.0 + EconomyManager.JUROS_EMPRESTIMO)
			var b := UIKit.button("R$ %.0f\n5x R$ %.0f" % [valor, total / 5.0], UIKit.BTN_PRIMARY, 12, 150)
			var valor_capturado: float = float(valor)
			b.pressed.connect(func():
				var r := EconomyManager.solicitar_emprestimo(valor_capturado)
				UIManager.play_sfx("ok" if r["ok"] else "error")
				UIManager.toast(String(r["msg"]), "ok" if r["ok"] else "erro")
				_atualizar()
			)
			linha.add_child(b)
	else:
		pv.add_child(UIKit.label("Contrato ativo: R$ %.0f contratados  •  total R$ %.0f  •  parcela R$ %.0f" % [float(loan.get("principal", 0)), float(loan.get("total", 0)), float(loan.get("parcela", 0))], 12, UIKit.CREAM, true))
		pv.add_child(UIKit.label("Parcelas restantes: %d. A próxima será descontada ao encerrar o expediente." % int(loan.get("parcelas_restantes", 0)), 12, UIKit.AMBER, true))

func _caixa(titulo: String, valor: String, cor: Color) -> PanelContainer:
	var p := UIKit.panel(UIKit.PANEL_MID, UIKit.BORDER_DIM, 10)
	p.custom_minimum_size = Vector2(220, 72)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UIKit.vbox(4)
	p.add_child(v)
	v.add_child(UIKit.label(titulo, 10, UIKit.MUTED))
	v.add_child(UIKit.label(valor, 18, cor))
	return p
