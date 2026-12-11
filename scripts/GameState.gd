extends Node

## GameState: Singleton Pengelola Status Global Permainan
## Mengelola Nyawa Server (5), Data Packet (Uang), Gelombang, Level Terbuka, Bintang Kemenangan, dan Sinyal Game Over/Victory.

# Konstanta Nilai Awal
const NYAWA_AWAL: int = 5
const DATA_PACKET_AWAL: int = 20
const BIAYA_BOOSTER_INTEL: int = 3
const DURASI_BOOSTER_TOWER: float = 10.0
const MULTIPLIER_BOOSTER_TOWER: float = 1.3

# Variabel State Global
var nyawa: int = NYAWA_AWAL
var data_packet: int = DATA_PACKET_AWAL
var gelombang_terakhir: int = 1
var is_server_down: bool = false
var is_game_over: bool = false
var fragmen_intel: int = 0
var sisa_booster_damage: float = 0.0
var detik_booster_terakhir: int = -1

# Sistem progresi level & bintang (Level 1 terbuka awal, Level selanjutnya terbuka setelah menang)
var level_saat_ini: int = 1
var level_terbuka: int = 1
var bintang_level: Dictionary = {
	1: 0,
	2: 0,
	3: 0
}

# Penanda pembuka (dialog cerita + panduan) sudah pernah ditampilkan.
# Tidak direset oleh reset() agar intro hanya muncul saat memulai game baru,
# bukan pada retry / main ulang level.
var intro_awal_sudah_ditampilkan: bool = false

# Penanda briefing 3 tokoh Level 2 (tentang serangan jenis baru) sudah ditampilkan.
# Tidak direset oleh reset() agar tidak muncul berulang saat retry dalam sesi yang sama.
var intro_level2_sudah_ditampilkan: bool = false

# Penanda briefing 3 tokoh Level 3 (tentang ancaman Core Mainframe) sudah ditampilkan.
var intro_level3_sudah_ditampilkan: bool = false

# Penanda ancaman Malware sudah muncul pertama kali.
# Tower Antivirus hanya bisa dibangun SETELAH malware muncul (Level 2, Wave 2).
# Direset setiap sesi/level baru agar aturan "kunci awal" tetap berlaku.
var malware_sudah_muncul: bool = false

# Penanda ancaman Level 3 (Brute Force & SQL Injection) sudah muncul.
# Tower IDS / IPS hanya bisa dibangun SETELAH ancaman Level 3 muncul (Level 3, Wave 3).
# Direset setiap sesi/level baru.
var ids_ips_sudah_terbuka: bool = false

# Sinyal Global
signal nyawa_berubah(nilai: int)
signal packet_berubah(nilai: int)
signal fragmen_intel_berubah(nilai: int)
signal booster_damage_berubah(aktif: bool, detik_sisa: int)
signal server_down
signal game_over(info_game: Dictionary)
signal victory(info_victory: Dictionary)
signal level_unlocked(nomor_level: int)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	reset()

func _process(delta: float) -> void:
	if sisa_booster_damage <= 0.0:
		return
	sisa_booster_damage = maxf(0.0, sisa_booster_damage - delta)
	var detik_sisa := int(ceil(sisa_booster_damage))
	if detik_sisa != detik_booster_terakhir:
		detik_booster_terakhir = detik_sisa
		booster_damage_berubah.emit(detik_sisa > 0, detik_sisa)
	if sisa_booster_damage <= 0.0:
		detik_booster_terakhir = -1
		booster_damage_berubah.emit(false, 0)

func reset() -> void:
	nyawa = NYAWA_AWAL
	data_packet = DATA_PACKET_AWAL
	gelombang_terakhir = 1
	is_server_down = false
	is_game_over = false
	malware_sudah_muncul = false
	ids_ips_sudah_terbuka = false
	fragmen_intel = 0
	sisa_booster_damage = 0.0
	detik_booster_terakhir = -1
	nyawa_berubah.emit(nyawa)
	packet_berubah.emit(data_packet)
	fragmen_intel_berubah.emit(fragmen_intel)
	booster_damage_berubah.emit(false, 0)

## Menandai bahwa ancaman Malware sudah muncul pertama kali.
## Setelah ini, Tower Antivirus baru diperbolehkan dibangun.
func tandai_malware_muncul() -> void:
	malware_sudah_muncul = true

## Mengembalikan true jika Tower Antivirus sudah boleh dibangun.
## Di Level 3, Tower Antivirus langsung terbuka sejak awal tanpa menunggu Malware/Ransomware.
func boleh_bangun_antivirus() -> bool:
	if level_saat_ini >= 3:
		return true
	return malware_sudah_muncul

## Menandai bahwa Tower IDS / IPS sudah terbuka (Wave 3).
func buka_kunci_ids_ips() -> void:
	ids_ips_sudah_terbuka = true

## Mengembalikan true jika Tower IDS / IPS sudah boleh dibangun.
## Hanya bisa dibangun di Level 3 setelah terbuka di Wave 3.
func boleh_bangun_ids_ips() -> bool:
	if level_saat_ini < 3:
		return false
	return ids_ips_sudah_terbuka

## Menambahkan fragmen intel yang tersedia di Level 2 dan Level 3.
func tambah_fragmen_intel(jumlah: int = 1) -> void:
	if level_saat_ini < 2 or jumlah <= 0:
		return
	fragmen_intel += jumlah
	fragmen_intel_berubah.emit(fragmen_intel)

## Menukar 3 fragmen intel untuk booster damage seluruh tower selama 10 detik.
## Aktivasi ulang saat booster aktif mengulang durasi, tanpa menumpuk damage.
func gunakan_booster_intel() -> bool:
	if level_saat_ini < 2 or fragmen_intel < BIAYA_BOOSTER_INTEL:
		return false
	fragmen_intel -= BIAYA_BOOSTER_INTEL
	fragmen_intel_berubah.emit(fragmen_intel)
	sisa_booster_damage = DURASI_BOOSTER_TOWER
	detik_booster_terakhir = int(ceil(sisa_booster_damage))
	booster_damage_berubah.emit(true, detik_booster_terakhir)
	return true

func booster_damage_aktif() -> bool:
	return sisa_booster_damage > 0.0

## Security Patch memulihkan satu nyawa; saat nyawa penuh, menjadi 2 Data Packet.
func gunakan_security_patch() -> void:
	if level_saat_ini < 2 or is_game_over:
		return
	if nyawa < NYAWA_AWAL:
		nyawa += 1
		nyawa_berubah.emit(nyawa)
	else:
		tambah_packet(2)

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
