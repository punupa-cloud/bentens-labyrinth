class_name Fight
extends RefCounted

enum State { AWAITING_ANSWER, ANSWER_SCREEN, WON, LOST }


var state: State
var hero_hp: int
var enemy_hp: int
var enemy_max_hp: int
var failure_cost: int
var requeue_distance: int
var current: Question
var first_results: Dictionary = {}

var _queue: Array[Question] = []

func _init(questions: Array[Question], start_hp: int, cost: int, requeue := 3) -> void:
	_queue.assign(questions)
	enemy_max_hp = questions.size()
	enemy_hp = enemy_max_hp
	hero_hp = start_hp
	failure_cost = cost
	requeue_distance = requeue
	if _queue.is_empty():
		state = State.WON
	else:
		_next_question()

func submit(answer: Variant) -> bool:
	if state != State.AWAITING_ANSWER:
		return false
	if current.check(answer):
		_record("C")
		enemy_hp -= 1
		if enemy_hp <= 0:
			state = State.WON
		else:
			_next_question()
		return true
	_record("F")
	_fail()
	return false

func timeout() -> void:
	if state == State.AWAITING_ANSWER:
		_record("F")
		_fail()

func skip() -> void:
	if state == State.AWAITING_ANSWER:
		_record("S")
		_fail()

func continue_after_answer() -> void:
	if state == State.ANSWER_SCREEN:
		_next_question()

func _fail() -> void:
	hero_hp = maxi(hero_hp - failure_cost, 0)
	_queue.insert(mini(requeue_distance, _queue.size()), current)
	state = State.LOST if hero_hp == 0 else State.ANSWER_SCREEN

func _next_question() -> void:
	current = _queue.pop_front()
	state = State.AWAITING_ANSWER

func _record(mark: String) -> void:
	if not first_results.has(current.id):
		first_results[current.id] = mark	
