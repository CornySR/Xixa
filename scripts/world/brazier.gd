extends StaticBody2D


func _fade(_player: Node2D) -> void:
	modulate.a = 0.28


func _restore(_player: Node2D) -> void:
	modulate.a = 1.0
