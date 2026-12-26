class_name GeoStages
extends RefCounted
## Definição das Eras Axiomáticas (Incidência → Ordem → Congruência → Paralelas),
## dos "Muros" e dos diálogos de Axiom (criador) e Rigor (desafiante).

const BYRNE_RED := Color("#d6362b")
const BYRNE_BLUE := Color("#1d5ea8")
const BYRNE_YELLOW := Color("#e0a81e")
const BYRNE_GREEN := Color("#2a7b4f")

const AXIOMS := [
	{"id": "incidence", "era": "Era I", "name": "Incidência", "color": Color("#d6362b"), "desc": "Pontos, retas e 'pertence a'."},
	{"id": "order", "era": "Era II", "name": "Ordem", "color": Color("#e0a81e"), "desc": "Relação 'estar entre': segmentos e lados."},
	{"id": "congruence", "era": "Era III", "name": "Congruência", "color": Color("#1d5ea8"), "desc": "Igualdade de distâncias (compasso)."},
	{"id": "parallels", "era": "Era IV", "name": "Paralelas", "color": Color("#2a7b4f"), "desc": "Por um ponto fora da reta, única paralela."},
]


static func get_stages() -> Array[Dictionary]:
	return [
		{
			"id": "1.1",
			"era": "incidence",
			"short": "I.1",
			"title": "Dois pontos, uma reta",
			"speaker": "axiom",
			"line": "Eu dei dois pontos ao vazio. Ligue-os.",
			"hint": "Reta → clique em A, depois em B.",
			"rigor_present": false,
			"axioms": ["incidence"],
			"macros": [],
			"default_tool": "line",
			"objects": [
				{"id": "A", "type": "point", "x": -1.9, "y": -0.35, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.9, "y": 0.55, "label": "B", "given": true},
			],
			"success": "A primeira lei despertou: por dois pontos passa uma única reta.",
		},
		{
			"id": "1.2",
			"era": "incidence",
			"short": "I.2",
			"title": "O encontro",
			"speaker": "rigor",
			"line": "Duas retas cruzam o nada. Prove que existe o encontro.",
			"hint": "Reta em A→C e B→D. Depois Ponto no cruzamento.",
			"rigor_present": true,
			"rigor_challenge": "Mostre-me que esse ponto não é só um rabisco.",
			"rigor_defeat": "Hum… justo. Elas realmente se encontram num único ponto.",
			"axioms": ["incidence"],
			"macros": [],
			"default_tool": "line",
			"objects": [
				{"id": "A", "type": "point", "x": -2.2, "y": 1.2, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": -2.0, "y": -1.2, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": 2.2, "y": -1.1, "label": "C", "given": true},
				{"id": "D", "type": "point", "x": 2.0, "y": 1.3, "label": "D", "given": true},
			],
			"success": "Rigor recuou. O encontro é único.",
		},
		{
			"id": "m1",
			"era": "incidence",
			"short": "Muro I",
			"is_wall": true,
			"speaker": "rigor",
			"line": "Qual desses três pontos está 'no meio'? Você não sabe dizer.",
			"hint": "Desafie Rigor para descobrir o limite da Era I.",
			"rigor_present": true,
			"title": "Muro I — Quem está no meio?",
			"axioms": ["incidence"],
			"macros": [],
			"default_tool": "move",
			"wall_badge": "RIGOR · LIMITE DA ERA I",
			"wall_title": "Sem Ordem, não existe 'no meio'!",
			"wall_body": "Rigor sorri: com apenas Incidência, a reta não tem direção, começo nem fim. Axiom intervém e concede o Axioma de Ordem — nasce a relação A − B − C.",
			"wall_unlock": "Axiom: conceder Ordem →",
			"objects": [
				{"id": "A", "type": "point", "x": -2.4, "y": 0.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 0.2, "y": 0.0, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": 2.4, "y": 0.0, "label": "C", "given": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "C", "given": true},
			],
		},
		{
			"id": "2.1",
			"era": "order",
			"short": "II.1",
			"title": "Teorema de Pasch",
			"speaker": "rigor",
			"line": "A reta azul entrou no triângulo por AB. Onde ela sai?",
			"hint": "Use Ponto exatamente onde a reta azul cruza AC ou BC.",
			"rigor_present": true,
			"rigor_challenge": "Se eu mover o triângulo, ela ainda sai por um lado?",
			"rigor_defeat": "Impecável. Não há como escapar sem cruzar outro lado.",
			"axioms": ["incidence", "order"],
			"macros": [],
			"default_tool": "point",
			"objects": [
				{"id": "A", "type": "point", "x": -2.0, "y": -1.3, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 2.2, "y": -1.3, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": -0.2, "y": 1.85, "label": "C", "given": true},
				{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
				{"id": "sBC", "type": "segment", "p1": "B", "p2": "C", "given": true},
				{"id": "sCA", "type": "segment", "p1": "C", "p2": "A", "given": true},
				{"id": "P", "type": "point", "x": 0.3, "y": -2.2, "label": "P", "given": true},
				{"id": "Q", "type": "point", "x": -1.4, "y": 1.45, "label": "Q", "given": true},
				{"id": "r", "type": "line", "p1": "P", "p2": "Q", "given": true, "color": Color("#60a5fa")},
			],
			"success": "Pasch provado diante de Rigor.",
		},
		{
			"id": "m2",
			"era": "order",
			"short": "Muro II",
			"is_wall": true,
			"speaker": "rigor",
			"line": "Tudo aqui é borracha. Como saber se dois lados são iguais?",
			"hint": "Desafie Rigor para despertar o Compasso.",
			"rigor_present": true,
			"title": "Muro II — Dois lados iguais",
			"axioms": ["incidence", "order"],
			"macros": [],
			"default_tool": "move",
			"wall_badge": "RIGOR · LIMITE DA ERA II",
			"wall_title": "Sem Congruência, nada guarda medida!",
			"wall_body": "Ordem nos deu segmentos e triângulos, mas não compara distâncias. Axiom desperta a Congruência — e o Compasso (Círculo) nasce no plano.",
			"wall_unlock": "Axiom: conceder Congruência →",
			"objects": [
				{"id": "A", "type": "point", "x": -2.0, "y": -0.9, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 0.0, "y": 1.3, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": 2.0, "y": -0.9, "label": "C", "given": true},
				{"id": "s1", "type": "segment", "p1": "A", "p2": "B", "given": true, "color": BYRNE_RED},
				{"id": "s2", "type": "segment", "p1": "B", "p2": "C", "given": true, "color": BYRNE_YELLOW},
			],
		},
		{
			"id": "3.1",
			"era": "congruence",
			"short": "III.1",
			"title": "Triângulo Equilátero (I.1)",
			"speaker": "axiom",
			"line": "O Compasso acordou. Construa um triângulo com três lados iguais.",
			"hint": "Círculo(A→B) e Círculo(B→A). Marque C e feche com Segmentos AC e BC.",
			"rigor_present": true,
			"rigor_challenge": "Vou puxar A e B. Se quebrar, não é equilátero.",
			"rigor_defeat": "…os três lados obedecem ao mesmo raio. Aceito.",
			"axioms": ["incidence", "order", "congruence"],
			"macros": [],
			"default_tool": "circle",
			"objects": [
				{"id": "A", "type": "point", "x": -1.4, "y": -0.7, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.4, "y": -0.7, "label": "B", "given": true},
				{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
			],
			"success": "Proposição I.1 reconhecida por Rigor.",
		},
		{
			"id": "3.2",
			"era": "congruence",
			"short": "III.2",
			"title": "O Ponto Médio (I.10)",
			"speaker": "rigor",
			"line": "Você diz que todo segmento tem um meio. Prove que ele existe.",
			"hint": "Círculo(A→B) e Círculo(B→A), depois ligue as duas interseções com Reta.",
			"rigor_present": true,
			"rigor_challenge": "Chute 'no olho' não vale. Vou testar em todo o plano!",
			"rigor_defeat": "A mediatriz sempre corta no meio exato. Eu me curvo.",
			"axioms": ["incidence", "order", "congruence"],
			"macros": [],
			"unlocks_macro": "bisector",
			"default_tool": "circle",
			"objects": [
				{"id": "A", "type": "point", "x": -1.6, "y": -0.2, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.6, "y": 0.4, "label": "B", "given": true},
				{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
			],
			"success": "Rigor reconheceu o Ponto Médio — ferramenta Mediatriz (⊥) desbloqueada!",
		},
		{
			"id": "m3",
			"era": "congruence",
			"short": "Muro III",
			"is_wall": true,
			"speaker": "rigor",
			"line": "Você já tem quase tudo… mas qual destas é a única paralela?",
			"hint": "Desafie Rigor para encarar o 5º Postulado.",
			"rigor_present": true,
			"title": "Muro III — A única paralela?",
			"axioms": ["incidence", "order", "congruence"],
			"macros": ["bisector"],
			"default_tool": "move",
			"wall_badge": "RIGOR · GEOMETRIA NEUTRA",
			"wall_title": "Sem o 5º Postulado, há mais de uma!",
			"wall_body": "Por 2000 anos tentaram vencer Rigor sem este axioma. Ele é independente — Axiom agora o decreta para fechar o mundo euclidiano.",
			"wall_unlock": "Axiom: decretar Paralelas →",
			"objects": [
				{"id": "A", "type": "point", "x": -2.5, "y": -1.1, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 2.5, "y": -1.1, "label": "B", "given": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "B", "given": true},
				{"id": "P", "type": "point", "x": 0.0, "y": 1.2, "label": "P", "given": true},
				{"id": "Q1", "type": "point", "x": 2.4, "y": 1.65, "label": "Q₁", "given": true},
				{"id": "Q2", "type": "point", "x": 2.4, "y": 0.75, "label": "Q₂", "given": true},
				{"id": "alt1", "type": "line", "p1": "P", "p2": "Q1", "given": true, "color": BYRNE_YELLOW},
				{"id": "alt2", "type": "line", "p1": "P", "p2": "Q2", "given": true, "color": BYRNE_RED},
			],
		},
		{
			"id": "4.1",
			"era": "parallels",
			"short": "IV.1",
			"title": "Reta Paralela (I.31)",
			"speaker": "axiom",
			"line": "Agora existe uma só paralela. Trace-a sobre P.",
			"hint": "Paralela (∥) → clique na reta r, depois em P.",
			"rigor_present": true,
			"rigor_challenge": "Veremos se ela jamais toca r.",
			"rigor_defeat": "Paralela eterna. Nada posso objetar.",
			"axioms": ["incidence", "order", "congruence", "parallels"],
			"macros": ["bisector"],
			"default_tool": "parallel",
			"objects": [
				{"id": "A", "type": "point", "x": -2.3, "y": -1.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 2.3, "y": -0.5, "label": "B", "given": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "B", "given": true},
				{"id": "P", "type": "point", "x": -0.4, "y": 1.4, "label": "P", "given": true},
			],
			"success": "A única paralela nasceu.",
		},
		{
			"id": "4.2",
			"era": "parallels",
			"short": "IV.2",
			"title": "O Quadrado (I.46)",
			"speaker": "rigor",
			"line": "Minha última prova: erga um quadrado sobre AB que não desmorone.",
			"hint": "Círculo(A→B) + Reta(AB) acham A'. Mediatriz(A',B) dá a ⊥ em A. Cruze com Círculo(A→B) para D e feche com Paralelas.",
			"rigor_present": true,
			"rigor_challenge": "Vou girar e esticar AB com toda a minha força.",
			"rigor_defeat": "Perfeito… Axiom criou a forma, e você a provou.",
			"axioms": ["incidence", "order", "congruence", "parallels"],
			"macros": ["bisector"],
			"default_tool": "circle",
			"objects": [
				{"id": "A", "type": "point", "x": -1.1, "y": -1.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.1, "y": -1.0, "label": "B", "given": true},
				{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
			],
			"success": "Você venceu Rigor e completou as 4 Eras!",
		},
	]


static func check_stage(stage_id: String, objects: Array, state: Dictionary) -> bool:
	var pts: Dictionary = state["points"]
	var by_id: Dictionary = state["by_id"]

	match stage_id:
		"1.1":
			if not pts.has("A") or not pts.has("B"):
				return false
			var a: Vector2 = pts["A"]["pos"]
			var b: Vector2 = pts["B"]["pos"]
			for o in objects:
				if o.get("type", "") == "line" and not o.get("given", false):
					var g := GeoEngine.resolve_geom(o, pts, by_id)
					if not g.is_empty() and GeoEngine.point_line_dist(a, g) < 0.08 and GeoEngine.point_line_dist(b, g) < 0.08:
						return true
			return false
		"1.2":
			var l_ac := GeoEngine.line_from_points(pts["A"]["pos"], pts["C"]["pos"])
			var l_bd := GeoEngine.line_from_points(pts["B"]["pos"], pts["D"]["pos"])
			var inters := GeoEngine.intersect_line_line(l_ac, l_bd)
			if inters.is_empty():
				return false
			var target: Vector2 = inters[0]
			for pid in pts:
				if pid in ["A", "B", "C", "D"]:
					continue
				if pts[pid]["pos"].distance_to(target) < 0.08:
					return true
			return false
		"2.1":
			var lr := GeoEngine.resolve_geom(by_id["r"], pts, by_id)
			var sac := GeoEngine.resolve_geom(by_id["sCA"], pts, by_id)
			var sbc := GeoEngine.resolve_geom(by_id["sBC"], pts, by_id)
			var cands: Array[Vector2] = []
			for p in GeoEngine.intersect_line_line(lr, sac):
				if GeoEngine.on_segment(p, pts["A"]["pos"], pts["C"]["pos"], 0.05):
					cands.append(p)
			for p in GeoEngine.intersect_line_line(lr, sbc):
				if GeoEngine.on_segment(p, pts["B"]["pos"], pts["C"]["pos"], 0.05):
					cands.append(p)
			for pid in pts:
				if pid in ["A", "B", "C", "P", "Q"]:
					continue
				for c in cands:
					if pts[pid]["pos"].distance_to(c) < 0.08:
						return true
			return false
		"3.1":
			var a: Vector2 = pts["A"]["pos"]
			var b: Vector2 = pts["B"]["pos"]
			var dab := a.distance_to(b)
			for pid in pts:
				if pid == "A" or pid == "B":
					continue
				var c: Vector2 = pts[pid]["pos"]
				if absf(a.distance_to(c) - dab) < 0.06 and absf(b.distance_to(c) - dab) < 0.06:
					var has_ac := false
					var has_bc := false
					for o in objects:
						var t: String = o.get("type", "")
						if t == "segment" or t == "line":
							var p1: String = o["p1"]
							var p2: String = o["p2"]
							if (p1 == "A" and p2 == pid) or (p1 == pid and p2 == "A"):
								has_ac = true
							if (p1 == "B" and p2 == pid) or (p1 == pid and p2 == "B"):
								has_bc = true
					if has_ac and has_bc:
						return true
			return false
		"3.2":
			var a: Vector2 = pts["A"]["pos"]
			var b: Vector2 = pts["B"]["pos"]
			var mid := (a + b) * 0.5
			var lab := GeoEngine.line_from_points(a, b)
			if lab.is_empty():
				return false
			var dir_ab: Vector2 = lab["dir"]
			for o in objects:
				if o.get("given", false):
					continue
				var t: String = o.get("type", "")
				if t in ["line", "segment", "perp_bisector"]:
					var g := GeoEngine.resolve_geom(o, pts, by_id)
					if not g.is_empty():
						var d: Vector2 = g["dir"]
						if absf(d.dot(dir_ab)) < 0.04 and GeoEngine.point_line_dist(mid, g) < 0.05:
							return true
			return false
		"4.1":
			var lr := GeoEngine.resolve_geom(by_id["r"], pts, by_id)
			var p: Vector2 = pts["P"]["pos"]
			if lr.is_empty():
				return false
			var dir_r: Vector2 = lr["dir"]
			for o in objects:
				if o.get("given", false):
					continue
				var t: String = o.get("type", "")
				if t in ["line", "segment", "parallel", "perp_bisector"]:
					var g := GeoEngine.resolve_geom(o, pts, by_id)
					if not g.is_empty():
						var d: Vector2 = g["dir"]
						if absf(d.cross(dir_r)) < 0.04 and GeoEngine.point_line_dist(p, g) < 0.06:
							return true
			return false
		"4.2":
			var a: Vector2 = pts["A"]["pos"]
			var b: Vector2 = pts["B"]["pos"]
			var d := b - a
			var sols := [
				[b + Vector2(-d.y, d.x), a + Vector2(-d.y, d.x)],
				[b + Vector2(d.y, -d.x), a + Vector2(d.y, -d.x)],
			]
			for s in sols:
				var found_c := false
				var found_d := false
				for pid in pts:
					var pos: Vector2 = pts[pid]["pos"]
					if pos.distance_to(s[0]) < 0.09:
						found_c = true
					if pos.distance_to(s[1]) < 0.09:
						found_d = true
				if found_c and found_d:
					return true
			return false
	return false
