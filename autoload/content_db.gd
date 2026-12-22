extends Node

const ARCHIVE_DIR := "archive"

var _weeks: Dictionary = {}
var _lernziele: Dictionary = {}
var _questions: Dictionary = {}
var _errors: Array[String] = []
var _warnings: Array[String] = []

func _ready() -> void:
	var dir: String = Config.get_value("content_dir", "user://content")
	DirAccess.make_dir_recursive_absolute(dir) #Creates dir if its missing
	load_dir(dir) 
	for message in _errors + _warnings:
		push_warning("ContentDB: " + message)
	print("ContentDB: %d subjects, %d questions loaded" % [_weeks.size(), _questions.size()])

func load_dir(dir: String) -> void:
	_weeks.clear() # Clear everythig before loading all of the files
	_lernziele.clear()
	_questions.clear()
	_errors.clear()
	_warnings.clear()
	for path in _find_json_files(dir):
		_load_file(path)

func _find_json_files(dir: String) -> Array[String]:
	var files: Array[String] = []
	for file_name in DirAccess.get_files_at(dir):
		if file_name.get_extension() == "json":
			files.append(dir.path_join(file_name))
	for sub_dir in DirAccess.get_directories_at(dir):
		if sub_dir == ARCHIVE_DIR:
			continue
		files.append_array(_find_json_files(dir.path_join(sub_dir)))
	files.sort()
	return files

func _load_file(path: String) -> void:
	var file_name := path.get_file()
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK:
		_errors.append("%s: invalid JSON on line %d (%s)" % [file_name, json.get_error_line(), json.get_error_message()])
		return
	var bank: Variant = json.data
	var problems := BankValidator.validate(bank)
	if not problems.is_empty():
		for problem in problems:
			_errors.append("%s: %s" % [file_name, problem])
		return
	var subject: String = bank["subject"]
	var week := int(bank["week"])
	if _weeks.has(subject) and _weeks[subject].has(week):
		_errors.append("%s: %s week %d is already loaded from another file" % [file_name, subject, week])
		return
	if not _weeks.has(subject):
		_weeks[subject] = {}
	var max_width := int(Config.get_value("diagram_max_width", 48))
	var max_lines := int(Config.get_value("diagram_max_lines", 12))
	for warning in BankValidator.warnings(bank, max_width, max_lines):
		_warnings.append("%s: %s" % [file_name, warning])
	var loaded := Week.new(bank)
	_weeks[subject][week] = loaded
	for lz in loaded.lernziele:
		_lernziele[lz.id] = lz
	for q in loaded.questions():
		_questions[q.id] = q

func subjects() -> Array:
	var list := _weeks.keys()
	list.sort()
	return list

func weeks(subject: String) -> Array:
	var list: Array = _weeks.get(subject, {}).keys()
	list.sort()
	return list

func week(subject: String, number: int) -> Week:
	return _weeks.get(subject, {}).get(number)

func lernziel(id: String) -> Lernziel:
	return _lernziele.get(id)

func question(id: String) -> Question:
	return _questions.get(id)

func load_errors() -> Array[String]:
	return _errors

func load_warnings() -> Array[String]:
	return _warnings
