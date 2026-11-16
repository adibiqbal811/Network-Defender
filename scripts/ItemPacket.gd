extends Node2D

@export var umur: float = 15.0
@export var tinggi_tampil: float = 45.0 # Tinggi visual di layar (piksel)
## Kecepatan animasi sprite dalam FPS (default 5.0 untuk gerakan nyala api yang tenang)
@export var jeda_animasi_fps: float = 5.0
## Amplitudo melayang naik-turun dalam piksel (halus)
@export var amplitudo_melayang: float = 3.5
## Kecepatan siklus melayang naik-turun (frekuensi sudut dalam rad/detik, 2.0 = ~3.14 detik per siklus)
@export var kecepatan_melayang: float = 2.0

var GameState: Node:
	get:
		if is_inside_tree():
			return get_tree().root.get_node_or_null("GameState")
		var ml = Engine.get_main_loop() as SceneTree
		if ml and ml.root:
			return ml.root.get_node_or_null("GameState")
		return null

var sudah_diambil: bool = false
var waktu_hidup: float = 0.0
var waktu_melayang: float = 0.0
var fase_melayang: float = 0.0
var sedang_kedip: bool = false
var tween_blink: Tween = null

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area2d: Area2D = $Area2D
@onready var cahaya_pendar: Sprite2D = get_node_or_null("CahayaPendar")
@onready var lampu_item: PointLight2D = get_node_or_null("LampuItem")

func _ready() -> void:
	z_index = 20
	add_to_group("item_packet")
	fase_melayang = randf() * TAU
	
	if area2d:
		area2d.input_event.connect(_on_area_input_event)
		
	if anim_sprite:
		# Sesuaikan skala dari tinggi asli frame (173 px)
		var s = tinggi_tampil / 173.0
		anim_sprite.scale = Vector2(s, s)
		
		# Skala kecepatan animasi sprite agar nyala api berkobar lembut dan halus
		if jeda_animasi_fps > 0:
			anim_sprite.speed_scale = jeda_animasi_fps / 10.0
		anim_sprite.play("melayang")

func _process(delta: float) -> void:
	if sudah_diambil:
		return
		
	waktu_hidup += delta
	waktu_melayang += delta
	
	# Efek melayang naik-turun sinusoidal yang halus dan tenang
	var pos_y = sin(waktu_melayang * kecepatan_melayang + fase_melayang) * amplitudo_melayang
	if anim_sprite:
		anim_sprite.position.y = pos_y
		
	# Cahaya pendar dan lampu mengikuti posisi melayang dengan pulsasi napas halus
	var pulsasi = 1.0 + sin(waktu_melayang * 2.5 + fase_melayang) * 0.12
	if cahaya_pendar:
		cahaya_pendar.position.y = pos_y
		cahaya_pendar.scale = Vector2(0.65, 0.65) * pulsasi
	if lampu_item:
		lampu_item.position.y = pos_y
		lampu_item.energy = 0.6 * pulsasi
	
	# Berkedip pada 3 detik terakhir
	if waktu_hidup >= (umur - 3.0) and not sedang_kedip:
		sedang_kedip = true
		mulai_berkedip()
		
	if waktu_hidup >= umur:
		queue_free()

func mulai_berkedip() -> void:
	tween_blink = create_tween().set_loops()
	tween_blink.tween_property(self, "modulate:a", 0.25, 0.2)
	tween_blink.tween_property(self, "modulate:a", 1.0, 0.2)

func _on_area_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if sudah_diambil:
		return
		
	var diklik = false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		diklik = true
	elif event is InputEventScreenTouch and event.pressed:
		diklik = true
		
	if diklik:
		sudah_diambil = true
		var vp = get_viewport()
		if vp:
			vp.set_input_as_handled()
		
		if GameState:
			GameState.tambah_packet(1)
			
		# Matikan tween berkedip jika ada
		if tween_blink:
			tween_blink.kill()
			
		# Animasi pop dan fade pada AnimatedSprite2D / node
		var tw = create_tween()
		tw.set_parallel(true)
		tw.tween_property(self, "scale", scale * 1.35, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "modulate:a", 0.0, 0.2)
		tw.chain().tween_callback(queue_free)
