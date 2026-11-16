extends SceneTree

const DIR_RESOURCES = "res://resources/"
const DIR_OBJEK = "res://scenes/objek/"
const DIR_UI = "res://scenes/ui/"
const DIR_LAYAR = "res://scenes/layar/"
const DIR_MAP = "res://scenes/map/"

func _init():
	print("=== MEMBANGUN RESOURCE & SCENE GAMEPLAY AWAL ===")
	
	buat_resource_animasi()
	buat_scene_efek_hit()
	buat_scene_proyektil()
	buat_scene_tower()
	buat_scene_enemy()
	buat_scene_wave_spawner()
	buat_scene_item_packet()
	buat_scene_item_spawner()
	perbarui_slot_tower()
	perbarui_jalur_musuh()
	buat_scene_teks_melayang()
	buat_scene_hud()
	perbarui_game_session()
	perbarui_project_settings()
	
	print("=== SEMUA RESOURCE & SCENE GAMEPLAY BERHASIL DIBUAT ===")
	quit()

func simpan_resource(res: Resource, path: String):
	var err = ResourceSaver.save(res, path)
	if err == OK:
		print("Tersimpan resource: ", path)
	else:
		printerr("Gagal menyimpan resource: ", path, " err: ", err)

func simpan_scene(root_node: Node, path: String):
	var scene = PackedScene.new()
	var err = scene.pack(root_node)
	if err == OK:
		var save_err = ResourceSaver.save(scene, path)
		if save_err == OK:
			print("Tersimpan scene: ", path)
		else:
			printerr("Gagal menyimpan scene: ", path, " err: ", save_err)
	else:
		printerr("Gagal me-pack scene: ", path, " err: ", err)
	root_node.free()

func buat_resource_animasi():
	# 1. Shader Transparansi Hitam untuk Tower
	var shader = Shader.new()
	shader.code = """shader_type canvas_item;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.r < 0.03 && c.g < 0.03 && c.b < 0.03) {
		discard;
	}
	COLOR = c;
}
"""
	simpan_resource(shader, DIR_RESOURCES + "transparan_hitam.gdshader")
	
	var mat_tower = ShaderMaterial.new()
	mat_tower.shader = shader
	simpan_resource(mat_tower, DIR_RESOURCES + "mat_tower.tres")
	
	# 2. Material Additive untuk Proyektil & Efek
	var mat_add = CanvasItemMaterial.new()
	mat_add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	simpan_resource(mat_add, DIR_RESOURCES + "mat_additive.tres")

	# 3. AtlasTexture Tower 1 (paling kiri)
	var tex_tower_src = load("res://assets/Tower/tower 1.png")
	var atlas_tower = AtlasTexture.new()
	atlas_tower.atlas = tex_tower_src
	atlas_tower.region = Rect2(33, 21, 78, 113)
	simpan_resource(atlas_tower, DIR_RESOURCES + "texture_tower_1.tres")
	
	# 4. frames_item.tres (8 frame dari item.png, seragam 120 x 173 px)
	var tex_item_src = load("res://assets/item/item.png")
	var frames_item = SpriteFrames.new()
	if not frames_item.has_animation("melayang"):
		frames_item.add_animation("melayang")
	frames_item.set_animation_loop("melayang", true)
	frames_item.set_animation_speed("melayang", 10.0)
	var item_frame_rects = [
		Rect2(36, 0, 120, 173),
		Rect2(219, 0, 120, 173),
		Rect2(396, 0, 120, 173),
		Rect2(576, 0, 120, 173),
		Rect2(758, 0, 120, 173),
		Rect2(930, 0, 120, 173),
		Rect2(1107, 0, 120, 173),
		Rect2(1292, 0, 120, 173)
	]
	for r in item_frame_rects:
		var at = AtlasTexture.new()
		at.atlas = tex_item_src
		at.region = r
		frames_item.add_frame("melayang", at)
	simpan_resource(frames_item, DIR_RESOURCES + "frames_item.tres")

	var atlas_packet = AtlasTexture.new()
	atlas_packet.atlas = tex_item_src
	atlas_packet.region = item_frame_rects[0]
	simpan_resource(atlas_packet, DIR_RESOURCES + "texture_packet.tres")

	# AtlasTexture Border Heart (trimmed bbox: 26, 8, 909, 247)
	var tex_border = load("res://assets/border-heart/border-heart.png")
	var atlas_border = AtlasTexture.new()
	atlas_border.atlas = tex_border
	atlas_border.region = Rect2(26, 8, 909, 247)
	simpan_resource(atlas_border, DIR_RESOURCES + "texture_border_heart.tres")

	# 5. frames_phishing.tres (8 frame dari Walk.png, 128x128)
	var tex_walk = load("res://assets/musuh/skeleton/Skeleton_Archer/Walk.png")
	var frames_phishing = SpriteFrames.new()
	frames_phishing.add_animation("jalan")
	frames_phishing.set_animation_loop("jalan", true)
	frames_phishing.set_animation_speed("jalan", 10.0)
	for i in range(8):
		var at = AtlasTexture.new()
		at.atlas = tex_walk
		at.region = Rect2(i * 128, 0, 128, 128)
		frames_phishing.add_frame("jalan", at)
	simpan_resource(frames_phishing, DIR_RESOURCES + "frames_phishing.tres")

	# 6. frames_proyektil.tres (4 frame proyektil kecil baris 1 serangan-tower-1.png)
	var tex_serangan = load("res://assets/serangan-tower/serangan-tower-1.png")
	var frames_proyektil = SpriteFrames.new()
	if not frames_proyektil.has_animation("default"):
		frames_proyektil.add_animation("default")
	frames_proyektil.set_animation_loop("default", true)
	frames_proyektil.set_animation_speed("default", 12.0)
	var proy_rects = [
		Rect2(42, 26, 33, 25),
		Rect2(96, 26, 28, 26),
		Rect2(149, 28, 32, 25),
		Rect2(204, 26, 36, 23)
	]
	for r in proy_rects:
		var at = AtlasTexture.new()
		at.atlas = tex_serangan
		at.region = r
		frames_proyektil.add_frame("default", at)
	simpan_resource(frames_proyektil, DIR_RESOURCES + "frames_proyektil.tres")

	# 7. frames_hit.tres (frame ledakan/percikan baris 2 serangan-tower-1.png)
	var frames_hit = SpriteFrames.new()
	if not frames_hit.has_animation("default"):
		frames_hit.add_animation("default")
	frames_hit.set_animation_loop("default", false)
	frames_hit.set_animation_speed("default", 24.0)
	var hit_rects = [
		Rect2(243, 75, 29, 26),
		Rect2(276, 64, 66, 50),
		Rect2(354, 75, 78, 40),
		Rect2(437, 65, 54, 50),
		Rect2(501, 59, 60, 62),
		Rect2(571, 59, 66, 64),
		Rect2(648, 60, 66, 63),
		Rect2(728, 51, 68, 72),
		Rect2(800, 51, 58, 70)
	]
	for r in hit_rects:
		var at = AtlasTexture.new()
		at.atlas = tex_serangan
		at.region = r
		frames_hit.add_frame("default", at)
	simpan_resource(frames_hit, DIR_RESOURCES + "frames_hit.tres")

func buat_scene_efek_hit():
	var root = Node2D.new()
	root.name = "EfekHit"
	root.z_index = 16
	root.set_script(load("res://scripts/EfekHit.gd"))
	
	var spr = AnimatedSprite2D.new()
	spr.name = "AnimatedSprite2D"
	spr.sprite_frames = load(DIR_RESOURCES + "frames_hit.tres")
	spr.animation = "default"
	spr.autoplay = "default"
	spr.centered = true
	spr.scale = Vector2(1.08, 1.08)
	spr.material = load(DIR_RESOURCES + "mat_additive.tres")
	root.add_child(spr)
	spr.owner = root
	
	simpan_scene(root, DIR_OBJEK + "EfekHit.tscn")

func buat_scene_proyektil():
	var root = Node2D.new()
	root.name = "Proyektil"
	root.z_index = 15
	root.set_script(load("res://scripts/Proyektil.gd"))
	
	var spr = AnimatedSprite2D.new()
	spr.name = "AnimatedSprite2D"
	spr.sprite_frames = load(DIR_RESOURCES + "frames_proyektil.tres")
	spr.animation = "default"
	spr.autoplay = "default"
	spr.centered = true
	spr.material = load(DIR_RESOURCES + "mat_additive.tres")
	root.add_child(spr)
	spr.owner = root
	
	simpan_scene(root, DIR_OBJEK + "Proyektil.tscn")

func buat_scene_tower():
	var root = Node2D.new()
	root.name = "Tower"
	root.z_index = 8
	root.set_script(load("res://scripts/Tower.gd"))
	
	var spr = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = load(DIR_RESOURCES + "texture_tower_1.tres")
	spr.material = load(DIR_RESOURCES + "mat_tower.tres")
	spr.scale = Vector2(0.708, 0.708)
	spr.offset = Vector2(0, -56.5) # Alas tower tepat di origin (0, 0)
	root.add_child(spr)
	spr.owner = root
	
	var area = Area2D.new()
	area.name = "AreaJangkauan"
	var col = CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var circle = CircleShape2D.new()
	circle.radius = 200.0
	col.shape = circle
	area.add_child(col)
	root.add_child(area)
	area.owner = root
	col.owner = root
	
	var timer = Timer.new()
	timer.name = "TembakTimer"
	timer.wait_time = 0.9
	timer.autostart = true
	root.add_child(timer)
	timer.owner = root
	
	simpan_scene(root, DIR_OBJEK + "Tower.tscn")

func buat_scene_enemy():
	var root = PathFollow2D.new()
	root.name = "Enemy"
	root.loop = false
	root.rotates = false
	root.y_sort_enabled = true
	root.set_script(load("res://scripts/Enemy.gd"))
	root.set("kecepatan", 30.0)
	root.set("tinggi_tampil", 40.0)
	root.set("sebaran_samping", 28.0)
	root.set("amplitudo_goyang", 3.0)
	root.set("kecepatan_goyang", 1.0)
	root.set("variasi_kecepatan", 0.15)
	
	var badan = Node2D.new()
	badan.name = "Badan"
	badan.y_sort_enabled = true
	root.add_child(badan)
	badan.owner = root
	
	var spr = AnimatedSprite2D.new()
	spr.name = "AnimatedSprite2D"
	spr.sprite_frames = load(DIR_RESOURCES + "frames_phishing.tres")
	spr.animation = "jalan"
	spr.autoplay = "jalan"
	spr.centered = true
	spr.offset = Vector2(0, -64)
	spr.scale = Vector2(0.625, 0.625)
	spr.speed_scale = 0.667
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	badan.add_child(spr)
	spr.owner = root
	
	var marker = Marker2D.new()
	marker.name = "TitikSasaran"
	marker.position = Vector2(0, -20)
	badan.add_child(marker)
	marker.owner = root
	root.set("titik_sasaran", marker)
	
	var bar_node = Node2D.new()
	bar_node.name = "BarHP"
	bar_node.position = Vector2(0, -44)
	badan.add_child(bar_node)
	bar_node.owner = root
	
	var bar_bg = ColorRect.new()
	bar_bg.name = "Latar"
	bar_bg.size = Vector2(34, 4)
	bar_bg.position = Vector2(-17, 0)
	bar_bg.color = Color(0.15, 0.15, 0.15, 0.85)
	bar_node.add_child(bar_bg)
	bar_bg.owner = root
	
	var bar_fg = ColorRect.new()
	bar_fg.name = "Isi"
	bar_fg.size = Vector2(34, 4)
	bar_fg.position = Vector2(-17, 0)
	bar_fg.color = Color(0.2, 0.9, 0.3, 0.9)
	bar_node.add_child(bar_fg)
	bar_fg.owner = root
	
	var lbl = Label.new()
	lbl.name = "LabelNama"
	lbl.text = "Phishing"
	lbl.position = Vector2(-30, -58)
	lbl.size = Vector2(60, 14)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.9, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12, 0.95))
	lbl.add_theme_constant_override("outline_size", 3)
	badan.add_child(lbl)
	lbl.owner = root
	
	simpan_scene(root, DIR_OBJEK + "Enemy.tscn")

func buat_scene_wave_spawner():
	var root = Node.new()
	root.name = "WaveSpawner"
	root.set_script(load("res://scripts/WaveSpawner.gd"))
	
	var timer = Timer.new()
	timer.name = "SpawnTimer"
	timer.one_shot = true
	root.add_child(timer)
	timer.owner = root
	
	simpan_scene(root, DIR_OBJEK + "WaveSpawner.tscn")

func buat_scene_item_packet():
	var root = Node2D.new()
	root.name = "ItemPacket"
	root.z_index = 20
	root.set_script(load("res://scripts/ItemPacket.gd"))
	
	var pendar = Sprite2D.new()
	pendar.name = "CahayaPendar"
	pendar.material = load(DIR_RESOURCES + "mat_additive.tres")
	pendar.texture = load(DIR_RESOURCES + "texture_cahaya_item.tres")
	pendar.scale = Vector2(0.65, 0.65)
	root.add_child(pendar)
	pendar.owner = root
	
	var lampu = PointLight2D.new()
	lampu.name = "LampuItem"
	lampu.color = Color(0.35, 0.85, 1.0, 1.0)
	lampu.energy = 0.6
	lampu.texture = load(DIR_RESOURCES + "texture_cahaya_item.tres")
	lampu.texture_scale = 1.0
	root.add_child(lampu)
	lampu.owner = root
	
	var spr = AnimatedSprite2D.new()
	spr.name = "AnimatedSprite2D"
	spr.sprite_frames = load(DIR_RESOURCES + "frames_item.tres")
	spr.animation = "melayang"
	spr.autoplay = "melayang"
	spr.speed_scale = 0.5
	spr.centered = true
	spr.scale = Vector2(0.26, 0.26)
	root.add_child(spr)
	spr.owner = root
	
	var area = Area2D.new()
	area.name = "Area2D"
	var col = CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape = CircleShape2D.new()
	shape.radius = 30.0
	col.shape = shape
	area.add_child(col)
	root.add_child(area)
	area.owner = root
	col.owner = root
	
	simpan_scene(root, DIR_OBJEK + "ItemPacket.tscn")

func buat_scene_item_spawner():
	var root = Node.new()
	root.name = "ItemSpawner"
	root.set_script(load("res://scripts/ItemSpawner.gd"))
	
	var timer = Timer.new()
	timer.name = "SpawnTimer"
	timer.wait_time = 5.0
	root.add_child(timer)
	timer.owner = root
	
	simpan_scene(root, DIR_OBJEK + "ItemSpawner.tscn")

func perbarui_slot_tower():
	# Muat atau buat ulang SlotTower dengan Area2D dan script
	var root = Node2D.new()
	root.name = "SlotTower"
	root.add_to_group("slot_tower", true)
	root.set_script(load("res://scripts/SlotTower.gd"))
	
	var spr = Sprite2D.new()
	spr.name = "Bantalan"
	spr.texture = load("res://assets/Tilemap-tower/TAILS/PNG/tail_3/14.png")
	spr.scale = Vector2(0.5263158, 0.5263158)
	root.add_child(spr)
	spr.owner = root
	
	var titik = Marker2D.new()
	titik.name = "Titik"
	root.add_child(titik)
	titik.owner = root
	
	var area = Area2D.new()
	area.name = "Area2D"
	var col = CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var circle = CircleShape2D.new()
	circle.radius = 45.0
	col.shape = circle
	area.add_child(col)
	root.add_child(area)
	area.owner = root
	col.owner = root
	
	simpan_scene(root, DIR_OBJEK + "SlotTower.tscn")

func perbarui_jalur_musuh():
	# Tambahkan group jalur_musuh dan y_sort_enabled pada root JalurMusuh.tscn
	var sc = load(DIR_MAP + "JalurMusuh.tscn") as PackedScene
	var root = sc.instantiate() as Path2D
	root.add_to_group("jalur_musuh", true)
	root.y_sort_enabled = true
	var g_debug = root.get_node_or_null("GarisDebug") as CanvasItem
	if g_debug:
		g_debug.visible = false
	simpan_scene(root, DIR_MAP + "JalurMusuh.tscn")

func buat_scene_teks_melayang():
	var root = Node2D.new()
	root.name = "TeksMelayang"
	root.z_index = 30
	root.set_script(load("res://scripts/TeksMelayang.gd"))
	
	var lbl = Label.new()
	lbl.name = "Label"
	lbl.text = "Data packet kurang (butuh 3)"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.position = Vector2(-120, -12)
	lbl.size = Vector2(240, 24)
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.05, 0.95))
	root.add_child(lbl)
	lbl.owner = root
	
	simpan_scene(root, DIR_UI + "TeksMelayang.tscn")

func buat_scene_hud():
	if ResourceLoader.exists(DIR_UI + "HUD.tscn"):
		print("Scene HUD.tscn sudah ada, mempertahankan konfigurasi terkini.")
		return
	var root = CanvasLayer.new()
	root.name = "HUD"
	root.set_script(load("res://scripts/HUD.gd"))
	
	var hud_ctrl = Control.new()
	hud_ctrl.name = "HUDContainer"
	hud_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud_ctrl)
	hud_ctrl.owner = root
	
	# Margin Container pojok kiri atas (margin 16 px)
	var margin = MarginContainer.new()
	margin.name = "MarginTopLeft"
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 16)
	hud_ctrl.add_child(margin)
	margin.owner = root
	
	var bar_panel = HBoxContainer.new()
	bar_panel.name = "BarPanel"
	bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_panel.add_theme_constant_override("separation", 16)
	margin.add_child(bar_panel)
	bar_panel.owner = root
	
	var tex_border = load(DIR_RESOURCES + "texture_border_heart.tres")
	var tex_hati = load("res://assets/heart/heart.png")
	var frames_item = load(DIR_RESOURCES + "frames_item.tres")
	
	# 1. PanelNyawa
	var p_nyawa = Control.new()
	p_nyawa.name = "PanelNyawa"
	p_nyawa.custom_minimum_size = Vector2(212, 58)
	p_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_panel.add_child(p_nyawa)
	p_nyawa.owner = root
	
	var bg_nyawa = TextureRect.new()
	bg_nyawa.name = "Bingkai"
	bg_nyawa.texture = tex_border
	bg_nyawa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_nyawa.stretch_mode = TextureRect.STRETCH_SCALE
	bg_nyawa.size = Vector2(212, 58)
	bg_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_nyawa.add_child(bg_nyawa)
	bg_nyawa.owner = root
	
	var icon_hati = TextureRect.new()
	icon_hati.name = "Hati"
	icon_hati.texture = tex_hati
	icon_hati.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_hati.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_hati.size = Vector2(38, 32)
	icon_hati.position = Vector2(18, 13)
	icon_hati.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_nyawa.add_child(icon_hati)
	icon_hati.owner = root
	
	var lbl_nyawa = Label.new()
	lbl_nyawa.name = "LabelNyawa"
	lbl_nyawa.text = "5"
	lbl_nyawa.position = Vector2(62, 10)
	lbl_nyawa.size = Vector2(134, 38)
	lbl_nyawa.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_nyawa.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_nyawa.add_theme_font_size_override("font_size", 26)
	lbl_nyawa.add_theme_color_override("font_color", Color(1.0, 0.96, 0.94))
	lbl_nyawa.add_theme_constant_override("outline_size", 5)
	lbl_nyawa.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12, 0.95))
	lbl_nyawa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_nyawa.add_child(lbl_nyawa)
	lbl_nyawa.owner = root
	
	# 2. PanelItem
	var p_item = Control.new()
	p_item.name = "PanelItem"
	p_item.custom_minimum_size = Vector2(212, 58)
	p_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_panel.add_child(p_item)
	p_item.owner = root
	
	var bg_item = TextureRect.new()
	bg_item.name = "Bingkai"
	bg_item.texture = tex_border
	bg_item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_item.stretch_mode = TextureRect.STRETCH_SCALE
	bg_item.size = Vector2(212, 58)
	bg_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_item.add_child(bg_item)
	bg_item.owner = root
	
	var c_icon_item = Control.new()
	c_icon_item.name = "WadahIkonItem"
	c_icon_item.position = Vector2(37, 29)
	c_icon_item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_item.add_child(c_icon_item)
	c_icon_item.owner = root
	
	var anim_item_hud = AnimatedSprite2D.new()
	anim_item_hud.name = "AnimatedSprite2D"
	anim_item_hud.sprite_frames = frames_item
	anim_item_hud.animation = "melayang"
	anim_item_hud.autoplay = "melayang"
	anim_item_hud.scale = Vector2(0.20, 0.20)
	anim_item_hud.centered = true
	c_icon_item.add_child(anim_item_hud)
	anim_item_hud.owner = root
	
	var lbl_packet = Label.new()
	lbl_packet.name = "LabelPacket"
	lbl_packet.text = "3"
	lbl_packet.position = Vector2(62, 10)
	lbl_packet.size = Vector2(134, 38)
	lbl_packet.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_packet.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_packet.add_theme_font_size_override("font_size", 26)
	lbl_packet.add_theme_color_override("font_color", Color(0.25, 0.90, 1.0))
	lbl_packet.add_theme_constant_override("outline_size", 5)
	lbl_packet.add_theme_color_override("font_outline_color", Color(0.08, 0.08, 0.12, 0.95))
	lbl_packet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p_item.add_child(lbl_packet)
	lbl_packet.owner = root
	
	# 3. Pesan Server Down Tengah Layar
	var c_down = CenterContainer.new()
	c_down.name = "PesanServerDown"
	c_down.set_anchors_preset(Control.PRESET_FULL_RECT)
	c_down.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c_down.visible = false
	hud_ctrl.add_child(c_down)
	c_down.owner = root
	
	var panel = PanelContainer.new()
	panel.name = "PanelPesan"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sbox = StyleBoxFlat.new()
	sbox.bg_color = Color(0.04, 0.05, 0.08, 0.88)
	sbox.set_corner_radius_all(10)
	sbox.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", sbox)
	c_down.add_child(panel)
	panel.owner = root
	
	var lbl_down = Label.new()
	lbl_down.name = "LabelServerDown"
	lbl_down.text = "SERVER DOWN"
	lbl_down.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_down.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_down.add_theme_font_size_override("font_size", 48)
	lbl_down.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
	lbl_down.add_theme_constant_override("outline_size", 6)
	lbl_down.add_theme_color_override("font_outline_color", Color.BLACK)
	lbl_down.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(lbl_down)
	lbl_down.owner = root
	
	simpan_scene(root, DIR_UI + "HUD.tscn")

func perbarui_game_session():
	var root = Node2D.new()
	root.name = "GameSession"
	root.set_script(load("res://scripts/GameSession.gd"))
	
	# 1. Instance Map_Level1
	var sc_map = load(DIR_MAP + "Map_Level1.tscn")
	var inst_map = sc_map.instantiate()
	inst_map.name = "Map_Level1"
	root.add_child(inst_map)
	inst_map.owner = root
	
	# 2. LapisObjek
	var lapis = Node2D.new()
	lapis.name = "LapisObjek"
	root.add_child(lapis)
	lapis.owner = root
	
	var towers_node = Node2D.new()
	towers_node.name = "Towers"
	lapis.add_child(towers_node)
	towers_node.owner = root
	
	var item_node = Node2D.new()
	item_node.name = "Item"
	lapis.add_child(item_node)
	item_node.owner = root
	
	# 3. Instance WaveSpawner
	var sc_wave = load(DIR_OBJEK + "WaveSpawner.tscn")
	var inst_wave = sc_wave.instantiate()
	inst_wave.name = "WaveSpawner"
	root.add_child(inst_wave)
	inst_wave.owner = root
	
	# 4. Instance ItemSpawner
	var sc_item_spawner = load(DIR_OBJEK + "ItemSpawner.tscn")
	var inst_item_spawner = sc_item_spawner.instantiate()
	inst_item_spawner.name = "ItemSpawner"
	root.add_child(inst_item_spawner)
	inst_item_spawner.owner = root
	
	# 5. Instance HUD
	var sc_hud = load(DIR_UI + "HUD.tscn")
	var inst_hud = sc_hud.instantiate()
	inst_hud.name = "HUD"
	root.add_child(inst_hud)
	inst_hud.owner = root
	
	simpan_scene(root, DIR_LAYAR + "GameSession.tscn")

func perbarui_project_settings():
	ProjectSettings.set_setting("physics/common/enable_object_picking", true)
	ProjectSettings.set_setting("physics/common/physics_object_picking_sort", true)
	ProjectSettings.set_setting("input_devices/pointing/emulate_touch_from_mouse", true)
	ProjectSettings.set_setting("display/window/stretch/mode", "canvas_items")
	ProjectSettings.set_setting("display/window/stretch/aspect", "keep")
	ProjectSettings.set_setting("rendering/renderer/rendering_method", "gl_compatibility")
	ProjectSettings.set_setting("rendering/renderer/rendering_method.mobile", "gl_compatibility")
	ProjectSettings.set_setting("application/run/main_scene", "res://scenes/layar/GameSession.tscn")
	ProjectSettings.set_setting("autoload/GameState", "*res://scripts/GameState.gd")
	var err = ProjectSettings.save()
	if err == OK:
		print("Project Settings berhasil diperbarui & disimpan.")
	else:
		printerr("Gagal menyimpan Project Settings: ", err)
