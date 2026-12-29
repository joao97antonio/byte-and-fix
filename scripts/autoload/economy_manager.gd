extends Node
## Saldo, despesas fixas e cálculo de preços justos.

signal money_changed(novo_saldo: float)

const ALUGUEL_BASE := 35.0
const TAXA_DIAGNOSTICO := 25.0
const EMPRESTIMOS := [250.0, 500.0, 1000.0]
const PRAZO_EMPRESTIMO := 5
const JUROS_EMPRESTIMO := 0.30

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

func emprestimo_ativo() -> Dictionary:
	var loan: Variant = GameManager.state.get("loan", {})
	return loan if loan is Dictionary else {}

func solicitar_emprestimo(valor: float) -> Dictionary:
	if valor not in EMPRESTIMOS:
		return {"ok": false, "msg": "Valor de empréstimo indisponível."}
	if not emprestimo_ativo().is_empty():
		return {"ok": false, "msg": "Já existe um empréstimo em andamento."}
	var total := roundf(valor * (1.0 + JUROS_EMPRESTIMO))
	var parcela := total / float(PRAZO_EMPRESTIMO)
	GameManager.state["money"] = saldo() + valor
	GameManager.state["loan"] = {
		"principal": valor,
		"total": total,
		"parcela": parcela,
		"parcelas_restantes": PRAZO_EMPRESTIMO,
		"juros": JUROS_EMPRESTIMO
	}
	money_changed.emit(saldo())
	GameManager.salvar()
	return {"ok": true, "msg": "Empréstimo de R$ %.0f contratado. Total a pagar: R$ %.0f em %d parcelas de R$ %.0f." % [valor, total, PRAZO_EMPRESTIMO, parcela]}

func cobrar_parcela_emprestimo() -> float:
	var loan := emprestimo_ativo()
	if loan.is_empty() or int(loan.get("parcelas_restantes", 0)) <= 0:
		return 0.0
	var parcela := float(loan.get("parcela", 0.0))
	GameManager.state["money"] = saldo() - parcela
	GameManager.add_day_expense(parcela)
	GameManager.day_loan_payment = parcela
	loan["parcelas_restantes"] = int(loan.get("parcelas_restantes", 0)) - 1
	if int(loan["parcelas_restantes"]) <= 0:
		GameManager.state["loan"] = {}
	else:
		GameManager.state["loan"] = loan
	money_changed.emit(saldo())
	return parcela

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
