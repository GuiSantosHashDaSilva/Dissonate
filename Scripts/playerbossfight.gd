extends Area2D

signal player_died

@export var sprite: AnimatedSprite2D # Pode arrastar pelo Inspetor ou deixar vazio para busca automática
@export var lanes_container: Node2D
@export var lane_switch_speed: float = 2800.0
@export var max_hp: int = 5

@export_group("Pulo")
@export var jump_duration: float = 0.38
@export var jump_visual_height: float = 55.0

var lane_y_positions: Array[float] = []
var current_lane: int = 2
var hp: int
var is_dead: bool = false
var is_jumping: bool = false
var jump_timer: float = 0.0
var invulnerable_timer: float = 0.0

func _ready() -> void:
	add_to_group("player")
	hp = max_hp

	# Encontra o AnimatedSprite2D automaticamente se não tiver sido arrastado no Inspetor
	if not sprite:
		var found := find_children("*", "AnimatedSprite2D", true, false)
		if not found.is_empty():
			sprite = found[0]
		else:
			push_warning("Nenhum AnimatedSprite2D encontrado dentro de playerbossfight!")

	if lanes_container:
		for marker in lanes_container.get_children():
			lane_y_positions.append(marker.global_position.y)
		if lane_y_positions.size() > current_lane:
			global_position.y = lane_y_positions[current_lane]

	play_safe_animation("idle")

func _process(delta: float) -> void:
	if is_dead:
		return

	handle_lane_input()
	handle_jump(delta)
	update_invulnerability(delta)

	if not lane_y_positions.is_empty():
		var target_y := lane_y_positions[current_lane]
		global_position.y = move_toward(global_position.y, target_y, lane_switch_speed * delta)

func handle_lane_input() -> void:
	if Input.is_action_just_pressed("move_up"):
		current_lane = max(0, current_lane - 1)
	elif Input.is_action_just_pressed("move_down"):
		current_lane = min(lane_y_positions.size() - 1, current_lane + 1)

func handle_jump(delta: float) -> void:
	if Input.is_action_just_pressed("jump") and not is_jumping:
		is_jumping = true
		jump_timer = jump_duration
		play_safe_animation("jump")

	if is_jumping:
		jump_timer -= delta
		var progress := 1.0 - (jump_timer / jump_duration)
		if sprite:
			sprite.position.y = -sin(progress * PI) * jump_visual_height
		
		if jump_timer <= 0.0:
			is_jumping = false
			if sprite:
				sprite.position.y = 0.0
			play_safe_animation("idle")

func play_safe_animation(anim_name: String) -> void:
	if sprite and sprite.sprite_frames and sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)

func update_invulnerability(delta: float) -> void:
	if invulnerable_timer > 0.0:
		invulnerable_timer -= delta
		modulate.a = 0.4 if Engine.get_frames_drawn() % 4 < 2 else 1.0
	else:
		modulate.a = 1.0

func take_damage(amount: int) -> void:
	if is_dead or invulnerable_timer > 0.0:
		return

	hp -= amount
	invulnerable_timer = 0.8

	if hp <= 0:
		hp = 0
		is_dead = true
		modulate.a = 0.5
		play_safe_animation("death") # Opcional: toca animação de derrota se existir
		player_died.emit()
