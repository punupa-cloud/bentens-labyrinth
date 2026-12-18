extends Node

const MAIN_MENU := "res://scenes/main_menu.tscn"
const FIGHT_SCREEN := "res://scenes/fight_screen.tscn"

var subject := ""
var lernziel_id := ""
var session := 0
var review := false

func start_fight(subject_code: String, id: String) -> void:
	review = false
	lernziel_id = id
	_begin_session(subject_code)
	get_tree().change_scene_to_file(FIGHT_SCREEN)

func start_review(subject_code: String) -> void:
	review = true
	lernziel_id = ""
	_begin_session(subject_code)
	get_tree().change_scene_to_file(FIGHT_SCREEN)

func end_fight(results: Dictionary) -> void:
	for id in results:
		var progress := Scheduler.record_answer(ProgressStore.question_progress(id), results[id], session)
		ProgressStore.set_question_progress(id, progress)
	ProgressStore.save()

func to_main_menu() -> void:
	lernziel_id = ""
	review = false
	get_tree().change_scene_to_file(MAIN_MENU)

func due_questions(subject_code: String, session_number: int) -> Array[Question]:
	var result: Array[Question] = []
	for week_number in ContentDB.weeks(subject_code):
		for lz in ContentDB.week(subject_code, week_number)["lernziele"]:
			for q in ContentDB.questions_for(lz["id"]):
				if Scheduler.is_due(ProgressStore.question_progress(q.id), session_number):
					result.append(q)
	return result

func due_count(subject_code: String) -> int:
	var next := Scheduler.start_session(ProgressStore.subject_progress(subject_code), Time.get_date_string_from_system())
	return due_questions(subject_code, int(next["session"])).size()

func _begin_session(subject_code: String) -> void:
	subject = subject_code
	var progress := Scheduler.start_session(ProgressStore.subject_progress(subject), Time.get_date_string_from_system())
	ProgressStore.set_subject_progress(subject, progress)
	session = int(progress["session"])
