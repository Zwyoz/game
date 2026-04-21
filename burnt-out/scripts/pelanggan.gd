extends CharacterBody2D

enum State { DI_PINTU, MENGANTRE, MENUJU_MEJA, MENUNGGU_MAKANAN, MAKAN, KELUAR }
var status_sekarang = State.DI_PINTU

@onready var nav_agent = $NavigationAgent2D
@onready var bar_makan = $BarMakan
@onready var bar_kesabaran = $BarKesabaran

var kecepatan = 150.0
var target_meja_posisi = Vector2.ZERO
var posisi_keluar = Vector2.ZERO # Hanya butuh posisi keluar

var kesabaran_maksimal = 15.0 
var kesabaran_saat_ini = 15.0
var durasi_makan = 3.0
var timer_makan = 0.0

var sedang_marah = false
var sudah_dapat_meja = false

func _ready():
	add_to_group("pelanggan_grup")

func perintah_antre():
	# Hapus posisi_pintu = global_position
	sudah_dapat_meja = false 
	ubah_status(State.MENGANTRE)

func perintah_cari_meja(koordinat_tujuan):
	# Hapus posisi_pintu = global_position
	target_meja_posisi = koordinat_tujuan
	sudah_dapat_meja = true 
	nav_agent.target_position = target_meja_posisi
	ubah_status(State.MENUJU_MEJA)

func ubah_status(status_baru):
	status_sekarang = status_baru
	
	match status_sekarang:
		State.MENGANTRE:
			bar_makan.hide()
			bar_kesabaran.show() 
			kesabaran_saat_ini = kesabaran_maksimal
			
		State.MENUJU_MEJA:
			bar_makan.hide()
			bar_kesabaran.hide()
			
		State.MENUNGGU_MAKANAN:
			velocity = Vector2.ZERO
			bar_kesabaran.show()
			kesabaran_saat_ini = kesabaran_maksimal 
			
		State.MAKAN:
			print("Pelanggan: Nyam nyam nyam...")
			bar_kesabaran.hide() 
			bar_makan.show()
			timer_makan = 0.0
			
		State.KELUAR:
			bar_makan.hide()
			bar_kesabaran.hide()
			nav_agent.target_position = posisi_keluar # Jalan ke TitikKeluar
			
			if sudah_dapat_meja:
				get_tree().current_scene.kosongkan_meja()
			
			if sedang_marah:
				print("Pelanggan: Kelamaan! Saya pulang marah!")
				get_tree().current_scene.update_skor(-50)
			else:
				print("Pelanggan: Kenyang! Terima kasih.")
				get_tree().current_scene.update_skor(100)

func pesanan_diantar():
	if status_sekarang == State.MENUNGGU_MAKANAN:
		ubah_status(State.MAKAN)

func _physics_process(delta):
	match status_sekarang:
		State.MENUJU_MEJA, State.KELUAR:
			if nav_agent.is_navigation_finished():
				if status_sekarang == State.MENUJU_MEJA:
					ubah_status(State.MENUNGGU_MAKANAN)
				else:
					queue_free()
				return
			
			var arah = global_position.direction_to(nav_agent.get_next_path_position())
			velocity = arah * kecepatan
			move_and_slide()
			
		State.MENGANTRE, State.MENUNGGU_MAKANAN:
			kesabaran_saat_ini -= delta
			bar_kesabaran.value = (kesabaran_saat_ini / kesabaran_maksimal) * 100
			
			if kesabaran_saat_ini <= 0:
				sedang_marah = true
				ubah_status(State.KELUAR) 
				
		State.MAKAN:
			timer_makan += delta
			bar_makan.value = (timer_makan / durasi_makan) * 100
			if timer_makan >= durasi_makan:
				ubah_status(State.KELUAR)
