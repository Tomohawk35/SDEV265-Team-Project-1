extends Control
class_name MathPopup

signal question_answered(is_correct: bool)

const DEFAULT_TEXT_COLOR : Color = Color(0.976, 0.827, 0.902)
const CRITICAL_COLOR : Color = Color.RED


@export var question_label: Label
@export var answer_container: HBoxContainer
@export var answer_input: LineEdit
@export var submit_button: Button
@export var results_container: HBoxContainer
@export var results_label: LineEdit
@export var continue_button: Button
@export var time_label: Label
@export var timer: Timer

var correct_answer : int = 0
var tween : Tween

# Change this later when you hook it into level selection
var is_endless : bool = false
var difficulty_level : int = 1

@onready var question_timeout_player: AudioStreamPlayer = %QuestionTimeoutPlayer
@onready var answer_correct_player: AudioStreamPlayer = %AnswerCorrectPlayer
@onready var answer_incorrect_player: AudioStreamPlayer = %AnswerIncorrectPlayer


func _ready() -> void: # Removed call to 
	submit_button.pressed.connect(_on_submit)
	answer_input.text_submitted.connect(_on_text_submitted)
	visibility_changed.connect(_on_visibility_changed)
	timer.timeout.connect(_on_timer_timeout)

	#if is_endless:
		#generate_endless_problem(difficulty_level)
	#else:
		#generate_problem(difficulty_level)

# Promp for auto function 
	_on_visibility_changed()


func _process(_delta: float) -> void:
	if !visible:
		return
	time_label.text = "%.2f" % timer.time_left
	var weight_value : float = (timer.wait_time - timer.time_left) / timer.wait_time
	time_label.modulate.lerp(Color.RED, weight_value )


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		get_viewport().set_input_as_handled()


# Adjusted the auto focus when the popup becomes visible
func _on_visibility_changed() -> void:
	if is_visible_in_tree():
		answer_input.clear()
		_focus_answer_input.call_deferred()


func _on_timer_timeout() -> void:
	question_timeout_player.play()
	question_answered.emit(false)
	hide()


# Focus / auto selection for the answer text box
func _focus_answer_input() -> void:
	await get_tree().process_frame

	if not is_visible_in_tree():
		return

	answer_input.grab_focus() # section for keyboard functions and typing with clicking. 57-59
	answer_input.edit()
	answer_input.caret_column = answer_input.text.length()


# Submit answer when Enter is pressed / updated for lineedit
func _on_text_submitted(_answer: String) -> void:
	_on_submit()


func generate_problem(level: int) -> void:
	#show()
	answer_input.text = ""
	var num1
	var num2
	var num3

	match level:
		1:
			# Two-number addition (1-10)
			num1 = randi() % 10 + 1
			num2 = randi() % 10 + 1

			correct_answer = num1 + num2
			question_label.text = "What is " + str(num1) + " + " + str(num2) + "?"

		2:
			# Three-number addition (1-10)
			num1 = randi() % 10 + 1
			num2 = randi() % 10 + 1
			num3 = randi() % 10 + 1

			correct_answer = num1 + num2 + num3
			question_label.text = "What is " + str(num1) + " + " + str(num2) + " + " + str(num3) + "?"

		3:
			# Two-number subtraction (1-10, no negatives)
			num1 = randi() % 10 + 1
			num2 = randi() % num1 + 1

			correct_answer = num1 - num2
			question_label.text = "What is " + str(num1) + " - " + str(num2) + "?"

		4:
			# Three-number subtraction (1-10, no negatives)

			while true:
				num1 = randi() % 10 + 1
				num2 = randi() % 10 + 1
				num3 = randi() % 10 + 1

				correct_answer = num1 - num2 - num3

				if correct_answer >= 0:
					question_label.text = "What is " + str(num1) + " - " + str(num2) + " - " + str(num3) + "?"
					break

		5:
			# Mixed addition/subtraction (1-20, no negatives)
			while true:
				num1 = randi() % 20 + 1
				num2 = randi() % 20 + 1
				num3 = randi() % 20 + 1

				if randf() < 0.5:
					correct_answer = num1 + num2 - num3
					question_label.text = "What is " + str(num1) + " + " + str(num2) + " - " + str(num3) + "?"
				else:
					correct_answer = num1 - num2 + num3
					question_label.text = "What is " + str(num1) + " - " + str(num2) + " + " + str(num3) + "?"

				if correct_answer >= 0:
					break

		6:
			# Mixed addition/subtraction (1-30, no negatives)
			while true:
				num1 = randi() % 30 + 1
				num2 = randi() % 30 + 1
				num3 = randi() % 30 + 1

				if randf() < 0.5:
					correct_answer = num1 + num2 - num3
					question_label.text = "What is " + str(num1) + " + " + str(num2) + " - " + str(num3) + "?"
				else:
					correct_answer = num1 - num2 + num3
					question_label.text = "What is " + str(num1) + " - " + str(num2) + " + " + str(num3) + "?"

				if correct_answer >= 0:
					break

		7:
			# Two-number multiplication (1-10)
			num1 = randi() % 10 + 1
			num2 = randi() % 10 + 1

			correct_answer = num1 * num2
			question_label.text = "What is " + str(num1) + " × " + str(num2) + "?"

		8:
			# Two-number division (whole-number answers)
			num2 = randi() % 10 + 1
			correct_answer = randi() % 30 + 1
			num1 = num2 * correct_answer

			question_label.text = "What is " + str(num1) + " ÷ " + str(num2) + "?"

		9:
			# Mixed multiplication/division
			if randf() < 0.5:
				num1 = randi() % 10 + 1
				num2 = randi() % 10 + 1

				correct_answer = num1 * num2
				question_label.text = "What is " + str(num1) + " × " + str(num2) + "?"
			else:
				num2 = randi() % 10 + 1
				correct_answer = randi() % 30 + 1
				num1 = num2 * correct_answer

				question_label.text = "What is " + str(num1) + " ÷ " + str(num2) + "?"

		10:
			# PEMDAS
			var a = randi() % 30 + 1
			var b = randi() % 10 + 1
			var c = randi() % 10 + 1

			correct_answer = a + (b * c)
			question_label.text = "What is " + str(a) + " + " + str(b) + " × " + str(c) + "?"
	
	open()
	answer_input.grab_focus.call_deferred()
	
	#adjust_question_font()


func generate_endless_problem(level: int) -> void:
	var num_cap: int = 10 + (2 * level)

	var num1: int
	var num2: int
	var num3: int
	var num4: int
	var num5: int

	var formula_idx: int = randi_range(1, min(level, 10))

	match formula_idx:
		1:
			# Two Number Addition
			num1 = randi_range(1, num_cap)
			num2 = randi_range(1, num_cap)

			correct_answer = num1 + num2
			question_label.text = "What is %d + %d?" % [num1, num2]

		2:
			# Two Number Subtraction (No Negatives)
			num1 = randi_range(1, num_cap)
			num2 = randi_range(1, num1)

			correct_answer = num1 - num2
			question_label.text = "What is %d - %d?" % [num1, num2]

		3:
			# Three Number Addition OR Subtraction
			if randf() < 0.5:
				num1 = randi_range(1, num_cap)
				num2 = randi_range(1, num_cap)
				num3 = randi_range(1, num_cap)

				correct_answer = num1 + num2 + num3
				question_label.text = "What is %d + %d + %d?" % [num1, num2, num3]

			else:
				while true:
					num1 = randi_range(1, num_cap)
					num2 = randi_range(1, num_cap)
					num3 = randi_range(1, num_cap)

					correct_answer = num1 - num2 - num3

					if correct_answer >= 0:
						question_label.text = "What is %d - %d - %d?" % [num1, num2, num3]
						break

		4:
			# Three Number Addition and Subtraction
			while true:
				num1 = randi_range(1, num_cap)
				num2 = randi_range(1, num_cap)
				num3 = randi_range(1, num_cap)

				if randf() < 0.5:
					correct_answer = num1 + num2 - num3
					question_label.text = "What is %d + %d - %d?" % [num1, num2, num3]
				else:
					correct_answer = num1 - num2 + num3
					question_label.text = "What is %d - %d + %d?" % [num1, num2, num3]

				if correct_answer >= 0:
					break

		5:
			# Two Number Multiplication
			num1 = randi_range(1, num_cap)
			num2 = randi_range(1, num_cap)

			correct_answer = num1 * num2
			question_label.text = "What is %d × %d?" % [num1, num2]

		6:
			# Two Number Division (Whole Numbers)
			num2 = randi_range(1, num_cap)

			correct_answer = randi_range(1, num_cap)

			num1 = num2 * correct_answer

			question_label.text = "What is %d ÷ %d?" % [num1, num2]

		7:
			# Standard PEMDAS
			num1 = randi_range(1, num_cap)
			num2 = randi_range(1, num_cap)
			num3 = randi_range(1, num_cap)

			if randf() < 0.5:
				correct_answer = num1 + (num2 * num3)
				question_label.text = "What is %d + %d × %d?" % [num1, num2, num3]
			else:
				correct_answer = (num1 * num2) + num3
				question_label.text = "What is %d × %d + %d?" % [num1, num2, num3]

		8:
			# Moderate PEMDAS
			num1 = randi_range(1, num_cap)
			num2 = randi_range(1, num_cap)
			num3 = randi_range(1, num_cap)
			num4 = randi_range(1, num_cap)

			correct_answer = num1 + (num2 * num3) - num4

			if correct_answer < 0:
				correct_answer = (num2 * num3) + num1 + num4
				question_label.text = "What is %d × %d + %d + %d?" % [num2, num3, num1, num4]
			else:
				question_label.text = "What is %d + %d × %d - %d?" % [num1, num2, num3, num4]

		9:
			# Advanced PEMDAS
			num1 = randi_range(1, num_cap)
			num2 = randi_range(1, num_cap)
			num3 = randi_range(1, num_cap)
			num4 = randi_range(1, num_cap)

			correct_answer = (num1 * num2) + (num3 * num4)

			question_label.text = "What is %d × %d + %d × %d?" % [num1, num2, num3, num4]

		10:
			# Expert PEMDAS
			num1 = randi_range(1, num_cap)
			num2 = randi_range(1, num_cap)
			num3 = randi_range(1, num_cap)
			num4 = randi_range(1, num_cap)
			num5 = randi_range(1, num_cap)

			correct_answer = (num1 * num2) + num3 - (num4 * num5)

			if correct_answer < 0:
				correct_answer = (num1 * num2) + (num4 * num5) + num3
				question_label.text = "What is %d × %d + %d × %d + %d?" % [num1, num2, num4, num5, num3]
			else:
				question_label.text = "What is %d × %d + %d - %d × %d?" % [num1, num2, num3, num4, num5]

	open()
	answer_input.grab_focus.call_deferred()


func open() -> void:
	show()
	answer_container.show()
	results_container.hide()
	
	var duration : float
	if GameManager.game_mode == GameManager.GameModes.NORMAL:
		duration = float(GameManager.run_data.get_current_level()) / 2 + 9.0
	elif GameManager.game_mode == GameManager.GameModes.ENDLESS:
		duration = 10.0
	
	timer.start(duration)
	time_label.text = str(duration)
	time_label.add_theme_color_override("font_color", DEFAULT_TEXT_COLOR)
	if tween and tween.is_running():
		tween.kill()
	tween = create_tween()
	tween.tween_property(time_label, "theme_override_colors/font_color", CRITICAL_COLOR, duration)


func _on_submit():
	if answer_input.text.strip_edges() == "":
		AudioManager.error_player.play()
		return
	timer.stop()
	var player_answer : int = int(answer_input.text)
	_display_results(player_answer)
	#if player_answer == correct_answer:
		#answer_correct_player.play()
		#question_answered.emit(true)
	#else:
		#answer_incorrect_player.play()
		#question_answered.emit(false)
	#hide()


func _display_results(player_answer: int) -> void:
	answer_container.hide()
	results_container.show()
	if player_answer == correct_answer:
		answer_correct_player.play()
		results_label.text = "Correct! The answer is %s" % correct_answer
		continue_button.pressed.connect(_on_continue_button_pressed.bind(true))
		#question_answered.emit(true)
	else:
		answer_incorrect_player.play()
		results_label.text = "Incorrect! The answer is %s" % correct_answer
		continue_button.pressed.connect(_on_continue_button_pressed.bind(false))
	continue_button.grab_focus.call_deferred()
		#question_answered.emit(false)


func _on_continue_button_pressed(is_correct: bool) -> void:
	question_answered.emit(is_correct)
	if continue_button.pressed.is_connected(_on_continue_button_pressed):
		continue_button.pressed.disconnect(_on_continue_button_pressed)
	hide()
