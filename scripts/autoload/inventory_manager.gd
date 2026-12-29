extends Node
## Ferramentas, estoque de peças e melhorias da oficina.

signal inventory_changed

func reset_initial() -> void:
	GameManager.state["tools"] = DataDB.ferramentas_basicas()
	GameManager.state["parts"] = {
		"thermal_paste:standard": 1,
		"cable:budget": 1,
	}
	GameManager.state["upgrades"] = []
	inventory_changed.emit()

func tools_owned() -> Array:
	return GameManager.state.get("tools", [])

func has_tool(tool_id: String) -> bool:
	return tool_id in tools_owned()

func buy_tool(tool_id: String) -> Dictionary:
	if not _loja_aberta():
		return {"ok": false, "msg": "Abra a loja para fazer compras."}
	if not DataDB.tools.has(tool_id):
		return {"ok": false, "msg": "Ferramenta desconhecida."}
	if has_tool(tool_id):
		return {"ok": false, "msg": "Você já possui esta ferramenta."}
	var data: Dictionary = DataDB.tools[tool_id]
	var price := float(data.get("preco", 0))
	if float(GameManager.state["reputation"]) < float(data.get("reputacao_min", 0)):
		return {"ok": false, "msg": "Reputação insuficiente para adquirir."}
	if not EconomyManager.pagar(price):
		return {"ok": false, "msg": "Saldo insuficiente."}
	GameManager.state["tools"].append(tool_id)
	GameManager.salvar()
	inventory_changed.emit()
	return {"ok": true, "msg": "%s adquirida!" % data["nome"]}

func upgrades_owned() -> Array:
	return GameManager.state.get("upgrades", [])

func has_upgrade(upgrade_id: String) -> bool:
	return upgrade_id in upgrades_owned()

func buy_upgrade(upgrade_id: String) -> Dictionary:
	if not _loja_aberta():
		return {"ok": false, "msg": "Abra a loja para fazer compras."}
	if not DataDB.upgrades.has(upgrade_id):
		return {"ok": false, "msg": "Melhoria desconhecida."}
	if has_upgrade(upgrade_id):
		return {"ok": false, "msg": "Melhoria já instalada."}
	var data: Dictionary = DataDB.upgrades[upgrade_id]
	if float(GameManager.state["reputation"]) < float(data.get("reputacao_min", 0)):
		return {"ok": false, "msg": "Reputação insuficiente."}
	if not EconomyManager.pagar(float(data["preco"])):
		return {"ok": false, "msg": "Saldo insuficiente."}
	GameManager.state["upgrades"].append(upgrade_id)
	GameManager.salvar()
	inventory_changed.emit()
	return {"ok": true, "msg": "%s instalada!" % data["nome"]}

func upkeep_total() -> float:
	var total := 0.0
	for uid in upgrades_owned():
		total += float(DataDB.upgrades.get(uid, {}).get("manutencao", 0))
	return total

func parts_stock() -> Dictionary:
	return GameManager.state.get("parts", {})

func part_stock(part_id: String, quality: String) -> int:
	return int(parts_stock().get(part_id + ":" + quality, 0))

func part_total(part_id: String) -> int:
	var total := 0
	for q in DataDB.QUALIDADES:
		total += part_stock(part_id, q)
	return total

func available_qualities(part_id: String) -> Array:
	var out: Array = []
	for q in DataDB.QUALIDADES:
		if part_stock(part_id, q) > 0:
			out.append(q)
	return out

func part_unit_cost(part_id: String, quality: String) -> float:
	return float(DataDB.parts.get(part_id, {}).get("qualidades", {}).get(quality, {}).get("preco", 0))

func buy_part(part_id: String, quality: String, qty: int = 1) -> Dictionary:
	if not _loja_aberta():
		return {"ok": false, "msg": "Abra a loja para fazer compras."}
	if qty <= 0:
		return {"ok": false, "msg": "Quantidade inválida."}
	if not DataDB.parts.has(part_id) or not DataDB.QUALIDADES.has(quality):
		return {"ok": false, "msg": "Peça inválida."}
	var unit := part_unit_cost(part_id, quality)
	var total := unit * qty
	if not EconomyManager.pagar(total):
		return {"ok": false, "msg": "Saldo insuficiente."}
	var key := part_id + ":" + quality
	var stock: Dictionary = GameManager.state["parts"]
	stock[key] = int(stock.get(key, 0)) + qty
	GameManager.salvar()
	inventory_changed.emit()
	return {"ok": true, "msg": "%s x%d estocada(s)." % [DataDB.parts[part_id]["qualidades"][quality]["nome"], qty]}

func _loja_aberta() -> bool:
	return GameManager.phase == GameManager.PHASE_SHOP or GameManager.phase == GameManager.PHASE_PREP

func consume_part(part_id: String, quality: String) -> bool:
	var key := part_id + ":" + quality
	var stock: Dictionary = GameManager.state["parts"]
	if int(stock.get(key, 0)) <= 0:
		return false
	stock[key] = int(stock[key]) - 1
	inventory_changed.emit()
	return true

func part_reliability(part_id: String, quality: String) -> float:
	return float(DataDB.parts.get(part_id, {}).get("qualidades", {}).get(quality, {}).get("fiabilidade", 0.9))
