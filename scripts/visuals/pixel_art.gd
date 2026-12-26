class_name PixelArt
extends RefCounted
## Desenho procedural de pixel art: oficina, gabinete, retratos e ícones.

const INK := Color("#171513")
const DARK := Color("#241F1B")
const STEEL := Color("#4E5154")
const STEEL_LT := Color("#737A7D")
const WOOD := Color("#5B4230")
const WOOD_LT := Color("#7B5A40")
const WALL := Color("#2C2824")
const WALL_LT := Color("#3A342E")
const PCB := Color("#3B5947")
const PCB_LT := Color("#4F735A")
const GOLD := Color("#C99A4E")
const AMBER := Color("#E6AA4B")
const CREAM := Color("#E8DFC8")
const RED := Color("#B85D48")
const GREEN := Color("#84C79A")
const CYAN := Color("#7EB8C6")
const RUST := Color("#8C4A36")
const DUST := Color("#9C9486")

const ICON_MAP := {
	".": null,
	"K": INK, "M": STEEL_LT, "S": STEEL, "W": WOOD_LT,
	"A": AMBER, "G": GREEN, "R": RED, "C": CREAM,
	"B": CYAN, "P": PCB_LT, "Y": GOLD, "D": DARK
}

const ICONS := {
	"eye": [
		"....KKK....",
		"..KKCCCKK..",
		".KCCDKDCCK.",
		"KCCDKKDCCCK",
		"KCDKBBKCDCK",
		"KCCDKKDCCCK",
		".KCCDKDCCK.",
		"..KKCCCKK..",
		"....KKK....",
		"..........."
	],
	"screwdriver": [
		"......KK...",
		".....KMMK..",
		"....KMMK...",
		"...KAAK....",
		"..KAAK.....",
		".KAAK......",
		".KWWK......",
		"..KWWK.....",
		"...KK......",
		"..........."
	],
	"flashlight": [
		"....KKKK...",
		"...KAAAAK..",
		"..KAAKKAAK.",
		".KKKMMMMKK.",
		".KMMKMMKMMK",
		"..KKMMMMKK.",
		"...KMMMMK..",
		"....KMMK...",
		".....KK....",
		"..........."
	],
	"power": [
		"....KKK....",
		"...KRRRK...",
		"..KRRRRRK..",
		"..KRR.KRK..",
		"..KRR.KRK..",
		"...KRRRK...",
		".K. KKK K..",
		".KK.....KK.",
		"..KK...KK..",
		"..........."
	],
	"speaker": [
		"....KK.....",
		"...KMMK....",
		"..KMMMMKK..",
		".KMMMMKMMK.",
		".KMMMMKMMK.",
		"..KMMMMKK..",
		"...KMMK....",
		"....KK.....",
		"...........",
		"..........."
	],
	"usb": [
		"....KKK....",
		"....KCK....",
		"...KMMMK...",
		"..KMMMMMK..",
		".KMMKBBMMK.",
		".KMMKBBMMK.",
		".KMMMMMMMK.",
		"..KKKKKKK..",
		"...........",
		"..........."
	],
	"sata": [
		"..KKK......",
		"..KCK......",
		"..KCKKKKK..",
		"..KBBBBBK..",
		"..KCKKKKK..",
		"..KCK......",
		"..KCKK.....",
		"..KBBK.....",
		"..KKK......",
		"..........."
	],
	"meter": [
		"..KKKKKK...",
		"..KAAAAK...",
		"..KKBBKK...",
		"..KBBBBK...",
		"..KKKKKK...",
		"...KRRK....",
		"..KR..RK...",
		"..K....K...",
		"...........",
		"..........."
	],
	"psu_tester": [
		"..KKKKKKK..",
		"..KGGGGGK..",
		"..KRGRGGK..",
		"..KKKKKKK..",
		"...KMMMK...",
		"...KMMMK...",
		"....KKK....",
		"...........",
		"...........",
		"..........."
	],
	"ram": [
		".KKKKKKKKK.",
		".KPPPPPPPK.",
		".KCKCKCKCK.",
		".KPPPPPPPK.",
		".KYKYKYKYK.",
		".KKKKKKKKK.",
		"...........",
		"...........",
		"...........",
		"..........."
	],
	"thermo": [
		"....KKK....",
		"...KRRRK...",
		"....KRK....",
		"...KRRRK...",
		"..KRRRRRK..",
		"..KRRRRRK..",
		"...KRRRK...",
		"....KKK....",
		"...........",
		"..........."
	],
	"solder": [
		".......KK..",
		"......KAAK.",
		".....KAAK..",
		"....KAAK...",
		"...KMMK....",
		"..KMMK.....",
		".KKKK......",
		".KCCK......",
		".KKKK......",
		"..........."
	],
	"scope": [
		".KKKKKKKKK.",
		".KDDDDDDDK.",
		".KDGDDGDBK.",
		".KDDDDGDBK.",
		".KDDGDDDDK.",
		".KDDDDDDDK.",
		".KKKKKKKKK.",
		"...KMMMK...",
		"..KKKKKKK..",
		"..........."
	],
	"psu": [
		".KKKKKKKKK.",
		".KSSSSSSSK.",
		".KSKKKKKSK.",
		".KSKPPPKKK.",
		".KSKPPPKKK.",
		".KSKKKKKSK.",
		".KSSSSSSSK.",
		".KKKKKKKKK.",
		"...........",
		"..........."
	],
	"gpu": [
		".KKKKKKKKK.",
		".KPPPPPPPK.",
		".KPBYBYBPK.",
		".KPPPPPPPK.",
		".KMMMMMMMK.",
		".KKYKYKYKK.",
		"..K.....K..",
		"...........",
		"...........",
		"..........."
	],
	"storage": [
		".KKKKKKKKK.",
		".KSSSSSSSK.",
		".KSMKMKMSK.",
		".KSSSSSSSK.",
		".KSSSSSSSK.",
		".KYKYKYKYK.",
		".KKKKKKKKK.",
		"...........",
		"...........",
		"..........."
	],
	"mobo": [
		".KKKKKKKKK.",
		".KPPPPPPPK.",
		".KPBPPBPPK.",
		".KPPKKKPPK.",
		".KPPPYPPPK.",
		".KPPKKKPPK.",
		".KPPPPPPPK.",
		".KKKKKKKKK.",
		"...........",
		"..........."
	],
	"fan": [
		"...KKKK....",
		"..KSSSSK...",
		".KSSSSSSK..",
		".KSMMSMSK..",
		".KSMMMMSK..",
		".KSMMSMSK..",
		"..KSSSSK...",
		"...KKKK....",
		"...........",
		"..........."
	],
	"paste": [
		"....KK.....",
		"...KCCK....",
		"..KCCCCK...",
		".KCCCCCCK..",
		"..KCCCCK...",
		"...KCCK....",
		"....KK.....",
		"...........",
		"...........",
		"..........."
	],
	"cable": [
		"....KKKK...",
		"...KRRRK...",
		"..KRR..RK..",
		".KRR....RK.",
		".KR.....RK.",
		"..KRR..RK..",
		"...KRRRK...",
		"....KKKK...",
		"...........",
		"..........."
	],
	"lamp": [
		"....KKKK...",
		"...KAAAKK..",
		"..KAAAAAAK.",
		"...KKKKKK..",
		"....KSSK...",
		"....KSSK...",
		"...KSSSSK..",
		"..KKKKKKKK.",
		"...........",
		"..........."
	],
	"mat": [
		".KKKKKKKKK.",
		".KDDDDDDDK.",
		".KDKKKKKDK.",
		".KDKDDDDDK.",
		".KDKDDDDKDK",
		".KDKKKKKDK.",
		".KDDDDDDDK.",
		".KKKKKKKKK.",
		"...........",
		"..........."
	],
	"bench": [
		".KKKKKKKKK.",
		".KWWWWWWWK.",
		".KKKKKKKKK.",
		"..KWWKWWK..",
		"..KWWKWWK..",
		"..KWWKWWK..",
		".KKK..KKK..",
		"...........",
		"...........",
		"..........."
	],
	"chair": [
		"..KKKKKK...",
		"..KMMMMK...",
		"..KMMMMK...",
		"..KKKKKK...",
		"..KMMMMKK..",
		"..KMMMMMMK.",
		"..KKKKKKKK.",
		"...K....K..",
		"..KK....KK.",
		"..........."
	],
	"sign": [
		".KKKKKKKKK.",
		".KAAAAAAAK.",
		".KAABBBAAAK",
		".KAAAAAAAK.",
		".KKKKKKKKK.",
		"....KSSK...",
		"....KSSK...",
		"....KKKK...",
		"...........",
		"..........."
	],
	"data": [
		".KKKKKKKKK.",
		".KSSSSSSSK.",
		".KSCBBSCSK.",
		".KSCBBSCSK.",
		".KSSSSSSSK.",
		".KSSSSSSSK.",
		".KKKKKKKKK.",
		"...........",
		"...........",
		"..........."
	]
}

static var _tex_cache: Dictionary = {}

static func icon_texture(nome: String, tam: int = 3) -> ImageTexture:
	var key := nome + "|" + str(tam)
	if _tex_cache.has(key):
		return _tex_cache[key]
	var map: Array = ICONS.get(nome, ICONS["mobo"])
	var img := Image.create(11 * tam, 10 * tam, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for r in range(map.size()):
		var linha: String = map[r]
		for c in range(linha.length()):
			var cor: Variant = ICON_MAP.get(linha[c], null)
			if cor != null:
				img.fill_rect(Rect2i(c * tam, r * tam, tam, tam), cor)
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[key] = tex
	return tex

static func px(ci: CanvasItem, x: float, y: float, w: float, h: float, cor: Color) -> void:
	ci.draw_rect(Rect2(x, y, w, h), cor)

static func icon(ci: CanvasItem, nome: String, pos: Vector2, tam: int = 2) -> void:
	var map: Array = ICONS.get(nome, ICONS["mobo"])
	for r in range(map.size()):
		var linha: String = map[r]
		for c in range(linha.length()):
			var cor: Variant = ICON_MAP.get(linha[c], null)
			if cor != null:
				px(ci, pos.x + c * tam, pos.y + r * tam, tam, tam, cor)

static func draw_workshop_bg(ci: CanvasItem, size: Vector2) -> void:
	var w := size.x
	var h := size.y
	# Parede com painéis e iluminação quente
	px(ci, 0, 0, w, h, WALL)
	for y in range(0, int(h), 24):
		px(ci, 0, y, w, 1, Color("#332E29"))
	for x in range(0, int(w), 64):
		px(ci, x, 0, 1, h * 0.68, Color("#26221E"))
	# Faixa superior de madeira e letreiro
	px(ci, 0, 0, w, 40, DARK)
	px(ci, 0, 38, w, 3, WOOD_LT)
	# Janela ao fundo (crepúsculo)
	px(ci, w - 230, 56, 170, 112, INK)
	px(ci, w - 224, 62, 158, 100, Color("#3A4048"))
	px(ci, w - 224, 118, 158, 44, Color("#4B3F38"))
	for i in range(4):
		px(ci, w - 165 + i * 25, 78 + (i % 2) * 18, 10, 14, Color("#E6AA4B"))
	px(ci, w - 146, 62, 4, 100, WOOD)
	px(ci, w - 224, 110, 158, 4, WOOD)
	# Pegboard com ferramentas penduradas
	px(ci, 30, 62, 300, 168, WOOD)
	px(ci, 38, 70, 284, 152, Color("#4A3627"))
	for gx in range(46, 322, 16):
		for gy in range(78, 222, 16):
			px(ci, gx, gy, 2, 2, Color("#5E4634"))
	icon(ci, "screwdriver", Vector2(64, 92), 3)
	icon(ci, "flashlight", Vector2(130, 92), 3)
	icon(ci, "meter", Vector2(200, 88), 3)
	icon(ci, "solder", Vector2(268, 92), 3)
	icon(ci, "ram", Vector2(68, 162), 3)
	icon(ci, "psu", Vector2(140, 158), 3)
	icon(ci, "fan", Vector2(220, 158), 3)
	icon(ci, "cable", Vector2(278, 162), 3)
	# Prateleira com caixas de peças
	px(ci, 360, 150, 210, 8, WOOD_LT)
	px(ci, 360, 158, 210, 4, INK)
	px(ci, 372, 118, 46, 32, Color("#6B5540"))
	px(ci, 376, 122, 38, 6, AMBER)
	px(ci, 430, 124, 54, 26, Color("#4C5B4E"))
	px(ci, 496, 110, 56, 40, Color("#5C4B3F"))
	px(ci, 500, 114, 48, 5, CYAN)
	# CRT de reserva na lateral
	px(ci, 600, 96, 96, 74, DARK)
	px(ci, 608, 104, 80, 54, INK)
	px(ci, 612, 108, 72, 46, Color("#274337"))
	px(ci, 618, 114, 60, 2, Color("#4D7B5E"))
	px(ci, 618, 126, 40, 2, Color("#4D7B5E"))
	px(ci, 642, 170, 12, 10, STEEL)
	px(ci, 624, 180, 48, 6, STEEL)
	# Bancada de madeira
	px(ci, 0, h - 128, w, 12, WOOD_LT)
	px(ci, 0, h - 116, w, 116, WOOD)
	px(ci, 0, h - 116, w, 4, INK)
	for x in range(0, int(w), 96):
		px(ci, x, h - 110, 2, 110, Color("#4B3626"))
	# Luminária de bancada (brilho)
	var lamp_x := w - 110.0
	px(ci, lamp_x + 20, h - 130, 6, 70, STEEL)
	px(ci, lamp_x - 8, h - 200, 62, 20, AMBER)
	px(ci, lamp_x - 4, h - 196, 54, 12, CREAM)
	px(ci, lamp_x - 30, h - 180, 106, 70, Color(1.0, 0.76, 0.42, 0.06))
	# Tapete antiestático se comprado
	if InventoryManager.has_upgrade("tapete"):
		px(ci, 24, h - 104, w - 48, 84, Color("#2E4038"))
		px(ci, 24, h - 104, w - 48, 2, GREEN)
		px(ci, 24, h - 22, w - 48, 2, GREEN)
	# Cabo enrolado e blocos de anotação sobre a mesa
	px(ci, 44, h - 92, 62, 4, RED)
	px(ci, 100, h - 92, 4, 22, RED)
	px(ci, w - 260, h - 96, 48, 36, Color("#D9CFAE"))
	px(ci, w - 254, h - 88, 34, 2, RUST)
	px(ci, w - 254, h - 80, 28, 2, RUST)

static func draw_portrait(ci: CanvasItem, rect: Rect2, seed: int, pal: Dictionary) -> void:
	var u := maxf(2.0, floorf(min(rect.size.x, rect.size.y) / 32.0))
	var ox := rect.position.x + (rect.size.x - 30 * u) / 2.0
	var oy := rect.position.y + (rect.size.y - 30 * u) / 2.0
	var bg := Color(pal.get("fundo", "#3A342E"))
	px(ci, rect.position.x, rect.position.y, rect.size.x, rect.size.y, bg)
	var pele := Color(pal.get("pele", "#D9A87C"))
	var camisa := Color(pal.get("camisa", "#6C8470"))
	var cabelo := Color(pal.get("cabelo", "#3A2B28"))
	# Ombros / camisa
	px(ci, ox + 3 * u, oy + 23 * u, 24 * u, 7 * u, camisa)
	px(ci, ox + 12 * u, oy + 23 * u, 6 * u, 7 * u, INK)
	px(ci, ox + 13 * u, oy + 23 * u, 4 * u, 5 * u, pele)
	# Pescoço e cabeça
	px(ci, ox + 12 * u, oy + 20 * u, 6 * u, 4 * u, pele)
	px(ci, ox + 8 * u, oy + 5 * u, 14 * u, 16 * u, pele)
	px(ci, ox + 7 * u, oy + 8 * u, 1 * u, 9 * u, pele)
	px(ci, ox + 22 * u, oy + 8 * u, 1 * u, 9 * u, pele)
	# Cabelo (varia por seed)
	var estilo := seed % 4
	px(ci, ox + 8 * u, oy + 3 * u, 14 * u, 4 * u, cabelo)
	if estilo == 0:
		px(ci, ox + 7 * u, oy + 5 * u, 3 * u, 10 * u, cabelo)
		px(ci, ox + 20 * u, oy + 5 * u, 3 * u, 10 * u, cabelo)
	elif estilo == 1:
		px(ci, ox + 7 * u, oy + 2 * u, 16 * u, 3 * u, cabelo)
		px(ci, ox + 6 * u, oy + 4 * u, 3 * u, 6 * u, cabelo)
	elif estilo == 2:
		px(ci, ox + 8 * u, oy + 2 * u, 14 * u, 6 * u, cabelo)
		px(ci, ox + 9 * u, oy + 1 * u, 12 * u, 2 * u, cabelo)
	else:
		px(ci, ox + 7 * u, oy + 4 * u, 2 * u, 12 * u, cabelo)
		px(ci, ox + 21 * u, oy + 4 * u, 2 * u, 12 * u, cabelo)
		px(ci, ox + 8 * u, oy + 2 * u, 14 * u, 3 * u, cabelo)
	# Olhos e boca
	px(ci, ox + 11 * u, oy + 11 * u, 2 * u, 2 * u, INK)
	px(ci, ox + 17 * u, oy + 11 * u, 2 * u, 2 * u, INK)
	if seed % 3 == 0:
		px(ci, ox + 10 * u, oy + 10 * u, 4 * u, 1 * u, STEEL)
		px(ci, ox + 16 * u, oy + 10 * u, 4 * u, 1 * u, STEEL)
		px(ci, ox + 14 * u, oy + 11 * u, 2 * u, 1 * u, STEEL)
	px(ci, ox + 13 * u, oy + 17 * u, 4 * u, 1 * u, RUST)
	# Detalhe: barba ou óculos de proteção
	if seed % 5 == 0:
		px(ci, ox + 10 * u, oy + 18 * u, 10 * u, 2 * u, cabelo)

static func pc_hotspots(rect: Rect2) -> Dictionary:
	# Coordenadas relativas normalizadas (0..1) para facilitar escala
	return {
		"psu": Rect2(0.02, 0.04, 0.21, 0.21),
		"storage": Rect2(0.02, 0.30, 0.21, 0.21),
		"fan": Rect2(0.38, 0.09, 0.20, 0.11),
		"cpu": Rect2(0.38, 0.20, 0.20, 0.17),
		"ram": Rect2(0.61, 0.09, 0.22, 0.17),
		"gpu": Rect2(0.31, 0.48, 0.43, 0.18),
		"cables": Rect2(0.27, 0.72, 0.34, 0.16),
		"mobo": Rect2(0.25, 0.03, 0.73, 0.85)
	}

static func hotspot_absoluta(rect: Rect2, id: String) -> Rect2:
	var r: Rect2 = pc_hotspots(rect).get(id, Rect2())
	return Rect2(rect.position.x + r.position.x * rect.size.x,
		rect.position.y + r.position.y * rect.size.y,
		r.size.x * rect.size.x, r.size.y * rect.size.y)

static func componente_em(rect: Rect2, ponto: Vector2, aberto: bool) -> String:
	if not aberto:
		return "case"
	var ordem := ["psu", "storage", "fan", "cpu", "ram", "gpu", "cables", "mobo"]
	for id in ordem:
		if hotspot_absoluta(rect, id).has_point(ponto):
			return id
	return "mobo"

static func draw_pc(ci: CanvasItem, rect: Rect2, marca: String, aberto: bool, ligado: bool,tool: String = "", aplicados: Dictionary = {}) -> void:
	var u := 3.0
	# Gabinete externo
	px(ci, rect.position.x, rect.position.y, rect.size.x, rect.size.y, INK)
	px(ci, rect.position.x + 3, rect.position.y + 3, rect.size.x - 6, rect.size.y - 6, STEEL)
	px(ci, rect.position.x + 3, rect.position.y + 3, rect.size.x - 6, 8, STEEL_LT)
	px(ci, rect.position.x + 3, rect.position.y + rect.size.y - 12, rect.size.x - 6, 9, DARK)

	if not aberto:
		# Painel lateral fechado com grades e adesivo
		px(ci, rect.position.x + 14, rect.position.y + 22, rect.size.x - 28, rect.size.y - 44, Color("#43474A"))
		px(ci, rect.position.x + 18, rect.position.y + 26, rect.size.x - 36, 4, STEEL_LT)
		for i in range(8):
			px(ci, rect.position.x + 28, rect.position.y + 52 + i * 14, rect.size.x - 56, 4, DARK)
		px(ci, rect.position.x + 30, rect.position.y + rect.size.y - 80, 140, 40, Color("#C8B994"))
		px(ci, rect.position.x + 36, rect.position.y + rect.size.y - 72, 128, 3, INK)
		px(ci, rect.position.x + 36, rect.position.y + rect.size.y - 62, 90, 3, INK)
		px(ci, rect.position.x + 36, rect.position.y + rect.size.y - 52, 108, 3, INK)
		var led := GREEN if ligado else RUST
		px(ci, rect.position.x + rect.size.x - 38, rect.position.y + 40, 12, 12, led)
		return

	# Interior aberto
	px(ci, rect.position.x + 8, rect.position.y + 12, rect.size.x - 16, rect.size.y - 24, DARK)
	# Fonte (PSU)
	var r_psu := hotspot_absoluta(rect, "psu")
	px(ci, r_psu.position.x, r_psu.position.y, r_psu.size.x, r_psu.size.y, STEEL)
	px(ci, r_psu.position.x + 4, r_psu.position.y + 4, r_psu.size.x - 8, r_psu.size.y - 8, Color("#3A3E42"))
	px(ci, r_psu.position.x + 12, r_psu.position.y + 12, 34, 34, INK)
	px(ci, r_psu.position.x + 16, r_psu.position.y + 16, 26, 26, STEEL_LT)
	px(ci, r_psu.position.x + 56, r_psu.position.y + 12, 30, 12, GOLD)
	px(ci, r_psu.position.x + 56, r_psu.position.y + 30, 24, 8, RED)
	# Drive de armazenamento
	var r_st := hotspot_absoluta(rect, "storage")
	px(ci, r_st.position.x, r_st.position.y, r_st.size.x, r_st.size.y, STEEL_LT)
	px(ci, r_st.position.x + 4, r_st.position.y + 4, r_st.size.x - 8, r_st.size.y - 8, Color("#5E6469"))
	px(ci, r_st.position.x + 10, r_st.position.y + 10, 30, 16, CREAM)
	px(ci, r_st.position.x + 54, r_st.position.y + 28, 40, 6, GOLD)
	# Placa-mãe
	var r_mb := hotspot_absoluta(rect, "mobo")
	px(ci, r_mb.position.x, r_mb.position.y, r_mb.size.x, r_mb.size.y, PCB)
	for i in range(10):
		px(ci, r_mb.position.x + 16, r_mb.position.y + 20 + i * 18, r_mb.size.x - 32, 1, PCB_LT)
	for i in range(6):
		px(ci, r_mb.position.x + 30 + i * 50, r_mb.position.y + 12, 1, r_mb.size.y - 24, PCB_LT)
	# Conector ATX (parte da mobo, próximo à fonte)
	px(ci, r_mb.position.x + 6, r_mb.position.y + 14, 22, 52, INK)
	for i in range(8):
		px(ci, r_mb.position.x + 10, r_mb.position.y + 18 + i * 6, 14, 3, GOLD)
	# Fan de CPU
	var r_fan := hotspot_absoluta(rect, "fan")
	px(ci, r_fan.position.x, r_fan.position.y, r_fan.size.x, r_fan.size.y, INK)
	px(ci, r_fan.position.x + 4, r_fan.position.y + 4, r_fan.size.x - 8, r_fan.size.y - 8, STEEL)
	_draw_fan_blades(ci, r_fan.get_center(), minf(r_fan.size.x, r_fan.size.y) * 0.32, 4, false)
	# Dissipador / CPU
	var r_cpu := hotspot_absoluta(rect, "cpu")
	px(ci, r_cpu.position.x, r_cpu.position.y, r_cpu.size.x, r_cpu.size.y, STEEL_LT)
	for i in range(6):
		px(ci, r_cpu.position.x + 6, r_cpu.position.y + 6 + i * 8, r_cpu.size.x - 12, 3, STEEL)
	px(ci, r_cpu.position.x + 16, r_cpu.position.y + r_cpu.size.y - 10, r_cpu.size.x - 32, 7, GOLD)
	# RAM
	var r_ram := hotspot_absoluta(rect, "ram")
	for i in range(2):
		var y := r_ram.position.y + 8 + i * 26
		px(ci, r_ram.position.x, y, r_ram.size.x, 8, INK)
		px(ci, r_ram.position.x + 4, y - 8, r_ram.size.x - 8, 12, PCB_LT)
		for j in range(7):
			px(ci, r_ram.position.x + 10 + j * 16, y - 5, 9, 5, GOLD)
	# GPU
	var r_gpu := hotspot_absoluta(rect, "gpu")
	px(ci, r_gpu.position.x, r_gpu.position.y, r_gpu.size.x, r_gpu.size.y, INK)
	px(ci, r_gpu.position.x + 3, r_gpu.position.y + 3, r_gpu.size.x - 6, r_gpu.size.y - 6, PCB_LT)
	px(ci, r_gpu.position.x + 10, r_gpu.position.y + 10, r_gpu.size.x - 20, 14, STEEL)
	_draw_fan_blades(ci, r_gpu.position + Vector2(46, 38), 13, 3, false)
	_draw_fan_blades(ci, r_gpu.position + Vector2(96, 38), 13, 3, false)
	px(ci, r_gpu.position.x + 24, r_gpu.position.y + r_gpu.size.y - 4, 40, 4, GOLD)
	# Cabos
	var r_cab := hotspot_absoluta(rect, "cables")
	px(ci, r_cab.position.x + 10, r_cab.position.y + 14, r_cab.size.x - 20, 6, RED)
	px(ci, r_cab.position.x + 20, r_cab.position.y + 24, r_cab.size.x - 30, 5, AMBER)
	px(ci, r_st.position.x + r_st.size.x - 6, r_st.position.y + 30, r_cab.position.x - (r_st.position.x + r_st.size.x) + 20, 6, RED)
	# Ventoinha traseira do gabinete
	_draw_fan_blades(ci, rect.position + Vector2(rect.size.x - 34, rect.size.y - 46), 20, 4, false)

	# Marcas visuais dinâmicas conforme a falha
	match marca:
		"poeira":
			for i in range(22):
				var dx := r_cpu.position.x + float((i * 37) % int(r_cpu.size.x))
				var dy := r_cpu.position.y + float((i * 19) % int(r_cpu.size.y))
				px(ci, dx, dy, 5, 3, DUST)
			for i in range(12):
				px(ci, rect.position.x + 12 + float((i * 41) % 40), rect.position.y + 40 + float(i * 17), 8, 4, DUST)
		"capacitores":
			for i in range(3):
				var cx := r_cpu.position.x + r_cpu.size.x + 14 + i * 16
				var cy := r_cpu.position.y + 6
				px(ci, cx, cy, 10, 16, STEEL_LT)
				px(ci, cx + 2, cy - 4, 6, 5, RUST)
				px(ci, cx + 3, cy + 16, 4, 3, Color("#6E462F"))
		"cabo_solto":
			px(ci, r_st.position.x + r_st.size.x - 4, r_st.position.y + 22, 24, 8, INK)
			px(ci, r_st.position.x + r_st.size.x + 4, r_st.position.y + 34, 26, 7, RED)
		"ram_torta":
			px(ci, r_ram.position.x + 18, r_ram.position.y - 5, r_ram.size.x - 30, 5, CREAM)
			px(ci, r_ram.position.x + 22, r_ram.position.y - 3, 28, 2, RUST)
		"fan_quebrada":
			px(ci, r_fan.position.x + 8, r_fan.position.y + 24, 10, 4, RUST)
			_draw_fan_blades(ci, r_fan.get_center(), minf(r_fan.size.x, r_fan.size.y) * 0.30, 3, true)
		"solda_fria":
			for i in range(8):
				px(ci, r_mb.position.x + 10, r_mb.position.y + 18 + i * 6, 8, 3, GOLD)
			px(ci, r_mb.position.x + 14, r_mb.position.y + 36, 4, 4, RUST)
		_:
			pass

	# Destaque do componente sob o cursor / ferramenta selecionada
	if tool != "" and aplicados.has(tool):
		var alvos: Array = aplicados[tool]
		for id in alvos:
			if id == "all":
				continue
			var hr := hotspot_absoluta(rect, id)
			px(ci, hr.position.x, hr.position.y, hr.size.x, 2, AMBER)
			px(ci, hr.position.x, hr.position.y + hr.size.y - 2, hr.size.x, 2, AMBER)
			px(ci, hr.position.x, hr.position.y, 2, hr.size.y, AMBER)
			px(ci, hr.position.x + hr.size.x - 2, hr.position.y, 2, hr.size.y, AMBER)
	# LED de energia
	px(ci, rect.position.x + rect.size.x - 30, rect.position.y + 22, 8, 8, GREEN if ligado else RUST)

static func _draw_fan_blades(ci: CanvasItem, centro: Vector2, raio: float, _n: int, quebrada: bool) -> void:
	px(ci, centro.x - raio, centro.y - raio, raio * 2, raio * 2, INK)
	px(ci, centro.x - raio + 3, centro.y - raio + 3, raio * 2 - 6, raio * 2 - 6, STEEL)
	for ang in [0.0, PI * 0.5, PI, PI * 1.5]:
		if quebrada and is_equal_approx(ang, PI * 0.5):
			continue
		var p := Vector2(cos(ang), sin(ang)) * (raio * 0.65)
		px(ci, centro.x + p.x - 4, centro.y + p.y - 4, 8, 8, STEEL_LT)
	px(ci, centro.x - 5, centro.y - 5, 10, 10, DARK)
