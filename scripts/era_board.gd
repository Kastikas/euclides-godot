extends Node2D
## Era I — Incidência (versão rigorosa baseada em Manfio Cap. 1 e Hilbert Grupo I).
## Zero Drag Test. Zero vazamento de Ordem/semiplanos/segmentos/círculos.
## Inclui o Códice (Catálogo de Demonstrações em texto + Créditos).

enum Mode { BUILD, PROOF }

const WORLD_HALF_H: float = 3.1

const BUILD_TOOLS := [
	{"id": "point", "label": "Ponto"},
	{"id": "line", "label": "Reta"},
]

const PROOF_TOOLS_112 := [
	{"id": "assume_two", "label": "Supor 2 pontos"},
	{"id": "ax1", "label": "Axioma 1"},
	{"id": "coincident", "label": "r = s"},
	{"id": "contradiction", "label": "Contradição"},
]

const PROOF_TOOLS_122 := [
	{"id": "assume_eq", "label": "Supor AB = BC"},
	{"id": "collinear", "label": "Colineares"},
	{"id": "contradiction", "label": "Contradição"},
	{"id": "ax1", "label": "Axioma 1"},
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

var proof := ProofEngine.new()
var wall_attempts: int = 0
var ex122_lines_done: bool = false

# Atmosfera e personagens
var t: float = 0.0
var stars: Array[Dictionary] = []
var ripples: Array[Dictionary] = []
var rigor_alpha: float = 0.0
var rigor_active: bool = false
var rigor_shake: float = 0.0
var speaker_now: String = "axiom"

# UI minimalista flutuante
var _stage_bar: HBoxContainer
var _mode_badge: Label
var _tool_bar: HBoxContainer
var _speech_sub: Label
var _speech_main: Label
var _facts_label: Label
var _undo_btn: Button
var _next_btn: Button
var _limit_btn: Button

# Códice / Catálogo modal
var _codex_panel: PanelContainer
var _codex_content: VBoxContainer
var _codex_tab: String = "catalog" # "catalog" | "credits"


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
	top.add_theme_constant_override("separation", 10)
	layer.add_child(top)

	var era_label := Label.new()
	era_label.text = "ERA I · INCIDÊNCIA"
	era_label.add_theme_font_size_override("font_size", 11)
	era_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.55))
	top.add_child(era_label)

	_stage_bar = HBoxContainer.new()
	_stage_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	_stage_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stage_bar.add_theme_constant_override("separation", 6)
	top.add_child(_stage_bar)

	var codex_btn := Button.new()
	codex_btn.text = "Códice"
	codex_btn.flat = true
	codex_btn.add_theme_font_size_override("font_size", 12)
	codex_btn.add_theme_color_override("font_color", Color("#e0a81e"))
	codex_btn.pressed.connect(func():
		_codex_panel.visible = not _codex_panel.visible
		if _codex_panel.visible:
			_render_codex()
	)
	top.add_child(codex_btn)

	var intro_btn := Button.new()
	intro_btn.text = "Gênesis"
	intro_btn.flat = true
	intro_btn.add_theme_font_size_override("font_size", 12)
	intro_btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.48))
	intro_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/genesis.tscn"))
	top.add_child(intro_btn)

	# Subtopo: modo + fatos provados
	var sub_top := VBoxContainer.new()
	sub_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	sub_top.offset_top = 46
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
	_facts_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.58))
	sub_top.add_child(_facts_label)

	# Voz flutuante (Axiom / Rigor)
	var caption_box := VBoxContainer.new()
	caption_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	caption_box.offset_top = -128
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
	_tool_bar.add_theme_constant_override("separation", 8)
	bottom.add_child(_tool_bar)

	_undo_btn = Button.new()
	_undo_btn.text = "↩"
	_undo_btn.flat = true
	_undo_btn.pressed.connect(_undo)
	bottom.add_child(_undo_btn)

	var clear_btn := Button.new()
	clear_btn.text = "↺"
	clear_btn.flat = true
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

	# Modal do Códice (Catálogo + Créditos)
	_build_codex_modal(layer)


func _build_codex_modal(layer: CanvasLayer) -> void:
	_codex_panel = PanelContainer.new()
	_codex_panel.visible = false
	_codex_panel.set_anchors_preset(Control.PRESET_CENTER)
	_codex_panel.offset_left = -310
	_codex_panel.offset_right = 310
	_codex_panel.offset_top = -230
	_codex_panel.offset_bottom = 230
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.08, 0.11, 0.96)
	sb.border_color = Color(0.88, 0.66, 0.12, 0.42)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(18)
	_codex_panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(_codex_panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_codex_panel.add_child(root_v)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_v.add_child(header)

	var title := Label.new()
	title.text = "CÓDICE · ERA I"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color("#e0a81e"))
	header.add_child(title)

	var cat_tab := Button.new()
	cat_tab.text = "Catálogo"
	cat_tab.flat = true
	cat_tab.pressed.connect(func():
		_codex_tab = "catalog"
		_render_codex()
	)
	header.add_child(cat_tab)

	var cred_tab := Button.new()
	cred_tab.text = "Créditos"
	cred_tab.flat = true
	cred_tab.pressed.connect(func():
		_codex_tab = "credits"
		_render_codex()
	)
	header.add_child(cred_tab)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.flat = true
	close_btn.pressed.connect(func(): _codex_panel.visible = false)
	header.add_child(close_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(scroll)

	_codex_content = VBoxContainer.new()
	_codex_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_codex_content.add_theme_constant_override("separation", 10)
	scroll.add_child(_codex_content)


func _render_codex() -> void:
	for c in _codex_content.get_children():
		c.queue_free()

	if _codex_tab == "credits":
		var lbl := Label.new()
		lbl.text = CodexData.get_credits_text()
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 13)
		lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.85, 0.88))
		_codex_content.add_child(lbl)
		return

	for entry in CodexData.get_entries():
		var unlocked: bool = completed.has(entry["stage"])
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", 3)

		var k_lbl := Label.new()
		k_lbl.text = ("%s · %s" % [entry["kind"], entry["title"]]) if unlocked else ("🔒 %s · %s (conclua %s)" % [entry["kind"], entry["title"], entry["stage"]])
		k_lbl.add_theme_font_size_override("font_size", 13)
		k_lbl.add_theme_color_override("font_color", Color("#e0a81e") if unlocked else Color(0.7, 0.7, 0.7, 0.5))
		box.add_child(k_lbl)

		var s_lbl := Label.new()
		s_lbl.text = entry["statement"]
		s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		s_lbl.add_theme_font_size_override("font_size", 12)
		s_lbl.add_theme_color_override("font_color", Color(0.92, 0.90, 0.85, 0.85 if unlocked else 0.4))
		box.add_child(s_lbl)

		if unlocked and String(entry["proof"]) != "":
			var p_lbl := Label.new()
			p_lbl.text = entry["proof"]
			p_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			p_lbl.add_theme_font_size_override("font_size", 12)
			p_lbl.add_theme_color_override("font_color", Color(0.65, 0.82, 0.96, 0.9))
			box.add_child(p_lbl)

		var sep := HSeparator.new()
		box.add_child(sep)
		_codex_content.add_child(box)


func load_stage(idx: int) -> void:
	stage_idx = clampi(idx, 0, stages.size() - 1)
	var st := stages[stage_idx]
	objects = (st["objects"] as Array).duplicate(true)
	history.clear()
	pending_first = {}
	proof.reset()
	wall_attempts = 0
	ex122_lines_done = false
	rigor_shake = 0.0
	_limit_btn.visible = false
	_next_btn.visible = completed.has(st["id"]) and stage_idx < stages.size() - 1

	match st["id"]:
		"1.1":
			mode = Mode.BUILD
			active_tool = "line"
			rigor_active = false
		"1.2":
			mode = Mode.BUILD
			active_tool = "point"
			rigor_active = false
		"1.3":
			mode = Mode.BUILD
			active_tool = "point"
			rigor_active = false
		"1.4":
			mode = Mode.PROOF
			active_tool = "assume_two"
			rigor_active = true
			rigor_shake = 0.8
		"1.5":
			mode = Mode.BUILD
			active_tool = "line"
			rigor_active = false
		"1.6":
			mode = Mode.PROOF
			active_tool = "ax1"
			rigor_active = true

	_set_speech(st.get("speaker", "axiom"), st.get("line", ""))
	AudioSynth.play_tone(207.65 if rigor_active else 329.63, 1.2, 0.065)
	_refresh_ui()
	queue_redraw()


func _finish_wall() -> void:
	completed["1.6"] = true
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

	_facts_label.text = "  ·  ".join(proof.get_summary_list())

	for c in _tool_bar.get_children():
		c.queue_free()
	var list: Array = BUILD_TOOLS
	if mode == Mode.PROOF:
		var sid: String = stages[stage_idx]["id"]
		list = PROOF_TOOLS_122 if sid == "1.5" else PROOF_TOOLS_112

	for tdef in list:
		var btn := Button.new()
		btn.flat = true
		var tid: String = tdef["id"]
		btn.text = String(tdef["label"])
		btn.add_theme_font_size_override("font_size", 13)
		if active_tool == tid and mode == Mode.BUILD:
			btn.add_theme_color_override("font_color", Color("#e0a81e"))
		else:
			btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.72))
		btn.pressed.connect(func():
			if mode == Mode.BUILD:
				active_tool = tid
				pending_first = {}
			else:
				_handle_proof_tool(tid)
			_refresh_ui()
			queue_redraw()
		)
		_tool_bar.add_child(btn)

	_undo_btn.visible = (mode == Mode.BUILD)
	_undo_btn.disabled = history.is_empty()


func _handle_proof_tool(tid: String) -> void:
	var st := stages[stage_idx]
	var sid: String = st["id"]

	if sid == "1.6":
		wall_attempts += 1
		rigor_shake = 0.65
		_set_speech("rigor", "Nada na Incidência define 'estar entre'. Os axiomas já foram esgotados.")
		AudioSynth.play_tone(185.0, 0.7, 0.08)
		if wall_attempts >= 2:
			_limit_btn.visible = true
		return

	if sid == "1.4":
		var res := {}
		match tid:
			"assume_two":
				res = proof.prop112_assume_two_points()
			"ax1":
				res = proof.prop112_apply_axiom1()
			"coincident":
				if proof.has_fact("coincident_lines"):
					res = {"ok": true, "msg": "Exatamente: com dois pontos distintos em comum, r = s."}
				else:
					res = proof.prop112_apply_axiom1()
			"contradiction":
				res = proof.prop112_apply_contradiction()
		if res.get("ok", false):
			AudioSynth.play_tone(392.0, 0.9, 0.07)
			if proof.has_fact("coincident_lines") and proof.has_fact("contradiction_distinct"):
				completed["1.4"] = true
				rigor_active = false
				_next_btn.visible = true
				_set_speech("rigor", st["rigor_defeat"])
				_spawn_ripple(get_viewport_rect().size * 0.5, Color("#e0a81e"), 240.0)
				AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.4, 0.09)
			else:
				_set_speech("axiom", res["msg"])
		else:
			rigor_shake = 0.6
			_set_speech("rigor", res.get("msg", "Isso não se sustenta."))
			AudioSynth.play_tone(174.61, 0.65, 0.08)
		return

	if sid == "1.5":
		var res2 := {}
		match tid:
			"assume_eq":
				res2 = proof.ex122_assume_equal_lines()
			"collinear":
				res2 = proof.ex122_apply_collinear()
			"ax1":
				res2 = {"ok": true, "msg": "Cada par distinto (AB, BC, CA) determina uma única reta pelo Axioma 1."}
			"contradiction":
				res2 = proof.ex122_apply_contradiction()
		if res2.get("ok", false):
			AudioSynth.play_tone(392.0, 0.9, 0.07)
			if proof.has_fact("contradiction_noncol"):
				completed["1.5"] = true
				rigor_active = false
				_next_btn.visible = true
				_set_speech("rigor", st["rigor_defeat"])
				_spawn_ripple(get_viewport_rect().size * 0.5, Color("#e0a81e"), 240.0)
				AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.4, 0.09)
			else:
				_set_speech("axiom", res2["msg"])
		else:
			rigor_shake = 0.6
			_set_speech("rigor", res2.get("msg", "Ainda há uma lacuna."))
			AudioSynth.play_tone(174.61, 0.65, 0.08)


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


func _find_snap(world_pos: Vector2, state: Dictionary) -> Dictionary:
	var v := _get_view()
	var thresh := 20.0 / float(v["scale"])
	var pts: Dictionary = state["points"]
	var best := {}
	var best_d := thresh
	for pid in pts:
		var p: Vector2 = pts[pid]["pos"]
		if pts[pid].get("hidden", false):
			continue
		var d := world_pos.distance_to(p)
		if d < best_d:
			best_d = d
			best = {"kind": "point", "id": pid, "pos": p}
	return best


func _ensure_point(snap: Dictionary, world_pos: Vector2) -> String:
	if not snap.is_empty() and snap.get("kind", "") == "point":
		return String(snap["id"])
	var pid := "p%d" % id_counter
	id_counter += 1
	objects.append({"id": pid, "type": "point", "x": world_pos.x, "y": world_pos.y, "label": ""})
	return pid


func _check_build_goal() -> void:
	var st := stages[stage_idx]
	var ev := GeoEngine.evaluate(objects)
	var pts: Dictionary = ev["points"]
	var by_id: Dictionary = ev["by_id"]

	if st["id"] == "1.1":
		for o in objects:
			if o.get("type", "") == "line":
				var g := GeoEngine.resolve_geom(o, pts, by_id)
				if not g.is_empty() and GeoEngine.point_line_dist(pts["A"]["pos"], g) < 0.08 and GeoEngine.point_line_dist(pts["B"]["pos"], g) < 0.08:
					completed["1.1"] = true
					_next_btn.visible = true
					_set_speech("axiom", st["success"])
					_spawn_ripple(_to_screen((pts["A"]["pos"] + pts["B"]["pos"]) * 0.5), Color("#e0a81e"), 200.0)
					AudioSynth.play_chord([261.63, 329.63, 392.00], 2.2, 0.085)
					return

	elif st["id"] == "1.3":
		var lr := GeoEngine.resolve_geom(by_id["r"], pts, by_id)
		var on_line_other := false
		var off_line := false
		for pid in pts:
			if pid in ["A", "h1"]:
				continue
			var pos: Vector2 = pts[pid]["pos"]
			var d := GeoEngine.point_line_dist(pos, lr)
			if d < 0.14 and pos.distance_to(pts["A"]["pos"]) > 0.25:
				on_line_other = true
			elif d > 0.35:
				off_line = true
		if on_line_other and off_line:
			completed["1.3"] = true
			_next_btn.visible = true
			_set_speech("axiom", st["success"])
			_spawn_ripple(get_viewport_rect().size * 0.5, Color("#e0a81e"), 220.0)
			AudioSynth.play_chord([261.63, 329.63, 392.00], 2.2, 0.085)

	elif st["id"] == "1.5" and not ex122_lines_done:
		var has_ab := false
		var has_bc := false
		var has_ca := false
		for o in objects:
			if o.get("type", "") != "line":
				continue
			var g := GeoEngine.resolve_geom(o, pts, by_id)
			if g.is_empty():
				continue
			var on_a := GeoEngine.point_line_dist(pts["A"]["pos"], g) < 0.08
			var on_b := GeoEngine.point_line_dist(pts["B"]["pos"], g) < 0.08
			var on_c := GeoEngine.point_line_dist(pts["C"]["pos"], g) < 0.08
			if on_a and on_b: has_ab = true
			if on_b and on_c: has_bc = true
			if on_c and on_a: has_ca = true
		if has_ab and has_bc and has_ca:
			ex122_lines_done = true
			mode = Mode.PROOF
			rigor_active = true
			rigor_shake = 0.85
			_set_speech("rigor", st["rigor_interrupt"])
			AudioSynth.play_chord([196.0, 233.08], 1.6, 0.09)
			_refresh_ui()


func _unhandled_input(event: InputEvent) -> void:
	if _codex_panel.visible:
		return

	if event is InputEventMouseMotion:
		hover_world = _to_world(event.position)
		snap_target = _find_snap(hover_world, GeoEngine.evaluate(objects))
		queue_redraw()
		return

	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if mode != Mode.BUILD:
		return

	hover_world = _to_world(event.position)
	var state := GeoEngine.evaluate(objects)
	var snap := _find_snap(hover_world, state)
	var st := stages[stage_idx]

	# Fase 1.2: reconhecer o ponto P já existente
	if st["id"] == "1.2":
		if not snap.is_empty() and snap.get("id", "") == "P":
			completed["1.2"] = true
			_next_btn.visible = true
			_set_speech("axiom", st["success"])
			_spawn_ripple(_to_screen(snap["pos"]), Color("#e0a81e"), 180.0)
			AudioSynth.play_chord([261.63, 329.63, 392.00], 2.0, 0.08)
			_refresh_ui()
			queue_redraw()
		return

	if active_tool == "point":
		_push_history()
		var pid := _ensure_point(snap, hover_world)
		var ev := GeoEngine.evaluate(objects)
		if ev["points"].has(pid):
			_spawn_ripple(_to_screen(ev["points"][pid]["pos"]), Color("#60a5fa"), 65.0)
		AudioSynth.play_tone(329.63, 0.65, 0.055)
		_check_build_goal()
		_refresh_ui()
		queue_redraw()
		return

	# Reta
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
		_check_build_goal()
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

	_draw_axiom_avatar(Vector2(54, 102))
	_draw_rigor_avatar(Vector2(vp.x - 54, 102))

	# Retas infinitas (sem segmentos, sem semiplanos!)
	for o in objects:
		if o.get("type", "") != "line":
			continue
		var g := GeoEngine.resolve_geom(o, pts, by_id)
		if g.is_empty():
			continue
		var p1: Vector2 = g["p1"]
		var dir: Vector2 = g["dir"]
		var col := Color("#ef5347") if (proof.has_fact("coincident_lines") and stages[stage_idx]["id"] == "1.4") else Color(0.95, 0.92, 0.88, 0.76)
		draw_line(_to_screen(p1 - dir * 18.0), _to_screen(p1 + dir * 18.0), col, 1.9, true)

	# Ghost da reta
	if mode == Mode.BUILD and active_tool == "line" and pending_first.has("p1") and pts.has(pending_first["p1"]):
		var p1: Vector2 = pts[pending_first["p1"]]["pos"]
		var target_w: Vector2 = snap_target["pos"] if not snap_target.is_empty() else hover_world
		var gl := GeoEngine.line_from_points(p1, target_w)
		if not gl.is_empty():
			var d: Vector2 = gl["dir"]
			draw_dashed_line(_to_screen(p1 - d * 18.0), _to_screen(p1 + d * 18.0), Color(0.95, 0.92, 0.88, 0.42), 1.5, 5.0, true)

	# Anel de snap
	if not snap_target.is_empty():
		draw_arc(_to_screen(snap_target["pos"]), 12.0, 0.0, TAU, 28, Color("#e0a81e"), 2.0, true)

	# Ondas
	for rp in ripples:
		var rc: Color = rp["col"]
		rc.a = float(rp["a"])
		draw_arc(rp["pos"], float(rp["r"]), 0.0, TAU, 48, rc, 1.4, true)

	# Pontos (ocultando pontos auxiliares marcados com hidden)
	var font := ThemeDB.fallback_font
	for pid in pts:
		var obj_raw: Dictionary = by_id.get(pid, {})
		if obj_raw.get("hidden", false):
			continue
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
