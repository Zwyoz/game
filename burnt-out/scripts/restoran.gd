extends Node2D

@export var pelanggan_scene: PackedScene 
@onready var nav_region = $NavigationRegion2D
@onready var titik_spawn = $TitikSpawn
@onready var titik_kursi = $NavigationRegion2D/Meja/TitikTunggu
@onready var timer_spawn = $TimerSpawn
@onready var label_skor = $CanvasLayer/LabelSkor 
@onready var titik_keluar = $TitikKeluar 
@onready var bar_dapur = $CanvasLayer/BarDapur

enum StatusDapur { KOSONG, MEMASAK, SIAP }
var status_dapur_sekarang = StatusDapur.KOSONG
var waktu_masak = 3.0 # Durasi masak 3 detik
var timer_proses_masak = 0.0
var meja_sedang_dipakai = false
var skor = 0 
var antrean_pelanggan = []

var maksimal_pelanggan = 3
var pelanggan_sudah_spawn = 0


var pelanggan_di_meja = null 
# =======================================================

func _ready():
	label_skor.text = "Skor: " + str(skor)
	timer_spawn.timeout.connect(_on_timer_spawn_timeout)

func _on_timer_spawn_timeout():
	if pelanggan_sudah_spawn < maksimal_pelanggan:
		spawn_pelanggan()
	else:
		timer_spawn.stop()

func spawn_pelanggan():
	pelanggan_sudah_spawn += 1 
	
	var p = pelanggan_scene.instantiate()
	p.global_position = titik_spawn.global_position
	nav_region.add_child(p)
	await get_tree().process_frame
	p.posisi_keluar = titik_keluar.global_position
	
	if not meja_sedang_dipakai:
		meja_sedang_dipakai = true
		pelanggan_di_meja = p # <--- SIMPAN DATA PELANGGAN YANG DUDUK
		p.perintah_cari_meja(titik_kursi.global_position)
	else:
		antrean_pelanggan.append(p)
		var jarak_geser = antrean_pelanggan.size() * 60
		p.global_position = titik_spawn.global_position + Vector2(jarak_geser, 0)
		p.perintah_antre()

func kosongkan_meja():
	meja_sedang_dipakai = false
	pelanggan_di_meja = null # <--- HAPUS DATA KARENA MEJA KOSONG
	panggil_dari_antrean()

func panggil_dari_antrean():
	while antrean_pelanggan.size() > 0:
		var p = antrean_pelanggan.pop_front()
		if is_instance_valid(p) and p.status_sekarang == p.State.MENGANTRE:
			meja_sedang_dipakai = true
			pelanggan_di_meja = p # <--- SIMPAN DATA PELANGGAN DARI ANTREAN
			p.perintah_cari_meja(titik_kursi.global_position)
			rapikan_barisan_antrean()
			return

func update_skor(jumlah):
	skor += jumlah
	label_skor.text = "Skor: " + str(skor)


func bisa_catat_pesanan():
	if pelanggan_di_meja != null:
		# Hanya izinkan (return true) jika statusnya MENUNGGU_MAKANAN
		if pelanggan_di_meja.status_sekarang == pelanggan_di_meja.State.MENUNGGU_MAKANAN:
			return true
	return false

func _process(delta):
	if status_dapur_sekarang == StatusDapur.MEMASAK:
		timer_proses_masak += delta
		bar_dapur.value = (timer_proses_masak / waktu_masak) * 100
		
		if timer_proses_masak >= waktu_masak:
			status_dapur_sekarang = StatusDapur.SIAP
			bar_dapur.modulate = Color.GREEN # Beri warna hijau jika siap
			print("Dapur: Makanan siap diambil!")

func mulai_memasak():
	status_dapur_sekarang = StatusDapur.MEMASAK
	timer_proses_masak = 0.0
	bar_dapur.visible = true 
	bar_dapur.show() 	
	bar_dapur.value = 0
	bar_dapur.modulate = Color.WHITE # Reset warna jadi putih saat mulai
	print("Dapur: Mulai memasak...")

func rapikan_barisan_antrean():
	for i in range(antrean_pelanggan.size()):
		var p = antrean_pelanggan[i]
		if is_instance_valid(p) and p.status_sekarang == p.State.MENGANTRE:
			# Hitung ulang posisi mereka (maju 1 slot)
			var jarak_geser = (i + 1) * 60
			p.global_position = titik_spawn.global_position + Vector2(jarak_geser, 0)
