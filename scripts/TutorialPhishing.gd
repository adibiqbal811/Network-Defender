extends CanvasLayer

## Script Pengontrol Tutorial Musuh Phishing — Network Defender
## Menyediakan panduan edukasi keamanan siber saat musuh phishing pertama muncul.
## Berjalan di process_mode = PROCESS_MODE_ALWAYS / PROCESS_MODE_WHEN_PAUSED agar tetap aktif saat game di-pause.

signal tutorial_finished

@onready var title_label: Label = $DialogPanel/MarginContainer/MainVBox/TitleLabel
@onready var enemy_sprite: TextureRect = $DialogPanel/MarginContainer/MainVBox/ContentHBox/VisualPanel/EnemySprite
@onready var enemy_name_label: Label = $DialogPanel/MarginContainer/MainVBox/ContentHBox/VisualPanel/EnemyNameLabel
@onready var visual_caption: Label = $DialogPanel/MarginContainer/MainVBox/ContentHBox/VisualPanel/VisualCaption
@onready var description_text: RichTextLabel = $DialogPanel/MarginContainer/MainVBox/ContentHBox/InformationVBox/DescriptionText
@onready var stats_container: VBoxContainer = $DialogPanel/MarginContainer/MainVBox/ContentHBox/InformationVBox/StatsContainer
@onready var progress_label: Label = $DialogPanel/MarginContainer/MainVBox/ProgressLabel
@onready var next_button: Button = $DialogPanel/MarginContainer/MainVBox/ButtonsHBox/NextButton
@onready var skip_button: Button = $DialogPanel/MarginContainer/MainVBox/ButtonsHBox/SkipButton

var current_page: int = 1
const TOTAL_PAGES: int = 3
var is_finished: bool = false

var tex_phishing: AtlasTexture = null
var tex_firewall: Texture2D = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 105
	
	_siapkan_tekstur()
	
	if next_button:
		next_button.pressed.connect(_on_next_pressed)
	if skip_button:
		skip_button.pressed.connect(_on_skip_pressed)
		
	current_page = 1
	_tampilkan_halaman(current_page)
	
	call_deferred("_setup_focus")

func _setup_focus() -> void:
	if next_button and is_instance_valid(next_button):
		next_button.grab_focus()

func _siapkan_tekstur() -> void:
	# Ambil hanya satu frame (frame 0: 128x128) dari sprite sheet Shot_1.png
	var path_sheet := "res://assets/musuh/skeleton/Skeleton_Archer/Shot_1.png"
	if ResourceLoader.exists(path_sheet):
		var sheet = load(path_sheet) as Texture2D
		if sheet:
			tex_phishing = AtlasTexture.new()
			tex_phishing.atlas = sheet
			tex_phishing.region = Rect2(0, 0, 128, 128)
	
	# Muat tekstur menara Firewall
	var path_fw := "res://assets/tower-baru/PNG/7.png"
	if ResourceLoader.exists(path_fw):
		tex_firewall = load(path_fw) as Texture2D

func _input(event: InputEvent) -> void:
	if is_finished:
		return
	if event.is_action_pressed("ui_accept"):
		_on_next_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_on_skip_pressed()
		get_viewport().set_input_as_handled()

func _on_next_pressed() -> void:
	if is_finished:
		return
	if current_page < TOTAL_PAGES:
		current_page += 1
		_tampilkan_halaman(current_page)
	else:
		_selesaikan_tutorial()

func _on_skip_pressed() -> void:
	_selesaikan_tutorial()

func _tampilkan_halaman(page: int) -> void:
	_bersihkan_stats()
	
	match page:
		1:
			# HALAMAN 1 — PHISHING
			if title_label:
				title_label.text = "MUSUH PERTAMA: PHISHING"
			if enemy_sprite:
				enemy_sprite.texture = tex_phishing
			if enemy_name_label:
				enemy_name_label.text = "Phishing"
			if visual_caption:
				visual_caption.text = "Paket Serangan Jaringan"
			if description_text:
				description_text.text = "Phishing adalah serangan yang menyamar sebagai pesan, paket, atau permintaan yang terlihat sah.\n\nTujuannya adalah menipu sistem atau pengguna agar memberikan akses, kredensial, atau data penting.\n\nDalam game ini, phishing digambarkan sebagai paket data berbahaya yang bergerak menuju server.\n\nJika phishing berhasil mencapai server, pertahanan jaringan akan menerima kerusakan.\n\n[color=#ff5555][b]Hentikan phishing sebelum mencapai server.[/b][/color]"
				description_text.scroll_to_line(0)
			
			_tambah_stat_item("Nama", "Phishing")
			_tambah_stat_item("Tipe", "Paket serangan jaringan")
			_tambah_stat_item("Pergerakan", "Lambat (Speed: 65)")
			_tambah_stat_item("Ancaman", "Berbahaya jika mencapai server (HP: 100)")
			_tambah_stat_item("Kelemahan", "Dapat dihentikan oleh Tower Firewall")
			
			if next_button:
				next_button.text = "LANJUT ▶"
				
		2:
			# HALAMAN 2 — TOWER FIREWALL
			if title_label:
				title_label.text = "TOWER YANG DIGUNAKAN: FIREWALL"
			if enemy_sprite:
				enemy_sprite.texture = tex_firewall if tex_firewall else tex_phishing
			if enemy_name_label:
				enemy_name_label.text = "Tower Firewall"
			if visual_caption:
				visual_caption.text = "Pertahanan Garis Depan"
			if description_text:
				description_text.text = "Tower Firewall adalah sistem pertahanan jaringan yang menyaring dan menghentikan paket berbahaya.\n\nGunakan Tower Firewall untuk menyerang phishing sebelum mencapai server.\n\nTempatkan tower di dekat jalur musuh agar jangkauannya dapat mencakup area yang sering dilewati phishing."
				description_text.scroll_to_line(0)
			
			_tambah_stat_item("Biaya", "5 Data Packet")
			_tambah_stat_item("Damage", "30 per tembakan (Level 1)")
			_tambah_stat_item("Jangkauan", "150 px")
			_tambah_stat_item("Jeda Tembak", "0.8 detik")
			_tambah_stat_item("Jenis Proyektil", "Sinyal Laser Anti-Intrusi")
			
			if next_button:
				next_button.text = "LANJUT ▶"
				
		3:
			# HALAMAN 3 — STRATEGI PERTAHANAN
			if title_label:
				title_label.text = "STRATEGI PERTAHANAN"
			if enemy_sprite:
				enemy_sprite.texture = tex_phishing
			if enemy_name_label:
				enemy_name_label.text = "Taktik Pertahanan"
			if visual_caption:
				visual_caption.text = "Panduan Strategis"
			if description_text:
				description_text.text = "Perhatikan jalur musuh dan tempatkan Tower Firewall di lokasi strategis.\n\nPrioritaskan phishing yang paling dekat dengan server.\n\nJangan biarkan phishing mencapai server.\n\nGunakan slot tower yang tersedia jika jumlah musuh bertambah."
				description_text.scroll_to_line(0)
			
			_tambah_stat_item("Taktik 1", "Bangun tower di persimpangan atau dekat tikungan jalur.")
			_tambah_stat_item("Taktik 2", "Kumpulkan Data Packet dari musuh yang hancur.")
			_tambah_stat_item("Taktik 3", "Panggil Cyber Guard untuk menghadang musuh di jalur.")
			
			if next_button:
				next_button.text = "LANJUTKAN GAME ▶"
				
	if progress_label:
		progress_label.text = "%d / %d" % [page, TOTAL_PAGES]
		
	if next_button and is_instance_valid(next_button):
		next_button.grab_focus()

func _bersihkan_stats() -> void:
	if not stats_container:
		return
	for child in stats_container.get_children():
		child.queue_free()

func _tambah_stat_item(kunci: String, nilai: String) -> void:
	if not stats_container:
		return
	var label = Label.new()
	label.add_theme_font_size_override("font_size", 12)
	label.text = "• %s: %s" % [kunci, nilai]
	label.add_theme_color_override("font_color", Color(0.8, 0.95, 1.0, 0.9))
	stats_container.add_child(label)

func _selesaikan_tutorial() -> void:
	if is_finished:
		return
	is_finished = true
	tutorial_finished.emit()
	queue_free()
