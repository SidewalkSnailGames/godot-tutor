@tool
extends RefCounted
## Step "attach-script": Beetle has a GDScript attached.


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	var beetle: Node = null
	if scene_root != null:
		beetle = scene_root.find_child("Beetle", true, false)
	if beetle == null:
		return _fail("There is no node named Beetle. Open 04_script.tscn and keep its Beetle node.")
	if beetle.get_script() is GDScript:
		return {"passed": true, "message": "Beetle has a script. Nicely done."}
	for node in _all_nodes(scene_root):
		if node != beetle and node.get_script() is GDScript:
			return _fail("The script is on %s, not on Beetle. Select Beetle and click Attach Script." % node.name)
	return _fail("Beetle has no script yet. Select Beetle, click the Attach Script button, then click Create.")


static func _all_nodes(root: Node) -> Array[Node]:
	var list: Array[Node] = [root]
	for child in root.get_children():
		list.append_array(_all_nodes(child))
	return list


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
