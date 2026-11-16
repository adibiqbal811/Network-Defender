@tool
extends SceneTree

func _init() -> void:
	var wiz_path = "res://assets/prajurit-tower/wizard/Fire Wizard/"
	
	# Mari kita cek apakah Fireball.png itu animasi wizard atau animasi proyektil
	# Frame 0 di Fireball.png: y=[63..127]. Kaki di y=127. Berarti ini adalah animasi WIZARD melakukan casting / melempar fireball!
	# Mari kita cek Charge.png: ukuran 768x64, 12 frame, frame_size 64x64. y=[7..51]. Tidak ada kaki di y=127!
	# Berarti Charge.png adalah proyektil fireball yang berputar / melayang!
	print("Fireball.png: 8 frame 128x128. Ini adalah animasi WIZARD melempar fireball.")
	print("Charge.png: 12 frame 64x64. Ini adalah bola api / proyektil fireball!")
	
	# Sekarang kita bandingkan Attack_1.png dan Attack_2.png:
	# Keduanya 512x128, 4 frame 128x128.
	# Mari kita cek warna atau visual di frame 2-3 untuk Attack_1 vs Attack_2
	var img1 = Image.load_from_file(ProjectSettings.globalize_path(wiz_path + "Attack_1.png"))
	var img2 = Image.load_from_file(ProjectSettings.globalize_path(wiz_path + "Attack_2.png"))
	
	print("Attack_1:")
	for f in range(4):
		var merah = 0
		var putih_logam = 0
		for y in range(128):
			for x in range(f*128, (f+1)*128):
				var c = img1.get_pixel(x, y)
				if c.a > 0.2:
					if c.r > 0.7 and c.g < 0.4:
						merah += 1
					elif c.r > 0.6 and c.g > 0.6 and c.b > 0.6:
						putih_logam += 1
		print("  Frame %d: merah=%d, putih_logam=%d" % [f, merah, putih_logam])
		
	print("Attack_2:")
	for f in range(4):
		var merah = 0
		var putih_logam = 0
		for y in range(128):
			for x in range(f*128, (f+1)*128):
				var c = img2.get_pixel(x, y)
				if c.a > 0.2:
					if c.r > 0.7 and c.g < 0.4:
						merah += 1
					elif c.r > 0.6 and c.g > 0.6 and c.b > 0.6:
						putih_logam += 1
		print("  Frame %d: merah=%d, putih_logam=%d" % [f, merah, putih_logam])
		
	quit(0)
