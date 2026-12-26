extends Node2D
## Tabuleiro interativo das Eras Axiomáticas em Godot 4.
## Motor DAG + snap em interseções + Drag Test animado + Muros + Sandbox.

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

var anim_active: bool = false
var anim_t: float = 0.0
var anim_free_given: Array = []
var anim_passed: bool = false
var anim_override: Dictionary = {}

# UI
var _stage_bar: HBoxContainer
var _tool_bar: HBoxContainer
var _era_label: Label
var _title_label: Label
var _desc_label: Label
var _hint_label: Label
var _toast_label: Label
var _count_label: Label
var _next_btn: Button
var _verify_btn: Button
var _undo_btn: Button
var _mode_btn: Button
var _wall_panel: PanelContainer
var _wall_badge: Label
var _wall_title: Label
var _wall_body: Label
var _wall_unlock_btn: Button
var _sandbox_box: VBoxContainer
var _mission_box: VBoxContainer


func _ready() -> void:
	stages = GeoStages.get_stages()
	_build_ui()
	load_stage(0)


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


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# Top bar (Stage strip + Mode switch)
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 14
	top.offset_top = 10
	top.offset_right = -14
	top.offset_bottom = 44
	top.add_theme_constant_override("separation", 6)
	layer.add_child(top)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	top.add_child(scroll)

	_stage_bar = HBoxContainer.new()
	_stage_bar.add_theme_constant_override("separation", 5)
	scroll.add_child(_stage_bar)

	var intro_btn := Button.new()
	intro_btn.text = "Gênesis"
	intro_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/genesis.tscn"))
	top.add_child(intro_btn)

	_mode_btn = Button.new()
	_mode_btn.text = "Sandbox"
	_mode_btn.pressed.connect(_toggle_mode)
	top.add_child(_mode_btn)

	# Bottom Tool Palette
	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 14
	bottom.offset_right = -14
	bottom.offset_bottom = -12
	bottom.offset_top = -56
	layer.add_child(bottom)

	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 8)
	bottom.add_child(brow)

	_tool_bar = HBoxContainer.new()
	_tool_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tool_bar.add_theme_constant_override("separation", 5)
	brow.add_child(_tool_bar)

	_count_label = Label.new()
	_count_label.text = "0 obj"
	_count_label.add_theme_font_size_override("font_size", 12)
	brow.add_child(_count_label)

	_undo_btn = Button.new()
	_undo_btn.text = "↩ Desfazer"
	_undo_btn.pressed.connect(_undo)
	brow.add_child(_undo_btn)

	var clear_btn := Button.new()
	clear_btn.text = "↺ Limpar"
	clear_btn.pressed.connect(_reset_current)
	brow.add_child(clear_btn)

	# Side Mission Card (Top Right)
	var side := PanelContainer.new()
	side.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	side.offset_left = -310
	side.offset_right = -14
	side.offset_top = 56
	side.offset_bottom = 330
	layer.add_child(side)

	var scol := VBoxContainer.new()
	scol.add_theme_constant_override("separation", 8)
	side.add_child(scol)

	_mission_box = VBoxContainer.new()
	_mission_box.add_theme_constant_override("separation", 7)
	scol.add_child(_mission_box)

	_era_label = Label.new()
	_era_label.add_theme_font_size_override("font_size", 11)
	_era_label.add_theme_color_override("font_color", Color("#e0a81e"))
	_mission_box.add_child(_era_label)

	_title_label = Label.new()
	_title_label.add_theme_font_size_override("font_size", 16)
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mission_box.add_child(_title_label)

	_desc_label = Label.new()
	_desc_label.add_theme_font_size_override("font_size", 13)
	_desc_label.add_theme_color_override("font_color", Color(0.86, 0.84, 0.78, 0.85))
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mission_box.add_child(_desc_label)

	_hint_label = Label.new()
	_hint_label.visible = false
	_hint_label.add_theme_font_size_override("font_size", 12)
	_hint_label.add_theme_color_override("font_color", Color("#e0a81e"))
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mission_box.add_child(_hint_label)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 6)
	_mission_box.add_child(btn_row)

	_verify_btn = Button.new()
	_verify_btn.text = "Testar (Drag Test)"
	_verify_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_verify_btn.pressed.connect(_run_drag_test)
	btn_row.add_child(_verify_btn)

	var hint_btn := Button.new()
	hint_btn.text = "Dica"
	hint_btn.pressed.connect(func(): _hint_label.visible = not _hint_label.visible)
	btn_row.add_child(hint_btn)

	_next_btn = Button.new()
	_next_btn.text = "Próxima etapa →"
	_next_btn.visible = false
	_next_btn.pressed.connect(func(): load_stage(stage_idx + 1))
	_mission_box.add_child(_next_btn)

	_toast_label = Label.new()
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.add_theme_font_size_override("font_size", 12)
	_mission_box.add_child(_toast_label)

	# Sandbox Axiom Toggles
	_sandbox_box = VBoxContainer.new()
	_sandbox_box.visible = false
	_sandbox_box.add_theme_constant_override("separation", 6)
	scol.add_child(_sandbox_box)

	var sb_title := Label.new()
	sb_title.text = "Sandbox de Axiomas"
	sb_title.add_theme_font_size_override("font_size", 15)
	_sandbox_box.add_child(sb_title)

	for ax in GeoStages.AXIOMS:
		var chk := CheckBox.new()
		chk.text = "%s · %s" % [ax["era"], ax["name"]]
		chk.button_pressed = true
		var aid: String = ax["id"]
		chk.toggled.connect(func(on: bool):
			if on and not (aid in sandbox_axioms):
				sandbox_axioms.append(aid)
			elif not on and aid in sandbox_axioms:
				sandbox_axioms.erase(aid)
			_refresh_ui()
			queue_redraw()
		)
		_sandbox_box.add_child(chk)

	# Wall Modal
	_wall_panel = PanelContainer.new()
	_wall_panel.visible = false
	_wall_panel.set_anchors_preset(Control.PRESET_CENTER)
	_wall_panel.offset_left = -220
	_wall_panel.offset_right = 220
	_wall_panel.offset_top = -125
	_wall_panel.offset_bottom = 125
	layer.add_child(_wall_panel)

	var wcol := VBoxContainer.new()
	wcol.add_theme_constant_override("separation", 10)
	_wall_panel.add_child(wcol)

	_wall_badge = Label.new()
	_wall_badge.add_theme_color_override("font_color", Color("#ef5347"))
	_wall_badge.add_theme_font_size_override("font_size", 12)
	wcol.add_child(_wall_badge)

	_wall_title = Label.new()
	_wall_title.add_theme_font_size_override("font_size", 18)
	_wall_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wcol.add_child(_wall_title)

	_wall_body = Label.new()
	_wall_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_wall_body.add_theme_font_size_override("font_size", 13)
	wcol.add_child(_wall_body)

	var wrow := HBoxContainer.new()
	wrow.alignment = BoxContainer.ALIGNMENT_END
	wrow.add_theme_constant_override("separation", 8)
	wcol.add_child(wrow)

	var wclose := Button.new()
	wclose.text = "Fechar"
	wclose.pressed.connect(func(): _wall_panel.visible = false)
	wrow.add_child(wclose)

	_wall_unlock_btn = Button.new()
	_wall_unlock_btn.pressed.connect(func():
		completed[stages[stage_idx]["id"]] = true
		_wall_panel.visible = false
		load_stage(stage_idx + 1)
	)
	wrow.add_child(_wall_unlock_btn)


func _toggle_mode() -> void:
	sandbox_mode = not sandbox_mode
	_mode_btn.text = "Jornada" if sandbox_mode else "Sandbox"
	_mission_box.visible = not sandbox_mode
	_sandbox_box.visible = sandbox_mode
	_stage_bar.visible = not sandbox_mode
	_wall_panel.visible = false
	if sandbox_mode:
		objects = [
			{"id": "A", "type": "point", "x": -1.8, "y": -0.5, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.8, "y": -0.5, "label": "B", "given": true},
		]
		history.clear()
		pending_first = {}
		active_tool = "line"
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
	_hint_label.visible = false
	_next_btn.visible = completed.has(st["id"]) and stage_idx < stages.size() - 1
	_toast_label.text = ""
	_wall_panel.visible = false
	active_tool = st.get("default_tool", "line")
	_refresh_ui()
	queue_redraw()


func _refresh_ui() -> void:
	for c in _stage_bar.get_children():
		c.queue_free()
	for i in range(stages.size()):
		var st := stages[i]
		var btn := Button.new()
		var done := completed.has(st["id"])
		btn.text = ("✓ " if done else "") + String(st["short"])
		btn.disabled = (i == stage_idx and not sandbox_mode)
		var captured := i
		btn.pressed.connect(func(): load_stage(captured))
		_stage_bar.add_child(btn)

	for c in _tool_bar.get_children():
		c.queue_free()
	for tdef in TOOLS:
		var unlocked := _tool_unlocked(tdef)
		var btn := Button.new()
		var tid: String = tdef["id"]
		btn.text = ("" if unlocked else "🔒 ") + String(tdef["label"])
		btn.disabled = not unlocked
		if active_tool == tid and unlocked:
			btn.modulate = Color("#e0a81e")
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
		var era_txt := era_id.to_upper()
		for ax in GeoStages.AXIOMS:
			if ax["id"] == era_id:
				era_txt = "%s — %s" % [String(ax["era"]).to_upper(), String(ax["name"]).to_upper()]
		_era_label.text = era_txt
		_title_label.text = st["title"]
		_desc_label.text = st["desc"]
		_hint_label.text = st.get("hint", "")

	_undo_btn.disabled = history.is_empty()
	_count_label.text = "%d obj" % objects.size()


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
					o["y"] = clampf(hover_world.y, -2.8, 2.8)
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
			_ensure_point(snap, hover_world)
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
					_toast_label.text = "Clique primeiro sobre uma reta existente."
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
		AudioSynth.play_tone(220.0, 1.8, 0.09)
		return

	var base_state := GeoEngine.evaluate(objects)
	if not GeoStages.check_stage(st["id"], objects, base_state):
		_toast_label.text = "Ainda não cumpre o objetivo desta fase."
		AudioSynth.play_tone(196.0, 0.6, 0.07)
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

	anim_active = true
	anim_t = 0.0


func _process(delta: float) -> void:
	if not anim_active:
		return
	anim_t += delta / 0.85
	if anim_t >= 1.0:
		anim_active = false
		anim_override = {}
		var st := stages[stage_idx]
		if anim_passed:
			completed[st["id"]] = true
			if st.has("unlocks_macro"):
				unlocked_macros[st["unlocks_macro"]] = true
			_toast_label.text = st.get("success", "Muito bem!")
			AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.2, 0.08)
			if stage_idx < stages.size() - 1:
				_next_btn.visible = true
			_refresh_ui()
		else:
			_toast_label.text = "Quebrou no Drag Test! Use as regras geométricas."
			AudioSynth.play_tone(185.0, 0.9, 0.08)
		queue_redraw()
		return

	var amp := sin(anim_t * PI) * 0.36
	var ov := {}
	for i in range(anim_free_given.size()):
		var fp: Dictionary = anim_free_given[i]
		ov[fp["id"]] = Vector2(
			float(fp["x"]) + cos(anim_t * TAU + float(i) * 1.9) * amp,
			float(fp["y"]) + sin(anim_t * TAU + float(i) * 1.3) * amp
		)
	anim_override = ov
	queue_redraw()


func _draw() -> void:
	var vp := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#0d0f14"), true)

	# Grade pontilhada sutil
	var gx := -6.0
	while gx <= 6.0:
		var gy := -3.5
		while gy <= 3.5:
			draw_circle(_to_screen(Vector2(gx, gy)), 1.3, Color(0.95, 0.92, 0.88, 0.07))
			gy += 0.5
		gx += 0.5

	var state := GeoEngine.evaluate(objects, anim_override)
	var pts: Dictionary = state["points"]
	var by_id: Dictionary = state["by_id"]

	# Objetos geométricos
	for o in objects:
		var t: String = o.get("type", "")
		if t in ["point", "intersection", "midpoint"]:
			continue
		var g := GeoEngine.resolve_geom(o, pts, by_id)
		if g.is_empty():
			continue
		var given: bool = o.get("given", false)
		var col: Color = o.get("color", Color(0.95, 0.92, 0.88, 0.86 if given else 0.72))

		if t == "circle":
			var sc := _to_screen(g["center"])
			var sr: float = float(g["r"]) * float(_get_view()["scale"])
			draw_arc(sc, sr, 0.0, TAU, 96, Color(0.38, 0.65, 0.98, 0.55), 1.6, true)
		elif t == "segment":
			var a := _to_screen(pts[o["p1"]]["pos"])
			var b := _to_screen(pts[o["p2"]]["pos"])
			draw_line(a, b, col, 2.8 if given else 2.4, true)
		else:
			var p1: Vector2 = g["p1"]
			var dir: Vector2 = g["dir"]
			var sa := _to_screen(p1 - dir * 18.0)
			var sb := _to_screen(p1 + dir * 18.0)
			if t == "perp_bisector" or t == "parallel":
				draw_dashed_line(sa, sb, col, 2.2, 8.0, true)
			else:
				draw_line(sa, sb, col, 2.1 if given else 1.8, true)

	# Pré-visualização (ghost)
	if not pending_first.is_empty():
		var target_w: Vector2 = snap_target["pos"] if not snap_target.is_empty() else hover_world
		if active_tool == "parallel" and pending_first.has("line_id"):
			var ref_l := GeoEngine.resolve_geom(by_id[pending_first["line_id"]], pts, by_id)
			if not ref_l.is_empty():
				var d: Vector2 = ref_l["dir"]
				draw_dashed_line(_to_screen(target_w - d * 18.0), _to_screen(target_w + d * 18.0), Color(0.16, 0.72, 0.42, 0.55), 1.8, 6.0, true)
		elif pending_first.has("p1") and pts.has(pending_first["p1"]):
			var p1: Vector2 = pts[pending_first["p1"]]["pos"]
			var sp1 := _to_screen(p1)
			var sp2 := _to_screen(target_w)
			if active_tool == "circle":
				var r := sp1.distance_to(sp2)
				draw_arc(sp1, r, 0.0, TAU, 72, Color(0.38, 0.65, 0.98, 0.45), 1.5, true)
			elif active_tool == "segment":
				draw_dashed_line(sp1, sp2, Color(0.88, 0.66, 0.12, 0.65), 1.8, 5.0, true)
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
		var ss := _to_screen(snap_target["pos"])
		draw_arc(ss, 11.0, 0.0, TAU, 28, Color("#e0a81e"), 2.2, true)

	# Pontos
	var font := ThemeDB.fallback_font
	for pid in pts:
		var info: Dictionary = pts[pid]
		var sp := _to_screen(info["pos"])
		var given: bool = info["given"]
		var is_free: bool = info["free"]
		var col := Color("#ef5347") if (is_free and given) else (Color("#f2ece0") if is_free else Color("#60a5fa"))
		draw_circle(sp, 6.0 if given else 4.8, col)
		draw_arc(sp, (6.0 if given else 4.8) + 1.0, 0.0, TAU, 20, Color("#0d0f14"), 1.6, true)
		var lbl: String = info.get("label", "")
		if lbl != "" and font != null:
			draw_string(font, sp + Vector2(10, -8), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#f2ece0"))
