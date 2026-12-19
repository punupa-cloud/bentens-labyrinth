extends Node

const SCHEMA_VERSION := 1

var _path := ""
var _data: Dictionary = {}

func _ready() -> void:
	load_file(Config.get_value("progress_file", "user://progress.json"))

func load_file(path: String) -> void:
	_path = path
	_data = _empty()
	if not FileAccess.file_exists(path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or typeof(json.data) != TYPE_DICTIONARY:
		push_warning("ProgressStore: %s is damaged, kept a copy as .bak" % path)
		DirAccess.copy_absolute(path, path + ".bak")
		return
	_data = json.data
	_data.merge(_empty())

func save() -> void:
	var tmp := _path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		push_warning("ProgressStore: cannot write %s" % tmp)
		return
	file.store_string(JSON.stringify(_data, "\t"))
	file.close()
	DirAccess.rename_absolute(tmp, _path)

func question_progress(id: String) -> Dictionary:
	return _data["questions"].get(id, {}).duplicate(true)

func set_question_progress(id: String, progress: Dictionary) -> void:
	_data["questions"][id] = progress.duplicate(true)

func subject_progress(code: String) -> Dictionary:
	return _data["subjects"].get(code, {}).duplicate(true)

func set_subject_progress(code: String, progress: Dictionary) -> void:
	_data["subjects"][code] = progress.duplicate(true)

func floor_progress(id: String) -> Dictionary:
	return _data["floors"].get(id, {}).duplicate(true)

func set_floor_progress(id: String, progress: Dictionary) -> void:
	_data["floors"][id] = progress.duplicate(true)

func _empty() -> Dictionary:
	return {"schema_version": SCHEMA_VERSION, "subjects": {}, "questions": {}, "floors": {}}
