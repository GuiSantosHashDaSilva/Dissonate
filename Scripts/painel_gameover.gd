extends Panel

@export var player: Area2D
@export var boss: Node2D
@export var conductor: AudioStreamPlayer
@export_file("*.tscn") var main_menu_scene: String # Opcional, caso adicione botão de menu

@onready var retry_button: Button = $BtnTentarNovamente
@onready var menu_button: Button = get_node_or_null("BtnMenu")

func _ready() -> void:
	visible = false
	modulate.a = 0.0

	var label := get_node_or_null("Label") as Label
	if label:
		label.text = "Você perdeu o ritmo! Tente novamente."

	if retry_button:
		retry_button.pressed.connect(_on_retry_pressed)

	if menu_button:
		menu_button.pressed.connect(_on_menu_pressed)

	if player and player.has_signal("player_died"):
		player.player_died.connect(_on_player_died)

func _on_player_died() -> void:
	# Interrompe a música e impede o Boss de continuar lançando ataques
	if conductor:
		conductor.stop()
	if boss and "is_defeated" in boss:
		boss.is_defeated = true

	show_game_over()

func show_game_over() -> void:
	visible = true
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.45)

	if retry_button:
		retry_button.grab_focus() # Permite confirmar usando Enter/Espaço no teclado

func _on_retry_pressed() -> void:
	var current_scene_path := get_tree().current_scene.scene_file_path
	Transicao.change_scene_with_fade(current_scene_path)

func _on_menu_pressed() -> void:
	if not main_menu_scene.is_empty():
		Transicao.change_scene_with_fade(main_menu_scene)
