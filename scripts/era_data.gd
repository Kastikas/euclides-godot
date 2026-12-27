class_name EraData
extends RefCounted
## Configuração das 5 Eras Axiomáticas + Sandbox Livre.
## Cada Era libera estritamente as ferramentas que já existem naquele nível!

const ORDER := ["I", "II", "III", "IV", "V"]

const ERAS := {
	"I": {
		"name": "Incidência",
		"color": Color("#d6362b"),
		"keys": ["1.1", "1.2", "1.3", "1.4", "1.5"],
		"wall": "1.6",
		"wall_msg": "3 pontos e 3 retas já satisfazem toda a Era I. Quem está no meio?",
		"tools": [
			{"id": "point", "label": "Ponto", "icon": "point"},
			{"id": "line", "label": "Reta", "icon": "line"},
		],
		"default_tool": "line",
		"init_objects": [
			{"id": "A", "type": "point", "x": -1.4, "y": -0.25, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.4, "y": 0.35, "label": "B", "given": true},
		],
		"welcome": "Explore o plano. Toque em Axiom se quiser uma pista.",
		"hints": {
			"1.1": "Duas estrelas solitárias… experimente uni-las com uma Reta.",
			"1.3": "Uma reta precisa de ≥2 pontos — e o plano, de um ponto fora dela.",
			"1.2": "Com duas retas cruzando, toque no ponto já comum entre elas.",
			"1.4": "Rigor duvida das retas que se cruzam… toque em outro encontro.",
			"1.5": "Três pontos não-colineares… trace as três retas entre eles.",
		},
	},
	"II": {
		"name": "Ordem",
		"color": Color("#e0a81e"),
		"keys": ["2.1", "2.2", "2.3", "2.4", "2.5", "2.6"],
		"wall": "2.7",
		"wall_msg": "Segmentos, semirretas e semiplanos existem… mas tudo ainda é borracha. Falta medida!",
		"tools": [
			{"id": "point", "label": "Ponto", "icon": "point"},
			{"id": "line", "label": "Reta", "icon": "line"},
			{"id": "segment", "label": "Segmento", "icon": "segment"},
			{"id": "ray", "label": "Semirreta", "icon": "ray"},
		],
		"default_tool": "segment",
		"init_objects": [
			{"id": "A", "type": "point", "x": -1.9, "y": -1.1, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.9, "y": -1.0, "label": "B", "given": true},
			{"id": "C", "type": "point", "x": 0.0, "y": 1.5, "label": "C", "given": true},
		],
		"welcome": "Axioma da Ordem desperto: agora existe 'estar entre'.",
		"hints": {
			"2.1": "Coloque um ponto exatamente sobre o segmento entre A e B.",
			"2.2": "Use a ferramenta Segmento para ligar dois pontos.",
			"2.3": "Use a ferramenta Semirreta para criar uma direção com origem.",
			"2.4": "Marque mais um ponto entre A e B (infinitos pontos!).",
			"2.5": "Trace uma reta que corte um lado do triângulo ABC.",
			"2.6": "Rigor quer a prova do Teorema de Pasch por semiplanos!",
		},
	},
	"III": {
		"name": "Congruência",
		"color": Color("#1d5ea8"),
		"keys": ["3.1", "3.2", "3.3", "3.4", "3.5", "3.6"],
		"wall": "3.7",
		"wall_msg": "Você domina a Geometria Neutra… mas sem o 5º Postulado, paralelas não são únicas!",
		"tools": [
			{"id": "point", "label": "Ponto", "icon": "point"},
			{"id": "line", "label": "Reta", "icon": "line"},
			{"id": "segment", "label": "Segmento", "icon": "segment"},
			{"id": "circle", "label": "Círculo", "icon": "circle"},
			{"id": "perp_bisector", "label": "Mediatriz", "icon": "perp_bisector"},
		],
		"default_tool": "circle",
		"init_objects": [
			{"id": "A", "type": "point", "x": -1.3, "y": -0.6, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.3, "y": -0.6, "label": "B", "given": true},
			{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
		],
		"welcome": "O Compasso acordou. Igualdade agora é lei.",
		"hints": {
			"3.1": "Use Círculo: centro em A até B.",
			"3.2": "Trace também Círculo(B→A) para despertar o Triângulo Equilátero!",
			"3.3": "Toque na Mediatriz (ou prove o Ponto Médio contra Rigor!).",
			"3.4": "Trace mais um círculo a partir de um vértice para a Bissetriz.",
			"3.5": "Trace uma reta perpendicular pelo cruzamento.",
			"3.6": "Feche um triângulo e estenda um lado para despertar o Ângulo Externo.",
		},
	},
	"IV": {
		"name": "Paralelas",
		"color": Color("#2a7b4f"),
		"keys": ["4.1", "4.2", "4.3", "4.4"],
		"wall": "4.5",
		"wall_msg": "O plano euclidiano parece completo… mas quem garante que círculos não têm buracos invisíveis?",
		"tools": [
			{"id": "point", "label": "Ponto", "icon": "point"},
			{"id": "line", "label": "Reta", "icon": "line"},
			{"id": "segment", "label": "Segmento", "icon": "segment"},
			{"id": "circle", "label": "Círculo", "icon": "circle"},
			{"id": "perp_bisector", "label": "Mediatriz", "icon": "perp_bisector"},
			{"id": "parallel", "label": "Paralela", "icon": "parallel"},
		],
		"default_tool": "parallel",
		"init_objects": [
			{"id": "A", "type": "point", "x": -1.8, "y": -0.9, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.8, "y": -0.9, "label": "B", "given": true},
			{"id": "C", "type": "point", "x": -0.3, "y": 1.2, "label": "C", "given": true},
			{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
			{"id": "sBC", "type": "segment", "p1": "B", "p2": "C", "given": true},
			{"id": "sCA", "type": "segment", "p1": "C", "p2": "A", "given": true},
		],
		"welcome": "5º Postulado decretado: a única paralela existe.",
		"hints": {
			"4.1": "Use Paralela: toque na reta/segmento AB e depois no ponto C.",
			"4.2": "Rigor quer a prova de que a soma dos ângulos é 180°!",
			"4.3": "Erga uma Mediatriz ou nova Paralela para descobrir o Quadrado (I.46).",
			"4.4": "Feche um novo segmento/círculo para invocar Pitágoras (I.47)!",
		},
	},
	"V": {
		"name": "Continuidade",
		"color": Color("#8b5cf6"),
		"keys": ["5.1", "5.2", "5.3", "5.4"],
		"wall": "5.5",
		"wall_msg": "Você reconstruiu toda a Geometria Euclidiana Plana. O Códice está completo!",
		"tools": [
			{"id": "point", "label": "Ponto", "icon": "point"},
			{"id": "line", "label": "Reta", "icon": "line"},
			{"id": "segment", "label": "Segmento", "icon": "segment"},
			{"id": "ray", "label": "Semirreta", "icon": "ray"},
			{"id": "circle", "label": "Círculo", "icon": "circle"},
			{"id": "perp_bisector", "label": "Mediatriz", "icon": "perp_bisector"},
			{"id": "parallel", "label": "Paralela", "icon": "parallel"},
		],
		"default_tool": "circle",
		"init_objects": [
			{"id": "A", "type": "point", "x": -1.7, "y": 0.0, "label": "A", "given": true},
			{"id": "B", "type": "point", "x": 1.7, "y": 0.0, "label": "B", "given": true},
			{"id": "O", "type": "point", "x": 0.0, "y": 0.0, "label": "O", "given": true},
			{"id": "sAB", "type": "segment", "p1": "A", "p2": "B", "given": true},
		],
		"welcome": "A reta agora é contínua como ℝ. Feche o edifício.",
		"hints": {
			"5.1": "Marque novos pontos ao longo da reta (passos finitos de Arquimedes).",
			"5.2": "Trace dois círculos que se cruzam para provar o Princípio da Interseção.",
			"5.3": "Trace uma Paralela para despertar o Teorema de Tales.",
			"5.4": "Ligue um ponto do círculo a A e B para o ângulo inscrito de 90°!",
		},
	},
}

const SANDBOX_TOOLS := [
	{"id": "move", "label": "Mover", "icon": "move"},
	{"id": "point", "label": "Ponto", "icon": "point"},
	{"id": "line", "label": "Reta", "icon": "line"},
	{"id": "segment", "label": "Segmento", "icon": "segment"},
	{"id": "ray", "label": "Semirreta", "icon": "ray"},
	{"id": "circle", "label": "Círculo", "icon": "circle"},
	{"id": "perp_bisector", "label": "Mediatriz", "icon": "perp_bisector"},
	{"id": "parallel", "label": "Paralela", "icon": "parallel"},
]
