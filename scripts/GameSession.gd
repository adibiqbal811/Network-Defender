extends Node2D

## GameSession: Pengendali Sesi Gameplay Utama Network Defender
## Mengintegrasikan Tower (Firewall & IDS seharga 5 Packet dengan 3 Level Upgrade),
## Wave System (Level 1 = 5 Wave, Level 2 = 7 Wave, Level 3 = 8 Wave; tanpa boss),
## serta Menu Popup Seleksi & Upgrade Tower di Slot.

# --- REFERENSI SCENE TOWER, PRAJURIT, & UI ---
@export var scene_firewall: PackedScene = preload("res://scenes/objek/tower/firewall/TowerFirewall.tscn")
@export var scene_ids: PackedScene = preload("res://scenes/objek/tower/ids_ips/TowerIDS.tscn")
@export var scene_ids_ips: PackedScene = preload("res://scenes/objek/tower/ids_ips/TowerIDS_IPS.tscn")
@export var scene_soldier: PackedScene = preload("res://scenes/objek/soldier/Soldier.tscn")
@export var scene_wizard: PackedScene = preload("res://scenes/objek/soldier/Wizard.tscn")
@export var scene_teks_melayang: PackedScene = preload("res://scenes/ui/TeksMelayang.tscn")
@export var scene_game_over: PackedScene = preload("res://scenes/ui/GameOver.tscn")
@export var scene_victory: PackedScene = preload("res://scenes/ui/VictoryScreen.tscn")
@export var scene_pause_menu: PackedScene = preload("res://scenes/ui/PauseMenu.tscn")
@export var scene_dialog: PackedScene = preload("res://scenes/layar/DialogBox.tscn")
@export var scene_panduan_sistem: PackedScene = preload("res://scenes/ui/PanduanSistem.tscn")
@export var scene_map_level1: PackedScene = preload("res://scenes/map/Map_Level1.tscn")
@export var scene_map_level2: PackedScene = preload("res://scenes/map/Map_Level2.tscn")
@export var scene_map_level3: PackedScene = preload("res://scenes/map/Map_Level3.tscn")
@export var scene_item_threat_intel: PackedScene = preload("res://scenes/objek/ItemThreatIntel.tscn")
@export var scene_item_security_patch: PackedScene = preload("res://scenes/objek/ItemSecurityPatch.tscn")

const BIAYA_TOWER: int = 5
const SKALA_VISUAL_LEVEL3: float = 0.70
const SKALA_KARAKTER_LEVEL3: float = 0.65

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var node_jalur: Path2D = null
var layar_game_over: CanvasLayer = null
var layar_victory: CanvasLayer = null
var layar_pause_menu: CanvasLayer = null
var layar_dialog: CanvasLayer = null
var layar_panduan: CanvasLayer = null

# Flag status percakapan awal & panduan
var dialog_awal_selesai: bool = false
var panduan_sistem_selesai: bool = false

# Flag status tutorial phishing & malware
var tutorial_phishing_sudah_muncul: bool = false
var tutorial_phishing_sedang_tampil: bool = false
var tutorial_malware_sudah_muncul: bool = false
var tutorial_malware_sedang_tampil: bool = false
var tutorial_ransomware_sudah_muncul: bool = false
var tutorial_ransomware_sedang_tampil: bool = false
var tutorial_level3_sudah_muncul: bool = false
var tutorial_level3_sedang_tampil: bool = false

@onready var wadah_towers: Node2D = find_child("Towers", true, false)
@onready var lapis_objek: Node2D = find_child("LapisObjek", true, false)
@onready var hud: CanvasLayer = find_child("HUD", true, false)
@onready var wave_spawner: Node = find_child("WaveSpawner", true, false)
@onready var menu_slot: Node2D = find_child("MenuSlot", true, false)

func _ready() -> void:
	if GameState:
		GameState.reset()
		if not GameState.game_over.is_connected(_on_game_over):
			GameState.game_over.connect(_on_game_over)
			
	if scene_game_over:
		layar_game_over = scene_game_over.instantiate() as CanvasLayer
		add_child(layar_game_over)
		
	if scene_victory:
		layar_victory = scene_victory.instantiate() as CanvasLayer
		add_child(layar_victory)
		
	if scene_pause_menu:
		layar_pause_menu = scene_pause_menu.instantiate() as CanvasLayer
		add_child(layar_pause_menu)
		if hud and hud.has_signal("pause_ditekan"):
			hud.pause_ditekan.connect(layar_pause_menu.toggle_pause)
		
	# Inisialisasi Map dinamis sesuai Level saat ini (Level 1 atau Level 2)
	_setup_map_aktif()
		
	call_deferred("_cari_jalur_musuh")
		
	# Hubungkan tombol Start Wave dari HUD ke WaveSpawner
	if hud and hud.has_signal("start_wave_ditekan") and wave_spawner:
		hud.start_wave_ditekan.connect(_on_start_wave_ditekan)
		
	# Hubungkan signal WaveSpawner ke HUD & GameSession
	if wave_spawner:
		if wave_spawner.has_signal("wave_siap"):
			wave_spawner.wave_siap.connect(_on_wave_siap)
		if wave_spawner.has_signal("jeda_wave_countdown"):
			wave_spawner.jeda_wave_countdown.connect(_on_jeda_wave_countdown)
		if wave_spawner.has_signal("wave_dimulai"):
			wave_spawner.wave_dimulai.connect(_on_wave_dimulai)
		if wave_spawner.has_signal("musuh_muncul"):
			wave_spawner.musuh_muncul.connect(_on_musuh_muncul)
		if wave_spawner.has_signal("musuh_tersisa_berubah"):
			wave_spawner.musuh_tersisa_berubah.connect(_on_musuh_tersisa_berubah)
		if wave_spawner.has_signal("wave_selesai"):
			wave_spawner.wave_selesai.connect(_on_wave_selesai)
		if wave_spawner.has_signal("semua_wave_selesai"):
			wave_spawner.semua_wave_selesai.connect(_on_semua_wave_selesai)
			
	# Hubungkan signal dari Menu Popup Seleksi & Upgrade Tower (MenuSlot)
	if menu_slot:
		if not menu_slot.bangun_firewall_diminta.is_connected(_on_bangun_firewall):
			menu_slot.bangun_firewall_diminta.connect(_on_bangun_firewall)
		if not menu_slot.bangun_ids_diminta.is_connected(_on_bangun_ids):
			menu_slot.bangun_ids_diminta.connect(_on_bangun_ids)
		if not menu_slot.bangun_ids_ips_diminta.is_connected(_on_bangun_ids_ips):
			menu_slot.bangun_ids_ips_diminta.connect(_on_bangun_ids_ips)
		if not menu_slot.upgrade_tower_diminta.is_connected(_on_upgrade_tower):
			menu_slot.upgrade_tower_diminta.connect(_on_upgrade_tower)
		if not menu_slot.spawn_prajurit_diminta.is_connected(_on_spawn_prajurit):
			menu_slot.spawn_prajurit_diminta.connect(_on_spawn_prajurit)
		if not menu_slot.jual_tower_diminta.is_connected(_on_jual_tower):
			menu_slot.jual_tower_diminta.connect(_on_jual_tower)
			
	call_deferred("_sambungkan_slot_tower")
	
	# Inisialisasi percakapan dialog awal di dalam arena permainan
	_inisialisasi_dialog_awal()

## Memuat Map secara dinamis sesuai Level yang dipilih (Level 1, 2, atau 3)
func _setup_map_aktif() -> void:
	var level := 1
	if GameState:
		if GameState.level_saat_ini > GameState.level_terbuka:
			GameState.level_saat_ini = GameState.level_terbuka
		GameState.level_saat_ini = clampi(GameState.level_saat_ini, 1, 3)
		level = GameState.level_saat_ini
	var map_bawaan = get_node_or_null("Map_Level1")

	# Level 1 memakai map bawaan yang sudah ada di scene GameSession.
	if level == 1:
		if not map_bawaan and scene_map_level1:
			var map1 = scene_map_level1.instantiate()
			map1.name = "Map_Level1"
			add_child(map1)
			move_child(map1, 0)
		return

	var scene_map: PackedScene = null
	var nama_map := ""
	if level == 2:
		scene_map = scene_map_level2
		nama_map = "Map_Level2"
	elif level == 3:
		scene_map = scene_map_level3
		nama_map = "Map_Level3"

	if map_bawaan:
		remove_child(map_bawaan)
		map_bawaan.queue_free()
	if scene_map:
		var map_lain = scene_map.instantiate()
		map_lain.name = nama_map
		add_child(map_lain)
		move_child(map_lain, 0)

func _cari_jalur_musuh() -> void:
	var nodes = get_tree().get_nodes_in_group("jalur_musuh")
	if nodes.size() > 0:
		node_jalur = nodes[0] as Path2D

func _sambungkan_slot_tower() -> void:
	var slots = get_tree().get_nodes_in_group("slot_tower")
	for s in slots:
		if s.has_signal("slot_diklik"):
			if not s.slot_diklik.is_connected(_on_slot_diklik):
				s.slot_diklik.connect(_on_slot_diklik)

## Menyiapkan overlay percakapan 3 tokoh langsung di atas arena permainan
func _inisialisasi_dialog_awal() -> void:
	var level_aktif: int = GameState.level_saat_ini if GameState else 1

	# ---- LEVEL 3: briefing 3 tokoh tentang ancaman Core Mainframe & Musuh Terakhir ----
	if level_aktif == 3:
		var sudah_ditampilkan: bool = GameState != null and GameState.intro_level3_sudah_ditampilkan
		if not sudah_ditampilkan and _mulai_dialog_level3():
			return
		dialog_awal_selesai = true
		panduan_sistem_selesai = true
		tutorial_phishing_sudah_muncul = true
		tutorial_malware_sudah_muncul = true
		tutorial_ransomware_sudah_muncul = true
		if GameState and GameState.has_method("tandai_malware_muncul"):
			GameState.tandai_malware_muncul()
		_mulai_gameplay_resmi()
		if hud:
			hud.tampilkan_notifikasi("LEVEL 3: CORE MAINFRAME\nPERSIAPKAN PERTAHANAN ANDA!")
		return

	# ---- LEVEL 2: briefing 3 tokoh tentang serangan jenis baru (Malware & Ransomware) ----
	if level_aktif == 2:
		var sudah_ditampilkan: bool = GameState != null and GameState.intro_level2_sudah_ditampilkan
		if not sudah_ditampilkan and _mulai_dialog_level2():
			return
		# Sudah pernah tampil (retry) atau scene dialog tidak tersedia: langsung mulai
		dialog_awal_selesai = true
		panduan_sistem_selesai = true
		tutorial_phishing_sudah_muncul = true
		_mulai_gameplay_resmi()
		if hud:
			hud.tampilkan_notifikasi("LEVEL 2: ZERO-DAY OUTPOST\nPERSIAPKAN PERTAHANAN ANDA!")
		return

	# ---- Intro sudah pernah ditampilkan: lewati intro sepenuhnya ----
	if GameState and GameState.intro_awal_sudah_ditampilkan:
		dialog_awal_selesai = true
		panduan_sistem_selesai = true
		tutorial_phishing_sudah_muncul = true
		_mulai_gameplay_resmi()
		return

	# ---- LEVEL 1: intro penuh (dialog 3 tokoh + panduan sistem) ----
	if not scene_dialog:
		return
		
	layar_dialog = scene_dialog.instantiate() as CanvasLayer
	if not layar_dialog:
		return
		
	add_child(layar_dialog)
	
	# Hentikan/tunda jalannya wave dan gameplay sampai dialog selesai dibaca
	get_tree().paused = true
	
	if layar_dialog.has_signal("dialog_selesai"):
		layar_dialog.dialog_selesai.connect(_on_dialog_awal_selesai)
	else:
		layar_dialog.tree_exited.connect(_on_dialog_awal_selesai)

## Menampilkan dialog briefing Level 3 (Core Mainframe & Musuh Terakhir).
func _mulai_dialog_level3() -> bool:
	if not scene_dialog:
		return false
	layar_dialog = scene_dialog.instantiate() as CanvasLayer
	if not layar_dialog:
		return false
	add_child(layar_dialog)
	get_tree().paused = true
	if layar_dialog.has_signal("dialog_selesai"):
		layar_dialog.dialog_selesai.connect(_on_dialog_level3_selesai)
	else:
		layar_dialog.tree_exited.connect(_on_dialog_level3_selesai)
	return true

func _on_dialog_level3_selesai() -> void:
	dialog_awal_selesai = true
	panduan_sistem_selesai = true
	tutorial_phishing_sudah_muncul = true
	tutorial_malware_sudah_muncul = true
	tutorial_ransomware_sudah_muncul = true
	if GameState:
		GameState.intro_level3_sudah_ditampilkan = true
		if GameState.has_method("tandai_malware_muncul"):
			GameState.tandai_malware_muncul()
	_mulai_gameplay_resmi()
	if hud:
		hud.tampilkan_notifikasi("LEVEL 3: CORE MAINFRAME\nPERSIAPKAN PERTAHANAN ANDA!")

## Menampilkan dialog briefing Level 2. Mengembalikan true bila berhasil ditampilkan.
func _mulai_dialog_level2() -> bool:
	if not scene_dialog:
		return false
	layar_dialog = scene_dialog.instantiate() as CanvasLayer
	if not layar_dialog:
		return false
	add_child(layar_dialog)
	# Tahan jalannya wave dan gameplay sampai percakapan selesai dibaca
	get_tree().paused = true
	if layar_dialog.has_signal("dialog_selesai"):
		layar_dialog.dialog_selesai.connect(_on_dialog_level2_selesai)
	else:
		layar_dialog.tree_exited.connect(_on_dialog_level2_selesai)
	return true

func _on_dialog_level2_selesai() -> void:
	dialog_awal_selesai = true
	panduan_sistem_selesai = true # Level 2 tidak memutar panduan sistem penuh lagi
	tutorial_phishing_sudah_muncul = true # Phishing sudah dikenalkan di Level 1
	if GameState:
		GameState.intro_level2_sudah_ditampilkan = true
	_mulai_gameplay_resmi()
	if hud:
		hud.tampilkan_notifikasi("LEVEL 2: ZERO-DAY OUTPOST\nSERANGAN JENIS BARU TERDETEKSI!")

func _on_dialog_awal_selesai() -> void:
	dialog_awal_selesai = true
	# Setelah dialog briefing selesai, tampilkan pengenalan lengkap seluruh Tower, Pasukan, Wizard, dan Musuh
	_tampilkan_panduan_sistem()

func _tampilkan_panduan_sistem() -> void:
	if not scene_panduan_sistem:
		_mulai_gameplay_resmi()
		return
		
	layar_panduan = scene_panduan_sistem.instantiate() as CanvasLayer
	if not layar_panduan:
		_mulai_gameplay_resmi()
		return
		
	add_child(layar_panduan)
	
	# Pastikan game tetap di-pause saat membaca panduan unit & musuh
	get_tree().paused = true
	
	if layar_panduan.has_signal("panduan_selesai"):
		layar_panduan.panduan_selesai.connect(_on_panduan_sistem_selesai)
	else:
		layar_panduan.tree_exited.connect(_on_panduan_sistem_selesai)

func _on_panduan_sistem_selesai() -> void:
	panduan_sistem_selesai = true
	tutorial_phishing_sudah_muncul = true # Sudah diperkenalkan dalam panduan sistem
	_mulai_gameplay_resmi()

func _mulai_gameplay_resmi() -> void:
	get_tree().paused = false
	
	# Tandai intro sudah ditampilkan agar tidak muncul lagi pada retry dalam sesi yang sama
	if GameState:
		GameState.intro_awal_sudah_ditampilkan = true
	
	# Mulai persiapan wave 1 secara resmi setelah pemain menyelesaikan percakapan & panduan
	if wave_spawner and wave_spawner.has_method("mulai_jeda_menuju_wave"):
		var jeda: float = wave_spawner.jeda_persiapan_awal if "jeda_persiapan_awal" in wave_spawner else 4.0
		wave_spawner.mulai_jeda_menuju_wave(1, jeda)

## Menangani klik pada slot tower -> Memunculkan menu pilihan tower
func _on_slot_diklik(slot: Node2D) -> void:
	if menu_slot:
		menu_slot.buka_pada_slot(slot)

## Membangun Firewall Tower seharga 5 Data Packet
func _on_bangun_firewall(slot: Node2D) -> void:
	if not slot or not scene_firewall:
		return
	_pasang_tower_di_slot(slot, scene_firewall)

## Membangun Antivirus Tower seharga 5 Data Packet
func _on_bangun_ids(slot: Node2D) -> void:
	if not slot or not scene_ids:
		return
	_pasang_tower_di_slot(slot, scene_ids)

## Membangun IDS/IPS Tower seharga 5 Data Packet
func _on_bangun_ids_ips(slot: Node2D) -> void:
	if not slot or not scene_ids_ips:
		return
	_pasang_tower_di_slot(slot, scene_ids_ips)

func _pasang_tower_di_slot(slot: Node2D, scene_tower: PackedScene) -> void:
	var tower = scene_tower.instantiate() as Node2D
	if not tower:
		return

	if GameState and GameState.level_saat_ini == 3:
		var skala_kecil := Vector2(SKALA_VISUAL_LEVEL3, SKALA_VISUAL_LEVEL3)
		tower.scale = skala_kecil
		if "skala_dasar_visual" in tower:
			tower.skala_dasar_visual = skala_kecil
		
	# Penempatan presisi tepat di koordinat slot
	tower.global_position = slot.global_position
	if "slot_induk" in tower:
		tower.slot_induk = slot
	if wadah_towers:
		wadah_towers.add_child(tower)
	elif lapis_objek:
		lapis_objek.add_child(tower)
	else:
		add_child(tower)
		
	slot.terisi = true
	slot.punya_tower = true
	slot.set("tower_terpasang", tower)
	
	# Pasang listener klik pada tower agar membuka menu upgrade/jual
	_sambungkan_klik_pada_tower(tower, slot)

func _sambungkan_klik_pada_tower(tower: Node2D, slot: Node2D) -> void:
	var area = tower.find_child("AreaJangkauan", true, false) as Area2D
	if area:
		area.input_event.connect(func(_vp: Node, event: InputEvent, _shape: int):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				if menu_slot:
					menu_slot.buka_pada_slot(slot)
		)

func _on_upgrade_tower(tower: Node2D) -> void:
	if hud:
		var t_name = tower.get("tower_name") if "tower_name" in tower else "Tower"
		var t_lvl = tower.get("level") if "level" in tower else 1
		hud.tampilkan_notifikasi("%s BERHASIL DI-UPGRADE KE LEVEL %d!" % [t_name.to_upper(), t_lvl])

## Memanggil Prajurit / Wizard seharga 1 Data Packet:
## - Tower Firewall: Mengerahkan Cyber Guard (Prajurit Melee)
## - Tower Antivirus: Mengerahkan Fire Wizard (Penyihir Ranged Magic)
## - Tower IDS/IPS: Belum memiliki prajurit
## Muncul di kaki tower dan berjalan mulus ke jalur terdekat dekat tower (khusus tower tengah: jalur atas)
func _on_spawn_prajurit(tower: Node2D, slot: Node2D) -> void:
	var t_type = tower.get("tower_type") if (tower and "tower_type" in tower) else ""
	var is_ids_ips: bool = (t_type == "IDS_IPS" or t_type == "IDS/IPS")
	if is_ids_ips:
		if hud and hud.has_method("tampilkan_notifikasi"):
			hud.tampilkan_notifikasi("⚠️ Tower IDS/IPS belum memiliki prajurit!")
		return

	if tower and tower.has_method("can_spawn_prajurit"):
		if not tower.can_spawn_prajurit():
			if hud and hud.has_method("tampilkan_notifikasi"):
				hud.tampilkan_notifikasi("⚠️ KAPASITAS MAKSIMAL: Tower ini sudah mencapai batas 7 prajurit!")
			return

	var is_wizard: bool = (t_type == "IDS" or t_type == "ANTIVIRUS")
	
	var scene_prajurit: PackedScene = null
	if is_wizard:
		scene_prajurit = scene_wizard if scene_wizard else scene_soldier
	else:
		scene_prajurit = scene_soldier
	if not scene_prajurit:
		return
		
	var unit = scene_prajurit.instantiate() as Node2D
	if not unit:
		return
		
	var pos_tower = Vector2.ZERO
	if tower and is_instance_valid(tower):
		pos_tower = tower.global_position
	elif slot and is_instance_valid(slot):
		pos_tower = slot.global_position
		
	# Daftarkan prajurit ke tower induk untuk membatasi maksimal 7 prajurit per tower
	if tower and tower.has_method("daftarkan_prajurit"):
		tower.daftarkan_prajurit(unit)
		
	# Titik awal spawn di sekitar kaki tower (sedikit berpencar agar tidak bertumpuk)
	var spawn_offset = Vector2(randf_range(-16.0, 16.0), randf_range(6.0, 16.0))
	var pos_awal = pos_tower + spawn_offset
		
	# Cari titik patroli terdekat di jalur musuh (sesuai posisi tower)
	var titik_patroli_dasar = cari_titik_patroli_tower(pos_tower)
	
	# Hitung posisi formasi berpencar di jalur agar prajurit/wizard tidak bertumpuk di satu tempat!
	var target_pos = hitung_posisi_berpencar(titik_patroli_dasar)
		
	unit.global_position = pos_awal
	if GameState and GameState.level_saat_ini == 3:
		unit.scale = Vector2(SKALA_KARAKTER_LEVEL3, SKALA_KARAKTER_LEVEL3)
	if "home_position" in unit:
		unit.home_position = target_pos
	if "sudah_di_jalur" in unit:
		unit.sudah_di_jalur = false
	if "current_state" in unit:
		unit.current_state = 3 # RETURN_TO_POST

	# Masukkan ke wadah Prajurit
	var wadah = find_child("Prajurit", true, false)
	if wadah:
		wadah.add_child(unit)
	elif lapis_objek:
		lapis_objek.add_child(unit)
	else:
		add_child(unit)

	# Update status prajurit di HUD
	_perbarui_hud_prajurit()
	unit.tree_exited.connect(func(): call_deferred("_perbarui_hud_prajurit"))

	# Animasi spawn halus: fade-in cyber glow & sprite pop-in
	var sp = unit.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if is_wizard:
		unit.modulate = Color(2.5, 1.4, 0.4, 0.0) # Glow api hangat
	else:
		unit.modulate = Color(1.5, 2.2, 3.0, 0.0) # Glow cyber biru
		
	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(unit, "modulate", Color.WHITE, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if sp:
		var target_scale = sp.scale
		sp.scale = target_scale * 0.2
		tw.tween_property(sp, "scale", target_scale, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	
	# Teks melayang informatif di atas tower
	var jumlah_saat_ini = tower.get_jumlah_prajurit_hidup() if (tower and tower.has_method("get_jumlah_prajurit_hidup")) else 1
	if scene_teks_melayang:
		var teks = scene_teks_melayang.instantiate() as Node2D
		teks.global_position = pos_awal + Vector2(0, -60)
		get_tree().current_scene.add_child(teks)
		if teks.has_method("set_teks"):
			if is_wizard:
				teks.set_teks("+1 Fire Wizard (%d/7)" % jumlah_saat_ini, Color(1.0, 0.65, 0.25))
			else:
				teks.set_teks("+1 Cyber Guard (%d/7)" % jumlah_saat_ini, Color(0.35, 1.0, 0.6))
			
	if hud and hud.has_method("tampilkan_notifikasi"):
		if is_wizard:
			hud.tampilkan_notifikasi("🧙 FIRE WIZARD DIKERAHKAN! (%d/7 Unit Tower Ini)" % jumlah_saat_ini)
		else:
			hud.tampilkan_notifikasi("🛡️ CYBER GUARD DIKERAHKAN! (%d/7 Unit Tower Ini)" % jumlah_saat_ini)

func _perbarui_hud_prajurit() -> void:
	# Guard: fungsi ini bisa dipanggil deferred dari sinyal tree_exited prajurit.
	# Saat scene dibongkar (ganti level), node sudah keluar dari tree sehingga
	# get_tree() bernilai null -> get_nodes_in_group akan crash.
	if not hud or not is_inside_tree():
		return
	var tree := get_tree()
	if not tree:
		return
	var prajurit_nodes = tree.get_nodes_in_group("prajurit")
	var hidup = 0
	for p in prajurit_nodes:
		if is_instance_valid(p) and not bool(p.get("sudah_mati")):
			hidup += 1
	var towers = tree.get_nodes_in_group("tower")
	var total_slot = maxi(1, towers.size()) * 7
	if hud.has_method("set_prajurit_status"):
		hud.set_prajurit_status(hidup, total_slot)

## Menentukan pos jaga prajurit di jalur yang dekat dengan towernya
## Untuk tower bagian tengah (diapit 2 jalur), prajurit ditempatkan di jalur bagian atasnya!
func cari_titik_patroli_tower(pos_tower: Vector2) -> Vector2:
	var semua_jalur = get_tree().get_nodes_in_group("jalur_musuh")
	if semua_jalur.size() > 0:
		var titik_terbaik = Vector2.ZERO
		var jarak_terpendek = 999999.0
		for j in semua_jalur:
			if j is Path2D and j.curve:
				var probe_pos = pos_tower
				if GameState and GameState.level_saat_ini == 1:
					probe_pos += Vector2(0, -35.0)
				var pos_lokal = j.to_local(probe_pos)
				var titik_lokal = j.curve.get_closest_point(pos_lokal)
				var titik_global = j.to_global(titik_lokal)
				var dist = pos_tower.distance_to(titik_global)
				if dist < jarak_terpendek:
					jarak_terpendek = dist
					titik_terbaik = titik_global
		if jarak_terpendek < 999990.0:
			return titik_terbaik
			
	if node_jalur and node_jalur.curve:
		var probe_pos = pos_tower + Vector2(0, -35.0)
		var pos_lokal = node_jalur.to_local(probe_pos)
		var titik_lokal = node_jalur.curve.get_closest_point(pos_lokal)
		return node_jalur.to_global(titik_lokal)
		
	# Koordinat fallback jika node_jalur belum aktif
	var target_x = pos_tower.x
	var target_y = pos_tower.y
	if pos_tower.y < 110.0:
		target_y = 150.0
	elif pos_tower.y >= 110.0 and pos_tower.y < 300.0:
		target_y = 150.0
	elif pos_tower.x < 200.0:
		target_x = 240.0
	elif pos_tower.y >= 300.0 and pos_tower.y < 500.0:
		target_y = 340.0 # Tower tengah: jalur atas!
	else:
		target_y = 530.0
	return Vector2(target_x, target_y)

## Menghitung posisi formasi berpencar di jalur agar prajurit/wizard tidak bertumpuk di satu tempat
func hitung_posisi_berpencar(titik_dasar: Vector2) -> Vector2:
	var wadah = find_child("Prajurit", true, false)
	var prajurit_terdekat: Array[Node2D] = []
	var daftar = wadah.get_children() if wadah else (lapis_objek.get_children() if lapis_objek else [])
	
	for n in daftar:
		var p = n as Node2D
		if p and is_instance_valid(p) and p.is_in_group("prajurit"):
			if "current_state" in p and p.current_state == 4: # DEAD
				continue
			if "sudah_mati" in p and p.sudah_mati:
				continue
			var pos_jaga = p.get("home_position") if "home_position" in p else p.global_position
			if titik_dasar.distance_to(pos_jaga) <= 160.0:
				prajurit_terdekat.append(p)

	# Formasi berpencar strategis menyebar rapi di sepanjang dan sekitar jalur
	const OFFSETS_FORMASI: Array[Vector2] = [
		Vector2(0.0, 0.0),        # Slot 0: Tengah
		Vector2(-42.0, -14.0),    # Slot 1: Kiri Atas
		Vector2(42.0, 14.0),      # Slot 2: Kanan Bawah
		Vector2(-38.0, 16.0),     # Slot 3: Kiri Bawah
		Vector2(38.0, -14.0),     # Slot 4: Kanan Atas
		Vector2(-78.0, -4.0),     # Slot 5: Kiri Luar
		Vector2(78.0, 4.0),       # Slot 6: Kanan Luar
		Vector2(-18.0, -20.0),    # Slot 7: Atas Dekat
		Vector2(18.0, 20.0),      # Slot 8: Bawah Dekat
		Vector2(-110.0, 0.0),     # Slot 9: Jangkauan Kiri Jauh
		Vector2(110.0, 0.0),      # Slot 10: Jangkauan Kanan Jauh
		Vector2(-58.0, -22.0),    # Slot 11: Kiri Atas Luar
		Vector2(58.0, 22.0),      # Slot 12: Kanan Bawah Luar
	]

	# Cari slot formasi pertama yang belum ditempati (radius deteksi 25px)
	for off in OFFSETS_FORMASI:
		var kandidat = titik_dasar + off
		var sudah_ditempati = false
		for p in prajurit_terdekat:
			var pos_jaga = p.get("home_position") if "home_position" in p else p.global_position
			if kandidat.distance_to(pos_jaga) < 25.0:
				sudah_ditempati = true
				break
		if not sudah_ditempati:
			var jitter = Vector2(randf_range(-4.0, 4.0), randf_range(-3.0, 3.0))
			return kandidat + jitter

	# Fallback jika prajurit sangat banyak: buat posisi acak meluas di area patroli
	var off_acak = Vector2(randf_range(-90.0, 90.0), randf_range(-22.0, 22.0))
	return titik_dasar + off_acak

func _on_jual_tower(_tower: Node2D, _slot: Node2D) -> void:
	if hud:
		hud.tampilkan_notifikasi("TOWER BERHASIL DIJUAL! PACKET DIKEMBALIKAN.")

func _on_start_wave_ditekan() -> void:
	# Gelombang musuh berjalan 100% otomatis dengan jeda, tidak bisa ditekan manual
	pass

func _on_jeda_wave_countdown(detik_sisa: int, nomor: int) -> void:
	if hud and hud.has_method("set_status_jeda_wave"):
		hud.set_status_jeda_wave(detik_sisa, nomor)

func _on_wave_siap(nomor: int) -> void:
	if hud:
		hud.set_wave(nomor)
		hud.set_status_start_wave(false, nomor)
		var total_target = wave_spawner.hitung_total_musuh_wave(nomor) if wave_spawner else (10 + (nomor - 1) * 5)
		var maks = wave_spawner.get_maks_wave() if wave_spawner and wave_spawner.has_method("get_maks_wave") else 5
		if nomor == maks:
			hud.tampilkan_notifikasi("⚠️ PERINGATAN: GELOMBANG TERAKHIR (WAVE %d)!\n%d MUSUH TEBAL AKAN MENYERBU!" % [nomor, total_target])
		else:
			hud.tampilkan_notifikasi("GELOMBANG %d SEGERA TIBA! (%d MUSUH)\nPERSIAPKAN PERTAHANAN!" % [nomor, total_target])

func _on_wave_dimulai(nomor: int, total_musuh: int) -> void:
	if GameState and GameState.has_method("set_gelombang"):
		GameState.set_gelombang(nomor)
	if hud:
		hud.set_wave(nomor)
		hud.set_musuh_tersisa(total_musuh, total_musuh)
		hud.set_status_start_wave(true, nomor)
		var maks = wave_spawner.get_maks_wave() if wave_spawner and wave_spawner.has_method("get_maks_wave") else 5
		if nomor == maks:
			hud.tampilkan_notifikasi("🔥 FINAL RUSH DIMULAI! %d MUSUH TEBAL!" % total_musuh)
		else:
			hud.tampilkan_notifikasi("GELOMBANG %d DIMULAI! (%d MUSUH)" % [nomor, total_musuh])

func _on_musuh_tersisa_berubah(sisa: int, total: int) -> void:
	if hud:
		hud.set_musuh_tersisa(sisa, total)

func _on_wave_selesai(nomor: int) -> void:
	if hud:
		var maks = wave_spawner.get_maks_wave() if wave_spawner and wave_spawner.has_method("get_maks_wave") else 5
		if nomor < maks:
			hud.tampilkan_notifikasi("GELOMBANG %d BERHASIL DITAHAN!\nPERSIAPKAN PERTAHANAN!" % nomor)
			hud.set_status_start_wave(false, nomor + 1)

func _on_semua_wave_selesai() -> void:
	# 1. Hentikan spawner secara tuntas
	if wave_spawner and wave_spawner.has_method("_on_server_down"):
		wave_spawner._on_server_down()
		
	var item_spawner = find_child("ItemSpawner", true, false)
	if item_spawner and item_spawner.has_method("_on_server_down"):
		item_spawner._on_server_down()
		
	# 2. Catat dan hitung skor bintang kemenangan di GameState
	var no_level = GameState.level_saat_ini if GameState else 1
	var sisa_nyawa = GameState.nyawa if GameState else 5
	var sisa_packet = GameState.data_packet if GameState else 20
	var bintang = 3
	if GameState and GameState.has_method("selesaikan_level"):
		bintang = GameState.selesaikan_level(no_level, sisa_nyawa)
		
	# 3. Tampilkan notifikasi di HUD
	if hud:
		hud.tampilkan_notifikasi("🏆 VICTORY! SELURUH GELOMBANG DITAHAN!\nSISTEM SERVER 100% AMAN!")
		
	# 4. Berikan jeda sejenak (0.6 detik) sebelum modal kemenangan muncul
	get_tree().create_timer(0.6).timeout.connect(func():
		var tree = get_tree() if is_inside_tree() else Engine.get_main_loop() as SceneTree
		if tree:
			tree.paused = true
			
		var audio_mgr = tree.root.get_node_or_null("AudioManager") if tree and tree.root else null
		if audio_mgr and audio_mgr.has_method("redam_musik"):
			audio_mgr.redam_musik(true, 0.4)
			
		if layar_victory and layar_victory.has_method("tampilkan"):
			layar_victory.tampilkan({
				"level": no_level,
				"bintang": bintang,
				"nyawa": sisa_nyawa,
				"packet": sisa_packet
			})
	)

## Menangani Game Over saat nyawa server habis (0)
func _on_game_over(info: Dictionary) -> void:
	# 1. Hentikan spawner gelombang dan item secara eksplisit
	if wave_spawner and wave_spawner.has_method("_on_server_down"):
		wave_spawner._on_server_down()
		
	var item_spawner = find_child("ItemSpawner", true, false)
	if item_spawner and item_spawner.has_method("_on_server_down"):
		item_spawner._on_server_down()
		
	# 2. Hentikan total seluruh gameplay (musuh berhenti, peluru berhenti, tower berhenti, timer berhenti)
	var tree = get_tree() if is_inside_tree() else Engine.get_main_loop() as SceneTree
	if tree:
		tree.paused = true
	
	# 3. Tampilkan layar Game Over interaktif di atas permainan & redam musik latar
	var audio_mgr = tree.root.get_node_or_null("AudioManager") if tree and tree.root else null
	if audio_mgr and audio_mgr.has_method("redam_musik"):
		audio_mgr.redam_musik(true, 0.4)
		
	if layar_game_over and layar_game_over.has_method("tampilkan"):
		layar_game_over.tampilkan(info)

## ==================================================
## SISTEM TUTORIAL MUSUH (PHISHING, MALWARE & RANSOMWARE)
## ==================================================

func _on_musuh_muncul(musuh: Node2D, _ke: int, _dari: int) -> void:
	if musuh == null or not is_instance_valid(musuh):
		return

	# Fragmen intel & Security Patch dijatuhkan di Level 2 dan Level 3.
	if GameState and GameState.level_saat_ini >= 2 and musuh.has_signal("enemy_died"):
		if not musuh.enemy_died.is_connected(_on_musuh_mati_drop_intel):
			musuh.enemy_died.connect(_on_musuh_mati_drop_intel)
		
	# 0. Begitu Malware muncul, buka kunci pembangunan Tower Antivirus!
	if musuh_is_malware(musuh) and GameState and GameState.has_method("tandai_malware_muncul"):
		GameState.tandai_malware_muncul()
		
	# Khusus Level 3: Bebas dari tutorial phishing/malware/ransomware.
	# Hanya memunculkan tutorial Brute Force & SQL Injection serta pembukaan Tower IDS/IPS di Wave 3!
	if GameState and GameState.level_saat_ini == 3:
		if not tutorial_level3_sudah_muncul and not tutorial_level3_sedang_tampil:
			if musuh_is_brute_force(musuh) or musuh_is_sql_injection(musuh):
				tutorial_level3_sudah_muncul = true
				await get_tree().process_frame
				if is_instance_valid(musuh):
					_tampilkan_tutorial_level3()
				return
		return
		
	# 1. Tutorial Phishing (Pertama kali muncul di Level 1)
	if not tutorial_phishing_sudah_muncul and not tutorial_phishing_sedang_tampil:
		if musuh_is_phishing(musuh):
			tutorial_phishing_sudah_muncul = true
			await get_tree().process_frame
			if is_instance_valid(musuh):
				_tampilkan_tutorial_phishing()
			return
			
	# 2. Tutorial Malware (Pertama kali muncul di Level 2 Wave 2)
	if not tutorial_malware_sudah_muncul and not tutorial_malware_sedang_tampil:
		if musuh_is_malware(musuh):
			tutorial_malware_sudah_muncul = true
			await get_tree().process_frame
			if is_instance_valid(musuh):
				_tampilkan_tutorial_malware()
			return
			
	# 3. Tutorial Ransomware (Pertama kali muncul di Level 2 Wave 3)
	if not tutorial_ransomware_sudah_muncul and not tutorial_ransomware_sedang_tampil:
		if musuh_is_ransomware(musuh):
			tutorial_ransomware_sudah_muncul = true
			await get_tree().process_frame
			if is_instance_valid(musuh):
				_tampilkan_tutorial_ransomware()
			return

func _on_musuh_mati_drop_intel(musuh: Node2D) -> void:
	if not GameState or GameState.level_saat_ini < 2 or not is_instance_valid(musuh):
		return

	var is_level3: bool = GameState.level_saat_ini >= 3
	var is_heavy := musuh_is_ransomware(musuh) or musuh_is_brute_force(musuh) or musuh_is_sql_injection(musuh)
	var is_valid_enemy := is_heavy or musuh_is_malware(musuh) or (is_level3 and (musuh_is_phishing(musuh) or musuh_is_ddos(musuh)))
	if not is_valid_enemy:
		return

	var posisi_drop := musuh.global_position
	var peluang_patch := 0.20 if is_heavy else (0.10 if is_level3 else 0.0)
	if randf() < peluang_patch:
		_spawn_collectible(scene_item_security_patch, posisi_drop + Vector2(20.0, -8.0))

	var peluang_intel := 0.35 if is_heavy else 0.25
	if randf() < peluang_intel:
		var offset_intel := Vector2(-20.0, -8.0) if is_heavy else Vector2.ZERO
		_spawn_collectible(scene_item_threat_intel, posisi_drop + offset_intel)

func _spawn_collectible(scene: PackedScene, posisi: Vector2) -> void:
	if not scene:
		return
	var item := scene.instantiate() as Node2D
	if not item:
		return
	var wadah_item := find_child("Item", true, false)
	if not wadah_item:
		wadah_item = lapis_objek if lapis_objek else self
	wadah_item.add_child(item)
	item.global_position = posisi

func musuh_is_phishing(musuh: Node) -> bool:
	if not musuh or not is_instance_valid(musuh):
		return false
	if "enemy_type" in musuh and musuh.enemy_type == "PHISHING":
		return true
	if "attack_type" in musuh and musuh.attack_type == "PHISHING":
		return true
	if "phishing" in musuh.name.to_lower():
		return true
	return false

func musuh_is_ddos(musuh: Node) -> bool:
	if not musuh or not is_instance_valid(musuh):
		return false
	if "enemy_type" in musuh and musuh.enemy_type == "DDOS":
		return true
	if "attack_type" in musuh and musuh.attack_type == "DDOS":
		return true
	if "ddos" in musuh.name.to_lower():
		return true
	return false

func musuh_is_malware(musuh: Node) -> bool:
	if not musuh or not is_instance_valid(musuh):
		return false
	if "enemy_type" in musuh and musuh.enemy_type == "MALWARE":
		return true
	if "attack_type" in musuh and musuh.attack_type == "MALWARE":
		return true
	if "malware" in musuh.name.to_lower():
		return true
	return false

func musuh_is_ransomware(musuh: Node) -> bool:
	if not musuh or not is_instance_valid(musuh):
		return false
	if "enemy_type" in musuh and musuh.enemy_type == "RANSOMWARE":
		return true
	if "attack_type" in musuh and musuh.attack_type == "RANSOMWARE":
		return true
	if "ransomware" in musuh.name.to_lower():
		return true
	return false

func musuh_is_brute_force(musuh: Node) -> bool:
	if not musuh or not is_instance_valid(musuh):
		return false
	if "enemy_type" in musuh and musuh.enemy_type == "BRUTE_FORCE":
		return true
	if "attack_type" in musuh and musuh.attack_type == "BRUTE_FORCE":
		return true
	if "brute" in musuh.name.to_lower():
		return true
	return false

func musuh_is_sql_injection(musuh: Node) -> bool:
	if not musuh or not is_instance_valid(musuh):
		return false
	if "enemy_type" in musuh and musuh.enemy_type == "SQL_INJECTION":
		return true
	if "attack_type" in musuh and musuh.attack_type == "SQL_INJECTION":
		return true
	if "sql" in musuh.name.to_lower():
		return true
	return false

func _tampilkan_tutorial_phishing() -> void:
	if tutorial_phishing_sedang_tampil or get_tree().paused:
		return
	tutorial_phishing_sedang_tampil = true
	get_tree().paused = true
	
	var path_tut := "res://scenes/ui/TutorialPhishing.tscn"
	if not ResourceLoader.exists(path_tut):
		get_tree().paused = false
		tutorial_phishing_sedang_tampil = false
		return
		
	var scene_tut := load(path_tut) as PackedScene
	var tut := scene_tut.instantiate()
	add_child(tut)
	
	await tut.tutorial_finished
	
	tutorial_phishing_sedang_tampil = false
	get_tree().paused = false

func _tampilkan_tutorial_malware() -> void:
	if tutorial_malware_sedang_tampil or get_tree().paused:
		return
	tutorial_malware_sedang_tampil = true
	get_tree().paused = true
	
	var path_tut := "res://scenes/ui/TutorialMalware.tscn"
	if not ResourceLoader.exists(path_tut):
		get_tree().paused = false
		tutorial_malware_sedang_tampil = false
		return
		
	var scene_tut := load(path_tut) as PackedScene
	var tut := scene_tut.instantiate()
	add_child(tut)
	
	await tut.tutorial_finished
	
	tutorial_malware_sedang_tampil = false
	get_tree().paused = false

func _tampilkan_tutorial_ransomware() -> void:
	if tutorial_ransomware_sedang_tampil or get_tree().paused:
		return
	tutorial_ransomware_sedang_tampil = true
	get_tree().paused = true
	
	var path_tut := "res://scenes/ui/TutorialRansomware.tscn"
	if not ResourceLoader.exists(path_tut):
		get_tree().paused = false
		tutorial_ransomware_sedang_tampil = false
		return
		
	var scene_tut := load(path_tut) as PackedScene
	var tut := scene_tut.instantiate()
	add_child(tut)
	
	await tut.tutorial_finished
	
	tutorial_ransomware_sedang_tampil = false
	get_tree().paused = false

func _tampilkan_tutorial_level3() -> void:
	if tutorial_level3_sedang_tampil or get_tree().paused:
		return
	tutorial_level3_sedang_tampil = true
	get_tree().paused = true
	
	var path_tut := "res://scenes/ui/TutorialBruteForceSql.tscn"
	if not ResourceLoader.exists(path_tut):
		get_tree().paused = false
		tutorial_level3_sedang_tampil = false
		if GameState and GameState.has_method("buka_kunci_ids_ips"):
			GameState.buka_kunci_ids_ips()
		return
		
	var scene_tut := load(path_tut) as PackedScene
	var tut := scene_tut.instantiate()
	add_child(tut)
	
	await tut.tutorial_finished
	
	# Buka kunci pembangunan Tower IDS / IPS
	if GameState and GameState.has_method("buka_kunci_ids_ips"):
		GameState.buka_kunci_ids_ips()
		
	tutorial_level3_sedang_tampil = false
	get_tree().paused = false
	
	if hud and hud.has_method("tampilkan_notifikasi"):
		hud.tampilkan_notifikasi("⚡ TOWER IDS / IPS RESMI TERBUKA!\nGunakan untuk menumpas Brute Force & SQL Injection!")
