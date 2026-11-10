extends PathFollow2D

@export var nama_serangan: String = "Phishing"
@export var hp_maks: int = 40
@export var kecepatan: float = 80.0 # piksel per detik
@export var damage_ke_server: int = 1
@export var tinggi_tampil: float = 72.0 # skala sprite agar tinggi karakter sekitar 72 px

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var hp: int
var sudah_mati: bool = false
var posisi_sebelumnya: Vector2 = Vector2.ZERO

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var bar_isi: ColorRect = $BarHP/Isi
@onready var label_nama: Label = $LabelNama

func _ready() -> void:
	add_to_group("musuh")
	hp = hp_maks
	loop = false
	rotates = false
	
	# Atur skala sprite agar tinggi karakter ~72 px
	# Karakter di dalam Walk.png memiliki tinggi piksel ~64 px
	var s = tinggi_tampil / 64.0
	sprite.scale = Vector2(s, s)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.play("jalan")
	
	if label_nama:
		label_nama.text = nama_serangan
		
	posisi_sebelumnya = global_position
	perbarui_bar_hp()

func _process(delta: float) -> void:
	if sudah_mati:
		return
		
	progress += kecepatan * delta
	
	# Hitung arah pergerakan dari perubahan posisi global
	var dx = global_position.x - posisi_sebelumnya.x
	if dx < -0.05:
		sprite.flip_h = true
	elif dx > 0.05:
		sprite.flip_h = false
	posisi_sebelumnya = global_position
	
	# Jika mencapai ujung kurva (Server)
	if progress_ratio >= 1.0:
		sudah_mati = true
		if GameState:
			GameState.kurangi_nyawa(damage_ke_server)
		queue_free()

func terima_damage(jumlah: int) -> void:
	if sudah_mati:
		return
		
	hp -= jumlah
	perbarui_bar_hp()
	
	# Efek kedip putih singkat
	var tw = create_tween()
	tw.tween_property(sprite, "modulate", Color(2.5, 2.5, 2.5, 1.0), 0.05)
	tw.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.05)
	
	if hp <= 0:
		sudah_mati = true
		remove_from_group("musuh") # Jangan ditarget lagi oleh tower lain
		
		# Fade out singkat 0.2 detik
		var fade_tw = create_tween()
		fade_tw.tween_property(self, "modulate:a", 0.0, 0.2)
		fade_tw.tween_callback(queue_free)

func perbarui_bar_hp() -> void:
	if not bar_isi:
		return
	var rasio = clamp(float(hp) / float(hp_maks), 0.0, 1.0)
	bar_isi.size.x = 36.0 * rasio
	if rasio > 0.5:
		bar_isi.color = Color(0.2, 0.9, 0.3, 0.9) # Hijau
	elif rasio > 0.25:
		bar_isi.color = Color(0.9, 0.8, 0.2, 0.9) # Kuning
	else:
		bar_isi.color = Color(0.9, 0.2, 0.2, 0.9) # Merah
