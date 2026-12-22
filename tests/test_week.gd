extends GutTest

const FIXTURE := "res://tests/fixtures/DMATH-W1.json"

var week: Week

func before_each():
	week = Week.new(JSON.parse_string(FileAccess.get_file_as_string(FIXTURE)))

func test_week_fields():
	assert_eq(week.subject, "DMATH")
	assert_eq(week.number, 1)
	assert_eq(week.lernziele.size(), 1)

func test_lernziel_fields():
	var lernziel := week.lernziele[0]
	assert_eq(lernziel.id, "DMATH-W1-LZ1")
	assert_eq(lernziel.title, "Aussagen und Junktoren")
	assert_ne(lernziel.description, "")
	assert_eq(lernziel.cards.size(), 3)
	assert_eq(lernziel.questions.size(), 7)

func test_card_lookup():
	var lernziel := week.lernziele[0]
	assert_eq(lernziel.card("DMATH-W1-LZ1-C2").title, "Implikation")
	assert_null(lernziel.card("DOES-NOT-EXIST"))

func test_question_knows_card_and_lernziel():
	var question := week.lernziele[0].questions[1]
	assert_eq(question.lernziel_id, "DMATH-W1-LZ1")
	assert_same(question.card, week.lernziele[0].card("DMATH-W1-LZ1-C2"))

func test_week_questions():
	assert_eq(week.questions().size(), 7)
