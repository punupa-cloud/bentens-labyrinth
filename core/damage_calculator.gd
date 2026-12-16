class_name DamageCalculator
extends RefCounted

static func failure_cost(max_hp: int, question_count: int, fail_ratio: float) -> int:
	if question_count <= 0 or fail_ratio <= 0.0:
		return max_hp
	var cost := ceili(max_hp / (question_count * fail_ratio))
	if cost % 2 == 1:
		cost += 1
	return cost
