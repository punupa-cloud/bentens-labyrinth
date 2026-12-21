class_name Card
extends RefCounted

var id: String
var title: String
var text: String
var source: String
var page: int

func _init(data: Dictionary) -> void:
	id = data["id"]
	title = data["title"]
	text = data["text"]
	source = data["source"]
	page = int(data["page"])
