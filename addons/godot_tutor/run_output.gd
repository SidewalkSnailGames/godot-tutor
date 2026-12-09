@tool
extends RefCounted
## Helpers for reading the text a run step's scene printed.


## Trimmed output lines.
static func lines(output: String) -> PackedStringArray:
	var result: PackedStringArray = []
	for line in output.replace("\r\n", "\n").split("\n"):
		result.append(line.strip_edges())
	return result


## First line that contains SCRIPT ERROR or Parse Error, or "".
static func error_line(output: String) -> String:
	for line in lines(output):
		if line.contains("SCRIPT ERROR") or line.contains("Parse Error"):
			return line
	return ""


## How many lines equal `text` exactly (after trimming).
static func count_lines(output: String, text: String) -> int:
	var count := 0
	for line in lines(output):
		if line == text:
			count += 1
	return count


## Lower case letters and digits only, for "close enough" comparisons.
static func squash(text: String) -> String:
	var result := ""
	for ch in text.to_lower():
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			result += ch
	return result
