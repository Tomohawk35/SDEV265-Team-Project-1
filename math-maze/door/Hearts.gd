var hearts = 3
var score = 0
var correct_streak = 0

func get_score() -> int:
	return score

func get_streak() -> int:
	return correct_streak

func add_score(answer: int):
	correct_streak += 1

	var multiplier = int(correct_streak / 5) + 1

	var points = answer * 10 * multiplier

	score += points

	print("Correct Streak:", correct_streak)
	print("Multiplier:", multiplier)
	print("Points Earned:", points)
	print("Total Score:", score)

func lose_heart():
	hearts -= 1
 	
	correct_streak = 0
	
	print("Hearts Remaining:", hearts)
	
	if hearts <= 0:
		game_over()

func game_over():
	print("Game Over")

	# Future Game Over logic goes here
