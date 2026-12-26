extends Node2D
## Tabuleiro minimalista das Eras Axiomáticas com os personagens Axiom e Rigor.
## Interface quase invisível: o plano vazio, a geometria e as vozes de Axiom e Rigor.

const WORLD_HALF_H: float = 3.1

const TOOLS := [
	{"id": "move", "label": "Mover", "req": ""},
	{"id": "point", "label": "Ponto", "req": "incidence"},
	{"id": "line", "label": "Reta", "req": "incidence"},
	{"id": "segment", "label": "Segmento", "req": "order"},
	{"id": "circle", "label": "Círculo", "req": "congruence"},
	{"id": "perp_bisector", "label": "Mediatriz", "req": "macro:bisector"},
	{"id": "parallel", "label": "Paralela", "req": "parallels"},
]

var stages: Array[Dictionary] = []
var stage_idx: int = 0
var sandbox_mode: bool = false
var sandbox_axioms: Array[String] = ["incidence", "order", "congruence", "parallels"]
var completed: Dictionary = {}
var unlocked_macros: Dictionary = {}

var objects: Array = []
var history: Array[String] = []
var id_counter: int = 1
var active_tool: String = "line"
var pending_first: Dictionary = {}
var hover_world := Vector2.ZERO
var snap_target: Dictionary = {}
var dragging_id: String = ""

# Atmosfera e personagens
var t: float = 0.0
var stars: Array[Dictionary] = []
var ripples: Array[Dictionary] = []
var axiom_alpha: float = 1.0
var rigor_alpha: float = 0.0
var rigor_focus: float = 0.0 # 0 = observando no canto, 1 = testando a construção!
var speaker_now: String = "axiom"
var speech_main: String = ""
var speech_sub: String = ""
var show_hint: bool = false

# Animação de desafio do Rigor (Drag Test)
var anim_active: bool = false
var anim_t: float = 0.0
var anim_free_given: Array = []
var anim_passed: bool = false
var anim_override: Dictionary = {}

# UI minimalista flutuante
var _era_label: Label
var _stage_bar: HBoxContainer
var _tool_bar: HBoxContainer
var _speech_sub: Label
var _speech_main: Label
var _hint_label: Label
var _verify_btn: Button
var _next_btn: Button
var _undo_btn: Button
var _mode_btn: Button
var _sandbox_row: HBoxContainer
var _wall_panel: PanelContainer
var _wall_badge: Label
var _wall_title: Label
var _wall_body: Label
var _wall_unlock_btn: Button


func _ready() -> void:
	stages = GeoStages.get_stages()
	_init_stars()
	_build_ui()
	load_stage(0)


func _init_stars() -> void:
	stars.clear()
	for _i in range(44):
		stars.append({
			"nx": randf(),
			"ny": randf(),
			"r": randf_range(0.6, 1.5),
			"a": randf_range(0.04, 0.13),
			"sp": randf_range(0.35, 0.95),
			"ph": randf_range(0.0, TAU),
		})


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


func _active_axioms() -> Array:
	if sandbox_mode:
		return sandbox_axioms
	return stages[stage_idx]["axioms"]


func _tool_unlocked(tool_def: Dictionary) -> bool:
	var req: String = tool_def["req"]
	if req == "":
		return true
	var axs := _active_axioms()
	if req.begins_with("macro:"):
		var m := req.substr(6)
		if sandbox_mode:
			return "congruence" in axs
		return unlocked_macros.has(m) or (m in stages[stage_idx].get("macros", []))
	return req in axs


func _set_speech(who: String, text: String, sub_override: String = "") -> void:
	speaker_now = who
	speech_main = text
	if sub_override != "":
		speech_sub = sub_override
	else:
		speech_sub = "AXIOM" if who == "axiom" else "RIGOR"
	_speech_sub.text = speech_sub.to_upper()
	_speech_sub.add_theme_color_override(
		"font_color",
		Color("#e0a81e") if who == "axiom" else Color("#ef5347")
	)
	_speech_main.text = speech_main


func _spawn_ripple(p: Vector2, col: Color, max_r: float = 120.0) -> void:
	ripples.append({"pos": p, "r": 4.0, "max_r": max_r, "a": 0.62, "col": col})


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# Topo ultra-discreto
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 20
	top.offset_top = 12
	top.offset_right = -20
	top.offset_bottom = 42
	top.add_theme_constant_override("separation", 10)
	layer.add_child(top)

	_era_label = Label.new()
	_era_label.add_theme_font_size_override("font_size", 11)
	_era_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.52))
	top.add_child(_era_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	top.add_child(scroll)

	_stage_bar = HBoxContainer.new()
	_stage_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_stage_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_bar.add_theme_constant_override("separation", 2)
	scroll.add_child(_stage_bar)

	var intro_btn := Button.new()
	intro_btn.text = "Gênesis"
	intro_btn.flat = true
	intro_btn.add_theme_font_size_override("font_size", 12)
	intro_btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.5))
	intro_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/genesis.tscn"))
	top.add_child(intro_btn)

	_mode_btn = Button.new()
	_mode_btn.text = "Sandbox"
	_mode_btn.flat = true
	_mode_btn.add_theme_font_size_override("font_size", 12)
	_mode_btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.55))
	_mode_btn.pressed.connect(_toggle_mode)
	top.add_child(_mode_btn)

	# Sandbox toggles (aparecem só no modo Sandbox, discretos no topo)
	_sandbox_row = HBoxContainer.new()
	_sandbox_row.visible = false
	_sandbox_row.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_sandbox_row.offset_left = 20
	_sandbox_row.offset_right = -20
	_sandbox_row.offset_top = 46
	_sandbox_row.offset_bottom = 74
	_sandbox_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_sandbox_row.add_theme_constant_override("separation", 14)
	layer.add_child(_sandbox_row)

	for ax in GeoStages.AXIOMS:
		var chk := CheckBox.new()
		chk.text = ax["name"]
		chk.button_pressed = true
		chk.add_theme_font_size_override("font_size", 12)
		var aid: String = ax["id"]
		chk.toggled.connect(func(on: bool):
			if on and not (aid in sandbox_axioms):
				sandbox_axioms.append(aid)
			elif not on and aid in sandbox_axioms:
				sandbox_axioms.erase(aid)
			_refresh_ui()
			queue_redraw()
		)
		_sandbox_row.add_child(chk)

	# Voz poética flutuante (Axiom / Rigor) + dica sutil acima das ferramentas
	var caption_box := VBoxContainer.new()
	caption_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	caption_box.offset_top = -126
	caption_box.offset_bottom = -58
	caption_box.offset_left = 24
	caption_box.offset_right = -24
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
	_speech_main.add_theme_font_size_override("font_size", 17)
	_speech_main.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.92))
	caption_box.add_child(_speech_main)

	_hint_label = Label.new()
	_hint_label.visible = false
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint_label.add_theme_font_size_override("font_size", 12)
	_hint_label.add_theme_color_override("font_color", Color(0.88, 0.66, 0.12, 0.8))
	caption_box.add_child(_hint_label)

	# Barra inferior minimalista (sem caixa pesada, só botões leves)
	var bottom := HBoxContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 20
	bottom.offset_right = -20
	bottom.offset_top = -48
	bottom.offset_bottom = -12
	bottom.add_theme_constant_override("separation", 8)
	layer.add_child(bottom)

	_tool_bar = HBoxContainer.new()
	_tool_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tool_bar.add_theme_constant_override("separation", 4)
	bottom.add_child(_tool_bar)

	var hint_btn := Button.new()
	hint_btn.text = "?"
	hint_btn.flat = true
	hint_btn.tooltip_text = "Dica"
	hint_btn.pressed.connect(func():
		show_hint = not show_hint
		_hint_label.visible = show_hint
	)
	bottom.add_child(hint_btn)

	_undo_btn = Button.new()
	_undo_btn.text = "↩"
	_undo_btn.flat = true
	_undo_btn.tooltip_text = "Desfazer"
	_undo_btn.pressed.connect(_undo)
	bottom.add_child(_undo_btn)

	var clear_btn := Button.new()
	clear_btn.text = "↺"
	clear_btn.flat = true
	clear_btn.tooltip_text = "Limpar"
	clear_btn.pressed.connect(_reset_current)
	bottom.add_child(clear_btn)

	_verify_btn = Button.new()
	_verify_btn.text = "Provar"
	_verify_btn.pressed.connect(_run_drag_test)
	bottom.add_child(_verify_btn)

	_next_btn = Button.new()
	_next_btn.text = "Avançar →"
	_next_btn.visible = false
	_next_btn.pressed.connect(func(): load_stage(stage_idx + 1))
	bottom.add_child(_next_btn)

	# Modal minimalista de Muro / Desbloqueio de Axioma
	_wall_panel = PanelContainer.new()
	_wall_panel.visible = false
	_wall_panel.set_anchors_preset(Control.PRESET_CENTER)
	_wall_panel.offset_left = -220
	_wall_panel.offset_right = 220
	_wall_panel.offset_top = -120
	_wall_panel.offset_bottom = 120
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.12, 0.94)
	sb.border_color = Color(0.88, 0.66, 0.12, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(22)
	_wall_panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(_wall_panel)

	var wcol := VBoxContainer.new()
	wcol.add_theme_constant_override("separation", 10)
	_wall_panel.add_child(wcol)

	_wall_badge = Label.new()
	_wall_badge.add_theme_color_override("font_color", Color("#ef5347"))
	_wall_badge.add_theme_font_size_override("font_size", 11)
	wcol.add_child(_wall_badge)

	_wall_title = Label.new()
	_wall_title.add_theme_font_size_override("font_size", 18)
	_wall_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wcol.add_child(_wall_title)

	_wall_body = Label.new()
	_wall_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wall_body.add_theme_font_size_override("font_size", 13)
	_wall_body.add_theme_color_override("font_color", Color(0.92, 0.90, 0.85, 0.85))
	wcol.add_child(_wall_body)

	var wrow := HBoxContainer.new()
	wrow.alignment = BoxContainer.ALIGNMENT_END
	wrow.add_theme_constant_override("separation", 10)
	wcol.add_child(wrow)

	var wclose := Button.new()
	wclose.text = "Ver plano"
	wclose.flat = true
	wclose.pressed.connect(func(): _wall_panel.visible = false)
	wrow.add_child(wclose)

	_wall_unlock_btn = Button.new()
	_wall_unlock_btn.pressed.connect(func():
		completed[stages[stage_idx]["id"]] = true
		_wall_panel.visible = false
		AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.4, 0.085)
		load_stage(stage_idx + 1)
	)
	wrow.add_child(_wall_unlock_btn)


func _toggle_mode() -> void:
	sandbox_mode = not sandbox_mode
	_mode_btn.text = "Jornada" if sandbox_mode else "Sandbox"
	_stage_bar.visible = not sandbox_mode
	_sandbox_row.visible = sandbox_mode
	_verify_btn.visible = not sandbox_mode
	_next_btn.visible = false
	_wall_panel.visible = false
	if sandbox_mode:
		objects = [
			{"id": "A", "type": "point", "x": -1.8, "y": -0.5, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.8, "y": -0.5, "label": "B", "given": true},
		]
		history.clear()
		pending_first = {}
		active_tool = "line"
		_era_label.text = "SANDBOX"
		_set_speech("axiom", "Ligue e desligue axiomas acima para explorar livremente.")
		_refresh_ui()
		queue_redraw()
	else:
		load_stage(stage_idx)


func load_stage(idx: int) -> void:
	stage_idx = clampi(idx, 0, stages.size() - 1)
	var st := stages[stage_idx]
	objects = (st["objects"] as Array).duplicate(true)
	history.clear()
	pending_first = {}
	dragging_id = ""
	anim_active = false
	anim_override = {}
	rigor_focus = 0.0
	show_hint = false
	_hint_label.visible = false
	_next_btn.visible = completed.has(st["id"]) and stage_idx < stages.size() - 1
	_wall_panel.visible = false
	active_tool = st.get("default_tool", "line")

	_set_speech(st.get("speaker", "axiom"), st.get("line", ""))
	if st.get("speaker", "axiom") == "rigor":
		AudioSynth.play_tone(220.0, 1.3, 0.065)
	else:
		AudioSynth.play_tone(329.63, 1.2, 0.05)

	_refresh_ui()
	queue_redraw()


func _refresh_ui() -> void:
	for c in _stage_bar.get_children():
		c.queue_free()
	for i in range(stages.size()):
		var st := stages[i]
		var btn := Button.new()
		btn.flat = true
		var done := completed.has(st["id"])
		var cur := (i == stage_idx and not sandbox_mode)
		btn.text = ("● " if cur else ("✓ " if done else "")) + String(st["short"])
		btn.add_theme_font_size_override("font_size", 11)
		if cur:
			btn.add_theme_color_override("font_color", Color("#e0a81e"))
		elif done:
			btn.add_theme_color_override("font_color", Color("#56b87f"))
		else:
			btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.4))
		var captured := i
		btn.pressed.connect(func(): load_stage(captured))
		_stage_bar.add_child(btn)

	# Só mostra ferramentas desbloqueadas (zero poluição visual!)
	for c in _tool_bar.get_children():
		c.queue_free()
	for tdef in TOOLS:
		if not _tool_unlocked(tdef):
			continue
		var btn := Button.new()
		btn.flat = true
		var tid: String = tdef["id"]
		btn.text = String(tdef["label"])
		btn.add_theme_font_size_override("font_size", 13)
		if active_tool == tid:
			btn.add_theme_color_override("font_color", Color("#e0a81e"))
		else:
			btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.65))
		btn.pressed.connect(func():
			active_tool = tid
			pending_first = {}
			_refresh_ui()
			queue_redraw()
		)
		_tool_bar.add_child(btn)

	if not sandbox_mode:
		var st := stages[stage_idx]
		var era_id: String = st["era"]
		for ax in GeoStages.AXIOMS:
			if ax["id"] == era_id:
				_era_label.text = "%s · %s" % [String(ax["era"]).to_upper(), String(ax["name"]).to_upper()]
		_hint_label.text = st.get("hint", "")
		_verify_btn.text = "Enfrentar Rigor" if st.get("rigor_present", false) else "Provar"

	_undo_btn.disabled = history.is_empty()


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


func _reset_current() -> void:
	if sandbox_mode:
		objects = [
			{"id": "A", "type": "point", "x": -1.8, "y": -0.5, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.8, "y": -0.5, "label": "B", "given": true},
		]
		history.clear()
		pending_first = {}
		_refresh_ui()
		queue_redraw()
	else:
		load_stage(stage_idx)


func _find_snap(world_pos: Vector2, state: Dictionary, include_lines: bool) -> Dictionary:
	var v := _get_view()
	var thresh := 18.0 / float(v["scale"])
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
		if o.get("type", "") in ["line", "segment", "circle", "perp_bisector", "parallel"]:
			geoms.append(o)

	for i in range(geoms.size()):
		for j in range(i + 1, geoms.size()):
			var inters := GeoEngine.pair_intersections(geoms[i], geoms[j], pts, by_id)
			for idx in range(inters.size()):
				var d := world_pos.distance_to(inters[idx])
				if d < best_d:
					best_d = d
					best = {
						"kind": "intersection",
						"o1": geoms[i]["id"],
						"o2": geoms[j]["id"],
						"idx": idx,
						"pos": inters[idx],
					}
	if not best.is_empty():
		return best

	if include_lines:
		var best_ld := 14.0 / float(v["scale"])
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
		objects.append({
			"id": pid,
			"type": "intersection",
			"o1": snap["o1"],
			"o2": snap["o2"],
			"idx": snap["idx"],
			"label": "",
		})
	else:
		objects.append({"id": pid, "type": "point", "x": world_pos.x, "y": world_pos.y, "label": ""})
	return pid


func _unhandled_input(event: InputEvent) -> void:
	if _wall_panel.visible or anim_active:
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
		var st := GeoEngine.evaluate(objects)
		snap_target = _find_snap(hover_world, st, active_tool == "parallel" and pending_first.is_empty())
		queue_redraw()

	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			dragging_id = ""
			return
		hover_world = _to_world(event.position)
		var state := GeoEngine.evaluate(objects)
		var snap := _find_snap(hover_world, state, active_tool == "parallel" and pending_first.is_empty())

		if active_tool == "move":
			if not snap.is_empty() and snap["kind"] == "point":
				for o in objects:
					if o["id"] == snap["id"] and o["type"] == "point":
						dragging_id = o["id"]
						break
			return

		if active_tool == "point":
			_push_history()
			var pid := _ensure_point(snap, hover_world)
			var st2 := GeoEngine.evaluate(objects)
			if st2["points"].has(pid):
				_spawn_ripple(_to_screen(st2["points"][pid]["pos"]), Color("#60a5fa"), 65.0)
			AudioSynth.play_tone(329.63, 0.7, 0.06)
			_refresh_ui()
			queue_redraw()
			return

		if active_tool == "parallel":
			if pending_first.is_empty():
				if not snap.is_empty() and snap["kind"] == "line":
					pending_first = {"line_id": snap["line_id"]}
					AudioSynth.play_tone(293.66, 0.6, 0.05)
					queue_redraw()
				else:
					_set_speech("axiom", "Toque primeiro sobre uma reta existente.")
			else:
				_push_history()
				var pid := _ensure_point(snap, hover_world)
				objects.append({
					"id": "par%d" % id_counter,
					"type": "parallel",
					"line_id": pending_first["line_id"],
					"p": pid,
					"color": GeoStages.BYRNE_GREEN,
				})
				id_counter += 1
				pending_first = {}
				AudioSynth.play_tone(440.0, 1.0, 0.07)
				_refresh_ui()
				queue_redraw()
			return

		if pending_first.is_empty():
			_push_history()
			var p1 := _ensure_point(snap, hover_world)
			pending_first = {"p1": p1}
			AudioSynth.play_tone(261.63, 0.5, 0.045)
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
					objects.append({"id": "s%d" % id_counter, "type": "segment", "p1": p1_id, "p2": p2_id, "color": GeoStages.BYRNE_RED})
				"circle":
					objects.append({"id": "c%d" % id_counter, "type": "circle", "c": p1_id, "p": p2_id})
				"perp_bisector":
					objects.append({"id": "pb%d" % id_counter, "type": "perp_bisector", "p1": p1_id, "p2": p2_id, "color": Color("#60a5fa")})
					id_counter += 1
					objects.append({"id": "m%d" % id_counter, "type": "midpoint", "p1": p1_id, "p2": p2_id, "label": "M"})
			id_counter += 1
			pending_first = {}
			AudioSynth.play_tone(392.0, 0.9, 0.065)
			_refresh_ui()
			queue_redraw()


func _run_drag_test() -> void:
	var st := stages[stage_idx]
	if st.get("is_wall", false):
		_wall_badge.text = st["wall_badge"]
		_wall_title.text = st["wall_title"]
		_wall_body.text = st["wall_body"]
		_wall_unlock_btn.text = st["wall_unlock"]
		_wall_panel.visible = true
		AudioSynth.play_tone(207.65, 1.8, 0.09)
		return

	var base_state := GeoEngine.evaluate(objects)
	if not GeoStages.check_stage(st["id"], objects, base_state):
		if st.get("rigor_present", false):
			_set_speech("rigor", "Ainda não há nada provado aí. Tente novamente.")
			AudioSynth.play_tone(185.0, 0.8, 0.07)
		else:
			_set_speech("axiom", "Ainda falta completar a construção.")
			AudioSynth.play_tone(220.0, 0.7, 0.06)
		return

	anim_free_given.clear()
	for o in objects:
		if o.get("type", "") == "point" and o.get("given", false):
			anim_free_given.append(o)

	anim_passed = true
	for k in range(18):
		var ov := {}
		for fp in anim_free_given:
			var ang := TAU * float(k) / 18.0 + randf_range(-0.2, 0.2)
			var mag := randf_range(0.22, 0.55)
			ov[fp["id"]] = Vector2(float(fp["x"]) + cos(ang) * mag, float(fp["y"]) + sin(ang) * mag)
		var p_state := GeoEngine.evaluate(objects, ov)
		if not GeoStages.check_stage(st["id"], objects, p_state):
			anim_passed = false
			break

	if st.get("rigor_present", false):
		_set_speech("rigor", st.get("rigor_challenge", "Vou tentar quebrar isso…"))
		AudioSynth.play_tone(233.08, 0.9, 0.08)

	anim_active = true
	anim_t = 0.0


func _process(delta: float) -> void:
	t += delta

	# Presença suave de Axiom e Rigor
	var target_rigor := 1.0 if (not sandbox_mode and stages[stage_idx].get("rigor_present", false)) else 0.0
	rigor_alpha = lerpf(rigor_alpha, target_rigor, delta * 3.0)
	rigor_focus = lerpf(rigor_focus, 1.0 if anim_active else 0.0, delta * 4.5)

	for i in range(ripples.size() - 1, -1, -1):
		var rp: Dictionary = ripples[i]
		rp["r"] = lerpf(float(rp["r"]), float(rp["max_r"]), delta * 3.0)
		rp["a"] = float(rp["a"]) * pow(0.2, delta)
		if float(rp["a"]) < 0.015:
			ripples.remove_at(i)

	if anim_active:
		anim_t += delta / 1.05
		if anim_t >= 1.0:
			anim_active = false
			anim_override = {}
			var st := stages[stage_idx]
			if anim_passed:
				completed[st["id"]] = true
				if st.has("unlocks_macro"):
					unlocked_macros[st["unlocks_macro"]] = true
				var msg: String = st.get("rigor_defeat", st.get("success", "Provado!"))
				_set_speech("rigor" if st.get("rigor_present", false) else "axiom", msg)
				_spawn_ripple(get_viewport_rect().size * 0.5, Color("#e0a81e"), 260.0)
				AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.4, 0.085)
				if stage_idx < stages.size() - 1:
					_next_btn.visible = true
				_refresh_ui()
			else:
				_set_speech("rigor", "Ha! Quebrou assim que eu puxei os pontos. Prove de verdade!")
				AudioSynth.play_tone(164.81, 1.1, 0.09)
	else:
		if anim_override.is_empty():
			pass

	if anim_active:
		var amp := sin(anim_t * PI) * 0.38
		var ov := {}
		for i in range(anim_free_given.size()):
			var fp: Dictionary = anim_free_given[i]
			ov[fp["id"]] = Vector2(
				float(fp["x"]) + cos(anim_t * TAU + float(i) * 1.9) * amp,
				float(fp["y"]) + sin(anim_t * TAU + float(i) * 1.3) * amp
			)
		anim_override = ov

	queue_redraw()


func _draw_axiom_avatar(pos: Vector2) -> void:
	var breathe := 1.0 + sin(t * 2.0) * 0.12
	var glow_boost := 1.4 if speaker_now == "axiom" else 0.75
	draw_circle(pos, 26.0 * breathe, Color(0.88, 0.66, 0.12, 0.08 * glow_boost))
	draw_arc(pos, 14.0 * breathe, 0.0, TAU, 36, Color(0.88, 0.66, 0.12, 0.48 * glow_boost), 1.3, true)
	draw_arc(pos, 8.0, t * 0.7, t * 0.7 + PI * 1.4, 24, Color(0.95, 0.85, 0.55, 0.7 * glow_boost), 1.2, true)
	draw_circle(pos, 3.6, Color(0.98, 0.94, 0.82, 0.92 * glow_boost))


func _draw_rigor_avatar(pos: Vector2, pts: Dictionary) -> void:
	if rigor_alpha <= 0.02:
		return
	var pulse := 1.0 + sin(t * 3.1) * 0.08
	var boost := 1.35 if (speaker_now == "rigor" or rigor_focus > 0.1) else 0.8
	var a := rigor_alpha * minf(1.0, boost)
	var r := (14.0 + rigor_focus * 5.0) * pulse
	var rot := t * (0.45 + rigor_focus * 2.2)

	# Raios de teste de Rigor puxando os pontos livres!
	if rigor_focus > 0.05:
		for fp in anim_free_given:
			if pts.has(fp["id"]):
				draw_dashed_line(pos, _to_screen(pts[fp["id"]]["pos"]), Color(0.94, 0.33, 0.28, rigor_focus * 0.45), 1.4, 6.0, true)

	draw_circle(pos, r * 1.7, Color(0.84, 0.21, 0.17, 0.11 * a))
	var poly := PackedVector2Array()
	for i in range(4):
		var ang := rot + float(i) * PI * 0.5
		poly.append(pos + Vector2(cos(ang), sin(ang)) * r)
	poly.append(poly[0])
	draw_polyline(poly, Color(0.94, 0.33, 0.28, 0.85 * a), 1.6, true)
	draw_circle(pos, 3.2, Color(0.98, 0.75, 0.72, 0.9 * a))


func _draw() -> void:
	var vp := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#0d0f14"), true)

	# Poeira estelar sutil
	for s in stars:
		var tw := 0.5 + 0.5 * sin(t * float(s["sp"]) + float(s["ph"]))
		draw_circle(Vector2(float(s["nx"]) * vp.x, float(s["ny"]) * vp.y), float(s["r"]), Color(0.95, 0.92, 0.88, float(s["a"]) * tw))

	# Grade pontilhada quase invisível
	var gx := -6.0
	while gx <= 6.0:
		var gy := -3.0
		while gy <= 3.0:
			draw_circle(_to_screen(Vector2(gx, gy)), 1.0, Color(0.95, 0.92, 0.88, 0.04))
			gy += 0.5
		gx += 0.5

	var state := GeoEngine.evaluate(objects, anim_override)
	var pts: Dictionary = state["points"]
	var by_id: Dictionary = state["by_id"]

	# Avatares vivos de Axiom (esquerda) e Rigor (direita)
	_draw_axiom_avatar(Vector2(54, 96))
	var rigor_home := Vector2(vp.x - 54, 96)
	var rigor_attack := Vector2(vp.x * 0.5, 92)
	_draw_rigor_avatar(rigor_home.lerp(rigor_attack, rigor_focus), pts)

	# Objetos geométricos
	for o in objects:
		var tp: String = o.get("type", "")
		if tp in ["point", "intersection", "midpoint"]:
			continue
		var g := GeoEngine.resolve_geom(o, pts, by_id)
		if g.is_empty():
			continue
		var given: bool = o.get("given", false)
		var col: Color = o.get("color", Color(0.95, 0.92, 0.88, 0.82 if given else 0.68))

		if tp == "circle":
			var sc := _to_screen(g["center"])
			var sr: float = float(g["r"]) * float(_get_view()["scale"])
			draw_arc(sc, sr, 0.0, TAU, 96, Color(0.38, 0.65, 0.98, 0.5), 1.5, true)
		elif tp == "segment":
			var a := _to_screen(pts[o["p1"]]["pos"])
			var b := _to_screen(pts[o["p2"]]["pos"])
			draw_line(a, b, col, 2.7 if given else 2.3, true)
		else:
			var p1: Vector2 = g["p1"]
			var dir: Vector2 = g["dir"]
			var sa := _to_screen(p1 - dir * 18.0)
			var sb := _to_screen(p1 + dir * 18.0)
			if tp == "perp_bisector" or tp == "parallel":
				draw_dashed_line(sa, sb, col, 2.1, 8.0, true)
			else:
				draw_line(sa, sb, col, 2.0 if given else 1.6, true)

	# Pré-visualização (ghost)
	if not pending_first.is_empty():
		var target_w: Vector2 = snap_target["pos"] if not snap_target.is_empty() else hover_world
		if active_tool == "parallel" and pending_first.has("line_id"):
			var ref_l := GeoEngine.resolve_geom(by_id[pending_first["line_id"]], pts, by_id)
			if not ref_l.is_empty():
				var d: Vector2 = ref_l["dir"]
				draw_dashed_line(_to_screen(target_w - d * 18.0), _to_screen(target_w + d * 18.0), Color(0.16, 0.72, 0.42, 0.58), 1.8, 6.0, true)
		elif pending_first.has("p1") and pts.has(pending_first["p1"]):
			var p1: Vector2 = pts[pending_first["p1"]]["pos"]
			var sp1 := _to_screen(p1)
			var sp2 := _to_screen(target_w)
			if active_tool == "circle":
				draw_arc(sp1, sp1.distance_to(sp2), 0.0, TAU, 72, Color(0.38, 0.65, 0.98, 0.45), 1.4, true)
			elif active_tool == "segment":
				draw_dashed_line(sp1, sp2, Color(0.88, 0.66, 0.12, 0.68), 1.8, 5.0, true)
			elif active_tool == "line":
				var gl := GeoEngine.line_from_points(p1, target_w)
				if not gl.is_empty():
					var d: Vector2 = gl["dir"]
					draw_dashed_line(_to_screen(p1 - d * 18.0), _to_screen(p1 + d * 18.0), Color(0.95, 0.92, 0.88, 0.44), 1.5, 5.0, true)
			elif active_tool == "perp_bisector":
				var mid := (p1 + target_w) * 0.5
				var diff := target_w - p1
				var gl := GeoEngine.line_from_points(mid, mid + Vector2(-diff.y, diff.x))
				if not gl.is_empty():
					var d: Vector2 = gl["dir"]
					draw_dashed_line(_to_screen(mid - d * 18.0), _to_screen(mid + d * 18.0), Color(0.38, 0.65, 0.98, 0.55), 1.6, 6.0, true)

	# Anel de snap
	if not snap_target.is_empty() and snap_target.get("kind", "") != "line":
		draw_arc(_to_screen(snap_target["pos"]), 12.0, 0.0, TAU, 28, Color("#e0a81e"), 2.0, true)

	# Ondas
	for rp in ripples:
		var rc: Color = rp["col"]
		rc.a = float(rp["a"])
		draw_arc(rp["pos"], float(rp["r"]), 0.0, TAU, 48, rc, 1.4, true)

	# Pontos luminosos
	var font := ThemeDB.fallback_font
	for pid in pts:
		var info: Dictionary = pts[pid]
		var sp := _to_screen(info["pos"])
		var given: bool = info["given"]
		var is_free: bool = info["free"]
		var col := Color("#e0a81e") if (is_free and given) else (Color("#f2ece0") if is_free else Color("#60a5fa"))
		draw_circle(sp, 14.0 if given else 10.0, Color(col.r, col.g, col.b, 0.14))
		draw_circle(sp, 5.5 if given else 4.4, Color(0.98, 0.96, 0.93, 0.95))
		var lbl: String = info.get("label", "")
		if lbl != "" and font != null:
			draw_string(font, sp + Vector2(10, -8), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.92, 0.88, 0.72))
