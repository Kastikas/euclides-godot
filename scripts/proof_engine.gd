class_name ProofEngine
extends RefCounted
## Motor lógico de demonstração (forward-chaining) para enfrentar Rigor.
## Em vez de Drag Test empírico, verifica cadeias de fatos deduzidos a partir
## dos axiomas e propriedades aplicados pelo jogador sobre a figura.

var facts: Array[Dictionary] = []
var active_boundary_id: String = "" # Reta atualmente selecionada como fronteira dos semiplanos


func reset() -> void:
	facts.clear()
	active_boundary_id = ""


func has_fact(kind: String, args: Dictionary = {}) -> bool:
	for f in facts:
		if f["kind"] != kind:
			continue
		var match_all := true
		for k in args:
			if not f.has(k) or f[k] != args[k]:
				match_all = false
				break
		if match_all:
			return true
	return false


func add_fact(f: Dictionary) -> bool:
	if has_fact(f["kind"], f):
		return false
	facts.append(f)
	return true


## Retorna o sinal (+1, -1 ou 0) do lado em que o ponto p está em relação à reta l.
static func side_of_line(p: Vector2, l: Dictionary) -> int:
	if l.is_empty():
		return 0
	var val: float = float(l["a"]) * p.x + float(l["b"]) * p.y + float(l["c"])
	if absf(val) < 0.04:
		return 0
	return 1 if val > 0.0 else -1


## Regra: Fronteira (define uma reta como divisora de dois semiplanos).
func apply_boundary(line_id: String, objects_by_id: Dictionary) -> Dictionary:
	if not objects_by_id.has(line_id):
		return {"ok": false, "msg": "Selecione uma reta válida."}
	var o: Dictionary = objects_by_id[line_id]
	if o.get("type", "") != "line":
		return {"ok": false, "msg": "Apenas uma reta infinita divide o plano em semiplanos."}
	active_boundary_id = line_id
	add_fact({"kind": "boundary", "line_id": line_id})
	return {"ok": true, "fact": "boundary", "line_id": line_id}


## Regra: Lados Opostos (verifica se p1 e p2 estão em semiplanos opostos da fronteira ativa).
func apply_opposite_sides(p1_id: String, p2_id: String, pts: Dictionary, by_id: Dictionary) -> Dictionary:
	if active_boundary_id == "":
		return {"ok": false, "reason": "no_boundary", "msg": "Não há fronteira definida."}
	if p1_id == p2_id:
		return {"ok": false, "reason": "same_point", "msg": "Dois pontos iguais não ocupam lados opostos."}
	if not pts.has(p1_id) or not pts.has(p2_id):
		return {"ok": false, "reason": "missing_point", "msg": "Ponto inválido."}
	var l := GeoEngine.resolve_geom(by_id[active_boundary_id], pts, by_id)
	var s1 := side_of_line(pts[p1_id]["pos"], l)
	var s2 := side_of_line(pts[p2_id]["pos"], l)
	if s1 == 0 or s2 == 0:
		return {"ok": false, "reason": "on_line", "msg": "Um dos pontos está sobre a própria reta."}
	if s1 == s2:
		return {"ok": false, "reason": "same_side", "msg": "Ambos estão no mesmo semiplano."}

	var pair := [p1_id, p2_id]
	pair.sort()
	add_fact({
		"kind": "opposite_sides",
		"line_id": active_boundary_id,
		"p1": pair[0],
		"p2": pair[1],
	})
	return {"ok": true, "line_id": active_boundary_id, "p1": pair[0], "p2": pair[1]}


## Regra: Separação do Plano.
## Se p1 e p2 estão em semiplanos opostos da fronteira r, e existe reta/segmento ligando p1 e p2,
## então existe obrigatoriamente um ponto de interseção com r!
func apply_separation(objects: Array) -> Dictionary:
	for f in facts:
		if f["kind"] != "opposite_sides":
			continue
		var lid: String = f["line_id"]
		var a: String = f["p1"]
		var b: String = f["p2"]
		for o in objects:
			var t: String = o.get("type", "")
			if t == "line" or t == "segment":
				var op1: String = o["p1"]
				var op2: String = o["p2"]
				if (op1 == a and op2 == b) or (op1 == b and op2 == a):
					add_fact({
						"kind": "intersection_proven",
						"l1": lid,
						"l2": o["id"],
						"p1": a,
						"p2": b,
					})
					return {"ok": true, "l1": lid, "l2": o["id"]}
	return {"ok": false, "msg": "Ainda não há extremos provados em semiplanos opostos ligados por uma reta."}


## Regra: Incidência (um ponto pertence a uma reta).
func apply_incidence(p_id: String, line_id: String, pts: Dictionary, by_id: Dictionary) -> Dictionary:
	if not pts.has(p_id) or not by_id.has(line_id):
		return {"ok": false, "msg": "Selecione um ponto e uma reta."}
	var l := GeoEngine.resolve_geom(by_id[line_id], pts, by_id)
	if GeoEngine.point_line_dist(pts[p_id]["pos"], l) < 0.08:
		add_fact({"kind": "incident", "p": p_id, "line_id": line_id})
		return {"ok": true}
	return {"ok": false, "msg": "Esse ponto não pertence a essa reta."}
