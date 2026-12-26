class_name GeoStages
extends RefCounted
## Fases da Era I — Incidência (baseado em Manfio Cap. 1 e Hilbert Grupo I).
## Zero vazamento de Ordem, semiplanos, segmentos ou Congruência.

const BYRNE_RED := Color("#d6362b")
const BYRNE_BLUE := Color("#1d5ea8")
const BYRNE_YELLOW := Color("#e0a81e")


static func get_stages() -> Array[Dictionary]:
	return [
		{
			"id": "1.1",
			"short": "1.1",
			"title": "Axioma 1 — Existência e unicidade da reta",
			"speaker": "axiom",
			"line": "Dois pontos distintos, A e B. Trace a única reta que os contém.",
			"success": "Axioma 1 registrado no Códice.",
			"objects": [
				{"id": "A", "type": "point", "x": -1.9, "y": -0.35, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.9, "y": 0.55, "label": "B", "given": true},
			],
		},
		{
			"id": "1.2",
			"short": "1.2",
			"title": "Definição 1.1.1a — Ponto de interseção",
			"speaker": "axiom",
			"line": "P já está em r e em s. Toque no ponto comum para nomeá-lo.",
			"success": "Interseção é só nome: definições não criam pontos novos.",
			"objects": [
				{"id": "A", "type": "point", "x": -2.2, "y": -1.1, "label": "", "given": true},
				{"id": "B", "type": "point", "x": 2.2, "y": 1.1, "label": "", "given": true},
				{"id": "C", "type": "point", "x": -2.0, "y": 1.1, "label": "", "given": true},
				{"id": "D", "type": "point", "x": 2.0, "y": -1.1, "label": "", "given": true},
				{"id": "P", "type": "point", "x": 0.0, "y": 0.0, "label": "P", "given": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "B", "given": true},
				{"id": "s", "type": "line", "p1": "C", "p2": "D", "given": true},
			],
		},
		{
			"id": "1.3",
			"short": "1.3",
			"title": "Axioma 2 — Mínimo na reta e no plano",
			"speaker": "axiom",
			"line": "Dê à reta um segundo ponto distinto — e desperte um ponto fora dela.",
			"success": "Axioma 2 registrado: agora existe um plano.",
			"objects": [
				{"id": "A", "type": "point", "x": -1.4, "y": 0.0, "label": "A", "given": true},
				{"id": "h1", "type": "point", "x": 2.4, "y": 0.0, "label": "", "given": true, "hidden": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "h1", "given": true},
			],
		},
		{
			"id": "1.4",
			"short": "1.4",
			"title": "Proposição 1.1.2 — Interseção de duas retas",
			"speaker": "rigor",
			"line": "Duas retas compartilham P. E se houver outro ponto Q em comum?",
			"rigor_defeat": "…Certo. Se têm 2 pontos, são a mesma reta. Agora sim: concorrentes.",
			"objects": [
				{"id": "A", "type": "point", "x": -2.3, "y": -0.9, "label": "", "given": true},
				{"id": "B", "type": "point", "x": 2.3, "y": 0.9, "label": "", "given": true},
				{"id": "C", "type": "point", "x": -2.2, "y": 0.9, "label": "", "given": true},
				{"id": "D", "type": "point", "x": 2.2, "y": -0.9, "label": "", "given": true},
				{"id": "P", "type": "point", "x": 0.0, "y": 0.0, "label": "P", "given": true},
				{"id": "r", "type": "line", "p1": "A", "p2": "B", "given": true},
				{"id": "s", "type": "line", "p1": "C", "p2": "D", "given": true},
			],
		},
		{
			"id": "1.5",
			"short": "1.5",
			"title": "Colineares e 3 retas distintas",
			"speaker": "axiom",
			"line": "Três pontos não-colineares. Trace AB, BC e CA.",
			"rigor_interrupt": "Como sabe que essas três retas são distintas?",
			"rigor_defeat": "Fechado. Três pontos não-colineares determinam 3 retas distintas.",
			"objects": [
				{"id": "A", "type": "point", "x": -1.8, "y": -1.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.8, "y": -0.9, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": -0.1, "y": 1.5, "label": "C", "given": true},
			],
		},
		{
			"id": "1.6",
			"short": "Muro I",
			"is_wall": true,
			"speaker": "rigor",
			"line": "3 pontos e 3 retas já satisfazem toda a Era I. Quem está 'no meio'?",
			"end_line": "Fim da Era I. Para ir além, precisaremos do axioma da Ordem.",
			"objects": [
				{"id": "A", "type": "point", "x": -1.8, "y": -1.0, "label": "A", "given": true},
				{"id": "B", "type": "point", "x": 1.8, "y": -0.9, "label": "B", "given": true},
				{"id": "C", "type": "point", "x": -0.1, "y": 1.5, "label": "C", "given": true},
				{"id": "r1", "type": "line", "p1": "A", "p2": "B", "given": true},
				{"id": "r2", "type": "line", "p1": "B", "p2": "C", "given": true},
				{"id": "r3", "type": "line", "p1": "C", "p2": "A", "given": true},
			],
		},
	]
