extends Control

@onready var title_label: Label = %Title
@onready var stats_label: Label = %Stats
@onready var rows: VBoxContainer = %Rows
@onready var back_button: Button = %BackButton

func _ready() -> void:
	back_button.pressed.connect(GameFlow.to_main_menu)
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	var result := GameFlow.last_result
	if result.is_empty():
		title_label.text = "Kein Ergebnis"
		stats_label.text = ""
		return
	if GameFlow.review:
		title_label.text = "Wiederholung geschafft"
	else:
		title_label.text = "Sieg!" if result["won"] else "Niederlage"
	var marks: Dictionary = result["results"]
	var correct := marks.values().count("C")
	var percent := roundi(100.0 * correct / maxi(marks.size(), 1))
	stats_label.text = "Zeit %s   %d %% richtig" % [_format_time(result["seconds"]), percent]
	for id in marks:
		_add_row(id, marks[id])

func _add_row(id: String, mark: String) -> void:
	var q := ContentDB.question(id)
	if q == null:
		return
	var label := Label.new()
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.text = "%s  %s\n%s" % [mark, q.text, q.explanation]
	rows.add_child(label)

func _format_time(seconds: int) -> String:
	return "%d:%02d" % [floori(seconds / 60.0), seconds % 60]
