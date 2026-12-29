class_name BenchPanel
extends PanelContainer
## Bancada: gabinete interativo e prateleira de ferramentas.

class PCView extends Control:
	var tool_id: String = ""
	var on_select: Callable = Callable()
	var on_hover: Callable = Callable()
	var _hover_comp: String = ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func pc_rect() -> Rect2:
		var pw := minf(900.0, size.x - 24.0)
		var ph := minf(pw * 0.58, size.y - 28.0)
		pw = ph / 0.58 if ph < pw * 0.58 else pw
		return Rect2((size.x - pw) / 2.0, 14.0, pw, ph)

	func _draw() -> void:
		PixelArt.draw_workshop_bg(self, size)
		var rect := pc_rect()
		var alvos := {}
		if tool_id != "" and DataDB.tools.has(tool_id):
			var d: Dictionary = DataDB.tools[tool_id]
			var alvo := String(d.get("alvo", "qualquer"))
			if bool(d.get("global", false)):
				alvos[tool_id] = ["all"]
			else:
				alvos[tool_id] = d.get("alvos_validos", [alvo])
		var marca := DiagnosticSystem.marca_visual() if not DiagnosticSystem.caso.is_empty() else "nenhuma"
		var ligado := GameManager.caso_resolvido or DiagnosticSystem.aberto
		PixelArt.draw_pc(self, rect, marca, DiagnosticSystem.aberto, ligado, tool_id, alvos)
		if _hover_comp != "" and DiagnosticSystem.aberto:
			var hr := PixelArt.hotspot_absoluta(rect, _hover_comp)
			draw_rect(hr, Color(1.0, 0.8, 0.4, 0.09))
			draw_rect(Rect2(hr.position, Vector2(hr.size.x, 2)), UIKit.AMBER)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseMotion:
			var comp := PixelArt.componente_em(pc_rect(), position + (event as InputEventMouseMotion).position, DiagnosticSystem.aberto)
			if comp != _hover_comp:
				_hover_comp = comp
				queue_redraw()
				on_hover.call(comp)
		elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).pressed:
			var comp := PixelArt.componente_em(pc_rect(), position + (event as InputEventMouseButton).position, DiagnosticSystem.aberto)
			on_select.call(comp)

var _pc: PCView
var _lbl_status: Label
var _lbl_hint: Label
var _shelf: GridContainer
var _tool_buttons: Dictionary = {}
var selected_tool: String = "power_on"

func _ready() -> void:
	add_theme_stylebox_override("panel", UIKit.box(UIKit.PANEL_DARK, UIKit.BORDER, 2, 10))
	custom_minimum_size = Vector2(480, 0)
	var v := UIKit.vbox(8)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(v)
	var cab := UIKit.hbox(10)
	v.add_child(cab)
	cab.add_child(UIKit.title("BANCADA DE DIAGNÓSTICO", 14))
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(esp)
	_lbl_status = UIKit.label("", 11, UIKit.AMBER)
	cab.add_child(_lbl_status)

	_pc = PCView.new()
	_pc.custom_minimum_size = Vector2(460, 280)
	_pc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_pc.on_select = _ao_clicar_pc
	_pc.on_hover = _ao_hover_pc
	v.add_child(_pc)

	v.add_child(UIKit.separator())
	v.add_child(UIKit.title("PRATELEIRA DE FERRAMENTAS", 12, UIKit.CYAN))
	_shelf = GridContainer.new()
	_shelf.columns = 4
	_shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shelf.add_theme_constant_override("h_separation", 6)
	_shelf.add_theme_constant_override("v_separation", 6)
	v.add_child(_shelf)
	_lbl_hint = UIKit.label("", 11, UIKit.MUTED, true)
	v.add_child(UIKit.scroll(_lbl_hint, 36.0))

	GameManager.customer_changed.connect(_on_caso)
	GameManager.subphase_changed.connect(_on_subphase)
	DiagnosticSystem.case_started.connect(_on_subphase)
	DiagnosticSystem.finding_added.connect(_on_finding)
	InventoryManager.inventory_changed.connect(_montar_prateleira)
	_montar_prateleira()
	_atualizar_status()

func _exit_tree() -> void:
	_disconnect(GameManager.customer_changed, _on_caso)
	_disconnect(GameManager.subphase_changed, _on_subphase)
	_disconnect(DiagnosticSystem.case_started, _on_subphase)
	_disconnect(DiagnosticSystem.finding_added, _on_finding)
	_disconnect(InventoryManager.inventory_changed, _montar_prateleira)

func _disconnect(sgn: Signal, func_ref: Callable) -> void:
	if sgn.is_connected(func_ref):
		sgn.disconnect(func_ref)

func _on_caso(_c: Dictionary) -> void:
	selected_tool = "power_on"
	_atualizar_status()
	_pc.queue_redraw()

func _on_subphase(_s: String = "") -> void:
	_atualizar_status()
	_pc.queue_redraw()

func _on_finding(_e: Dictionary) -> void:
	_pc.queue_redraw()
	_atualizar_status()

func _montar_prateleira(_arg: Variant = null) -> void:
	if _shelf == null:
		return
	for c in _shelf.get_children():
		c.queue_free()
	_tool_buttons.clear()
	var apelidos := {
		"power_on": "Teste POST", "screwdriver": "Chave Philips", "inspection": "Inspeção",
		"flashlight": "Lanterna", "post_speaker": "Beeper POST", "diag_usb": "Pen Drive",
		"multimeter": "Multímetro", "psu_tester": "Testa Fonte", "sata_adapter": "Adapt. SATA",
		"ram_tester": "Testa RAM", "thermal_monitor": "Monitor Térmico",
		"soldering": "Estação Solda", "advanced_diag": "Analisador"
	}
	var ordem := ["power_on", "screwdriver", "inspection", "flashlight", "post_speaker", "diag_usb",
		"multimeter", "psu_tester", "sata_adapter", "ram_tester", "thermal_monitor", "soldering", "advanced_diag"]
	for tid in ordem:
		if not InventoryManager.has_tool(tid):
			continue
		var d: Dictionary = DataDB.tools[tid]
		var b := UIKit.button("%s\n%d min" % [String(apelidos.get(tid, d["nome"])), int(d["tempo"])], UIKit.BTN_NEUTRAL, 10)
		b.icon = PixelArt.icon_texture(String(d.get("icone", "mobo")), 3)
		b.custom_minimum_size = Vector2(104, 48)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = "%s\n%s\nAlvo ideal: %s" % [d["nome"], d["descricao"], DataDB.nome_componente(String(d["alvo"])) if String(d["alvo"]) != "qualquer" else "Qualquer componente"]
		b.pressed.connect(func(): _selecionar_ferramenta(tid))
		_shelf.add_child(b)
		_tool_buttons[tid] = b
	if not InventoryManager.has_tool(selected_tool):
		selected_tool = "inspection"
	_selecionar_ferramenta(selected_tool)

func _selecionar_ferramenta(tid: String) -> void:
	selected_tool = tid
	_pc.tool_id = tid
	for k: String in _tool_buttons:
		var b: Button = _tool_buttons[k]
		if k == tid:
			b.add_theme_stylebox_override("normal", UIKit.box(Color("#5A4A32"), UIKit.AMBER, 2, 6))
		else:
			b.remove_theme_stylebox_override("normal")
	var d: Dictionary = DataDB.tools.get(tid, {})
	_lbl_hint.text = "%s — %s" % [String(d.get("nome", "")), String(d.get("dica", ""))]
	_pc.queue_redraw()
	UIManager.play_sfx("click")

func _ao_hover_pc(comp: String) -> void:
	if comp == "case":
		_lbl_status.text = "GABINETE FECHADO"
	elif comp != "":
		_lbl_status.text = "ALVO: " + DataDB.nome_componente(comp).to_upper()
	else:
		_atualizar_status()

func _atualizar_status() -> void:
	if _lbl_status == null:
		return
	if GameManager.current_case.is_empty():
		_lbl_status.text = "AGUARDANDO CLIENTE"
	elif DiagnosticSystem.aberto:
		_lbl_status.text = "GABINETE ABERTO"
	else:
		_lbl_status.text = "GABINETE FECHADO"

func _ao_clicar_pc(comp: String) -> void:
	UIManager.play_sfx("click")
	if GameManager.subphase != GameManager.SUB_BANCADA or GameManager.current_case.is_empty():
		UIManager.toast("Leve o cliente à bancada antes de examinar a máquina.", "aviso")
		return
	if selected_tool == "":
		UIManager.toast("Selecione uma ferramenta na prateleira.", "aviso")
		return
	var res := DiagnosticSystem.aplicar(selected_tool, comp)
	if not bool(res["ok"]):
		UIManager.toast(String(res["msg"]), "aviso")
		return
	UIManager.play_sfx("beep")
	UIManager.toast(String(res["msg"]), "info")
	_atualizar_status()
	_pc.queue_redraw()
	if GameManager.minutes_left <= 0:
		UIManager.toast("Fim do expediente! Encerre o dia no botão do topo.", "aviso")
