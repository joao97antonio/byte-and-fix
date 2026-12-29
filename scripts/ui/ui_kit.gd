class_name UIKit
extends RefCounted
## Conjunto de estilos e fábrica de controles para a identidade visual retro industrial.

const BG_DARK := Color("#171513")
const PANEL_DARK := Color("#231F1C")
const PANEL_MID := Color("#2E2823")
const PANEL_LIGHT := Color("#3A322B")
const WOOD := Color("#5B4230")
const WOOD_LIGHT := Color("#785840")
const BORDER := Color("#6E5B47")
const BORDER_DIM := Color("#4A3F34")
const CREAM := Color("#EAE0C8")
const MUTED := Color("#A89A86")
const AMBER := Color("#E6AA4B")
const GREEN := Color("#84C79A")
const RED := Color("#CB6A56")
const CYAN := Color("#7EB8C6")
const CRT := Color("#8FD4A6")

const BTN_PRIMARY := "primary"
const BTN_NEUTRAL := "neutral"
const BTN_DANGER := "danger"
const BTN_GHOST := "ghost"

static var _font_cache: Dictionary = {}

static func font(tamanho: int = 14) -> SystemFont:
	if _font_cache.has(tamanho):
		return _font_cache[tamanho]
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Noto Sans Mono", "DejaVu Sans Mono", "Consolas", "Liberation Mono"])
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	_font_cache[tamanho] = f
	return f

static func box(bg: Color = PANEL_DARK, border: Color = BORDER, bw: int = 2, pad: int = 8, radius: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_content_margin_all(float(pad))
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	return s

static func panel(bg: Color = PANEL_DARK, border: Color = BORDER, pad: int = 10) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(bg, border, 2, pad))
	return p

static func label(texto: String, tamanho: int = 14, cor: Color = CREAM, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_override("font", font(tamanho))
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.custom_minimum_size = Vector2(0, 0)
	return l

static func title(texto: String, tamanho: int = 15, cor: Color = AMBER) -> Label:
	var l := label(texto.to_upper(), tamanho, cor, false)
	l.add_theme_constant_override("line_spacing", 2)
	return l

static func button(texto: String, estilo: String = BTN_NEUTRAL, tamanho: int = 13, min_w: float = 0.0) -> Button:
	var b := Button.new()
	b.text = texto
	b.add_theme_font_override("font", font(tamanho))
	b.add_theme_font_size_override("font_size", tamanho)
	b.custom_minimum_size = Vector2(min_w, 32.0)
	b.focus_mode = Control.FOCUS_ALL
	var normal := PANEL_LIGHT
	var hover := Color("#4E4338")
	var pressed := Color("#5C4B3A")
	var border := BORDER
	var txt := CREAM
	match estilo:
		BTN_PRIMARY:
			normal = Color("#4A5A44")
			hover = Color("#5C7054")
			pressed = Color("#3B4A36")
			border = GREEN
			txt = CREAM
		BTN_DANGER:
			normal = Color("#5B3A32")
			hover = Color("#72473D")
			pressed = Color("#462B25")
			border = RED
			txt = CREAM
		BTN_GHOST:
			normal = PANEL_DARK
			hover = PANEL_MID
			pressed = PANEL_LIGHT
			border = BORDER_DIM
			txt = MUTED
	b.add_theme_stylebox_override("normal", box(normal, border, 2, 6))
	b.add_theme_stylebox_override("hover", box(hover, AMBER, 2, 6))
	b.add_theme_stylebox_override("pressed", box(pressed, AMBER, 2, 6))
	b.add_theme_stylebox_override("disabled", box(PANEL_DARK, BORDER_DIM, 1, 6))
	b.add_theme_stylebox_override("focus", box(normal, border, 2, 6))
	b.add_theme_color_override("font_color", txt)
	b.add_theme_color_override("font_hover_color", CREAM)
	b.add_theme_color_override("font_pressed_color", AMBER)
	b.add_theme_color_override("font_disabled_color", Color("#6F665C"))
	return b

static func separator(altura: int = 2) -> ColorRect:
	var r := ColorRect.new()
	r.color = BORDER_DIM
	r.custom_minimum_size = Vector2(0, altura)
	return r

static func full_rect(control: Control) -> void:
	control.anchor_left = 0.0
	control.anchor_top = 0.0
	control.anchor_right = 1.0
	control.anchor_bottom = 1.0
	control.offset_left = 0.0
	control.offset_top = 0.0
	control.offset_right = 0.0
	control.offset_bottom = 0.0

static func scroll(conteudo: Control, min_alt: float = 100.0) -> ScrollContainer:
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	sc.custom_minimum_size = Vector2(0, min_alt)
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	conteudo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(conteudo)
	sc.ready.connect(func(): _estilizar_scrollbar(sc), CONNECT_ONE_SHOT)
	return sc

static func _estilizar_scrollbar(sc: ScrollContainer) -> void:
	var bar := sc.get_v_scroll_bar()
	bar.custom_minimum_size.x = 8
	var trilho := StyleBoxFlat.new()
	trilho.bg_color = Color("#1B1916")
	trilho.set_content_margin_all(0)
	bar.add_theme_stylebox_override("scroll", trilho)
	bar.add_theme_stylebox_override("grabber", box(BORDER_DIM, BORDER, 1, 0))
	bar.add_theme_stylebox_override("grabber_highlight", box(AMBER, AMBER, 1, 0))
	bar.add_theme_stylebox_override("grabber_pressed", box(GREEN, GREEN, 1, 0))

static func vbox(sep: int = 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep: int = 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func modal_frame(titulo: String, texto: String) -> Dictionary:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var center := CenterContainer.new()
	dim.add_child(center)
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	var caixa := panel(PANEL_DARK, AMBER, 18)
	caixa.custom_minimum_size = Vector2(520, 0)
	center.add_child(caixa)
	var v := vbox(14)
	caixa.add_child(v)
	v.add_child(title(titulo, 18, AMBER))
	v.add_child(separator())
	v.add_child(label(texto, 14, CREAM))
	var botoes := hbox(10)
	botoes.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(botoes)
	return {"root": dim, "botoes": botoes, "caixa": caixa}
