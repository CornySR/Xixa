extends CharacterBody2D

enum Facing { DOWN, SIDE, UP }

@export var speed := 112.0
@onready var warrior: Sprite2D = $Warrior

var facing := Facing.DOWN
var stride := 0.0


func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = direction * speed
	move_and_slide()
	_update_walk(direction, delta)


func _update_walk(direction: Vector2, delta: float) -> void:
	if direction.x != 0:
		facing = Facing.SIDE
		warrior.flip_h = direction.x < 0
	elif direction.y != 0:
		facing = Facing.DOWN if direction.y > 0 else Facing.UP
		warrior.flip_h = false

	if get_position_delta().length_squared() > 0.0001:
		stride = fmod(stride + delta * 10.0, warrior.hframes)
	else:
		stride = 0.0
	warrior.frame_coords = Vector2i(int(stride), facing)
