extends Node
## Carrega e valida todos os dados do jogo a partir de res://data/*.json.

const DATA_DIR := "res://data/"

var tools: Dictionary = {}
var faults: Dictionary = {}
var parts: Dictionary = {}
var repairs: Dictionary = {}
var upgrades: Dictionary = {}
var customers: Dictionary = {}
var cases: Array = []

const COMPONENTES := {
	"psu": "Fonte de alimentação",
	"mobo": "Placa-mãe",
	"cpu": "Processador / dissipador",
	"ram": "Módulos de RAM",
	"gpu": "Placa de vídeo",
	"storage": "HD / SSD",
	"fan": "Ventoinha",
	"cables": "Cabos e conectores"
}

const QUALIDADES := ["budget", "standard", "premium"]
const NOME_QUALIDADES := {"budget": "Econômica", "standard": "Padrão", "premium": "Premium"}

func _ready() -> void:
	tools = _load_dict("tools.json")
	faults = _load_dict("faults.json")
	parts = _load_dict("parts.json")
	repairs = _load_dict("repairs.json")
	upgrades = _load_dict("upgrades.json")
	customers = _load_dict("customers.json")
	cases = _load_array("cases.json")
	_validar()

func _load_dict(file: String) -> Dictionary:
	var path := DATA_DIR + file
	if not FileAccess.file_exists(path):
		push_error("DataDB: arquivo ausente: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		push_error("DataDB: JSON inválido em " + path)
		return {}
	return parsed

func _load_array(file: String) -> Array:
	var path := DATA_DIR + file
	if not FileAccess.file_exists(path):
		push_error("DataDB: arquivo ausente: " + path)
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Array):
		push_error("DataDB: JSON inválido em " + path)
		return []
	return parsed

func _validar() -> void:
	for c in cases:
		if not faults.has(c.get("falha", "")):
			push_error("DataDB: caso %s referencia falha inexistente '%s'" % [c.get("id"), c.get("falha")])
		if not customers.has(c.get("cliente", "")):
			push_error("DataDB: caso %s referencia cliente inexistente '%s'" % [c.get("id"), c.get("cliente")])
	for fid: String in faults:
		for rid in faults[fid].get("reparos", []):
			if not repairs.has(rid):
				push_error("DataDB: falha '%s' referencia reparo inexistente '%s'" % [fid, rid])
		for tid in faults[fid].get("pistas", {}):
			if not tools.has(tid):
				push_error("DataDB: falha '%s' referencia ferramenta inexistente '%s'" % [fid, tid])
	for rid: String in repairs:
		for tid in repairs[rid].get("ferramentas", []):
			if not tools.has(tid):
				push_error("DataDB: reparo '%s' referencia ferramenta inexistente '%s'" % [rid, tid])
		var p: String = String(repairs[rid].get("peca", ""))
		if p != "" and not parts.has(p):
			push_error("DataDB: reparo '%s' referencia peça inexistente '%s'" % [rid, p])

func nome_componente(id: String) -> String:
	return COMPONENTES.get(id, id)

func ferramentas_basicas() -> Array:
	var out: Array = []
	for tid: String in tools:
		if float(tools[tid].get("preco", 0)) <= 0:
			out.append(tid)
	return out

func ferramentas_compraveis() -> Array:
	var out: Array = []
	for tid: String in tools:
		if float(tools[tid].get("preco", 0)) > 0:
			out.append(tid)
	out.sort_custom(func(a, b): return float(tools[a]["preco"]) < float(tools[b]["preco"]))
	return out

func casos_por_dificuldade(dificuldade: int) -> Array:
	var out: Array = []
	for c in cases:
		if int(c.get("dificuldade", 1)) == dificuldade:
			out.append(c)
	return out
