extends Area2D

@onready var sprite: Sprite2D = $Sprite2D

@export var lanes_container: Node2D # Arraste o nó pai dos 5 Marker2D aqui
@export var lane_switch_speed: float = 2800.0
@export var max_hp: int = 5

@export_group("Pulo")
@export var jump_duration: float = 0.38
@export var jump_visual_height: float = 55.0

var lane_y_positions: Array[float] = []
var current_lane: int = 2 # Começa no trilho central (índice 2 de 0..4)
var hp: int

var is_jumping: bool = false
var jump_timer: float = 0.0
var invulnerable_timer: float = 0.0

func _ready() -> void:
	add_to_group("player")
	hp = max_hp
	
	if lanes_container:
		for marker in lanes_container.get_children():
			lane_y_positions.append(marker.global_position.y)
		if lane_y_positions.size() > current_lane:
			global_position.y = lane_y_positions[current_lane]

func _process(delta: float) -> void:
	handle_lane_input()
	handle_jump(delta)
	update_invulnerability(delta)

	# Move suavemente até a altura do trilho selecionado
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

	if is_jumping:
		jump_timer -= delta
		# Cria um arco parabólico no sprite para indicar o pulo visualmente
		var progress := 1.0 - (jump_timer / jump_duration)
		sprite.position.y = -sin(progress * PI) * jump_visual_height
		
		if jump_timer <= 0.0:
			is_jumping = false
			sprite.position.y = 0.0

func update_invulnerability(delta: float) -> void:
	if invulnerable_timer > 0.0:
		invulnerable_timer -= delta
		modulate.a = 0.4 if Engine.get_frames_drawn() % 4 < 2 else 1.0
	else:
		modulate.a = 1.0

func take_damage(amount: int) -> void:
	if invulnerable_timer > 0.0:
		return
	hp -= amount
	invulnerable_timer = 0.8
	if hp <= 0:
		print("Game Over")
