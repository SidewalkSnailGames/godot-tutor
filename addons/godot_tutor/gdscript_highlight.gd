@tool
extends RefCounted
## Deterministic GDScript syntax colouring for lesson code blocks. No AI, no parsing beyond a simple
## left-to-right scan. Colours match Godot's default dark editor theme.

const KEYWORD := "#ff7085"
const CONTROL := "#ff8ccc"
const STRING := "#ffeda1"
const COMMENT := "#cdcfd280"
const NUMBER := "#a1ffe0"
const FUNCTION := "#57b3ff"
const TYPE := "#42ffc2"
const ANNOTATION := "#ffb373"

const CONTROL_WORDS := ["if", "elif", "else", "for", "while", "match", "break", "continue", "pass", "return", "when"]
const KEYWORDS := ["func", "var", "const", "extends", "class_name", "signal", "enum", "static", "await",
	"self", "super", "in", "not", "and", "or", "is", "as", "true", "false", "null", "preload"]
const TYPES := ["int", "float", "bool", "String", "Vector2", "Vector3", "Node", "Node3D", "Array",
	"Dictionary", "void", "Color"]


## Takes one raw (unescaped) line of code. Returns BBCode: coloured spans, every "[" written as "[lb]".
static func line_to_bbcode(line: String) -> String:
	var out := ""
	var i := 0
	var n := line.length()
	while i < n:
		var c := line[i]
		if c == "#":
			out += _span(line.substr(i), COMMENT)
			break
		elif c == "\"" or (c == "'" and (i == 0 or not _is_word_char(line[i - 1]))):  # it's is not a string
			var j := i + 1
			while j < n and line[j] != c:
				if line[j] == "\\":
					j += 1
				j += 1
			j = mini(j + 1, n)  # include the closing quote (or stop at the end of an unclosed string)
			out += _span(line.substr(i, j - i), STRING)
			i = j
		elif _is_digit(c):
			var j := i + 1
			while j < n and _is_digit(line[j]):
				j += 1
			if j + 1 < n and line[j] == "." and _is_digit(line[j + 1]):
				j += 1
				while j < n and _is_digit(line[j]):
					j += 1
			out += _span(line.substr(i, j - i), NUMBER)
			i = j
		elif c == "@" or _is_word_start(c):
			var j := i + 1
			while j < n and _is_word_char(line[j]):
				j += 1
			var word := line.substr(i, j - i)
			out += _word(word, line.substr(j).strip_edges(false, true).begins_with("("))
			i = j
		else:
			out += _escape(c)
			i += 1
	return out


static func _word(word: String, called: bool) -> String:
	if word.begins_with("@"):
		return _span(word, ANNOTATION)
	if CONTROL_WORDS.has(word):
		return _span(word, CONTROL)
	if KEYWORDS.has(word):
		return _span(word, KEYWORD)
	if TYPES.has(word):
		return _span(word, TYPE)
	if called:
		return _span(word, FUNCTION)
	return word


static func _span(text: String, color: String) -> String:
	return "[color=%s]%s[/color]" % [color, _escape(text)]


static func _escape(text: String) -> String:
	return text.replace("[", "[lb]")


static func _is_digit(c: String) -> bool:
	return c >= "0" and c <= "9"


static func _is_word_start(c: String) -> bool:
	return c == "_" or (c >= "a" and c <= "z") or (c >= "A" and c <= "Z")


static func _is_word_char(c: String) -> bool:
	return _is_word_start(c) or _is_digit(c)
