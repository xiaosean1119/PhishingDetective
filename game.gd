extends Control

@onready var progress_label: Label = $VBoxContainer/ProgressLabel
@onready var category_label: Label = $VBoxContainer/CategoryLabel
@onready var sender_label: Label = $VBoxContainer/SenderLabel
@onready var subject_label: Label = $VBoxContainer/SubjectLabel
@onready var message_label: Label = $VBoxContainer/MessageLabel
@onready var legit_button: Button = $VBoxContainer/LegitButton
@onready var phishing_button: Button = $VBoxContainer/PhishingButton
@onready var feedback_label: Label = $VBoxContainer/FeedbackLabel
@onready var next_button: Button = $VBoxContainer/NextButton
@onready var replay_button: Button = $VBoxContainer/ReplayButton
@onready var menu_button: Button = $VBoxContainer/MenuButton

var questions: Array = []
var current_question: Dictionary = {}

var start_level: int = 1
var current_index: int = 0
var correct_count: int = 0
var wrong_attempts: int = 0
var attempt_count: int = 0
var score: int = 0
var last_answer_correct: bool = false
var game_complete: bool = false


func _ready() -> void:
	_load_questions()

	if questions.is_empty():
		feedback_label.text = "Could not load questions.json."
		progress_label.text = "No questions available."
		legit_button.disabled = true
		phishing_button.disabled = true
		return

	start_level = clampi(
		int(get_tree().get_meta("selected_level", 1)),
		1,
		questions.size()
	)
	current_index = start_level - 1

	legit_button.pressed.connect(_on_legit_pressed)
	phishing_button.pressed.connect(_on_phishing_pressed)
	next_button.pressed.connect(_on_next_pressed)
	replay_button.pressed.connect(_on_replay_pressed)
	menu_button.pressed.connect(_on_menu_pressed)

	menu_button.text = "Back to Levels"
	_show_question()


func _load_questions() -> void:
	var file := FileAccess.open("res://questions.json", FileAccess.READ)

	if file == null:
		push_error("Could not open res://questions.json")
		return

	var data = JSON.parse_string(file.get_as_text())

	if typeof(data) != TYPE_ARRAY:
		push_error("questions.json must contain a JSON array.")
		return

	for item in data:
		if item is Dictionary:
			questions.append(item)


func _show_question() -> void:
	if current_index >= questions.size():
		_show_results()
		return

	current_question = questions[current_index]
	last_answer_correct = false

	_update_progress()

	category_label.text = "Category: " + str(
		current_question.get("category", "General")
	)
	sender_label.text = "From: " + str(current_question.get("sender", ""))
	subject_label.text = "Subject: " + str(current_question.get("subject", ""))
	message_label.text = str(current_question.get("content", ""))

	category_label.visible = true
	sender_label.visible = true
	subject_label.visible = true
	message_label.visible = true
	legit_button.visible = true
	phishing_button.visible = true

	feedback_label.text = ""
	legit_button.disabled = false
	phishing_button.disabled = false
	next_button.visible = false
	next_button.disabled = false
	replay_button.visible = false
	menu_button.visible = false


func _update_progress() -> void:
	progress_label.text = "Question %d / %d  |  Score: %d" % [
		current_index + 1,
		questions.size(),
		score
	]


func _on_legit_pressed() -> void:
	_check_answer("legitimate")


func _on_phishing_pressed() -> void:
	_check_answer("phishing")


func _check_answer(player_answer: String) -> void:
	var correct_answer: String = str(current_question.get("answer", ""))
	var is_correct: bool = player_answer == correct_answer
	var question_level: String = str(
		current_question.get("difficulty", "easy")
	)
	var points_for_question: int = 10

	attempt_count += 1

	if question_level == "medium":
		points_for_question = 15
	elif question_level == "hard":
		points_for_question = 20

	legit_button.disabled = true
	phishing_button.disabled = true
	next_button.visible = true

	if is_correct:
		last_answer_correct = true
		correct_count += 1
		score += points_for_question
		feedback_label.text = "Correct!"
		next_button.disabled = false
		replay_button.visible = false
		_save_unlocked_level(current_index + 2)
	else:
		last_answer_correct = false
		wrong_attempts += 1
		feedback_label.text = "Incorrect. Try again."
		next_button.disabled = true
		replay_button.text = "Play Again"
		replay_button.visible = true

	_update_progress()


func _on_next_pressed() -> void:
	if not last_answer_correct:
		return

	if current_index >= questions.size() - 1:
		_show_results()
		return

	current_index += 1
	_show_question()


func _on_replay_pressed() -> void:
	if game_complete:
		current_index = start_level - 1
		correct_count = 0
		wrong_attempts = 0
		attempt_count = 0
		score = 0
		game_complete = false

	_show_question()


func _show_results() -> void:
	game_complete = true

	var questions_cleared: int = current_index - start_level + 2
	var accuracy: int = 0

	if attempt_count > 0:
		accuracy = int(round(
			float(correct_count) / float(attempt_count) * 100.0
		))

	progress_label.text = "Campaign Complete  |  Final score: %d" % score

	category_label.visible = false
	sender_label.visible = false
	subject_label.visible = false
	message_label.visible = false
	legit_button.visible = false
	phishing_button.visible = false
	next_button.visible = false

	replay_button.text = "Play Again"
	replay_button.visible = true
	menu_button.text = "Back to Levels"
	menu_button.visible = true

	feedback_label.text = "Results\nQuestions cleared: %d\nCorrect answers: %d\nWrong attempts: %d\nAccuracy: %d%%\nFinal score: %d" % [
		questions_cleared,
		correct_count,
		wrong_attempts,
		accuracy,
		score
	]


func _save_unlocked_level(next_level: int) -> void:
	if next_level > questions.size():
		return

	var config := ConfigFile.new()
	config.load("user://progress.cfg")

	var highest_unlocked: int = int(
		config.get_value("progress", "unlocked_level", 1)
	)

	config.set_value(
		"progress",
		"unlocked_level",
		maxi(highest_unlocked, next_level)
	)
	config.save("user://progress.cfg")


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://level_map.tscn")
