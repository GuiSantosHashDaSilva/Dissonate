extends Panel

@export var boss: Node2D
@export_file("*.tscn") var main_menu_scene: String # Selecione a cena do menu no Inspetor
@export var drop_duration: float = 0.8
@export var delay_before_drop: float = 0.6
@export var wait_before_menu: float = 4.0 # Segundos com o painel na tela antes do fade

func _ready() -> void:
	visible = false

	var label := get_node_or_null("Label") as Label
	if label:
		label.text = "Parabéns, você aprendeu o campo harmônico de Dm, obrigado por jogar!"

	if boss and boss.has_signal("boss_defeated"):
		boss.boss_defeated.connect(_on_boss_defeated)

func _on_boss_defeated() -> void:
	await get_tree().create_timer(delay_before_drop).timeout
	show_panel()

func show_panel() -> void:
	var viewport_size := get_viewport_rect().size
	var target_pos := (viewport_size - size) / 2.0

	position = Vector2(target_pos.x, -size.y - 40.0)
	visible = true

	var tween := create_tween()
	tween.tween_property(self, "position:y", target_pos.y, drop_duration)\
		.set_trans(Tween.TRANS_BACK)\
		.set_ease(Tween.EASE_OUT)

	await tween.finished
	await get_tree().create_timer(wait_before_menu).timeout

	if not main_menu_scene.is_empty():
		Transicao.change_scene_with_fade(main_menu_scene)
