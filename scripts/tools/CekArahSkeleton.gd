@tool
extends SceneTree

func _init() -> void:
	var skel_path = "res://assets/musuh/skeleton/Skeleton_Archer/"
	var img_walk = Image.load_from_file(ProjectSettings.globalize_path(skel_path + "Walk.png"))
	var img_hurt = Image.load_from_file(ProjectSettings.globalize_path(skel_path + "Hurt.png"))
	var img_dead = Image.load_from_file(ProjectSettings.globalize_path(skel_path + "Dead.png"))
	
	# Mari kita cek apakah skeleton menghadap kiri atau kanan di Walk.png frame 0
	# Di Enemy.gd saat ini, bagaimana arah hadap diatur?
	print("Mengecek hadap skeleton di Enemy.gd...")
	quit(0)
