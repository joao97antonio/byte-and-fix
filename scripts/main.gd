extends Control
## Raiz da aplicação: hospeda as telas gerenciadas pelo UIManager.

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	UIManager.registrar_host(self)
	GameManager.ir_para(GameManager.PHASE_MENU)
