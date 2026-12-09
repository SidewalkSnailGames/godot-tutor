@tool
extends RefCounted
## Step "attach-script": Snail has a GDScript attached.


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	var snail: Node = null
	if scene_root != null:
		snail = scene_root.find_child("Snail", true, false)
	if snail == null:
		return _fail("There is no node named Snail. Open 04_script.tscn and keep its Snail node.")
	if snail.get_script() is GDScript:
		return {"passed": true, "message": "Snail has a script. Nicely done."}
	for node in _all_nodes(scene_root):
		if node != snail and node.get_script() is GDScript:
			return _fail("The script is on %s, not on Snail. Select Snail and click Attach Script." % node.name)
	return _fail("Snail has no script yet. Select Snail, click the Attach Script button, then click Create.")


static func _all_nodes(root: Node) -> Array[Node]:
	var list: Array[Node] = [root]
	for child in root.get_children():
		list.append_array(_all_nodes(child))
	return list


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
