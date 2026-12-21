class_name MultipleChoice
extends Question

var answer: String
var distractors: Array[String] = []
var _why_wrong: Dictionary = {}

func _init(data: Dictionary) -> void:
	super(data)
	answer = data["answer"]
	for item in data["distractors"]:
		distractors.append(item["text"])
		_why_wrong[item["text"]] = item["why_wrong"]

func why_wrong(option: String) -> String:
	return _why_wrong.get(option, "")

func check(given: Variant) -> bool:
	return typeof(given) == TYPE_STRING and given == answer

func draw_options(distractor_count: int = 3) -> Array[String]:
	var pool := distractors.duplicate()
	pool.shuffle()
	var options: Array[String] = [answer]
	options.append_array(pool.slice(0, distractor_count))
	options.shuffle()
	return options
