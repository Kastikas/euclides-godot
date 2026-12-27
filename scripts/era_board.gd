extends Node2D
## Euclides — Eras Axiomáticas (Eras I a V + Sandbox Livre).
## Exploração estilo Doodle God + Rigor como obstáculo real + Códice completo.
## Mobile-first: drop-down esquerdo com ícones vetoriais (vermelho no Modo Demonstração),
## Axiom clicável, piano WAV sem estática e fundo "lâmpada quase acendendo".

enum Mode { BUILD, PROOF }

const WORLD_HALF_H: float = 3.2
const SAVE_PATH: String = "user://euclides_save.json"

var current_era: String = "I" # "I".."V" ou "SANDBOX"
var completed: Dictionary = {}
var mode: Mode = Mode.BUILD
var active_proof: String = ""
var active_tool: String = "line"

var objects: Array = []
var history: Array[String] = []
var id_counter: int = 1
var pending_first: Dictionary = {}
var hover_world := Vector2.ZERO
var snap_target: Dictionary = {}
var dragging_id: String = ""

var proof := ProofEngine.new()

# Atmosfera, "lâmpada quase acendendo" e personagens
var t: float = 0.0
var stars: Array[Dictionary] = []
var ripples: Array[Dictionary] = []
var proximity: float = 0.0
var lightbulb_glow: float = 0.0
var bulb_flash: float = 0.0
var base_warmth: float = 0.0
var rigor_alpha: float = 0.0
var rigor_active: bool = false
var rigor_shake: float = 0.0
var axiom_pulse: float = 0.0
var speaker_now: String = "axiom"

# UI mobile-first
var _dropdown_open: bool = false
var _dropdown_btn: Button
var _dropdown_panel: PanelContainer
var _dropdown_list: VBoxContainer
var _era_pills: HBoxContainer
var _mode_chip: Label
var _progress_label: Label
var _facts_label: Label
var _speech_sub: Label
var _speech_main: Label
var _undo_btn: Button
var _next_era_btn: Button
var _codex_panel: PanelContainer
var _codex_content: VBoxContainer
var _codex_tabs: HBoxContainer
var _codex_filter: String = "Todas"
var _codex_reveal_all: bool = false


func _ready() -> void:
	_init_stars()
	_load_save()
	_build_ui()
	switch_era("I")


func _init_stars() -> void:
	stars.clear()
	for _i in range(48):
		stars.append({
			"nx": randf(),
			"ny": randf(),
			"r": randf_range(0.6, 1.5),
			"a": randf_range(0.04, 0.14),
			"sp": randf_range(0.35, 0.95),
			"ph": randf_range(0.0, TAU),
		})


func _save_progress() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"completed": completed}))
		f.close()


func _load_save() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary and parsed.has("completed") and parsed["completed"] is Dictionary:
		completed = parsed["completed"]
		base_warmth = minf(1.0, float(completed.size()) / 25.0)


func _get_view() -> Dictionary:
	var vp := get_viewport_rect().size
	var scale_px := vp.y / (WORLD_HALF_H * 2.0)
	return {"size": vp, "center": vp * 0.5, "scale": scale_px}


func _to_screen(p: Vector2) -> Vector2:
	var v := _get_view()
	var c: Vector2 = v["center"]
	var s: float = v["scale"]
	return Vector2(c.x + p.x * s, c.y - p.y * s)


func _to_world(sp: Vector2) -> Vector2:
	var v := _get_view()
	var c: Vector2 = v["center"]
	var s: float = v["scale"]
	return Vector2((sp.x - c.x) / s, (c.y - sp.y) / s)


func _axiom_pos() -> Vector2:
	return Vector2(46.0, 128.0)


func _rigor_pos() -> Vector2:
	return Vector2(get_viewport_rect().size.x - 46.0, 128.0)


func _set_speech(who: String, text: String, sub_override: String = "") -> void:
	speaker_now = who
	_speech_sub.text = (sub_override if sub_override != "" else ("AXIOM" if who == "axiom" else "RIGOR")).to_upper()
	_speech_sub.add_theme_color_override("font_color", Color("#e0a81e") if who == "axiom" else Color("#ef5347"))
	_speech_main.text = text


func _spawn_ripple(p: Vector2, col: Color, max_r: float = 150.0) -> void:
	ripples.append({"pos": p, "r": 4.0, "max_r": max_r, "a": 0.68, "col": col})


func switch_era(era_id: String) -> void:
	current_era = era_id
	mode = Mode.BUILD
	active_proof = ""
	rigor_active = false
	rigor_shake = 0.0
	pending_first = {}
	dragging_id = ""
	history.clear()
	proof.reset()
	_dropdown_open = false
	_dropdown_panel.visible = false
	_next_era_btn.visible = false
	proximity = 0.14

	if era_id == "SANDBOX":
		objects = [
			{"id": "A", "type": "point", "x": -1.6, "y": -0.5, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.6, "y": -0.5, "label": "B", "given": true},
		]
		active_tool = "circle"
		_set_speech("axiom", "Sandbox Livre: todas as ferramentas estão abertas.", "LIVRE")
	else:
		var ed: Dictionary = EraData.ERAS[era_id]
		objects = (ed["init_objects"] as Array).duplicate(true)
		active_tool = ed["default_tool"]
		_set_speech("axiom", ed["welcome"], "ERA %s · %s" % [era_id, String(ed["name"]).to_upper()])
		if completed.has(ed["wall"]):
			var idx := EraData.ORDER.find(era_id)
			if idx >= 0 and idx < EraData.ORDER.size() - 1:
				_next_era_btn.visible = true

	_refresh_ui()
	queue_redraw()


func _next_era() -> void:
	var idx := EraData.ORDER.find(current_era)
	if idx >= 0 and idx < EraData.ORDER.size() - 1:
		switch_era(EraData.ORDER[idx + 1])


func _trigger_discovery(key: String, msg: String, world_center: Vector2 = Vector2.ZERO) -> void:
	if completed.has(key):
		return
	completed[key] = true
	bulb_flash = 1.0
	base_warmth = minf(1.0, float(completed.size()) / 25.0)
	proximity = 0.0
	_save_progress()
	_spawn_ripple(_to_screen(world_center), Color("#e0a81e"), 260.0)
	AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.4, 0.095)
	_set_speech("axiom", msg, "DESCOBERTA · CÓDICE")

	# Verifica se completou a Era atual → revela Muro / próxima Era!
	if current_era != "SANDBOX":
		var ed: Dictionary = EraData.ERAS[current_era]
		var all_done := true
		for k in ed["keys"]:
			if not completed.has(k):
				all_done = false
				break
		if all_done and not completed.has(ed["wall"]):
			completed[ed["wall"]] = true
			_save_progress()
			rigor_active = true
			_set_speech("rigor", ed["wall_msg"], "MURO · ERA %s" % current_era)
			var idx := EraData.ORDER.find(current_era)
			if idx >= 0 and idx < EraData.ORDER.size() - 1:
				_next_era_btn.visible = true
	_refresh_ui()


func _give_axiom_hint() -> void:
	axiom_pulse = 1.0
	_spawn_ripple(_axiom_pos(), Color("#e0a81e"), 90.0)
	if mode == Mode.PROOF:
		AudioSynth.play_proximity(0.35)
		_set_speech("axiom", "Leia as ferramentas no menu vermelho à esquerda e siga a cadeia lógica.")
		return
	if current_era == "SANDBOX":
		AudioSynth.play_proximity(0.5)
		_set_speech("axiom", "No Sandbox você pode experimentar livremente ou consultar o Códice.")
		return
	var ed: Dictionary = EraData.ERAS[current_era]
	var hints: Dictionary = ed["hints"]
	for k in hints:
		if not completed.has(k):
			AudioSynth.play_proximity(0.32)
			_set_speech("axiom", String(hints[k]), "AXIOM · PISTA")
			return
	AudioSynth.play_chord([261.63, 392.00, 523.25], 2.0, 0.08)
	_set_speech("axiom", "Você completou esta Era! Avance ou explore o Códice.")


# =========================================================================
# UI MOBILE-FIRST
# =========================================================================
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 12
	top.offset_top = 10
	top.offset_right = -12
	top.offset_bottom = 52
	top.add_theme_constant_override("separation", 6)
	layer.add_child(top)

	_dropdown_btn = Button.new()
	_dropdown_btn.custom_minimum_size = Vector2(126, 40)
	_dropdown_btn.add_theme_font_size_override("font_size", 13)
	_dropdown_btn.pressed.connect(func():
		_dropdown_open = not _dropdown_open
		_dropdown_panel.visible = _dropdown_open
		_style_dropdown()
	)
	top.add_child(_dropdown_btn)

	# Pills de Era (I II III IV V Livre)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	top.add_child(scroll)

	_era_pills = HBoxContainer.new()
	_era_pills.alignment = BoxContainer.ALIGNMENT_CENTER
	_era_pills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_era_pills.add_theme_constant_override("separation", 2)
	scroll.add_child(_era_pills)

	var codex_btn := Button.new()
	codex_btn.text = "Códice"
	codex_btn.custom_minimum_size = Vector2(68, 40)
	codex_btn.flat = true
	codex_btn.add_theme_font_size_override("font_size", 13)
	codex_btn.add_theme_color_override("font_color", Color("#e0a81e"))
	codex_btn.pressed.connect(func():
		_codex_panel.visible = not _codex_panel.visible
		if _codex_panel.visible:
			_dropdown_open = false
			_dropdown_panel.visible = false
			_render_codex()
	)
	top.add_child(codex_btn)

	# Status discreto logo abaixo do topo
	var sub_top := VBoxContainer.new()
	sub_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sub_top.offset_top = 52
	sub_top.offset_left = 72
	sub_top.offset_right = -72
	sub_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(sub_top)

	_mode_chip = Label.new()
	_mode_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_chip.add_theme_font_size_override("font_size", 11)
	sub_top.add_child(_mode_chip)

	_progress_label = Label.new()
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.add_theme_font_size_override("font_size", 11)
	_progress_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.58))
	sub_top.add_child(_progress_label)

	_facts_label = Label.new()
	_facts_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_facts_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_facts_label.add_theme_font_size_override("font_size", 11)
	_facts_label.add_theme_color_override("font_color", Color(0.98, 0.72, 0.68, 0.88))
	sub_top.add_child(_facts_label)

	# Drop-down esquerdo com ícones vetoriais
	_dropdown_panel = PanelContainer.new()
	_dropdown_panel.visible = false
	_dropdown_panel.position = Vector2(12, 58)
	_dropdown_panel.custom_minimum_size = Vector2(214, 0)
	layer.add_child(_dropdown_panel)

	_dropdown_list = VBoxContainer.new()
	_dropdown_list.add_theme_constant_override("separation", 4)
	_dropdown_panel.add_child(_dropdown_list)

	# Voz flutuante (Axiom / Rigor)
	var caption_box := VBoxContainer.new()
	caption_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	caption_box.offset_top = -130
	caption_box.offset_bottom = -58
	caption_box.offset_left = 18
	caption_box.offset_right = -18
	caption_box.alignment = BoxContainer.ALIGNMENT_END
	caption_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(caption_box)

	_speech_sub = Label.new()
	_speech_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_sub.add_theme_font_size_override("font_size", 11)
	caption_box.add_child(_speech_sub)

	_speech_main = Label.new()
	_speech_main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_main.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_main.add_theme_font_size_override("font_size", 15)
	_speech_main.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.94))
	caption_box.add_child(_speech_main)

	# Rodapé enxuto
	var bot := HBoxContainer.new()
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.offset_left = 14
	bot.offset_right = -14
	bot.offset_top = -50
	bot.offset_bottom = -10
	bot.alignment = BoxContainer.ALIGNMENT_END
	bot.add_theme_constant_override("separation", 8)
	layer.add_child(bot)

	_next_era_btn = Button.new()
	_next_era_btn.text = "Próxima Era →"
	_next_era_btn.visible = false
	_next_era_btn.custom_minimum_size = Vector2(124, 38)
	_next_era_btn.pressed.connect(_next_era)
	bot.add_child(_next_era_btn)

	_undo_btn = Button.new()
	_undo_btn.text = "↩"
	_undo_btn.flat = true
	_undo_btn.custom_minimum_size = Vector2(44, 38)
	_undo_btn.pressed.connect(_undo)
	bot.add_child(_undo_btn)

	var clear_btn := Button.new()
	clear_btn.text = "↺"
	clear_btn.flat = true
	clear_btn.custom_minimum_size = Vector2(44, 38)
	clear_btn.pressed.connect(func(): switch_era(current_era))
	bot.add_child(clear_btn)

	var intro_btn := Button.new()
	intro_btn.text = "Gênesis"
	intro_btn.flat = true
	intro_btn.custom_minimum_size = Vector2(72, 38)
	intro_btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.45))
	intro_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/genesis.tscn"))
	bot.add_child(intro_btn)

	_build_codex_modal(layer)


func _style_dropdown() -> void:
	var is_proof := (mode == Mode.PROOF)
	var accent := Color("#ef5347") if is_proof else Color("#e0a81e")
	var bg := Color(0.16, 0.05, 0.05, 0.96) if is_proof else Color(0.08, 0.09, 0.12, 0.95)

	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.68)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(10)
	_dropdown_panel.add_theme_stylebox_override("panel", sb)

	var bsb := StyleBoxFlat.new()
	bsb.bg_color = bg
	bsb.border_color = Color(accent.r, accent.g, accent.b, 0.72)
	bsb.set_border_width_all(1)
	bsb.set_corner_radius_all(10)
	bsb.set_content_margin_all(8)
	_dropdown_btn.add_theme_stylebox_override("normal", bsb)
	_dropdown_btn.add_theme_stylebox_override("hover", bsb)
	_dropdown_btn.add_theme_stylebox_override("pressed", bsb)
	_dropdown_btn.add_theme_color_override("font_color", accent)
	_dropdown_btn.text = ("⚠ Prova" if is_proof else "☰ Menu") + (" ▴" if _dropdown_open else " ▾")


func _refresh_ui() -> void:
	_style_dropdown()

	# Era Pills
	for c in _era_pills.get_children():
		c.queue_free()
	var all_eras: Array = ["I", "II", "III", "IV", "V", "SANDBOX"]
	for eid in all_eras:
		var btn := Button.new()
		btn.flat = true
		btn.custom_minimum_size = Vector2(36 if eid != "SANDBOX" else 52, 34)
		btn.text = "Livre" if eid == "SANDBOX" else eid
		btn.add_theme_font_size_override("font_size", 12)
		var is_cur: bool = (eid == current_era)
		var era_done: bool = (eid != "SANDBOX" and completed.has(EraData.ERAS[eid]["wall"]))
		if is_cur:
			btn.add_theme_color_override("font_color", Color("#e0a81e"))
		elif era_done:
			btn.add_theme_color_override("font_color", Color("#56b87f"))
		else:
			btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.45))
		var cap: String = eid
		btn.pressed.connect(func(): switch_era(cap))
		_era_pills.add_child(btn)

	if mode == Mode.PROOF:
		_mode_chip.text = "MODO DEMONSTRAÇÃO"
		_mode_chip.add_theme_color_override("font_color", Color("#ef5347"))
	elif current_era == "SANDBOX":
		_mode_chip.text = "SANDBOX LIVRE"
		_mode_chip.add_theme_color_override("font_color", Color("#56b87f"))
	else:
		var ed: Dictionary = EraData.ERAS[current_era]
		_mode_chip.text = "ERA %s · %s" % [current_era, String(ed["name"]).to_upper()]
		_mode_chip.add_theme_color_override("font_color", ed["color"])

	if current_era == "SANDBOX":
		_progress_label.text = "%d / 32 no Códice" % completed.size()
	else:
		var keys: Array = EraData.ERAS[current_era]["keys"]
		var dcount := 0
		for k in keys:
			if completed.has(k):
				dcount += 1
		_progress_label.text = "%d / %d descobertas" % [dcount, keys.size()]

	_facts_label.text = "  ·  ".join(proof.get_summary_list()) if mode == Mode.PROOF else ""

	# Preenche o drop-down esquerdo com ícones vetoriais GeoIcon
	for c in _dropdown_list.get_children():
		c.queue_free()

	var is_proof := (mode == Mode.PROOF)
	var accent := Color("#ef5347") if is_proof else Color("#e0a81e")
	var list: Array = ProofEngine.get_proof_tools(active_proof) if is_proof else (EraData.SANDBOX_TOOLS if current_era == "SANDBOX" else EraData.ERAS[current_era]["tools"])

	for tdef in list:
		var tid: String = tdef["id"]
		var row_btn := Button.new()
		row_btn.flat = true
		row_btn.custom_minimum_size = Vector2(194, 44)
		row_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

		var hbox := HBoxContainer.new()
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 10)
		row_btn.add_child(hbox)

		var ic := GeoIcon.new()
		var sel := (active_tool == tid and not is_proof)
		ic.setup(String(tdef["icon"]), accent if (sel or is_proof) else Color(0.95, 0.92, 0.88, 0.85), Vector2(28, 28))
		hbox.add_child(ic)

		var lbl := Label.new()
		lbl.text = String(tdef["label"])
		lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", accent if sel else Color(0.95, 0.92, 0.88, 0.92))
		hbox.add_child(lbl)

		row_btn.pressed.connect(func():
			if not is_proof:
				active_tool = tid
				pending_first = {}
				_dropdown_open = false
				_dropdown_panel.visible = false
				AudioSynth.play_proximity(0.22)
			else:
				_handle_proof_tool(tid)
			_refresh_ui()
			queue_redraw()
		)
		_dropdown_list.add_child(row_btn)

	_undo_btn.visible = not is_proof
	_undo_btn.disabled = history.is_empty()


func _build_codex_modal(layer: CanvasLayer) -> void:
	_codex_panel = PanelContainer.new()
	_codex_panel.visible = false
	_codex_panel.set_anchors_preset(Control.PRESET_CENTER)
	_codex_panel.offset_left = -300
	_codex_panel.offset_right = 300
	_codex_panel.offset_top = -245
	_codex_panel.offset_bottom = 245
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.07, 0.10, 0.97)
	sb.border_color = Color(0.88, 0.66, 0.12, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(16)
	_codex_panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(_codex_panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	_codex_panel.add_child(root_v)

	var header := HBoxContainer.new()
	root_v.add_child(header)

	var title := Label.new()
	title.text = "CÓDICE DE EUCLIDES"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("#e0a81e"))
	header.add_child(title)

	var rev_btn := CheckBox.new()
	rev_btn.text = "Estudo"
	rev_btn.add_theme_font_size_override("font_size", 11)
	rev_btn.toggled.connect(func(on: bool):
		_codex_reveal_all = on
		_render_codex()
	)
	header.add_child(rev_btn)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.flat = true
	close_btn.custom_minimum_size = Vector2(36, 36)
	close_btn.pressed.connect(func(): _codex_panel.visible = false)
	header.add_child(close_btn)

	var tscroll := ScrollContainer.new()
	tscroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(tscroll)

	_codex_tabs = HBoxContainer.new()
	_codex_tabs.add_theme_constant_override("separation", 4)
	tscroll.add_child(_codex_tabs)

	for tab in ["Todas", "I", "II", "III", "IV", "V", "Créditos"]:
		var b := Button.new()
		b.text = tab
		b.flat = true
		b.add_theme_font_size_override("font_size", 12)
		var cap: String = tab
		b.pressed.connect(func():
			_codex_filter = cap
			_render_codex()
		)
		_codex_tabs.add_child(b)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(scroll)

	_codex_content = VBoxContainer.new()
	_codex_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_content.add_theme_constant_override("separation", 10)
	scroll.add_child(_codex_content)


func _render_codex() -> void:
	for b in _codex_tabs.get_children():
		if b is Button:
			b.add_theme_color_override("font_color", Color("#e0a81e") if b.text == _codex_filter else Color(0.95, 0.92, 0.88, 0.55))

	for c in _codex_content.get_children():
		c.queue_free()

	if _codex_filter == "Créditos":
		var lbl := Label.new()
		lbl.text = CodexData.get_credits_text()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.85, 0.88))
		_codex_content.add_child(lbl)
		return

	for entry in CodexData.get_entries():
		if _codex_filter != "Todas" and entry["era"] != _codex_filter:
			continue
		var unlocked: bool = _codex_reveal_all or completed.has(entry["stage"])
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 3)

		var k_lbl := Label.new()
		var prefix := ("Era %s · " % entry["era"]) if _codex_filter == "Todas" else ""
		k_lbl.text = ("%s%s — %s" % [prefix, entry["kind"], entry["title"]]) if unlocked else ("🔒 %s%s — %s" % [prefix, entry["kind"], entry["title"]])
		k_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		k_lbl.add_theme_font_size_override("font_size", 13)
		k_lbl.add_theme_color_override("font_color", Color("#e0a81e") if unlocked else Color(0.7, 0.7, 0.7, 0.45))
		box.add_child(k_lbl)

		if unlocked:
			var s_lbl := Label.new()
			s_lbl.text = entry["statement"]
			s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			s_lbl.add_theme_font_size_override("font_size", 12)
			s_lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.85, 0.88))
			box.add_child(s_lbl)

			if String(entry["proof"]) != "":
				var p_lbl := Label.new()
				p_lbl.text = entry["proof"]
				p_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				p_lbl.add_theme_font_size_override("font_size", 12)
				p_lbl.add_theme_color_override("font_color", Color(0.65, 0.82, 0.96, 0.92))
				box.add_child(p_lbl)

			var d_lbl := Label.new()
			d_lbl.text = "Depende de: %s" % entry["deps"]
			d_lbl.add_theme_font_size_override("font_size", 11)
			d_lbl.add_theme_color_override("font_color", Color(0.85, 0.82, 0.75, 0.45))
			box.add_child(d_lbl)

		box.add_child(HSeparator.new())
		_codex_content.add_child(box)


# =========================================================================
# PROVAS CONTRA RIGOR (MODO DEMONSTRAÇÃO VERMELHO)
# =========================================================================
func _enter_proof(proof_id: String, rigor_line: String) -> void:
	mode = Mode.PROOF
	active_proof = proof_id
	proof.reset(proof_id)
	rigor_active = true
	rigor_shake = 1.0
	proximity = 0.25
	_dropdown_open = true
	_dropdown_panel.visible = true
	_set_speech("rigor", rigor_line)
	AudioSynth.play_chord([196.0, 233.08], 1.3, 0.09)
	_refresh_ui()
	queue_redraw()


func _handle_proof_tool(rule_id: String) -> void:
	var res := proof.apply_rule(active_proof, rule_id)
	if res.get("ok", false):
		proximity = float(res.get("prox", 0.5))
		if res.get("done", false):
			var pid := active_proof
			mode = Mode.BUILD
			active_proof = ""
			rigor_active = false
			_dropdown_open = false
			_dropdown_panel.visible = false
			_trigger_discovery(pid, String(res["msg"]))
		else:
			AudioSynth.play_proximity(proximity)
			_set_speech("axiom", String(res["msg"]))
	else:
		rigor_shake = 0.65
		proximity = maxf(0.1, proximity - 0.14)
		AudioSynth.play_piano(164.81, 0.85, 0.12)
		_set_speech("rigor", String(res.get("msg", "Isso não fecha a brecha.")))


# =========================================================================
# DETECÇÃO ORGÂNICA DE DESCOBERTAS (ERAS I → V)
# =========================================================================
func _count_type(tp: String) -> int:
	var n := 0
	for o in objects:
		if o.get("type", "") == tp:
			n += 1
	return n


func _check_discoveries() -> void:
	if current_era == "SANDBOX":
		AudioSynth.play_proximity(0.5)
		return

	var ev := GeoEngine.evaluate(objects)
	var pts: Dictionary = ev["points"]
	var by_id: Dictionary = ev["by_id"]
	var lines := _count_type("line")
	var segs := _count_type("segment")
	var rays := _count_type("ray")
	var circs := _count_type("circle")
	var pbs := _count_type("perp_bisector")
	var pars := _count_type("parallel")

	match current_era:
		"I":
			if not completed.has("1.1") and lines >= 1:
				_trigger_discovery("1.1", "Axioma 1: por dois pontos distintos passa uma única reta.")
				return
			if not completed.has("1.3") and lines >= 1:
				for o in objects:
					if o.get("type", "") != "line": continue
					var g := GeoEngine.resolve_geom(o, pts, by_id)
					if g.is_empty(): continue
					var on_c := 0
					var off_c := 0
					for pid in pts:
						var d := GeoEngine.point_line_dist(pts[pid]["pos"], g)
						if d < 0.14: on_c += 1
						elif d > 0.35: off_c += 1
					if on_c >= 2 and off_c >= 1:
						_trigger_discovery("1.3", "Axioma 2: nasceu um ponto fora da reta — existe um plano!")
						return
			if completed.has("1.1") and completed.has("1.3") and not completed.has("1.5") and lines >= 3:
				_enter_proof("1.5", "Como sabe que essas 3 retas são distintas?")
				return

		"II":
			if not completed.has("2.2") and segs >= 1:
				_trigger_discovery("2.2", "Def. 2.1.1: nasceu o Segmento AB (com começo e fim).")
				return
			if not completed.has("2.3") and rays >= 1:
				_trigger_discovery("2.3", "Def. 2.1.2: nasceu a Semirreta (origem e direção).")
				return
			if not completed.has("2.1") and pts.size() >= 4:
				_trigger_discovery("2.1", "Axiomas 3 e 4: um ponto está entre outros dois (A − C − B).")
				return
			if completed.has("2.1") and not completed.has("2.4") and pts.size() >= 5:
				_trigger_discovery("2.4", "Axioma 5: entre quaisquer dois pontos sempre cabe outro — infinitos!")
				return
			if not completed.has("2.5") and lines >= 1:
				_trigger_discovery("2.5", "Axioma 6: toda reta separa o plano em dois semiplanos!")
				return
			if completed.has("2.5") and not completed.has("2.6") and (lines >= 2 or segs >= 2):
				_enter_proof("2.6", "A reta entrou no triângulo. Prove que ela sai por outro lado!")
				return

		"III":
			if not completed.has("3.1") and circs >= 1:
				_trigger_discovery("3.1", "Postulado III: o Compasso traz igualdade de raios.")
				return
			if not completed.has("3.2") and circs >= 2:
				_enter_proof("3.2", "Dois círculos se cruzaram. Por que os 3 lados são iguais?")
				return
			if not completed.has("3.3") and pbs >= 1:
				_enter_proof("3.3", "Como sabe que a Mediatriz corta exatamente no meio (AM = MB)?")
				return
			if completed.has("3.3") and not completed.has("3.4") and (circs >= 3 or pbs >= 2):
				_enter_proof("3.4", "Prove que a Bissetriz divide o ângulo em duas partes iguais!")
				return
			if completed.has("3.3") and not completed.has("3.5") and (lines >= 1 or pbs >= 1):
				_trigger_discovery("3.5", "Teo. 3.2.7: por qualquer ponto da reta passa uma única perpendicular.")
				return
			if completed.has("3.5") and not completed.has("3.6") and (lines >= 1 or segs >= 2):
				_trigger_discovery("3.6", "Teo. 5.1.1: o ângulo externo é maior que cada interno não adjacente!")
				return

		"IV":
			if not completed.has("4.1") and pars >= 1:
				_trigger_discovery("4.1", "Axioma 15 (Playfair): a única paralela existe!")
				return
			if completed.has("4.1") and not completed.has("4.2") and (pars >= 1 or lines >= 1):
				_enter_proof("4.2", "Prove que os ângulos de qualquer triângulo somam 180°!")
				return
			if completed.has("4.2") and not completed.has("4.3") and (pbs >= 1 or pars >= 2):
				_trigger_discovery("4.3", "Prop. I.46: nasceu o Quadrado perfeito!")
				return
			if completed.has("4.3") and not completed.has("4.4") and (segs >= 4 or circs >= 1 or pars >= 2):
				_enter_proof("4.4", "Mostre que os quadrados dos catetos somam o da hipotenusa!")
				return

		"V":
			if not completed.has("5.1") and pts.size() >= 4:
				_trigger_discovery("5.1", "Axioma de Arquimedes: passos finitos superam qualquer distância.")
				return
			if not completed.has("5.2") and circs >= 2:
				_trigger_discovery("5.2", "Princípio da Interseção: dois círculos garantem o ponto comum!")
				return
			if not completed.has("5.3") and pars >= 1:
				_enter_proof("5.3", "Prove que um feixe de paralelas preserva proporções (Tales)!")
				return
			if completed.has("5.3") and not completed.has("5.4") and (circs >= 1 and segs >= 2):
				_enter_proof("5.4", "Prove que o ângulo inscrito no semicírculo é sempre 90°!")
				return

	# Feedback quente/frio (piano + lâmpada!)
	var score := float(lines + segs + rays + circs + pbs + pars) * 0.22 + float(maxi(0, pts.size() - 2)) * 0.1
	proximity = maxf(proximity, clampf(score, 0.1, 0.85))
	AudioSynth.play_proximity(proximity)


# =========================================================================
# INTERAÇÃO
# =========================================================================
func _push_history() -> void:
	history.append(JSON.stringify(objects))
	if history.size() > 40:
		history.pop_front()


func _undo() -> void:
	if history.is_empty():
		return
	var parsed = JSON.parse_string(history.pop_back())
	if parsed is Array:
		objects = parsed
	pending_first = {}
	_refresh_ui()
	queue_redraw()


func _find_snap(world_pos: Vector2, state: Dictionary, include_lines: bool = false) -> Dictionary:
	var v := _get_view()
	var thresh := 28.0 / float(v["scale"])
	var pts: Dictionary = state["points"]
	var by_id: Dictionary = state["by_id"]

	var best := {}
	var best_d := thresh
	for pid in pts:
		var p: Vector2 = pts[pid]["pos"]
		var d := world_pos.distance_to(p)
		if d < best_d:
			best_d = d
			best = {"kind": "point", "id": pid, "pos": p}
	if not best.is_empty():
		return best

	var geoms: Array = []
	for o in objects:
		if o.get("type", "") in ["line", "segment", "ray", "circle", "perp_bisector", "parallel"]:
			geoms.append(o)

	for i in range(geoms.size()):
		for j in range(i + 1, geoms.size()):
			var inters := GeoEngine.pair_intersections(geoms[i], geoms[j], pts, by_id)
			for idx in range(inters.size()):
				var d := world_pos.distance_to(inters[idx])
				if d < best_d:
					best_d = d
					best = {"kind": "intersection", "o1": geoms[i]["id"], "o2": geoms[j]["id"], "idx": idx, "pos": inters[idx]}
	if not best.is_empty():
		return best

	if include_lines:
		var best_ld := 18.0 / float(v["scale"])
		for o in geoms:
			if o.get("type", "") == "circle":
				continue
			var g := GeoEngine.resolve_geom(o, pts, by_id)
			if g.is_empty():
				continue
			var d := GeoEngine.point_line_dist(world_pos, g)
			if d < best_ld:
				best_ld = d
				best = {"kind": "line", "line_id": o["id"], "pos": world_pos}
	return best


func _ensure_point(snap: Dictionary, world_pos: Vector2) -> String:
	if not snap.is_empty() and snap.get("kind", "") == "point":
		return String(snap["id"])
	var pid := "p%d" % id_counter
	id_counter += 1
	if not snap.is_empty() and snap.get("kind", "") == "intersection":
		objects.append({"id": pid, "type": "intersection", "o1": snap["o1"], "o2": snap["o2"], "idx": snap["idx"], "label": ""})
	else:
		objects.append({"id": pid, "type": "point", "x": world_pos.x, "y": world_pos.y, "label": ""})
	return pid


func _unhandled_input(event: InputEvent) -> void:
	if _codex_panel.visible:
		return

	if event is InputEventMouseMotion:
		hover_world = _to_world(event.position)
		if dragging_id != "":
			for o in objects:
				if o["id"] == dragging_id and o["type"] == "point":
					o["x"] = clampf(hover_world.x, -4.8, 4.8)
					o["y"] = clampf(hover_world.y, -2.6, 2.6)
					break
			queue_redraw()
			return
		snap_target = _find_snap(hover_world, GeoEngine.evaluate(objects), active_tool == "parallel" and pending_first.is_empty())
		queue_redraw()
		return

	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if not event.pressed:
		dragging_id = ""
		return

	if _dropdown_open and event.position.x > 240:
		_dropdown_open = false
		_dropdown_panel.visible = false
		_style_dropdown()

	if event.position.distance_to(_axiom_pos()) < 42.0:
		_give_axiom_hint()
		return

	if mode != Mode.BUILD:
		return

	hover_world = _to_world(event.position)
	var state := GeoEngine.evaluate(objects)
	var snap := _find_snap(hover_world, state, active_tool == "parallel" and pending_first.is_empty())

	if active_tool == "move":
		if not snap.is_empty() and snap.get("kind", "") == "point":
			for o in objects:
				if o["id"] == snap["id"] and o["type"] == "point":
					dragging_id = o["id"]
					break
		return

	# Era I — tocar em cruzamento de 2 retas
	if current_era == "I" and not snap.is_empty() and snap.get("kind", "") == "intersection":
		if not completed.has("1.2"):
			_trigger_discovery("1.2", "Def. 1.1.1a: chamamos esse ponto comum de interseção (não cria ponto novo).", snap["pos"])
			return
		if not completed.has("1.4"):
			_enter_proof("1.4", "E se essas duas retas compartilhassem outro ponto Q? Prove!")
			return

	if active_tool == "point":
		_push_history()
		var pid := _ensure_point(snap, hover_world)
		var ev := GeoEngine.evaluate(objects)
		if ev["points"].has(pid):
			_spawn_ripple(_to_screen(ev["points"][pid]["pos"]), Color("#60a5fa"), 70.0)
		_check_discoveries()
		_refresh_ui()
		queue_redraw()
		return

	if active_tool == "parallel":
		if pending_first.is_empty():
			if not snap.is_empty() and snap.get("kind", "") == "line":
				pending_first = {"line_id": snap["line_id"]}
				AudioSynth.play_proximity(0.35)
				queue_redraw()
			else:
				_set_speech("axiom", "Toque primeiro sobre uma reta ou segmento existente.")
		else:
			_push_history()
			var pid := _ensure_point(snap, hover_world)
			objects.append({"id": "par%d" % id_counter, "type": "parallel", "line_id": pending_first["line_id"], "p": pid, "color": Color("#2a7b4f")})
			id_counter += 1
			pending_first = {}
			_check_discoveries()
			_refresh_ui()
			queue_redraw()
		return

	# Ferramentas de 2 pontos: line, segment, ray, circle, perp_bisector
	if pending_first.is_empty():
		_push_history()
		var p1 := _ensure_point(snap, hover_world)
		pending_first = {"p1": p1}
		AudioSynth.play_proximity(maxf(0.22, proximity))
		queue_redraw()
	else:
		var p1_id: String = pending_first["p1"]
		var p2_id := _ensure_point(snap, hover_world)
		if p2_id == p1_id:
			return
		match active_tool:
			"line":
				objects.append({"id": "l%d" % id_counter, "type": "line", "p1": p1_id, "p2": p2_id})
			"segment":
				objects.append({"id": "s%d" % id_counter, "type": "segment", "p1": p1_id, "p2": p2_id, "color": Color("#e0a81e")})
			"ray":
				objects.append({"id": "ray%d" % id_counter, "type": "ray", "p1": p1_id, "p2": p2_id, "color": Color("#60a5fa")})
			"circle":
				objects.append({"id": "c%d" % id_counter, "type": "circle", "c": p1_id, "p": p2_id})
			"perp_bisector":
				objects.append({"id": "pb%d" % id_counter, "type": "perp_bisector", "p1": p1_id, "p2": p2_id, "color": Color("#60a5fa")})
				id_counter += 1
				objects.append({"id": "m%d" % id_counter, "type": "midpoint", "p1": p1_id, "p2": p2_id, "label": "M"})
		id_counter += 1
		pending_first = {}
		_check_discoveries()
		_refresh_ui()
		queue_redraw()


# =========================================================================
# RENDERIZAÇÃO & ATMOSFERA
# =========================================================================
func _process(delta: float) -> void:
	t += delta
	rigor_alpha = lerpf(rigor_alpha, 1.0 if rigor_active else 0.0, delta * 3.5)
	rigor_shake = maxf(0.0, rigor_shake - delta * 2.2)
	axiom_pulse = maxf(0.0, axiom_pulse - delta * 2.0)
	bulb_flash = maxf(0.0, bulb_flash - delta * 1.4)
	lightbulb_glow = lerpf(lightbulb_glow, proximity, delta * 2.2)

	for i in range(ripples.size() - 1, -1, -1):
		var rp: Dictionary = ripples[i]
		rp["r"] = lerpf(float(rp["r"]), float(rp["max_r"]), delta * 3.0)
		rp["a"] = float(rp["a"]) * pow(0.2, delta)
		if float(rp["a"]) < 0.015:
			ripples.remove_at(i)

	queue_redraw()


func _draw_lightbulb_bg(vp: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#0d0f14"), true)
	var intensity := clampf(base_warmth * 0.16 + lightbulb_glow * 0.22 + bulb_flash * 0.34, 0.0, 0.56)
	if intensity <= 0.005:
		return
	var center := vp * 0.5
	var max_r := maxf(vp.x, vp.y) * 0.58
	for i in range(5):
		var frac := 1.0 - float(i) * 0.18
		var a := intensity * (0.16 + float(i) * 0.04)
		var col := Color("#ef5347") if (mode == Mode.PROOF and i >= 2) else Color("#e0a81e")
		draw_circle(center, max_r * frac, Color(col.r, col.g, col.b, a * 0.38))


func _draw_axiom_avatar(pos: Vector2) -> void:
	var breathe := 1.0 + sin(t * 2.1) * 0.12 + axiom_pulse * 0.3
	var glow := 1.25 if speaker_now == "axiom" else 0.8
	draw_circle(pos, 26.0 * breathe, Color(0.88, 0.66, 0.12, 0.11 * glow))
	draw_arc(pos, 14.0 * breathe, 0.0, TAU, 36, Color(0.88, 0.66, 0.12, 0.58 * glow), 1.5, true)
	draw_arc(pos, 8.0, t * 0.7, t * 0.7 + PI * 1.4, 24, Color(0.96, 0.86, 0.58, 0.78 * glow), 1.3, true)
	draw_circle(pos, 3.8, Color(0.99, 0.96, 0.85, 0.95 * glow))


func _draw_rigor_avatar(pos: Vector2) -> void:
	if rigor_alpha <= 0.02:
		return
	var shake_vec := Vector2(sin(t * 50.0), cos(t * 43.0)) * rigor_shake * 5.0
	var p := pos + shake_vec
	var r := 15.0 + rigor_shake * 5.0
	var rot := t * (0.55 + rigor_shake * 2.2)
	draw_circle(p, r * 1.85, Color(0.84, 0.21, 0.17, 0.14 * rigor_alpha))
	var poly := PackedVector2Array()
	for i in range(4):
		var ang := rot + float(i) * PI * 0.5
		poly.append(p + Vector2(cos(ang), sin(ang)) * r)
	poly.append(poly[0])
	draw_polyline(poly, Color(0.94, 0.33, 0.28, 0.9 * rigor_alpha), 1.9, true)
	draw_circle(p, 3.4, Color(0.98, 0.76, 0.73, 0.95 * rigor_alpha))


func _draw() -> void:
	var vp := get_viewport_rect().size
	_draw_lightbulb_bg(vp)

	for s in stars:
		var tw := 0.5 + 0.5 * sin(t * float(s["sp"]) + float(s["ph"]))
		draw_circle(Vector2(float(s["nx"]) * vp.x, float(s["ny"]) * vp.y), float(s["r"]), Color(0.95, 0.92, 0.88, float(s["a"]) * tw))

	var state := GeoEngine.evaluate(objects)
	var pts: Dictionary = state["points"]
	var by_id: Dictionary = state["by_id"]

	_draw_axiom_avatar(_axiom_pos())
	_draw_rigor_avatar(_rigor_pos())

	# Objetos geométricos
	for o in objects:
		var tp: String = o.get("type", "")
		if tp in ["point", "intersection", "midpoint"]:
			continue
		var g := GeoEngine.resolve_geom(o, pts, by_id)
		if g.is_empty():
			continue
		var col: Color = o.get("color", Color(0.95, 0.92, 0.88, 0.78))
		if tp == "circle":
			draw_arc(_to_screen(g["center"]), float(g["r"]) * float(_get_view()["scale"]), 0.0, TAU, 96, Color(0.38, 0.65, 0.98, 0.52), 1.6, true)
		elif tp == "segment":
			draw_line(_to_screen(pts[o["p1"]]["pos"]), _to_screen(pts[o["p2"]]["pos"]), col, 2.6, true)
		elif tp == "ray":
			var p1: Vector2 = g["p1"]
			var dir: Vector2 = g["dir"]
			draw_line(_to_screen(p1), _to_screen(p1 + dir * 18.0), col, 2.2, true)
		else:
			var p1: Vector2 = g["p1"]
			var dir: Vector2 = g["dir"]
			var line_col := Color("#ef5347") if (mode == Mode.PROOF and proof.has_fact("coincident")) else col
			if tp == "perp_bisector" or tp == "parallel":
				draw_dashed_line(_to_screen(p1 - dir * 18.0), _to_screen(p1 + dir * 18.0), line_col, 2.1, 8.0, true)
			else:
				draw_line(_to_screen(p1 - dir * 18.0), _to_screen(p1 + dir * 18.0), line_col, 1.9, true)

	# Ghost preview
	if mode == Mode.BUILD and not pending_first.is_empty():
		var target_w: Vector2 = snap_target["pos"] if not snap_target.is_empty() else hover_world
		if active_tool == "parallel" and pending_first.has("line_id") and by_id.has(pending_first["line_id"]):
			var ref_l := GeoEngine.resolve_geom(by_id[pending_first["line_id"]], pts, by_id)
			if not ref_l.is_empty():
				var d: Vector2 = ref_l["dir"]
				draw_dashed_line(_to_screen(target_w - d * 18.0), _to_screen(target_w + d * 18.0), Color(0.16, 0.72, 0.42, 0.58), 1.8, 6.0, true)
		elif pending_first.has("p1") and pts.has(pending_first["p1"]):
			var p1: Vector2 = pts[pending_first["p1"]]["pos"]
			var sp1 := _to_screen(p1)
			var sp2 := _to_screen(target_w)
			if active_tool == "circle":
				draw_arc(sp1, sp1.distance_to(sp2), 0.0, TAU, 72, Color(0.38, 0.65, 0.98, 0.46), 1.5, true)
			elif active_tool == "segment":
				draw_dashed_line(sp1, sp2, Color(0.88, 0.66, 0.12, 0.65), 1.8, 5.0, true)
			elif active_tool == "ray":
				var gl := GeoEngine.line_from_points(p1, target_w)
				if not gl.is_empty():
					var d: Vector2 = gl["dir"]
					draw_dashed_line(sp1, _to_screen(p1 + d * 18.0), Color(0.38, 0.65, 0.98, 0.5), 1.6, 5.0, true)
			elif active_tool == "line":
				var gl := GeoEngine.line_from_points(p1, target_w)
				if not gl.is_empty():
					var d: Vector2 = gl["dir"]
					draw_dashed_line(_to_screen(p1 - d * 18.0), _to_screen(p1 + d * 18.0), Color(0.95, 0.92, 0.88, 0.45), 1.6, 5.0, true)
			elif active_tool == "perp_bisector":
				var mid := (p1 + target_w) * 0.5
				var diff := target_w - p1
				var gl := GeoEngine.line_from_points(mid, mid + Vector2(-diff.y, diff.x))
				if not gl.is_empty():
					var d: Vector2 = gl["dir"]
					draw_dashed_line(_to_screen(mid - d * 18.0), _to_screen(mid + d * 18.0), Color(0.38, 0.65, 0.98, 0.55), 1.6, 6.0, true)

	# Anel de snap
	if not snap_target.is_empty() and snap_target.get("kind", "") != "line":
		var scol := Color("#ef5347") if snap_target.get("kind", "") == "intersection" else Color("#e0a81e")
		draw_arc(_to_screen(snap_target["pos"]), 14.0, 0.0, TAU, 28, scol, 2.2, true)

	# Ondas
	for rp in ripples:
		var rc: Color = rp["col"]
		rc.a = float(rp["a"])
		draw_arc(rp["pos"], float(rp["r"]), 0.0, TAU, 48, rc, 1.5, true)

	# Pontos luminosos
	var font := ThemeDB.fallback_font
	for pid in pts:
		var info: Dictionary = pts[pid]
		var sp := _to_screen(info["pos"])
		var is_sel: bool = (pending_first.has("p1") and pending_first["p1"] == pid)
		if is_sel:
			draw_arc(sp, 14.0, 0.0, TAU, 24, Color("#e0a81e"), 2.0, true)
		var col := Color("#e0a81e") if info["given"] else Color("#60a5fa")
		draw_circle(sp, 14.0, Color(col.r, col.g, col.b, 0.16))
		draw_circle(sp, 5.6, Color(0.98, 0.96, 0.93, 0.96))
		var lbl: String = info.get("label", "")
		if lbl != "" and font != null:
			draw_string(font, sp + Vector2(10, -8), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.92, 0.88, 0.72))
