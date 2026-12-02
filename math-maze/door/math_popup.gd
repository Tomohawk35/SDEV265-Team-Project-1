extends Control

@onready var question_label = $Panel/QuestionLabel
@onready var answer_input = $Panel/AnswerInput
@onready var submit_button = $Panel/SubmitButton

var correct_answer = 0

# Change this later when you hook it into level selection
var difficulty = 1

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

	generate_problem(difficulty)

	submit_button.pressed.connect(_on_submit)

func generate_problem(level):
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
			num1 = randi() % 10 + 10
			num2 = randi() % 10 + 1
			num3 = randi() % (num1 - num2) + 1

			correct_answer = num1 - num2 - num3
			question_label.text = "What is " + str(num1) + " - " + str(num2) + " - " + str(num3) + "?"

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

func _on_submit():
	var player_answer = int(answer_input.text)

	if player_answer == correct_answer:
		print("Correct!")
		
		# Later: defeat enemy

	else:
		print("Incorrect!")
		
		# Later: remove life and start invulnerability timer

	get_tree().paused = false
	queue_free()
