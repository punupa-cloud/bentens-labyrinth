extends Node

const CONFIG_PATH := "res://data/config.json"

var _values: Dictionary = {}

func _ready() -> void:
	load_config(CONFIG_PATH)

func load_config(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Config: cannot open %s (%s)" % [path, error_string(FileAccess.get_open_error())])
		return
	var data = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Config: %s is not a JSON object" % path)
		return
	_values = data

# callers convert to correct return type
func get_value(key: String, default = null):
	return _values.get(key, default)
