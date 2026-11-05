extends Control

## Script navigasi untuk Level Select (Mockup)
## Mengatur navigasi kartu level ke GameSession dan tombol kembali ke MainMenu.
## Untuk mockup, semua kartu level dapat diklik menuju GameSession.

@onready var level1_button: Button = %Level1Button
@onready var level2_button: Button = %Level2Button
@onready var level3_button: Button = %Level3Button
@onready var back_button: Button = %BackButton

func _ready() -> void:
	# Hubungkan aksi klik setiap tombol level ke scene GameSession
	level1_button.pressed.connect(_on_level_selected)
	level2_button.pressed.connect(_on_level_selected)
	level3_button.pressed.connect(_on_level_selected)
	
	# Hubungkan tombol kembali ke MainMenu
	back_button.pressed.connect(_on_back_pressed)

func _on_level_selected() -> void:
	# Menuju scene permainan (GameSession)
	get_tree().change_scene_to_file("res://scenes/GameSession.tscn")

func _on_back_pressed() -> void:
	# Kembali ke Menu Utama
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
