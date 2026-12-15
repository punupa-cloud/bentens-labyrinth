class_name Question
extends RefCounted

var id: String
var time_limit: int
var difficulty: int
var text: String
var explanation: String
var page: int

func _init(data: Dictionary) -> void:
	id = data["id"]
	time_limit = int(data["time_limit"])
	difficulty = int(data["difficulty"])
	text = data["question"]
	explanation = data["explanation"]
	page = int(data["page"])

func check(_given: Variant) -> bool:
	push_error("%s: check() must be overridden by the question type" % id)
	return false
