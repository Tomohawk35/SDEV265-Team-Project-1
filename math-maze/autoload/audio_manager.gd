extends Node

const ARCADE_BEAT : AudioStreamMP3 = preload("uid://gxkj74bvhq3h")
const SETTINGS_PATH : String = "user://settings.json"
const MASTER_BUS : String = "Master"
const BGM_BUS : String = "BGM"
const SFX_BUS : String = "SFX"

var master_volume : float = 100.0
var bgm_volume : float = 100.0
var sfx_volume : float = 100.0

@onready var bgm_player: AudioStreamPlayer = $BGMPlayer
@onready var cancel_1_player: AudioStreamPlayer = $Cancel1Player
@onready var cancel_2_player: AudioStreamPlayer = $Cancel2Player
@onready var error_player: AudioStreamPlayer = $ErrorPlayer
@onready var popup_close_player: AudioStreamPlayer = $PopupClosePlayer
@onready var popup_open_player: AudioStreamPlayer = $PopupOpenPlayer
@onready var select_player: AudioStreamPlayer = $SelectPlayer

func _ready() -> void:
	load_settings()
	bgm_player.play()


func set_master_volume(percent: float) -> void:
	master_volume = clamp(percent, 0.0, 100.0)
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index(MASTER_BUS),
		_percent_to_db(master_volume)
	)


func set_bgm_volume(percent: float) -> void:
	bgm_volume = clamp(percent, 0.0, 100.0)
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index(BGM_BUS),
		_percent_to_db(bgm_volume)
	)


func set_sfx_volume(percent: float) -> void:
	sfx_volume = clamp(percent, 0.0, 100.0)
	AudioServer.set_bus_volume_db(
		AudioServer.get_bus_index(SFX_BUS),
		_percent_to_db(sfx_volume)
	)


func get_master_volume() -> float:
	return master_volume


func get_bgm_volume() -> float:
	return bgm_volume


func get_sfx_volume() -> float:
	return sfx_volume


#func set_master_muted(muted: bool) -> void:
	#AudioServer.set_bus_mute(
		#AudioServer.get_bus_index(MASTER_BUS),
		#muted
	#)
#
#func set_bgm_muted(muted: bool) -> void:
	#AudioServer.set_bus_mute(
		#AudioServer.get_bus_index(BGM_BUS),
		#muted
	#)
#
#func set_sfx_muted(muted: bool) -> void:
	#AudioServer.set_bus_mute(
		#AudioServer.get_bus_index(SFX_BUS),
		#muted
	#)


func save_settings() -> void:
	var settings := {
		"master_volume": master_volume,
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume
	}

	var file := FileAccess.open(
		SETTINGS_PATH,
		FileAccess.WRITE
	)

	file.store_string(
		JSON.stringify(settings, "\t")
	)


func load_settings() -> void:
	if !FileAccess.file_exists(SETTINGS_PATH):
		_apply_current_volumes()
		save_settings()
		return

	var file : FileAccess = FileAccess.open(
		SETTINGS_PATH,
		FileAccess.READ
	)

	var json_text : String= file.get_as_text()

	var data = JSON.parse_string(json_text)

	if data == null:
		push_error("Failed to load audio settings")
		return

	master_volume = data.get("master_volume", 100.0)
	bgm_volume = data.get("bgm_volume", 100.0)
	sfx_volume = data.get("sfx_volume", 100.0)

	_apply_current_volumes()


func _apply_current_volumes() -> void:
	set_master_volume(master_volume)
	set_bgm_volume(bgm_volume)
	set_sfx_volume(sfx_volume)


func _percent_to_db(percent: float) -> float:

	if percent <= 0.0:
		return -80.0

	return linear_to_db(percent / 100.0)
