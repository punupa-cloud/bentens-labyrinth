class_name QuestionFactory
extends RefCounted

const SUPPORTED_TYPES: Array[String] = ["true_false", "multiple_choice"]

static func supports(type: String) -> bool:
	return type in SUPPORTED_TYPES

static func from_json(data: Dictionary) -> Question:
	match data.get("type", ""):
		"true_false":
			return TrueFalse.new(data)
		"multiple_choice":
			return MultipleChoice.new(data)
		_:
			return null
