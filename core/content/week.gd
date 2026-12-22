class_name Week
extends RefCounted

var subject: String
var number: int
var lernziele: Array[Lernziel] = []

func _init(data: Dictionary) -> void:
	subject = data["subject"]
	number = int(data["week"])
	for lernziel_data in data["lernziele"]:
		lernziele.append(Lernziel.new(lernziel_data))

func questions() -> Array[Question]:
	var result: Array[Question] = []
	for lernziel in lernziele:
		result.append_array(lernziel.questions)
	return result
