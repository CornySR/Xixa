extends Sprite2D


func _ready() -> void:
	frame = randi_range(0, hframes - 1)


func _animate() -> void:
	frame = (frame + 1) % hframes
	$Light.modulate.a = randf_range(0.53, 0.78)
