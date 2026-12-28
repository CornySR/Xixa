extends Node

const ROOM := preload("res://scenes/world/foundation_room.tscn")
const ARENA := preload("res://scenes/world/arena.tscn")

@onready var menu := $MenuLayer/MainMenu
var room: Node2D


func _start_descent() -> void:
	_open_room(ARENA)
	room.retry_requested.connect(_start_descent, CONNECT_ONE_SHOT)


func _explore() -> void:
	_open_room(ROOM)


func _open_room(scene: PackedScene) -> void:
	if room:
		room.queue_free()
	menu.hide()
	room = scene.instantiate()
	room.return_requested.connect(_return_to_menu, CONNECT_ONE_SHOT)
	add_child(room)


func _return_to_menu() -> void:
	room.queue_free()
	room = null
	menu.open()
