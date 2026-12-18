extends GutTest

func test_new_question_correct_starts_on_step_2():
	var p := Scheduler.record_answer({}, "C", 5)
	assert_eq(p["step"], 2)
	assert_eq(p["due"], 7)

func test_new_question_failed_starts_on_step_1():
	var p := Scheduler.record_answer({}, "F", 5)
	assert_eq(p["step"], 1)
	assert_eq(p["due"], 6)

func test_due_correct_moves_up_one_step():
	var p := Scheduler.record_answer({"step": 2, "due": 5, "history": []}, "C", 5)
	assert_eq(p["step"], 3)
	assert_eq(p["due"], 9)

func test_step_is_capped_at_4():
	var p := Scheduler.record_answer({"step": 4, "due": 5, "history": []}, "C", 5)
	assert_eq(p["step"], 4)
	assert_eq(p["due"], 13)

func test_failure_resets_to_step_1():
	var p := Scheduler.record_answer({"step": 3, "due": 5, "history": []}, "F", 5)
	assert_eq(p["step"], 1)
	assert_eq(p["due"], 6)

func test_skip_counts_as_failure():
	var p := Scheduler.record_answer({"step": 3, "due": 5, "history": []}, "S", 5)
	assert_eq(p["step"], 1)

func test_correct_when_not_due_changes_nothing():
	var p := Scheduler.record_answer({"step": 3, "due": 9, "history": []}, "C", 5)
	assert_eq(p["step"], 3)
	assert_eq(p["due"], 9)

func test_failure_when_not_due_still_resets():
	var p := Scheduler.record_answer({"step": 3, "due": 9, "history": []}, "F", 5)
	assert_eq(p["step"], 1)
	assert_eq(p["due"], 6)

func test_history_records_every_answer():
	var p := Scheduler.record_answer({}, "C", 5)
	p = Scheduler.record_answer(p, "F", 7)
	assert_eq(p["history"], [{"session": 5, "result": "C"}, {"session": 7, "result": "F"}])

func test_input_is_not_changed():
	var before := {"step": 2, "due": 5, "history": []}
	Scheduler.record_answer(before, "C", 5)
	assert_eq(before["step"], 2)

func test_is_due():
	assert_true(Scheduler.is_due({"step": 1, "due": 5}, 5))
	assert_true(Scheduler.is_due({"step": 1, "due": 3}, 5))
	assert_false(Scheduler.is_due({"step": 1, "due": 6}, 5))
	assert_false(Scheduler.is_due({}, 5))

func test_first_session_is_1():
	var s := Scheduler.start_session({}, "2026-12-18")
	assert_eq(s["session"], 1)
	assert_eq(s["last_date"], "2026-12-18")

func test_new_day_increases_session():
	var s := Scheduler.start_session({"session": 4, "last_date": "2026-12-17"}, "2026-12-18")
	assert_eq(s["session"], 5)
	assert_eq(s["last_date"], "2026-12-18")

func test_same_day_keeps_session():
	var s := Scheduler.start_session({"session": 4, "last_date": "2026-12-18"}, "2026-12-18")
	assert_eq(s["session"], 4)

func test_long_break_still_counts_one():
	var s := Scheduler.start_session({"session": 4, "last_date": "2026-11-01"}, "2026-12-18")
	assert_eq(s["session"], 5)
