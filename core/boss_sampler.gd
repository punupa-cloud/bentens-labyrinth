class_name BossSampler
extends RefCounted

static func sample(groups: Array, max_count: int) -> Array[Question]:
	var result: Array[Question] = []
	var rest: Array[Question] = []
	for group in groups:
		if group.is_empty():
			continue
		var shuffled: Array = group.duplicate()
		shuffled.shuffle()
		result.append(shuffled[0])
		rest.append_array(shuffled.slice(1))
	rest.shuffle()
	var free_slots := maxi(max_count - result.size(), 0)
	result.append_array(rest.slice(0, free_slots))
	result.shuffle()
	return result
