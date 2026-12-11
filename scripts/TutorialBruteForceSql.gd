extends CanvasLayer

## Script Pengontrol Tutorial Musuh Level 3 (Brute Force & SQL Injection) serta Tower IDS / IPS
## Menyediakan panduan edukasi keamanan jaringan saat musuh Brute Force & SQL Injection (Level 3, Wave 3) pertama muncul.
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
@onready var prev_button: Button = get_node_or_null("DialogPanel/MarginContainer/MainVBox/ButtonsHBox/PrevButton")
@onready var skip_button: Button = $DialogPanel/MarginContainer/MainVBox/ButtonsHBox/SkipButton

var current_page: int = 1
const TOTAL_PAGES: int = 4
var is_finished: bool = false

var tex_brute_force: AtlasTexture = null
var tex_sql_injection: AtlasTexture = null
var tex_ids_ips: Texture2D = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 105
	
	_siapkan_tekstur()
	
	if next_button:
		next_button.pressed.connect(_on_next_pressed)
	if prev_button:
		prev_button.pressed.connect(_on_prev_pressed)
	if skip_button:
		skip_button.pressed.connect(_on_skip_pressed)
		
	current_page = 1
	_tampilkan_halaman(current_page)
	
	call_deferred("_setup_focus")

func _setup_focus() -> void:
	if next_button and is_instance_valid(next_button):
		next_button.grab_focus()

func _siapkan_tekstur() -> void:
	# 1. Tekstur Brute Force (Karasu Tengu Idle: 128x128)
	var path_brute := "res://assets/musuh/yokai/Karasu_tengu/Idle.png"
	if ResourceLoader.exists(path_brute):
		var sheet = load(path_brute) as Texture2D
		if sheet:
			tex_brute_force = AtlasTexture.new()
			tex_brute_force.atlas = sheet
			tex_brute_force.region = Rect2(0, 0, 128, 128)
			
	# 2. Tekstur SQL Injection (Kitsune Idle: 128x128)
	var path_sql := "res://assets/musuh/yokai/Kitsune/Idle.png"
	if ResourceLoader.exists(path_sql):
		var sheet = load(path_sql) as Texture2D
		if sheet:
			tex_sql_injection = AtlasTexture.new()
			tex_sql_injection.atlas = sheet
			tex_sql_injection.region = Rect2(0, 0, 128, 128)
			
	# 3. Tekstur Menara IDS / IPS (Aset 15.png)
	var path_tower := "res://assets/tower-baru/PNG/15.png"
	if ResourceLoader.exists(path_tower):
		tex_ids_ips = load(path_tower) as Texture2D

func _input(event: InputEvent) -> void:
	if is_finished:
		return
	if event.is_action_pressed("ui_accept"):
		_on_next_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		_on_skip_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left"):
		_on_prev_pressed()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_right"):
		_on_next_pressed()
		get_viewport().set_input_as_handled()

func _on_next_pressed() -> void:
	if is_finished:
		return
	if current_page < TOTAL_PAGES:
		current_page += 1
		_tampilkan_halaman(current_page)
	else:
		_selesaikan_tutorial()

func _on_prev_pressed() -> void:
	if is_finished:
		return
	if current_page > 1:
		current_page -= 1
		_tampilkan_halaman(current_page)

func _on_skip_pressed() -> void:
	_selesaikan_tutorial()

func _tampilkan_halaman(page: int) -> void:
	_bersihkan_stats()
	
	if prev_button:
		prev_button.visible = (page > 1)
		
	match page:
		1:
			# HALAMAN 1 — PENGENALAN BRUTE FORCE ATTACK
			if title_label:
				title_label.text = "ANCAMAN BARU: BRUTE FORCE DETECTED!"
			if enemy_sprite:
				enemy_sprite.texture = tex_brute_force
			if enemy_name_label:
				enemy_name_label.text = "Brute Force"
			if visual_caption:
				visual_caption.text = "Penyerang Autentikasi Sistematis"
			if description_text:
				description_text.text = "[b]Brute Force Attack[/b] adalah metode serangan siber di mana penyerang mencoba menebak kredensial autentikasi (seperti username, kata sandi, PIN, atau kunci enkripsi) dengan mencoba [b]seluruh kombinasi yang memungkinkan secara masif dan berulang[/b] sampai berhasil menembus akun.\n\nDalam materi keamanan jaringan, serangan ini mengeksploitasi kata sandi lemah dan ketiadaan pembatasan jumlah percobaan login ([i]rate limiting / account lockout[/i]). Bila berhasil, peretas memperoleh [color=#ff6b6b][b]akses tidak sah (unauthorized access)[/b][/color] ke sistem internal.\n\nDi Level 3 ini, Brute Force hadir bertubuh kekar dengan [b]HP yang sangat tebal[/b] dan pukulan melee mematikan.\n\n[color=#ffa94d][b]Hentikan lajunya sebelum membobol kredensial Mainframe Server![/b][/color]"
				description_text.scroll_to_line(0)
				
			_tambah_stat_item("Nama Ancaman", "Brute Force Attack")
			_tambah_stat_item("Materi Siber", "Eksploitasi Autentikasi & Password Guessing Otomatis")
			_tambah_stat_item("Kecepatan Gerak", "Lambat (Speed: 30 px/dtk)")
			_tambah_stat_item("Ketahanan", "Sangat Tebal (HP base: 280, meningkat tiap wave)")
			_tambah_stat_item("Tipe Kerusakan", "Serangan fisik melee berdaya hancur tinggi ke pertahanan")
			
			if next_button:
				next_button.text = "LANJUT ▶"
				
		2:
			# HALAMAN 2 — PENGENALAN SQL INJECTION (SQLi)
			if title_label:
				title_label.text = "ANCAMAN BARU: SQL INJECTION (SQLi)!"
			if enemy_sprite:
				enemy_sprite.texture = tex_sql_injection
			if enemy_name_label:
				enemy_name_label.text = "SQL Injection"
			if visual_caption:
				visual_caption.text = "Penyusup & Perusak Basis Data"
			if description_text:
				description_text.text = "[b]SQL Injection (SQLi)[/b] adalah teknik eksploitasi celah keamanan pada lapisan aplikasi basis data di mana penyerang [b]menyisipkan instruksi SQL berbahaya[/b] ke dalam input form atau parameter URL (misalnya: [code]' OR '1'='1[/code]).\n\nDalam materi keamanan jaringan dan web, SQL Injection memungkinkan penyerang memanipulasi query database sehingga dapat [b]mencuri data sensitif (data breach)[/b], memodifikasi atau menghapus basis data, melewati verifikasi login, hingga mengeksekusi kontrol penuh terhadap server backend.\n\nDi Level 3 ini, SQL Injection bergerak [color=#ffe066][b]sangat cepat dan lincah[/b][/color] membawa semburan api kode injeksi berbahaya.\n\n[color=#ff8787][b]Cegah penetrasi musuh ini ke dalam database server inti![/b][/color]"
				description_text.scroll_to_line(0)
				
			_tambah_stat_item("Nama Ancaman", "SQL Injection (SQLi)")
			_tambah_stat_item("Materi Siber", "Injeksi Kode Query Berbahaya pada Basis Data")
			_tambah_stat_item("Kecepatan Gerak", "Sangat Cepat & Lincah (Speed: 50 px/dtk)")
			_tambah_stat_item("Ketahanan", "Menengah (HP base: 200, meningkat tiap wave)")
			_tambah_stat_item("Bahaya Siber", "Penetrasi data langsung & manipulasi catatan server")
			
			if next_button:
				next_button.text = "LANJUT ▶"
				
		3:
			# HALAMAN 3 — TOWER PENANGKAL EFEKTIF: IDS / IPS
			if title_label:
				title_label.text = "TOWER PENANGKAL EFEKTIF: IDS / IPS!"
			if enemy_sprite:
				enemy_sprite.texture = tex_ids_ips if tex_ids_ips else tex_brute_force
			if enemy_name_label:
				enemy_name_label.text = "Tower IDS / IPS"
			if visual_caption:
				visual_caption.text = "Intrusion Detection & Prevention System"
			if description_text:
				description_text.text = "Kedua ancaman berbahaya ini sanggup dihancurkan dengan [b]Tower IDS / IPS[/b]!\n\n[b]Materi Keamanan Jaringan: Apa itu IDS & IPS?[/b]\n• [b]IDS (Intrusion Detection System)[/b]: Memantau dan menganalisis lalu lintas jaringan secara real-time untuk mendeteksi tanda intrusi, aktivitas anomali, dan serangan siber.\n• [b]IPS (Intrusion Prevention System)[/b]: Lapisan keamanan aktif proaktif yang langsung [color=#38d9a9][b]memblokir paket berbahaya, memutus koneksi penyerang, dan mereset sesi[/b][/color] sebelum serangan menyentuh database.\n\nTower IDS/IPS melakukan [i]Deep Packet Inspection[/i] (DPI) dan menembakkan proyektil energi cyber yang memberikan [color=#38d9a9][b]2x Critical Damage (200% Damage)[/b][/color] khusus ke Brute Force dan SQL Injection!\n\n[color=#38d9a9][b]Tower IDS/IPS kini DIBUKA KUNCINYA dan siap dibangun![/b][/color]"
				description_text.scroll_to_line(0)
				
			_tambah_stat_item("Tower Efektif", "Tower IDS / IPS (Biaya: 5 Data Packet)")
			_tambah_stat_item("Efektivitas Taktis", "SANGAT KUAT vs BRUTE FORCE & SQL INJECTION (2x Damage)")
			_tambah_stat_item("Mekanisme Siber", "Deep Packet Inspection (DPI) & Active Threat Prevention")
			_tambah_stat_item("Jarak Tembak", "180 px (Lv 1) s/d 280 px (Lv 3)")
			_tambah_stat_item("Status Mekanisme", "Resmi Terbuka Mulai Wave 3 Ini!")
			
			if next_button:
				next_button.text = "LANJUT ▶"
				
		4:
			# HALAMAN 4 — TAKTIK PERTAHANAN LEVEL 3
			if title_label:
				title_label.text = "STRATEGI PERTAHANAN CORE MAINFRAME"
			if enemy_sprite:
				enemy_sprite.texture = tex_ids_ips
			if enemy_name_label:
				enemy_name_label.text = "Protokol Keamanan"
			if visual_caption:
				visual_caption.text = "Pertahanan Multi-Lapisan (Defense in Depth)"
			if description_text:
				description_text.text = "[b]Tower IDS / IPS kini telah TERSEDIA[/b] di seluruh slot neon!\n\n[b]Panduan Taktis Kombinasi Pertahanan:[/b]\n1. [b]Fokus IDS / IPS[/b]: Bangun Tower IDS/IPS di dekat tikungan jalur untuk memusnahkan Brute Force dan memotong laju SQL Injection.\n2. [b]Tahan dengan Cyber Guard[/b]: Gunakan Cyber Guard di dekat Firewall agar Brute Force tertahan di area tembakan IDS/IPS lebih lama.\n3. [b]Basmi Malware & Ransomware[/b]: Pertahankan Tower Antivirus & Fire Wizard untuk membersihkan malware dan ransomware yang ikut menyerang.\n4. [b]Upgrade Tower[/b]: Tingkatkan Tower IDS/IPS ke Level 2 & 3 untuk menambah daya rusak dan jangkauan area!\n\n[color=#38d9a9][b]Bangun Tower IDS/IPS sekarang dan amankan Mainframe hingga Wave 8![/b][/color]"
				description_text.scroll_to_line(0)
				
			_tambah_stat_item("Taktik 1", "Bangun minimal 2-3 Tower IDS/IPS di jalur utama musuh.")
			_tambah_stat_item("Taktik 2", "Upgrade Tower IDS/IPS untuk daya tembak maksimal.")
			_tambah_stat_item("Taktik 3", "Kombinasikan Firewall, Antivirus, dan IDS/IPS untuk pertahanan menyeluruh.")
			
			if next_button:
				next_button.text = "MULAI MEMBANGUN ▶"
				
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
	label.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0, 0.9))
	stats_container.add_child(label)

func _selesaikan_tutorial() -> void:
	if is_finished:
		return
	is_finished = true
	tutorial_finished.emit()
	queue_free()
