class_name GeoEngine
extends RefCounted
## Motor geométrico paramétrico (DAG) em coordenadas de mundo.
## Recalcula todos os pontos dependentes sempre que um ponto livre é movido.

const EPS: float = 1e-6


static func line_from_points(p1: Vector2, p2: Vector2) -> Dictionary:
	var d := p2 - p1
	var length := d.length()
	if length < EPS:
		return {}
	var dir := d / length
	var a := -dir.y
	var b := dir.x
	var c := -(a * p1.x + b * p1.y)
	return {"kind": "line", "a": a, "b": b, "c": c, "p1": p1, "p2": p2, "dir": dir}


static func point_line_dist(p: Vector2, l: Dictionary) -> float:
	if l.is_empty():
		return INF
	return absf(float(l["a"]) * p.x + float(l["b"]) * p.y + float(l["c"]))


static func on_segment(p: Vector2, a: Vector2, b: Vector2, tol: float = 0.04) -> bool:
	return absf(a.distance_to(p) + p.distance_to(b) - a.distance_to(b)) < tol


static func intersect_line_line(l1: Dictionary, l2: Dictionary) -> Array[Vector2]:
	var res: Array[Vector2] = []
	if l1.is_empty() or l2.is_empty():
		return res
	var a1: float = l1["a"]
	var b1: float = l1["b"]
	var c1: float = l1["c"]
	var a2: float = l2["a"]
	var b2: float = l2["b"]
	var c2: float = l2["c"]
	var det := a1 * b2 - a2 * b1
	if absf(det) < 1e-7:
		return res
	var x := (b1 * c2 - b2 * c1) / det
	var y := (a2 * c1 - a1 * c2) / det
	res.append(Vector2(x, y))
	return res


static func intersect_line_circle(l: Dictionary, c: Dictionary) -> Array[Vector2]:
	var res: Array[Vector2] = []
	if l.is_empty() or c.is_empty():
		return res
	var r: float = c["r"]
	if r < EPS:
		return res
	var center: Vector2 = c["center"]
	var d: float = float(l["a"]) * center.x + float(l["b"]) * center.y + float(l["c"])
	var proj := Vector2(center.x - d * float(l["a"]), center.y - d * float(l["b"]))
	var disc := r * r - d * d
	if disc < -1e-6:
		return res
	var h := sqrt(maxf(0.0, disc))
	if h < 1e-5:
		res.append(proj)
		return res
	var dir: Vector2 = l["dir"]
	res.append(proj + dir * h)
	res.append(proj - dir * h)
	return res


static func intersect_circle_circle(c1: Dictionary, c2: Dictionary) -> Array[Vector2]:
	var res: Array[Vector2] = []
	if c1.is_empty() or c2.is_empty():
		return res
	var p1: Vector2 = c1["center"]
	var p2: Vector2 = c2["center"]
	var r1: float = c1["r"]
	var r2: float = c2["r"]
	if r1 < EPS or r2 < EPS:
		return res
	var diff := p2 - p1
	var d := diff.length()
	if d < EPS or d > r1 + r2 + 1e-6 or d < absf(r1 - r2) - 1e-6:
		return res
	var a := (r1 * r1 - r2 * r2 + d * d) / (2.0 * d)
	var h2 := r1 * r1 - a * a
	var h := sqrt(maxf(0.0, h2))
	var mid := p1 + (a / d) * diff
	var perp := Vector2(-diff.y, diff.x) * (h / d)
	if h < 1e-5:
		res.append(mid)
		return res
	res.append(mid + perp)
	res.append(mid - perp)
	return res


static func resolve_geom(obj: Dictionary, pts: Dictionary, by_id: Dictionary) -> Dictionary:
	if obj.is_empty():
		return {}
	var t: String = obj.get("type", "")
	if t == "line" or t == "segment" or t == "ray":
		var p1_id: String = obj["p1"]
		var p2_id: String = obj["p2"]
		if not pts.has(p1_id) or not pts.has(p2_id):
			return {}
		return line_from_points(pts[p1_id]["pos"], pts[p2_id]["pos"])
	elif t == "circle":
		var c_id: String = obj["c"]
		var p_id: String = obj["p"]
		if not pts.has(c_id) or not pts.has(p_id):
			return {}
		var cp: Vector2 = pts[c_id]["pos"]
		var pp: Vector2 = pts[p_id]["pos"]
		return {"kind": "circle", "center": cp, "r": cp.distance_to(pp)}
	elif t == "perp_bisector":
		var p1_id: String = obj["p1"]
		var p2_id: String = obj["p2"]
		if not pts.has(p1_id) or not pts.has(p2_id):
			return {}
		var a: Vector2 = pts[p1_id]["pos"]
		var b: Vector2 = pts[p2_id]["pos"]
		var mid := (a + b) * 0.5
		var diff := b - a
		return line_from_points(mid, mid + Vector2(-diff.y, diff.x))
	elif t == "parallel":
		var line_id: String = obj["line_id"]
		var p_id: String = obj["p"]
		if not by_id.has(line_id) or not pts.has(p_id):
			return {}
		var ref_l := resolve_geom(by_id[line_id], pts, by_id)
		if ref_l.is_empty():
			return {}
		var p: Vector2 = pts[p_id]["pos"]
		var dir: Vector2 = ref_l["dir"]
		return line_from_points(p, p + dir)
	return {}


static func pair_intersections(o1: Dictionary, o2: Dictionary, pts: Dictionary, by_id: Dictionary) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var g1 := resolve_geom(o1, pts, by_id)
	var g2 := resolve_geom(o2, pts, by_id)
	if g1.is_empty() or g2.is_empty():
		return out
	var raw: Array[Vector2] = []
	var k1: String = g1["kind"]
	var k2: String = g2["kind"]
	if k1 == "line" and k2 == "line":
		raw = intersect_line_line(g1, g2)
	elif k1 == "line" and k2 == "circle":
		raw = intersect_line_circle(g1, g2)
	elif k1 == "circle" and k2 == "line":
		raw = intersect_line_circle(g2, g1)
	elif k1 == "circle" and k2 == "circle":
		raw = intersect_circle_circle(g1, g2)

	for p in raw:
		if o1.get("type", "") == "segment":
			if not on_segment(p, pts[o1["p1"]]["pos"], pts[o1["p2"]]["pos"], 0.025):
				continue
		if o2.get("type", "") == "segment":
			if not on_segment(p, pts[o2["p1"]]["pos"], pts[o2["p2"]]["pos"], 0.025):
				continue
		if absf(p.x) < 12.0 and absf(p.y) < 12.0:
			out.append(p)
	return out


static func evaluate(objects: Array, free_override: Dictionary = {}) -> Dictionary:
	var by_id := {}
	for o in objects:
		by_id[o["id"]] = o
	var pts := {}
	for o in objects:
		var t: String = o.get("type", "")
		var oid: String = o["id"]
		if t == "point":
			var pos := Vector2(float(o["x"]), float(o["y"]))
			if free_override.has(oid):
				pos = free_override[oid]
			pts[oid] = {
				"pos": pos,
				"label": o.get("label", ""),
				"given": bool(o.get("given", false)),
				"free": true,
			}
		elif t == "intersection":
			var o1_id: String = o["o1"]
			var o2_id: String = o["o2"]
			var idx: int = int(o["idx"])
			if by_id.has(o1_id) and by_id.has(o2_id):
				var list := pair_intersections(by_id[o1_id], by_id[o2_id], pts, by_id)
				if idx >= 0 and idx < list.size():
					pts[oid] = {
						"pos": list[idx],
						"label": o.get("label", ""),
						"given": bool(o.get("given", false)),
						"free": false,
					}
		elif t == "midpoint":
			var p1_id: String = o["p1"]
			var p2_id: String = o["p2"]
			if pts.has(p1_id) and pts.has(p2_id):
				pts[oid] = {
					"pos": (pts[p1_id]["pos"] + pts[p2_id]["pos"]) * 0.5,
					"label": o.get("label", "M"),
					"given": false,
					"free": false,
				}
	return {"points": pts, "by_id": by_id}
