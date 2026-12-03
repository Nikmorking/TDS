extends Node
## LiveProbe — файловый мост к рантайму игры.
## Пиши JSON-команду в user://liveprobe_cmd.json, ответ появится в user://liveprobe_out.json.

const CMD_PATH := "user://liveprobe_cmd.json"
const OUT_PATH := "user://liveprobe_out.json"

var _last_content := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_write({"ready": true, "pid": OS.get_process_id()})

func _process(_delta: float) -> void:
	if not FileAccess.file_exists(CMD_PATH):
		return
	var f := FileAccess.open(CMD_PATH, FileAccess.READ)
	if not f:
		return
	var content := f.get_as_text().strip_edges()
	f.close()
	if content.is_empty() or content == _last_content:
		return
	_last_content = content
	var json := JSON.new()
	if json.parse(content) != OK:
		_write({"error": "parse", "message": json.get_error_message()})
		return
	_write(_handle(json.data))

func _write(data: Dictionary) -> void:
	var f := FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		f.close()

func _vec(v: Vector3) -> Array:
	return [v.x, v.y, v.z]

func _find_player() -> Node3D:
	var global_node := get_node_or_null("/root/Global")
	if global_node and is_instance_valid(global_node.player):
		return global_node.player
	return null

func _handle(req: Dictionary) -> Dictionary:
	var cmd := str(req.get("cmd", ""))
	match cmd:
		"state":
			return _state()
		"colliders":
			var origin := _to_vec(req.get("origin", []))
			if origin == Vector3.ZERO and req.has("origin") == false:
				var p := _find_player()
				if p: origin = p.global_position
			var radius := float(req.get("radius", 12.0))
			return {"cmd": cmd, "origin": _vec(origin), "radius": radius, "colliders": _colliders(origin, radius)}
		"teleport":
			var p := _find_player()
			if not p:
				return {"error": "no player"}
			p.global_position = _to_vec(req.get("position", _vec(p.global_position)))
			p.rotation_degrees.y = float(req.get("yaw", p.rotation_degrees.y))
			return {"cmd": cmd, "position": _vec(p.global_position), "yaw": p.rotation_degrees.y}
		"find":
			var needle := str(req.get("name", "")).to_lower()
			var found: Array = []
			_walk(get_tree().root, func(n, _ctx): if needle in n.name.to_lower(): found.append(str(n.get_path())), found)
			return {"cmd": cmd, "matches": found}
		"call":
			var node = get_tree().root.get_node_or_null(str(req.get("path", "")))
			if not node:
				return {"error": "node not found", "path": str(req.get("path", ""))}
			var method := str(req.get("method", ""))
			if not node.has_method(method):
				return {"error": "no method", "method": method}
			var args: Array = req.get("args", [])
			var result = node.callv(method, args)
			return {"cmd": cmd, "method": method, "result": str(result)}
		_:
			return {"error": "unknown command", "cmd": cmd}

func _to_vec(a: Variant) -> Vector3:
	if a is Array and a.size() >= 3:
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return Vector3.ZERO

func _state() -> Dictionary:
	var p := _find_player()
	if not p:
		return {"error": "no player"}
	var out := {
		"cmd": "state",
		"path": str(p.get_path()),
		"position": _vec(p.global_position),
		"rotation_degrees": _vec(p.rotation_degrees),
		"velocity": _vec(p.velocity) if p is CharacterBody3D else [],
		"on_floor": p.is_on_floor() if p is CharacterBody3D else false,
		"contacts": []
	}
	if p is CharacterBody3D:
		for i in p.get_slide_collision_count():
			var c = p.get_slide_collision(i)
			var col = c.get_collider()
			if col:
				out["contacts"].append({
					"name": col.name,
					"path": str(col.get_path()),
					"normal": _vec(c.get_normal()),
					"position": _vec(c.get_position())
				})
	return out

func _colliders(origin: Vector3, radius: float) -> Array:
	var out: Array = []
	_walk(get_tree().root, func(n, _ctx):
		if n is CollisionShape3D and not n.disabled:
			var d = n.global_position.distance_to(origin)
			if d <= radius:
				var info := {
					"path": str(n.get_path()),
					"name": n.name,
					"distance": d,
					"position": _vec(n.global_position),
					"layer": 0,
					"shape": "",
					"size": []
				}
				var par = n.get_parent()
				if par is CollisionObject3D:
					info["layer"] = par.collision_layer
					info["mask"] = par.collision_mask
				var s = n.shape
				if s:
					info["shape"] = s.get_class()
					if s is BoxShape3D:
						info["size"] = _vec(s.size)
					elif s is CapsuleShape3D:
						info["size"] = [s.radius, s.height]
				var meshes: Array = []
				if par:
					for sib in par.get_children():
						if sib is Node3D:
							if sib != n and sib.global_position.distance_to(n.global_position) < 2.5:
								meshes.append(str(sib.name))
				info["nearby_visuals"] = meshes
				out.append(info)
	, out)
	out.sort_custom(func(a, b): return a["distance"] < b["distance"])
	return out

func _walk(node: Node, visitor: Callable, ctx: Variant) -> void:
	visitor.call(node, ctx)
	for c in node.get_children():
		_walk(c, visitor, ctx)
