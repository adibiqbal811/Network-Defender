extends Node

## AudioManager: Manajer Musik Latar (BGM) & Efek Suara (SFX)
## Menghadirkan atmosfer musik perang / strategi bertema Kingdom Rush yang dinamis,
## serta efek suara tombol (click sound) universal di setiap elemen tombol dalam game.
## Berjalan sebagai Autoload (process_mode = PROCESS_MODE_ALWAYS) agar tidak terputus saat pause/game over.

const PATH_BATTLE_BGM: String = "res://assets/audio/music/battle_theme.mp3"
const PATH_SFX_CLICK: String = "res://assets/audio/sfx/button_click.wav"
const PATH_SFX_CONFIRM: String = "res://assets/audio/sfx/button_confirm.wav"
const PATH_SFX_HOVER: String = "res://assets/audio/sfx/button_hover.wav"

# SFX Serangan Karakter
const PATH_SFX_TOWER_FIREWALL: String = "res://assets/audio/sfx/sfx_tower_firewall.wav"
const PATH_SFX_TOWER_ANTIVIRUS: String = "res://assets/audio/sfx/sfx_tower_antivirus.wav"
const PATH_SFX_CYBER_GUARD: String = "res://assets/audio/sfx/sfx_cyber_guard.wav"
const PATH_SFX_FIRE_WIZARD: String = "res://assets/audio/sfx/sfx_fire_wizard.wav"
const PATH_SFX_ENEMY_PHISHING: String = "res://assets/audio/sfx/sfx_enemy_phishing.wav"
const PATH_SFX_ENEMY_DDOS: String = "res://assets/audio/sfx/sfx_enemy_ddos.wav"
const PATH_SFX_ENEMY_BRUTE: String = "res://assets/audio/sfx/sfx_enemy_boss.wav"

var battle_stream: AudioStream = null
var sfx_click_stream: AudioStream = null
var sfx_confirm_stream: AudioStream = null
var sfx_hover_stream: AudioStream = null

var sfx_tower_firewall_stream: AudioStream = null
var sfx_tower_antivirus_stream: AudioStream = null
var sfx_cyber_guard_stream: AudioStream = null
var sfx_fire_wizard_stream: AudioStream = null
var sfx_enemy_phishing_stream: AudioStream = null
var sfx_enemy_ddos_stream: AudioStream = null
var sfx_enemy_brute_stream: AudioStream = null

var bgm_player: AudioStreamPlayer = null
var volume_normal_db: float = -8.0
var volume_duck_db: float = -16.0

# Pool AudioStreamPlayer untuk Efek Suara (SFX)
const SFX_POOL_SIZE: int = 8
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_volume_db: float = -1.5
var last_click_time_msec: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_inisialisasi_player()
	_inisialisasi_sfx_pool()
	_muat_aset_audio()
	
	# Otomatis hubungkan sound effect klik ke seluruh tombol di dalam game
	_hubungkan_semua_tombol_di_scene()
	
	putar_musik_tempur()

func _inisialisasi_player() -> void:
	if not bgm_player:
		bgm_player = AudioStreamPlayer.new()
		bgm_player.name = "BGMPlayer"
		bgm_player.bus = "Master"
		bgm_player.volume_db = volume_normal_db
		bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(bgm_player)

func _inisialisasi_sfx_pool() -> void:
	for i in range(SFX_POOL_SIZE):
		var p = AudioStreamPlayer.new()
		p.name = "SFXPlayer_%d" % i
		p.bus = "Master"
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)
		sfx_players.append(p)

func _muat_aset_audio() -> void:
	# Muat stream musik
	if ResourceLoader.exists(PATH_BATTLE_BGM):
		battle_stream = load(PATH_BATTLE_BGM)
		if battle_stream is AudioStreamMP3:
			(battle_stream as AudioStreamMP3).loop = true
			
	# Muat stream SFX tombol
	if ResourceLoader.exists(PATH_SFX_CLICK):
		sfx_click_stream = load(PATH_SFX_CLICK)
	if ResourceLoader.exists(PATH_SFX_CONFIRM):
		sfx_confirm_stream = load(PATH_SFX_CONFIRM)
	if ResourceLoader.exists(PATH_SFX_HOVER):
		sfx_hover_stream = load(PATH_SFX_HOVER)
		
	# Muat stream SFX serangan tiap karakter
	if ResourceLoader.exists(PATH_SFX_TOWER_FIREWALL):
		sfx_tower_firewall_stream = load(PATH_SFX_TOWER_FIREWALL)
	if ResourceLoader.exists(PATH_SFX_TOWER_ANTIVIRUS):
		sfx_tower_antivirus_stream = load(PATH_SFX_TOWER_ANTIVIRUS)
	if ResourceLoader.exists(PATH_SFX_CYBER_GUARD):
		sfx_cyber_guard_stream = load(PATH_SFX_CYBER_GUARD)
	if ResourceLoader.exists(PATH_SFX_FIRE_WIZARD):
		sfx_fire_wizard_stream = load(PATH_SFX_FIRE_WIZARD)
	if ResourceLoader.exists(PATH_SFX_ENEMY_PHISHING):
		sfx_enemy_phishing_stream = load(PATH_SFX_ENEMY_PHISHING)
	if ResourceLoader.exists(PATH_SFX_ENEMY_DDOS):
		sfx_enemy_ddos_stream = load(PATH_SFX_ENEMY_DDOS)
	if ResourceLoader.exists(PATH_SFX_ENEMY_BRUTE):
		sfx_enemy_brute_stream = load(PATH_SFX_ENEMY_BRUTE)

# --- SISTEM OTOMATISASI SUARA TOMBOL ---
func _hubungkan_semua_tombol_di_scene() -> void:
	get_tree().node_added.connect(_on_node_added)
	_pindai_tombol_rekursif(get_tree().root)

func _pindai_tombol_rekursif(node: Node) -> void:
	if node is BaseButton:
		_daftarkan_tombol(node as BaseButton)
	for child in node.get_children():
		_pindai_tombol_rekursif(child)

func _on_node_added(node: Node) -> void:
	if node is BaseButton:
		_daftarkan_tombol(node as BaseButton)

func _daftarkan_tombol(btn: BaseButton) -> void:
	if not btn.pressed.is_connected(_on_button_pressed):
		btn.pressed.connect(_on_button_pressed)

func _on_button_pressed() -> void:
	var now = Time.get_ticks_msec()
	# Debounce 30ms mencegah double trigger bersamaan
	if now - last_click_time_msec < 30:
		return
	last_click_time_msec = now
	putar_sfx_klik()

## Memutar suara klik tombol dengan sedikit variasi pitch organik
func putar_sfx_klik(pitch: float = 1.0) -> void:
	if not sfx_click_stream:
		return
	var variasi_pitch = pitch * randf_range(0.96, 1.04)
	putar_sfx(sfx_click_stream, sfx_volume_db, variasi_pitch)

## Memutar suara konfirmasi / upgrade / sukses
func putar_sfx_confirm(pitch: float = 1.0) -> void:
	if not sfx_confirm_stream:
		return
	putar_sfx(sfx_confirm_stream, sfx_volume_db + 1.0, pitch)

# --- SFX SERANGAN MASING-MASING KARAKTER ---
## 1. Tower Firewall: Lemparan batu / ketapel berat
func putar_sfx_tower_firewall() -> void:
	if sfx_tower_firewall_stream:
		putar_sfx(sfx_tower_firewall_stream, -2.5, randf_range(0.95, 1.05))

## 2. Tower Antivirus (IDS/IPS): Ledakan bom api dahsyat & dentuman gelombang kejut
func putar_sfx_tower_antivirus() -> void:
	if sfx_tower_antivirus_stream:
		putar_sfx(sfx_tower_antivirus_stream, -0.5, randf_range(0.95, 1.05))

## 3. Cyber Guard: Tebasan pedang besi & ayunan bilah tajam
func putar_sfx_cyber_guard() -> void:
	if sfx_cyber_guard_stream:
		putar_sfx(sfx_cyber_guard_stream, -2.0, randf_range(0.95, 1.05))

## 4. Fire Wizard: Hembusan kobaran api realistis & letupan bara membara
func putar_sfx_fire_wizard() -> void:
	if sfx_fire_wizard_stream:
		putar_sfx(sfx_fire_wizard_stream, -1.5, randf_range(0.95, 1.05))

## 5. Musuh Archer (Skeleton Archer / Phishing): Petikan busur tulang & desingan panah melesat
func putar_sfx_enemy_phishing() -> void:
	if sfx_enemy_phishing_stream:
		putar_sfx(sfx_enemy_phishing_stream, -2.0, randf_range(0.95, 1.05))

## 6. Musuh Tengkorak (Skeleton Warrior / DDoS): Gemeretak tulang belulang & tebasan pedang karat
func putar_sfx_enemy_ddos() -> void:
	if sfx_enemy_ddos_stream:
		putar_sfx(sfx_enemy_ddos_stream, -1.8, randf_range(0.95, 1.05))

## 7. Brute Force (Karasu Tengu): hantaman berat. Memakai SFX boss yang belum terpakai.
func putar_sfx_enemy_brute_force() -> void:
	if sfx_enemy_brute_stream:
		putar_sfx(sfx_enemy_brute_stream, -1.2, randf_range(0.94, 1.02))

## 8. SQL Injection (Kitsune): semburan api kitsune tajam & magis (pitch tinggi distorsi unik)
func putar_sfx_enemy_sql_injection() -> void:
	if sfx_fire_wizard_stream:
		putar_sfx(sfx_fire_wizard_stream, -0.8, randf_range(1.25, 1.38))

## Memutar sound effect dari pool
func putar_sfx(stream: AudioStream, vol_db: float = -2.0, pitch: float = 1.0) -> void:
	if not stream:
		return
		
	# Cari player yang sedang tidak memutar audio
	for p in sfx_players:
		if not p.playing:
			p.stream = stream
			p.volume_db = vol_db
			p.pitch_scale = pitch
			p.play()
			return
			
	# Jika semua sedang aktif, pakai player pertama
	if sfx_players.size() > 0:
		var p = sfx_players[0]
		p.stream = stream
		p.volume_db = vol_db
		p.pitch_scale = pitch
		p.play()

# --- SISTEM MUSIK LATAR (BGM) ---
## Memulai pemutaran musik tempur Kingdom Rush
func putar_musik_tempur() -> void:
	if not bgm_player:
		_inisialisasi_player()
		
	if not battle_stream and ResourceLoader.exists(PATH_BATTLE_BGM):
		battle_stream = load(PATH_BATTLE_BGM)
		if battle_stream is AudioStreamMP3:
			(battle_stream as AudioStreamMP3).loop = true
			
	if battle_stream:
		if bgm_player.stream != battle_stream or not bgm_player.playing:
			bgm_player.stream = battle_stream
			bgm_player.volume_db = volume_normal_db
			bgm_player.play()

## Menghentikan musik latar
func hentikan_musik() -> void:
	if bgm_player and bgm_player.playing:
		bgm_player.stop()

## Mengatur volume musik latar (dalam dB)
func set_volume_bgm(db: float) -> void:
	volume_normal_db = db
	if bgm_player:
		bgm_player.volume_db = db

## Meredupkan / ducking musik saat layar Game Over / Menu Pause
func redam_musik(redam: bool, durasi: float = 0.5) -> void:
	if not bgm_player:
		return
	var target_db = volume_duck_db if redam else volume_normal_db
	var tw = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_property(bgm_player, "volume_db", target_db, durasi)
