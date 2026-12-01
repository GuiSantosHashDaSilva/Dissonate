extends Node2D

@export var painelSapo : Panel 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_limitequeda_body_entered(body: Node2D) -> void:
	body.global_position = Vector2(291,866)


func _on_gatilhobossfight_body_entered(body: Node2D) -> void:
	#painelSapo.visible = true
	#get_tree().change_scene_to_file("res://Cenas/bossfight.tscn")
	pass
