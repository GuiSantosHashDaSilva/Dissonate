extends CanvasLayer

@onready var progress_bar: ProgressBar = $ProgressBar
@onready var label: Label = get_node_or_null("Label")

@export var boss: Node2D # Arraste o nó do Boss aqui pelo Inspetor

func _ready() -> void:
	if boss:
		progress_bar.min_value = 0.0
		progress_bar.max_value = float(boss.chord_names.size())
		progress_bar.value = 0.0
		update_label(0, boss.chord_names.size(), "")
		boss.chord_collected.connect(_on_chord_collected)

func _on_chord_collected(current: int, total: int, chord_name: String) -> void:
	progress_bar.max_value = float(total)
	
	# Preenche a barra suavemente a cada acorde coletado
	var tween := create_tween()
	tween.tween_property(progress_bar, "value", float(current), 0.25)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)
		
	update_label(current, total, chord_name)

func update_label(current: int, total: int, chord_name: String) -> void:
	if not label:
		return
	if chord_name.is_empty():
		label.text = "Acordes: %d / %d" % [current, total]
	else:
		label.text = "Acordes: %d / %d  (%s)" % [current, total, chord_name]
