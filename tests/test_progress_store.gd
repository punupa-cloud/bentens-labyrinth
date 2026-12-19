extends GutTest

const PATH := "user://test_progress.json"

var store

func before_each():
	_remove_files()
	store = autofree(load("res://autoload/progress_store.gd").new())
	store.load_file(PATH)

func after_all():
	_remove_files()

func _remove_files():
	for p in [PATH, PATH + ".bak", PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)

func test_empty_without_file():
	assert_true(store.question_progress("DMATH-W1-LZ1-Q1").is_empty())
	assert_true(store.subject_progress("DMATH").is_empty())

func test_set_and_get():
	store.set_question_progress("Q1", {"step": 2, "due": 7, "history": []})
	assert_eq(store.question_progress("Q1")["step"], 2)

func test_returned_progress_is_a_copy():
	store.set_question_progress("Q1", {"step": 2, "due": 7, "history": []})
	var p: Dictionary = store.question_progress("Q1")
	p["step"] = 4
	assert_eq(store.question_progress("Q1")["step"], 2)

func test_save_and_load_round_trip():
	store.set_question_progress("Q1", {"step": 3, "due": 9, "history": [{"session": 5, "result": "C"}]})
	store.set_subject_progress("DMATH", {"session": 5, "last_date": "2026-12-18"})
	store.save()
	var other = autofree(load("res://autoload/progress_store.gd").new())
	other.load_file(PATH)
	assert_eq(int(other.question_progress("Q1")["step"]), 3)
	assert_eq(other.question_progress("Q1")["history"].size(), 1)
	assert_eq(other.subject_progress("DMATH")["last_date"], "2026-12-18")

func test_damaged_file_starts_empty_and_keeps_backup():
	var file := FileAccess.open(PATH, FileAccess.WRITE)
	file.store_string("{ not json")
	file.close()
	store.load_file(PATH)
	assert_true(store.subject_progress("DMATH").is_empty())
	assert_true(FileAccess.file_exists(PATH + ".bak"))

func test_floor_progress():
	assert_true(store.floor_progress("DMATH-W1").is_empty())
	store.set_floor_progress("DMATH-W1", {"cleared": true})
	assert_true(store.floor_progress("DMATH-W1")["cleared"])
