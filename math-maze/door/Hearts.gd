var hearts = 3

func lose_heart():
	hearts -= 1
	
	correct_streak = 0
	
	print("Hearts Remaining:", hearts)
	
	if hearts <= 0:
		game_over()

func game_over():
	print("Game Over")

	# Future Game Over logic goes here
