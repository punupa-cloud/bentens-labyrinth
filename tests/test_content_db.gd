extends GutTest

var db

func before_each():
	db = autofree(load("res://autoload/content_db.gd").new())
	db.load_dir("res://tests/fixtures")

func test_loads_without_errors():
	assert_true(db.load_errors().is_empty(), str(db.load_errors()))

func test_subjects_and_weeks():
	assert_eq(db.subjects(), ["DMATH"])
	assert_eq(db.weeks("DMATH"), [1])

func test_lernziel_lookup():
	assert_eq(db.lernziel("DMATH-W1-LZ1")["title"], "Aussagen und Junktoren")

func test_questions_for_lernziel():
	var questions: Array[Question] = db.questions_for("DMATH-W1-LZ1")
	assert_eq(questions.size(), 7)

func test_question_lookup():
	assert_true(db.question("DMATH-W1-LZ1-Q2") is MultipleChoice)
	assert_null(db.question("DOES-NOT-EXIST"))

func test_unknown_lookups_are_empty():
	assert_eq(db.weeks("PMB"), [])
	assert_true(db.week("DMATH", 99).is_empty())

func test_lernziel_of_question():
	assert_eq(db.lernziel_of("DMATH-W1-LZ1-Q2"), "DMATH-W1-LZ1")
	assert_eq(db.lernziel_of("DOES-NOT-EXIST"), "")
