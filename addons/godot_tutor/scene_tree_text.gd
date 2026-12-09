@tool
extends RefCounted
## Draws a scene's node tree as text, without instancing it (so no scripts run).


## One node per line, two spaces per level: `Name (Type)`, with `%` before unique names.
static func tree_text(path: String) -> String:
	var packed := load(path) as PackedScene
	if packed == null:
		return "(cannot load %s)" % path
	var state := packed.get_state()
	var lines: PackedStringArray = []
	for i in state.get_node_count():
		var depth := _depth(state.get_node_path(i))
		var type := state.get_node_type(i)
		if type == "":
			type = "instance"
		var prefix := "%" if _is_unique(state, i) else ""
		lines.append("%s%s%s (%s)" % ["  ".repeat(depth), prefix, state.get_node_name(i), type])
	return "\n".join(lines)


static func _is_unique(state: SceneState, index: int) -> bool:
	for p in state.get_node_property_count(index):
		if state.get_node_property_name(index, p) == "unique_name_in_owner":
			return bool(state.get_node_property_value(index, p))
	return false


## Number of real names in the path (the root is "." and has depth 0).
static func _depth(path: NodePath) -> int:
	var depth := 0
	for n in path.get_name_count():
		if path.get_name(n) != ".":
			depth += 1
	return depth
