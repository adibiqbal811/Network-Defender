extends Control

## Script navigasi untuk EndScreen
## Menampilkan status Menang atau Kalah berdasarkan GameState.hasil_level,
## memperbarui skor nyata, dan mengizinkan pengujian via tombol [demo].

@onready var menang_view: Control = %MenangView
@onready var kalah_view: Control = %KalahView
@onready var score_info: Label = %ScoreInfo

# Tombol Pengalih [demo]
@onready var demo_win_button: Button = %DemoWinButton
@onready var demo_lose_button: Button = %DemoLoseButton

# Tombol Aksi Menang
@onready var win_retry_button: Button = %WinRetryButton
@onready var win_next_button: Button = %WinNextButton
@onready var win_menu_button: Button = %WinMenuButton

# Tombol Aksi Kalah
@onready var lose_retry_button: Button = %LoseRetryButton
@onready var lose_menu_button: Button = %LoseMenuButton

func _ready() -> void:
	# Cek status hasil permainan dari GameState
	if GameState.hasil_level == "kalah":
		_tampilkan_kalah()
	else:
		_tampilkan_menang()

	# Perbarui label skor nyata di MenangView
	if score_info:
		score_info.text = "Skor %d | XP +%d" % [GameState.xp, GameState.xp]

	# Hubungkan tombol sakelar [demo]
	demo_win_button.pressed.connect(_tampilkan_menang)
	demo_lose_button.pressed.connect(_tampilkan_kalah)

	# Hubungkan tombol aksi MenangView
	win_retry_button.pressed.connect(_on_retry_pressed)
	win_next_button.pressed.connect(_on_next_level_pressed)
	win_menu_button.pressed.connect(_on_menu_pressed)

	# Hubungkan tombol aksi KalahView
	lose_retry_button.pressed.connect(_on_retry_pressed)
	lose_menu_button.pressed.connect(_on_menu_pressed)

func _tampilkan_menang() -> void:
	menang_view.visible = true
	kalah_view.visible = false

func _tampilkan_kalah() -> void:
	menang_view.visible = false
	kalah_view.visible = true

func _on_retry_pressed() -> void:
	# Reset state lalu muat ulang sesi permainan
	GameState.reset()
	get_tree().change_scene_to_file("res://scenes/GameSession.tscn")

func _on_next_level_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
