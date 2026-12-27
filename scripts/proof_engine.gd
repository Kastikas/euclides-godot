class_name ProofEngine
extends RefCounted
## Motor lógico de demonstração (forward-chaining) para todas as 5 Eras contra Rigor.
## Cada desafio aceita a cadeia de propriedades/axiomas sem entregar a resposta.

var facts: Array[Dictionary] = []
var active_proof_id: String = ""


func reset(proof_id: String = "") -> void:
	facts.clear()
	active_proof_id = proof_id


func has_fact(kind: String) -> bool:
	for f in facts:
		if f.get("kind", "") == kind:
			return true
	return false


func add_fact(f: Dictionary) -> bool:
	for ex in facts:
		if ex == f:
			return false
	facts.append(f)
	return true


func get_summary_list() -> Array[String]:
	var out: Array[String] = []
	for f in facts:
		out.append(String(f.get("label", f.get("kind", ""))))
	return out


## Retorna a definição das ferramentas de prova disponíveis para cada desafio do Rigor.
static func get_proof_tools(proof_id: String) -> Array[Dictionary]:
	match proof_id:
		"1.4":
			return [
				{"id": "assume_two", "label": "Supor 2 pontos", "icon": "assume_two"},
				{"id": "ax1", "label": "Axioma 1", "icon": "ax1"},
				{"id": "coincident", "label": "r = s", "icon": "coincident"},
				{"id": "contradiction", "label": "Contradição", "icon": "contradiction"},
			]
		"1.5":
			return [
				{"id": "assume_eq", "label": "Supor AB = BC", "icon": "assume_eq"},
				{"id": "collinear", "label": "Colineares", "icon": "collinear"},
				{"id": "ax1", "label": "Axioma 1", "icon": "ax1"},
				{"id": "contradiction", "label": "Contradição", "icon": "contradiction"},
			]
		"2.6":
			return [
				{"id": "boundary", "label": "Fronteira r", "icon": "line"},
				{"id": "opposite", "label": "Lados Opostos", "icon": "opposite"},
				{"id": "separation", "label": "Separação (Ax.6)", "icon": "separation"},
				{"id": "collinear", "label": "Colineares", "icon": "collinear"},
			]
		"3.2":
			return [
				{"id": "radius_a", "label": "Raio AC = AB", "icon": "same_radius"},
				{"id": "radius_b", "label": "Raio BC = AB", "icon": "same_radius"},
				{"id": "transitive", "label": "Transitividade", "icon": "coincident"},
				{"id": "common", "label": "Lado Comum", "icon": "common_side"},
			]
		"3.3":
			return [
				{"id": "same_radii", "label": "Mesmo Raio", "icon": "same_radius"},
				{"id": "common", "label": "Lado Comum", "icon": "common_side"},
				{"id": "lll", "label": "LLL", "icon": "lll"},
				{"id": "cpct_ang", "label": "∠ Correspondentes", "icon": "cpct"},
				{"id": "lal", "label": "LAL", "icon": "lal"},
				{"id": "cpct_side", "label": "AM = MB", "icon": "coincident"},
			]
		"3.4":
			return [
				{"id": "same_radii", "label": "Mesmo Raio", "icon": "same_radius"},
				{"id": "common", "label": "Lado Comum", "icon": "common_side"},
				{"id": "lll", "label": "LLL", "icon": "lll"},
				{"id": "cpct_ang", "label": "∠ Iguais", "icon": "cpct"},
			]
		"4.2":
			return [
				{"id": "parallel_ax", "label": "Paralela (Ax.15)", "icon": "parallel"},
				{"id": "alt_int", "label": "Alternos Internos", "icon": "alt_int"},
				{"id": "straight_180", "label": "Ângulo Raso 180°", "icon": "sum180"},
				{"id": "transitive", "label": "Transitividade", "icon": "coincident"},
			]
		"4.4":
			return [
				{"id": "squares", "label": "Quadrados (I.46)", "icon": "square"},
				{"id": "area_eq", "label": "Equiv. Áreas", "icon": "area_eq"},
				{"id": "sum_areas", "label": "a² + b² = c²", "icon": "sum180"},
				{"id": "lal", "label": "LAL", "icon": "lal"},
			]
		"5.3":
			return [
				{"id": "arch", "label": "Arquimedes", "icon": "archimedes"},
				{"id": "parallel_ax", "label": "Paralelas", "icon": "parallel"},
				{"id": "similar", "label": "Proporção", "icon": "similar"},
				{"id": "cpct_side", "label": "Congruência", "icon": "coincident"},
			]
		"5.4":
			return [
				{"id": "same_radii", "label": "OA = OB = OC", "icon": "same_radius"},
				{"id": "isosceles", "label": "Isósceles", "icon": "triangle_inc"},
				{"id": "sum180", "label": "Soma = 180°", "icon": "sum180"},
				{"id": "right_90", "label": "∠ACB = 90°", "icon": "perpendicular"},
			]
	return []


## Aplica uma regra de prova e retorna:
## { ok: bool, done: bool, prox: float (0..1), msg: String }
func apply_rule(proof_id: String, rule_id: String) -> Dictionary:
	match proof_id:
		"1.4":
			if rule_id == "assume_two":
				return _step("assume_two", "hip: P,Q ∈ r,s", [], 0.48, "Hipótese: P ≠ Q pertencem a r e a s.")
			if rule_id == "ax1" or rule_id == "coincident":
				return _step("coincident", "r = s [Ax.1]", ["assume_two"], 0.80, "Pelo Axioma 1, uma única reta contém P e Q ⇒ r = s.")
			if rule_id == "contradiction":
				return _step("contradiction", "⊥ (r≠s)", ["coincident"], 1.0, "Contradição! Duas retas distintas têm 0 ou 1 ponto comum.", true)

		"1.5":
			if rule_id == "assume_eq":
				return _step("assume_eq", "hip: AB = BC", [], 0.48, "Hipótese: suponha que AB e BC sejam a mesma reta.")
			if rule_id == "collinear":
				return _step("collinear", "A,B,C colineares", ["assume_eq"], 0.80, "Como C ∈ BC = AB, os três pontos pertencem à mesma reta.")
			if rule_id == "ax1":
				return {"ok": true, "done": false, "prox": 0.35, "msg": "Cada par distinto determina uma única reta pelo Axioma 1."}
			if rule_id == "contradiction":
				return _step("contradiction", "⊥ (não-col.)", ["collinear"], 1.0, "Contradição com a não-colinearidade! São 3 retas distintas.", true)

		"2.6":
			if rule_id == "boundary":
				return _step("boundary", "fronteira r", [], 0.45, "A reta r divide o plano em dois semiplanos (Ax. 6).")
			if rule_id == "opposite":
				return _step("opposite", "A,B opostos", ["boundary"], 0.78, "Como r corta o segmento AB, A e B estão em lados opostos; C cai em um deles.")
			if rule_id == "separation":
				return _step("separation", "corta AC ou BC", ["opposite"], 1.0, "Pelo Axioma 6, o lado oposto a C é obrigado a cruzar r! (Pasch)", true)
			if rule_id == "collinear":
				return {"ok": false, "done": false, "prox": 0.2, "msg": "Colinearidade não separa o plano em lados opostos."}

		"3.2":
			if rule_id == "radius_a":
				return _step("radius_a", "AC ≡ AB", [], 0.45, "Como C está no círculo de centro A e raio AB, AC ≡ AB.")
			if rule_id == "radius_b":
				return _step("radius_b", "BC ≡ AB", [], 0.75, "Como C está no círculo de centro B e raio BA, BC ≡ AB.")
			if rule_id == "transitive":
				return _step("transitive", "AB ≡ AC ≡ BC", ["radius_a", "radius_b"], 1.0, "Por transitividade, os três lados são congruentes! (Prop. I.1)", true)
			if rule_id == "common":
				return {"ok": false, "done": false, "prox": 0.2, "msg": "Não há dois triângulos compartilhando um lado aqui."}

		"3.3":
			if rule_id == "same_radii":
				return _step("same_radii", "AC≡BC, AD≡BD", [], 0.35, "Pelo raio comum dos círculos, AC ≡ BC e AD ≡ BD.")
			if rule_id == "common":
				return _step("common", "CD comum", ["same_radii"], 0.50, "CD é lado comum a △ACD e △BCD (e CM é comum abaixo).")
			if rule_id == "lll":
				return _step("lll", "△ACD≅△BCD [LLL]", ["same_radii", "common"], 0.68, "Pelo caso LLL, △ACD ≅ △BCD.")
			if rule_id == "cpct_ang":
				return _step("cpct_ang", "∠ACM≡∠BCM", ["lll"], 0.80, "Por partes correspondentes, ∠ACM ≡ ∠BCM.")
			if rule_id == "lal":
				return _step("lal", "△ACM≅△BCM [LAL]", ["cpct_ang"], 0.92, "Com AC≡BC, ∠ACM≡∠BCM e CM comum: △ACM ≅ △BCM [LAL].")
			if rule_id == "cpct_side":
				return _step("cpct_side", "AM ≡ MB", ["lal"], 1.0, "Logo AM ≡ MB! O Ponto Médio está provado! (I.10)", true)

		"3.4":
			if rule_id == "same_radii":
				return _step("same_radii", "AD≡AE, DF≡EF", [], 0.42, "Mesmo raio dá AD ≡ AE e DF ≡ EF.")
			if rule_id == "common":
				return _step("common", "AF comum", ["same_radii"], 0.65, "AF é lado comum a △ADF e △AEF.")
			if rule_id == "lll":
				return _step("lll", "△ADF≅△AEF [LLL]", ["common"], 0.85, "Pelo caso LLL, △ADF ≅ △AEF.")
			if rule_id == "cpct_ang":
				return _step("cpct_ang", "∠DAF≡∠EAF", ["lll"], 1.0, "Logo AF divide ∠BAC em dois ângulos congruentes! (I.9)", true)

		"4.2":
			if rule_id == "parallel_ax":
				return _step("parallel_ax", "r ∥ AB por C", [], 0.48, "Pelo Axioma 15, trace a única reta r paralela a AB por C.")
			if rule_id == "alt_int":
				return _step("alt_int", "α'≡∠A, β'≡∠B", ["parallel_ax"], 0.80, "Ângulos alternos internos com as transversais são congruentes.")
			if rule_id == "straight_180":
				return _step("straight_180", "∠A+∠B+∠C=180°", ["alt_int"], 1.0, "Os três ângulos sobre r formam um ângulo raso (180°)! (Teo. 6.1.5)", true)
			if rule_id == "transitive":
				return {"ok": false, "done": false, "prox": 0.25, "msg": "Primeiro invoque a paralela única por C."}

		"4.4":
			if rule_id == "squares":
				return _step("squares", "□a, □b, □c", [], 0.45, "Quadrados construídos sobre os catetos e a hipotenusa (I.46).")
			if rule_id == "lal":
				return {"ok": true, "done": false, "prox": 0.62, "msg": "Triângulos congruentes por LAL ligam cada cateto à sua fatia na hipotenusa."}
			if rule_id == "area_eq":
				return _step("area_eq", "fatias = catetos", ["squares"], 0.82, "A perpendicular em c² separa dois retângulos equivalentes a a² e b².")
			if rule_id == "sum_areas":
				return _step("sum_areas", "a² + b² = c²", ["area_eq"], 1.0, "Somando as áreas equivalentes: a² + b² = c²! (Pitágoras I.47)", true)

		"5.3":
			if rule_id == "arch":
				return _step("arch", "Arquimedes", [], 0.45, "Passos finitos permitem aproximar qualquer medida real.")
			if rule_id == "parallel_ax":
				return _step("parallel_ax", "feixe paralelo", ["arch"], 0.78, "Paralelas preservam divisões iguais nas transversais.")
			if rule_id == "similar":
				return _step("similar", "razões iguais", ["parallel_ax"], 1.0, "Logo os segmentos nas transversais são proporcionais! (Tales)", true)
			if rule_id == "cpct_side":
				return {"ok": false, "done": false, "prox": 0.25, "msg": "Sem Arquimedes, faltam razões para além dos inteiros."}

		"5.4":
			if rule_id == "same_radii":
				return _step("same_radii", "OA≡OB≡OC", [], 0.42, "O é o centro: OA, OB e OC são raios da mesma circunferência.")
			if rule_id == "isosceles":
				return _step("isosceles", "α, α e β, β", ["same_radii"], 0.68, "△OAC e △OBC são isósceles: ângulos da base congruentes.")
			if rule_id == "sum180":
				return _step("sum180", "2(α+β)=180°", ["isosceles"], 0.88, "Pelo Teo. 6.1.5: α + β + (α + β) = 180°.")
			if rule_id == "right_90":
				return _step("right_90", "∠ACB = 90°", ["sum180"], 1.0, "Logo α + β = 90°: todo ângulo inscrito no semicírculo é reto!", true)

	return {"ok": false, "done": false, "prox": 0.15, "msg": "Essa propriedade não se aplica aqui."}


func _step(kind: String, lbl: String, reqs: Array, prox: float, msg: String, finishes: bool = false) -> Dictionary:
	for r in reqs:
		if not has_fact(String(r)):
			return {"ok": false, "done": false, "prox": maxf(0.15, prox - 0.3), "msg": "Falta uma etapa lógica antes disso."}
	add_fact({"kind": kind, "label": lbl})
	return {"ok": true, "done": finishes, "prox": prox, "msg": msg}
