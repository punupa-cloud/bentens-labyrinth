extends GutTest

const TF_DATA := {
	"id": "T-Q1", "type": "true_false", "time_limit": 5, "difficulty": 1,
	"question": "?", "answer": true, "explanation": "", "card": "T-C1",
}
const MC_DATA := {
	"id": "T-Q2", "type": "multiple_choice", "time_limit": 10, "difficulty": 1,
	"question": "?", "answer": "a", 	"distractors": [
		{ "text": "b", "why_wrong": "" },
		{ "text": "c", "why_wrong": "" },
		{ "text": "d", "why_wrong": "" },
	],
	"explanation": "", "card": "T-C1",
}

func test_creates_true_false():
	assert_true(QuestionFactory.from_json(TF_DATA) is TrueFalse)

func test_creates_multiple_choice():
	assert_true(QuestionFactory.from_json(MC_DATA) is MultipleChoice)

func test_unknown_type_returns_null():
	assert_null(QuestionFactory.from_json({"type": "essay"}))

func test_supports():
	assert_true(QuestionFactory.supports("true_false"))
	assert_false(QuestionFactory.supports("essay"))

func test_all_fixture_questions_load():
	var text := FileAccess.get_file_as_string("res://tests/fixtures/DMATH-W1.json")
	var bank: Dictionary = JSON.parse_string(text)
	var true_false := 0
	var multiple_choice := 0
	for data in bank["lernziele"][0]["questions"]:
		var q := QuestionFactory.from_json(data)
		if q is TrueFalse:
			true_false += 1
		elif q is MultipleChoice:
			multiple_choice += 1
	assert_eq(true_false, 3)
	assert_eq(multiple_choice, 4)
