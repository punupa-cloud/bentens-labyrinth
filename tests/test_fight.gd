extends GutTest

func _questions(count: int) -> Array[Question]:
	var list: Array[Question] = []
	for i in count:
		list.append(TrueFalse.new({
			"id": "T-Q%d" % (i + 1), "time_limit": 5, "difficulty": 1,
			"question": "?", "answer": true, "explanation": "", "page": 1,
		}))
	return list

func test_starts_with_first_question():
	var fight := Fight.new(_questions(3), 100, 10)
	assert_eq(fight.state, Fight.State.AWAITING_ANSWER)
	assert_eq(fight.current.id, "T-Q1")
	assert_eq(fight.enemy_hp, 3)

func test_correct_answer_damages_enemy():
	var fight := Fight.new(_questions(3), 100, 10)
	assert_true(fight.submit(true))
	assert_eq(fight.enemy_hp, 2)
	assert_eq(fight.current.id, "T-Q2")

func test_wrong_answer_damages_hero_and_shows_answer():
	var fight := Fight.new(_questions(3), 100, 10)
	assert_false(fight.submit(false))
	assert_eq(fight.hero_hp, 90)
	assert_eq(fight.state, Fight.State.ANSWER_SCREEN)

func test_timeout_and_skip_cost_the_same():
	var fight := Fight.new(_questions(3), 100, 10)
	fight.timeout()
	fight.continue_after_answer()
	fight.skip()
	assert_eq(fight.hero_hp, 80)

func test_failed_question_comes_back_three_later():
	var fight := Fight.new(_questions(5), 100, 10)
	fight.submit(false)
	fight.continue_after_answer()
	var order := []
	for i in 4:
		order.append(fight.current.id)
		fight.submit(true)
	assert_eq(order, ["T-Q2", "T-Q3", "T-Q4", "T-Q1"])

func test_requeue_at_end_when_few_left():
	var fight := Fight.new(_questions(2), 100, 10)
	fight.submit(false)
	fight.continue_after_answer()
	assert_eq(fight.current.id, "T-Q2")
	fight.submit(true)
	assert_eq(fight.current.id, "T-Q1")

func test_win_when_all_correct():
	var fight := Fight.new(_questions(2), 100, 10)
	fight.submit(true)
	fight.submit(true)
	assert_eq(fight.state, Fight.State.WON)

func test_lose_when_hp_reaches_zero():
	var fight := Fight.new(_questions(3), 20, 10)
	fight.submit(false)
	fight.continue_after_answer()
	fight.submit(false)
	assert_eq(fight.hero_hp, 0)
	assert_eq(fight.state, Fight.State.LOST)

func test_input_ignored_on_answer_screen():
	var fight := Fight.new(_questions(3), 100, 10)
	fight.submit(false)
	fight.submit(false)
	assert_eq(fight.hero_hp, 90)

func test_first_results_keep_first_outcome():
	var fight := Fight.new(_questions(2), 100, 10)
	fight.skip()
	fight.continue_after_answer()
	fight.submit(true)
	fight.submit(true)
	assert_eq(fight.first_results["T-Q1"], "S")
	assert_eq(fight.first_results["T-Q2"], "C")

func test_requeue_distance_can_be_changed():
	var fight := Fight.new(_questions(5), 100, 10, 1)
	fight.submit(false)
	fight.continue_after_answer()
	fight.submit(true)
	assert_eq(fight.current.id, "T-Q1")
