extends GutTest

func test_first_clear_example():
	assert_eq(DamageCalculator.failure_cost(100, 35, 0.3), 10)

func test_replay_example():
	assert_eq(DamageCalculator.failure_cost(100, 35, 0.2), 16)

func test_rounds_up_to_even():
	assert_eq(DamageCalculator.failure_cost(100, 20, 0.3), 18)

func test_ratio_one_means_skipping_everything_once_kills():
	var cost := DamageCalculator.failure_cost(100, 10, 1.0)
	assert_eq(cost * 10, 100)

func test_no_questions_costs_everything():
	assert_eq(DamageCalculator.failure_cost(100, 0, 0.3), 100)
