extends SceneTree
## Verificação de layout em 1280x720 e dos painéis de faturamento/resultado.

var GameManager: Node
var DataDB: Node
var UIManager: Node
var DiagnosticSystem: Node
var RepairSystem: Node
var EconomyManager: Node
var InventoryManager: Node
var problemas: Array = []

func _initialize() -> void:
	GameManager = root.get_node("GameManager")
	DataDB = root.get_node("DataDB")
	UIManager = root.get_node("UIManager")
	DiagnosticSystem = root.get_node("DiagnosticSystem")
	RepairSystem = root.get_node("RepairSystem")
	EconomyManager = root.get_node("EconomyManager")
	InventoryManager = root.get_node("InventoryManager")
	call_deferred("_rodar")

func _checar(cond: bool, msg: String) -> void:
	if not cond:
		problemas.append(msg)
		print("LAYOUT FALHA: ", msg)

func _dentro_de_scroll(n: Node) -> bool:
	var p := n.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false

var _host: Control = null

func _verificar_tela(nome: String) -> void:
	var packed: PackedScene = load("res://scenes/%s.tscn" % nome)
	var inst: Node = packed.instantiate()
	_host.add_child(inst)
	for _i in range(3):
		await process_frame
	var vp := Vector2(1280, 720)
	var botoes := 0
	for n in _todos(inst):
		if n is Button:
			var b: Button = n
			botoes += 1
			var r := b.get_global_rect()
			_checar(b.size.x > 0 and b.size.y > 0, "%s: botão '%s' com tamanho zero" % [nome, b.text])
			if not _dentro_de_scroll(b):
				_checar(r.position.x >= -1 and r.position.y >= -1 and r.end.x <= vp.x + 1 and r.end.y <= vp.y + 1,
					"%s: botão '%s' fora da tela: %s" % [nome, b.text, str(r)])
	_checar(botoes > 0, "%s: nenhum botão encontrado" % nome)
	print("Layout %s OK (%d botões)" % [nome, botoes])
	inst.queue_free()
	await process_frame

func _todos(n: Node) -> Array:
	var out: Array = [n]
	for c in n.get_children():
		out.append_array(_todos(c))
	return out

func _rodar() -> void:
	root.size = Vector2i(1280, 720)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	root.add_child(main)
	_host = main
	for _i in range(3):
		await process_frame
	main.size = Vector2(1280, 720)
	print("Viewport: ", str(root.get_visible_rect().size), " Host: ", str(main.size))
	GameManager.novo_jogo()
	for _i in range(3):
		await process_frame
	await _verificar_tela("Workshop")

	# Executa um reparo correto e abre o painel de faturamento na tela real
	var caso: Dictionary = GameManager.current_case
	var repair_id: String = String(_primeiro_reparo(caso))
	for tid in DataDB.repairs[repair_id].get("ferramentas", []):
		if not InventoryManager.has_tool(String(tid)):
			GameManager.state["tools"].append(String(tid))
	var peca: String = String(RepairSystem.requisitos(repair_id, "").get("peca", ""))
	var qual := ""
	if peca != "":
		qual = "standard"
		if InventoryManager.part_stock(peca, qual) == 0:
			GameManager.state["money"] = 2000.0
			InventoryManager.buy_part(peca, qual, 1)
	DiagnosticSystem.aplicar("screwdriver", "mobo")
	var res: Dictionary = RepairSystem.executar(repair_id, qual, false)
	_checar(bool(res["ok"]) and bool(res["correto"]), "Reparo de teste não foi correto: " + str(res))
	var checkout: CanvasLayer = load("res://scripts/ui/checkout_panel.gd").new()
	main.add_child(checkout)
	checkout.abrir(repair_id, qual, false)
	for _i in range(3):
		await process_frame
	var caixa := _achar_caixa(checkout)
	_checar(caixa != null, "CheckoutPanel sem caixa central")
	if caixa != null:
		var r := caixa.get_global_rect()
		print("Checkout caixa: ", str(r))
		_checar(r.position.x >= 0 and r.position.y >= 0 and r.end.x <= 1281 and r.end.y <= 721, "Checkout fora da tela: " + str(r))
	checkout.queue_free()
	await process_frame

	GameManager.definir_resultado_e_avancar(100.0, true, repair_id, qual, false)
	var rp: CanvasLayer = load("res://scripts/ui/result_panel.gd").new()
	main.add_child(rp)
	for _i in range(3):
		await process_frame
	var caixa2 := _achar_caixa(rp)
	_checar(caixa2 != null, "ResultPanel sem caixa")
	if caixa2 != null:
		var r2 := caixa2.get_global_rect()
		print("Resultado caixa: ", str(r2))
		_checar(r2.position.x >= 0 and r2.position.y >= 0 and r2.end.x <= 1281 and r2.end.y <= 721, "Resultado fora da tela: " + str(r2))
	rp.queue_free()
	await process_frame

	for sc in ["MainMenu", "Shop", "Inventory", "Report", "GameOver"]:
		await _verificar_tela(sc)

	if problemas.is_empty():
		print("=== LAYOUT OK ===")
	else:
		print("=== %d PROBLEMA(S) DE LAYOUT ===" % problemas.size())
	quit(0 if problemas.is_empty() else 1)

func _achar_caixa(n: Node) -> Control:
	for c in _todos(n):
		if c is PanelContainer and c.custom_minimum_size.x >= 400:
			return c
	return null

func _primeiro_reparo(caso: Dictionary) -> String:
	return String(UIManager.get_node("/root/DataDB").faults[caso["falha"]]["reparos"][0])
