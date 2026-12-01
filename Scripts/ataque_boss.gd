extends Area2D

var speed: float = 480.0
var lane_index: int = 0
var jumpable: bool = true # Se true, o jogador pode pular por cima

func _ready() -> void:
	add_to_group("boss_projectiles")
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	position.x -= speed * delta
	if position.x < -150.0:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("player"):
		return

	# Só acerta se o jogador estiver no mesmo trilho e não estiver pulando um ataque pulável
	if area.current_lane == lane_index:
		if jumpable and area.is_jumping:
			return
		area.take_damage(1)
		queue_free()
