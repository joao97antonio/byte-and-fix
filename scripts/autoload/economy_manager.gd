extends Node
## Saldo, despesas fixas e cálculo de preços justos.

signal money_changed(novo_saldo: float)

const ALUGUEL_BASE := 35.0
const TAXA_DIAGNOSTICO := 25.0

func saldo() -> float:
	return float(GameManager.state.get("money", 0.0))

func pagar(valor: float) -> bool:
	if valor <= 0:
		return true
	if saldo() < valor:
		return false
	GameManager.state["money"] = saldo() - valor
	GameManager.add_day_expense(valor)
	money_changed.emit(saldo())
	return true

func receber(valor: float) -> void:
	if valor <= 0:
		return
	GameManager.state["money"] = saldo() + valor
	GameManager.add_day_revenue(valor)
	money_changed.emit(saldo())

func despesa_fixa_diaria() -> float:
	return ALUGUEL_BASE + InventoryManager.upkeep_total()

func cobrar_despesa_diaria() -> void:
	var total := despesa_fixa_diaria()
	GameManager.state["money"] = saldo() - total
	GameManager.add_day_expense(total)
	money_changed.emit(saldo())

func valor_referencia(caso: Dictionary, reparo_id: String, qualidade: String, rescata_dados: bool = false) -> float:
	var falha: Dictionary = DataDB.faults.get(caso.get("falha", ""), {})
	var base := float(falha.get("pagamento_base", 120.0))
	var rep: Dictionary = DataDB.repairs.get(reparo_id, {})
	var peca_id := String(rep.get("peca", ""))
	var mao := float(rep.get("custo_mao_de_obra", 40.0))
	var minima_peca := 0.0
	if peca_id != "":
		minima_peca = InventoryManager.part_unit_cost(peca_id, qualidade) * 1.25 + mao * 0.55
	base = maxf(base, minima_peca)
	if rescata_dados:
		base += 80.0
	return roundf(base / 5.0) * 5.0

func orcamento_cliente(caso: Dictionary) -> float:
	var cliente: Dictionary = DataDB.customers.get(caso.get("cliente", ""), {})
	var mult := float(cliente.get("orcamento", 1.0))
	if InventoryManager.has_upgrade("recepcao"):
		mult += 0.10
	return roundf(float(caso.get("orcamento", 150.0)) * mult / 5.0) * 5.0
