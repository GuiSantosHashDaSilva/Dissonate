extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

@export var correct_texture: Texture2D
@export var wrong_texture: Texture2D

var speed: float = 480.0
var lane_index: int = 0
var is_correct: bool = false
var boss_ref: Node = null

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	
	# Define o visual do item certo vs errado
	if is_correct:
		if correct_texture:
			sprite.texture = correct_texture
		else:
			sprite.modulate = Color.SPRING_GREEN
	else:
		if wrong_texture:
			sprite.texture = wrong_texture
		else:
			sprite.modulate = Color.CRIMSON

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
