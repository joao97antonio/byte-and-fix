extends Control
## Tela principal da oficina: balcão, bancada e laudo.

var _notebook: NotebookPanel
var _customer: CustomerPanel
var _bench: BenchPanel
var _columns: HBoxContainer
var _compact_stack: VBoxContainer
var _compact_header: HBoxContainer
var _bench_scroll: ScrollContainer
var _margin: MarginContainer

func _ready() -> void:
	var root := UIKit.vbox(0)
	add_child(root)
	UIKit.full_rect(root)
	root.add_child(HudBar.new())
	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 10)
	margem.add_theme_constant_override("margin_right", 10)
	margem.add_theme_constant_override("margin_top", 8)
	margem.add_theme_constant_override("margin_bottom", 10)
	margem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(margem)
	_margin = margem
	var colunas := UIKit.hbox(10)
	colunas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colunas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margem.add_child(colunas)
	_columns = colunas
	_customer = CustomerPanel.new()
	_customer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_customer.size_flags_stretch_ratio = 1.05
	colunas.add_child(_customer)
	_bench = BenchPanel.new()
	_bench.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bench.size_flags_stretch_ratio = 1.8
	colunas.add_child(_bench)
	_notebook = NotebookPanel.new()
	_notebook.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notebook.size_flags_stretch_ratio = 1.15
	colunas.add_child(_notebook)
	_notebook.repair_requested.connect(_ao_solicitar_reparo)
	_compact_stack = UIKit.vbox(8)
	_compact_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_compact_stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_compact_header = UIKit.hbox(8)
	_compact_header.custom_minimum_size.y = 244
	_compact_header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bench_scroll = ScrollContainer.new()
	_bench_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_bench_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_bench_scroll.custom_minimum_size = Vector2(0, 320)
	_bench_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bench_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_compact_stack.add_child(_compact_header)
	get_viewport().size_changed.connect(_organizar_layout)
	_organizar_layout()

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_organizar_layout):
		get_viewport().size_changed.disconnect(_organizar_layout)

func _organizar_layout() -> void:
	if _margin == null:
		return
	var compacto := get_viewport_rect().size.x < 1160.0
	if compacto and _columns.get_parent() == _margin:
		_margin.remove_child(_columns)
		_margin.add_child(_compact_stack)
		_columns.remove_child(_customer)
		_columns.remove_child(_bench)
		_columns.remove_child(_notebook)
		_compact_header.add_child(_customer)
		_compact_header.add_child(_notebook)
		_bench_scroll.add_child(_bench)
		_compact_stack.add_child(_bench_scroll)
	elif not compacto and _compact_stack.get_parent() == _margin:
		_compact_header.remove_child(_customer)
		_compact_header.remove_child(_notebook)
		_bench_scroll.remove_child(_bench)
		_compact_stack.remove_child(_bench_scroll)
		_columns.add_child(_customer)
		_columns.add_child(_bench)
		_columns.add_child(_notebook)
		_margin.remove_child(_compact_stack)
		_margin.add_child(_columns)

func _ao_solicitar_reparo(repair_id: String, qualidade: String, resgatar: bool) -> void:
	var res := RepairSystem.executar(repair_id, qualidade, resgatar)
	if not bool(res["ok"]):
		UIManager.toast(String(res["msg"]), "erro")
		return
	if bool(res["correto"]):
		UIManager.play_sfx("ok")
		var checkout := CheckoutPanel.new()
		add_child(checkout)
		checkout.concluido.connect(_show_resultado)
		checkout.abrir(repair_id, qualidade, resgatar)
		return
	UIManager.play_sfx("error")
	UIManager.confirmar(
		"REPARO SEM EFEITO",
		String(res["msg"]) + "\n\nO cliente está impaciente. Deseja encerrar cobrando apenas a taxa de diagnóstico (se aplicável)?\nAo cancelar, você poderá tentar outro reparo.",
		func():
			GameManager.definir_resultado_e_avancar(0.0, false, repair_id, qualidade, resgatar)
			_show_resultado()
	)

func _show_resultado() -> void:
	var painel := ResultPanel.new()
	add_child(painel)
