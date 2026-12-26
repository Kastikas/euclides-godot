class_name GeoStages
extends RefCounted
## Fases focadas exclusivamente na Era I (Incidência) para validar o game feel:
## Construção livre → interrupção surpresa de Rigor → Modo Demonstração sem assistência.

const BYRNE_RED := Color("#d6362b")
const BYRNE_BLUE := Color("#1d5ea8")
const BYRNE_YELLOW := Color("#e0a81e")


static func get_stages() -> Array[Dictionary]:
	return [
		{
			"id": "1.1",
			"short": "I.1",
			"title": "Uma reta",
			"speaker": "axiom",
			"line": "Dois pontos bastam. Trace a reta que os une.",
			"objects": [
				{"id": "A", "type": "point", "x": -1.9, "y": -0.35, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.9, "y": 0.55, "label": "B", "given": true},
			],
			"success": "A primeira lei despertou: por dois pontos passa uma única reta.",
		},
		{
			"id": "1.2",
			"short": "I.2",
			"title": "O encontro",
			"speaker": "axiom",
			"line": "Ligue A a C, e B a D. Depois marque onde se cruzam.",
			"rigor_interrupt": "Esse ponto não existe só porque você desenhou. Prove.",
			"rigor_defeat": "…Justo. Você fechou a brecha. O encontro existe.",
			"objects": [
				{"id": "A", "type": "point", "x": -2.2, "y": 1.15, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": -2.0, "y": -1.15, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": 2.2, "y": -1.05, "label": "C", "given": true},
				{"id": "D", "type": "point", "x": 2.0, "y": 1.25, "label": "D", "given": true},
			],
		},
		{
			"id": "m1",
			"short": "Muro I",
			"is_wall": true,
			"speaker": "rigor",
			"line": "Três pontos numa reta. Qual deles está entre os outros dois?",
			"end_line": "Aqui terminam as leis da Incidência. O resto exige a Ordem.",
			"objects": [
				{"id": "A", "type": "point", "x": -2.4, "y": 0.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 0.2, "y": 0.0, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": 2.4, "y": 0.0, "label": "C", "given": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "C", "given": true},
			],
		},
	]
