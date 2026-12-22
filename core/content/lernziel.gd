class_name Lernziel
extends RefCounted

var id: String
var title: String
var description: String
var cards: Array[Card] = []
var questions: Array[Question] = []

func _init(data: Dictionary) -> void:
	id = data["id"]
	title = data["title"]
	description = data["description"]
	for card_data in data["cards"]:
		cards.append(Card.new(card_data))
	for question_data in data["questions"]:
		var question := QuestionFactory.from_json(question_data)
		question.lernziel_id = id
		question.card = card(question_data["card"])
		questions.append(question)

func card(card_id: String) -> Card:
	for c in cards:
		if c.id == card_id:
			return c
	return null
