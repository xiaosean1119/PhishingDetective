extends Area2D

var player_nearby := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "player":
		player_nearby = true
		print("靠近 Email Lab 了，按 E 开始")

func _on_body_exited(body: Node2D) -> void:
	if body.name == "player":
		player_nearby = false

func _process(_delta: float) -> void:
	if player_nearby and Input.is_key_pressed(KEY_E):
		get_tree().change_scene_to_file("res://game.tscn")
