extends Node

## GameState: Singleton Pengelola Status Global Permainan
## Mengelola Nyawa Server (5), Data Packet (Uang), Gelombang, Level Terbuka, Bintang Kemenangan, dan Sinyal Game Over/Victory.

# Konstanta Nilai Awal
const NYAWA_AWAL: int = 5
const DATA_PACKET_AWAL: int = 20

# Variabel State Global
var nyawa: int = NYAWA_AWAL
var data_packet: int = DATA_PACKET_AWAL
var gelombang_terakhir: int = 1
var is_server_down: bool = false
var is_game_over: bool = false

# Sistem Progresi Level & Bintang (Semua level dibuka untuk uji coba)
var level_saat_ini: int = 1
var level_terbuka: int = 3
var bintang_level: Dictionary = {
	1: 0,
	2: 0,
	3: 0
}

# Penanda pembuka (dialog cerita + panduan) sudah pernah ditampilkan.
# Tidak direset oleh reset() agar intro hanya muncul saat memulai game baru,
# bukan pada retry / main ulang level.
var intro_awal_sudah_ditampilkan: bool = false

# Sinyal Global
signal nyawa_berubah(nilai: int)
signal packet_berubah(nilai: int)
signal server_down
signal game_over(info_game: Dictionary)
signal victory(info_victory: Dictionary)
signal level_unlocked(nomor_level: int)

func _ready() -> void:
	reset()

func reset() -> void:
	nyawa = NYAWA_AWAL
	data_packet = DATA_PACKET_AWAL
	gelombang_terakhir = 1
	is_server_down = false
	is_game_over = false
	nyawa_berubah.emit(nyawa)
	packet_berubah.emit(data_packet)

func set_gelombang(nomor: int) -> void:
	gelombang_terakhir = nomor

func kurangi_nyawa(jumlah: int = 1) -> void:
	# Mencegah eksekusi berulang jika game over sudah terjadi
	if is_game_over or is_server_down:
		return
		
	# Pastikan nilai nyawa tidak pernah negatif (minimal 0)
	nyawa = maxi(0, nyawa - jumlah)
	nyawa_berubah.emit(nyawa)
	
	# Pemicu Game Over: Dijamin hanya terpanggil SATU KALI saja
	if nyawa <= 0 and not is_game_over:
		is_game_over = true
		is_server_down = true
		server_down.emit()
		game_over.emit({
			"gelombang": gelombang_terakhir,
			"packet": data_packet,
			"level": level_saat_ini
		})

func tambah_packet(jumlah: int = 1) -> void:
	data_packet += jumlah
	packet_berubah.emit(data_packet)

func pakai_packet(jumlah: int) -> bool:
	if data_packet < jumlah:
		return false
	data_packet -= jumlah
	packet_berubah.emit(data_packet)
	return true

## Menghitung bintang dan membuka level selanjutnya saat kemenangan
func selesaikan_level(no_level: int, sisa_nyawa: int) -> int:
	var bintang: int = 1
	if sisa_nyawa >= 5:
		bintang = 3
	elif sisa_nyawa >= 3:
		bintang = 2
	else:
		bintang = 1
		
	# Simpan skor bintang tertinggi
	bintang_level[no_level] = maxi(bintang_level.get(no_level, 0), bintang)
	
	# Buka level selanjutnya jika ada
	var level_baru: int = no_level + 1
	if level_baru <= 3:
		if level_baru > level_terbuka:
			level_terbuka = level_baru
			level_unlocked.emit(level_baru)
			
	var info: Dictionary = {
		"level": no_level,
		"bintang": bintang,
		"nyawa": sisa_nyawa,
		"packet": data_packet,
		"level_selanjutnya_terbuka": (level_baru <= 3)
	}
	victory.emit(info)
	return bintang
