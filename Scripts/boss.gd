extends Node2D

signal boss_defeated

@export var conductor: AudioStreamPlayer
@export var lanes_container: Node2D
@export var attack_scene: PackedScene
@export var item_scene: PackedScene
@export var attack_speed: float = 480.0
@export var items_to_win: int = 7

var items_collected: int = 0
var current_phase: int = 0
var beat_in_phase: int = 0
var is_defeated: bool = false

# Cada sub-array principal representa uma fase (troca a cada 2 itens coletados).
# Números [0..4] = trilhos com ataque | [] = pausa | "ITEM" = onda com 1 item certo e 4 errados
var phase_charts: Array = [
	# FASE 0 (0 a 1 item coletado - Só metrônomo)
	[
		[2],
		[],
		[1, 3],
		[],
		"ITEM",
		[],
		[0, 4],
		[]
	],
	# FASE 1 (2 a 3 itens coletados - Faixa 2)
	[
		[0, 2],
		[1, 3],
		[2, 4],
		[],
		"ITEM",
		[],
		[1, 3],
		[0, 4]
	],
	# FASE 2 (4 a 5 itens coletados - Faixa 3)
	[
		[0, 1, 2, 3, 4], # Obrigatório pular
		[],
		[0, 4],
		[2],
		"ITEM",
		[],
		[1, 2, 3],
		[]
	],
	# FASE 3 (6 itens coletados - Clímax até pegar o 7º item)
	[
		[0, 1, 3, 4],
		[2],
		[0, 1, 2, 3, 4],
		[],
		"ITEM",
		[1, 3],
		[0, 2, 4],
		[]
	]
]

func _ready() -> void:
	if conductor:
		conductor.beat.connect(_on_beat)

func _on_beat(_beat_index: int) -> void:
	if is_defeated:
		return

	# Pulso visual no ritmo
	var tween := create_tween()
	scale = Vector2(1.12, 0.9)
	tween.tween_property(self, "scale", Vector2.ONE, 0.14)

	if not lanes_container or current_phase >= phase_charts.size():
		return

	var current_chart: Array = phase_charts[current_phase]
	var step := posmod(beat_in_phase, current_chart.size())
	var event = current_chart[step]
	beat_in_phase += 1

	if typeof(event) == TYPE_STRING and event == "ITEM":
		spawn_item_wave()
	elif typeof(event) == TYPE_ARRAY:
		var markers := lanes_container.get_children()
		for lane_idx in event:
			if lane_idx >= 0 and lane_idx < markers.size():
				spawn_attack(lane_idx, markers[lane_idx].global_position)

func spawn_attack(lane_idx: int, spawn_pos: Vector2) -> void:
	if not attack_scene:
		return
	var attack := attack_scene.instantiate()
	attack.global_position = spawn_pos
	attack.speed = attack_speed
	attack.lane_index = lane_idx
	get_parent().add_child(attack)

func spawn_item_wave() -> void:
	if not item_scene:
		return
	var markers := lanes_container.get_children()
	if markers.is_empty():
		return

	# Sorteia qual dos 5 trilhos terá o item verdadeiro
	var correct_lane := randi() % markers.size()

	for i in range(markers.size()):
		var item := item_scene.instantiate()
		item.global_position = markers[i].global_position
		item.speed = attack_speed
		item.lane_index = i
		item.is_correct = (i == correct_lane)
		item.boss_ref = self
		get_parent().add_child(item)

func on_correct_item_collected() -> void:
	if is_defeated:
		return

	items_collected += 1
	print("Itens coletados: ", items_collected, "/", items_to_win)

	if items_collected >= items_to_win:
		win_bossfight()
		return

	# Calcula a nova fase a cada 2 itens (0-1 -> fase 0 | 2-3 -> fase 1 | 4-5 -> fase 2 | 6 -> fase 3)
	var next_phase := int(floor(items_collected / 2.0))
	if next_phase != current_phase:
		current_phase = next_phase
		beat_in_phase = 0
		if conductor:
			conductor.set_phase(current_phase)

func win_bossfight() -> void:
	is_defeated = true
	if conductor:
		conductor.stop()
	boss_defeated.emit()
	print("Boss derrotado!")
