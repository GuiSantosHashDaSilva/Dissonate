extends CanvasLayer

var color_rect: ColorRect
var is_transitioning: bool = false

func _ready() -> void:
	layer = 100 # Garante que fique na frente de todos os painéis e menus

	color_rect = ColorRect.new()
	color_rect.color = Color.BLACK
	color_rect.modulate.a = 0.0
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	color_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(color_rect)

func change_scene_with_fade(target_scene_path: String, fade_duration: float = 0.8) -> void:
	if is_transitioning or target_scene_path.is_empty():
		return

	is_transitioning = true
	color_rect.mouse_filter = Control.MOUSE_FILTER_STOP # Bloqueia cliques durante a transição

	# 1. Fade para a tela preta
	var fade_in := create_tween()
	fade_in.tween_property(color_rect, "modulate:a", 1.0, fade_duration)
	await fade_in.finished

	# 2. Troca para a cena do menu principal
	get_tree().change_scene_to_file(target_scene_path)
	await get_tree().process_frame

	# 3. Fade revelando o menu principal
	var fade_out := create_tween()
	fade_out.tween_property(color_rect, "modulate:a", 0.0, fade_duration)
	await fade_out.finished

	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	is_transitioning = false
