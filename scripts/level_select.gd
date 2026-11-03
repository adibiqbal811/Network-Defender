extends Control

## Script navigasi untuk Level Select (Mockup)

@onready var level1_button: Button = $MarginContainer/VBoxContainer/LevelCards/Level1Card/Margin/VBox/Level1Button
@onready var back_button: Button = $MarginContainer/VBoxContainer/BottomBar/BackButton

func _ready() -> void:
	level1_button.pressed.connect(_on_level1_pressed)
	back_button.pressed.connect(_on_back_pressed)

func _on_level1_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Gameplay.tscn")

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
