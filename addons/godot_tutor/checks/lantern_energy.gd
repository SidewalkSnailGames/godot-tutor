@tool
extends RefCounted
## Step "lantern-energy": Lantern's light_energy (Energy in the Inspector) is 3.


static func run(scene_root: Node, _ctx: Dictionary) -> Dictionary:
	var lantern: Node = null
	if scene_root != null:
		lantern = scene_root.find_child("Lantern", true, false)
	if lantern == null:
		return _fail("There is no node named Lantern. Open 02_tour.tscn and keep its Lantern node.")
	if not (lantern is Light3D):
		return _fail("Found Lantern, but it is a %s, not a light." % lantern.get_class())
	var energy: float = (lantern as Light3D).light_energy
	if absf(energy - 3.0) > 0.01:
		return _fail("Lantern's Energy is %s, but it should be 3. Change it in the Inspector." % str(snappedf(energy, 0.01)))
	return {"passed": true, "message": "Lantern's Energy is 3. Nicely done."}


static func _fail(message: String) -> Dictionary:
	return {"passed": false, "message": message}
