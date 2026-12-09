@tool
extends RefCounted
## Step "move-player": move the Player node (its children come along).

const START_MESH := Vector3(0, 1, 0)
const MIN_DISTANCE := 1.0


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	if scene_root == null:
		return _fail("No scene is open. Open 03_nodes.tscn from the FileSystem panel first.")
	var player := scene_root.find_child("Player", true, false) as Node3D
	if player == null:
		return _fail("There is no node named Player. Open 03_nodes.tscn and look for Player in the Scene panel.")
	var mesh := player.get_node_or_null("MeshInstance3D") as Node3D
	if mesh != null and (mesh.position - START_MESH).length() > 0.01:
		return _fail("You moved MeshInstance3D, not Player. Press Ctrl+Z, select Player, and move it instead.")
	if player.position.length() < MIN_DISTANCE:
		var p := player.position
		return _fail("Player has not moved yet (position x = %s, y = %s, z = %s). Drag an arrow at least 1 unit." % [_n(p.x), _n(p.y), _n(p.z)])
	var q := player.position
	return {"passed": true, "message": "Player moved to x = %s, y = %s, z = %s. Its children came along." % [_n(q.x), _n(q.y), _n(q.z)]}


static func _n(value: float) -> String:
	return str(snappedf(value, 0.01))


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
