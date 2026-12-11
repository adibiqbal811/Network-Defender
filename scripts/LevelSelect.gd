extends Control

## Script Pengontrol Layar Pilih Level (Level Select) — Network Defender
## Mengatur pemilihan Level 1, 2, dan 3 secara dinamis:
## - Level 1: "ICE FOREST" (Terbuka sejak awal)
## - Level 2: "ZERO-DAY OUTPOST" (Terbuka setelah memenangkan Level 1)
## - Level 3: "CORE MAINFRAME" (Terbuka setelah memenangkan Level 2)
## Menampilkan bintang pencapaian (1-3 ⭐) pada level yang telah dimenangkan,
## serta animasi shake & toast informatif jika menekan level yang masih terkunci.

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

@onready var btn_level_1: Button = get_node_or_null("AreaKartu/TombolLevel1")
@onready var btn_level_2: Button = get_node_or_null("AreaKartu/TombolLevel2")
@onready var btn_level_3: Button = get_node_or_null("AreaKartu/TombolLevel3")
@onready var btn_kembali: Button = get_node_or_null("TombolKembali")
@onready var label_toast: Label = get_node_or_null("LabelToast")

var tween_toast: Tween = null
var tex_gembok: Texture2D = null

func _ready() -> void:
	tex_gembok = _muat_tekstur("res://assets/ui/icon_gembok.png")
	
	if label_toast:
		label_toast.modulate.a = 0.0
		label_toast.visible = false
		
	# Sinkronisasi status level & bintang dari GameState
	_setup_level_cards()
	
	# Hubungkan tombol Kembali
	if btn_kembali:
		btn_kembali.pressed.connect(_on_kembali_pressed)
		_setup_button_hover(btn_kembali, true)
		
	call_deferred("_setup_initial_focus")

func _muat_tekstur(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res = load(path)
		if res is Texture2D:
			return res
	if FileAccess.file_exists(path):
		var img = Image.load_from_file(path)
		if img:
			return ImageTexture.create_from_image(img)
	return null

func _setup_level_cards() -> void:
	var level_maks_terbuka: int = 1
	var bintang_data: Dictionary = { 1: 0, 2: 0, 3: 0 }
	
	if GameState:
		level_maks_terbuka = GameState.level_terbuka
		bintang_data = GameState.bintang_level
		
	_atur_kartu_level(1, btn_level_1, "ICE FOREST", (1 <= level_maks_terbuka), bintang_data.get(1, 0))
	_atur_kartu_level(2, btn_level_2, "ZERO-DAY OUTPOST", (2 <= level_maks_terbuka), bintang_data.get(2, 0))
	_atur_kartu_level(3, btn_level_3, "CORE MAINFRAME", (3 <= level_maks_terbuka), bintang_data.get(3, 0))

func _atur_kartu_level(nomor: int, btn: Button, nama_level: String, is_unlocked: bool, bintang: int) -> void:
	if not btn: return
	
	var label_lvl: Label = btn.find_child("LabelLevel", true, false)
	var label_sub: Label = btn.find_child("LabelNama", true, false)
	var badge: PanelContainer = btn.find_child("Badge", true, false)
	var overlay_gembok: Control = btn.find_child("OverlayGembok", true, false)
	
	# Hapus koneksi lama
	for conn in btn.pressed.get_connections():
		btn.pressed.disconnect(conn.callable)
		
	if is_unlocked:
		# STATUS TERBUKA (Siap Dimainkan)
		if overlay_gembok:
			overlay_gembok.visible = false

		_setup_button_hover(btn, true)
		btn.pressed.connect(func(): _on_level_dipilih(nomor, nama_level, btn))
		if btn_level_1:
			var s_norm = btn_level_1.get_theme_stylebox("normal")
			var s_hov = btn_level_1.get_theme_stylebox("hover")
			var s_foc = btn_level_1.get_theme_stylebox("focus")
			if s_norm: btn.add_theme_stylebox_override("normal", s_norm)
			if s_hov: btn.add_theme_stylebox_override("hover", s_hov)
			if s_foc: btn.add_theme_stylebox_override("focus", s_foc)
		
		# Format teks bintang jika sudah pernah menang
		var bintang_str = ""
		if bintang >= 3:
			bintang_str = " ★★★"
		elif bintang == 2:
			bintang_str = " ★★☆"
		elif bintang == 1:
			bintang_str = " ★☆☆"
			
		if label_lvl:
			label_lvl.text = "LEVEL %d%s" % [nomor, bintang_str]
			label_lvl.add_theme_color_override("font_color", Color(0.2, 0.95, 1.0))
			label_lvl.add_theme_color_override("font_outline_color", Color(0, 0.3, 0.5))
			
		if label_sub:
			label_sub.text = nama_level
			label_sub.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.95))
			
		if badge:
			var sb_open = StyleBoxFlat.new()
			sb_open.bg_color = Color(0.02, 0.14, 0.22, 0.92)
			sb_open.border_color = Color(0.0, 0.9, 1.0, 0.9)
			sb_open.set_border_width_all(2)
			sb_open.set_corner_radius_all(6)
			badge.add_theme_stylebox_override("panel", sb_open)
	else:
		# STATUS TERKUNCI (GEMBOK AKTIF)
		if overlay_gembok:
			overlay_gembok.visible = true
			var ikon: TextureRect = overlay_gembok.find_child("IkonGembok", true, false)
			if ikon and tex_gembok:
				ikon.texture = tex_gembok
			var label_syarat: Label = overlay_gembok.find_child("LabelSyaratGembok", true, false)
			if label_syarat:
				label_syarat.text = "Selesaikan Level %d" % (nomor - 1)

		_setup_button_hover(btn, false)
		btn.pressed.connect(func(): _on_locked_level_pressed(nomor, btn))
		
		if label_lvl:
			label_lvl.text = "🔒 LEVEL %d" % nomor
			label_lvl.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2))
			label_lvl.add_theme_color_override("font_outline_color", Color(0.3, 0.1, 0))
			
		if label_sub:
			label_sub.text = "TERKUNCI"
			label_sub.add_theme_color_override("font_color", Color(0.8, 0.7, 0.6, 0.7))
			
		if badge:
			var sb_locked = StyleBoxFlat.new()
			sb_locked.bg_color = Color(0.12, 0.06, 0.02, 0.9)
			sb_locked.border_color = Color(0.8, 0.5, 0.2, 0.7)
			sb_locked.set_border_width_all(1)
			sb_locked.set_corner_radius_all(6)
			badge.add_theme_stylebox_override("panel", sb_locked)

func _setup_initial_focus() -> void:
	if btn_level_1 and is_instance_valid(btn_level_1):
		btn_level_1.grab_focus()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_kembali_pressed()
		get_viewport().set_input_as_handled()

## Aksi memilih Level yang terbuka
func _on_level_dipilih(nomor_level: int, nama_level: String, btn: Button) -> void:
	# Proteksi ketat: cegah akses ke level yang masih terkunci
	if GameState and nomor_level > GameState.level_terbuka:
		_on_locked_level_pressed(nomor_level, btn)
		return

	_animasi_klik(btn)
	
	if GameState:
		GameState.level_saat_ini = nomor_level
		if nomor_level == 1:
			GameState.intro_awal_sudah_ditampilkan = false
		elif nomor_level == 2:
			GameState.intro_level2_sudah_ditampilkan = false
		elif nomor_level == 3:
			GameState.intro_level3_sudah_ditampilkan = false
		GameState.reset()
		
	tampilkan_toast("▶ MEMASUKI LEVEL %d: %s..." % [nomor_level, nama_level], Color(0.2, 1.0, 0.6))
	
	var scene_game = "res://scenes/layar/GameSession.tscn"
	var scene_dialog = "res://scenes/layar/DialogBox.tscn"
	
	get_tree().create_timer(0.25).timeout.connect(func():
		if ResourceLoader.exists(scene_game):
			get_tree().change_scene_to_file(scene_game)
		elif ResourceLoader.exists(scene_dialog):
			get_tree().change_scene_to_file(scene_dialog)
		else:
			print("[LevelSelect] Scene permainan tidak ditemukan!")
	)

## Aksi jika player menekan Level yang terkunci
func _on_locked_level_pressed(nomor_level: int, btn: Button) -> void:
	_animasi_shake(btn)
	
	var audio_mgr = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
	if audio_mgr and audio_mgr.has_method("play_sfx"):
		audio_mgr.play_sfx("button_click")
		
	var pesan = "🔒 LEVEL %d MASIH TERKUNCI! Selesaikan Level %d Terlebih Dahulu." % [nomor_level, nomor_level - 1]
	tampilkan_toast(pesan, Color(1.0, 0.35, 0.35))

## Aksi kembali ke Main Menu
func _on_kembali_pressed() -> void:
	if btn_kembali:
		_animasi_klik(btn_kembali)
		
	var path_menu = "res://scenes/layar/MainMenu.tscn"
	get_tree().create_timer(0.15).timeout.connect(func():
		if ResourceLoader.exists(path_menu):
			get_tree().change_scene_to_file(path_menu)
	)

func _setup_button_hover(btn: Button, is_active: bool) -> void:
	btn.pivot_offset = btn.size / 2.0
	btn.mouse_entered.connect(func():
		var tw = create_tween().set_parallel(true)
		var scale_target = Vector2(1.03, 1.03) if is_active else Vector2(1.015, 1.015)
		tw.tween_property(btn, "scale", scale_target, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	btn.mouse_exited.connect(func():
		var tw = create_tween().set_parallel(true)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	btn.focus_entered.connect(func():
		var tw = create_tween().set_parallel(true)
		var scale_target = Vector2(1.03, 1.03) if is_active else Vector2(1.015, 1.015)
		tw.tween_property(btn, "scale", scale_target, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)
	btn.focus_exited.connect(func():
		var tw = create_tween().set_parallel(true)
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)

func _animasi_klik(btn: Button) -> void:
	if not btn: return
	btn.pivot_offset = btn.size / 2.0
	var tw = create_tween()
	tw.tween_property(btn, "scale", Vector2(0.96, 0.96), 0.06)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.08)

func _animasi_shake(btn: Button) -> void:
	if not btn: return
	var pos_awal = btn.position
	var tw = create_tween()
	tw.tween_property(btn, "position:x", pos_awal.x - 7.0, 0.04)
	tw.tween_property(btn, "position:x", pos_awal.x + 7.0, 0.04)
	tw.tween_property(btn, "position:x", pos_awal.x - 4.0, 0.04)
	tw.tween_property(btn, "position:x", pos_awal.x + 4.0, 0.04)
	tw.tween_property(btn, "position:x", pos_awal.x, 0.04)

func tampilkan_toast(pesan: String, warna: Color) -> void:
	if not label_toast: return
	if tween_toast and tween_toast.is_valid():
		tween_toast.kill()
		
	label_toast.text = pesan
	label_toast.add_theme_color_override("font_color", warna)
	label_toast.visible = true
	label_toast.modulate.a = 1.0
	
	tween_toast = create_tween()
	tween_toast.tween_interval(2.2)
	tween_toast.tween_property(label_toast, "modulate:a", 0.0, 0.35)
	tween_toast.tween_callback(func(): label_toast.visible = false)
