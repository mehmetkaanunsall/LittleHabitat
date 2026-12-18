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
var seviye_bitti_mi: bool = false

func _ready() -> void:
	_arka_plani_yukle()
	_seviye_verilerini_yukle()
	
	get_viewport().size_changed.connect(_ekrani_ve_nesneleri_guncelle)
	_ekrani_ve_nesneleri_guncelle()
	
	await get_tree().process_frame
	_ekrani_ve_nesneleri_guncelle()

func _process(_delta: float) -> void:
	if seviye_bitti_mi:
		return
		
	# 3 hayvan da kendi yuvasına yerleştiğinde bölümü tamamla
	if is_instance_valid(hayvan_1) and is_instance_valid(hayvan_2) and is_instance_valid(hayvan_3):
		if hayvan_1.tamamlandi and hayvan_2.tamamlandi and hayvan_3.tamamlandi:
			_bolumu_tamamla()

func _bolumu_tamamla() -> void:
	seviye_bitti_mi = true
	
	# İlerlemeyi telefona kaydet ve bir sonraki seviyenin kilidini aç
	Global.seviye_tamamlandi(Global.secilen_kategori, Global.secilen_seviye)
	
	# Oyuncunun son hayvan yerleşimini görebilmesi için kısa bekleme
	await get_tree().create_timer(1.0).timeout
	
	if Global.secilen_seviye < 6:
		Global.secilen_seviye += 1
		get_tree().reload_current_scene()
	else:
		# 6. seviye bittiyse bölüm seçim menüsüne dön
		LevelMenu.selected_category = Global.secilen_kategori
		get_tree().change_scene_to_packed(Global.SAHNE_LEVEL_MENU)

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
	var seviye_verisi: Dictionary = Global.seviye_verisi_getir(Global.secilen_kategori, Global.secilen_seviye)
	var hayvan_dugumleri = [hayvan_1, hayvan_2, hayvan_3]
	var yuva_dugumleri = [yuva_1, yuva_2, yuva_3]
	
	# Dinamik ekran yüksekliğine göre üst, orta ve alt noktalar
	var yuva_y_konumlari = [125.0, 360.0, 595.0]
	var hayvan_y_konumlari = [140.0, 365.0, 585.0]
	
	# 1. YUVALARI GÜNCELLE VE HER DURUMDA ÖLÇEKLENDİR
	for i in range(3):
		var veri = seviye_verisi["habitats"][i]
		yuva_dugumleri[i].name = veri["id"]
		
		var home_area: Area2D = yuva_dugumleri[i].get_node_or_null("HomeArea") as Area2D
		if home_area:
			home_area.position = Vector2.ZERO
			for child in home_area.get_children():
				if child is CollisionShape2D:
					child.position = Vector2.ZERO
		
		var yol: String = veri["image"]
		if ResourceLoader.exists(yol):
			yuva_dugumleri[i].texture = Global.on_bellek_dokular.get(yol, load(yol))
		else:
			push_warning("YUVA BULUNAMADI: " + yol)
			
		# Doku değişse de değişmese de taşmayı önlemek için açık tiplerle ölçekle:
		if yuva_dugumleri[i].texture:
			var gorsel_boyutu: Vector2 = yuva_dugumleri[i].texture.get_size()
			var ozel_olcek: float = veri.get("scale", 1.0)
			var oran: float = (270.0 * ozel_olcek) / maxf(gorsel_boyutu.x, gorsel_boyutu.y)
			yuva_dugumleri[i].scale = Vector2(oran, oran)
			yuva_dugumleri[i].position.y = yuva_y_konumlari[i]

	# 2. HAYVANLARI GÜNCELLE VE HER DURUMDA ÖLÇEKLENDİR
	for i in range(3):
		var veri = seviye_verisi["animals"][i]
		hayvan_dugumleri[i].name = veri["id"]
		hayvan_dugumleri[i].position.y = hayvan_y_konumlari[i]
		hayvan_dugumleri[i].yerlesim_ofseti = veri.get("offset", Vector2.ZERO)
		
		for y in yuva_dugumleri:
			if y.name == veri["target_id"]:
				hayvan_dugumleri[i].yuva = y.get_node("HomeArea")
				break
				
		for child in hayvan_dugumleri[i].get_children():
			if child is Sprite2D:
				var yol: String = veri["image"]
				if ResourceLoader.exists(yol):
					child.texture = Global.on_bellek_dokular.get(yol, load(yol))
				else:
					push_warning("HAYVAN BULUNAMADI: " + yol)
					
				# Doku değişse de değişmese de taşmayı önlemek için açık tiplerle ölçekle:
				if child.texture:
					child.position = Vector2.ZERO
					var gorsel_boyutu: Vector2 = child.texture.get_size()
					var ozel_olcek: float = veri.get("scale", 1.0)
					var oran: float = (180.0 * ozel_olcek) / maxf(gorsel_boyutu.x, gorsel_boyutu.y)
					child.scale = Vector2(oran, oran)
			elif child is CollisionShape2D:
				child.position = Vector2.ZERO

func ekrani_ayarla() -> void:
	if arka_plan.texture == null:
		return

	var ekran_boyutu: Vector2 = get_viewport_rect().size
	var gorsel_boyutu: Vector2 = arka_plan.texture.get_size()

	var olcek: float = maxf(ekran_boyutu.x / gorsel_boyutu.x, ekran_boyutu.y / gorsel_boyutu.y)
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
