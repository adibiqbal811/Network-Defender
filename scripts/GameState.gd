extends Node

## Autoload GameState (Network Defender)
## Mengelola status global permainan: HP server, perolehan XP, dan status akhir level.

signal health_berubah(nilai_baru: int)
signal xp_berubah(nilai_baru: int)

# Atribut Utama
var server_health: int = 100
var xp: int = 0
var hasil_level: String = "menang" # "menang" atau "kalah"

# Variabel placeholder untuk masa depan
var bandwidth: int = 45
var data_packet: int = 50
var patch: int = 2
var encryption_key: int = 1
var level_sekarang: int = 1

func reset() -> void:
	server_health = 100
	xp = 0
	hasil_level = "menang"
	health_berubah.emit(server_health)
	xp_berubah.emit(xp)

func kurangi_health(jumlah: int) -> void:
	server_health = max(0, server_health - jumlah)
	health_berubah.emit(server_health)

func tambah_xp(jumlah: int) -> void:
	xp += jumlah
	xp_berubah.emit(xp)
