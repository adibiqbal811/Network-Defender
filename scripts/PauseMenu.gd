extends CanvasLayer

## Script Pengontrol Menu Jeda (Pause Menu) — Network Defender
## Menyediakan fungsi Pause, Resume, Restart, dan Exit ke Menu Utama.
## Menggunakan process_mode = PROCESS_MODE_ALWAYS agar tetap aktif saat scene di-pause.

signal permainan_dijeda(status: bool)

@onready var panel_kotak: PanelContainer = find_child("PanelKotak", true, false)
@onready var latar_belakang: ColorRect = find_child("LatarBelakang", true, false)
@onready var btn_resume: Button = find_child("TombolResume", true, false)
@onready var btn_restart: Button = find_child("TombolRestart", true, false)
@onready var btn_exit: Button = find_child("TombolExit", true, false)
@onready var btn_quit: Button = find_child("TombolQuit", true, false)

var sedang_pause: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	sedang_pause = false
	
	if btn_resume:
		btn_resume.pressed.connect(_on_resume_pressed)
		_setup_button_effects(btn_resume)
	if btn_restart:
		btn_restart.pressed.connect(_on_restart_pressed)
		_setup_button_effects(btn_restart)
	if btn_exit:
		btn_exit.pressed.connect(_on_exit_pressed)
		_setup_button_effects(btn_exit)
	if btn_quit:
		btn_quit.pressed.connect(_on_quit_pressed)
		_setup_button_effects(btn_quit)

func _unhandled_input(event: InputEvent) -> void:
	# Toggle pause dengan tombol ESC (ui_cancel) atau tombol P
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_P):
		# Jangan toggle jika sedang game over
		var tree = get_tree()
		if tree:
			var go_layer = tree.current_scene.find_child("GameOver", true, false)
			if go_layer and go_layer.visible:
				return
		toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if sedang_pause:
		resume_game()
	else:
		pause_game()

func pause_game() -> void:
	var tree = get_tree()
	if not tree:
		return
		
	# Redam musik bila ada AudioManager
	if tree.root:
		var audio_mgr = tree.root.get_node_or_null("AudioManager")
		if audio_mgr and audio_mgr.has_method("redam_musik"):
			audio_mgr.redam_musik(true, 0.2)
			
	tree.paused = true
	sedang_pause = true
	visible = true
	permainan_dijeda.emit(true)
	
	# Efek pop-up animasi halus
	if panel_kotak:
		panel_kotak.pivot_offset = panel_kotak.size / 2.0
		panel_kotak.scale = Vector2(0.85, 0.85)
		var tw = create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tw.tween_property(panel_kotak, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if latar_belakang:
			latar_belakang.modulate.a = 0.0
			tw.tween_property(latar_belakang, "modulate:a", 1.0, 0.18)
			
	if btn_resume:
		btn_resume.grab_focus()

func resume_game() -> void:
	var tree = get_tree()
	if not tree:
		return
		
	# Kembalikan volume musik normal
	if tree.root:
		var audio_mgr = tree.root.get_node_or_null("AudioManager")
		if audio_mgr and audio_mgr.has_method("redam_musik"):
			audio_mgr.redam_musik(false, 0.2)
			
	visible = false
	sedang_pause = false
	tree.paused = false
	permainan_dijeda.emit(false)

func _on_resume_pressed() -> void:
	resume_game()

func _on_restart_pressed() -> void:
	var tree = get_tree()
	if not tree:
		return
		
	# Unpause dan kembalikan audio
	tree.paused = false
	sedang_pause = false
	visible = false
	
	if tree.root:
		var audio_mgr = tree.root.get_node_or_null("AudioManager")
		if audio_mgr and audio_mgr.has_method("redam_musik"):
			audio_mgr.redam_musik(false, 0.1)
			
	# Reset state game (nyawa, wave, packet)
	var game_state = tree.root.get_node_or_null("GameState")
	if game_state and game_state.has_method("reset"):
		game_state.reset()
		
	tree.reload_current_scene()

func _on_exit_pressed() -> void:
	var tree = get_tree()
	if not tree:
		return
		
	# Unpause dan kembalikan audio
	tree.paused = false
	sedang_pause = false
	visible = false
	
	if tree.root:
		var audio_mgr = tree.root.get_node_or_null("AudioManager")
		if audio_mgr and audio_mgr.has_method("redam_musik"):
			audio_mgr.redam_musik(false, 0.1)
			
	var game_state = tree.root.get_node_or_null("GameState")
	if game_state and game_state.has_method("reset"):
		game_state.reset()
		
	var path_menu = "res://scenes/layar/MainMenu.tscn"
	if ResourceLoader.exists(path_menu):
		tree.change_scene_to_file(path_menu)
	else:
		tree.reload_current_scene()

func _on_quit_pressed() -> void:
	var tree = get_tree()
	if not tree:
		return
	resume_game()
	tree.quit()

func _setup_button_effects(btn: Button) -> void:
	btn.mouse_entered.connect(func(): _animate_btn_hover(btn, true))
	btn.mouse_exited.connect(func(): _animate_btn_hover(btn, false))
	btn.focus_entered.connect(func(): _animate_btn_hover(btn, true))
	btn.focus_exited.connect(func(): _animate_btn_hover(btn, false))

func _animate_btn_hover(btn: Button, is_hovered: bool) -> void:
	if not btn or not is_instance_valid(btn):
		return
	btn.pivot_offset = btn.size / 2.0
	var tw = create_tween().set_parallel(true).set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if is_hovered:
		tw.tween_property(btn, "scale", Vector2(1.05, 1.05), 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(btn, "scale", Vector2.ONE, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
