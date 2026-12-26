extends Node
## Seleção data-driven de casos e personalities de clientes.

var _deck: Array = []

func preparar_dia() -> void:
	var max_diff := ProgressionManager.max_difficulty()
	_deck.clear()
	var candidatos: Array = []
	for c in DataDB.cases:
		if int(c.get("dificuldade", 1)) <= max_diff:
			candidatos.append(c)
	var vistos: Array = GameManager.state.get("seen_cases", [])
	var frescos: Array = []
	for c in candidatos:
		if not c["id"] in vistos:
			frescos.append(c)
	_deck = _embaralhar(frescos if not frescos.is_empty() else candidatos)

func proximo_caso() -> Dictionary:
	if _deck.is_empty():
		preparar_dia()
	if _deck.is_empty():
		return {}
	var modelo: Dictionary = _deck.pop_back()
	var cliente: Dictionary = DataDB.customers.get(modelo["cliente"], {})
	var nomes: Array = cliente.get("nomes", ["Cliente"])
	var caso: Dictionary = modelo.duplicate(true)
	caso["nome_cliente"] = String(nomes[randi() % nomes.size()])
	caso["titulo_cliente"] = String(cliente.get("titulo", "Cliente"))
	caso["retrato_seed"] = randi() % 10000
	caso["frase_entrada"] = _escolher(cliente.get("entrada", []))
	caso["info_revelada"] = false
	var estado: Array = GameManager.state.get("seen_cases", [])
	if not modelo["id"] in estado:
		estado.append(modelo["id"])
		GameManager.state["seen_cases"] = estado
	return caso

func dados_cliente(caso: Dictionary) -> Dictionary:
	return DataDB.customers.get(caso.get("cliente", ""), {})

func frase(caso: Dictionary, chave: String) -> String:
	return _escolher(dados_cliente(caso).get(chave, []))

func _escolher(lista: Array) -> String:
	if lista.is_empty():
		return ""
	return String(lista[randi() % lista.size()])

func _embaralhar(arr: Array) -> Array:
	var out := arr.duplicate()
	for i in range(out.size() - 1, 0, -1):
		var j := randi() % (i + 1)
		var tmp = out[i]
		out[i] = out[j]
		out[j] = tmp
	return out
