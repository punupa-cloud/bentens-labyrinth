extends Control

@onready var subjects_box: Container = %Subjects
@onready var lernziele_box: VBoxContainer = %Lernziele
@onready var status_label: Label = %StatusLabel
@onready var content_button: Button = %ContentFolderButton

func _ready() -> void:
	content_button.pressed.connect(_open_content_folder)
	_show_subjects()

func _show_subjects() -> void:
	_clear(subjects_box)
	_clear(lernziele_box)
	var errors := ContentDB.load_errors()
	status_label.text = "" if errors.is_empty() else "%d Fehler beim Laden, Details in der Ausgabe" % errors.size()
	var subjects := ContentDB.subjects()
	if subjects.is_empty():
		status_label.text = "Keine Fragenbänke gefunden"
		return
	var group := ButtonGroup.new()
	for subject in subjects:
		var button := Button.new()
		var due := GameFlow.due_count(subject)
		button.text = subject if due == 0 else "%s  %d fällig" % [subject, due]
		button.toggle_mode = true
		button.button_group = group
		button.pressed.connect(_show_lernziele.bind(subject))
		subjects_box.add_child(button)
	(subjects_box.get_child(0) as Button).button_pressed = true
	_show_lernziele(subjects[0])

func _show_lernziele(subject: String) -> void:
	_clear(lernziele_box)
	var due := GameFlow.due_count(subject)
	if due > 0:
		var review_button := Button.new()
		review_button.text = "Wiederholung  (%d fällig)" % due
		review_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		review_button.pressed.connect(GameFlow.start_review.bind(subject))
		lernziele_box.add_child(review_button)
	for week_number in ContentDB.weeks(subject):
		for lz in ContentDB.week(subject, week_number)["lernziele"]:
			var button := Button.new()
			button.text = "W%d  %s  (%d Fragen)" % [week_number, lz["title"], lz["questions"].size()]
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.pressed.connect(GameFlow.start_fight.bind(subject, lz["id"]))
			lernziele_box.add_child(button)
		var boss_button := Button.new()
		boss_button.text = "W%d  Wächter der Woche%s" % [week_number, "  (besiegt)" if GameFlow.floor_cleared(subject, week_number) else ""]
		boss_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		boss_button.pressed.connect(GameFlow.start_boss.bind(subject, week_number))
		lernziele_box.add_child(boss_button)

func _open_content_folder() -> void:
	var dir: String = Config.get_value("content_dir", "user://content")
	OS.shell_open(ProjectSettings.globalize_path(dir))

func _clear(box: Node) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()
