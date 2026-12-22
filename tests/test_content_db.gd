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

func test_question_lookup():
	assert_true(db.question("DMATH-W1-LZ1-Q2") is MultipleChoice)
	assert_null(db.question("DOES-NOT-EXIST"))

func test_lernziel_lookup():
	assert_eq(db.lernziel("DMATH-W1-LZ1").title, "Aussagen und Junktoren")

func test_week_lookup():
	assert_eq(db.week("DMATH", 1).questions().size(), 7)

func test_lookups_share_objects():
	var lernziel: Lernziel = db.lernziel("DMATH-W1-LZ1")
	assert_same(db.week("DMATH", 1).lernziele[0], lernziel)
	assert_same(db.question("DMATH-W1-LZ1-Q2"), lernziel.questions[1])

func test_unknown_lookups():
	assert_eq(db.weeks("PMB"), [])
	assert_null(db.week("DMATH", 99))
	assert_null(db.lernziel("DOES-NOT-EXIST"))
