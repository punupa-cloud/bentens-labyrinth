extends GutTest

func _questions(prefix: String, count: int) -> Array[Question]:
	var result: Array[Question] = []
	for i in count:
		result.append(TrueFalse.new({"id": "%s-Q%d" % [prefix, i + 1], "time_limit": 5, "difficulty": 1,
				"question": "?", "explanation": "", "page": 1, "answer": true}))
	return result

func _ids(questions: Array[Question]) -> Array:
	return questions.map(func(q): return q.id)

func test_takes_everything_when_under_the_limit():
	var result := BossSampler.sample([_questions("A", 3), _questions("B", 4)], 20)
	assert_eq(result.size(), 7)

func test_respects_the_limit():
	var result := BossSampler.sample([_questions("A", 10), _questions("B", 10), _questions("C", 10)], 20)
	assert_eq(result.size(), 20)

func test_every_lernziel_is_represented():
	for i in 20:
		var result := BossSampler.sample([_questions("A", 1), _questions("B", 30)], 5)
		assert_has(_ids(result), "A-Q1")

func test_no_duplicates():
	var ids := _ids(BossSampler.sample([_questions("A", 10), _questions("B", 10)], 15))
	for id in ids:
		assert_eq(ids.count(id), 1)

func test_empty_lernziele_are_ignored():
	var result := BossSampler.sample([[], _questions("B", 3)], 20)
	assert_eq(result.size(), 3)
