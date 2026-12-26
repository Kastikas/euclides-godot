extends Node2D
## Era I — Incidência (Demo focada para validar o game feel).
## Sem Drag Test. Dois modos no mesmo canvas:
##   - CONSTRUÇÃO: Ponto, Reta (Axiom cria)
##   - DEMONSTRAÇÃO: Fronteira, Lados Opostos, Separação, Incidência, Unicidade (Rigor contesta!)

enum Mode { BUILD, PROOF }

const WORLD_HALF_H: float = 3.1

const BUILD_TOOLS := [
	{"id": "point", "label": "Ponto"},
	{"id": "line", "label": "Reta"},
]

const PROOF_TOOLS := [
	{"id": "boundary", "label": "Fronteira"},
	{"id": "opposite", "label": "Lados Opostos"},
	{"id": "separation", "label": "Separação"},
	{"id": "incidence", "label": "Incidência"},
	{"id": "uniqueness", "label": "Unicidade"},
]

var stages: Array[Dictionary] = []
var stage_idx: int = 0
var completed: Dictionary = {}

var mode: Mode = Mode.BUILD
var objects: Array = []
var history: Array[String] = []
var id_counter: int = 1
var active_tool: String = "line"
var pending_first: Dictionary = {}
var hover_world := Vector2.ZERO
var snap_target: Dictionary = {}

# Estado da prova contra Rigor
var proof := ProofEngine.new()
var unproven_point := Vector2.ZERO
var has_unproven: bool = false
var proven_point := Vector2.ZERO
var has_proven: bool = false
var wall_attempts: int = 0

# Atmosfera e personagens
var t: float = 0.0
var stars: Array[Dictionary] = []
var ripples: Array[Dictionary] = []
var rigor_alpha: float = 0.0
var rigor_active: bool = false
var rigor_shake: float = 0.0
var speaker_now: String = "axiom"

# UI minimalista flutuante
var _era_label: Label
var _stage_bar: HBoxContainer
var _mode_badge: Label
var _tool_bar: HBoxContainer
var _speech_sub: Label
var _speech_main: Label
var _facts_label: Label
var _undo_btn: Button
var _next_btn: Button
var _limit_btn: Button


func _ready() -> void:
	stages = GeoStages.get_stages()
	_init_stars()
	_build_ui()
	load_stage(0)


func _init_stars() -> void:
	stars.clear()
	for _i in range(46):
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


func _set_speech(who: String, text: String, sub_override: String = "") -> void:
	speaker_now = who
	_speech_sub.text = (sub_override if sub_override != "" else ("AXIOM" if who == "axiom" else "RIGOR")).to_upper()
	_speech_sub.add_theme_color_override("font_color", Color("#e0a81e") if who == "axiom" else Color("#ef5347"))
	_speech_main.text = text


func _spawn_ripple(p: Vector2, col: Color, max_r: float = 130.0) -> void:
	ripples.append({"pos": p, "r": 4.0, "max_r": max_r, "a": 0.65, "col": col})


func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# Topo minimalista
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 20
	top.offset_top = 12
	top.offset_right = -20
	top.offset_bottom = 42
	top.add_theme_constant_override("separation", 12)
	layer.add_child(top)

	_era_label = Label.new()
	_era_label.text = "ERA I · INCIDÊNCIA"
	_era_label.add_theme_font_size_override("font_size", 11)
	_era_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.55))
	top.add_child(_era_label)

	_stage_bar = HBoxContainer.new()
	_stage_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_stage_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_bar.add_theme_constant_override("separation", 8)
	top.add_child(_stage_bar)

	var intro_btn := Button.new()
	intro_btn.text = "Gênesis"
	intro_btn.flat = true
	intro_btn.add_theme_font_size_override("font_size", 12)
	intro_btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.5))
	intro_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/genesis.tscn"))
	top.add_child(intro_btn)

	# Indicador discreto do modo atual + fatos provados
	var sub_top := VBoxContainer.new()
	sub_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sub_top.offset_top = 48
	sub_top.offset_left = 20
	sub_top.offset_right = -20
	sub_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(sub_top)

	_mode_badge = Label.new()
	_mode_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_badge.add_theme_font_size_override("font_size", 11)
	sub_top.add_child(_mode_badge)

	_facts_label = Label.new()
	_facts_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_facts_label.add_theme_font_size_override("font_size", 11)
	_facts_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.55))
	sub_top.add_child(_facts_label)

	# Voz flutuante (Axiom / Rigor) — zero dicas!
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

	# Barra inferior minimalista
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
	_tool_bar.add_theme_constant_override("separation", 6)
	bottom.add_child(_tool_bar)

	_undo_btn = Button.new()
	_undo_btn.text = "↩"
	_undo_btn.flat = true
	_undo_btn.tooltip_text = "Desfazer"
	_undo_btn.pressed.connect(_undo)
	bottom.add_child(_undo_btn)

	var clear_btn := Button.new()
	clear_btn.text = "↺"
	clear_btn.flat = true
	clear_btn.tooltip_text = "Recomeçar fase"
	clear_btn.pressed.connect(func(): load_stage(stage_idx))
	bottom.add_child(clear_btn)

	_limit_btn = Button.new()
	_limit_btn.text = "Reconhecer o limite"
	_limit_btn.visible = false
	_limit_btn.pressed.connect(_finish_wall)
	bottom.add_child(_limit_btn)

	_next_btn = Button.new()
	_next_btn.text = "Avançar →"
	_next_btn.visible = false
	_next_btn.pressed.connect(func(): load_stage(stage_idx + 1))
	bottom.add_child(_next_btn)


func load_stage(idx: int) -> void:
	stage_idx = clampi(idx, 0, stages.size() - 1)
	var st := stages[stage_idx]
	objects = (st["objects"] as Array).duplicate(true)
	history.clear()
	pending_first = {}
	proof.reset()
	has_unproven = false
	has_proven = false
	wall_attempts = 0
	rigor_shake = 0.0
	_limit_btn.visible = false
	_next_btn.visible = false

	if st.get("is_wall", false):
		mode = Mode.PROOF
		active_tool = "boundary"
		rigor_active = true
		_set_speech("rigor", st["line"])
		AudioSynth.play_tone(207.65, 1.4, 0.08)
	else:
		mode = Mode.BUILD
		active_tool = "line"
		rigor_active = false
		_set_speech(st.get("speaker", "axiom"), st.get("line", ""))
		AudioSynth.play_tone(329.63, 1.2, 0.05)

	_refresh_ui()
	queue_redraw()


func _enter_proof_mode(inter_pos: Vector2) -> void:
	var st := stages[stage_idx]
	mode = Mode.PROOF
	active_tool = "boundary"
	pending_first = {}
	unproven_point = inter_pos
	has_unproven = true
	rigor_active = true
	rigor_shake = 1.0
	_set_speech("rigor", st.get("rigor_interrupt", "Prove que isso existe."))
	_spawn_ripple(_to_screen(inter_pos), Color("#ef5347"), 180.0)
	AudioSynth.play_chord([196.0, 233.08], 1.6, 0.09)
	_refresh_ui()
	queue_redraw()


func _finish_wall() -> void:
	completed["m1"] = true
	rigor_active = false
	_limit_btn.visible = false
	_set_speech("axiom", stages[stage_idx]["end_line"], "AXIOM · FIM DA ERA I")
	_spawn_ripple(get_viewport_rect().size * 0.5, Color("#e0a81e"), 260.0)
	AudioSynth.play_chord([261.63, 329.63, 392.00], 2.8, 0.09)
	_refresh_ui()


func _refresh_ui() -> void:
	for c in _stage_bar.get_children():
		c.queue_free()
	for i in range(stages.size()):
		var st := stages[i]
		var btn := Button.new()
		btn.flat = true
		var done := completed.has(st["id"])
		var cur := (i == stage_idx)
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

	if mode == Mode.BUILD:
		_mode_badge.text = "MODO CONSTRUÇÃO"
		_mode_badge.add_theme_color_override("font_color", Color(0.88, 0.66, 0.12, 0.72))
	else:
		_mode_badge.text = "MODO DEMONSTRAÇÃO"
		_mode_badge.add_theme_color_override("font_color", Color(0.94, 0.33, 0.28, 0.9))

	var facts_txt: Array[String] = []
	for f in proof.facts:
		match f["kind"]:
			"boundary":
				facts_txt.append("fronteira(%s)" % f["line_id"])
			"opposite_sides":
				facts_txt.append("opostos(%s, %s | %s)" % [f["p1"], f["p2"], f["line_id"]])
			"incident":
				facts_txt.append("%s ∈ %s" % [f["p"], f["line_id"]])
			"intersection_proven":
				facts_txt.append("∃(%s ∩ %s)" % [f["l1"], f["l2"]])
	_facts_label.text = "  ·  ".join(facts_txt)

	for c in _tool_bar.get_children():
		c.queue_free()
	var list: Array = BUILD_TOOLS if mode == Mode.BUILD else PROOF_TOOLS
	for tdef in list:
		var btn := Button.new()
		btn.flat = true
		var tid: String = tdef["id"]
		btn.text = String(tdef["label"])
		btn.add_theme_font_size_override("font_size", 13)
		if active_tool == tid:
			var col := Color("#e0a81e") if mode == Mode.BUILD else Color("#ef5347")
			btn.add_theme_color_override("font_color", col)
		else:
			btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.62))
		btn.pressed.connect(func():
			active_tool = tid
			pending_first = {}
			if mode == Mode.PROOF and tid == "separation":
				_handle_separation()
			elif mode == Mode.PROOF and tid == "uniqueness":
				_handle_uniqueness()
			_refresh_ui()
			queue_redraw()
		)
		_tool_bar.add_child(btn)

	_undo_btn.visible = (mode == Mode.BUILD)
	_undo_btn.disabled = history.is_empty()


func _handle_separation() -> void:
	var st := stages[stage_idx]
	if st.get("is_wall", false):
		_on_wall_attempt("Separação exige dois lados de uma reta. Aqui há só uma reta.")
		return
	var res := proof.apply_separation(objects)
	if res["ok"]:
		has_unproven = false
		has_proven = true
		proven_point = unproven_point
		completed["1.2"] = true
		rigor_active = false
		_set_speech("rigor", st["rigor_defeat"])
		_spawn_ripple(_to_screen(proven_point), Color("#e0a81e"), 220.0)
		AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.5, 0.09)
		_next_btn.visible = true
	else:
		rigor_shake = 0.7
		_set_speech("rigor", res["msg"])
		AudioSynth.play_tone(174.61, 0.7, 0.08)


func _handle_uniqueness() -> void:
	var st := stages[stage_idx]
	if st.get("is_wall", false):
		_on_wall_attempt("Unicidade não diz qual ponto está no meio.")
		return
	rigor_shake = 0.5
	_set_speech("rigor", "Unicidade garante que não há dois — mas ainda não prova que existe um.")
	AudioSynth.play_tone(185.0, 0.7, 0.07)


func _on_wall_attempt(msg: String) -> void:
	wall_attempts += 1
	rigor_shake = 0.65
	_set_speech("rigor", msg)
	AudioSynth.play_tone(185.0, 0.75, 0.075)
	if wall_attempts >= 2:
		_limit_btn.visible = true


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


func _find_snap(world_pos: Vector2, state: Dictionary, include_lines: bool) -> Dictionary:
	var v := _get_view()
	var thresh := 20.0 / float(v["scale"])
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

	var lines: Array = []
	for o in objects:
		if o.get("type", "") == "line":
			lines.append(o)

	for i in range(lines.size()):
		for j in range(i + 1, lines.size()):
			var inters := GeoEngine.pair_intersections(lines[i], lines[j], pts, by_id)
			for idx in range(inters.size()):
				var d := world_pos.distance_to(inters[idx])
				if d < best_d:
					best_d = d
					best = {"kind": "intersection", "o1": lines[i]["id"], "o2": lines[j]["id"], "idx": idx, "pos": inters[idx]}
	if not best.is_empty():
		return best

	if include_lines:
		var best_ld := 16.0 / float(v["scale"])
		for o in lines:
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
	objects.append({"id": pid, "type": "point", "x": world_pos.x, "y": world_pos.y, "label": ""})
	return pid


func _check_stage_1_1_complete() -> void:
	var st := GeoEngine.evaluate(objects)
	var pts: Dictionary = st["points"]
	var by_id: Dictionary = st["by_id"]
	if not pts.has("A") or not pts.has("B"):
		return
	for o in objects:
		if o.get("type", "") == "line":
			var g := GeoEngine.resolve_geom(o, pts, by_id)
			if not g.is_empty() and GeoEngine.point_line_dist(pts["A"]["pos"], g) < 0.08 and GeoEngine.point_line_dist(pts["B"]["pos"], g) < 0.08:
				completed["1.1"] = true
				_set_speech("axiom", stages[0]["success"])
				_spawn_ripple(_to_screen((pts["A"]["pos"] + pts["B"]["pos"]) * 0.5), Color("#e0a81e"), 200.0)
				AudioSynth.play_chord([261.63, 329.63, 392.00], 2.2, 0.085)
				_next_btn.visible = true
				_refresh_ui()
				return


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		hover_world = _to_world(event.position)
		var state := GeoEngine.evaluate(objects)
		var want_lines := (mode == Mode.PROOF and (active_tool == "boundary" or active_tool == "incidence"))
		snap_target = _find_snap(hover_world, state, want_lines)
		queue_redraw()
		return

	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return

	hover_world = _to_world(event.position)
	var state := GeoEngine.evaluate(objects)
	var want_lines := (mode == Mode.PROOF and (active_tool == "boundary" or active_tool == "incidence"))
	var snap := _find_snap(hover_world, state, want_lines)

	if mode == Mode.BUILD:
		_handle_build_click(snap, state)
	else:
		_handle_proof_click(snap, state)


func _handle_build_click(snap: Dictionary, _state: Dictionary) -> void:
	var st := stages[stage_idx]
	if active_tool == "point":
		# Surpresa do Rigor na I.2 ao clicar na interseção!
		if st["id"] == "1.2" and not snap.is_empty() and snap.get("kind", "") == "intersection":
			_enter_proof_mode(snap["pos"])
			return
		_push_history()
		var pid := _ensure_point(snap, hover_world)
		var ev := GeoEngine.evaluate(objects)
		if ev["points"].has(pid):
			_spawn_ripple(_to_screen(ev["points"][pid]["pos"]), Color("#60a5fa"), 65.0)
		AudioSynth.play_tone(329.63, 0.65, 0.055)
		_refresh_ui()
		queue_redraw()
		return

	# Ferramenta Reta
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
		objects.append({"id": "l%d" % id_counter, "type": "line", "p1": p1_id, "p2": p2_id})
		id_counter += 1
		pending_first = {}
		AudioSynth.play_tone(392.0, 0.9, 0.065)
		if st["id"] == "1.1":
			_check_stage_1_1_complete()
		_refresh_ui()
		queue_redraw()


func _handle_proof_click(snap: Dictionary, state: Dictionary) -> void:
	var st := stages[stage_idx]
	var pts: Dictionary = state["points"]
	var by_id: Dictionary = state["by_id"]

	if active_tool == "boundary":
		if snap.is_empty() or snap.get("kind", "") != "line":
			return
		var res := proof.apply_boundary(snap["line_id"], by_id)
		if res["ok"]:
			AudioSynth.play_tone(293.66, 1.0, 0.07)
			if st.get("is_wall", false):
				_on_wall_attempt("O plano se dividiu… mas A, B e C continuam todos na fronteira.")
			else:
				_set_speech("axiom", "Fronteira definida.")
		_refresh_ui()
		queue_redraw()
		return

	if active_tool == "opposite":
		if snap.is_empty() or snap.get("kind", "") != "point":
			return
		if pending_first.is_empty():
			pending_first = {"p1": snap["id"]}
			AudioSynth.play_tone(261.63, 0.5, 0.05)
			queue_redraw()
		else:
			var p1_id: String = pending_first["p1"]
			var p2_id: String = snap["id"]
			pending_first = {}
			var res := proof.apply_opposite_sides(p1_id, p2_id, pts, by_id)
			if res["ok"]:
				AudioSynth.play_tone(440.0, 1.1, 0.075)
				_set_speech("axiom", "Registrado: em semiplanos opostos.")
			else:
				if st.get("is_wall", false):
					_on_wall_attempt(res["msg"])
				else:
					rigor_shake = 0.65
					_set_speech("rigor", res["msg"])
					AudioSynth.play_tone(174.61, 0.7, 0.08)
			_refresh_ui()
			queue_redraw()
		return

	if active_tool == "incidence":
		if snap.is_empty():
			return
		if pending_first.is_empty() and snap.get("kind", "") == "point":
			pending_first = {"p1": snap["id"]}
			AudioSynth.play_tone(261.63, 0.5, 0.045)
		elif not pending_first.is_empty() and snap.get("kind", "") == "line":
			var res := proof.apply_incidence(pending_first["p1"], snap["line_id"], pts, by_id)
			pending_first = {}
			if res["ok"]:
				AudioSynth.play_tone(392.0, 0.8, 0.06)
				if st.get("is_wall", false):
					_on_wall_attempt("Pertencer à reta não diz quem está no meio.")
			else:
				rigor_shake = 0.5
				_set_speech("rigor", res["msg"])
				AudioSynth.play_tone(185.0, 0.6, 0.07)
		_refresh_ui()
		queue_redraw()


func _process(delta: float) -> void:
	t += delta
	rigor_alpha = lerpf(rigor_alpha, 1.0 if rigor_active else 0.0, delta * 3.5)
	rigor_shake = maxf(0.0, rigor_shake - delta * 2.2)

	for i in range(ripples.size() - 1, -1, -1):
		var rp: Dictionary = ripples[i]
		rp["r"] = lerpf(float(rp["r"]), float(rp["max_r"]), delta * 3.0)
		rp["a"] = float(rp["a"]) * pow(0.2, delta)
		if float(rp["a"]) < 0.015:
			ripples.remove_at(i)

	queue_redraw()


func _draw_half_planes(state: Dictionary) -> void:
	if proof.active_boundary_id == "":
		return
	var by_id: Dictionary = state["by_id"]
	if not by_id.has(proof.active_boundary_id):
		return
	var g := GeoEngine.resolve_geom(by_id[proof.active_boundary_id], state["points"], by_id)
	if g.is_empty():
		return
	var p1: Vector2 = g["p1"]
	var dir: Vector2 = g["dir"]
	var n := Vector2(-dir.y, dir.x)
	var far := 24.0

	var poly_pos := PackedVector2Array([
		_to_screen(p1 - dir * far),
		_to_screen(p1 + dir * far),
		_to_screen(p1 + dir * far + n * far),
		_to_screen(p1 - dir * far + n * far),
	])
	var poly_neg := PackedVector2Array([
		_to_screen(p1 - dir * far),
		_to_screen(p1 + dir * far),
		_to_screen(p1 + dir * far - n * far),
		_to_screen(p1 - dir * far - n * far),
	])
	draw_colored_polygon(poly_pos, Color(0.88, 0.66, 0.12, 0.065))
	draw_colored_polygon(poly_neg, Color(0.23, 0.51, 0.96, 0.075))


func _draw_axiom_avatar(pos: Vector2) -> void:
	var breathe := 1.0 + sin(t * 2.0) * 0.12
	var glow := 1.35 if speaker_now == "axiom" else 0.72
	draw_circle(pos, 26.0 * breathe, Color(0.88, 0.66, 0.12, 0.08 * glow))
	draw_arc(pos, 14.0 * breathe, 0.0, TAU, 36, Color(0.88, 0.66, 0.12, 0.48 * glow), 1.3, true)
	draw_arc(pos, 8.0, t * 0.7, t * 0.7 + PI * 1.4, 24, Color(0.95, 0.85, 0.55, 0.7 * glow), 1.2, true)
	draw_circle(pos, 3.6, Color(0.98, 0.94, 0.82, 0.92 * glow))


func _draw_rigor_avatar(pos: Vector2) -> void:
	if rigor_alpha <= 0.02:
		return
	var shake_vec := Vector2(sin(t * 50.0), cos(t * 43.0)) * rigor_shake * 5.0
	var p := pos + shake_vec
	var r := 15.0 + rigor_shake * 5.0
	var rot := t * (0.55 + rigor_shake * 2.0)
	draw_circle(p, r * 1.8, Color(0.84, 0.21, 0.17, 0.12 * rigor_alpha))
	var poly := PackedVector2Array()
	for i in range(4):
		var ang := rot + float(i) * PI * 0.5
		poly.append(p + Vector2(cos(ang), sin(ang)) * r)
	poly.append(poly[0])
	draw_polyline(poly, Color(0.94, 0.33, 0.28, 0.88 * rigor_alpha), 1.8, true)
	draw_circle(p, 3.2, Color(0.98, 0.75, 0.72, 0.9 * rigor_alpha))


func _draw() -> void:
	var vp := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#0d0f14"), true)

	for s in stars:
		var tw := 0.5 + 0.5 * sin(t * float(s["sp"]) + float(s["ph"]))
		draw_circle(Vector2(float(s["nx"]) * vp.x, float(s["ny"]) * vp.y), float(s["r"]), Color(0.95, 0.92, 0.88, float(s["a"]) * tw))

	var state := GeoEngine.evaluate(objects)
	var pts: Dictionary = state["points"]
	var by_id: Dictionary = state["by_id"]

	# Semiplanos coloridos quando uma Fronteira está ativa!
	_draw_half_planes(state)

	# Avatares de Axiom e Rigor
	_draw_axiom_avatar(Vector2(54, 102))
	_draw_rigor_avatar(Vector2(vp.x - 54, 102))

	# Retas
	for o in objects:
		if o.get("type", "") != "line":
			continue
		var g := GeoEngine.resolve_geom(o, pts, by_id)
		if g.is_empty():
			continue
		var p1: Vector2 = g["p1"]
		var dir: Vector2 = g["dir"]
		var is_boundary: bool = (proof.active_boundary_id == o["id"])
		var col := Color("#e0a81e") if is_boundary else Color(0.95, 0.92, 0.88, 0.76)
		var width := 2.8 if is_boundary else 1.8
		draw_line(_to_screen(p1 - dir * 18.0), _to_screen(p1 + dir * 18.0), col, width, true)

	# Ghost da reta em construção
	if mode == Mode.BUILD and active_tool == "line" and pending_first.has("p1") and pts.has(pending_first["p1"]):
		var p1: Vector2 = pts[pending_first["p1"]]["pos"]
		var target_w: Vector2 = snap_target["pos"] if not snap_target.is_empty() else hover_world
		var gl := GeoEngine.line_from_points(p1, target_w)
		if not gl.is_empty():
			var d: Vector2 = gl["dir"]
			draw_dashed_line(_to_screen(p1 - d * 18.0), _to_screen(p1 + d * 18.0), Color(0.95, 0.92, 0.88, 0.42), 1.5, 5.0, true)

	# Anel de snap
	if not snap_target.is_empty() and snap_target.get("kind", "") != "line":
		draw_arc(_to_screen(snap_target["pos"]), 12.0, 0.0, TAU, 28, Color("#e0a81e"), 2.0, true)

	# Ponto contestado por Rigor ("?")
	var font := ThemeDB.fallback_font
	if has_unproven:
		var sp := _to_screen(unproven_point)
		var pulse := 1.0 + sin(t * 5.0) * 0.16
		draw_arc(sp, 14.0 * pulse, 0.0, TAU, 28, Color(0.94, 0.33, 0.28, 0.85), 1.8, true)
		if font != null:
			draw_string(font, sp + Vector2(-4, 5), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#ef5347"))

	# Ponto provado!
	if has_proven:
		var sp := _to_screen(proven_point)
		draw_circle(sp, 18.0, Color(0.88, 0.66, 0.12, 0.2))
		draw_circle(sp, 6.2, Color("#e0a81e"))

	# Ondas
	for rp in ripples:
		var rc: Color = rp["col"]
		rc.a = float(rp["a"])
		draw_arc(rp["pos"], float(rp["r"]), 0.0, TAU, 48, rc, 1.4, true)

	# Pontos
	for pid in pts:
		var info: Dictionary = pts[pid]
		var sp := _to_screen(info["pos"])
		var is_sel: bool = (pending_first.has("p1") and pending_first["p1"] == pid)
		if is_sel:
			draw_arc(sp, 13.0, 0.0, TAU, 24, Color("#e0a81e"), 1.8, true)
		var col := Color("#e0a81e") if info["given"] else Color("#60a5fa")
		draw_circle(sp, 13.0, Color(col.r, col.g, col.b, 0.14))
		draw_circle(sp, 5.2, Color(0.98, 0.96, 0.93, 0.95))
		var lbl: String = info.get("label", "")
		if lbl != "" and font != null:
			draw_string(font, sp + Vector2(10, -8), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.92, 0.88, 0.72))
