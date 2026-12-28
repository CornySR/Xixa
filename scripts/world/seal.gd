extends Area2D

signal activated

const LIT_STONE := preload("res://assets/world/seal_lit.png")
var pulse: Tween


func _ready() -> void:
	pulse = create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	pulse.tween_property($Light, "modulate:a", 0.85, 0.8)
	pulse.tween_property($Light, "modulate:a", 0.32, 0.8)


func _light_seal(_player: Node2D) -> void:
	set_deferred("monitoring", false)
	pulse.kill()
	$Stone.texture = LIT_STONE
	$Light.modulate = Color(0.08, 1, 0.86)
	create_tween().tween_property($Light, "modulate:a", 0.5, 0.42)
	activated.emit()
