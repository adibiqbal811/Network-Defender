extends Control

## Script Pengontrol Halaman Utama (Main Menu) — Network Defender: The Last Bastion
## Mengatur navigasi 2 tombol (START & ABOUT), efek visual hover/fokus cyan glow,
## kontrol keyboard (panah & Enter), serta pop-up informasi game.

@onready var tombol_start: Button = find_child("TombolStart", true, false)
@onready var tombol_about: Button = find_child("TombolAbout", true, false)
@onready var tombol_exit: Button = find_child("TombolExit", true, false)
@onready var panel_about: Control = find_child("PanelAbout", true, false)
@onready var tombol_tutup_about: Button = find_child("TombolTutupAbout", true, false)
@onready var bg_texture: TextureRect = find_child("Background", true, false)

func _ready() -> void:
	# Pastikan resolusi dan input terhubung
	if panel_about:
		panel_about.visible = false
		
	# Hubungkan sinyal tombol START
	if tombol_start:
		tombol_start.pressed.connect(_on_start_pressed)
		tombol_start.mouse_entered.connect(func(): _on_button_hover(tombol_start, true))
		tombol_start.mouse_exited.connect(func(): _on_button_hover(tombol_start, false))
		tombol_start.focus_entered.connect(func(): _on_button_hover(tombol_start, true))
		tombol_start.focus_exited.connect(func(): _on_button_hover(tombol_start, false))

	# Hubungkan sinyal tombol ABOUT
	if tombol_about:
		tombol_about.pressed.connect(_on_about_pressed)
		tombol_about.mouse_entered.connect(func(): _on_button_hover(tombol_about, true))
		tombol_about.mouse_exited.connect(func(): _on_button_hover(tombol_about, false))
		tombol_about.focus_entered.connect(func(): _on_button_hover(tombol_about, true))
		tombol_about.focus_exited.connect(func(): _on_button_hover(tombol_about, false))

	# Hubungkan sinyal tombol EXIT
	if tombol_exit:
		tombol_exit.pressed.connect(_on_exit_pressed)
		tombol_exit.mouse_entered.connect(func(): _on_button_hover(tombol_exit, true))
		tombol_exit.mouse_exited.connect(func(): _on_button_hover(tombol_exit, false))
		tombol_exit.focus_entered.connect(func(): _on_button_hover(tombol_exit, true))
		tombol_exit.focus_exited.connect(func(): _on_button_hover(tombol_exit, false))

	# Hubungkan sinyal tombol tutup dialog About
	if tombol_tutup_about:
		tombol_tutup_about.pressed.connect(_on_tutup_about_pressed)
		tombol_tutup_about.mouse_entered.connect(func(): _on_button_hover(tombol_tutup_about, true))
		tombol_tutup_about.mouse_exited.connect(func(): _on_button_hover(tombol_tutup_about, false))

	# Beri fokus default ke tombol START agar bisa langsung dinavigasi dengan keyboard
	call_deferred("_setup_initial_focus")

func _setup_initial_focus() -> void:
	if tombol_start and is_instance_valid(tombol_start):
		tombol_start.grab_focus()

func _input(event: InputEvent) -> void:
	# Menutup panel About jika tombol ESC / Batal ditekan
	if event.is_action_pressed("ui_cancel"):
		if panel_about and panel_about.visible:
			_on_tutup_about_pressed()
			get_viewport().set_input_as_handled()

## Animasi pembesaran halus saat tombol di-hover / difokuskan
func _on_button_hover(btn: Button, is_hovered: bool) -> void:
	if not btn or not is_instance_valid(btn):
		return
	btn.pivot_offset = btn.size / 2.0
	var tw = create_tween().set_parallel(true)
	if is_hovered:
		tw.tween_property(btn, "scale", Vector2(1.05, 1.05), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(btn, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## Aksi saat tombol START ditekan
func _on_start_pressed() -> void:
	if tombol_start:
		_animasi_klik(tombol_start)
	
	# Game baru dimulai: izinkan intro (dialog + panduan) tampil kembali
	var gs = get_node_or_null("/root/GameState")
	if gs:
		gs.intro_awal_sudah_ditampilkan = false
		gs.intro_level2_sudah_ditampilkan = false
		gs.intro_level3_sudah_ditampilkan = false
		gs.reset()
		
	# Navigasi ke Layar Pemilihan Level (Level 1, 2, 3)
	var scene_level_select = "res://scenes/layar/LevelSelect.tscn"
	var scene_dialog = "res://scenes/layar/DialogBox.tscn"
	var scene_game = "res://scenes/layar/GameSession.tscn"
	
	get_tree().create_timer(0.18).timeout.connect(func():
		if ResourceLoader.exists(scene_level_select):
			get_tree().change_scene_to_file(scene_level_select)
		elif ResourceLoader.exists(scene_dialog):
			get_tree().change_scene_to_file(scene_dialog)
		elif ResourceLoader.exists(scene_game):
			get_tree().change_scene_to_file(scene_game)
		else:
			print("[MainMenu] Scene tujuan belum ditemukan, memulai game session default...")
	)

## Aksi saat tombol ABOUT ditekan
func _on_about_pressed() -> void:
	if tombol_about:
		_animasi_klik(tombol_about)
		
	if panel_about:
		panel_about.visible = true
		panel_about.modulate.a = 0.0
		var card = panel_about.get_node_or_null("CardContainer")
		if card:
			card.pivot_offset = card.size / 2.0
			card.scale = Vector2(0.85, 0.85)
			
		var tw = create_tween().set_parallel(true)
		tw.tween_property(panel_about, "modulate:a", 1.0, 0.2)
		if card:
			tw.tween_property(card, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			
		if tombol_tutup_about:
			tombol_tutup_about.grab_focus()

## Aksi menutup panel About
func _on_tutup_about_pressed() -> void:
	if panel_about and panel_about.visible:
		var tw = create_tween().set_parallel(true)
		tw.tween_property(panel_about, "modulate:a", 0.0, 0.15)
		tw.chain().tween_callback(func():
			panel_about.visible = false
			if tombol_about:
				tombol_about.grab_focus()
		)

## Aksi saat tombol EXIT ditekan
func _on_exit_pressed() -> void:
	if tombol_exit:
		_animasi_klik(tombol_exit)
		
	var audio_mgr = get_tree().root.get_node_or_null("AudioManager") if is_inside_tree() else null
	if audio_mgr and audio_mgr.has_method("play_sfx"):
		audio_mgr.play_sfx("button_click")
		
	get_tree().create_timer(0.2).timeout.connect(func():
		get_tree().quit()
	)

## Efek pantul taktil saat tombol diklik
func _animasi_klik(btn: Button) -> void:
	btn.pivot_offset = btn.size / 2.0
	var tw = create_tween()
	tw.tween_property(btn, "scale", Vector2(0.94, 0.94), 0.07)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.09)
