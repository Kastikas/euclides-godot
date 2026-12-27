extends Node2D
## Era I — Incidência (Abordagem exploratória estilo Doodle God + Mobile-first).
## - Um único plano vivo (sem lista numerada de fases!).
## - Drop-down esquerdo com ícones vetoriais auto-explicativos (fica VERMELHO no Modo Demonstração).
## - Axiom clicável para pedir dica sob demanda.
## - Notas de piano ascendentes + brilho radial de "lâmpada quase acendendo".
## - Rigor aparece de surpresa como obstáculo real (zero Drag Test, zero vazamento de Era II).

enum Mode { BUILD, PROOF }

const WORLD_HALF_H: float = 3.2

const BUILD_TOOLS := [
	{"id": "point", "label": "Ponto", "icon": "point"},
	{"id": "line", "label": "Reta", "icon": "line"},
]

const PROOF_TOOLS_112 := [
	{"id": "assume_two", "label": "Supor 2 pontos", "icon": "assume_two"},
	{"id": "ax1", "label": "Axioma 1", "icon": "ax1"},
	{"id": "coincident", "label": "r = s", "icon": "coincident"},
	{"id": "contradiction", "label": "Contradição", "icon": "contradiction"},
]

const PROOF_TOOLS_122 := [
	{"id": "assume_eq", "label": "Supor AB = BC", "icon": "assume_eq"},
	{"id": "collinear", "label": "Colineares", "icon": "collinear"},
	{"id": "ax1", "label": "Axioma 1", "icon": "ax1"},
	{"id": "contradiction", "label": "Contradição", "icon": "contradiction"},
]

# Descobertas em ordem: chaves alinhadas ao CodexData ("1.1" .. "1.6")
var completed: Dictionary = {}
var mode: Mode = Mode.BUILD
var active_proof: String = "" # "1.4" | "1.5" | ""
var active_tool: String = "point"

var objects: Array = []
var history: Array[String] = []
var id_counter: int = 1
var pending_first: Dictionary = {}
var hover_world := Vector2.ZERO
var snap_target: Dictionary = {}

var proof := ProofEngine.new()

# Atmosfera, "lâmpada quase acendendo" e personagens
var t: float = 0.0
var stars: Array[Dictionary] = []
var ripples: Array[Dictionary] = []
var proximity: float = 0.0          # 0.0 (longe) -> 1.0 (quase descobrindo!)
var lightbulb_glow: float = 0.0     # suavizado de proximity
var bulb_flash: float = 0.0         # clarão quando cristaliza uma descoberta
var base_warmth: float = 0.0        # sobe levemente a cada descoberta permanente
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
var _mode_chip: Label
var _progress_label: Label
var _facts_label: Label
var _speech_sub: Label
var _speech_main: Label
var _undo_btn: Button
var _codex_panel: PanelContainer
var _codex_content: VBoxContainer
var _codex_tab: String = "catalog"


func _ready() -> void:
	_init_stars()
	_build_ui()
	_reset_world()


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


func _reset_world() -> void:
	objects = [
		{"id": "A", "type": "point", "x": -1.4, "y": -0.25, "label": "A", "given": true},
		{"id": "B", "type": "point", "x": 1.4, "y": 0.35, "label": "B", "given": true},
	]
	history.clear()
	pending_first = {}
	proof.reset()
	mode = Mode.BUILD
	active_proof = ""
	rigor_active = false
	active_tool = "line"
	proximity = 0.18
	_set_speech("axiom", "Explore o plano. Toque em Axiom se precisar de uma pista.")
	_refresh_ui()
	queue_redraw()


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
	return Vector2(52.0, 126.0)


func _rigor_pos() -> Vector2:
	var vp := get_viewport_rect().size
	return Vector2(vp.x - 52.0, 126.0)


func _set_speech(who: String, text: String, sub_override: String = "") -> void:
	speaker_now = who
	_speech_sub.text = (sub_override if sub_override != "" else ("AXIOM" if who == "axiom" else "RIGOR")).to_upper()
	_speech_sub.add_theme_color_override("font_color", Color("#e0a81e") if who == "axiom" else Color("#ef5347"))
	_speech_main.text = text


func _spawn_ripple(p: Vector2, col: Color, max_r: float = 150.0) -> void:
	ripples.append({"pos": p, "r": 4.0, "max_r": max_r, "a": 0.68, "col": col})


func _trigger_discovery(stage_key: String, msg: String, world_center: Vector2 = Vector2.ZERO) -> void:
	if completed.has(stage_key):
		return
	completed[stage_key] = true
	bulb_flash = 1.0
	base_warmth = minf(1.0, float(completed.size()) / 5.0)
	proximity = 0.0
	_spawn_ripple(_to_screen(world_center), Color("#e0a81e"), 260.0)
	AudioSynth.play_chord([261.63, 329.63, 392.00, 523.25], 2.9, 0.095)
	_set_speech("axiom", msg, "DESCOBERTA · CÓDICE")

	# Se completou todas as 5 descobertas principais da Era I, revela Muro I!
	if completed.has("1.1") and completed.has("1.2") and completed.has("1.3") and completed.has("1.4") and completed.has("1.5") and not completed.has("1.6"):
		completed["1.6"] = true
		rigor_active = true
		_set_speech("rigor", "3 pontos e 3 retas já satisfazem toda a Era I. Quem está no meio?", "MURO I · FIM DA ERA I")
	_refresh_ui()


func _give_axiom_hint() -> void:
	axiom_pulse = 1.0
	_spawn_ripple(_axiom_pos(), Color("#e0a81e"), 90.0)
	if mode == Mode.PROOF:
		AudioSynth.play_proximity(0.35)
		if active_proof == "1.4":
			_set_speech("axiom", "E se duas retas dividissem dois pontos distintos? O que diz o Axioma 1?")
		elif active_proof == "1.5":
			_set_speech("axiom", "Tente imaginar que AB e BC fossem a mesma reta. Onde C iria parar?")
		return

	if not completed.has("1.1"):
		AudioSynth.play_proximity(0.25)
		_set_speech("axiom", "Duas estrelas solitárias… experimente uni-las com uma Reta.")
	elif not completed.has("1.3"):
		AudioSynth.play_proximity(0.4)
		_set_speech("axiom", "Uma reta precisa de pelo menos dois pontos — e o plano, de um ponto fora dela.")
	elif not completed.has("1.2"):
		AudioSynth.play_proximity(0.55)
		_set_speech("axiom", "Com duas retas que se encontram, toque no ponto já comum entre elas.")
	elif not completed.has("1.4"):
		AudioSynth.play_proximity(0.7)
		_set_speech("axiom", "Rigor duvida das retas que se cruzam… tente marcar mais um encontro.")
	elif not completed.has("1.5"):
		AudioSynth.play_proximity(0.85)
		_set_speech("axiom", "Três pontos que não vivem na mesma reta… trace as três retas entre eles.")
	else:
		AudioSynth.play_chord([261.63, 392.00, 523.25], 2.2, 0.08)
		_set_speech("axiom", "Você esgotou a Era I. Explore o Códice ou aguarde a Era II — Ordem.")


# =========================================================================
# UI MOBILE-FIRST (DROP-DOWN ESQUERDO COM ÍCONES + CÓDICE + VOZ)
# =========================================================================
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	# Topo limpo e tocável
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 14
	top.offset_top = 12
	top.offset_right = -14
	top.offset_bottom = 52
	top.add_theme_constant_override("separation", 8)
	layer.add_child(top)

	# Botão do drop-down esquerdo (grande para polegar!)
	_dropdown_btn = Button.new()
	_dropdown_btn.text = "☰  Ferramentas"
	_dropdown_btn.custom_minimum_size = Vector2(142, 42)
	_dropdown_btn.add_theme_font_size_override("font_size", 14)
	_dropdown_btn.pressed.connect(func():
		_dropdown_open = not _dropdown_open
		_dropdown_panel.visible = _dropdown_open
		_style_dropdown()
	)
	top.add_child(_dropdown_btn)

	# Centro: contador minimalista de descobertas
	var mid_v := VBoxContainer.new()
	mid_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_v.alignment = BoxContainer.ALIGNMENT_CENTER
	mid_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(mid_v)

	_mode_chip = Label.new()
	_mode_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mode_chip.add_theme_font_size_override("font_size", 11)
	mid_v.add_child(_mode_chip)

	_progress_label = Label.new()
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.add_theme_font_size_override("font_size", 12)
	_progress_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.65))
	mid_v.add_child(_progress_label)

	var codex_btn := Button.new()
	codex_btn.text = "Códice"
	codex_btn.custom_minimum_size = Vector2(78, 42)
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

	# Drop-down esquerdo com ícones vetoriais auto-explicativos
	_dropdown_panel = PanelContainer.new()
	_dropdown_panel.visible = false
	_dropdown_panel.position = Vector2(14, 60)
	_dropdown_panel.custom_minimum_size = Vector2(210, 0)
	layer.add_child(_dropdown_panel)

	_dropdown_list = VBoxContainer.new()
	_dropdown_list.add_theme_constant_override("separation", 6)
	_dropdown_panel.add_child(_dropdown_list)

	# Fatos provados (discreto abaixo do topo no Modo Demonstração)
	_facts_label = Label.new()
	_facts_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_facts_label.offset_top = 56
	_facts_label.offset_left = 88
	_facts_label.offset_right = -88
	_facts_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_facts_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_facts_label.add_theme_font_size_override("font_size", 11)
	_facts_label.add_theme_color_override("font_color", Color(0.98, 0.72, 0.68, 0.85))
	_facts_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_facts_label)

	# Rodapé: voz flutuante + botões mínimos (Desfazer / Limpar)
	var caption_box := VBoxContainer.new()
	caption_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	caption_box.offset_top = -126
	caption_box.offset_bottom = -58
	caption_box.offset_left = 20
	caption_box.offset_right = -20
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
	_speech_main.add_theme_font_size_override("font_size", 16)
	_speech_main.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.94))
	caption_box.add_child(_speech_main)

	var bot := HBoxContainer.new()
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.offset_left = 16
	bot.offset_right = -16
	bot.offset_top = -52
	bot.offset_bottom = -12
	bot.alignment = BoxContainer.ALIGNMENT_END
	bot.add_theme_constant_override("separation", 10)
	layer.add_child(bot)

	_undo_btn = Button.new()
	_undo_btn.text = "↩ Desfazer"
	_undo_btn.flat = true
	_undo_btn.custom_minimum_size = Vector2(96, 38)
	_undo_btn.pressed.connect(_undo)
	bot.add_child(_undo_btn)

	var clear_btn := Button.new()
	clear_btn.text = "↺ Limpar"
	clear_btn.flat = true
	clear_btn.custom_minimum_size = Vector2(84, 38)
	clear_btn.pressed.connect(_reset_world)
	bot.add_child(clear_btn)

	var intro_btn := Button.new()
	intro_btn.text = "Gênesis"
	intro_btn.flat = true
	intro_btn.custom_minimum_size = Vector2(76, 38)
	intro_btn.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.45))
	intro_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/genesis.tscn"))
	bot.add_child(intro_btn)

	_build_codex_modal(layer)


func _style_dropdown() -> void:
	var is_proof := (mode == Mode.PROOF)
	var accent := Color("#ef5347") if is_proof else Color("#e0a81e")
	var bg := Color(0.16, 0.05, 0.05, 0.95) if is_proof else Color(0.08, 0.09, 0.12, 0.94)

	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.65)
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
	_dropdown_btn.text = ("⚠  Prova" if is_proof else "☰  Ferramentas") + (" ▴" if _dropdown_open else " ▾")


func _refresh_ui() -> void:
	_style_dropdown()

	if mode == Mode.BUILD:
		_mode_chip.text = "ERA I · EXPLORAÇÃO"
		_mode_chip.add_theme_color_override("font_color", Color(0.88, 0.66, 0.12, 0.78))
	else:
		_mode_chip.text = "MODO DEMONSTRAÇÃO"
		_mode_chip.add_theme_color_override("font_color", Color("#ef5347"))

	var main_done := 0
	for k in ["1.1", "1.2", "1.3", "1.4", "1.5"]:
		if completed.has(k):
			main_done += 1
	_progress_label.text = "%d / 5 descobertas" % main_done
	_facts_label.text = "  ·  ".join(proof.get_summary_list()) if mode == Mode.PROOF else ""

	# Preenche o drop-down esquerdo com ícones GeoIcon + botões grandes para celular
	for c in _dropdown_list.get_children():
		c.queue_free()

	var is_proof := (mode == Mode.PROOF)
	var accent := Color("#ef5347") if is_proof else Color("#e0a81e")
	var list: Array = BUILD_TOOLS
	if is_proof:
		list = PROOF_TOOLS_122 if active_proof == "1.5" else PROOF_TOOLS_112

	for tdef in list:
		var tid: String = tdef["id"]
		var row_btn := Button.new()
		row_btn.flat = true
		row_btn.custom_minimum_size = Vector2(188, 46)
		row_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT

		var hbox := HBoxContainer.new()
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_theme_constant_override("separation", 10)
		row_btn.add_child(hbox)

		var ic := GeoIcon.new()
		var sel := (active_tool == tid and mode == Mode.BUILD)
		ic.setup(String(tdef["icon"]), accent if (sel or is_proof) else Color(0.95, 0.92, 0.88, 0.85), Vector2(30, 30))
		hbox.add_child(ic)

		var lbl := Label.new()
		lbl.text = String(tdef["label"])
		lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.add_theme_color_override("font_color", accent if sel else Color(0.95, 0.92, 0.88, 0.92))
		hbox.add_child(lbl)

		row_btn.pressed.connect(func():
			if mode == Mode.BUILD:
				active_tool = tid
				pending_first = {}
				_dropdown_open = false
				_dropdown_panel.visible = false
				AudioSynth.play_proximity(0.18 if tid == "point" else 0.35)
			else:
				_handle_proof_tool(tid)
			_refresh_ui()
			queue_redraw()
		)
		_dropdown_list.add_child(row_btn)

	_undo_btn.visible = (mode == Mode.BUILD)
	_undo_btn.disabled = history.is_empty()


func _build_codex_modal(layer: CanvasLayer) -> void:
	_codex_panel = PanelContainer.new()
	_codex_panel.visible = false
	_codex_panel.set_anchors_preset(Control.PRESET_CENTER)
	_codex_panel.offset_left = -290
	_codex_panel.offset_right = 290
	_codex_panel.offset_top = -230
	_codex_panel.offset_bottom = 230
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.08, 0.11, 0.97)
	sb.border_color = Color(0.88, 0.66, 0.12, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(12)
	sb.set_content_margin_all(18)
	_codex_panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(_codex_panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	_codex_panel.add_child(root_v)

	var header := HBoxContainer.new()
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
	close_btn.custom_minimum_size = Vector2(36, 36)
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
		k_lbl.text = ("%s · %s" % [entry["kind"], entry["title"]]) if unlocked else ("🔒 %s · %s" % [entry["kind"], entry["title"]])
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

		box.add_child(HSeparator.new())
		_codex_content.add_child(box)


# =========================================================================
# PROVAS CONTRA RIGOR (MODO DEMONSTRAÇÃO VERMELHO)
# =========================================================================
func _enter_proof(proof_id: String, rigor_line: String) -> void:
	mode = Mode.PROOF
	active_proof = proof_id
	proof.reset()
	rigor_active = true
	rigor_shake = 1.0
	proximity = 0.25
	_dropdown_open = true
	_dropdown_panel.visible = true
	_set_speech("rigor", rigor_line)
	AudioSynth.play_chord([196.0, 233.08], 1.5, 0.09)
	_refresh_ui()
	queue_redraw()


func _handle_proof_tool(tid: String) -> void:
	if active_proof == "1.4":
		var res := {}
		match tid:
			"assume_two":
				res = proof.prop112_assume_two_points()
				if res.get("ok", false):
					proximity = 0.55
					AudioSynth.play_proximity(0.55)
			"ax1":
				res = proof.prop112_apply_axiom1()
				if res.get("ok", false):
					proximity = 0.82
					AudioSynth.play_proximity(0.82)
			"coincident":
				res = proof.prop112_apply_axiom1() if not proof.has_fact("coincident_lines") else {"ok": true, "msg": "Com 2 pontos comuns, r = s."}
				if res.get("ok", false):
					proximity = 0.88
					AudioSynth.play_proximity(0.88)
			"contradiction":
				res = proof.prop112_apply_contradiction()
		if res.get("ok", false):
			if proof.has_fact("coincident_lines") and proof.has_fact("contradiction_distinct"):
				mode = Mode.BUILD
				active_proof = ""
				rigor_active = false
				_dropdown_open = false
				_dropdown_panel.visible = false
				_trigger_discovery("1.4", "Prop. 1.1.2 provada! Nasceram as retas concorrentes.")
			else:
				_set_speech("axiom", res["msg"])
		else:
			rigor_shake = 0.65
			proximity = maxf(0.1, proximity - 0.15)
			_set_speech("rigor", res.get("msg", "Isso não se sustenta."))
			AudioSynth.play_piano(164.81, 0.8, 0.11)
		return

	if active_proof == "1.5":
		var res2 := {}
		match tid:
			"assume_eq":
				res2 = proof.ex122_assume_equal_lines()
				if res2.get("ok", false):
					proximity = 0.55
					AudioSynth.play_proximity(0.55)
			"collinear":
				res2 = proof.ex122_apply_collinear()
				if res2.get("ok", false):
					proximity = 0.85
					AudioSynth.play_proximity(0.85)
			"ax1":
				res2 = {"ok": true, "msg": "Cada par distinto determina uma única reta."}
				AudioSynth.play_proximity(0.4)
			"contradiction":
				res2 = proof.ex122_apply_contradiction()
		if res2.get("ok", false):
			if proof.has_fact("contradiction_noncol"):
				mode = Mode.BUILD
				active_proof = ""
				rigor_active = false
				_dropdown_open = false
				_dropdown_panel.visible = false
				_trigger_discovery("1.5", "3 pontos não-colineares determinam 3 retas distintas!")
			else:
				_set_speech("axiom", res2["msg"])
		else:
			rigor_shake = 0.65
			proximity = maxf(0.1, proximity - 0.15)
			_set_speech("rigor", res2.get("msg", "Ainda há uma brecha."))
			AudioSynth.play_piano(164.81, 0.8, 0.11)


# =========================================================================
# EXPLORAÇÃO LIVRE (DETECÇÃO ORGÂNICA DE DESCOBERTAS)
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


func _find_snap(world_pos: Vector2, state: Dictionary) -> Dictionary:
	var v := _get_view()
	var thresh := 28.0 / float(v["scale"]) # maior para dedo no celular!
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

	# Detectar interseções existentes entre 2 retas
	var lines: Array = []
	for o in objects:
		if o.get("type", "") == "line":
			lines.append(o)
	for i in range(lines.size()):
		for j in range(i + 1, lines.size()):
			var inters := GeoEngine.pair_intersections(lines[i], lines[j], pts, by_id)
			for p in inters:
				var d := world_pos.distance_to(p)
				if d < best_d:
					best_d = d
					best = {"kind": "intersection", "l1": lines[i]["id"], "l2": lines[j]["id"], "pos": p}
	return best


func _ensure_point(snap: Dictionary, world_pos: Vector2) -> String:
	if not snap.is_empty() and snap.get("kind", "") == "point":
		return String(snap["id"])
	var pid := "p%d" % id_counter
	id_counter += 1
	objects.append({"id": pid, "type": "point", "x": world_pos.x, "y": world_pos.y, "label": ""})
	return pid


func _check_discoveries() -> void:
	var ev := GeoEngine.evaluate(objects)
	var pts: Dictionary = ev["points"]
	var by_id: Dictionary = ev["by_id"]

	var lines: Array = []
	for o in objects:
		if o.get("type", "") == "line":
			lines.append(o)

	# 1.1 — Axioma 1: primeira reta traçada entre 2 pontos distintos
	if not completed.has("1.1") and lines.size() >= 1:
		_trigger_discovery("1.1", "Axioma 1: por dois pontos distintos passa uma única reta.")
		return

	# 1.3 — Axioma 2: existe uma reta com ≥2 pontos e um ponto fora dela
	if not completed.has("1.3") and lines.size() >= 1:
		for l_obj in lines:
			var g := GeoEngine.resolve_geom(l_obj, pts, by_id)
			if g.is_empty():
				continue
			var on_count := 0
			var off_count := 0
			for pid in pts:
				var d := GeoEngine.point_line_dist(pts[pid]["pos"], g)
				if d < 0.14: on_count += 1
				elif d > 0.35: off_count += 1
			if on_count >= 2 and off_count >= 1:
				proximity = 0.7
				_trigger_discovery("1.3", "Axioma 2: nasceu um ponto fora da reta — agora existe um plano!")
				return

	# 1.5 — 3 pontos não-colineares com as 3 retas traçadas → Rigor interrompe!
	if completed.has("1.1") and completed.has("1.3") and not completed.has("1.5") and lines.size() >= 3:
		var pt_ids: Array = pts.keys()
		for i in range(pt_ids.size()):
			for j in range(i + 1, pt_ids.size()):
				for k in range(j + 1, pt_ids.size()):
					var pa: Vector2 = pts[pt_ids[i]]["pos"]
					var pb: Vector2 = pts[pt_ids[j]]["pos"]
					var pc: Vector2 = pts[pt_ids[k]]["pos"]
					var lab := GeoEngine.line_from_points(pa, pb)
					if lab.is_empty() or GeoEngine.point_line_dist(pc, lab) < 0.3:
						continue
					var has_ab := false
					var has_bc := false
					var has_ca := false
					for lo in lines:
						var gl := GeoEngine.resolve_geom(lo, pts, by_id)
						if gl.is_empty(): continue
						var oa := GeoEngine.point_line_dist(pa, gl) < 0.12
						var ob := GeoEngine.point_line_dist(pb, gl) < 0.12
						var oc := GeoEngine.point_line_dist(pc, gl) < 0.12
						if oa and ob: has_ab = true
						if ob and oc: has_bc = true
						if oc and oa: has_ca = true
					if has_ab and has_bc and has_ca:
						_enter_proof("1.5", "Como sabe que essas 3 retas são realmente distintas?")
						return

	# Feedback quente/frio (piano + lâmpada!)
	var next_prox := minf(0.85, float(lines.size()) * 0.22 + float(pts.size() - 2) * 0.12)
	proximity = maxf(proximity, clampf(next_prox, 0.0, 0.85))
	AudioSynth.play_proximity(proximity)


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

	# Fecha o drop-down se tocar fora dele
	if _dropdown_open and event.position.x > 240:
		_dropdown_open = false
		_dropdown_panel.visible = false
		_style_dropdown()

	# Clicar no Axiom (dica sob demanda!)
	if event.position.distance_to(_axiom_pos()) < 42.0:
		_give_axiom_hint()
		return

	if mode != Mode.BUILD:
		return

	hover_world = _to_world(event.position)
	var state := GeoEngine.evaluate(objects)
	var snap := _find_snap(hover_world, state)

	# Tocar em um cruzamento de 2 retas!
	if not snap.is_empty() and snap.get("kind", "") == "intersection":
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

	# Reta
	if pending_first.is_empty():
		_push_history()
		var p1 := _ensure_point(snap, hover_world)
		pending_first = {"p1": p1}
		AudioSynth.play_proximity(maxf(0.25, proximity))
		queue_redraw()
	else:
		var p1_id: String = pending_first["p1"]
		var p2_id := _ensure_point(snap, hover_world)
		if p2_id == p1_id:
			return
		objects.append({"id": "l%d" % id_counter, "type": "line", "p1": p1_id, "p2": p2_id})
		id_counter += 1
		pending_first = {}
		_check_discoveries()
		_refresh_ui()
		queue_redraw()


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
	var intensity := clampf(base_warmth * 0.14 + lightbulb_glow * 0.22 + bulb_flash * 0.34, 0.0, 0.55)
	if intensity <= 0.005:
		return
	var center := vp * 0.5
	var max_r := maxf(vp.x, vp.y) * 0.58
	# Camadas radiais suaves em dourado/âmbar — efeito de lâmpada quase acendendo!
	for i in range(5):
		var frac := 1.0 - float(i) * 0.18
		var a := intensity * (0.16 + float(i) * 0.04)
		var col := Color("#ef5347") if (mode == Mode.PROOF and i >= 2) else Color("#e0a81e")
		draw_circle(center, max_r * frac, Color(col.r, col.g, col.b, a * 0.38))


func _draw_axiom_avatar(pos: Vector2) -> void:
	var breathe := 1.0 + sin(t * 2.1) * 0.12 + axiom_pulse * 0.3
	var glow := 1.25 if speaker_now == "axiom" else 0.8
	draw_circle(pos, 30.0 * breathe, Color(0.88, 0.66, 0.12, 0.11 * glow))
	draw_arc(pos, 15.0 * breathe, 0.0, TAU, 36, Color(0.88, 0.66, 0.12, 0.58 * glow), 1.5, true)
	draw_arc(pos, 9.0, t * 0.7, t * 0.7 + PI * 1.4, 24, Color(0.96, 0.86, 0.58, 0.78 * glow), 1.3, true)
	draw_circle(pos, 4.0, Color(0.99, 0.96, 0.85, 0.95 * glow))


func _draw_rigor_avatar(pos: Vector2) -> void:
	if rigor_alpha <= 0.02:
		return
	var shake_vec := Vector2(sin(t * 50.0), cos(t * 43.0)) * rigor_shake * 5.0
	var p := pos + shake_vec
	var r := 16.0 + rigor_shake * 5.0
	var rot := t * (0.55 + rigor_shake * 2.2)
	draw_circle(p, r * 1.9, Color(0.84, 0.21, 0.17, 0.14 * rigor_alpha))
	var poly := PackedVector2Array()
	for i in range(4):
		var ang := rot + float(i) * PI * 0.5
		poly.append(p + Vector2(cos(ang), sin(ang)) * r)
	poly.append(poly[0])
	draw_polyline(poly, Color(0.94, 0.33, 0.28, 0.9 * rigor_alpha), 1.9, true)
	draw_circle(p, 3.5, Color(0.98, 0.76, 0.73, 0.95 * rigor_alpha))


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

	# Retas infinitas
	for o in objects:
		if o.get("type", "") != "line":
			continue
		var g := GeoEngine.resolve_geom(o, pts, by_id)
		if g.is_empty():
			continue
		var p1: Vector2 = g["p1"]
		var dir: Vector2 = g["dir"]
		var col := Color("#ef5347") if (mode == Mode.PROOF and proof.has_fact("coincident_lines")) else Color(0.95, 0.92, 0.88, 0.78)
		draw_line(_to_screen(p1 - dir * 18.0), _to_screen(p1 + dir * 18.0), col, 2.0, true)

	# Ghost da reta em construção
	if mode == Mode.BUILD and active_tool == "line" and pending_first.has("p1") and pts.has(pending_first["p1"]):
		var p1: Vector2 = pts[pending_first["p1"]]["pos"]
		var target_w: Vector2 = snap_target["pos"] if not snap_target.is_empty() else hover_world
		var gl := GeoEngine.line_from_points(p1, target_w)
		if not gl.is_empty():
			var d: Vector2 = gl["dir"]
			draw_dashed_line(_to_screen(p1 - d * 18.0), _to_screen(p1 + d * 18.0), Color(0.95, 0.92, 0.88, 0.45), 1.6, 5.0, true)

	# Anel de snap (ponto ou interseção)
	if not snap_target.is_empty():
		var col := Color("#ef5347") if snap_target.get("kind", "") == "intersection" else Color("#e0a81e")
		draw_arc(_to_screen(snap_target["pos"]), 14.0, 0.0, TAU, 28, col, 2.2, true)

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
		draw_circle(sp, 15.0, Color(col.r, col.g, col.b, 0.16))
		draw_circle(sp, 5.8, Color(0.98, 0.96, 0.93, 0.96))
		var lbl: String = info.get("label", "")
		if lbl != "" and font != null:
			draw_string(font, sp + Vector2(11, -9), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.95, 0.92, 0.88, 0.72))
