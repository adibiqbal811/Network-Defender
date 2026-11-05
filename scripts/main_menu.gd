extends Control

## Script navigasi untuk Main Menu (Mockup)
## Menghubungkan tombol Play ke LevelSelect dan About ke halaman informasi.

@onready var play_button: Button = %PlayButton
@onready var about_button: Button = %AboutButton

func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	about_button.pressed.connect(_on_about_pressed)

func _on_play_pressed() -> void:
	# Pindah ke scene pemilihan level
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_about_pressed() -> void:
	# Pindah ke scene tentang game / panduan materi
	get_tree().change_scene_to_file("res://scenes/About.tscn")
