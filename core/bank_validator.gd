class_name BankValidator
extends RefCounted

const SCHEMA_VERSION := 1
const NUMBER := -1

const BANK_FIELDS := {
	"schema_version": NUMBER, "subject": TYPE_STRING, "week": NUMBER, "lernziele": TYPE_ARRAY,
}
const LERNZIEL_FIELDS := {
	"id": TYPE_STRING, "title": TYPE_STRING, "description": TYPE_STRING, "cards": TYPE_ARRAY, "questions": TYPE_ARRAY,
}
const CARD_FIELDS := {
	"id": TYPE_STRING, "title": TYPE_STRING, "text": TYPE_STRING, "source": TYPE_STRING, "page": NUMBER,
}
const QUESTION_FIELDS := {
	"id": TYPE_STRING, "type": TYPE_STRING, "time_limit": NUMBER, "difficulty": NUMBER,
	"question": TYPE_STRING, "explanation": TYPE_STRING, "card": TYPE_STRING,
}

static func validate(bank: Variant) -> Array[String]:
	var errors: Array[String] = []
	# Check JSON
	if typeof(bank) != TYPE_DICTIONARY:
		errors.append("the file is not a JSON object")
		return errors
	# Check Empty
	if not _has_fields(bank, BANK_FIELDS, "file", errors):
		return errors
	# Check Wrong Schmea Vers
	if int(bank["schema_version"]) != SCHEMA_VERSION:
		errors.append("unsupported schema_version %s (expected %d)" % [bank["schema_version"], SCHEMA_VERSION])
		return errors
	# Check Empty Lernziele
	if bank["lernziele"].is_empty():
		errors.append("file: lernziele is empty")
	var prefix := "%s-W%d-LZ" % [bank["subject"], int(bank["week"])]
	var seen_ids := {}
	# Check every Lernziel for questions
	for i in bank["lernziele"].size():
		var lz: Variant = bank["lernziele"][i]
		var where := "lernziele[%d]" % i
		if not _has_fields(lz, LERNZIEL_FIELDS, where, errors):
			continue
		_check_id(lz["id"], prefix, where, seen_ids, errors)
		var card_ids := _validate_cards(lz, where, seen_ids, errors)
		if lz["questions"].is_empty():
			errors.append("%s: has no questions" % where)
		for j in lz["questions"].size():
			var question_where := "%s.questions[%d]" % [where, j]
			_validate_question(lz["questions"][j], lz["id"] + "-Q", card_ids, question_where, seen_ids, errors)
	return errors

static func warnings(bank: Dictionary, max_width: int, max_lines: int) -> Array[String]:
	var result: Array[String] = []
	for lz in bank["lernziele"]:
		for card in lz["cards"]:
			_check_code_blocks(card, max_width, max_lines, result)
	return result

static func _check_code_blocks(card: Dictionary, max_width: int, max_lines: int, result: Array[String]) -> void:
	var in_block := false
	var line_count := 0
	for line: String in card["text"].split("\n"):
		if line.strip_edges().begins_with("```"):
			if in_block and line_count > max_lines:
				result.append("%s: code block has %d lines (max %d)" % [card["id"], line_count, max_lines])
			in_block = not in_block
			line_count = 0
		elif in_block:
			line_count += 1
			if line.length() > max_width:
				result.append("%s: code block line %d is %d characters wide (max %d)" % [card["id"], line_count, line.length(), max_width])

static func _validate_cards(lz: Dictionary, where: String, seen_ids: Dictionary, errors: Array[String]) -> Dictionary:
	var card_ids := {}
	if lz["cards"].is_empty():
		errors.append("%s: has no cards" % where)
	for k in lz["cards"].size():
		var card: Variant = lz["cards"][k]
		var card_where := "%s.cards[%d]" % [where, k]
		if not _has_fields(card, CARD_FIELDS, card_where, errors):
			continue
		_check_id(card["id"], lz["id"] + "-C", card_where, seen_ids, errors)
		card_ids[card["id"]] = true
	return card_ids

# Check question if empty, valid type, valid answer, question type specific
static func _validate_question(q: Variant, prefix: String,card_ids: Dictionary, where: String, seen_ids: Dictionary, errors: Array[String]) -> void:
	if not _has_fields(q, QUESTION_FIELDS, where, errors):
		return
	_check_id(q["id"], prefix, where, seen_ids, errors)
	if not card_ids.has(q["card"]):
		errors.append("%s: unknown card '%s'" % [where, q["card"]])	
	if not QuestionFactory.supports(q["type"]):
		errors.append("%s: unknown type '%s'" % [where, q["type"]])
		return
	match q["type"]:
		"true_false":
			if typeof(q.get("answer")) != TYPE_BOOL:
				errors.append("%s: true_false needs 'answer' as true or false" % where)
		"multiple_choice":
			if typeof(q.get("answer")) != TYPE_STRING:
				errors.append("%s: multiple_choice needs 'answer' as text" % where)
			var distractors: Variant = q.get("distractors")
			if typeof(distractors) != TYPE_ARRAY or distractors.size() < 3:
				errors.append("%s: multiple_choice needs at least 3 distractors" % where)
			else:
				for d in distractors.size():
					var item: Variant = distractors[d]
					if typeof(item) != TYPE_DICTIONARY or typeof(item.get("text")) != TYPE_STRING or typeof(item.get("why_wrong")) != TYPE_STRING:
						errors.append("%s: distractor %d needs 'text' and 'why_wrong'" % [where, d])
# Check Prefix and unique ID
static func _check_id(id: String, prefix: String, where: String, seen_ids: Dictionary, errors: Array[String]) -> void:
	if not id.begins_with(prefix):
		errors.append("%s: id '%s' should start with '%s'" % [where, id, prefix])
	if seen_ids.has(id):
		errors.append("%s: id '%s' is used twice" % [where, id])
	seen_ids[id] = true

# Check for missing fields
static func _has_fields(obj: Variant, fields: Dictionary, where: String, errors: Array[String]) -> bool:
	if typeof(obj) != TYPE_DICTIONARY:
		errors.append("%s: is not an object" % where)
		return false
	var ok := true
	for field in fields:
		if not obj.has(field):
			errors.append("%s: missing field '%s'" % [where, field])
			ok = false
		elif not _is_type(obj[field], fields[field]):
			errors.append("%s: field '%s' has the wrong type" % [where, field])
			ok = false
	return ok


static func _is_type(value: Variant, expected: int) -> bool:
	# Handles both ints and floats
	if expected == NUMBER:
		return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT
	return typeof(value) == expected
