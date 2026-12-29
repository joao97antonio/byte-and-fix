extends Control
## Relatório financeiro de fim de expediente.

var _metric_grid: GridContainer

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = UIKit.BG_DARK
	add_child(bg)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 40)
	margem.add_theme_constant_override("margin_right", 40)
	margem.add_theme_constant_override("margin_top", 24)
	margem.add_theme_constant_override("margin_bottom", 24)
	add_child(margem)
	margem.set_anchors_preset(Control.PRESET_FULL_RECT)
	var v := UIKit.vbox(12)
	margem.add_child(v)
	var r: Dictionary = GameManager.last_report
	v.add_child(UIKit.title("RELATÓRIO DO EXPEDIENTE  •  DIA %02d" % int(r.get("day", 1)), 20, UIKit.AMBER))
	v.add_child(UIKit.separator())

	var grid := GridContainer.new()
	grid.columns = _colunas_metricas()
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	v.add_child(grid)
	_metric_grid = grid
	grid.add_child(_caixa("RECEITA DE SERVIÇOS", "R$ %.0f" % float(r.get("receita", 0)), UIKit.GREEN))
	grid.add_child(_caixa("PEÇAS CONSUMIDAS", "- R$ %.0f" % float(r.get("pecas", 0)), UIKit.RED))
	grid.add_child(_caixa("ALUGUEL + MANUTENÇÃO", "- R$ %.0f" % float(r.get("despesa_fixa", 0)), UIKit.RED))
	grid.add_child(_caixa("PARCELA DO EMPRÉSTIMO", "- R$ %.0f" % float(r.get("parcela_emprestimo", 0)), UIKit.RED))
	grid.add_child(_caixa("RESULTADO DO DIA", "%s R$ %.0f" % ["+" if float(r.get("lucro", 0)) >= 0 else "-", absf(float(r.get("lucro", 0)))], UIKit.GREEN if float(r.get("lucro", 0)) >= 0 else UIKit.RED))
	grid.add_child(_caixa("REPUTAÇÃO", "%.0f → %.0f ★ (%+.1f)" % [float(r.get("reputacao_antes", 0)), float(r.get("reputacao_depois", 0)), float(r.get("reputacao_delta", 0))], UIKit.CYAN))
	grid.add_child(_caixa("SALDO EM CAIXA", "R$ %.0f" % float(r.get("saldo", 0)), UIKit.AMBER))

	var colunas := UIKit.hbox(14)
	colunas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(colunas)
	var esq := UIKit.panel(UIKit.PANEL_DARK, UIKit.BORDER, 12)
	esq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colunas.add_child(esq)
	var ve := UIKit.vbox(8)
	esq.add_child(UIKit.scroll(ve, 170.0))
	ve.add_child(UIKit.title("ATENDIMENTOS", 13))
	ve.add_child(UIKit.label("Clientes atendidos: %d de %d" % [int(r.get("atendidos", 0)), int(r.get("total_clientes", 0))], 12, UIKit.CREAM))
	ve.add_child(UIKit.label("Serviços corretos: %d  |  Com falha: %d" % [int(r.get("servicos_ok", 0)), int(r.get("servicos_erro", 0))], 12, UIKit.CREAM))
	ve.add_child(UIKit.separator())
	ve.add_child(UIKit.title("RECLAMAÇÕES", 12, UIKit.RED))
	var recl: Array = r.get("reclamacoes", [])
	if recl.is_empty():
		ve.add_child(UIKit.label("Nenhuma reclamação hoje. Bom trabalho!", 11, UIKit.GREEN, true))
	else:
		for linha in recl:
			ve.add_child(UIKit.label("• " + String(linha), 11, UIKit.RED, true))
	ve.add_child(UIKit.separator())
	ve.add_child(UIKit.title("PREVISÃO PARA AMANHÃ", 12, UIKit.CYAN))
	ve.add_child(UIKit.label("Dificuldade máxima disponível: %d" % ProgressionManager.max_difficulty(), 11, UIKit.CREAM, true))
	ve.add_child(UIKit.label("Taxa fixa diária: R$ %.0f" % EconomyManager.despesa_fixa_diaria(), 11, UIKit.MUTED, true))

	var dir := UIKit.panel(UIKit.PANEL_DARK, UIKit.BORDER, 12)
	dir.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colunas.add_child(dir)
	var vd := UIKit.vbox(6)
	dir.add_child(UIKit.scroll(vd, 170.0))
	vd.add_child(UIKit.title("DIÁRIO DE BANCADA", 13))
	var log: Array = r.get("log", [])
	if log.is_empty():
		vd.add_child(UIKit.label("Sem registros.", 11, UIKit.MUTED, true))
	else:
		for linha in log:
			vd.add_child(UIKit.label("• " + String(linha), 10, UIKit.MUTED, true))

	var botoes := UIKit.hbox(12)
	botoes.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(botoes)
	var b_preparar := UIKit.button("PREPARAR PRÓXIMO DIA  ▶", UIKit.BTN_PRIMARY, 15, 260)
	b_preparar.pressed.connect(func(): UIManager.play_sfx("ok"); GameManager.ir_para(GameManager.PHASE_PREP))
	botoes.add_child(b_preparar)
	get_viewport().size_changed.connect(_ao_redimensionar)

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_ao_redimensionar):
		get_viewport().size_changed.disconnect(_ao_redimensionar)

func _colunas_metricas() -> int:
	return clampi(int(get_viewport_rect().size.x / 270.0), 3, 6)

func _ao_redimensionar() -> void:
	if _metric_grid != null:
		_metric_grid.columns = _colunas_metricas()

func _caixa(titulo: String, valor: String, cor: Color) -> PanelContainer:
	var p := UIKit.panel(UIKit.PANEL_MID, UIKit.BORDER_DIM, 10)
	p.custom_minimum_size = Vector2(220, 0)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UIKit.vbox(4)
	p.add_child(v)
	v.add_child(UIKit.label(titulo, 10, UIKit.MUTED))
	v.add_child(UIKit.label(valor, 17, cor, false))
	return p
