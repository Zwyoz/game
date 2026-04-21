extends CharacterBody2D

var kecepatan = 300.0
var barang_dibawa = "kosong" # Status bawaan: kosong -> catat_pesanan -> bawa_makanan
var area_terdekat = "" # Menyimpan info kita sedang di dekat meja atau dapur

func _physics_process(_delta):
	# Mengambil input dari keyboard (WASD atau Panah)
	var arah_gerak = Input.get_vector("walk left", "walk right", "Walk up", "walk down")
	velocity = arah_gerak * kecepatan # (Ganti 'kecepatan' dengan variabel speed Anda, misal 200.0)
	move_and_slide()
	var arah_x = Input.get_axis("ui_left", "ui_right")
	var arah_y = Input.get_axis("ui_up", "ui_down")

	# Mengatur arah gerak
	velocity.x = arah_x * kecepatan
	velocity.y = arah_y * kecepatan
	
	# Mengeksekusi pergerakan
	move_and_slide()

	# Jika tombol Spasi ditekan, lakukan interaksi
	if Input.is_action_just_pressed("ui_accept"):
		lakukan_interaksi()

# Fungsi khusus untuk mengurus pesanan
func lakukan_interaksi():
	if area_terdekat == "Meja":
		if barang_dibawa == "kosong":
			
			
			if get_tree().current_scene.bisa_catat_pesanan():
				print("1. Mencatat pesanan dari pelanggan!")
				barang_dibawa = "catat_pesanan"
			else:
				print("X Sabar! Belum ada pelanggan atau pelanggan belum siap pesan.")
			# ==================================================
			
		elif barang_dibawa == "bawa_makanan":
			print("3. Mengantarkan makanan ke meja!")
			get_tree().call_group("pelanggan_grup", "pesanan_diantar")
			barang_dibawa = "kosong" 
			
	elif area_terdekat == "Dapur":
		var resto = get_tree().current_scene
	
		if barang_dibawa == "catat_pesanan" and resto.status_dapur_sekarang == resto.StatusDapur.KOSONG:
			print("2. Menaruh pesanan di dapur. Mulai masak...")
			resto.mulai_memasak()
			barang_dibawa = "kosong" # Tangan kosong karena pesanan ditaruh di dapur
		
		elif barang_dibawa == "kosong" and resto.status_dapur_sekarang == resto.StatusDapur.SIAP:
			print("3. Makanan diambil dari dapur!")
			barang_dibawa = "bawa_makanan"
			resto.status_dapur_sekarang = resto.StatusDapur.KOSONG
			resto.bar_dapur.hide()
		
		else:
			print("X Dapur masih sibuk atau belum ada makanan yang siap.")

func _on_meja_body_entered(body: Node2D) -> void:
	if body == self: # Memastikan yang masuk area adalah pelayan
		area_terdekat = "Meja"


func _on_meja_body_exited(body: Node2D) -> void:
	if body == self:
		area_terdekat = ""


func _on_dapur_body_entered(body: Node2D) -> void:
	if body == self:
		area_terdekat = "Dapur"


func _on_dapur_body_exited(body: Node2D) -> void:
	if body == self:
		area_terdekat = ""
