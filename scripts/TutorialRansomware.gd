extends CanvasLayer

## Script Pengontrol Tutorial Musuh Ransomware — Network Defender
## Menyediakan panduan edukasi keamanan siber saat musuh Ransomware (Level 2, Wave 3) pertama muncul.
## Berjalan di process_mode = PROCESS_MODE_ALWAYS agar tetap aktif saat game di-pause.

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

var tex_ransomware: AtlasTexture = null
var tex_antivirus: Texture2D = null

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
	# Ambil frame idle (frame 0: 128x128) dari aset Minotaur_2
	var path_sheet := "res://assets/musuh/minotaur/Minotaur_2/Idle.png"
	if ResourceLoader.exists(path_sheet):
		var sheet = load(path_sheet) as Texture2D
		if sheet:
			tex_ransomware = AtlasTexture.new()
			tex_ransomware.atlas = sheet
			tex_ransomware.region = Rect2(0, 0, 128, 128)
	
	# Muat tekstur menara Antivirus (Aset 12.png) sebagai konter Ransomware
	var path_tower := "res://assets/tower-baru/PNG/12.png"
	if ResourceLoader.exists(path_tower):
		tex_antivirus = load(path_tower) as Texture2D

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
			# HALAMAN 1 — PENGENALAN RANSOMWARE
			if title_label:
				title_label.text = "ANCAMAN BARU: RANSOMWARE!"
			if enemy_sprite:
				enemy_sprite.texture = tex_ransomware
			if enemy_name_label:
				enemy_name_label.text = "Ransomware"
			if visual_caption:
				visual_caption.text = "Monster Penyandera Data"
			if description_text:
				description_text.text = "Ransomware adalah jenis malware yang [b]mengunci atau mengenkripsi data[/b] korban, lalu meminta tebusan (uang) agar data bisa dibuka kembali.\n\nDalam dunia keamanan jaringan, ransomware termasuk serangan paling berbahaya karena bisa melumpuhkan seluruh sistem hanya dengan satu infeksi.\n\nDi Level 2 ini, Ransomware muncul sebagai monster Minotaur yang [b]tebal dan lambat[/b], namun serangannya sangat merusak.\n\n[color=#ffb300][b]Ransomware mulai menyerbu pada Wave 3. Hentikan sebelum menyentuh server![/b][/color]"
				description_text.scroll_to_line(0)
			
			_tambah_stat_item("Nama Ancaman", "Ransomware")
			_tambah_stat_item("Tipe Serangan", "Penguncian & Enkripsi Data (Ransom)")
			_tambah_stat_item("Kecepatan Gerak", "Lambat (Speed: 36 px/dtk)")
			_tambah_stat_item("Ketahanan", "Tebal (HP base: 220, naik tiap wave)")
			_tambah_stat_item("Ancaman", "Damage serangan besar ke prajurit & tower")
			
			if next_button:
				next_button.text = "LANJUT ▶"
				
		2:
			# HALAMAN 2 — TOWER PENANGKAL: ANTIVIRUS
			if title_label:
				title_label.text = "TOWER EFEKTIF: ANTIVIRUS"
			if enemy_sprite:
				enemy_sprite.texture = tex_antivirus if tex_antivirus else tex_ransomware
			if enemy_name_label:
				enemy_name_label.text = "Tower Antivirus"
			if visual_caption:
				visual_caption.text = "Pemindai & Pembersih Ransomware"
			if description_text:
				description_text.text = "Ransomware sanggup dilawan dengan [b]Tower Antivirus[/b]!\n\n[b]Apa itu Antivirus?[/b] Dalam keamanan jaringan, antivirus ([i]antimalware[/i]) adalah perangkat lunak yang memindai, mendeteksi, memblokir, dan membersihkan program berbahaya sebelum merusak sistem.\n\nTower Antivirus adalah [b]konter utama Ransomware[/b] dan Malware. Serangannya memberi [b]damage 2x lipat[/b] ke keduanya.\n\n[color=#38bdf8][b]Bangun Tower Antivirus di dekat jalur agar Ransomware hancur sebelum mencapai server![/b][/color]"
				description_text.scroll_to_line(0)
			
			_tambah_stat_item("Tower Rekomendasi", "Tower Antivirus (Biaya: 5 Data Packet)")
			_tambah_stat_item("Efektivitas", "Sangat kuat vs RANSOMWARE & MALWARE (2x damage)")
			_tambah_stat_item("Kelemahan", "Damage lebih kecil vs PHISHING & DDOS")
			_tambah_stat_item("Unit Pendukung", "Fire Wizard (kuat vs Ransomware)")
			_tambah_stat_item("Catatan", "Firewall & Cyber Guard tetap bisa menyerang Ransomware, tapi damage lebih kecil")
			
			if next_button:
				next_button.text = "LANJUT ▶"
				
		3:
			# HALAMAN 3 — STRATEGI MELAWAN RANSOMWARE
			if title_label:
				title_label.text = "STRATEGI MELAWAN RANSOMWARE"
			if enemy_sprite:
				enemy_sprite.texture = tex_ransomware
			if enemy_name_label:
				enemy_name_label.text = "Taktik Bertahan"
			if visual_caption:
				visual_caption.text = "Protokol Anti-Ransomware"
			if description_text:
				description_text.text = "Karena Ransomware bertubuh tebal, [b]satu tembakan tidak cukup[/b]. Bangun beberapa Tower Antivirus dan lakukan [b]upgrade[/b] untuk menambah damage.\n\nManfaatkan [b]Cyber Guard[/b] di Tower Firewall untuk menahan laju Ransomware di jalur, sehingga Tower Antivirus punya waktu menembak lebih banyak.\n\nKombinasikan dengan [b]Fire Wizard[/b] agar damage magic ke Ransomware berlipat.\n\n[color=#7dffb0][b]Kumpulkan Data Packet dari musuh yang hancur untuk terus memperkuat pertahanan![/b][/color]"
				description_text.scroll_to_line(0)
			
			_tambah_stat_item("Taktik 1", "Pasang minimal 2 Tower Antivirus di jalur Ransomware.")
			_tambah_stat_item("Taktik 2", "Upgrade Tower Antivirus untuk menambah damage.")
			_tambah_stat_item("Taktik 3", "Hadang dengan Cyber Guard agar Ransomware tertahan di area tembak.")
			
			if next_button:
				next_button.text = "MULAI BERTAHAN ▶"
				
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
	label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.75, 0.9))
	stats_container.add_child(label)

func _selesaikan_tutorial() -> void:
	if is_finished:
		return
	is_finished = true
	tutorial_finished.emit()
	queue_free()
