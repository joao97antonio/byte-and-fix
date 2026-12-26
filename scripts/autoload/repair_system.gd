extends Node
## Execução de reparos, validação de requisitos e consumo de recursos.

var tentativas_no_caso: int = 0
var pecas_usadas_no_caso: Array = []

func iniciar_caso() -> void:
	tentativas_no_caso = 0
	pecas_usadas_no_caso = []

func pode_resgatar_dados() -> bool:
	return InventoryManager.has_tool("sata_adapter") or InventoryManager.has_upgrade("estacao_dados")

func requisitos(repair_id: String, qualidade: String = "") -> Dictionary:
	var rep: Dictionary = DataDB.repairs.get(repair_id, {})
	if rep.is_empty():
		return {"ok": false, "msg": "Reparo desconhecido."}
	for tid in rep.get("ferramentas", []):
		if not InventoryManager.has_tool(String(tid)):
			return {"ok": false, "msg": "Falta a ferramenta: %s" % DataDB.tools.get(tid, {}).get("nome", tid)}
	var peca_id := String(rep.get("peca", ""))
	var obrigatoria := bool(rep.get("peca_obrigatoria", false))
	var q := qualidade
	if peca_id != "" and (obrigatoria or q != ""):
		if q == "":
			var disp: Array = InventoryManager.available_qualities(peca_id)
			if not disp.is_empty():
				q = String(disp[0])
		if q == "" or InventoryManager.part_stock(peca_id, q) <= 0:
			return {"ok": false, "msg": "Sem peça compatível em estoque (%s)." % DataDB.parts.get(peca_id, {}).get("nome", peca_id)}
	return {
		"ok": true,
		"peca": peca_id,
		"qualidade": q,
		"custo_peca": InventoryManager.part_unit_cost(peca_id, q),
		"tempo": int(rep.get("tempo", 20))
	}

func executar(repair_id: String, qualidade: String = "", resgatar_dados: bool = false) -> Dictionary:
	if DiagnosticSystem.caso.is_empty():
		return {"ok": false, "msg": "Nenhum cliente na bancada."}
	var req := requisitos(repair_id, qualidade)
	if not req["ok"]:
		return req
	var tempo_total := int(req["tempo"])
	if resgatar_dados:
		if not pode_resgatar_dados():
			return {"ok": false, "msg": "Equipamento de recuperação de dados indisponível."}
		tempo_total += 30
	if not GameManager.consumir_tempo(tempo_total):
		return {"ok": false, "msg": "Tempo insuficiente no expediente."}

	var peca_id := String(req["peca"])
	var q := String(req["qualidade"])
	if peca_id != "" and q != "":
		InventoryManager.consume_part(peca_id, q)
		var entrada := {
			"peca": peca_id,
			"qualidade": q,
			"custo": float(req["custo_peca"])
		}
		pecas_usadas_no_caso.append(entrada)
		GameManager.add_day_part_cost(float(req["custo_peca"]))

	tentativas_no_caso += 1
	var reparos_corretos: Array = DiagnosticSystem.falha_atual().get("reparos", [])
	var correto := repair_id in reparos_corretos
	var nome := String(DataDB.repairs[repair_id]["nome"])
	if correto:
		GameManager.caso_resolvido = true
		return {
			"ok": true,
			"correto": true,
			"msg": "%s concluído. O equipamento voltou a funcionar!" % nome,
			"qualidade": q,
			"tempo": tempo_total
		}
	return {
		"ok": true,
		"correto": false,
		"msg": "%s realizado, mas o problema continua." % nome,
		"qualidade": q,
		"tempo": tempo_total
	}
