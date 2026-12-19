extends Control

const IDLE_SHEET := preload("res://art/kagari/kagari-combat-idle.png")
const ATTACK_SHEET := preload("res://art/kagari/kagari-combat-attack.png")
const HIT_SHEET := preload("res://art/kagari/kagari-combat-hit.png")

const IDLE_MS := [100, 110, 170, 110, 100, 110, 170, 110]
const ATTACK_MS := [150, 250, 250, 150, 120, 150, 60, 60, 60, 60, 400, 150]
const HIT_MS := [150, 120, 300, 250]

const ENEMY_NAME := "Tintenklecks"

var fight: Fight
var time_left := 0.0
var started_ms := 0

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
	var questions: Array[Question] = []
	var intro := ""
	if GameFlow.review:
		questions = GameFlow.due_questions(GameFlow.subject, GameFlow.session)
		intro = "Wiederholung: %d fällige Fragen" % questions.size()
	elif GameFlow.boss_week > 0:
		questions = GameFlow.boss_questions()
		intro = "Der Wächter von Woche %d erscheint!" % GameFlow.boss_week
	else:
		var lernziel := ContentDB.lernziel(GameFlow.lernziel_id)
		if lernziel.is_empty():
			_show_message("Kein Lernziel gewählt.", "Zum Menü")
			return
		questions = ContentDB.questions_for(lernziel["id"])
		intro = "Ein %s erscheint!\n%s" % [ENEMY_NAME, lernziel["title"]]
	questions.shuffle()
	var max_hp := int(Config.get_value("player_max_hp", 100))
	var cost := 0
	if not GameFlow.review:
		cost = DamageCalculator.failure_cost(max_hp, questions.size(), GameFlow.fail_ratio())
	fight = Fight.new(questions, max_hp, cost)
	_update_hud()
	_show_message(intro, "Los!")

func _refresh() -> void:
	_update_hud()
	match fight.state:
		Fight.State.AWAITING_ANSWER:
			_show_question()
		Fight.State.ANSWER_SCREEN:
			_show_answer()
		Fight.State.WON:
			GameFlow.end_fight(fight.first_results, true, _elapsed_seconds())
			_show_message("Wiederholung geschafft!" if GameFlow.review else "Gewonnen!", "Weiter")
		Fight.State.LOST:
			GameFlow.end_fight(fight.first_results, false, _elapsed_seconds())
			_show_message("Verloren...", "Weiter")

func _on_answer(value: Variant) -> void:
	var correct := fight.submit(value)
	kagari.play("attack" if correct else "hit")
	_refresh()

func _on_skip() -> void:
	fight.skip()
	kagari.play("hit")
	_refresh()

func _on_continue() -> void:
	if fight == null:
		GameFlow.to_main_menu()
		return
	if fight.state in [Fight.State.WON, Fight.State.LOST]:
		GameFlow.show_result()
		return
	if fight.state == Fight.State.ANSWER_SCREEN:
		fight.continue_after_answer()
	_refresh()

func _elapsed_seconds() -> int:
	return int((Time.get_ticks_msec() - started_ms) / 1000.0)

# --- Showing things ---

func _show_question() -> void:
	if started_ms == 0:
		started_ms = Time.get_ticks_msec()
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
	for card in ContentDB.lernziel(ContentDB.lernziel_of(q.id)).get("cards", []):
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
	hero_label.visible = not GameFlow.review
	hero_label.text = "Kagari  %d HP" % fight.hero_hp
	var opponent := ENEMY_NAME
	if GameFlow.review:
		opponent = "Wiederholung"
	elif GameFlow.boss_week > 0:
		opponent = "Wächter W%d" % GameFlow.boss_week
	enemy_label.text = "%s  %d/%d" % [opponent, fight.enemy_hp, fight.enemy_max_hp]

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
