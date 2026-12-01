extends Node2D

@export var max_radius: float = 1600.0
@export var duration: float = 0.65
@export var wave_color: Color = Color(1.0, 0.95, 0.75, 0.95)
@export var ring_width: float = 20.0

var current_radius: float = 0.0
var current_alpha: float = 1.0

func _ready() -> void:
	z_index = 50 # Garante que a onda apareça na frente dos trilhos e projéteis

	var tween := create_tween().set_parallel(true)
	tween.tween_property(self, "current_radius", max_radius, duration)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "current_alpha", 0.0, duration)\
		.set_trans(Tween.TRANS_QUAD)\
		.set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(queue_free)

func _process(_delta: float) -> void:
	queue_redraw()
	clear_reached_projectiles()

func clear_reached_projectiles() -> void:
	for proj in get_tree().get_nodes_in_group("boss_projectiles"):
		if is_instance_valid(proj) and global_position.distance_to(proj.global_position) <= current_radius:
			proj.queue_free()

func _draw() -> void:
	var draw_color := wave_color
	draw_color.a *= current_alpha

	# Anel externo da onda
	draw_arc(Vector2.ZERO, current_radius, 0.0, TAU, 64, draw_color, ring_width, true)

	# Brilho interno translúcido
	var fill_color := draw_color
	fill_color.a *= 0.15
	draw_circle(Vector2.ZERO, current_radius, fill_color)
