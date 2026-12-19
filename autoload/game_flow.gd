extends Node

const MAIN_MENU := "res://scenes/main_menu.tscn"
const FIGHT_SCREEN := "res://scenes/fight_screen.tscn"
const RESULT_SCREEN := "res://scenes/result_screen.tscn"

var subject := ""
var lernziel_id := ""
var session := 0
var review := false
var boss_week := 0
var last_result: Dictionary = {}

func start_fight(subject_code: String, id: String) -> void:
	boss_week = 0
	review = false
	lernziel_id = id
	_begin_session(subject_code)
	get_tree().change_scene_to_file(FIGHT_SCREEN)

func start_review(subject_code: String) -> void:
	boss_week = 0
	review = true
	lernziel_id = ""
	_begin_session(subject_code)
	get_tree().change_scene_to_file(FIGHT_SCREEN)

func end_fight(results: Dictionary, won: bool, seconds: int) -> void:
	for id in results:
		var progress := Scheduler.record_answer(ProgressStore.question_progress(id), results[id], session)
		ProgressStore.set_question_progress(id, progress)
	if won and boss_week > 0:
		ProgressStore.set_floor_progress(_floor_id(subject, boss_week), {"cleared": true})
	last_result = {"won": won, "seconds": seconds, "results": results}
	ProgressStore.save()

func to_main_menu() -> void:
	boss_week = 0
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

func start_boss(subject_code: String, week: int) -> void:
	review = false
	lernziel_id = ""
	boss_week = week
	_begin_session(subject_code)
	get_tree().change_scene_to_file(FIGHT_SCREEN)

func boss_questions() -> Array[Question]:
	var groups := []
	for lz in ContentDB.week(subject, boss_week)["lernziele"]:
		groups.append(ContentDB.questions_for(lz["id"]))
	return BossSampler.sample(groups, int(Config.get_value("boss_max_questions", 20)))

func floor_cleared(subject_code: String, week: int) -> bool:
	return ProgressStore.floor_progress(_floor_id(subject_code, week)).get("cleared", false)

func fail_ratio() -> float:
	var replay := boss_week > 0 and floor_cleared(subject, boss_week)
	return float(Config.get_value("fail_ratio_replay" if replay else "fail_ratio_first_clear", 0.3))

func _floor_id(subject_code: String, week: int) -> String:
	return "%s-W%d" % [subject_code, week]

func show_result() -> void:
	get_tree().change_scene_to_file(RESULT_SCREEN)
