extends Control
## Tela de encerramento (falência, perda de reputação ou vitória).

func _ready() -> void:
	var bg := MenuBackground.new()
	add_child(bg)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	var caixa := UIKit.panel(UIKit.PANEL_DARK, UIKit.AMBER if GameManager.game_over_reason == "vitoria" else UIKit.RED, 24)
	caixa.custom_minimum_size = Vector2(640, 0)
	center.add_child(caixa)
	var v := UIKit.vbox(14)
	caixa.add_child(v)
	var cor := UIKit.GREEN if GameManager.game_over_reason == "vitoria" else UIKit.RED
	v.add_child(UIKit.label("BYTE & FIX", 28, UIKit.AMBER, false))
	v.add_child(UIKit.title(GameManager.game_over_titulo, 22, cor))
	v.add_child(UIKit.separator())
	var desc := UIKit.label(GameManager.game_over_descricao, 13, UIKit.CREAM, true)
	v.add_child(UIKit.scroll(desc, 78.0))
	v.add_child(UIKit.separator())
	var stats: Dictionary = GameManager.state.get("stats", {})
	v.add_child(UIKit.label("Dias de operação: %d" % int(GameManager.state.get("day", 1)), 12, UIKit.CREAM))
	v.add_child(UIKit.label("Clientes atendidos: %d  |  Serviços corretos: %d  |  Falhas: %d" % [
		int(stats.get("customers", 0)), int(stats.get("jobs_ok", 0)), int(stats.get("jobs_bad", 0))
	], 11, UIKit.CREAM))
	v.add_child(UIKit.label("Receita total: R$ %.0f  |  Despesas: R$ %.0f" % [
		float(stats.get("revenue", 0.0)), float(stats.get("expenses", 0.0))
	], 11, UIKit.MUTED))
	v.add_child(UIKit.separator())
	var botoes := UIKit.hbox(10)
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(botoes)
	if GameManager.game_over_reason == "vitoria":
		var b_cont := UIKit.button("CONTINUAR EXPEDIENTE", UIKit.BTN_PRIMARY, 14, 230)
		b_cont.pressed.connect(func(): UIManager.play_sfx("ok"); GameManager.continuar_apos_vitoria())
		botoes.add_child(b_cont)
	var b_novo := UIKit.button("NOVO JOGO", UIKit.BTN_PRIMARY if GameManager.game_over_reason != "vitoria" else UIKit.BTN_NEUTRAL, 14, 180)
	var b_menu := UIKit.button("MENU PRINCIPAL", UIKit.BTN_GHOST, 13, 180)
	b_novo.pressed.connect(func(): UIManager.play_sfx("ok"); GameManager.novo_jogo())
	b_menu.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.ir_para(GameManager.PHASE_MENU))
	botoes.add_child(b_novo)
	botoes.add_child(b_menu)

class MenuBackground extends Control:
	func _draw() -> void:
		PixelArt.draw_workshop_bg(self, size)
		draw_rect(Rect2(0, 0, size.x, size.y), Color(0.05, 0.04, 0.03, 0.55))
