extends GutTest

var config

func before_each():
	config = autofree(load("res://autoload/config.gd").new()) #Bypass auto delete
	config.load_config("res://data/config.json")

func test_reads_content_dir():
	assert_eq(config.get_value("content_dir"), "user://content")

func test_reads_time_limit():
	assert_eq(int(config.get_value("time_limits")["true_false"]), 5)

func test_missing_key_returns_default():
	assert_eq(config.get_value("does_not_exist", 42), 42)

func test_fight_keys_exist():
	assert_eq(int(config.get_value("requeue_distance", -1)), 3)
	assert_eq(int(config.get_value("distractors_shown", -1)), 3)
