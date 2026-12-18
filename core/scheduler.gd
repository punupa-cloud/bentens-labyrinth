class_name Scheduler
extends RefCounted

const INTERVALS := [0, 1, 2, 4, 8]
const MAX_STEP := 4

static func record_answer(progress: Dictionary, result: String, session: int) -> Dictionary:
	var p := progress.duplicate(true)
	var correct := result == "C"
	if p.is_empty():
		p = {"history": []}
		_place(p, 2 if correct else 1, session)
	elif not correct:
		_place(p, 1, session)
	elif is_due(p, session):
		_place(p, mini(int(p["step"]) + 1, MAX_STEP), session)
	p["history"].append({"session": session, "result": result})
	return p

static func is_due(progress: Dictionary, session: int) -> bool:
	return not progress.is_empty() and int(progress["due"]) <= session

static func _place(p: Dictionary, step: int, session: int) -> void:
	p["step"] = step
	p["due"] = session + INTERVALS[step]
	
static func start_session(subject_progress: Dictionary, today: String) -> Dictionary:
	var s := subject_progress.duplicate(true)
	if s.get("last_date", "") == today:
		return s
	s["session"] = int(s.get("session", 0)) + 1
	s["last_date"] = today
	return s
