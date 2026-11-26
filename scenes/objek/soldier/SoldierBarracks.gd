class_name SoldierBarracks
extends Node2D

## Pengelola Kelompok 5 Prajurit (Soldier Group / Pos Penjagaan Jaringan)
## Mengatur formasi penempatan 5 prajurit agar tidak bertumpuk, memantau HP & status prajurit aktif.

@export var soldier_scene: PackedScene = preload("res://scenes/objek/soldier/Soldier.tscn")
@export var total_soldiers: int = 5
@export var guard_rally_offset: Vector2 = Vector2.ZERO

signal soldier_status_changed(active_count: int, total_count: int)

var soldiers: Array[Soldier] = []

# Formasi 5 titik strategis agar prajurit tidak saling bertumpuk (offset dari pusat)
const FORMATION_OFFSETS: Array[Vector2] = [
	Vector2(0, 0),       # Tengah
	Vector2(-36, -22),   # Kiri Atas
	Vector2(36, -22),    # Kanan Atas
	Vector2(-32, 26),    # Kiri Bawah
	Vector2(32, 26)      # Kanan Bawah
]

func _ready() -> void:
	z_index = 10
	call_deferred("spawn_all_soldiers")

func spawn_all_soldiers() -> void:
	for i in range(total_soldiers):
		if not soldier_scene:
			break
			
		var soldier_inst = soldier_scene.instantiate() as Soldier
		if not soldier_inst:
			continue
			
		var offset = FORMATION_OFFSETS[i % FORMATION_OFFSETS.size()]
		var spawn_pos = global_position + offset
		
		soldier_inst.global_position = spawn_pos
		soldier_inst.home_position = spawn_pos
		soldier_inst.soldier_name = "Guard #%d" % (i + 1)
		
		soldier_inst.soldier_died.connect(_on_soldier_died)
		soldier_inst.soldier_respawned.connect(_on_soldier_respawned)
		
		add_child(soldier_inst)
		soldiers.append(soldier_inst)
		
	emit_status()

func _on_soldier_died(_s: Soldier) -> void:
	emit_status()

func _on_soldier_respawned(_s: Soldier) -> void:
	emit_status()

func get_active_soldier_count() -> int:
	var count = 0
	for s in soldiers:
		if is_instance_valid(s) and s.current_state != Soldier.State.DEAD:
			count += 1
	return count

func emit_status() -> void:
	var active = get_active_soldier_count()
	soldier_status_changed.emit(active, total_soldiers)
