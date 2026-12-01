extends Node2D

signal boss_defeated
signal item_wave_spawned(correct_texture: Texture2D, correct_name: String)
signal chord_collected(current_count: int, total_count: int, chord_name: String)

@export var cleansing_wave_script: Script
@export var conductor: AudioStreamPlayer
@export var lanes_container: Node2D
@export var attack_scene: PackedScene
@export var item_scene: PackedScene
@export var attack_speed: float = 480.0

@export_group("Campo Harmônico de Ré Menor")
# Mantenha exatamente nesta ordem (0 a 6) para definir a sequência dos 7 itens corretos
@export var chord_names: Array[String] = ["Dm", "Em7", "F", "Gm", "Am", "Bb", "C"]
# Arraste as 7 texturas correspondentes na mesma ordem acima (0 = Dm ... 6 = C)
@export var chord_textures: Array[Texture2D] = []

var items_collected: int = 0
var current_phase: int = 0
var beat_in_phase: int = 0
var is_defeated: bool = false

var phase_charts: Array = [
	# FASE 0 (Alvos: Dm, Em7 - Só metrônomo)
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
	# FASE 1 (Alvos: F, Gm - Faixa 2)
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
	# FASE 2 (Alvos: Am, Bb - Faixa 3)
	[
		[0, 1, 2, 3, 4],
		[],
		[0, 4],
		[2],
		"ITEM",
		[],
		[1, 2, 3],
		[]
	],
	# FASE 3 (Alvo final: C - Clímax até coletar o 7º acorde)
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
	if not item_scene or chord_names.is_empty():
		return
	var markers := lanes_container.get_children()
	if markers.is_empty():
		return

	# Define qual acorde é o correto nesta etapa da batalha (0=Dm, 1=Em7, ..., 6=C)
	var target_idx := clampi(items_collected, 0, chord_names.size() - 1)

	# Separa os outros 6 acordes errados e embaralha para escolher 4 distintos
	var wrong_indices: Array[int] = []
	for idx in range(chord_names.size()):
		if idx != target_idx:
			wrong_indices.append(idx)
	wrong_indices.shuffle()

	# Monta a onda com o acorde correto + 4 acordes errados únicos e embaralha os trilhos
	var wave_chords: Array[int] = [target_idx]
	var needed_wrongs := markers.size() - 1
	for i in range(needed_wrongs):
		if i < wrong_indices.size():
			wave_chords.append(wrong_indices[i])
		else:
			wave_chords.append(randi() % chord_names.size())
	wave_chords.shuffle()

	var target_tex: Texture2D = chord_textures[target_idx] if target_idx < chord_textures.size() else null
	var target_name: String = chord_names[target_idx]

	for i in range(markers.size()):
		var chord_idx := wave_chords[i]
		var item := item_scene.instantiate()
		item.global_position = markers[i].global_position
		item.speed = attack_speed
		item.lane_index = i
		item.is_correct = (chord_idx == target_idx)
		item.boss_ref = self
		item.chord_name = chord_names[chord_idx]
		if chord_idx < chord_textures.size():
			item.chord_texture = chord_textures[chord_idx]
		get_parent().add_child(item)

	item_wave_spawned.emit(target_tex, target_name)

func on_correct_item_collected() -> void:
	if is_defeated:
		return

	items_collected += 1
	#print("Acorde coletado (", items_collected, "/", chord_names.size(), "): ", chord_names[items_collected - 1])
	var collected_name := chord_names[items_collected - 1]
	chord_collected.emit(items_collected, chord_names.size(), collected_name)

	if items_collected >= chord_names.size():
		win_bossfight()
		return

	# Troca de faixa e padrão a cada 2 acordes:
	# 0-1 (Dm, Em7) -> Fase 0 | 2-3 (F, Gm) -> Fase 1 | 4-5 (Am, Bb) -> Fase 2 | 6 (C) -> Fase 3
	var next_phase := int(floor(items_collected / 2.0))
	if next_phase != current_phase:
		current_phase = next_phase
		beat_in_phase = 0
		if conductor:
			conductor.set_phase(current_phase)

func win_bossfight() -> void:
	is_defeated = true
	if conductor and conductor.has_method("finish_current_loop"):
		conductor.finish_current_loop()

	spawn_cleansing_wave()
	boss_defeated.emit()
	print("Progressão completa! Boss derrotado!")

func spawn_cleansing_wave() -> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	var origin := player.global_position if player else global_position

	if cleansing_wave_script:
		var wave := Node2D.new()
		wave.set_script(cleansing_wave_script)
		wave.global_position = origin
		get_parent().add_child(wave)
	else:
		# Fallback: remove tudo imediatamente caso o script não esteja vinculado no Inspetor
		for proj in get_tree().get_nodes_in_group("boss_projectiles"):
			if is_instance_valid(proj):
				proj.queue_free()
