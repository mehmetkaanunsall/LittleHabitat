class_name LevelMenu
extends Control

static var selected_category: String = "Animals"

# 6 kartın ahşap çerçeve içine sıfıra sıfır oturan yüzdesel konumları
const CERCEVE_ORANLARI: Array[Rect2] = [
	Rect2(0.123, 0.305, 0.194, 0.158), # 1. Seviye (Sol Üst)
	Rect2(0.387, 0.305, 0.194, 0.158), # 2. Seviye (Orta Üst)
	Rect2(0.651, 0.305, 0.194, 0.158), # 3. Seviye (Sağ Üst)
	Rect2(0.123, 0.591, 0.194, 0.158), # 4. Seviye (Sol Alt)
	Rect2(0.387, 0.591, 0.194, 0.158), # 5. Seviye (Orta Alt)
	Rect2(0.651, 0.591, 0.194, 0.158)  # 6. Seviye (Sağ Alt)
]

func _ready() -> void:
	Global.secilen_kategori = selected_category
	$TitleLabel.text = selected_category.to_upper() + " LEVELS"
	
	# Sahne ilk açıldığı anda resimlerin sol üstte (0,0) görünmesini engellemek için hemen yerleştir
	_dinamik_yerlesim()
	get_viewport().size_changed.connect(_dinamik_yerlesim)
	call_deferred("_dinamik_yerlesim")

func _dinamik_yerlesim() -> void:
	var ekran: Vector2 = get_viewport_rect().size
	if ekran.x <= 0.0 or ekran.y <= 0.0:
		return
		
	var bg_alani := Rect2(Vector2.ZERO, ekran)
	
	if has_node("Background"):
		var bg := $Background as TextureRect
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_SCALE
		bg_alani = bg.get_rect()
		if bg_alani.size.x <= 0.0 or bg_alani.size.y <= 0.0:
			bg_alani = Rect2(Vector2.ZERO, ekran)
	
	if has_node("KartlarKapsayici"):
		$KartlarKapsayici.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	if has_node("TitleLabel"):
		var baslik := $TitleLabel as Label
		baslik.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		baslik.position = Vector2(bg_alani.position.x + bg_alani.size.x * 0.25, bg_alani.position.y + bg_alani.size.y * 0.065)
		baslik.size = Vector2(bg_alani.size.x * 0.50, bg_alani.size.y * 0.11)
		baslik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		baslik.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	for i in range(1, 7):
		var buton := get_node_or_null("%Level" + str(i) + "Button") as Button
		if buton:
			var oran: Rect2 = CERCEVE_ORANLARI[i - 1]
			var kilitli_mi: bool = not Global.seviye_acik_mi(selected_category, i)
			
			buton.disabled = kilitli_mi
			buton.flat = true
			buton.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			buton.position = Vector2(
				bg_alani.position.x + (oran.position.x * bg_alani.size.x),
				bg_alani.position.y + (oran.position.y * bg_alani.size.y)
			)
			buton.size = Vector2(
				oran.size.x * bg_alani.size.x,
				oran.size.y * bg_alani.size.y
			)
			
			# Kilitli seviye kartının hem resmini hem sayısını karart
			if kilitli_mi:
				buton.modulate = Color(0.45, 0.45, 0.45, 0.9)
			else:
				buton.modulate = Color(1.0, 1.0, 1.0, 1.0)
			
			# Eski stil geçersiz kılmalarını temizle
			buton.remove_theme_stylebox_override("normal")
			buton.remove_theme_stylebox_override("hover")
			buton.remove_theme_stylebox_override("pressed")
			buton.remove_theme_stylebox_override("disabled")
			
			# Sahnedeki LevelImage düğümünü görünür tut ve butonun tamamına yay
			var resim := buton.find_child("LevelImage", true, false) as TextureRect
			if resim:
				if resim.get_parent() != buton:
					resim.reparent(buton)
				resim.visible = true
				resim.z_index = 0
				resim.mouse_filter = Control.MOUSE_FILTER_IGNORE
				resim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				resim.stretch_mode = TextureRect.STRETCH_SCALE
				resim.custom_minimum_size = Vector2.ZERO
				resim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				resim.offset_left = 0.0
				resim.offset_top = 0.0
				resim.offset_right = 0.0
				# Alt ahşap şeridini tüm telefon/tabletlerde dinamik görünür kılmak için alttan pay bırak:
				resim.offset_bottom = -(buton.size.y * 0.145)
				
				# Projede mevcut LevelMenu.gdshader varsa oval köşe için bağla
				if ResourceLoader.exists("res://LevelMenu.gdshader"):
					var mat := ShaderMaterial.new()
					mat.shader = load("res://LevelMenu.gdshader")
					resim.material = mat
			
			# Sayı etiketini en üste yerleştir
			var etiket := buton.get_node_or_null("Label") as Label
			if etiket:
				etiket.visible = true
				etiket.z_index = 2
				etiket.mouse_filter = Control.MOUSE_FILTER_IGNORE
				etiket.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				etiket.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				etiket.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _seviye_baslat(seviye_no: int) -> void:
	Global.secilen_kategori = selected_category
	Global.secilen_seviye = seviye_no
	get_tree().change_scene_to_file("res://Game.tscn")

func _on_level_1_button_pressed() -> void:
	_seviye_baslat(1)

func _on_level_2_button_pressed() -> void:
	_seviye_baslat(2)

func _on_level_3_button_pressed() -> void:
	_seviye_baslat(3)

func _on_level_4_button_pressed() -> void:
	_seviye_baslat(4)

func _on_level_5_button_pressed() -> void:
	_seviye_baslat(5)

func _on_level_6_button_pressed() -> void:
	_seviye_baslat(6)
