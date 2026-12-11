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

## Faktor skala tampilan seluruh HUD (1.0 = ukuran penuh).
## Ubah nilai ini untuk memperbesar/memperkecil semua elemen HUD sekaligus.
const SKALA_HUD: float = 0.8

# Node Referensi
@onready var container_hud: Control = find_child("HUDContainer", true, false)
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
@onready var margin_status_wave: MarginContainer = find_child("MarginTopCenter", true, false)
@onready var panel_booster_intel: PanelContainer = find_child("PanelBoosterIntel", true, false)
@onready var label_fragmen_intel: Label = find_child("LabelFragmenIntel", true, false)
@onready var label_status_booster: Label = find_child("LabelStatusBooster", true, false)
@onready var btn_booster_intel: Button = find_child("TombolBoosterIntel", true, false)

var nomor_wave_saat_ini: int = 1

func _ready() -> void:
	_terapkan_skala_hud()
	_atur_posisi_status_wave()
	var vp := get_viewport()
	if vp and not vp.size_changed.is_connected(_terapkan_skala_hud):
		vp.size_changed.connect(_terapkan_skala_hud)

	if GameState:
		GameState.nyawa_berubah.connect(_on_nyawa_berubah)
		GameState.packet_berubah.connect(_on_packet_berubah)
		GameState.server_down.connect(_on_server_down)
		if GameState.has_signal("fragmen_intel_berubah"):
			GameState.fragmen_intel_berubah.connect(_on_fragmen_intel_berubah)
		if GameState.has_signal("booster_damage_berubah"):
			GameState.booster_damage_berubah.connect(_on_booster_damage_berubah)
		_on_nyawa_berubah(GameState.nyawa)
		_on_packet_berubah(GameState.data_packet)
		_on_fragmen_intel_berubah(GameState.fragmen_intel if "fragmen_intel" in GameState else 0)
		_on_booster_damage_berubah(
			GameState.booster_damage_aktif() if GameState.has_method("booster_damage_aktif") else false,
			int(ceil(GameState.sisa_booster_damage)) if "sisa_booster_damage" in GameState else 0
		)

	if panel_booster_intel:
		panel_booster_intel.visible = GameState != null and GameState.level_saat_ini >= 2
	if btn_booster_intel:
		btn_booster_intel.pressed.connect(_on_btn_booster_intel_pressed)
		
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

## Tempatkan panel status wave di area kosong khusus Level 2 dan 3,
## tanpa mengubah tata letak HUD Level 1.
func _atur_posisi_status_wave() -> void:
	if not margin_status_wave or not GameState or GameState.level_saat_ini < 2:
		return
	margin_status_wave.anchor_left = 0.0
	margin_status_wave.anchor_right = 0.0
	margin_status_wave.anchor_top = 0.0
	margin_status_wave.anchor_bottom = 0.0
	margin_status_wave.offset_left = 16.0
	margin_status_wave.offset_top = 74.0
	margin_status_wave.offset_right = 456.0
	margin_status_wave.offset_bottom = 139.0
	margin_status_wave.grow_horizontal = Control.GROW_DIRECTION_END

func _on_fragmen_intel_berubah(jumlah: int) -> void:
	if label_fragmen_intel:
		label_fragmen_intel.text = "FRAGMEN INTEL %d/3" % jumlah
	if btn_booster_intel:
		btn_booster_intel.disabled = jumlah < 3

func _on_booster_damage_berubah(aktif: bool, detik_sisa: int) -> void:
	if label_status_booster:
		if aktif:
			label_status_booster.text = "BOOST AKTIF +30% | " + str(detik_sisa) + " dtk"
		else:
			label_status_booster.text = "Tukar 3 fragmen: +30% damage / 10 dtk"
	if btn_booster_intel:
		btn_booster_intel.text = "PERBARUI BOOST" if aktif else "AKTIFKAN BOOST"
		var jumlah: int = GameState.fragmen_intel if GameState and "fragmen_intel" in GameState else 0
		btn_booster_intel.disabled = jumlah < 3

func _on_btn_booster_intel_pressed() -> void:
	if GameState and GameState.has_method("gunakan_booster_intel"):
		GameState.gunakan_booster_intel()

## Menyusutkan seluruh elemen HUD dengan mengatur skala HUDContainer.
## Ukuran container dikompensasi (dibagi skala) agar elemen yang menempel di
## tepi kanan / tengah layar tetap berada pada posisinya.
func _terapkan_skala_hud() -> void:
	if not container_hud:
		return
	var ukuran_viewport: Vector2 = get_viewport().get_visible_rect().size
	container_hud.anchor_left = 0.0
	container_hud.anchor_top = 0.0
	container_hud.anchor_right = 0.0
	container_hud.anchor_bottom = 0.0
	container_hud.offset_left = 0.0
	container_hud.offset_top = 0.0
	container_hud.scale = Vector2(SKALA_HUD, SKALA_HUD)
	container_hud.size = ukuran_viewport / SKALA_HUD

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
