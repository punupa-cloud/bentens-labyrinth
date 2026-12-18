extends Node

const MAIN_MENU := "res://scenes/main_menu.tscn"
const FIGHT_SCREEN := "res://scenes/fight_screen.tscn"

var subject := ""
var lernziel_id := ""
var session := 0

func start_fight(subject_code: String, id: String) -> void:
	subject = subject_code
	lernziel_id = id
	var progress := Scheduler.start_session(ProgressStore.subject_progress(subject), Time.get_date_string_from_system())
	ProgressStore.set_subject_progress(subject, progress)
	session = int(progress["session"])
	get_tree().change_scene_to_file(FIGHT_SCREEN)

func end_fight(results: Dictionary) -> void:
	for id in results:
		var progress := Scheduler.record_answer(ProgressStore.question_progress(id), results[id], session)
		ProgressStore.set_question_progress(id, progress)
	ProgressStore.save()

func to_main_menu() -> void:
	lernziel_id = ""
	get_tree().change_scene_to_file(MAIN_MENU)

func due_count(subject_code: String) -> int:
	var next := Scheduler.start_session(ProgressStore.subject_progress(subject_code), Time.get_date_string_from_system())
	var count := 0
	for week_number in ContentDB.weeks(subject_code):
		for lz in ContentDB.week(subject_code, week_number)["lernziele"]:
			for q in lz["questions"]:
				if Scheduler.is_due(ProgressStore.question_progress(q["id"]), int(next["session"])):
					count += 1
	return count
