extends Control

@onready var level_grid: GridContainer = $CenterContainer/VBoxContainer/LevelGrid

var unlocked_level: int = 1


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load("user://progress.cfg") == OK:
		unlocked_level = int(config.get_value("progress", "unlocked_level", 1))

	var level_buttons := level_grid.get_children()

	for index in range(level_buttons.size()):
		var button := level_buttons[index] as Button
		var level_number: int = index + 1

		if level_number <= unlocked_level:
			button.text = "LEVEL %d" % level_number
			button.disabled = false
		else:
			button.text = "LOCKED"
			button.disabled = true

		button.pressed.connect(_on_level_pressed.bind(level_number))


func _on_level_pressed(level_number: int) -> void:
	print("Pressed level: ", level_number)
	get_tree().set_meta("selected_level", level_number)

	var error := get_tree().change_scene_to_file("res://game.tscn")
	if error != OK:
		push_error("Could not open game.tscn. Error code: %d" % error)
