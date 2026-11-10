extends Node

# Konstanta Nilai Awal
const NYAWA_AWAL: int = 5
const DATA_PACKET_AWAL: int = 3

# Variabel State Global
var nyawa: int = NYAWA_AWAL
var data_packet: int = DATA_PACKET_AWAL
var is_server_down: bool = false

# Signal
signal nyawa_berubah(nilai: int)
signal packet_berubah(nilai: int)
signal server_down

func _ready():
	reset()

func reset() -> void:
	nyawa = NYAWA_AWAL
	data_packet = DATA_PACKET_AWAL
	is_server_down = false
	nyawa_berubah.emit(nyawa)
	packet_berubah.emit(data_packet)

func kurangi_nyawa(jumlah: int = 1) -> void:
	if is_server_down:
		return
	nyawa = max(0, nyawa - jumlah)
	nyawa_berubah.emit(nyawa)
	if nyawa <= 0 and not is_server_down:
		is_server_down = true
		server_down.emit()

func tambah_packet(jumlah: int = 1) -> void:
	data_packet += jumlah
	packet_berubah.emit(data_packet)

func pakai_packet(jumlah: int) -> bool:
	if data_packet < jumlah:
		return false
	data_packet -= jumlah
	packet_berubah.emit(data_packet)
	return true
