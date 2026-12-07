extends PanelContainer

@onready var score_count: Label = $MarginContainer/VBoxContainer/ScoreCount


# Initialize the score display
func _ready() -> void:
	GameManager.run_data.get_level_data().score_changed.connect(_update_score_counter)
	_update_score_counter(GameManager.run_data.get_level_data().score)
	#update_score(0)


# Update the displayed score
func update_score(current_score: int) -> void:
	score_count.text = "%06d" % current_score

func _update_score_counter(current_score: int) -> void:
	score_count.text = str(current_score)
