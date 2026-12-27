class_name CodexData
extends RefCounted
## Catálogo completo (Códice) de Primitivas, Axiomas, Definições, Proposições, Teoremas
## e Créditos para todas as 5 Eras da Geometria Euclidiana Plana.
## Baseado em Manfio (ICMC/USP), Hilbert (1899), Callahan (CC BY-SA 4.0) e OBMEP.

const ERA_NAMES := {
	"I": "Era I · Incidência",
	"II": "Era II · Ordem",
	"III": "Era III · Congruência",
	"IV": "Era IV · Paralelas",
	"V": "Era V · Continuidade",
}


static func get_entries() -> Array[Dictionary]:
	return [
		# =====================================================================
		# ERA I — INCIDÊNCIA (Manfio Cap. 1 / Hilbert Grupo I)
		# =====================================================================
		{
			"id": "prim", "era": "I", "stage": "1.1",
			"kind": "Primitivas", "title": "Ponto, Reta e estar em",
			"statement": "Os termos ponto (A, B, C…), reta (r, s…) e a relação 'estar em' (pertence a) são noções primitivas: não se definem por outros termos.",
			"proof": "", "deps": "—",
		},
		{
			"id": "ax1", "era": "I", "stage": "1.1",
			"kind": "Axioma 1", "title": "Existência e unicidade da reta",
			"statement": "Dados quaisquer dois pontos distintos, A e B, existe uma única reta que os contém.",
			"proof": "Axioma (aceito sem demonstração). Notação: AB designa a única reta determinada por A e B. (Hilbert I,1–I,2)",
			"deps": "Primitivas",
		},
		{
			"id": "def111a", "era": "I", "stage": "1.2",
			"kind": "Definição 1.1.1a", "title": "Ponto de interseção",
			"statement": "Se um ponto P já existente é comum a duas retas r e s, dizemos que P é um ponto de interseção dessas retas.",
			"proof": "Apenas uma definição: nomeia uma relação entre objetos já existentes. NÃO garante que duas retas quaisquer se cruzem nem cria um terceiro ponto.",
			"deps": "Primitivas",
		},
		{
			"id": "ax2", "era": "I", "stage": "1.3",
			"kind": "Axioma 2", "title": "Mínimo na reta e no plano",
			"statement": "Em cada reta existem ao menos dois pontos distintos e existem três pontos distintos que não pertencem a uma mesma reta.",
			"proof": "Axioma (aceito sem demonstração). Garante que toda reta tem ≥2 pontos e que existe um plano além de uma única reta. (Hilbert I,7)",
			"deps": "Primitivas, Axioma 1",
		},
		{
			"id": "prop112", "era": "I", "stage": "1.4",
			"kind": "Proposição 1.1.2", "title": "Interseção de duas retas",
			"statement": "Dadas duas retas r e s, ou não têm ponto em comum, ou têm exatamente um ponto em comum, ou são a mesma reta (r = s). Em particular, duas retas distintas ou não se interceptam ou se interceptam em um único ponto.",
			"proof": "1. Suponha que r e s tenham pelo menos dois pontos distintos em comum, P e Q (P ≠ Q).\n2. Pelo Axioma 1, existe uma única reta que contém P e Q.\n3. Como r contém P e Q, e s contém P e Q, conclui-se que r = s.\n4. Logo, se r ≠ s, a interseção tem 0 ou 1 ponto. ∎",
			"deps": "Axioma 1, Def. 1.1.1a",
		},
		{
			"id": "def111b", "era": "I", "stage": "1.4",
			"kind": "Definição 1.1.1b", "title": "Retas concorrentes",
			"statement": "Duas retas que se interceptam num único ponto são chamadas de retas concorrentes.",
			"proof": "Bem definida graças à Proposição 1.1.2.",
			"deps": "Def. 1.1.1a, Prop. 1.1.2",
		},
		{
			"id": "def113", "era": "I", "stage": "1.5",
			"kind": "Definição 1.1.3", "title": "Colineares e não-colineares",
			"statement": "Pontos pertencentes a uma mesma reta são chamados colineares; caso contrário, são chamados não-colineares.",
			"proof": "Definição: classifica conjuntos de pontos já existentes.",
			"deps": "Primitivas",
		},
		{
			"id": "ex122a", "era": "I", "stage": "1.5",
			"kind": "Proposição (Ex. 1.2.2)", "title": "Três pontos não-colineares → 3 retas",
			"statement": "Três pontos distintos e não-colineares A, B e C determinam exatamente três retas distintas: AB, BC e CA.",
			"proof": "1. Pelo Axioma 1, cada par distinto determina uma única reta: AB, BC e CA.\n2. Suponha, por absurdo, que AB = BC.\n3. Então C ∈ BC = AB, logo A, B e C são colineares — contradição.\n4. Analogamente, AB ≠ CA e BC ≠ CA. Portanto são 3 retas distintas. ∎",
			"deps": "Axioma 1, Def. 1.1.3",
		},
		{
			"id": "wall1", "era": "I", "stage": "1.6",
			"kind": "Nota · Muro I", "title": "O limite da Incidência",
			"statement": "Apenas 3 pontos não-colineares e 3 retas já satisfazem todos os axiomas da Era I.",
			"proof": "Não há noção de 'estar entre', segmentos, semiplanos nem interior. É aqui que nasce a Era II — Ordem.",
			"deps": "Axiomas 1–2",
		},

		# =====================================================================
		# ERA II — ORDEM (Manfio Cap. 2 / Hilbert Grupo II)
		# =====================================================================
		{
			"id": "ax3_4", "era": "II", "stage": "2.1",
			"kind": "Axiomas 3 e 4", "title": "Estar entre (A − C − B)",
			"statement": "Para quaisquer três pontos distintos colineares, apenas um deles está entre os outros dois. Se C está entre A e B, então A, B e C são distintos, colineares e C está entre B e A.",
			"proof": "Axiomas de Ordem: introduzem a relação primitiva 'estar entre' e permitem ordenar os pontos sobre a reta.",
			"deps": "Era I",
		},
		{
			"id": "def211", "era": "II", "stage": "2.2",
			"kind": "Definição 2.1.1", "title": "Segmento AB",
			"statement": "Dados dois pontos distintos A e B, o conjunto formado por A, B e todos os pontos entre A e B chama-se segmento AB.",
			"proof": "Definição: usa a relação 'estar entre' (Axiomas 3 e 4) para recortar uma porção finita da reta.",
			"deps": "Axiomas 3 e 4",
		},
		{
			"id": "def212", "era": "II", "stage": "2.3",
			"kind": "Definição 2.1.2", "title": "Semirreta S_AB",
			"statement": "A semirreta de origem A contendo B é a união do segmento AB com todos os pontos C tais que B está entre A e C.",
			"proof": "Definição: dá origem e direção a partir de A.",
			"deps": "Def. 2.1.1",
		},
		{
			"id": "ax5", "era": "II", "stage": "2.4",
			"kind": "Axioma 5", "title": "Infinitos pontos na reta",
			"statement": "Dados dois pontos distintos A e B, existem um ponto C entre A e B e um ponto D tal que B está entre A e D.",
			"proof": "Aplicando o Axioma 5 repetidamente, conclui-se que todo segmento e toda semirreta contêm infinitos pontos.",
			"deps": "Axiomas 3 e 4",
		},
		{
			"id": "ax6", "era": "II", "stage": "2.5",
			"kind": "Axioma 6", "title": "Separação do plano (Semiplanos)",
			"statement": "Uma reta r determina exatamente dois semiplanos distintos, cuja interseção é a própria reta r. Se A e B estão em semiplanos opostos de r, o segmento AB intercepta r.",
			"proof": "Axioma fundamental da separação: divide o plano em dois lados opostos em relação à fronteira r.",
			"deps": "Def. 2.1.1",
		},
		{
			"id": "thm215", "era": "II", "stage": "2.6",
			"kind": "Teorema 2.1.5", "title": "Teorema de Pasch",
			"statement": "Se ABC é um triângulo e r é uma reta que intercepta o lado AB em um ponto entre A e B, então r também intercepta pelo menos um dos outros dois lados (AC ou BC).",
			"proof": "1. Se C ∈ r, r intercepta AC e BC.\n2. Se C ∉ r, como r corta o segmento AB, A e B estão em semiplanos opostos de r.\n3. Pelo Axioma 6, C está no mesmo semiplano de A ou no mesmo semiplano de B.\n4. Se C está do lado de A, então C e B estão em lados opostos ⇒ r corta BC. Se C está do lado de B ⇒ r corta AC. ∎",
			"deps": "Axioma 6 (Separação), Def. 2.1.1",
		},
		{
			"id": "wall2", "era": "II", "stage": "2.7",
			"kind": "Nota · Muro II", "title": "O limite da Ordem",
			"statement": "Com Incidência e Ordem temos segmentos, semirretas, semiplanos e triângulos — mas nada guarda medida ou igualdade.",
			"proof": "Sem Congruência, tudo é um 'plano de borracha'. Nasce a Era III — Congruência e Geometria Neutra.",
			"deps": "Axiomas 1–6",
		},

		# =====================================================================
		# ERA III — CONGRUÊNCIA & GEOMETRIA NEUTRA (Manfio Cap. 3–5 / Euclides I)
		# =====================================================================
		{
			"id": "post3", "era": "III", "stage": "3.1",
			"kind": "Postulado III / Def.", "title": "Circunferência (Compasso)",
			"statement": "Dados um centro O e um ponto A ≠ O, a circunferência de centro O e raio OA é o conjunto dos pontos P tais que OP ≡ OA.",
			"proof": "Permite transportar uma mesma distância em todas as direções a partir do centro.",
			"deps": "Era II, Congruência de segmentos",
		},
		{
			"id": "eucl_i1", "era": "III", "stage": "3.2",
			"kind": "Proposição I.1", "title": "Triângulo Equilátero",
			"statement": "Sobre qualquer segmento AB é possível construir um triângulo equilátero ABC (AB ≡ AC ≡ BC).",
			"proof": "1. Trace o círculo c₁(A, raio AB) e o círculo c₂(B, raio BA).\n2. Seja C um ponto de interseção de c₁ e c₂.\n3. Como C ∈ c₁, AC ≡ AB (mesmo raio).\n4. Como C ∈ c₂, BC ≡ AB (mesmo raio).\n5. Por transitividade, AB ≡ AC ≡ BC. Logo △ABC é equilátero. ∎",
			"deps": "Postulado III, Transitividade",
		},
		{
			"id": "eucl_i10", "era": "III", "stage": "3.3",
			"kind": "Proposição I.10", "title": "Ponto Médio e Mediatriz",
			"statement": "Todo segmento AB possui um único ponto médio M (AM ≡ MB), obtido pela reta perpendicular (mediatriz) construída com dois círculos.",
			"proof": "1. Trace c₁(A, AB) e c₂(B, BA), cruzando-se em C e D. Trace CD e marque M = CD ∩ AB.\n2. Por mesmo raio, AC ≡ BC e AD ≡ BD; CD é lado comum.\n3. Pelo caso LLL (Teo. 4.2.7), △ACD ≅ △BCD ⇒ ∠ACM ≡ ∠BCM.\n4. Em △ACM e △BCM: AC ≡ BC, ∠ACM ≡ ∠BCM e CM comum.\n5. Pelo caso LAL (Ax. 14), △ACM ≅ △BCM ⇒ AM ≡ MB. ∎",
			"deps": "Prop. I.1, Caso LLL, Caso LAL",
		},
		{
			"id": "eucl_i9", "era": "III", "stage": "3.4",
			"kind": "Proposição I.9", "title": "Bissetriz de um Ângulo",
			"statement": "Todo ângulo ∠BAC pode ser dividido em dois ângulos congruentes por uma semirreta (bissetriz).",
			"proof": "1. Marque D ∈ S_AB e E ∈ S_AC com AD ≡ AE (mesmo raio a partir de A).\n2. Trace círculos iguais centrados em D e E, cruzando-se em F.\n3. Em △ADF e △AEF: AD ≡ AE, DF ≡ EF e AF comum.\n4. Pelo caso LLL, △ADF ≅ △AEF ⇒ ∠DAF ≡ ∠EAF. ∎",
			"deps": "Caso LLL, Postulado III",
		},
		{
			"id": "thm327", "era": "III", "stage": "3.5",
			"kind": "Teorema 3.2.7 / I.11", "title": "Reta Perpendicular",
			"statement": "Por qualquer ponto de uma reta passa uma única reta perpendicular a ela (formando ângulos retos de 90°).",
			"proof": "Marque dois pontos A e B equidistantes de P sobre a reta r; a mediatriz de AB passa por P e é perpendicular a r (ângulos adjacentes congruentes = retos).",
			"deps": "Prop. I.10 (Mediatriz)",
		},
		{
			"id": "thm511", "era": "III", "stage": "3.6",
			"kind": "Teorema 5.1.1", "title": "Teorema do Ângulo Externo",
			"statement": "Em qualquer triângulo, a medida de um ângulo externo é maior do que a medida de cada um dos ângulos internos não adjacentes.",
			"proof": "Tome o ponto médio M de AC e prolongue BM até D com MD ≡ BM. Pelo caso LAL, △AMB ≅ △CMD, dando ∠MCD ≡ ∠A. Como S_CD divide o ângulo externo ∠ACX, concluímos ∠ACX > ∠A. ∎",
			"deps": "Ponto Médio, Caso LAL",
		},
		{
			"id": "wall3", "era": "III", "stage": "3.7",
			"kind": "Nota · Muro III", "title": "Limite da Geometria Neutra",
			"statement": "Até aqui tudo vale tanto na Geometria Euclidiana quanto na Hiperbólica — mas não se pode garantir que a paralela por um ponto fora da reta seja única.",
			"proof": "Por 2000 anos tentaram provar o 5º Postulado a partir dos anteriores. Ele é independente. Nasce a Era IV — Paralelas.",
			"deps": "Axiomas 1–14",
		},

		# =====================================================================
		# ERA IV — PARALELAS & GEOMETRIA EUCLIDIANA (Manfio Cap. 6–8 / Euclides)
		# =====================================================================
		{
			"id": "ax15", "era": "IV", "stage": "4.1",
			"kind": "Axioma 15 (Playfair)", "title": "Axioma das Paralelas (5º Post.)",
			"statement": "Por um ponto não pertencente a uma reta r passa uma única reta paralela a r.",
			"proof": "Axioma característico da Geometria Euclidiana Plana (equivalente ao 5º Postulado de Euclides).",
			"deps": "Geometria Neutra (Era III)",
		},
		{
			"id": "thm615", "era": "IV", "stage": "4.2",
			"kind": "Teorema 6.1.5 / I.32", "title": "Soma dos Ângulos = 180°",
			"statement": "Em qualquer triângulo ABC, a soma das medidas dos ângulos internos é igual a 180° (dois ângulos retos).",
			"proof": "1. Trace a única reta r paralela a AB passando por C (Axioma 15).\n2. Como r ∥ AB, os ângulos alternos internos são congruentes (Prop. 6.1.4): α' ≡ ∠A e β' ≡ ∠B.\n3. Os três ângulos α', ∠C e β' formam juntos um ângulo raso (180°) sobre r.\n4. Logo ∠A + ∠B + ∠C = 180°. ∎",
			"deps": "Axioma 15, Prop. 6.1.4 (Alternos Internos)",
		},
		{
			"id": "eucl_i46", "era": "IV", "stage": "4.3",
			"kind": "Proposição I.46", "title": "O Quadrado",
			"statement": "Sobre qualquer segmento AB é possível construir um quadrado ABCD (quatro lados congruentes e quatro ângulos retos).",
			"proof": "1. Erga a perpendicular a AB por A (Teo. 3.2.7) e marque D com AD ≡ AB.\n2. Trace a paralela a AB por D e a paralela a AD por B (Axioma 15), encontrando-as em C.\n3. Como é um paralelogramo com ângulo reto e lados adjacentes iguais, todos os lados são congruentes e todos os ângulos medem 90°. ∎",
			"deps": "Teo. 3.2.7, Axioma 15",
		},
		{
			"id": "eucl_i47", "era": "IV", "stage": "4.4",
			"kind": "Proposição I.47", "title": "Teorema de Pitágoras",
			"statement": "Em qualquer triângulo retângulo, a área do quadrado construído sobre a hipotenusa é igual à soma das áreas dos quadrados construídos sobre os catetos: a² + b² = c².",
			"proof": "1. Construa quadrados sobre os três lados do triângulo retângulo ABC.\n2. Decomponha o quadrado maior (c²) pela perpendicular do vértice reto à hipotenusa em dois retângulos.\n3. Cada retângulo tem a mesma área do quadrado do cateto correspondente (equivalência de áreas / triângulos congruentes por LAL).\n4. Somando as duas partes: Área(a²) + Área(b²) = Área(c²). ∎",
			"deps": "Prop. I.46 (Quadrado), Equivalência de Áreas",
		},
		{
			"id": "wall4", "era": "IV", "stage": "4.5",
			"kind": "Nota · Muro IV", "title": "O limite sem Continuidade",
			"statement": "Ainda falta garantir formalmente que retas e círculos não tenham 'buracos' invisíveis (como no plano racional ℚ²).",
			"proof": "Para garantir a existência real de todas as interseções círculo-círculo e medidas contínuas, precisamos da Era V — Continuidade.",
			"deps": "Axiomas 1–15",
		},

		# =====================================================================
		# ERA V — CONTINUIDADE & FECHAMENTO (Manfio Cap. 3, 9, 10 / Hilbert V)
		# =====================================================================
		{
			"id": "arch", "era": "V", "stage": "5.1",
			"kind": "Axioma de Arquimedes", "title": "Continuidade de passos finitos",
			"statement": "Dados quaisquer dois segmentos AB e CD, existe um número natural n tal que somar n cópias de AB ultrapassa CD.",
			"proof": "Impede segmentos 'infinitamente pequenos' e fundamenta a correspondência entre a reta e os números reais ℝ. (Hilbert Grupo V)",
			"deps": "Axiomas de Ordem e Medida",
		},
		{
			"id": "circ_inter", "era": "V", "stage": "5.2",
			"kind": "Princípio da Interseção", "title": "Interseção garantida de círculos",
			"statement": "Se um círculo possui um ponto no interior e outro no exterior de um segundo círculo, então os dois círculos se interceptam em dois pontos.",
			"proof": "Garante rigorosamente a existência do ponto C na Prop. I.1 (Triângulo Equilátero) e em todas as construções com compasso — lacuna deixada implícita por Euclides.",
			"deps": "Continuidade (Dedekind / Arquimedes)",
		},
		{
			"id": "tales", "era": "V", "stage": "5.3",
			"kind": "Teorema de Tales", "title": "Feixe de paralelas e semelhança",
			"statement": "Um feixe de retas paralelas corta duas transversais em segmentos proporcionais.",
			"proof": "1. Usando Arquimedes/continuidade, aproxime a razão entre segmentos por múltiplos inteiros.\n2. Retas paralelas preservam igualdade de segmentos nas transversais (congruência + paralelogramos).\n3. Logo a razão se preserva para quaisquer medidas reais ⇒ triângulos semelhantes. ∎",
			"deps": "Axioma 15, Axioma de Arquimedes",
		},
		{
			"id": "thales_circle", "era": "V", "stage": "5.4",
			"kind": "Corolário · Circunferência", "title": "Ângulo inscrito no semicírculo",
			"statement": "Se AB é o diâmetro de uma circunferência e C é qualquer outro ponto sobre ela, então ∠ACB = 90°.",
			"proof": "1. Seja O o centro (ponto médio de AB). OA ≡ OB ≡ OC (mesmo raio).\n2. △OAC e △OBC são isósceles ⇒ ∠OCA = ∠OAC = α e ∠OCB = ∠OBC = β.\n3. Pelo Teo. 6.1.5 (soma = 180°): α + β + (α + β) = 180° ⇒ α + β = 90°. ∎",
			"deps": "Isósceles (Prop. 4.2.4), Soma = 180° (Teo. 6.1.5)",
		},
		{
			"id": "epilogue", "era": "V", "stage": "5.5",
			"kind": "Epílogo", "title": "O Edifício Completo",
			"statement": "Dos dois pontos solitários no vazio até Tales, Pitágoras e a Circunferência — você reconstruiu a Geometria Euclidiana Plana.",
			"proof": "Todos os teoremas permanecem registrados aqui para consulta e experimentação no modo Sandbox.",
			"deps": "Eras I–V",
		},
	]


static func get_credits_text() -> String:
	return (
		"FONTES & CRÉDITOS (não distribuídos no jogo)\n\n"
		+ "• Fernando Manfio — Fundamentos da Geometria (ICMC/USP)\n"
		+ "  106 páginas · Ordem dos axiomas (Pogorelov / Barbosa) e demonstrações.\n\n"
		+ "• David Hilbert (1899) — The Foundations of Geometry\n"
		+ "  101 páginas · Trad. E. J. Townsend (Domínio Público, Gutenberg #17384).\n\n"
		+ "• Daniel Callahan (2022) — Euclid's 'Elements' Redux\n"
		+ "  537 páginas · Creative Commons CC BY-SA 4.0 (Livros I–X).\n\n"
		+ "• Euclides — Os Elementos (trad. Irineu Bicudo, Unesp).\n\n"
		+ "• OBMEP — Apostila 8: Construções Geométricas (95 páginas).\n\n"
		+ "• L. Boxer & Clutter — Concept Map for Book 1 of Euclid's Elements.\n\n"
		+ "• Oliver Byrne (1847) — Inspiração de cores (Domínio Público)."
	)
