class_name NotebookPanel
extends PanelContainer
## Caderno do técnico: laudo de pistas, hipótese e seleção de reparo.

signal repair_requested(repair_id: String, qualidade: String, resgatar_dados: bool)

var _v: VBoxContainer
var _findings_box: VBoxContainer
var _tabs: HBoxContainer
var _conteudo: VBoxContainer
var _tab_atual: String = "HIPOTESE"
var _btn_hip: Button
var _btn_rep: Button
var _hip_option: OptionButton
var _hip_lbl: Label
var _rep_box: VBoxContainer
var _rescate: CheckBox
var _qualidades: Dictionary = {}
var _hip_widgets: Array = []

func _ready() -> void:
	add_theme_stylebox_override("panel", UIKit.box(UIKit.PANEL_DARK, UIKit.BORDER, 2, 10))
	custom_minimum_size = Vector2(300, 0)
	_v = UIKit.vbox(7)
	_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(_v)
	_v.add_child(UIKit.title("LAUDO DO TÉCNICO", 14))
	_v.add_child(UIKit.separator())

	_v.add_child(UIKit.title("DESCOBERTAS REGISTRADAS", 11, UIKit.CYAN))
	_findings_box = UIKit.vbox(5)
	_v.add_child(UIKit.scroll(_findings_box, 150.0))

	_v.add_child(UIKit.separator())
	_tabs = UIKit.hbox(6)
	_v.add_child(_tabs)
	_btn_hip = UIKit.button("HIPÓTESE", UIKit.BTN_NEUTRAL, 12, 140)
	_btn_rep = UIKit.button("REPARO", UIKit.BTN_NEUTRAL, 12, 140)
	_tabs.add_child(_btn_hip)
	_tabs.add_child(_btn_rep)
	_btn_hip.pressed.connect(func(): _mudar_tab("HIPOTESE"))
	_btn_rep.pressed.connect(func(): _mudar_tab("REPARO"))

	_conteudo = UIKit.vbox(6)
	_v.add_child(_conteudo)

	_hip_lbl = UIKit.label("", 12, UIKit.CREAM)
	_hip_option = OptionButton.new()
	_hip_option.add_theme_font_override("font", UIKit.font(12))
	_hip_option.add_theme_font_size_override("font_size", 12)
	_hip_option.custom_minimum_size = Vector2(0, 32)
	var nomes: Array = []
	for fid: String in DataDB.faults:
		nomes.append({"id": fid, "nome": String(DataDB.faults[fid].get("nome_curto", DataDB.faults[fid]["nome"]))})
	nomes.sort_custom(func(a, b): return String(a["nome"]) < String(b["nome"]))
	_hip_option.add_item("— Selecione uma hipótese —", -1)
	for item in nomes:
		_hip_option.add_item(String(item["nome"]), _hip_option.item_count)
		_hip_option.set_item_metadata(_hip_option.item_count - 1, String(item["id"]))
	var btn_reg := UIKit.button("REGISTRAR HIPÓTESE", UIKit.BTN_PRIMARY, 12)
	btn_reg.pressed.connect(_registrar_hipotese)
	var nota := UIKit.label("Anotação pessoal: não confirma o diagnóstico.", 11, UIKit.MUTED, true)
	_hip_widgets = [_hip_lbl, _hip_option, btn_reg, nota]
	for w in _hip_widgets:
		_conteudo.add_child(w)

	_rep_box = UIKit.vbox(6)
	_conteudo.add_child(UIKit.scroll(_rep_box, 220.0))
	_conteudo.add_child(UIKit.separator())
	_rescate = CheckBox.new()
	_rescate.text = "Recuperar dados (+30 min, +R$ 80)"
	_rescate.add_theme_font_override("font", UIKit.font(11))
	_rescate.add_theme_font_size_override("font_size", 11)
	_rescate.add_theme_color_override("font_color", UIKit.GREEN)
	_rescate.tooltip_text = "Recomendado quando há risco de perda de arquivos do cliente."
	_conteudo.add_child(_rescate)

	GameManager.customer_changed.connect(_on_caso)
	GameManager.subphase_changed.connect(_on_subphase)
	DiagnosticSystem.finding_added.connect(_on_finding)
	DiagnosticSystem.case_started.connect(_on_caso)
	InventoryManager.inventory_changed.connect(_on_inventory)
	get_viewport().size_changed.connect(_ajustar_abas)
	_mudar_tab("HIPOTESE")
	_atualizar()
	_ajustar_abas()

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_ajustar_abas):
		get_viewport().size_changed.disconnect(_ajustar_abas)
	_disconnect(GameManager.customer_changed, _on_caso)
	_disconnect(GameManager.subphase_changed, _on_subphase)
	_disconnect(DiagnosticSystem.finding_added, _on_finding)
	_disconnect(DiagnosticSystem.case_started, _on_caso)
	_disconnect(InventoryManager.inventory_changed, _on_inventory)

func _disconnect(sgn: Signal, fn: Callable) -> void:
	if sgn.is_connected(fn):
		sgn.disconnect(fn)

func _ajustar_abas() -> void:
	var largura := 110.0 if get_viewport_rect().size.x < 1160.0 else 140.0
	_btn_hip.custom_minimum_size.x = largura
	_btn_rep.custom_minimum_size.x = largura

func _mudar_tab(tab: String) -> void:
	_tab_atual = tab
	for w in _hip_widgets:
		w.visible = tab == "HIPOTESE"
	_rep_box.visible = tab == "REPARO"
	_rescate.visible = tab == "REPARO"
	if tab == "HIPOTESE":
		_btn_hip.add_theme_stylebox_override("normal", UIKit.box(Color("#5A4A32"), UIKit.AMBER, 2, 6))
		_btn_rep.remove_theme_stylebox_override("normal")
	else:
		_btn_rep.add_theme_stylebox_override("normal", UIKit.box(Color("#5A4A32"), UIKit.AMBER, 2, 6))
		_btn_hip.remove_theme_stylebox_override("normal")
	UIManager.play_sfx("click")

func _registrar_hipotese() -> void:
	var idx := _hip_option.selected
	if idx <= 0:
		UIManager.toast("Selecione uma hipótese primeiro.", "aviso")
		return
	var fid := String(_hip_option.get_item_metadata(idx))
	DiagnosticSystem.definir_hipotese(fid)
	UIManager.play_sfx("ok")
	_atualizar()
	UIManager.toast("Hipótese anotada no laudo.", "ok")

func _on_caso(_arg: Variant = null) -> void:
	_hip_option.select(0)
	_hip_lbl.text = "Hipótese: nenhuma"
	_rescate.set_pressed_no_signal(false)
	_atualizar()

func _on_subphase(_s: String = "") -> void:
	_atualizar()

func _on_finding(_e: Dictionary) -> void:
	_atualizar()

func _on_inventory(_arg: Variant = null) -> void:
	_atualizar()

func _atualizar() -> void:
	if _findings_box == null:
		return
	for c in _findings_box.get_children():
		c.queue_free()
	if DiagnosticSystem.achados.is_empty():
		_findings_box.add_child(UIKit.label("Nenhum exame feito. Selecione uma ferramenta e clique em um componente do gabinete.", 11, UIKit.MUTED, true))
	else:
		for e in DiagnosticSystem.achados:
			var p := UIKit.panel(UIKit.PANEL_MID, UIKit.BORDER_DIM, 6)
			var pv := UIKit.vbox(2)
			p.add_child(pv)
			pv.add_child(UIKit.label("E%02d • %s • %s → %s" % [int(e.get("ordem", 0)), e["hora"], e["ferramenta"], e["alvo"]], 10, UIKit.AMBER, true))
			pv.add_child(UIKit.label(String(e["texto"]), 11, UIKit.CREAM, true))
			_findings_box.add_child(p)
	if DiagnosticSystem.hipotese != "":
		_hip_lbl.text = "Hipótese: " + String(DataDB.faults.get(DiagnosticSystem.hipotese, {}).get("nome_curto", "?"))
		for i in range(1, _hip_option.item_count):
			if String(_hip_option.get_item_metadata(i)) == DiagnosticSystem.hipotese:
				_hip_option.select(i)
				break
	else:
		_hip_lbl.text = "Hipótese: nenhuma"
		_hip_option.select(0)
	_rescate.visible = _tab_atual == "REPARO" and RepairSystem.pode_resgatar_dados()
	_montar_reparos()

func _montar_reparos() -> void:
	for c in _rep_box.get_children():
		c.queue_free()
	_qualidades.clear()
	var na_bancada := GameManager.subphase == GameManager.SUB_BANCADA
	var ids: Array = []
	for rid: String in DataDB.repairs:
		ids.append(rid)
	ids.sort_custom(func(a, b): return String(DataDB.repairs[a]["nome"]) < String(DataDB.repairs[b]["nome"]))
	for rid in ids:
		var rep: Dictionary = DataDB.repairs[rid]
		var peca_id := String(rep.get("peca", ""))
		var disp: Array = InventoryManager.available_qualities(peca_id) if peca_id != "" else []
		var req := RepairSystem.requisitos(rid, "")
		var card := UIKit.panel(UIKit.PANEL_MID if req["ok"] else Color("#2C2422"), UIKit.BORDER_DIM, 7)
		var cv := UIKit.vbox(4)
		card.add_child(cv)
		cv.add_child(UIKit.label(String(rep["nome"]), 12, UIKit.CREAM if req["ok"] else UIKit.MUTED, true))
		var detalhe := "%d min  •  " % int(rep["tempo"])
		if peca_id != "":
			detalhe += "Peça: %s (%d em estoque)" % [DataDB.parts[peca_id]["nome"], InventoryManager.part_total(peca_id)]
		else:
			detalhe += "Sem peça necessária"
		cv.add_child(UIKit.label(detalhe, 10, UIKit.MUTED, true))
		if not req["ok"]:
			cv.add_child(UIKit.label("⚠ " + String(req["msg"]), 10, UIKit.RED, true))
		var linha := UIKit.hbox(6)
		cv.add_child(linha)
		if peca_id != "":
			var opt := OptionButton.new()
			opt.add_theme_font_override("font", UIKit.font(10))
			opt.add_theme_font_size_override("font_size", 10)
			opt.custom_minimum_size = Vector2(0, 26)
			if disp.is_empty():
				opt.add_item("Sem estoque", -1)
			else:
				for q in disp:
					var qdata: Dictionary = DataDB.parts[peca_id]["qualidades"][q]
					opt.add_item("%s (R$ %.0f)" % [_nome_qualidade(q), float(qdata["preco"])])
					opt.set_item_metadata(opt.item_count - 1, q)
			linha.add_child(opt)
			_qualidades[rid] = opt
			var esp := Control.new()
			esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			linha.add_child(esp)
		var btn := UIKit.button("EXECUTAR", UIKit.BTN_PRIMARY if req["ok"] else UIKit.BTN_GHOST, 10, 84)
		btn.disabled = not req["ok"] or not na_bancada
		var rid_captured: String = String(rid)
		btn.pressed.connect(func():
			var q := ""
			if _qualidades.has(rid_captured):
				var o: OptionButton = _qualidades[rid_captured]
				q = String(o.get_item_metadata(o.selected)) if o.selected >= 0 and o.get_item_metadata(o.selected) != null else ""
			UIManager.play_sfx("click")
			repair_requested.emit(rid_captured, q, _rescate.button_pressed)
		)
		linha.add_child(btn)
		_rep_box.add_child(card)

func _nome_qualidade(q: String) -> String:
	return String(DataDB.NOME_QUALIDADES.get(q, q))
