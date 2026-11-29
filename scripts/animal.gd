class_name Animal
extends Area2D

@export var yuva: Area2D
@export var feedback_label: Label
@export var yerlesim_ofseti: Vector2 = Vector2.ZERO
@export var feedback_image: TextureRect
@export var correct_texture: Texture2D
@export var incorrect_texture: Texture2D
@export var celebration_texture: Texture2D

@export_group("Ses Efektleri")
@export var dogru_ses: AudioStream
@export var yanlis_ses: AudioStream

var surukleniyor := false
var fare_mesafesi := Vector2.ZERO
var baslangic_konumu := Vector2.ZERO
var tamamlandi := false


func _ready() -> void:
	baslangic_konumu = position
	z_index = 10
	add_to_group("animals")


func konumu_guncelle(yeni_konum: Vector2) -> void:
	position = yeni_konum
	baslangic_konumu = yeni_konum


func _input(event: InputEvent) -> void:
	if tamamlandi:
		return

	if not event is InputEventMouseButton:
		return

	if event.button_index != MOUSE_BUTTON_LEFT:
		return

	if event.pressed:
		for hayvan in get_tree().get_nodes_in_group("animals"):
			if hayvan != self and hayvan.surukleniyor:
				return

		var fare_konumu = get_global_mouse_position()

		if fare_gorselin_uzerinde_mi(fare_konumu):
			surukleniyor = true
			fare_mesafesi = global_position - fare_konumu
	else:
		if surukleniyor:
			surukleniyor = false
			yuva_kontrol()


func _process(_delta: float) -> void:
	if surukleniyor:
		global_position = get_global_mouse_position() + fare_mesafesi


func fare_gorselin_uzerinde_mi(fare_konumu: Vector2) -> bool:
	for child in get_children():
		if child is Sprite2D:
			return child.get_rect().has_point(
				child.to_local(fare_konumu)
			)

	return false


func yuva_kontrol() -> void:
	if yuva == null:
		push_warning(name + ": Yuva atanmamis!")
		position = baslangic_konumu
		return

	var collision_shape: CollisionShape2D = null

	for child in yuva.get_children():
		if child is CollisionShape2D:
			collision_shape = child
			break

	if collision_shape == null or collision_shape.shape == null:
		push_warning(name + ": Yuvada CollisionShape2D bulunamadi!")
		position = baslangic_konumu
		return

	var fare_konumu = get_global_mouse_position()
	var yerel_fare = collision_shape.to_local(fare_konumu)
	var yuvada_mi := false

	if collision_shape.shape is RectangleShape2D:
		var shape = collision_shape.shape as RectangleShape2D
		var rect = Rect2(-shape.size / 2.0, shape.size)
		yuvada_mi = rect.has_point(yerel_fare)

	elif collision_shape.shape is CircleShape2D:
		var shape = collision_shape.shape as CircleShape2D
		yuvada_mi = yerel_fare.length() <= shape.radius

	elif collision_shape.shape is CapsuleShape2D:
		var shape = collision_shape.shape as CapsuleShape2D
		var yari_yukseklik = maxf(0.0, shape.height / 2.0 - shape.radius)
		var en_yakin_y = clampf(yerel_fare.y, -yari_yukseklik, yari_yukseklik)
		var en_yakin_nokta = Vector2(0, en_yakin_y)
		yuvada_mi = yerel_fare.distance_to(en_yakin_nokta) <= shape.radius

	else:
		push_warning(name + ": Desteklenmeyen yuva sekli.")

	if not yuvada_mi:
		position = baslangic_konumu
		geri_bildirim_goster(incorrect_texture)
		ses_cal(yanlis_ses)
		print("YANLIS YUVA! Beklenen yuva: ", yuva.name)
		return

	var ekran_olcegi := minf(get_viewport_rect().size.x / 1280.0, get_viewport_rect().size.y / 720.0)
	global_position = yuva.global_position + (yerlesim_ofseti * ekran_olcegi)
	z_index = 100
	tamamlandi = true
	ses_cal(dogru_ses)

	print(name + ": CORRECT!")

	if tum_hayvanlar_tamamlandi():
		geri_bildirim_goster(celebration_texture)
		get_tree().call_group("game_manager", "oyun_tamamlandi")
	else:
		geri_bildirim_goster(correct_texture)


func tum_hayvanlar_tamamlandi() -> bool:
	var hayvanlar = get_tree().get_nodes_in_group("animals")

	if hayvanlar.size() < 3:
		return false

	for hayvan in hayvanlar:
		if not hayvan.tamamlandi:
			return false

	return true


func geri_bildirim_goster(gorsel: Texture2D) -> void:
	if not is_instance_valid(feedback_image):
		push_warning(name + ": FeedbackImage atanmamis!")
		return

	if gorsel == null:
		push_warning(name + ": Geri bildirim gorseli atanmamis!")
		return

	var token = int(feedback_image.get_meta("feedback_token", 0)) + 1
	feedback_image.set_meta("feedback_token", token)

	if feedback_image.has_meta("feedback_tween"):
		var eski_tween = feedback_image.get_meta("feedback_tween") as Tween
		if is_instance_valid(eski_tween) and eski_tween.is_running():
			eski_tween.kill()

	var goruntu_boyutu = get_viewport_rect().size
	var oran = minf(goruntu_boyutu.x / 1280.0, goruntu_boyutu.y / 720.0)
	oran = clampf(oran, 0.5, 1.0)

	feedback_image.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	feedback_image.texture = gorsel
	feedback_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	feedback_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	feedback_image.size = Vector2(260, 210) * oran
	feedback_image.position = (goruntu_boyutu - feedback_image.size) / 2.0
	feedback_image.pivot_offset = feedback_image.size / 2.0
	feedback_image.scale = Vector2(0.2, 0.2)
	feedback_image.modulate = Color.WHITE
	feedback_image.z_index = 200
	feedback_image.visible = true

	var tween = feedback_image.create_tween()
	feedback_image.set_meta("feedback_tween", tween)

	tween.tween_property(feedback_image, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await tween.finished

	if not is_instance_valid(feedback_image) or int(feedback_image.get_meta("feedback_token", 0)) != token:
		return

	await get_tree().create_timer(0.8).timeout

	if not is_instance_valid(feedback_image) or int(feedback_image.get_meta("feedback_token", 0)) != token:
		return

	var fade = feedback_image.create_tween()
	feedback_image.set_meta("feedback_tween", fade)

	fade.tween_property(feedback_image, "modulate:a", 0.0, 0.25)

	await fade.finished

	if not is_instance_valid(feedback_image) or int(feedback_image.get_meta("feedback_token", 0)) != token:
		return

	feedback_image.visible = false
	feedback_image.modulate = Color.WHITE
	feedback_image.scale = Vector2.ONE


func ses_cal(ses: AudioStream) -> void:
	if ses == null:
		return

	var oynatici := AudioStreamPlayer.new()
	oynatici.stream = ses
	oynatici.volume_db = -3.0
	add_child(oynatici)

	oynatici.finished.connect(oynatici.queue_free)
	oynatici.play()
