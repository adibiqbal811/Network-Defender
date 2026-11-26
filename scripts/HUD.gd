extends CanvasLayer

signal tower_dipilih(jenis_tower: String)
signal start_wave_ditekan
signal pause_ditekan

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var tower_aktif: String = "Firewall"

# Node Referensi
@onready var label_nyawa: Label = find_child("LabelNyawa", true, false)
@onready var label_packet: Label = find_child("LabelPacket", true, false)
@onready var label_prajurit: Label = find_child("LabelPrajurit", true, false)
@onready var label_wave: Label = find_child("LabelWave", true, false)
@onready var label_musuh_sisa: Label = find_child("LabelMusuhSisa", true, false)
@onready var btn_start_wave: Button = find_child("TombolStartWave", true, false)
@onready var btn_pause: Button = find_child("TombolPause", true, false)
@onready var banner_notifikasi: Label = find_child("BannerNotifikasi", true, false)
@onready var pesan_server_down: Control = find_child("PesanServerDown", true, false)

@onready var panel_status_wave: PanelContainer = find_child("PanelStatusWave", true, false)
@onready var grup_wave_aktif: HBoxContainer = find_child("GrupWaveAktif", true, false)
@onready var grup_wave_jeda: HBoxContainer = find_child("GrupWaveJeda", true, false)

var nomor_wave_saat_ini: int = 1

func _ready() -> void:
	if GameState:
		GameState.nyawa_berubah.connect(_on_nyawa_berubah)
		GameState.packet_berubah.connect(_on_packet_berubah)
		GameState.server_down.connect(_on_server_down)
		_on_nyawa_berubah(GameState.nyawa)
		_on_packet_berubah(GameState.data_packet)
		
	if pesan_server_down:
		pesan_server_down.visible = false
	if banner_notifikasi:
		banner_notifikasi.visible = false
		
	if btn_start_wave:
		btn_start_wave.disabled = true
		btn_start_wave.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn_start_wave.focus_mode = Control.FOCUS_NONE
		btn_start_wave.pressed.connect(_on_btn_start_wave_pressed)

	if btn_pause:
		btn_pause.pressed.connect(func(): pause_ditekan.emit())

func set_wave(nomor: int) -> void:
	nomor_wave_saat_ini = nomor
	if label_wave:
		label_wave.text = "⚔️ WAVE %d" % nomor
	if panel_status_wave:
		_animasi_pop(panel_status_wave)

func set_musuh_tersisa(sisa: int, total: int) -> void:
	if label_musuh_sisa:
		label_musuh_sisa.text = "👾 %d/%d" % [sisa, total]
		if sisa <= 3:
			label_musuh_sisa.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 1.0))
		else:
			label_musuh_sisa.add_theme_color_override("font_color", Color(1.0, 0.45, 0.55, 1.0))

func set_prajurit_status(aktif: int, total: int) -> void:
	if label_prajurit:
		label_prajurit.text = "🛡️ %d/%d" % [aktif, total]
		if aktif == total:
			label_prajurit.add_theme_color_override("font_color", Color(0.4, 1.0, 0.6, 1.0))
		elif aktif > 0:
			label_prajurit.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 1.0))
		else:
			label_prajurit.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3, 1.0))

func set_status_start_wave(sedang_berjalan: bool, nomor_wave: int = 1) -> void:
	nomor_wave_saat_ini = nomor_wave
	if sedang_berjalan:
		if grup_wave_jeda:
			grup_wave_jeda.visible = false
		if grup_wave_aktif:
			grup_wave_aktif.visible = true
		if label_wave:
			label_wave.text = "⚔️ WAVE %d" % nomor_wave
	else:
		if grup_wave_jeda:
			grup_wave_jeda.visible = true
		if grup_wave_aktif:
			grup_wave_aktif.visible = false
		if btn_start_wave:
			btn_start_wave.text = "⏳ PERSIAPAN WAVE %d..." % nomor_wave
			
	if panel_status_wave:
		_animasi_pop(panel_status_wave)

func set_status_jeda_wave(detik_sisa: int, nomor_wave: int) -> void:
	nomor_wave_saat_ini = nomor_wave
	if grup_wave_jeda:
		grup_wave_jeda.visible = true
	if grup_wave_aktif:
		grup_wave_aktif.visible = false
	if btn_start_wave:
		btn_start_wave.text = "⏳ WAVE %d DALAM %ds" % [nomor_wave, detik_sisa]
	if label_wave:
		label_wave.text = "⚔️ WAVE %d" % nomor_wave
	if panel_status_wave:
		_animasi_pop(panel_status_wave)

func tampilkan_notifikasi(teks: String) -> void:
	if not banner_notifikasi:
		return
	banner_notifikasi.text = teks
	banner_notifikasi.visible = true
	banner_notifikasi.modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(banner_notifikasi, "modulate:a", 1.0, 0.25)
	tw.tween_interval(2.2)
	tw.tween_property(banner_notifikasi, "modulate:a", 0.0, 0.35)
	tw.tween_callback(func(): banner_notifikasi.visible = false)

func _on_btn_start_wave_pressed() -> void:
	# Gelombang berjalan otomatis dengan jeda hitung mundur
	pass

func _on_nyawa_berubah(nilai: int) -> void:
	if label_nyawa:
		label_nyawa.text = str(maxi(0, nilai))
		_animasi_pop(label_nyawa)

func _on_packet_berubah(nilai: int) -> void:
	if label_packet:
		label_packet.text = str(nilai)
		_animasi_pop(label_packet)
	perbarui_status_tower_ui()

func perbarui_status_tower_ui() -> void:
	pass

func _animasi_pop(ctrl: Control) -> void:
	if not ctrl:
		return
	var tw = create_tween()
	ctrl.pivot_offset = ctrl.size / 2.0
	tw.tween_property(ctrl, "scale", Vector2(1.15, 1.15), 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(ctrl, "scale", Vector2(1.0, 1.0), 0.1)

func _on_server_down() -> void:
	if pesan_server_down:
		pesan_server_down.visible = true
		pesan_server_down.modulate.a = 0.0
		var tw = create_tween()
		tw.tween_property(pesan_server_down, "modulate:a", 1.0, 0.4)
	if btn_start_wave:
		btn_start_wave.disabled = true
