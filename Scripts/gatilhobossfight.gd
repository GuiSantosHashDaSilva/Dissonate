extends Area2D # Pode trocar para Area2D se anexar direto na área

@export_file("*.tscn") var bossfight_scene: String # Selecione a cena da bossfight no Inspetor
@export var detection_area: Area2D # Arraste a Area2D de contato aqui
@export var dialogue_box: Control # Arraste o Panel/Label do diálogo aqui

@export_group("Configuração do Diálogo")
@export_multiline var dialogue_text: String = "Prepare-se para enfrentar o ritmo de Ré menor!"
@export var wait_seconds: float = 3.0 # Tempo de espera após exibir o diálogo

var has_triggered: bool = false

func _ready() -> void:
	if dialogue_box:
		dialogue_box.visible = false

	if detection_area:
		detection_area.body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if has_triggered:
		return

	# Verifica se quem entrou na área é o jogador (CharacterBody2D ou grupo "player")
	if body is CharacterBody2D or body.is_in_group("player"):
		has_triggered = true
		start_boss_intro(body)

func start_boss_intro(player: Node2D) -> void:
	# 1. Trava a movimentação do jogador durante o diálogo
	player.set_physics_process(false)
	var anim := player.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if anim and anim.sprite_frames.has_animation("idle"):
		anim.play("idle")

	# 2. Exibe o diálogo na tela
	if dialogue_box:
		var label := dialogue_box.get_node_or_null("Label") as Label
		if label:
			label.text = dialogue_text
		dialogue_box.visible = true

	# 3. Aguarda os segundos configurados antes de iniciar o fade
	await get_tree().create_timer(wait_seconds).timeout

	# 4. Chama o Autoload Transicao criado anteriormente
	if not bossfight_scene.is_empty():
		Transicao.change_scene_with_fade(bossfight_scene)
