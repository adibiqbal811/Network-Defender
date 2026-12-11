extends CanvasLayer

## VictoryScreen: Layar Kemenangan Interaktif Network Defender
## Menampilkan Animasi Pop-up Kemenangan, Animasi Bintang (1-3 ⭐),
## Rangkuman Statistik Pertahanan, dan Akses Langsung ke Level Selanjutnya.

const TEX_STAR_GOLD: Texture2D = preload("res://assets/ui/star_gold.svg")
const TEX_STAR_EMPTY: Texture2D = preload("res://assets/ui/star_empty.svg")

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

@onready var latar_belakang: ColorRect = $LatarBelakang
@onready var panel_kotak: PanelContainer = $PusatKotak/PanelKotak
@onready var label_judul_level: Label = find_child("LabelJudulLevel", true, false)
@onready var label_rating: Label = find_child("LabelRating", true, false)
@onready var label_nyawa: Label = find_child("LabelNyawa", true, false)
@onready var label_packet: Label = find_child("LabelPacket", true, false)

@onready var bintang_1: TextureRect = find_child("Bintang1", true, false)
@onready var bintang_2: TextureRect = find_child("Bintang2", true, false)
@onready var bintang_3: TextureRect = find_child("Bintang3", true, false)

@onready var btn_level_selanjutnya: Button = find_child("TombolLevelSelanjutnya", true, false)
@onready var btn_main_lagi: Button = find_child("TombolMainLagi", true, false)
@onready var btn_pilih_level: Button = find_child("TombolPilihLevel", true, false)
@onready var btn_menu_utama: Button = find_child("TombolMenuUtama", true, false)

var nomor_level_selesai: int = 1
var jumlah_bintang_didapat: int = 3

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	
	if btn_level_selanjutnya and not btn_level_selanjutnya.pressed.is_connected(_on_level_selanjutnya_pressed):
		btn_level_selanjutnya.pressed.connect(_on_level_selanjutnya_pressed)
		_setup_button_hover(btn_level_selanjutnya, true)
		
	if btn_main_lagi and not btn_main_lagi.pressed.is_connected(_on_main_lagi_pressed):
		btn_main_lagi.pressed.connect(_on_main_lagi_pressed)
		_setup_button_hover(btn_main_lagi, false)
		
	if btn_pilih_level and not btn_pilih_level.pressed.is_connected(_on_pilih_level_pressed):
		btn_pilih_level.pressed.connect(_on_pilih_level_pressed)
		_setup_button_hover(btn_pilih_level, false)
		
	if btn_menu_utama and not btn_menu_utama.pressed.is_connected(_on_menu_utama_pressed):
		btn_menu_utama.pressed.connect(_on_menu_utama_pressed)
		_setup_button_hover(btn_menu_utama, false)

## Membuka modal kemenangan dengan animasi pop-up & sekuens bintang
func tampilkan(info: Dictionary = {}) -> void:
	nomor_level_selesai = info.get("level", 1)
	jumlah_bintang_didapat = info.get("bintang", 3)
	var sisa_nyawa = info.get("nyawa", 5)
	var sisa_packet = info.get("packet", 20)
	
	# Jaring pengaman: begitu modal kemenangan tampil, level berikutnya dipastikan
	# terbuka. Dengan ini tombol "Lanjut" maupun "Pilih Level" selalu bisa
	# mengakses level berikutnya, baik hasilnya bintang 1, 2, maupun 3.
	_pastikan_level_selanjutnya_terbuka()
	
	# Nama Level
	var nama_level = "ICE FOREST"
	match nomor_level_selesai:
		1: nama_level = "ICE FOREST"
		2: nama_level = "ZERO-DAY OUTPOST"
		3: nama_level = "CORE MAINFRAME"
		
	if label_judul_level:
		label_judul_level.text = "LEVEL %d: %s AMAN!" % [nomor_level_selesai, nama_level]
		
	if label_nyawa:
		label_nyawa.text = "%d / 5" % sisa_nyawa
		
	if label_packet:
		label_packet.text = "%d Packet" % sisa_packet
		
	# Teks Rating
	if label_rating:
		match jumlah_bintang_didapat:
			3:
				label_rating.text = "★★★ PERFECT DEFENSE! ★★★"
				label_rating.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
			2:
				label_rating.text = "★★ GREAT DEFENSE! ★★"
				label_rating.add_theme_color_override("font_color", Color(0.4, 0.9, 1.0))
			_:
				label_rating.text = "★ MISSION ACCOMPLISHED! ★"
				label_rating.add_theme_color_override("font_color", Color(0.3, 1.0, 0.6))
				
	# Tombol Level Selanjutnya
	if btn_level_selanjutnya:
		if nomor_level_selesai < 3:
			btn_level_selanjutnya.text = "▶  LEVEL %d SELANJUTNYA" % (nomor_level_selesai + 1)
			btn_level_selanjutnya.visible = true
		else:
			btn_level_selanjutnya.text = "🏆  SELAMAT! ANDA TAMAT"
			btn_level_selanjutnya.visible = true
			
	# Reset bintang ke kondisi awal sebelum animasi
	var daftar_bintang = [bintang_1, bintang_2, bintang_3]
	for b in daftar_bintang:
		if b:
			b.texture = TEX_STAR_EMPTY
			b.scale = Vector2.ZERO
			b.pivot_offset = b.size / 2.0
			
	visible = true
	
	# 1. Animasi Pop-up Panel Kotak & Backdrop
	if panel_kotak and latar_belakang:
		latar_belakang.modulate.a = 0.0
		panel_kotak.pivot_offset = panel_kotak.size / 2.0
		panel_kotak.scale = Vector2(0.75, 0.75)
		
		var tw_modal = create_tween().set_parallel(true)
		tw_modal.tween_property(latar_belakang, "modulate:a", 1.0, 0.25)
		tw_modal.tween_property(panel_kotak, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
	# 2. Sekuens Animasi Muncul Bintang Satu Per Satu
	_animasikan_bintang_sekuensial()

func _animasikan_bintang_sekuensial() -> void:
	var daftar_bintang = [bintang_1, bintang_2, bintang_3]
	for i in range(3):
		var b = daftar_bintang[i]
		if not b:
			continue
			
		var index_bintang = i + 1
		var delay = 0.30 + (i * 0.22)
		var is_bintang_emas = (index_bintang <= jumlah_bintang_didapat)
		
		var tw_bintang = create_tween()
		tw_bintang.tween_interval(delay)
		tw_bintang.tween_callback(func():
			if is_bintang_emas:
				b.texture = TEX_STAR_GOLD
			else:
				b.texture = TEX_STAR_EMPTY
		)
		# Efek membesar (pop scale) dengan pantulan halus
		tw_bintang.tween_property(b, "scale", Vector2(1.35, 1.35), 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw_bintang.tween_property(b, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Hover animasi untuk tombol
func _setup_button_hover(btn: Button, is_primary: bool) -> void:
	btn.pivot_offset = btn.size / 2.0
	btn.mouse_entered.connect(func():
		var tw = create_tween().set_parallel(true)
		var s = Vector2(1.03, 1.03) if is_primary else Vector2(1.02, 1.02)
		tw.tween_property(btn, "scale", s, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func():
		var tw = create_tween().set_parallel(true)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)

func _ambil_tree() -> SceneTree:
	if is_inside_tree():
		return get_tree()
	return Engine.get_main_loop() as SceneTree

## Memastikan level berikutnya terbuka selama masih ada level lanjutan (1-3).
func _pastikan_level_selanjutnya_terbuka() -> void:
	if not GameState:
		return
	var level_berikutnya: int = nomor_level_selesai + 1
	if level_berikutnya <= 3 and level_berikutnya > GameState.level_terbuka:
		GameState.level_terbuka = level_berikutnya

## Aksi: Lanjut ke Level Berikutnya
func _on_level_selanjutnya_pressed() -> void:
	var tree = _ambil_tree()
	if not tree: return
	tree.paused = false
	
	_pulihkan_musik()
	
	if nomor_level_selesai < 3:
		# Masuk ke Level Selanjutnya
		var target_level: int = nomor_level_selesai + 1
		if GameState:
			if target_level > GameState.level_terbuka:
				GameState.level_terbuka = target_level
			GameState.level_saat_ini = target_level
			if target_level == 2:
				GameState.intro_level2_sudah_ditampilkan = false
			elif target_level == 3:
				GameState.intro_level3_sudah_ditampilkan = false
			GameState.reset()
			
		var path_game = "res://scenes/layar/GameSession.tscn"
		if ResourceLoader.exists(path_game):
			tree.change_scene_to_file(path_game)
		else:
			tree.reload_current_scene()
	else:
		# Jika sudah tamat semua level, kembali ke Level Select
		_on_pilih_level_pressed()

## Aksi: Mainkan Ulang Level Ini
func _on_main_lagi_pressed() -> void:
	var tree = _ambil_tree()
	if not tree: return
	tree.paused = false
	_pulihkan_musik()
	
	if GameState:
		GameState.reset()
	tree.reload_current_scene()

## Aksi: Kembali ke Layar Pilih Level
func _on_pilih_level_pressed() -> void:
	var tree = _ambil_tree()
	if not tree: return
	tree.paused = false
	_pulihkan_musik()
	
	if GameState:
		GameState.reset()
		
	var path_level_select = "res://scenes/layar/LevelSelect.tscn"
	if ResourceLoader.exists(path_level_select):
		tree.change_scene_to_file(path_level_select)
	else:
		tree.reload_current_scene()

## Aksi: Kembali ke Menu Utama
func _on_menu_utama_pressed() -> void:
	var tree = _ambil_tree()
	if not tree: return
	tree.paused = false
	_pulihkan_musik()
	
	if GameState:
		GameState.reset()
		
	var path_menu = "res://scenes/layar/MainMenu.tscn"
	if ResourceLoader.exists(path_menu):
		tree.change_scene_to_file(path_menu)
	else:
		tree.reload_current_scene()

func _pulihkan_musik() -> void:
	var tree = _ambil_tree()
	if tree and tree.root:
		var audio_mgr = tree.root.get_node_or_null("AudioManager")
		if audio_mgr and audio_mgr.has_method("redam_musik"):
			audio_mgr.redam_musik(false, 0.2)
