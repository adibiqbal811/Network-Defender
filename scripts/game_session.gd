extends Control

## Script pengendali sesi permainan GameSession
## Menghubungkan WaveSpawner ke HP server dan XP, mengatur penempatan tower pada 8 slot,
## serta menangani logika menang dan kalah.

@onready var health_label: Label = $TopHUD/Margin/HBox/HUDPanels/HealthPanel/HealthLabel
@onready var score_label: Label = $TopHUD/Margin/HBox/HUDPanels/ScorePanel/ScoreLabel
@onready var wave_info_label: Label = $TopHUD/Margin/HBox/LevelInfo/WaveInfo
@onready var menu_button: Button = %MenuButton
@onready var finish_demo_button: Button = %FinishDemoButton
@onready var wave_spawner: Node = $WaveSpawner
@onready var slot_tower_container: Node2D = $GameField/SlotTower

# UI Panel Penempatan Tower
@onready var popup_layer: Control = $PopupLayer
@onready var popup_backdrop: Control = $PopupLayer/PopupBackdrop
@onready var tower_popup: PanelContainer = $PopupLayer/TowerPopup
@onready var popup_title: Label = $PopupLayer/TowerPopup/Margin/VBox/Title
@onready var btn_fw: Button = $PopupLayer/TowerPopup/Margin/VBox/TowerButtons/BtnFW
@onready var btn_ids: Button = $PopupLayer/TowerPopup/Margin/VBox/TowerButtons/BtnIDS
@onready var btn_av: Button = $PopupLayer/TowerPopup/Margin/VBox/TowerButtons/BtnAV
@onready var btn_enc: Button = $PopupLayer/TowerPopup/Margin/VBox/TowerButtons/BtnENC
@onready var btn_hapus: Button = $PopupLayer/TowerPopup/Margin/VBox/BtnHapus
@onready var tower_buttons_container: VBoxContainer = $PopupLayer/TowerPopup/Margin/VBox/TowerButtons

const TOWER_SCENE: PackedScene = preload("res://scenes/Tower.tscn")

var slot_terpilih: Button = null
var data_slot: Dictionary = {} # Button: Node2D (Tower)
var game_selesai: bool = false

func _ready() -> void:
	# Reset state global saat sesi permainan dimulai
	GameState.reset()
	game_selesai = false

	# Hubungkan sinyal dari GameState ke tampilan HUD
	GameState.health_berubah.connect(_on_health_berubah)
	GameState.xp_berubah.connect(_on_xp_berubah)
	_on_health_berubah(GameState.server_health)
	_on_xp_berubah(GameState.xp)

	# Hubungkan tombol navigasi
	menu_button.pressed.connect(_on_menu_pressed)
	finish_demo_button.pressed.connect(_on_finish_demo_pressed)

	# Hubungkan WaveSpawner
	if wave_spawner:
		wave_spawner.gelombang_berubah.connect(_on_gelombang_berubah)
		wave_spawner.musuh_dibuat.connect(_on_musuh_dibuat)
		wave_spawner.semua_gelombang_selesai.connect(_on_semua_gelombang_selesai)

	# Setup popup penempatan tower
	_setup_slot_tower()
	_setup_popup_penempatan()

func _setup_slot_tower() -> void:
	if not slot_tower_container:
		return
	
	for slot in slot_tower_container.get_children():
		if slot is Button:
			data_slot[slot] = null
			slot.pressed.connect(func(): _on_slot_diklik(slot))

func _setup_popup_penempatan() -> void:
	if popup_layer:
		popup_layer.visible = false
	
	if popup_backdrop:
		popup_backdrop.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton and event.pressed:
				_tutup_popup()
		)
	
	# Hubungkan tombol pemilihan jenis tower (Gratis untuk prototipe)
	btn_fw.pressed.connect(func(): _pasang_tower("Firewall"))
	btn_ids.pressed.connect(func(): _pasang_tower("IDS/IPS"))
	btn_av.pressed.connect(func(): _pasang_tower("Antivirus"))
	btn_enc.pressed.connect(func(): _pasang_tower("Enkripsi"))
	btn_hapus.pressed.connect(_hapus_tower_dari_slot)

func _on_slot_diklik(slot: Button) -> void:
	slot_terpilih = slot
	var tower_terpasang = data_slot.get(slot)
	
	# Posisikan popup di dekat slot, pastikan tetap dalam batas layar
	var pos_layar = slot.global_position + Vector2(64, -20)
	pos_layar.x = clamp(pos_layar.x, 30.0, 1000.0)
	pos_layar.y = clamp(pos_layar.y, 80.0, 480.0)
	tower_popup.global_position = pos_layar
	
	if tower_terpasang == null:
		# Slot masih kosong: tampilkan menu pilihan tower
		popup_title.text = "Pilih Tower Pertahanan:"
		tower_buttons_container.visible = true
		btn_hapus.visible = false
	else:
		# Slot sudah terisi: tampilkan informasi tower, jangkauan, dan tombol hapus
		popup_title.text = "Tower: " + tower_terpasang.jenis
		tower_buttons_container.visible = false
		btn_hapus.visible = true
		tower_terpasang.tampilkan_jangkauan = true
	
	popup_layer.visible = true

func _pasang_tower(jenis_tower: String) -> void:
	if slot_terpilih == null:
		return
	
	# Buat instance tower baru
	var tower = TOWER_SCENE.instantiate()
	tower.jenis = jenis_tower
	
	# Posisikan tower di tengah tombol slot (56x56 -> offset 28, 28)
	tower.position = slot_terpilih.position + Vector2(28, 28)
	slot_tower_container.add_child(tower)
	
	data_slot[slot_terpilih] = tower
	slot_terpilih.modulate = Color(1, 1, 1, 0.2) # Transparan agar visual tower terlihat jelas
	_tutup_popup()

func _hapus_tower_dari_slot() -> void:
	if slot_terpilih and data_slot.get(slot_terpilih) != null:
		var tower = data_slot[slot_terpilih]
		tower.queue_free()
		data_slot[slot_terpilih] = null
		slot_terpilih.modulate = Color.WHITE
	_tutup_popup()

func _tutup_popup() -> void:
	if popup_layer:
		popup_layer.visible = false
	
	# Sembunyikan jangkauan semua tower saat popup ditutup
	for tower in data_slot.values():
		if tower and is_instance_valid(tower):
			tower.tampilkan_jangkauan = false
	
	slot_terpilih = null

# Logika Gelombang & Musuh
func _on_gelombang_berubah(indeks: int, total: int) -> void:
	if wave_info_label:
		wave_info_label.text = "Gelombang %d / %d" % [indeks, total]

func _on_musuh_dibuat(enemy: Node) -> void:
	enemy.sampai_server.connect(_on_musuh_sampai_server)
	enemy.mati.connect(_on_musuh_mati)

func _on_musuh_sampai_server(damage: int) -> void:
	if game_selesai:
		return
	GameState.kurangi_health(damage)
	if GameState.server_health <= 0:
		_picu_kalah()

func _on_musuh_mati(hadiah_xp: int) -> void:
	if game_selesai:
		return
	GameState.tambah_xp(hadiah_xp)

func _on_semua_gelombang_selesai() -> void:
	if game_selesai:
		return
	if GameState.server_health > 0:
		_picu_menang()

func _picu_menang() -> void:
	game_selesai = true
	GameState.hasil_level = "menang"
	if wave_spawner:
		wave_spawner.hentikan_spawn()
	await get_tree().create_timer(1.2).timeout
	get_tree().change_scene_to_file("res://scenes/EndScreen.tscn")

func _picu_kalah() -> void:
	game_selesai = true
	GameState.hasil_level = "kalah"
	if wave_spawner:
		wave_spawner.hentikan_spawn()
	await get_tree().create_timer(0.8).timeout
	get_tree().change_scene_to_file("res://scenes/EndScreen.tscn")

# HUD Updates
func _on_health_berubah(nilai_baru: int) -> void:
	if health_label:
		health_label.text = "Server health %d / 100" % nilai_baru

func _on_xp_berubah(nilai_baru: int) -> void:
	if score_label:
		score_label.text = "Score / XP %d" % nilai_baru

# Navigasi Manual
func _on_menu_pressed() -> void:
	if wave_spawner:
		wave_spawner.hentikan_spawn()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_finish_demo_pressed() -> void:
	if wave_spawner:
		wave_spawner.hentikan_spawn()
	get_tree().change_scene_to_file("res://scenes/EndScreen.tscn")
