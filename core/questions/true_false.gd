class_name TrueFalse
extends Question

var answer: bool

func _init(data: Dictionary) -> void:
	super(data)
	answer = data["answer"]

func check(given: Variant) -> bool:
	return typeof(given) == TYPE_BOOL and given == answer
