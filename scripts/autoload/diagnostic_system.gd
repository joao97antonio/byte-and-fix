extends Node
## Sistema de diagnóstico: aplica ferramentas a componentes e registra pistas.

signal finding_added(entrada: Dictionary)
signal case_started

var caso: Dictionary = {}
var achados: Array = []
var checados: Dictionary = {}
var aberto: bool = false
var hipotese: String = ""

func iniciar_caso(novo_caso: Dictionary) -> void:
	caso = novo_caso
	achados = []
	checados = {}
	aberto = false
	hipotese = ""
	case_started.emit()

func falha_atual() -> Dictionary:
	return DataDB.faults.get(caso.get("falha", ""), {})

func marca_visual() -> String:
	return String(falha_atual().get("marca_visual", "nenhuma"))

func ja_checado(tool_id: String, componente: String) -> bool:
	var chave := tool_id + "|" + ("*" if bool(DataDB.tools.get(tool_id, {}).get("global", false)) else componente)
	return checados.has(chave)

func _marcar(tool_id: String, componente: String) -> void:
	var chave := tool_id + "|" + ("*" if bool(DataDB.tools.get(tool_id, {}).get("global", false)) else componente)
	checados[chave] = true

func aplicar(tool_id: String, componente: String) -> Dictionary:
	if caso.is_empty() or not InventoryManager.has_tool(tool_id):
		return {"ok": false, "msg": "Ferramenta indisponível."}
	var dados: Dictionary = DataDB.tools[tool_id]
	if ja_checado(tool_id, componente):
		return {"ok": false, "msg": "Este teste já foi registrado no laudo.", "tempo": 0}
	if not aberto and tool_id != "inspection" and tool_id != "power_on" and tool_id != "screwdriver":
		return {"ok": false, "msg": "Abra o gabinete com a chave Philips primeiro.", "tempo": 0}

	var tempo := int(dados.get("tempo", 5))
	if not GameManager.consumir_tempo(tempo):
		return {"ok": false, "msg": "Tempo insuficiente no expediente.", "tempo": 0}

	if tool_id == "screwdriver":
		aberto = true

	var texto := _obter_pista(tool_id, componente)
	_marcar(tool_id, componente)

	var entradas: Array = [texto]
	if tool_id in ["inspection", "flashlight"] and InventoryManager.has_upgrade("luminaria"):
		var extra := String(falha_atual().get("dica_visual", ""))
		if extra != "" and not extra in achados:
			entradas.append("[Luminária LED] " + extra)

	var novas: Array = []
	for t in entradas:
		var entrada := {
			"hora": GameManager.hora_formatada(),
			"ferramenta": String(dados["nome"]),
			"alvo": "Geral" if bool(dados.get("global", false)) else DataDB.nome_componente(componente),
			"texto": t
		}
		achados.append(entrada)
		novas.append(entrada)
		finding_added.emit(entrada)

	return {
		"ok": true,
		"msg": entradas[0],
		"nova_pista": true,
		"tempo": tempo,
		"entradas": novas
	}

func _obter_pista(tool_id: String, componente: String) -> String:
	var pistas: Dictionary = falha_atual().get("pistas", {})
	var dados: Dictionary = DataDB.tools[tool_id]
	var global := bool(dados.get("global", false))
	var alvo := String(dados.get("alvo", "qualquer"))
	var validos: Array = dados.get("alvos_validos", [alvo])

	if not global and not (componente in validos):
		return "Sem leitura anormal em %s. Nenhuma alteração detectada." % DataDB.nome_componente(componente).to_lower()

	if pistas.has(tool_id):
		return String(pistas[tool_id])
	return "Nenhuma anomalia detectada por este método em %s." % DataDB.nome_componente(componente).to_lower()

func definir_hipotese(fault_id: String) -> void:
	hipotese = fault_id

func resumo_laudo() -> String:
	if achados.is_empty():
		return "Nenhum exame realizado ainda."
	return "%d registro(s) no laudo." % achados.size()
