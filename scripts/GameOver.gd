extends CanvasLayer

## Script pengontrol UI Layar Game Over
## Berjalan di process_mode = Node.PROCESS_MODE_ALWAYS agar tombol tetap interaktif saat game di-pause.

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

@onready var latar_belakang: ColorRect = get_node_or_null("LatarBelakang")
@onready var panel_kotak: PanelContainer = get_node_or_null("PusatKotak/PanelKotak")
@onready var label_info: Label = find_child("LabelInfo", true, false)
@onready var btn_main_lagi: Button = find_child("TombolMainLagi", true, false)
@onready var btn_menu_utama: Button = find_child("TombolMenuUtama", true, false)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if not btn_main_lagi:
		btn_main_lagi = find_child("TombolMainLagi", true, false)
	if not btn_menu_utama:
		btn_menu_utama = find_child("TombolMenuUtama", true, false)
		
	if btn_main_lagi and not btn_main_lagi.pressed.is_connected(_on_main_lagi_pressed):
		btn_main_lagi.pressed.connect(_on_main_lagi_pressed)
	if btn_menu_utama and not btn_menu_utama.pressed.is_connected(_on_menu_utama_pressed):
		btn_menu_utama.pressed.connect(_on_menu_utama_pressed)

func tampilkan(info: Dictionary = {}) -> void:
	var wave_num: int = info.get("gelombang", 1)
	var packet_num: int = info.get("packet", 0)
	
	if not label_info:
		label_info = find_child("LabelInfo", true, false)
		
	if label_info:
		label_info.text = "Pertahanan Bertahan Hingga: Wave %d\nSisa Data Packet: %d" % [wave_num, packet_num]
		
	visible = true
	
	if not panel_kotak:
		panel_kotak = find_child("PanelKotak", true, false)
	if not latar_belakang:
		latar_belakang = find_child("LatarBelakang", true, false)
		
	# Efek pop-up animasi halus
	if panel_kotak:
		panel_kotak.pivot_offset = panel_kotak.size / 2.0
		panel_kotak.scale = Vector2(0.85, 0.85)
		var tw = create_tween().set_parallel(true)
		tw.tween_property(panel_kotak, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if latar_belakang:
			latar_belakang.modulate.a = 0.0
			tw.tween_property(latar_belakang, "modulate:a", 1.0, 0.2)

func _ambil_tree() -> SceneTree:
	if is_inside_tree():
		return get_tree()
	return Engine.get_main_loop() as SceneTree

func _on_main_lagi_pressed() -> void:
	var tree = _ambil_tree()
	if tree:
		tree.paused = false
		if tree.root:
			var audio_mgr = tree.root.get_node_or_null("AudioManager")
			if audio_mgr and audio_mgr.has_method("redam_musik"):
				audio_mgr.redam_musik(false, 0.2)
		if GameState and GameState.has_method("reset"):
			GameState.reset()
		tree.reload_current_scene()

func _on_menu_utama_pressed() -> void:
	var tree = _ambil_tree()
	if tree:
		tree.paused = false
		if tree.root:
			var audio_mgr = tree.root.get_node_or_null("AudioManager")
			if audio_mgr and audio_mgr.has_method("redam_musik"):
				audio_mgr.redam_musik(false, 0.2)
		if GameState and GameState.has_method("reset"):
			GameState.reset()
		var path_menu = "res://scenes/layar/MainMenu.tscn"
		if ResourceLoader.exists(path_menu):
			tree.change_scene_to_file(path_menu)
		else:
			tree.reload_current_scene()
