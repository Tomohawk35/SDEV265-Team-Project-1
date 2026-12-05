extends PanelContainer

@onready var score_count: Label = $MarginContainer/VBoxContainer/ScoreCount


# Initialize the score display
func _ready() -> void:
	update_score(0)


# Update the displayed score
func update_score(current_score: int) -> void:
	score_count.text = "%06d" % current_score
