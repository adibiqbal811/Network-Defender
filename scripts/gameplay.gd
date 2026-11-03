extends Control

## Script Gameplay Mockup (Network Defender)
## Mengatur interaktivitas UI mockup: pemilihan tower, pause dialog, booster feedback, dan modal hasil.

@onready var pause_modal: PanelContainer = $OverlayLayer/PauseModal
@onready var victory_modal: PanelContainer = $OverlayLayer/VictoryModal
@onready var game_over_modal: PanelContainer = $OverlayLayer/GameOverModal
@onready var status_bar_label: Label = $BottomPanel/Margin/VBox/StatusNotification

# Tombol-tombol HUD
@onready var pause_button: Button = $TopHUD/Margin/HBox/PauseButton

# Tombol-tombol Tower Shop
@onready var fw_btn: Button = $BottomPanel/Margin/VBox/TowerShopHBox/FWButton
@onready var ids_btn: Button = $BottomPanel/Margin/VBox/TowerShopHBox/IDSButton
@onready var av_btn: Button = $BottomPanel/Margin/VBox/TowerShopHBox/AVButton
@onready var enc_btn: Button = $BottomPanel/Margin/VBox/TowerShopHBox/ENCButton

# Tombol Booster
@onready var patch_btn: Button = $BottomPanel/Margin/VBox/BoosterHBox/PatchButton
@onready var key_btn: Button = $BottomPanel/Margin/VBox/BoosterHBox/KeyButton

# Tombol Preview Modal Mockup
@onready var sim_win_btn: Button = $BottomPanel/Margin/VBox/BoosterHBox/SimWinButton
@onready var sim_lose_btn: Button = $BottomPanel/Margin/VBox/BoosterHBox/SimLoseButton

# Tombol Modal Pause
@onready var resume_btn: Button = $OverlayLayer/PauseModal/Margin/VBox/ResumeButton
@onready var restart_btn: Button = $OverlayLayer/PauseModal/Margin/VBox/RestartButton
@onready var level_select_btn: Button = $OverlayLayer/PauseModal/Margin/VBox/LevelSelectButton
@onready var main_menu_btn: Button = $OverlayLayer/PauseModal/Margin/VBox/MainMenuButton

# Tombol Modal Victory & Defeat
@onready var win_next_btn: Button = $OverlayLayer/VictoryModal/Margin/VBox/NextLevelButton
@onready var win_menu_btn: Button = $OverlayLayer/VictoryModal/Margin/VBox/WinMenuButton
@onready var lose_retry_btn: Button = $OverlayLayer/GameOverModal/Margin/VBox/RetryButton
@onready var lose_menu_btn: Button = $OverlayLayer/GameOverModal/Margin/VBox/LoseMenuButton

func _ready() -> void:
	# Sembunyikan semua modal overlay di awal
	pause_modal.visible = false
	victory_modal.visible = false
	game_over_modal.visible = false

	# Hubungkan event tombol HUD & Shop
	pause_button.pressed.connect(_on_pause_pressed)
	fw_btn.pressed.connect(func(): _select_tower("Firewall [FW] (Anti-DDoS / Port Scan) terpilih. Klik slot kosong untuk menaruh."))
	ids_btn.pressed.connect(func(): _select_tower("IDS/IPS [IDS] (Deteksi Anomali Jaringan) terpilih. Klik slot kosong."))
	av_btn.pressed.connect(func(): _select_tower("Antivirus [AV] (Pemberantas Malware & Trojan) terpilih. Klik slot kosong."))
	enc_btn.pressed.connect(func(): _select_tower("Enkripsi [ENC] (Pelindung MITM & Sniffing) terpilih. Klik slot kosong."))

	# Booster
	patch_btn.pressed.connect(_on_patch_used)
	key_btn.pressed.connect(_on_key_used)

	# Preview Simulator
	sim_win_btn.pressed.connect(func(): _show_modal(victory_modal))
	sim_lose_btn.pressed.connect(func(): _show_modal(game_over_modal))

	# Pause Modal
	resume_btn.pressed.connect(_on_resume_pressed)
	restart_btn.pressed.connect(_on_restart_pressed)
	level_select_btn.pressed.connect(_on_level_select_pressed)
	main_menu_btn.pressed.connect(_on_main_menu_pressed)

	# Win / Lose Buttons
	win_next_btn.pressed.connect(_on_level_select_pressed)
	win_menu_btn.pressed.connect(_on_main_menu_pressed)
	lose_retry_btn.pressed.connect(_on_restart_pressed)
	lose_menu_btn.pressed.connect(_on_main_menu_pressed)

	# Hubungkan slot kosong interaktif (mockup placement)
	for slot in get_tree().get_nodes_in_group("tower_slots"):
		if slot is Button:
			slot.pressed.connect(func(): _on_slot_clicked(slot))

func _select_tower(info: String) -> void:
	status_bar_label.text = "[MOCKUP] " + info

func _on_patch_used() -> void:
	status_bar_label.text = "[MOCKUP] Patch keamanan diaplikasikan! Kerentanan ditutup (+25 Health Server)."

func _on_key_used() -> void:
	status_bar_label.text = "[MOCKUP] Kunci Enkripsi diaktifkan! Semua paket data dalam jalur terlindungi."

func _on_slot_clicked(slot: Button) -> void:
	status_bar_label.text = "[MOCKUP] Tower berhasil ditaruh di slot " + slot.name + "!"
	slot.text = "[FW Active]"

func _on_pause_pressed() -> void:
	_show_modal(pause_modal)

func _on_resume_pressed() -> void:
	pause_modal.visible = false

func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()

func _on_level_select_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/LevelSelect.tscn")

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _show_modal(modal: Control) -> void:
	pause_modal.visible = false
	victory_modal.visible = false
	game_over_modal.visible = false
	modal.visible = true
