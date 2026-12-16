extends Node

# Godot собирает шейдер, когда материал впервые попадает в кадр, и игра
# в этот момент замирает. Здесь под чёрным экраном один раз рисуется весь
# уровень при всех видах света, чтобы потом ничего не собиралось на ходу.

const VIEW_SIZE: float = 120.0    # весь уровень помещается в кадр
const VIEW_HEIGHT: float = 80.0
const LEVEL_CENTER := Vector3(-16.0, 0.0, -13.0)


func run() -> void:
	var game_camera := get_viewport().get_camera_3d()

	var overview := Camera3D.new()
	overview.projection = Camera3D.PROJECTION_ORTHOGONAL
	overview.size = VIEW_SIZE
	overview.far = VIEW_HEIGHT * 2.0
	add_child(overview)
	overview.global_position = LEVEL_CENTER + Vector3.UP * VIEW_HEIGHT
	overview.rotation.x = -PI / 2.0
	overview.make_current()

	# 1. Только лампа игрока
	await _draw_frames()

	# 2. Горят все настенные лампы
	get_tree().call_group("wall_lamp", "set_lit", true)
	await _draw_frames()
	get_tree().call_group("wall_lamp", "set_lit", false)

	# 3. Свет без теней, как у чужой лампы в финале
	var flat_light := OmniLight3D.new()
	flat_light.omni_range = VIEW_SIZE
	flat_light.light_energy = 0.01
	add_child(flat_light)
	flat_light.global_position = LEVEL_CENTER
	await _draw_frames()

	flat_light.queue_free()
	game_camera.make_current()
	overview.queue_free()


func _draw_frames() -> void:
	for i in 2:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
