class_name ResultPanel
extends CanvasLayer
## Reação do cliente, pagamento recebido e variação de reputação.

func _ready() -> void:
	layer = 10
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.size = get_viewport().get_visible_rect().size
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	root.add_child(dim)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	root.add_child(center)
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	var caixa := UIKit.panel(UIKit.PANEL_DARK, UIKit.AMBER, 20)
	caixa.custom_minimum_size = Vector2(500, 0)
	center.add_child(caixa)
	var v := UIKit.vbox(12)
	caixa.add_child(v)
	var res: Dictionary = GameManager.last_result
	var cliente := String(GameManager.current_case.get("nome_cliente", "Cliente"))
	var cor := UIKit.GREEN if bool(res.get("satisfeito", false)) else UIKit.RED
	v.add_child(UIKit.title("RESULTADO DO ATENDIMENTO", 17, cor))
	v.add_child(UIKit.separator())
	v.add_child(UIKit.label("\"%s\"\n— %s" % [String(res.get("comentario", "")), cliente], 13, UIKit.CREAM, true))
	v.add_child(UIKit.separator())
	var rep: float = float(res.get("reputacao", 0.0))
	v.add_child(UIKit.label("Avaliação: %s" % String(res.get("avaliacao", "")), 12, UIKit.MUTED, true))
	if res.has("hipotese_correta"):
		var fault: Dictionary = DataDB.faults.get(String(res.get("hipotese", "")), {})
		var nome_falha := String(fault.get("nome_curto", fault.get("nome", "Falha desconhecida")))
		var cor_diag: Color = UIKit.GREEN if bool(res["hipotese_correta"]) else UIKit.RED
		var texto_diag := "Diagnóstico anotado: %s — incorreto (-1,0 ★)" % nome_falha
		if bool(res["hipotese_correta"]):
			texto_diag = "Diagnóstico anotado: %s — correto (+2,0 ★)" % nome_falha
		v.add_child(UIKit.label(texto_diag, 11, cor_diag, true))
	var dados := UIKit.panel(UIKit.PANEL_MID, UIKit.BORDER_DIM, 10)
	v.add_child(dados)
	var dv := UIKit.hbox(24)
	dv.alignment = BoxContainer.ALIGNMENT_CENTER
	dados.add_child(dv)
	dv.add_child(UIKit.label("RECEBIDO\nR$ %.0f" % float(res.get("pagamento", 0.0)), 18, UIKit.GREEN, false))
	dv.add_child(UIKit.label("REPUTAÇÃO\n%+.1f ★" % rep, 18, UIKit.GREEN if rep >= 0 else UIKit.RED, false))
	var btn := UIKit.button("PRÓXIMO CLIENTE  ▶", UIKit.BTN_PRIMARY, 14, 240)
	btn.pressed.connect(func():
		UIManager.play_sfx("click")
		queue_free()
		GameManager.proximo_cliente()
	)
	v.add_child(btn)
