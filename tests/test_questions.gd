extends GutTest

const TF_DATA := {
	"id": "T-Q1", "type": "true_false", "time_limit": 5, "difficulty": 1,
	"question": "Test?", "answer": true, "explanation": "Weil.", "card": "T-C1",
}
const MC_DATA := {
	"id": "T-Q2", "type": "multiple_choice", "time_limit": 10.0, "difficulty": 2,
	"question": "Welche?", "answer": "richtig",
	"distractors": [
		{ "text": "falsch 1", "why_wrong": "Grund 1" },
		{ "text": "falsch 2", "why_wrong": "Grund 2" },
		{ "text": "falsch 3", "why_wrong": "Grund 3" },
		{ "text": "falsch 4", "why_wrong": "Grund 4" },
	],
	"explanation": "Weil.", "card": "T-C1",
}

func test_true_false_reads_fields():
	var q := TrueFalse.new(TF_DATA)
	assert_eq(q.id, "T-Q1")
	assert_eq(q.text, "Test?")


func test_true_false_check():
	var q := TrueFalse.new(TF_DATA)
	assert_true(q.check(true))
	assert_false(q.check(false))
	assert_false(q.check("true"))

func test_multiple_choice_check():
	var q := MultipleChoice.new(MC_DATA)
	assert_true(q.check("richtig"))
	assert_false(q.check("falsch 1"))
	assert_false(q.check(42))

func test_json_float_becomes_int():
	var q := MultipleChoice.new(MC_DATA)
	assert_eq(q.time_limit, 10)

func test_draw_options():
	var q := MultipleChoice.new(MC_DATA)
	var options := q.draw_options(3)
	assert_eq(options.size(), 4)
	assert_has(options, "richtig")
	var unique := {}
	for option in options:
		unique[option] = true
	assert_eq(unique.size(), 4)

func test_why_wrong():
	var q := MultipleChoice.new(MC_DATA)
	assert_eq(q.why_wrong("falsch 2"), "Grund 2")
	assert_eq(q.why_wrong("richtig"), "")
