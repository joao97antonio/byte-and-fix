extends Control
## Tela principal da oficina: balcão, bancada e laudo.

var _notebook: NotebookPanel

func _ready() -> void:
	var root := UIKit.vbox(0)
	add_child(root)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(HudBar.new())
	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 10)
	margem.add_theme_constant_override("margin_right", 10)
	margem.add_theme_constant_override("margin_top", 8)
	margem.add_theme_constant_override("margin_bottom", 10)
	margem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(margem)
	var colunas := UIKit.hbox(10)
	colunas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colunas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margem.add_child(colunas)
	colunas.add_child(CustomerPanel.new())
	var bench := BenchPanel.new()
	bench.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colunas.add_child(bench)
	_notebook = NotebookPanel.new()
	colunas.add_child(_notebook)
	_notebook.repair_requested.connect(_ao_solicitar_reparo)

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
