extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

# 1.0 = tamanho original | 1.5 = 50% maior | 2.0 = dobro do tamanho
@export var sprite_scale: float = 1.5

var speed: float = 480.0
var lane_index: int = 0
var is_correct: bool = false
var boss_ref: Node = null

var chord_texture: Texture2D
var chord_name: String = ""

func _ready() -> void:
	add_to_group("boss_projectiles")
	area_entered.connect(_on_area_entered)
	
	sprite.modulate = Color.WHITE
	sprite.scale = Vector2.ONE * sprite_scale
	
	if chord_texture:
		sprite.texture = chord_texture

	var label := get_node_or_null("Label") as Label
	if label:
		label.text = chord_name

func _physics_process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -150.0:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("player"):
		return

	if area.current_lane == lane_index:
		if is_correct:
			if boss_ref and boss_ref.has_method("on_correct_item_collected"):
				boss_ref.on_correct_item_collected()
		else:
			area.take_damage(1)
		queue_free()
