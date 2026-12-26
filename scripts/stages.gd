class_name GeoStages
extends RefCounted
## Definição das Eras Axiomáticas (Incidência → Ordem → Congruência → Paralelas)
## e dos "Muros" que motivam cada novo axioma.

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
			"short": "1.1 Reta",
			"title": "Dois pontos, uma reta",
			"desc": "Trace a única reta que passa por A e B.",
			"hint": "Escolha Reta, clique em A e depois em B.",
			"axioms": ["incidence"],
			"macros": [],
			"default_tool": "line",
			"objects": [
				{"id": "A", "type": "point", "x": -1.9, "y": -0.35, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.9, "y": 0.55, "label": "B", "given": true},
			],
			"success": "Dois pontos distintos determinam uma única reta.",
		},
		{
			"id": "1.2",
			"era": "incidence",
			"short": "1.2 Encontro",
			"title": "O encontro de duas retas",
			"desc": "Trace as retas AC e BD. Depois marque o ponto de interseção entre elas.",
			"hint": "Use Reta em A→C e B→D, depois use Ponto exatamente onde se cruzam.",
			"axioms": ["incidence"],
			"macros": [],
			"default_tool": "line",
			"objects": [
				{"id": "A", "type": "point", "x": -2.2, "y": 1.2, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": -2.0, "y": -1.2, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": 2.2, "y": -1.1, "label": "C", "given": true},
				{"id": "D", "type": "point", "x": 2.0, "y": 1.3, "label": "D", "given": true},
			],
			"success": "Duas retas concorrentes encontram-se em um único ponto.",
		},
		{
			"id": "m1",
			"era": "incidence",
			"short": "Muro I",
			"is_wall": true,
			"title": "Muro I — Quem está no meio?",
			"desc": "Três pontos na mesma reta. Sem o axioma de Ordem, você não consegue definir quem está 'entre' os outros dois.",
			"hint": "Clique em Testar (Drag Test) para revelar o limite da Era I.",
			"axioms": ["incidence"],
			"macros": [],
			"default_tool": "move",
			"wall_badge": "LIMITE DA ERA I",
			"wall_title": "Sem Ordem, não existe 'no meio'!",
			"wall_body": "Com apenas Incidência, a reta só sabe quais pontos pertencem a ela — não há começo, fim nem lado. Ao desbloquear a Ordem, nasce a relação A − B − C.",
			"wall_unlock": "Desbloquear Era II: Ordem →",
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
			"short": "2.1 Pasch",
			"title": "Teorema de Pasch",
			"desc": "A reta azul corta o lado AB do triângulo ABC. Marque onde ela é obrigada a cortar outro lado.",
			"hint": "Use Ponto e clique exatamente no cruzamento da reta azul com AC ou BC.",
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
			"success": "Teorema de Pasch confirmado!",
		},
		{
			"id": "m2",
			"era": "order",
			"short": "Muro II",
			"is_wall": true,
			"title": "Muro II — Dois lados iguais",
			"desc": "Arraste A, B ou C: sem Congruência, o plano é de borracha e não guarda comprimento.",
			"hint": "Clique em Testar (Drag Test) para desbloquear o Compasso.",
			"axioms": ["incidence", "order"],
			"macros": [],
			"default_tool": "move",
			"wall_badge": "LIMITE DA ERA II",
			"wall_title": "Tudo é borracha sem Congruência!",
			"wall_body": "Ordem nos deu segmentos e triângulos, mas não permite comparar comprimentos nem ângulos. Desbloquear Congruência traz o Compasso (Círculo)!",
			"wall_unlock": "Desbloquear Era III: Congruência →",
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
			"short": "3.1 Eq. I.1",
			"title": "Triângulo Equilátero (I.1)",
			"desc": "Construa um triângulo equilátero sobre AB que resista ao Drag Test.",
			"hint": "Trace Círculo(A→B) e Círculo(B→A). Marque a interseção C e ligue AC e BC com Segmento.",
			"axioms": ["incidence", "order", "congruence"],
			"macros": [],
			"default_tool": "circle",
			"objects": [
				{"id": "A", "type": "point", "x": -1.4, "y": -0.7, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.4, "y": -0.7, "label": "B", "given": true},
				{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
			],
			"success": "Proposição I.1 conquistada! Os 3 lados permanecem iguais.",
		},
		{
			"id": "3.2",
			"era": "congruence",
			"short": "3.2 Mediatriz",
			"title": "Mediatriz e Ponto Médio (I.10)",
			"desc": "Construa a perpendicular que corta AB ao meio. Ao vencer, desbloqueia a ferramenta Mediatriz (⊥).",
			"hint": "Trace Círculo(A→B) e Círculo(B→A) e ligue as duas interseções com uma Reta.",
			"axioms": ["incidence", "order", "congruence"],
			"macros": [],
			"unlocks_macro": "bisector",
			"default_tool": "circle",
			"objects": [
				{"id": "A", "type": "point", "x": -1.6, "y": -0.2, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.6, "y": 0.4, "label": "B", "given": true},
				{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
			],
			"success": "Ferramenta permanente Mediatriz (⊥) desbloqueada!",
		},
		{
			"id": "m3",
			"era": "congruence",
			"short": "Muro III",
			"is_wall": true,
			"title": "Muro III — A única paralela?",
			"desc": "Você está na Geometria Neutra. Sem o 5º Postulado, paralelas podem não ser únicas.",
			"hint": "Clique em Testar (Drag Test) para desbloquear o 5º Postulado.",
			"axioms": ["incidence", "order", "congruence"],
			"macros": ["bisector"],
			"default_tool": "move",
			"wall_badge": "LIMITE DA ERA III (GEOMETRIA NEUTRA)",
			"wall_title": "Sem o 5º Postulado, paralelas não são únicas!",
			"wall_body": "Por 2000 anos tentaram provar este postulado a partir dos anteriores. Ele é independente — e é ele que garante ângulos do triângulo = 180° e quadrados perfeitos.",
			"wall_unlock": "Desbloquear Era IV: Paralelas →",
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
			"short": "4.1 Paralela",
			"title": "Reta Paralela (I.31)",
			"desc": "Com o 5º Postulado ativo, trace a única reta paralela a r passando por P.",
			"hint": "Escolha Paralela (∥), clique sobre a reta r e depois em P.",
			"axioms": ["incidence", "order", "congruence", "parallels"],
			"macros": ["bisector"],
			"default_tool": "parallel",
			"objects": [
				{"id": "A", "type": "point", "x": -2.3, "y": -1.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 2.3, "y": -0.5, "label": "B", "given": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "B", "given": true},
				{"id": "P", "type": "point", "x": -0.4, "y": 1.4, "label": "P", "given": true},
			],
			"success": "A única paralela! O plano euclidiano clássico está completo.",
		},
		{
			"id": "4.2",
			"era": "parallels",
			"short": "4.2 Quadrado",
			"title": "O Quadrado (I.46)",
			"desc": "Chefão da v1: construa os vértices C e D de um quadrado sobre AB que resista ao Drag Test.",
			"hint": "Dica: Círculo(A→B) + Reta(AB) dão A' do outro lado de A. Mediatriz(A', B) passa ⊥ em A! Cruze com Círculo(A→B) para achar D, depois use Paralelas.",
			"axioms": ["incidence", "order", "congruence", "parallels"],
			"macros": ["bisector"],
			"default_tool": "circle",
			"objects": [
				{"id": "A", "type": "point", "x": -1.1, "y": -1.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.1, "y": -1.0, "label": "B", "given": true},
				{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
			],
			"success": "QUADRADO CONSTRUÍDO! Todas as 4 Eras da v1 dominadas!",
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
