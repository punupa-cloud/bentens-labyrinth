extends GutTest

const FIXTURE := "res://tests/fixtures/DMATH-W1.json"

var bank: Dictionary

func before_each():
	bank = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))

func _question(index: int) -> Dictionary:
	return bank["lernziele"][0]["questions"][index]

func _has_error(errors: Array[String], part: String) -> bool:
	for error in errors:
		if part in error:
			return true
	return false

func _lernziel() -> Dictionary:
	return bank["lernziele"][0]

func _card(index: int) -> Dictionary:
	return _lernziel()["cards"][index]

func test_fixture_is_valid():
	var errors := BankValidator.validate(bank)
	assert_true(errors.is_empty(), str(errors))

func test_not_an_object():
	assert_true(_has_error(BankValidator.validate([1, 2]), "not a JSON object"))

func test_wrong_schema_version():
	bank["schema_version"] = 99
	assert_true(_has_error(BankValidator.validate(bank), "schema_version"))

func test_missing_field():
	_question(0).erase("explanation")
	assert_true(_has_error(BankValidator.validate(bank), "'explanation'"))

func test_unknown_type():
	_question(0)["type"] = "essay"
	assert_true(_has_error(BankValidator.validate(bank), "essay"))

func test_too_few_distractors():
	_question(1)["distractors"] = ["only one"]
	assert_true(_has_error(BankValidator.validate(bank), "distractors"))

func test_duplicate_id():
	_question(1)["id"] = "DMATH-W1-LZ1-Q1"
	assert_true(_has_error(BankValidator.validate(bank), "used twice"))

func test_wrong_id_prefix():
	_question(0)["id"] = "CODE-W1-LZ1-Q1"
	assert_true(_has_error(BankValidator.validate(bank), "should start with"))

func test_missing_description():
	_lernziel().erase("description")
	assert_true(_has_error(BankValidator.validate(bank),"'description'"))

func test_no_cards():
	_lernziel()["cards"] = []
	assert_true(_has_error(BankValidator.validate(bank), "has no cards"))

func test_card_missing_field():
	_card(0).erase("source")
	assert_true(_has_error(BankValidator.validate(bank), "'source'"))

func test_wrong_card_id_prefix():
	_card(0)["id"] = "DMATH-W1-LZ1-Q9"
	assert_true(_has_error(BankValidator.validate(bank), "'DMATH-W1-LZ1-C'"))

func test_question_missing_card():
	_question(0).erase("card")
	assert_true(_has_error(BankValidator.validate(bank), "'card'"))

func test_question_unknown_card():
	_question(0)["card"] = "DMATH-W1-LZ1-C9"
	assert_true(_has_error(BankValidator.validate(bank), "unknown card"))

func test_distractor_without_why_wrong():
	_question(1)["distractors"][0] = "just text"
	assert_true(_has_error(BankValidator.validate(bank), "why_wrong"))

func _set_code_block(width: int, lines: int) -> void:
	var line := "x".repeat(width) + "\n"
	_card(0)["text"] = "Text\n```\n" + line.repeat(lines) + "```\n" + "y".repeat(100)

func test_code_block_at_limit_is_fine():
	_set_code_block(48, 12)
	assert_eq(BankValidator.warnings(bank, 48, 12).size(), 0)

func test_code_block_too_wide():
	_set_code_block(49, 1)
	assert_true(_has_error(BankValidator.warnings(bank, 48, 12), "49 characters"))

func test_code_block_too_tall():
	_set_code_block(10, 13)
	assert_true(_has_error(BankValidator.warnings(bank, 48, 12), "13 lines"))

func test_big_code_block_is_still_valid():
	_set_code_block(60, 20)
	assert_eq(BankValidator.validate(bank).size(), 0)
