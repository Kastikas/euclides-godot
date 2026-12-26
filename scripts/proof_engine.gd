class_name ProofEngine
extends RefCounted
## Motor lógico de demonstração (forward-chaining) estritamente para a Era I (Incidência).
## Zero vazamento de Ordem, semiplanos ou Congruência.

var facts: Array[Dictionary] = []


func reset() -> void:
	facts.clear()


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
		match f.get("kind", ""):
			"assume_two_pts":
				out.append("hip: P,Q ∈ r,s (P≠Q)")
			"coincident_lines":
				out.append("r = s [Ax.1]")
			"contradiction_distinct":
				out.append("⊥ (r≠s ∧ r=s)")
			"assume_ab_eq_bc":
				out.append("hip: AB = BC")
			"deduce_collinear":
				out.append("A,B,C colineares")
			"contradiction_noncol":
				out.append("⊥ (col. ∧ não-col.)")
			"incident":
				out.append("%s ∈ %s" % [f["p"], f["line_id"]])
	return out


# =========================================================================
# PROPOSIÇÃO 1.1.2 — Duas retas com 2 pontos distintos comuns são a mesma reta
# =========================================================================
func prop112_assume_two_points() -> Dictionary:
	var added := add_fact({"kind": "assume_two_pts"})
	return {"ok": added, "msg": "Hipótese aberta: P e Q (P ≠ Q) pertencem a r e a s." if added else "Essa hipótese já está aberta."}


func prop112_apply_axiom1() -> Dictionary:
	if not has_fact("assume_two_pts"):
		return {"ok": false, "msg": "O Axioma 1 exige dois pontos distintos em comum."}
	var added := add_fact({"kind": "coincident_lines"})
	return {"ok": added, "msg": "Pelo Axioma 1, uma única reta contém P e Q ⇒ r = s." if added else "Já concluído: r = s."}


func prop112_apply_contradiction() -> Dictionary:
	if not has_fact("coincident_lines"):
		return {"ok": false, "msg": "Ainda não há contradição estabelecida."}
	add_fact({"kind": "contradiction_distinct"})
	return {"ok": true, "msg": "Contradição com r ≠ s! Logo duas retas distintas têm no máximo 1 ponto comum."}


# =========================================================================
# EX. 1.2.2a — 3 pontos não-colineares determinam 3 retas distintas
# =========================================================================
func ex122_assume_equal_lines() -> Dictionary:
	var added := add_fact({"kind": "assume_ab_eq_bc"})
	return {"ok": added, "msg": "Hipótese aberta: suponha que AB = BC." if added else "Essa hipótese já está aberta."}


func ex122_apply_collinear() -> Dictionary:
	if not has_fact("assume_ab_eq_bc"):
		return {"ok": false, "msg": "Ainda não há razão para afirmar que A, B e C estão na mesma reta."}
	var added := add_fact({"kind": "deduce_collinear"})
	return {"ok": added, "msg": "Como C ∈ BC e AB = BC, então A, B e C ∈ AB (colineares)." if added else "Já concluído: colineares."}


func ex122_apply_contradiction() -> Dictionary:
	if not has_fact("deduce_collinear"):
		return {"ok": false, "msg": "Ainda não há contradição com a não-colinearidade."}
	add_fact({"kind": "contradiction_noncol"})
	return {"ok": true, "msg": "Contradição! A, B e C são não-colineares. Logo AB, BC e CA são distintas."}
