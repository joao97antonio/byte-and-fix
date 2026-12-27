extends Node
## Sistema de diagnóstico: aplica ferramentas a componentes e registra pistas.

signal finding_added(entrada: Dictionary)
signal case_started

var caso: Dictionary = {}
var achados: Array = []
var checados: Dictionary = {}
var proxima_evidencia_id: int = 1
var aberto: bool = false
var hipotese: String = ""

func iniciar_caso(novo_caso: Dictionary) -> void:
	caso = novo_caso
	achados = []
	checados = {}
	proxima_evidencia_id = 1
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

	var resultado := _obter_pista(tool_id, componente)
	_marcar(tool_id, componente)

	var entradas: Array = [resultado]
	if tool_id in ["inspection", "flashlight"] and InventoryManager.has_upgrade("luminaria"):
		var extra := String(falha_atual().get("dica_visual", ""))
		if extra != "" and not _tem_texto(extra):
			entradas.append({"evidencia_id": "dica_visual", "texto": "[Luminária LED] " + extra, "origem": "luminaria"})

	var novas: Array = []
	var atendimento_id := "D%d-%s-%d" % [int(GameManager.state.get("day", 1)), String(caso.get("id", "ATENDIMENTO")), GameManager.customers_done + 1]
	for resultado_entrada in entradas:
		var texto := String(resultado_entrada.get("texto", ""))
		var entrada := {
			"id": "%s-E%02d" % [atendimento_id, proxima_evidencia_id],
			"atendimento_id": atendimento_id,
			"caso_id": String(caso.get("id", "")),
			"ordem": proxima_evidencia_id,
			"hora": GameManager.hora_formatada(),
			"ferramenta_id": tool_id,
			"ferramenta": String(dados["nome"]),
			"componente_id": "geral" if bool(dados.get("global", false)) else componente,
			"alvo": "Geral" if bool(dados.get("global", false)) else DataDB.nome_componente(componente),
			"texto": texto,
			"evidencia_id": String(resultado_entrada.get("evidencia_id", tool_id)),
			"origem": String(resultado_entrada.get("origem", "teste"))
		}
		proxima_evidencia_id += 1
		achados.append(entrada)
		novas.append(entrada)
		finding_added.emit(entrada)

	return {
		"ok": true,
		"msg": String(entradas[0].get("texto", "")),
		"nova_pista": true,
		"tempo": tempo,
		"entradas": novas
	}

func _tem_texto(texto: String) -> bool:
	for entrada in achados:
		if String(entrada.get("texto", "")) == texto:
			return true
	return false

func _obter_pista(tool_id: String, componente: String) -> Dictionary:
	var pistas: Dictionary = falha_atual().get("pistas", {})
	var dados: Dictionary = DataDB.tools[tool_id]
	var global := bool(dados.get("global", false))
	var alvo := String(dados.get("alvo", "qualquer"))
	var validos: Array = dados.get("alvos_validos", [alvo])

	if not global and not (componente in validos):
		return {"evidencia_id": "alvo_sem_anomalia", "texto": "Sem leitura anormal em %s. Nenhuma alteração detectada." % DataDB.nome_componente(componente).to_lower(), "origem": "teste"}

	if pistas.has(tool_id):
		var resultado: Variant = pistas[tool_id]
		if resultado is Dictionary:
			return {"evidencia_id": String(resultado.get("evidencia_id", tool_id)), "texto": String(resultado.get("texto", "Resultado inconclusivo: não foi possível obter uma leitura confiável.")), "origem": "teste"}
		return {"evidencia_id": tool_id, "texto": String(resultado), "origem": "teste"}
	return {"evidencia_id": "teste_sem_anomalia", "texto": "Nenhuma anomalia detectada por este método em %s." % DataDB.nome_componente(componente).to_lower(), "origem": "teste"}

func definir_hipotese(fault_id: String) -> void:
	if DataDB.faults.has(fault_id):
		hipotese = fault_id

func resumo_laudo() -> String:
	if achados.is_empty():
		return "Nenhum exame realizado ainda."
	return "%d registro(s) no laudo." % achados.size()
