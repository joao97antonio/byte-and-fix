extends Control
## Tela inicial com letreiro da oficina, opções e manual rápido.

class MenuBackground extends Control:
	func _draw() -> void:
		PixelArt.draw_workshop_bg(self, size)
		# Vinheta e varredura de CRT sobre o letreiro
		draw_rect(Rect2(0, 0, size.x, size.y), Color(0.05, 0.04, 0.03, 0.35))

func _ready() -> void:
	var bg := MenuBackground.new()
	add_child(bg)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	var root := CenterContainer.new()
	add_child(root)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	var caixa := UIKit.panel(UIKit.PANEL_DARK, UIKit.AMBER, 24)
	caixa.custom_minimum_size = Vector2(560, 0)
	root.add_child(caixa)
	var v := UIKit.vbox(14)
	caixa.add_child(v)
	var titulo := UIKit.label("BYTE & FIX", 48, UIKit.AMBER, false)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(titulo)
	var sub := UIKit.label("OFICINA DE REPARO DE COMPUTADORES", 13, UIKit.CREAM, false)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	v.add_child(UIKit.separator())
	var frase := UIKit.label("\"Diagnóstico honesto. Solda firme. Conta justa.\"", 13, UIKit.MUTED, false)
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(frase)
	v.add_child(UIKit.separator())

	var b_novo := UIKit.button("NOVO JOGO", UIKit.BTN_PRIMARY, 16, 320)
	var b_cont := UIKit.button("CONTINUAR EXPEDIENTE", UIKit.BTN_NEUTRAL, 15, 320)
	var b_help := UIKit.button("COMO JOGAR", UIKit.BTN_NEUTRAL, 14, 320)
	var b_sair := UIKit.button("SAIR", UIKit.BTN_GHOST, 13, 320)
	b_cont.disabled = not GameManager.tem_save()
	for b in [b_novo, b_cont, b_help, b_sair]:
		v.add_child(b)
	# Browsers do not allow a page to close its own tab reliably.
	b_sair.visible = not OS.has_feature("web")
	var rodape := UIKit.label("v1.0  •  MOUSE: INTERAÇÃO  •  PT-BR", 11, UIKit.MUTED, false)
	rodape.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(rodape)

	b_novo.pressed.connect(func():
		UIManager.play_sfx("ok")
		GameManager.novo_jogo()
	)
	b_cont.pressed.connect(func():
		UIManager.play_sfx("ok")
		GameManager.continuar_jogo()
	)
	b_help.pressed.connect(func():
		UIManager.play_sfx("click")
		_mostrar_ajuda()
	)
	b_sair.pressed.connect(func():
		UIManager.play_sfx("click")
		get_tree().quit()
	)

func _mostrar_ajuda() -> void:
	var texto := """CICLO DE TRABALHO
1. Ouça o cliente no balcão e leia a ordem de serviço. Pergunte detalhes quando valer a pena (custa 10 min).
2. Leve a máquina à bancada. Abra o gabinete com a chave Philips.
3. Selecione uma ferramenta na prateleira e clique no componente correspondente no gabinete.
   Cada exame registra uma PISTA no laudo e consome minutos do expediente.
4. Combine pistas de ferramentas diferentes: os clientes nem sempre sabem o que há de errado.
5. Escolha o reparo adequado. Peças saem do seu estoque; compre-as na LOJA.
6. Defina o preço na cobrança. Preço justo mantém a reputação; excesso gera reclamações.
7. Ao fim do dia, pague o aluguel e invista em ferramentas, peças e melhorias.

DICA: 'Teste de POST' é gratuito e quase sempre revela por onde começar.
Ferramentas avançadas revelam detalhes que separam falhas parecidas.
Reparos errados não resolvem o problema e custam reputação."""
	UIManager.show_info("MANUAL DA OFICINA", texto)
