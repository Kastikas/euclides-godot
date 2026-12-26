class_name CodexData
extends RefCounted
## Catálogo (Códice) de Primitivas, Axiomas, Definições, Proposições e Créditos da Era I.
## Baseado diretamente em Manfio (ICMC/USP, Cap. 1) e Hilbert (1899, Grupo I).


static func get_entries() -> Array[Dictionary]:
	return [
		{
			"id": "prim",
			"stage": "1.1",
			"kind": "Primitivas",
			"title": "Ponto, Reta e estar em",
			"statement": "Os termos ponto (A, B, C…), reta (r, s…) e a relação 'estar em' (pertence a) são noções primitivas: não se definem por outros termos.",
			"proof": "",
			"deps": "—",
		},
		{
			"id": "ax1",
			"stage": "1.1",
			"kind": "Axioma 1",
			"title": "Existência e unicidade da reta",
			"statement": "Dados quaisquer dois pontos distintos, A e B, existe uma única reta que os contém.",
			"proof": "Axioma (aceito sem demonstração). Notação: AB designa a única reta determinada por A e B. (Hilbert I,1–I,2)",
			"deps": "Primitivas",
		},
		{
			"id": "def111a",
			"stage": "1.2",
			"kind": "Definição 1.1.1a",
			"title": "Ponto de interseção",
			"statement": "Se um ponto P já existente é comum a duas retas r e s, dizemos que P é um ponto de interseção dessas retas.",
			"proof": "Apenas uma definição: nomeia uma relação entre objetos já existentes. NÃO garante que duas retas quaisquer se cruzem nem cria um terceiro ponto.",
			"deps": "Primitivas",
		},
		{
			"id": "ax2",
			"stage": "1.3",
			"kind": "Axioma 2",
			"title": "Existência mínima na reta e no plano",
			"statement": "Em cada reta existem ao menos dois pontos distintos e existem três pontos distintos que não pertencem a uma mesma reta.",
			"proof": "Axioma (aceito sem demonstração). Garante que a reta não é vazia nem unitária, e que existe um plano além de uma única reta. (Hilbert I,7)",
			"deps": "Primitivas, Axioma 1",
		},
		{
			"id": "prop112",
			"stage": "1.4",
			"kind": "Proposição 1.1.2",
			"title": "Interseção de duas retas",
			"statement": "Dadas duas retas r e s, ou não têm ponto em comum, ou têm exatamente um ponto em comum, ou são a mesma reta (r = s). Em particular, duas retas distintas ou não se interceptam ou se interceptam em um único ponto.",
			"proof": "1. Suponha que r e s tenham pelo menos dois pontos distintos em comum, P e Q (P ≠ Q).\n2. Pelo Axioma 1, existe uma única reta que contém P e Q.\n3. Como r contém P e Q, e s contém P e Q, conclui-se que r = s (são a mesma reta).\n4. Portanto, se r ≠ s, a interseção tem no máximo um ponto: ou é vazia (0 pontos) ou é um único ponto (1 ponto). ∎",
			"deps": "Axioma 1, Def. 1.1.1a",
		},
		{
			"id": "def111b",
			"stage": "1.4",
			"kind": "Definição 1.1.1b",
			"title": "Retas concorrentes",
			"statement": "Duas retas que se interceptam num único ponto são chamadas de retas concorrentes.",
			"proof": "Agora que a Proposição 1.1.2 garante que retas distintas têm no máximo um ponto comum, o termo 'único ponto' é logicamente bem posto.",
			"deps": "Def. 1.1.1a, Prop. 1.1.2",
		},
		{
			"id": "def113",
			"stage": "1.5",
			"kind": "Definição 1.1.3",
			"title": "Colineares e não-colineares",
			"statement": "Pontos pertencentes a uma mesma reta são chamados colineares; caso contrário, são chamados não-colineares.",
			"proof": "Definição: classifica conjuntos de pontos já existentes.",
			"deps": "Primitivas",
		},
		{
			"id": "ex122a",
			"stage": "1.5",
			"kind": "Proposição (Ex. 1.2.2)",
			"title": "Três pontos não-colineares → 3 retas",
			"statement": "Três pontos distintos e não-colineares A, B e C determinam exatamente três retas distintas: AB, BC e CA.",
			"proof": "1. Pelo Axioma 1, cada par distinto determina uma única reta: AB, BC e CA.\n2. Suponha, por absurdo, que AB = BC.\n3. Então C ∈ BC = AB, logo A, B e C pertencem todos à reta AB (colineares) — contradição com a hipótese.\n4. Analogamente, AB ≠ CA e BC ≠ CA. Portanto são 3 retas distintas. ∎",
			"deps": "Axioma 1, Def. 1.1.3",
		},
		{
			"id": "wall1",
			"stage": "1.6",
			"kind": "Nota · Muro I",
			"title": "O limite da Incidência",
			"statement": "Um universo com apenas 3 pontos não-colineares e 3 retas já satisfaz todos os axiomas da Era I (Axiomas 1 e 2).",
			"proof": "Sem novos axiomas, não existe relação 'estar entre', nem segmentos, nem semiplanos, nem interior de triângulo. Esse é o motivo lógico de precisarmos da Era II — Ordem.",
			"deps": "Axiomas 1–2",
		},
	]


static func get_credits_text() -> String:
	return (
		"FONTES & CRÉDITOS (não distribuídos no jogo)\n\n"
		+ "• Fernando Manfio — Fundamentos da Geometria (ICMC/USP)\n"
		+ "  Ordem dos axiomas (Pogorelov / Barbosa) e demonstrações da Era I.\n\n"
		+ "• David Hilbert (1899) — The Foundations of Geometry\n"
		+ "  Trad. E. J. Townsend (Domínio Público, Gutenberg #17384).\n\n"
		+ "• Daniel Callahan (2022) — Euclid's 'Elements' Redux\n"
		+ "  Creative Commons CC BY-SA 4.0 (Livros I–X).\n\n"
		+ "• Euclides — Os Elementos (trad. Irineu Bicudo, Unesp).\n\n"
		+ "• OBMEP — Apostila 8: Construções Geométricas.\n\n"
		+ "• Oliver Byrne (1847) — Inspiração de cores (Domínio Público)."
	)
