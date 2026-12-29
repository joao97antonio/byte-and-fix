extends Node
## Troca de telas, notificações, modais e efeitos sonoros procedurais.

signal screen_changed(phase: String)

var SCREEN_PATHS := {
	"MENU": "res://scenes/MainMenu.tscn",
	"WORKSHOP": "res://scenes/Workshop.tscn",
	"SHOP": "res://scenes/Shop.tscn",
	"INVENTORY": "res://scenes/Inventory.tscn",
	"FINANCE": "res://scenes/Finance.tscn",
	"REPORT": "res://scenes/Report.tscn",
	"PREP": "res://scenes/Shop.tscn",
	"GAME_OVER": "res://scenes/GameOver.tscn"
}

var host: Control = null
var current_screen: Control = null
var _toast_layer: CanvasLayer = null
var _modal_layer: CanvasLayer = null
var _sfx_player: AudioStreamPlayer = null
var _sounds: Dictionary = {}

func _ready() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.volume_db = -14.0
	add_child(_sfx_player)
	_sounds["click"] = _gerar_wav(660.0, 0.045, 0.25)
	_sounds["ok"] = _gerar_wav(880.0, 0.12, 0.30)
	_sounds["error"] = _gerar_wav(190.0, 0.16, 0.30)
	_sounds["beep"] = _gerar_wav(1040.0, 0.07, 0.22)
	_sounds["cash"] = _gerar_wav(520.0, 0.10, 0.28)
	GameManager.phase_changed.connect(_on_phase_changed)

func _on_phase_changed(phase: String) -> void:
	change_screen(phase)

func registrar_host(control: Control) -> void:
	host = control
	_toast_layer = CanvasLayer.new()
	_toast_layer.layer = 20
	add_child(_toast_layer)
	_modal_layer = CanvasLayer.new()
	_modal_layer.layer = 30
	add_child(_modal_layer)

func change_screen(phase: String) -> void:
	if host == null:
		return
	var path: String = SCREEN_PATHS.get(phase, "")
	if path == "":
		return
	var packed: PackedScene = load(path)
	if packed == null:
		push_error("UIManager: não foi possível carregar " + path)
		return
	_fechar_modal()
	for child in host.get_children():
		child.queue_free()
	current_screen = packed.instantiate()
	host.add_child(current_screen)
	screen_changed.emit(phase)

func toast(texto: String, tipo: String = "info") -> void:
	if _toast_layer == null:
		return
	var cores := {"info": UIKit.CREAM, "ok": UIKit.GREEN, "erro": UIKit.RED, "aviso": UIKit.AMBER}
	var caixa := PanelContainer.new()
	caixa.modulate = Color(1, 1, 1, 1)
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = UIKit.PANEL_DARK
	estilo.border_color = cores.get(tipo, UIKit.CREAM)
	estilo.set_border_width_all(2)
	estilo.set_content_margin_all(10)
	caixa.add_theme_stylebox_override("panel", estilo)
	var lbl := Label.new()
	lbl.text = texto
	lbl.add_theme_font_override("font", UIKit.font(14))
	lbl.add_theme_color_override("font_color", cores.get(tipo, UIKit.CREAM))
	caixa.add_child(lbl)
	_toast_layer.add_child(caixa)
	var viewport := get_viewport().get_visible_rect().size
	caixa.position = Vector2((viewport.x - caixa.size.x) / 2.0, 66.0)
	var tween := create_tween()
	tween.tween_interval(2.6)
	tween.tween_property(caixa, "modulate:a", 0.0, 0.35)
	tween.tween_callback(caixa.queue_free)

func show_info(titulo: String, texto: String) -> void:
	_fechar_modal()
	var modal := UIKit.modal_frame(titulo, texto)
	var btn := UIKit.button("ENTENDI", UIKit.BTN_PRIMARY)
	btn.pressed.connect(func():
		play_sfx("click")
		_fechar_modal()
	)
	modal.botoes.add_child(btn)
	_modal_layer.add_child(modal.root)
	modal.root.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.root.size = get_viewport().get_visible_rect().size

func confirmar(titulo: String, texto: String, ao_confirmar: Callable) -> void:
	_fechar_modal()
	var modal := UIKit.modal_frame(titulo, texto)
	var btn_sim := UIKit.button("CONFIRMAR", UIKit.BTN_DANGER)
	var btn_nao := UIKit.button("CANCELAR", UIKit.BTN_NEUTRAL)
	btn_sim.pressed.connect(func():
		play_sfx("click")
		_fechar_modal()
		ao_confirmar.call()
	)
	btn_nao.pressed.connect(func():
		play_sfx("click")
		_fechar_modal()
	)
	modal.botoes.add_child(btn_nao)
	modal.botoes.add_child(btn_sim)
	_modal_layer.add_child(modal.root)
	modal.root.set_anchors_preset(Control.PRESET_FULL_RECT)
	modal.root.size = get_viewport().get_visible_rect().size

func _fechar_modal() -> void:
	if _modal_layer == null:
		return
	for c in _modal_layer.get_children():
		c.queue_free()

func play_sfx(nome: String) -> void:
	if _sfx_player == null or not _sounds.has(nome):
		return
	_sfx_player.stream = _sounds[nome]
	_sfx_player.play()

func _gerar_wav(freq: float, dur: float, amp: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in range(n):
		var t := float(i) / float(rate)
		var env: float = 1.0 - (float(i) / float(n))
		var val := int(sin(TAU * freq * t) * amp * env * 32767.0)
		data.encode_s16(i * 2, val)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav
