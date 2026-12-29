extends Control
## Loja: ferramentas, peças por qualidade e melhorias da oficina.

var _conteudo: VBoxContainer
var _abas: Dictionary = {}
var _aba_atual: String = "FERRAMENTAS"
var _grid: GridContainer

func _ready() -> void:
	var root := UIKit.vbox(0)
	add_child(root)
	UIKit.full_rect(root)
	root.add_child(HudBar.new())
	var cab := UIKit.hbox(10)
	cab.add_theme_constant_override("margin_left", 14)
	cab.add_theme_constant_override("margin_top", 10)
	root.add_child(cab)
	cab.add_child(UIKit.title("LOJA E FORNECEDORES", 18))
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(esp)
	if GameManager.phase == GameManager.PHASE_PREP:
		var prep := UIKit.vbox(3)
		prep.add_child(UIKit.label("PREPARAÇÃO DO DIA %02d" % (int(GameManager.state.get("day", 1)) + 1), 15, UIKit.AMBER))
		prep.add_child(UIKit.label("Saldo R$ %.0f  •  Reputação %.0f ★" % [EconomyManager.saldo(), ProgressionManager.reputacao()], 11, UIKit.GREEN))
		cab.add_child(prep)
		var esp_prep := Control.new()
		esp_prep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cab.add_child(esp_prep)
		var btn_abrir := UIKit.button("ABRIR OFICINA  ▶", UIKit.BTN_PRIMARY, 13, 180)
		btn_abrir.pressed.connect(func(): UIManager.play_sfx("ok"); GameManager.proximo_dia())
		cab.add_child(btn_abrir)
	else:
		var btn_voltar := UIKit.button("VOLTAR À OFICINA  ◀", UIKit.BTN_PRIMARY, 13)
		btn_voltar.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.voltar_da_loja())
		cab.add_child(btn_voltar)

	var barra := UIKit.hbox(8)
	barra.add_theme_constant_override("margin_left", 14)
	barra.add_theme_constant_override("margin_top", 6)
	root.add_child(barra)
	for nome in ["FERRAMENTAS", "PEÇAS E ESTOQUE", "MELHORIAS"]:
		var b := UIKit.button(nome, UIKit.BTN_NEUTRAL, 13, 180)
		b.pressed.connect(func(): _mudar_aba(nome))
		barra.add_child(b)
		_abas[nome] = b

	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 14)
	margem.add_theme_constant_override("margin_right", 14)
	margem.add_theme_constant_override("margin_top", 8)
	margem.add_theme_constant_override("margin_bottom", 12)
	margem.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(margem)
	_conteudo = UIKit.vbox(8)
	margem.add_child(UIKit.scroll(_conteudo, 200.0))
	_mudar_aba("FERRAMENTAS")
	get_viewport().size_changed.connect(_ao_redimensionar)
	InventoryManager.inventory_changed.connect(_atualizar)
	EconomyManager.money_changed.connect(_atualizar)

func _exit_tree() -> void:
	if get_viewport().size_changed.is_connected(_ao_redimensionar):
		get_viewport().size_changed.disconnect(_ao_redimensionar)
	if InventoryManager.inventory_changed.is_connected(_atualizar):
		InventoryManager.inventory_changed.disconnect(_atualizar)
	if EconomyManager.money_changed.is_connected(_atualizar):
		EconomyManager.money_changed.disconnect(_atualizar)

func _mudar_aba(nome: String) -> void:
	_aba_atual = nome
	for k: String in _abas:
		if k == nome:
			_abas[k].add_theme_stylebox_override("normal", UIKit.box(Color("#5A4A32"), UIKit.AMBER, 2, 6))
		else:
			_abas[k].remove_theme_stylebox_override("normal")
	_atualizar()
	if GameManager.phase == GameManager.PHASE_PREP:
		return
	UIManager.play_sfx("click")

func _ao_redimensionar() -> void:
	if _grid == null:
		return
	_grid.columns = _colunas_catalogo()
	_atualizar()

func _colunas_catalogo() -> int:
	var largura := get_viewport_rect().size.x
	if largura < 1160.0:
		return 1
	if largura < 1500.0:
		return 2
	if largura < 1800.0:
		return 3
	return 4

func _nova_grade() -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = _colunas_catalogo()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	_conteudo.add_child(grid)
	_grid = grid
	return grid

func _atualizar(_arg: Variant = null) -> void:
	if _conteudo == null:
		return
	for c in _conteudo.get_children():
		c.queue_free()
	match _aba_atual:
		"FERRAMENTAS": _montar_ferramentas()
		"PEÇAS E ESTOQUE": _montar_pecas()
		"MELHORIAS": _montar_melhorias()

func _card_titulo(icone: String, titulo: String, sub: String) -> HBoxContainer:
	var h := UIKit.hbox(12)
	var rect := TextureRect.new()
	rect.texture = PixelArt.icon_texture(icone, 4)
	rect.custom_minimum_size = Vector2(44, 44)
	rect.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	h.add_child(rect)
	var v := UIKit.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(UIKit.label(titulo, 14, UIKit.CREAM))
	v.add_child(UIKit.label(sub, 11, UIKit.MUTED))
	return h

func _montar_ferramentas() -> void:
	_conteudo.add_child(UIKit.label("Equipamentos que revelam pistas diferentes. Compre conforme sua reputação e caixa crescerem.", 12, UIKit.MUTED, true))
	var grid := _nova_grade()
	for tid in DataDB.ferramentas_compraveis():
		var d: Dictionary = DataDB.tools[tid]
		var preco := float(d["preco"])
		var rep_min := float(d.get("reputacao_min", 0))
		var owns := InventoryManager.has_tool(tid)
		var card := UIKit.panel(UIKit.PANEL_MID if owns else UIKit.PANEL_DARK, UIKit.GREEN if owns else UIKit.BORDER, 10)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size.x = 380
		var v := UIKit.vbox(6)
		card.add_child(v)
		v.add_child(_card_titulo(String(d.get("icone", "mobo")), String(d["nome"]), "%s  •  %d min por uso  •  Alvo: %s" % [
			String(d["categoria"]), int(d["tempo"]),
			DataDB.nome_componente(String(d["alvo"])) if String(d["alvo"]) != "qualquer" else "Qualquer componente"
		]))
		v.add_child(UIKit.label(String(d["descricao"]), 11, UIKit.CREAM, true))
		v.add_child(UIKit.label("DICA: " + String(d["dica"]), 11, UIKit.CYAN, true))
		var linha := UIKit.hbox(10)
		v.add_child(linha)
		linha.add_child(UIKit.label("Reputação mínima: %.0f ★" % rep_min, 11, UIKit.MUTED))
		var esp := Control.new()
		esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(esp)
		linha.add_child(UIKit.label("R$ %.0f" % preco, 14, UIKit.AMBER))
		var btn := UIKit.button("ADQUIRIDA" if owns else "COMPRAR", UIKit.BTN_PRIMARY if not owns else UIKit.BTN_GHOST, 12, 110)
		btn.disabled = owns or ProgressionManager.reputacao() < rep_min or EconomyManager.saldo() < preco
		if not owns and ProgressionManager.reputacao() < rep_min:
			btn.text = "REP. INSUFICIENTE"
		btn.pressed.connect(func():
			var r := InventoryManager.buy_tool(tid)
			UIManager.play_sfx("ok" if r["ok"] else "error")
			UIManager.toast(String(r["msg"]), "ok" if r["ok"] else "erro")
			_atualizar()
		)
		linha.add_child(btn)
		grid.add_child(card)

func _montar_pecas() -> void:
	_conteudo.add_child(UIKit.label("Estoque consumível para reparos. Peças melhores aumentam a satisfação e reduzem devoluções.", 12, UIKit.MUTED, true))
	var grid := _nova_grade()
	for pid: String in DataDB.parts:
		var p: Dictionary = DataDB.parts[pid]
		var card := UIKit.panel(UIKit.PANEL_DARK, UIKit.BORDER, 10)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size.x = 380
		var v := UIKit.vbox(6)
		card.add_child(v)
		v.add_child(_card_titulo(String(p.get("icone", "mobo")), String(p["nome"]), "Total em estoque: %d un." % InventoryManager.part_total(pid)))
		for q in DataDB.QUALIDADES:
			var qd: Dictionary = p["qualidades"][q]
			var preco := float(qd["preco"])
			var row := UIKit.hbox(8)
			v.add_child(row)
			var info := UIKit.vbox(1)
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(info)
			info.add_child(UIKit.label("%s  •  R$ %.0f  •  Confiabilidade %.0f%%  •  Estoque: %d" % [
				String(DataDB.NOME_QUALIDADES[q]), preco, float(qd["fiabilidade"]) * 100.0,
				InventoryManager.part_stock(pid, q)
			], 11, UIKit.CREAM, true))
			info.add_child(UIKit.label(String(qd["nota"]), 10, UIKit.MUTED, true))
			var btn := UIKit.button("COMPRAR x1", UIKit.BTN_NEUTRAL, 11, 100)
			btn.disabled = EconomyManager.saldo() < preco
			var p_capt: String = String(pid)
			var q_capt: String = String(q)
			btn.pressed.connect(func():
				var r := InventoryManager.buy_part(p_capt, q_capt, 1)
				UIManager.play_sfx("ok" if r["ok"] else "error")
				UIManager.toast(String(r["msg"]), "ok" if r["ok"] else "erro")
				_atualizar()
			)
			row.add_child(btn)
		grid.add_child(card)

func _montar_melhorias() -> void:
	_conteudo.add_child(UIKit.label("Investimentos permanentes na oficina. Manutenção é cobrada diariamente junto com o aluguel.", 12, UIKit.MUTED, true))
	var grid := _nova_grade()
	for uid: String in DataDB.upgrades:
		var u: Dictionary = DataDB.upgrades[uid]
		var preco := float(u["preco"])
		var rep_min := float(u.get("reputacao_min", 0))
		var owns := InventoryManager.has_upgrade(uid)
		var card := UIKit.panel(UIKit.PANEL_MID if owns else UIKit.PANEL_DARK, UIKit.GREEN if owns else UIKit.BORDER, 10)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size.x = 380
		var v := UIKit.vbox(6)
		card.add_child(v)
		v.add_child(_card_titulo(String(u.get("icone", "bench")), String(u["nome"]), "Manutenção diária: R$ %.0f" % float(u["manutencao"])))
		v.add_child(UIKit.label(String(u["descricao"]), 11, UIKit.CREAM, true))
		v.add_child(UIKit.label("EFEITO: " + String(u["efeito"]), 11, UIKit.GREEN, true))
		var linha := UIKit.hbox(8)
		v.add_child(linha)
		linha.add_child(UIKit.label("Reputação mínima: %.0f ★" % rep_min, 11, UIKit.MUTED))
		var esp := Control.new()
		esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(esp)
		linha.add_child(UIKit.label("R$ %.0f" % preco, 14, UIKit.AMBER))
		var btn := UIKit.button("INSTALADA" if owns else "INSTALAR", UIKit.BTN_PRIMARY if not owns else UIKit.BTN_GHOST, 12, 110)
		btn.disabled = owns or ProgressionManager.reputacao() < rep_min or EconomyManager.saldo() < preco
		if not owns and ProgressionManager.reputacao() < rep_min:
			btn.text = "REP. INSUFICIENTE"
		var u_capt := uid
		btn.pressed.connect(func():
			var r := InventoryManager.buy_upgrade(u_capt)
			UIManager.play_sfx("ok" if r["ok"] else "error")
			UIManager.toast(String(r["msg"]), "ok" if r["ok"] else "erro")
			_atualizar()
		)
		linha.add_child(btn)
		grid.add_child(card)
