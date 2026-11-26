extends Node

## AudioManager: Manajer Musik Latar (BGM) & Efek Suara
## Menghadirkan atmosfer musik perang / strategi bertema Kingdom Rush yang dinamis.
## Berjalan sebagai Autoload (process_mode = PROCESS_MODE_ALWAYS) agar tidak terputus saat pause/game over.

const PATH_BATTLE_BGM: String = "res://assets/audio/music/battle_theme.mp3"
var battle_stream: AudioStream = null

var bgm_player: AudioStreamPlayer = null
var volume_normal_db: float = -8.0
var volume_duck_db: float = -16.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_inisialisasi_player()
	
	# Muat stream musik
	if ResourceLoader.exists(PATH_BATTLE_BGM):
		battle_stream = load(PATH_BATTLE_BGM)
		if battle_stream is AudioStreamMP3:
			(battle_stream as AudioStreamMP3).loop = true
			
	putar_musik_tempur()

func _inisialisasi_player() -> void:
	if not bgm_player:
		bgm_player = AudioStreamPlayer.new()
		bgm_player.name = "BGMPlayer"
		bgm_player.bus = "Master"
		bgm_player.volume_db = volume_normal_db
		bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(bgm_player)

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
