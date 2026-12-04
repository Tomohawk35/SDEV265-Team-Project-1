extends Control
class_name MathPopup

signal question_answered(is_correct: bool)

var correct_answer : int = 0
var enemy_ref

# Change this later when you hook it into level selection
var is_endless : bool = false
var difficulty_level : int = 1

@onready var question_label = $Panel/QuestionLabel
@onready var answer_input = $Panel/AnswerInput
@onready var submit_button = $Panel/SubmitButton


func adjust_question_font():
	var length = question_label.text.length()

	if length < 15:
		question_label.add_theme_font_size_override("font_size", 36)
	elif length < 25:
		question_label.add_theme_font_size_override("font_size", 28)
	else:
		question_label.add_theme_font_size_override("font_size", 22)

func _ready() -> void:
	answer_input.call_deferred("grab_focus")

	if is_endless:
		generate_endless_problem(difficulty_level)
	else:
		generate_problem(difficulty_level)

	submit_button.pressed.connect(_on_submit)

func generate_problem(level) -> void:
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

	adjust_question_font()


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

	adjust_question_font()

func _on_submit():
	if answer_input.text.strip_edges() == "":
		return

	var player_answer : int = int(answer_input.text)

	if player_answer == correct_answer:
		print("Correct!")

		var player = get_tree().get_first_node_in_group("player")

		if player:
			player.add_score(correct_answer)

		enemy_ref.queue_free()
		
		question_answered.emit(true)

	else:
		print("Incorrect!")

		var player = get_tree().get_first_node_in_group("player")

		if player:
			player.lose_heart()
		
		question_answered.emit(false)
		

	get_tree().paused = false
	queue_free()
