class_name MultipleChoice
extends Question

var answer: String
var distractors: Array[String] = []

func _init(data: Dictionary) -> void:
	super(data)
	answer = data["answer"]
	distractors.assign(data["distractors"])

func check(given: Variant) -> bool:
	return typeof(given) == TYPE_STRING and given == answer

func draw_options(distractor_count: int = 3) -> Array[String]:
	var pool := distractors.duplicate()
	pool.shuffle()
	var options: Array[String] = [answer]
	options.append_array(pool.slice(0, distractor_count))
	options.shuffle()
	return options
