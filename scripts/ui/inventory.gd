extends Control
## Inventário: ferramentas, estoque de peças, melhorias e histórico.

func _ready() -> void:
	var root := UIKit.vbox(0)
	add_child(root)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(HudBar.new())
	var cab := UIKit.hbox(10)
	cab.add_theme_constant_override("margin_left", 14)
	cab.add_theme_constant_override("margin_top", 10)
	root.add_child(cab)
	cab.add_child(UIKit.title("INVENTÁRIO DA OFICINA", 18))
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cab.add_child(esp)
	var btn := UIKit.button("VOLTAR À OFICINA  ◀", UIKit.BTN_PRIMARY, 13)
	btn.pressed.connect(func(): UIManager.play_sfx("click"); GameManager.voltar_da_loja())
	cab.add_child(btn)

	var margem := MarginContainer.new()
	margem.add_theme_constant_override("margin_left", 14)
	margem.add_theme_constant_override("margin_right", 14)
	margem.add_theme_constant_override("margin_top", 8)
	margem.add_theme_constant_override("margin_bottom", 12)
	margem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(margem)
	var colunas := UIKit.hbox(12)
	colunas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margem.add_child(colunas)

	colunas.add_child(_coluna_ferramentas())
	colunas.add_child(_coluna_estoque())

func _coluna_ferramentas() -> Control:
	var p := UIKit.panel(UIKit.PANEL_DARK, UIKit.BORDER, 12)
	p.custom_minimum_size = Vector2(420, 0)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.add_child(sc)
	var v := UIKit.vbox(8)
	sc.add_child(v)
	v.add_child(UIKit.title("FERRAMENTAS", 14))
	v.add_child(UIKit.separator())
	for tid: String in DataDB.tools:
		var d: Dictionary = DataDB.tools[tid]
		var owns := InventoryManager.has_tool(tid)
		var linha := UIKit.hbox(10)
		v.add_child(linha)
		var tex := TextureRect.new()
		tex.texture = PixelArt.icon_texture(String(d.get("icone", "mobo")), 3)
		tex.custom_minimum_size = Vector2(32, 32)
		tex.modulate = Color(1, 1, 1, 1) if owns else Color(0.35, 0.35, 0.35, 1)
		linha.add_child(tex)
		var info := UIKit.vbox(1)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		linha.add_child(info)
		info.add_child(UIKit.label("%s  %s" % [String(d["nome"]), "[OK]" if owns else "[BLOQUEADA]"], 12, UIKit.CREAM if owns else UIKit.MUTED, true))
		info.add_child(UIKit.label("%d min  •  %s" % [int(d["tempo"]), String(d["categoria"])], 10, UIKit.MUTED, true))
	v.add_child(UIKit.separator())
	v.add_child(UIKit.title("MELHORIAS INSTALADAS", 13))
	var up := InventoryManager.upgrades_owned()
	if up.is_empty():
		v.add_child(UIKit.label("Nenhuma melhoria instalada ainda. Visite a LOJA.", 11, UIKit.MUTED, true))
	else:
		for uid in up:
			var u: Dictionary = DataDB.upgrades[uid]
			v.add_child(UIKit.label("✓ %s  (R$ %.0f/dia)" % [u["nome"], float(u["manutencao"])], 11, UIKit.GREEN, true))
	return p

func _coluna_estoque() -> Control:
	var p := UIKit.panel(UIKit.PANEL_DARK, UIKit.BORDER, 12)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.add_child(sc)
	var v := UIKit.vbox(8)
	sc.add_child(v)
	v.add_child(UIKit.title("ESTOQUE DE PEÇAS", 14))
	v.add_child(UIKit.separator())
	for pid: String in DataDB.parts:
		var part: Dictionary = DataDB.parts[pid]
		var row := UIKit.hbox(10)
		v.add_child(row)
		var tex := TextureRect.new()
		tex.texture = PixelArt.icon_texture(String(part.get("icone", "mobo")), 3)
		tex.custom_minimum_size = Vector2(32, 32)
		row.add_child(tex)
		var info := UIKit.vbox(1)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		info.add_child(UIKit.label(String(part["nome"]), 12, UIKit.CREAM, true))
		var txt := ""
		for q in DataDB.QUALIDADES:
			var n := InventoryManager.part_stock(pid, q)
			if n > 0:
				txt += "%s: %d   " % [String(DataDB.NOME_QUALIDADES[q]), n]
		info.add_child(UIKit.label(txt if txt != "" else "Sem estoque", 10, UIKit.AMBER if txt != "" else UIKit.RED, true))
	v.add_child(UIKit.separator())
	v.add_child(UIKit.title("REGISTRO DO DIA", 13))
	var stats: Dictionary = GameManager.state.get("stats", {})
	v.add_child(UIKit.label("Serviços concluídos: %d  |  Erros: %d  |  Reclamações: %d" % [
		int(stats.get("jobs_ok", 0)), int(stats.get("jobs_bad", 0)), int(stats.get("complaints", 0))
	], 11, UIKit.CREAM, true))
	if GameManager.day_log.is_empty():
		v.add_child(UIKit.label("Nenhum atendimento registrado hoje.", 11, UIKit.MUTED, true))
	else:
		for linha in GameManager.day_log:
			v.add_child(UIKit.label("• " + String(linha), 10, UIKit.MUTED, true))
	return p
