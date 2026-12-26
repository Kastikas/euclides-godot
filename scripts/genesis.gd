extends Node2D
## Abertura sensorial "Gênesis" — estritamente dentro da Era I (Incidência):
## Vazio absoluto → Ponto A → Ponto B → Reta infinita.

enum Phase { VOID, POINT_A, READY_LINE, LINE_BORN }

var phase: Phase = Phase.VOID
var t: float = 0.0
var phase_timer: float = 0.0

var pos_a := Vector2.ZERO
var pos_b := Vector2.ZERO
var alpha_a: float = 0.0
var alpha_b: float = 0.0
var line_progress: float = 0.0

var dragging_from: String = ""
var pointer_pos := Vector2.ZERO

var ripples: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var stars: Array[Dictionary] = []

var _caption_main: Label
var _caption_sub: Label
var _enter_btn: Button
var _skip_btn: Button
var _era_label: Label


func _ready() -> void:
	_init_stars()
	_build_hud()
	_layout_points()
	get_viewport().size_changed.connect(_layout_points)
	_set_caption("Toque no vazio.", "Axiom")


func _init_stars() -> void:
	stars.clear()
	for _i in range(52):
		stars.append({
			"nx": randf(),
			"ny": randf(),
			"r": randf_range(0.7, 1.8),
			"a": randf_range(0.05, 0.16),
			"sp": randf_range(0.4, 1.1),
			"ph": randf_range(0.0, TAU),
		})


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	_era_label = Label.new()
	_era_label.text = "ERA I · INCIDÊNCIA"
	_era_label.position = Vector2(24, 20)
	_era_label.add_theme_font_size_override("font_size", 12)
	_era_label.modulate = Color(0.95, 0.92, 0.88, 0.0)
	layer.add_child(_era_label)

	_skip_btn = Button.new()
	_skip_btn.text = "Pular →"
	_skip_btn.flat = true
	_skip_btn.add_theme_font_size_override("font_size", 13)
	_skip_btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.5))
	_skip_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_skip_btn.position = Vector2(-104, 14)
	_skip_btn.pressed.connect(_go_to_board)
	layer.add_child(_skip_btn)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	vbox.offset_top = -140
	vbox.offset_bottom = -34
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_theme_constant_override("separation", 6)
	layer.add_child(vbox)

	_caption_sub = Label.new()
	_caption_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_sub.add_theme_font_size_override("font_size", 11)
	_caption_sub.add_theme_color_override("font_color", Color("#e0a81e"))
	vbox.add_child(_caption_sub)

	_caption_main = Label.new()
	_caption_main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption_main.add_theme_font_size_override("font_size", 20)
	_caption_main.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.92))
	vbox.add_child(_caption_main)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(btn_row)

	_enter_btn = Button.new()
	_enter_btn.text = "Continuar →"
	_enter_btn.visible = false
	_enter_btn.pressed.connect(_go_to_board)
	btn_row.add_child(_enter_btn)


func _layout_points() -> void:
	var vp := get_viewport_rect().size
	var spread := minf(vp.x, vp.y) * 0.25
	pos_a = Vector2(vp.x * 0.5 - spread * 0.92, vp.y * 0.5 + spread * 0.14)
	pos_b = Vector2(vp.x * 0.5 + spread * 0.92, vp.y * 0.5 - spread * 0.14)


func _set_caption(main_txt: String, sub_txt: String) -> void:
	_caption_main.text = main_txt
	_caption_sub.text = sub_txt.to_upper()


func _spawn_ripple(p: Vector2, col: Color, max_r: float = 150.0) -> void:
	ripples.append({"pos": p, "r": 4.0, "max_r": max_r, "a": 0.72, "col": col})


func _spawn_burst(p: Vector2, col: Color, count: int = 18) -> void:
	for i in range(count):
		var ang := (TAU * float(i)) / float(count) + randf_range(-0.3, 0.3)
		var sp := randf_range(40.0, 150.0)
		particles.append({
			"pos": p,
			"vel": Vector2(cos(ang), sin(ang)) * sp,
			"life": 1.0,
			"decay": randf_range(0.7, 1.3),
			"r": randf_range(1.4, 2.8),
			"col": col,
		})


func _birth_point_a() -> void:
	if phase != Phase.VOID:
		return
	phase = Phase.POINT_A
	phase_timer = 0.0
	_spawn_ripple(pos_a, Color("#e0a81e"), 170.0)
	_spawn_burst(pos_a, Color("#e0a81e"), 18)
	AudioSynth.play_tone(261.63, 2.2, 0.14)
	_set_caption("Eu sou Axiom. Eis o primeiro ponto.", "Axiom · Incidência")


func _birth_point_b() -> void:
	if phase != Phase.POINT_A:
		return
	phase = Phase.READY_LINE
	phase_timer = 0.0
	_spawn_ripple(pos_b, Color("#60a5fa"), 170.0)
	_spawn_burst(pos_b, Color("#60a5fa"), 18)
	AudioSynth.play_tone(329.63, 2.2, 0.14)
	_set_caption("Agora há outro. Arraste de um até o outro.", "Axiom · Incidência")


func _birth_line() -> void:
	if phase != Phase.READY_LINE:
		return
	phase = Phase.LINE_BORN
	phase_timer = 0.0
	dragging_from = ""
	_spawn_ripple(pos_a, Color("#f2ece0"), 200.0)
	_spawn_ripple(pos_b, Color("#f2ece0"), 200.0)
	_spawn_burst((pos_a + pos_b) * 0.5, Color("#f2ece0"), 28)
	AudioSynth.play_chord([261.63, 329.63, 392.00], 3.0, 0.095)
	_set_caption("Por dois pontos passa uma única reta.", "Axioma de Incidência")
	_enter_btn.visible = true


func _go_to_board() -> void:
	get_tree().change_scene_to_file("res://scenes/era_board.tscn")


func _nearest_point(p: Vector2, max_d: float = 54.0) -> String:
	var best := ""
	var best_d := max_d
	if alpha_a > 0.3 and p.distance_to(pos_a) < best_d:
		best_d = p.distance_to(pos_a)
		best = "A"
	if alpha_b > 0.3 and p.distance_to(pos_b) < best_d:
		best = "B"
	return best


func _point_pos(k: String) -> Vector2:
	return pos_a if k == "A" else pos_b


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mp: Vector2 = event.position
		pointer_pos = mp
		if event.pressed:
			if phase == Phase.VOID:
				_birth_point_a()
				return
			if phase == Phase.POINT_A:
				_birth_point_b()
				return
			if phase == Phase.READY_LINE:
				var hit := _nearest_point(mp, 58.0)
				if hit != "":
					if dragging_from != "" and dragging_from != hit:
						_birth_line()
					else:
						dragging_from = hit
						_spawn_ripple(_point_pos(hit), Color("#f2ece0"), 75.0)
						AudioSynth.play_tone(261.63 if hit == "A" else 329.63, 0.9, 0.08)
				else:
					dragging_from = ""
	elif event is InputEventMouseMotion:
		pointer_pos = event.position
		if dragging_from != "" and phase == Phase.READY_LINE:
			if randf() < 0.35:
				particles.append({
					"pos": pointer_pos + Vector2(randf_range(-4, 4), randf_range(-4, 4)),
					"vel": Vector2(randf_range(-12, 12), randf_range(-12, 12)),
					"life": 0.65,
					"decay": 1.8,
					"r": 1.6,
					"col": Color("#e0a81e"),
				})
			var hit := _nearest_point(pointer_pos, 48.0)
			if hit != "" and hit != dragging_from:
				_birth_line()


func _process(delta: float) -> void:
	t += delta
	phase_timer += delta

	if phase == Phase.VOID and phase_timer > 2.8:
		_birth_point_a()
	elif phase == Phase.POINT_A and phase_timer > 2.6:
		_birth_point_b()

	if phase >= Phase.POINT_A:
		alpha_a = lerpf(alpha_a, 1.0, delta * 3.5)
		_era_label.modulate.a = lerpf(_era_label.modulate.a, 0.52, delta * 2.0)
	if phase >= Phase.READY_LINE:
		alpha_b = lerpf(alpha_b, 1.0, delta * 3.5)
	if phase >= Phase.LINE_BORN:
		line_progress = lerpf(line_progress, 1.0, delta * 1.9)

	for i in range(ripples.size() - 1, -1, -1):
		var rp: Dictionary = ripples[i]
		rp["r"] = lerpf(float(rp["r"]), float(rp["max_r"]), delta * 2.8)
		rp["a"] = float(rp["a"]) * pow(0.22, delta)
		if float(rp["a"]) < 0.015:
			ripples.remove_at(i)

	for i in range(particles.size() - 1, -1, -1):
		var pt: Dictionary = particles[i]
		pt["pos"] = pt["pos"] + pt["vel"] * delta
		pt["vel"] = pt["vel"] * pow(0.25, delta)
		pt["life"] = float(pt["life"]) - float(pt["decay"]) * delta
		if float(pt["life"]) <= 0.0:
			particles.remove_at(i)

	queue_redraw()


func _draw() -> void:
	var vp := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, vp), Color("#0d0f14"), true)

	for s in stars:
		var tw := 0.5 + 0.5 * sin(t * float(s["sp"]) + float(s["ph"]))
		draw_circle(Vector2(float(s["nx"]) * vp.x, float(s["ny"]) * vp.y), float(s["r"]), Color(0.95, 0.92, 0.88, float(s["a"]) * tw))

	if phase == Phase.VOID:
		var r := 20.0 + sin(t * 2.2) * 6.0
		draw_arc(vp * 0.5, r, 0.0, TAU, 48, Color(0.88, 0.66, 0.12, 0.28), 1.4, true)

	if phase >= Phase.LINE_BORN:
		var dir := (pos_b - pos_a).normalized()
		var ext := maxf(vp.x, vp.y) * 1.4 * pow(line_progress, 1.25)
		draw_line(pos_a - dir * ext, pos_b + dir * ext, Color(0.95, 0.92, 0.88, 0.24), 1.6, true)
		draw_line(pos_a, pos_b, Color("#f2ece0"), 2.6, true)

	if dragging_from != "":
		draw_dashed_line(_point_pos(dragging_from), pointer_pos, Color(0.88, 0.66, 0.12, 0.78), 2.0, 6.0, true)

	for rp in ripples:
		var c: Color = rp["col"]
		c.a = float(rp["a"])
		draw_arc(rp["pos"], float(rp["r"]), 0.0, TAU, 64, c, 1.5, true)

	for pt in particles:
		var c: Color = pt["col"]
		c.a = maxf(0.0, float(pt["life"]))
		draw_circle(pt["pos"], float(pt["r"]), c)

	_draw_glow_point(pos_a, alpha_a, Color("#e0a81e"), 0.0)
	_draw_glow_point(pos_b, alpha_b, Color("#60a5fa"), 1.5)


func _draw_glow_point(p: Vector2, a: float, col: Color, ph: float) -> void:
	if a <= 0.01:
		return
	var breathe := 1.0 + sin(t * 2.4 + ph) * 0.14
	draw_circle(p, 30.0 * breathe, Color(col.r, col.g, col.b, a * 0.12))
	draw_circle(p, 16.0 * breathe, Color(col.r, col.g, col.b, a * 0.24))
	if phase == Phase.READY_LINE:
		draw_arc(p, 18.0 * breathe, 0.0, TAU, 36, Color(col.r, col.g, col.b, a * 0.48), 1.3, true)
	draw_circle(p, 6.0 * a, Color(0.98, 0.96, 0.93, a))
