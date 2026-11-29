extends Node2D

@onready var arka_plan: Sprite2D = $GameBackgroundSprite
@onready var oyun_alani: Node2D = $OyunAlani

# Sahnedeki mevcut hayvan ve yuva düğümleri
@onready var hayvan_1 = $OyunAlani/Bear
@onready var hayvan_2 = $OyunAlani/Buffalo
@onready var hayvan_3 = $OyunAlani/Chick

@onready var yuva_1 = $OyunAlani/Cave
@onready var yuva_2 = $OyunAlani/Farm
@onready var yuva_3 = $OyunAlani/Brooder

const TASARIM_BOYUTU := Vector2(1280.0, 720.0)

func _ready() -> void:
	_arka_plani_yukle()
	_seviye_verilerini_yukle()
	
	get_viewport().size_changed.connect(_ekrani_ve_nesneleri_guncelle)
	_ekrani_ve_nesneleri_guncelle()
	
	await get_tree().process_frame
	_ekrani_ve_nesneleri_guncelle()

func _ekrani_ve_nesneleri_guncelle() -> void:
	ekrani_ayarla()
	_nesneleri_ekrana_hizala()

func _arka_plani_yukle() -> void:
	var dosya_yolu := ""
	match Global.secilen_kategori:
		"Animals":
			dosya_yolu = "res://images/arkaplan_animals.png"
		"Farm":
			dosya_yolu = "res://images/arkaplan_farm.png"
		"Forest":
			dosya_yolu = "res://images/arkaplan_forest.png"
		"Ocean":
			dosya_yolu = "res://images/arkaplan_ocean.png"
			
	if dosya_yolu != "":
		arka_plan.texture = Global.on_bellek_dokular.get(dosya_yolu, load(dosya_yolu))

func _seviye_verilerini_yukle() -> void:
	var seviye_verisi = Global.kategoriler[Global.secilen_kategori][Global.secilen_seviye]
	var hayvan_dugumleri = [hayvan_1, hayvan_2, hayvan_3]
	var yuva_dugumleri = [yuva_1, yuva_2, yuva_3]
	
	# 1280x720 tasarım ekranına göre üst, orta ve alt noktalar:
	var yuva_y_konumlari = [125.0, 360.0, 595.0]
	var hayvan_y_konumlari = [140.0, 365.0, 585.0]
	
	# 1. YUVALARI GÜNCELLE, MERKEZLE, BOYUTLANDIR VE KONUMLANDIR
	for i in range(3):
		var veri = seviye_verisi["habitats"][i]
		yuva_dugumleri[i].name = veri["id"]
		
		# HomeArea ve CollisionShape2D düğümlerini yuva görselinin tam merkezine kilitle
		
		var home_area: Area2D = yuva_dugumleri[i].get_node_or_null("HomeArea") as Area2D
		if home_area:
			home_area.position = Vector2.ZERO
			for child in home_area.get_children():
				if child is CollisionShape2D:
					child.position = Vector2.ZERO
		
		var yol: String = veri["image"]
		var yeni_texture: Texture2D = Global.on_bellek_dokular.get(yol, load(yol))
		if yeni_texture:
			yuva_dugumleri[i].texture = yeni_texture
			
			var gorsel_boyutu := yeni_texture.get_size()
			var ozel_olcek: float = veri.get("scale", 1.0)
			var oran := (270.0 * ozel_olcek) / maxf(gorsel_boyutu.x, gorsel_boyutu.y)
			yuva_dugumleri[i].scale = Vector2(oran, oran)
			yuva_dugumleri[i].position.y = yuva_y_konumlari[i]

	# 2. HAYVANLARI GÜNCELLE, MERKEZLE VE BOYUTLANDIR
	for i in range(3):
		var veri = seviye_verisi["animals"][i]
		hayvan_dugumleri[i].name = veri["id"]
		hayvan_dugumleri[i].position.y = hayvan_y_konumlari[i]
		
		# Eski scriptlerden kalan sabit ofseti temizle (Global verisinde varsa onu al, yoksa tam merkez)
		hayvan_dugumleri[i].yerlesim_ofseti = veri.get("offset", Vector2.ZERO)
		
		for y in yuva_dugumleri:
			if y.name == veri["target_id"]:
				hayvan_dugumleri[i].yuva = y.get_node("HomeArea")
				break
				
		for child in hayvan_dugumleri[i].get_children():
			if child is Sprite2D:
				var yol: String = veri["image"]
				var yeni_texture: Texture2D = Global.on_bellek_dokular.get(yol, load(yol))
				if yeni_texture:
					child.texture = yeni_texture
					child.position = Vector2.ZERO
					
					var gorsel_boyutu := yeni_texture.get_size()
					var ozel_olcek: float = veri.get("scale", 1.0)
					var oran := (180.0 * ozel_olcek) / maxf(gorsel_boyutu.x, gorsel_boyutu.y)
					child.scale = Vector2(oran, oran)
			elif child is CollisionShape2D:
				child.position = Vector2.ZERO

func ekrani_ayarla() -> void:
	if arka_plan.texture == null:
		return

	var ekran_boyutu := get_viewport_rect().size
	var gorsel_boyutu := arka_plan.texture.get_size()

	var olcek := maxf(ekran_boyutu.x / gorsel_boyutu.x, ekran_boyutu.y / gorsel_boyutu.y)
	arka_plan.scale = Vector2(olcek, olcek)
	arka_plan.position = ekran_boyutu * 0.5

func _nesneleri_ekrana_hizala() -> void:
	var ekran_boyutu: Vector2 = get_viewport_rect().size
	var sol_x: float = ekran_boyutu.x * 0.16
	var sag_x: float = ekran_boyutu.x * 0.84

	for hayvan in [hayvan_1, hayvan_2, hayvan_3]:
		if is_instance_valid(hayvan) and not hayvan.tamamlandi:
			var yeni_pozisyon := Vector2(sol_x, hayvan.position.y)
			if hayvan.has_method("konumu_guncelle"):
				hayvan.konumu_guncelle(yeni_pozisyon)
			else:
				hayvan.position = yeni_pozisyon

	for yuva in [yuva_1, yuva_2, yuva_3]:
		if is_instance_valid(yuva):
			yuva.position.x = sag_x
