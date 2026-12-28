extends Node

const ROOM := preload("res://scenes/world/foundation_room.tscn")

@onready var menu := $MenuLayer/MainMenu
var room: Node2D


func _start_descent() -> void:
	if room:
		return
	menu.hide()
	room = ROOM.instantiate()
	room.return_requested.connect(_return_to_menu, CONNECT_ONE_SHOT)
	add_child(room)


func _return_to_menu() -> void:
	room.queue_free()
	room = null
	menu.open()
