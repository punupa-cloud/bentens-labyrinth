extends Control

const IDLE_SHEET := preload("res://art/kagari/kagari-combat-idle.png")
const ATTACK_SHEET := preload("res://art/kagari/kagari-combat-attack.png")
const HIT_SHEET := preload("res://art/kagari/kagari-combat-hit.png")

const IDLE_MS := [100, 110, 170, 110, 100, 110, 170, 110]
const ATTACK_MS := [150, 250, 250, 150, 120, 150, 60, 60, 60, 60, 400, 150]
const HIT_MS := [150, 120, 300, 250]

const ENEMY_NAME := "Tintenklecks"

var fight: Fight
var lernziel: Dictionary
var time_left := 0.0

@onready var kagari: AnimatedSprite2D = %Kagari
@onready var hero_label: Label = %HeroLabel
@onready var enemy_label: Label = %EnemyLabel
@onready var question_panel: PanelContainer = %QuestionPanel
@onready var question_label: Label = %QuestionLabel
@onready var timer_bar: ProgressBar = %TimerBar
@onready var options_box: GridContainer = %Options
@onready var skip_button: Button = %SkipButton
@onready var message_panel: PanelContainer = %MessagePanel
@onready var message_label: Label = %MessageLabel
@onready var continue_button: Button = %ContinueButton

func _ready() -> void:
	kagari.sprite_frames = _kagari_frames()
	kagari.animation_finished.connect(func(): kagari.play("idle"))
	kagari.play("idle")
	skip_button.pressed.connect(_on_skip)
	continue_button.pressed.connect(_on_continue)
	_start_fight()

func _process(delta: float) -> void:
	if fight == null or fight.state != Fight.State.AWAITING_ANSWER or not question_panel.visible:
		return
	time_left -= delta
	timer_bar.value = time_left
	if time_left <= 0.0:
		fight.timeout()
		kagari.play("hit")
		_refresh()

# --- Fight flow ---

func _start_fight() -> void:
	var subjects := ContentDB.subjects()
	if subjects.is_empty():
		_show_message("Keine Fragen gefunden. Lege eine Fragenbank in den Content-Ordner.", "")
		return
	var subject: String = subjects[0]
	var week_number: int = ContentDB.weeks(subject)[0]
	lernziel = ContentDB.week(subject, week_number)["lernziele"][0]
	var questions := ContentDB.questions_for(lernziel["id"])
	questions.shuffle()
	var max_hp := int(Config.get_value("player_max_hp", 100))
	var ratio: float = Config.get_value("fail_ratio_first_clear", 0.3)
	var cost := DamageCalculator.failure_cost(max_hp, questions.size(), ratio)
	fight = Fight.new(questions, max_hp, cost)
	_update_hud()
	_show_message("Ein %s erscheint!\n%s" % [ENEMY_NAME, lernziel["title"]], "Los!")

func _refresh() -> void:
	_update_hud()
	match fight.state:
		Fight.State.AWAITING_ANSWER:
			_show_question()
		Fight.State.ANSWER_SCREEN:
			_show_answer()
		Fight.State.WON:
			_show_message("Gewonnen!", "Nochmal")
		Fight.State.LOST:
			_show_message("Verloren...", "Nochmal")

func _on_answer(value: Variant) -> void:
	var correct := fight.submit(value)
	kagari.play("attack" if correct else "hit")
	_refresh()

func _on_skip() -> void:
	fight.skip()
	kagari.play("hit")
	_refresh()

func _on_continue() -> void:
	match fight.state:
		Fight.State.ANSWER_SCREEN:
			fight.continue_after_answer()
		Fight.State.WON, Fight.State.LOST:
			get_tree().reload_current_scene()
			return
	_refresh()

# --- Showing things ---

func _show_question() -> void:
	var q := fight.current
	message_panel.hide()
	question_panel.show()
	question_label.text = q.text
	time_left = q.time_limit
	timer_bar.max_value = q.time_limit
	timer_bar.value = time_left
	for child in options_box.get_children():
		options_box.remove_child(child)
		child.queue_free()
	if q is TrueFalse:
		_add_option("Wahr", true)
		_add_option("Falsch", false)
	elif q is MultipleChoice:
		for option in (q as MultipleChoice).draw_options():
			_add_option(option, option)

func _add_option(label: String, value: Variant) -> void:
	var button := Button.new()
	button.text = label
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(_on_answer.bind(value))
	options_box.add_child(button)

func _show_answer() -> void:
	var q := fight.current
	var correct := ""
	if q is TrueFalse:
		correct = "Wahr" if (q as TrueFalse).answer else "Falsch"
	elif q is MultipleChoice:
		correct = (q as MultipleChoice).answer
	var text := "Richtig wäre: %s\n%s" % [correct, q.explanation]
	var card := _card_for(q)
	if not card.is_empty():
		text += "\n\n%s (S. %d)" % [card["text"], int(card["page"])]
	_show_message(text, "Weiter")

func _card_for(q: Question) -> Dictionary:
	for card in lernziel.get("cards", []):
		if int(card["page"]) == q.page:
			return card
	return {}

func _show_message(text: String, button_text: String) -> void:
	question_panel.hide()
	message_panel.show()
	message_label.text = text
	continue_button.text = button_text
	continue_button.visible = button_text != ""

func _update_hud() -> void:
	hero_label.text = "Kagari  %d HP" % fight.hero_hp
	enemy_label.text = "%s  %d/%d" % [ENEMY_NAME, fight.enemy_hp, fight.enemy_max_hp]

# --- Kagari's animations ---

func _kagari_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_animation(frames, "idle", IDLE_SHEET, Vector2i(80, 104), IDLE_MS, true, Rect2(32, 34, 64, 40))
	_add_animation(frames, "attack", ATTACK_SHEET, Vector2i(144, 144), ATTACK_MS, false)
	_add_animation(frames, "hit", HIT_SHEET, Vector2i(144, 144), HIT_MS, false)
	return frames

func _add_animation(frames: SpriteFrames, anim: String, sheet: Texture2D, frame_size: Vector2i,
		durations: Array, loop: bool, margin := Rect2()) -> void:
	frames.add_animation(anim)
	frames.set_animation_speed(anim, 10.0)
	frames.set_animation_loop(anim, loop)
	for i in durations.size():
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(i * frame_size.x, 0, frame_size.x, frame_size.y)
		atlas.margin = margin
		frames.add_frame(anim, atlas, durations[i] / 100.0)
