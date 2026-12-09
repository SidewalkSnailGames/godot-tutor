@tool
extends RefCounted
## Compares a typed answer with the accepted answers of a question step.


## Trim whitespace, treat ' and " as the same character, and turn every
## node-path spelling into one form.
static func normalize(text: String) -> String:
	var t := text.strip_edges()
	if t.ends_with(";"):
		t = t.left(-1).strip_edges()
	return _normalize_path(t.replace("'", "\""))


## `$P`, `$"P"`, `get_node("P")` all become `$P`. A `%Name` path stays `%Name`
## (with or without `$`). Anything else is returned unchanged.
static func _normalize_path(t: String) -> String:
	var path := ""
	if t.begins_with("get_node(") and t.ends_with(")"):
		path = t.substr(9, t.length() - 10).strip_edges()
	elif t.begins_with("$"):
		path = t.substr(1)
	else:
		return t
	if path.length() >= 2 and path.begins_with("\"") and path.ends_with("\""):
		path = path.substr(1, path.length() - 2)
	if path.begins_with("%"):
		return path
	return "$" + path


static func matches(answer: String, accepted: Array) -> bool:
	var given := normalize(answer)
	if given == "":
		return false
	for a in accepted:
		if normalize(str(a)) == given:
			return true
	return false
