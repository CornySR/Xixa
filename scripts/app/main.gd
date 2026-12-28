extends Node

const ROOM := preload("res://scenes/crypt/descent.tscn")

@onready var menu := $MenuLayer/MainMenu
var room: Control


func _start_descent() -> void:
	if room:
		return
	menu.hide()
	room = ROOM.instantiate()
	room.return_requested.connect(_return_to_menu, CONNECT_ONE_SHOT)
	room.retry_requested.connect(_retry, CONNECT_ONE_SHOT)
	add_child(room)


func _retry() -> void:
	room.queue_free()
	room = null
	_start_descent()


func _return_to_menu() -> void:
	room.queue_free()
	room = null
	menu.open()
