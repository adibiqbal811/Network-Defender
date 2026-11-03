extends Control

## Script navigasi untuk Main Menu (Mockup)

@onready var play_button: Button = $CenterContainer/VBoxContainer/PlayButton
@onready var about_button: Button = $CenterContainer/VBoxContainer/AboutButton
@onready var quit_button: Button = $CenterContainer/VBoxContainer/QuitButton

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	about_button.pressed.connect(_on_about_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_about_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/About.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()
