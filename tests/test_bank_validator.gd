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
