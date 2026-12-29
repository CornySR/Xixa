extends Node

const ROOM := preload("res://scenes/crypt/descent.tscn")
const Run := preload("res://scripts/crypt/run.gd")
const Checkpoint := preload("res://scripts/crypt/checkpoint.gd")

@onready var menu := $MenuLayer/MainMenu
var room: Control
var checkpoint := Checkpoint.new()


func _ready() -> void:
	menu.get_node("Options/Continue").pressed.connect(_continue)
	menu.route_requested.connect(_start_route)
	_refresh_checkpoint()


func _refresh_checkpoint() -> void:
	var button: Button = menu.get_node("Options/Continue")
	button.visible = checkpoint.exists()
	if button.visible:
		var run := checkpoint.read()
		button.disabled = not run
		button.text = "Fortsetzen · Ebene %d" % run.depth if run else "Spielstand ungültig"


func _continue() -> void:
	var run := checkpoint.read()
	if run:
		_start_descent(run)
	else:
		_refresh_checkpoint()


func _start_descent(run := Run.new()) -> void:
	if room:
		return
	menu.hide()
	room = ROOM.instantiate()
	room.run = run
	room.checkpoint = checkpoint
	room.return_requested.connect(_return_to_menu, CONNECT_ONE_SHOT)
	room.retry_requested.connect(_retry, CONNECT_ONE_SHOT)
	room.advance_requested.connect(_advance, CONNECT_ONE_SHOT)
	add_child(room)


func _start_route(layout: int) -> void:
	var run := Run.new()
	run.entry = layout as Run.Layout
	_start_descent(run)


func _retry() -> void:
	var run := Run.new()
	run.entry = room.run.entry
	_advance(run)


func _advance(run: Run) -> void:
	room.queue_free()
	room = null
	_start_descent(run)


func _return_to_menu() -> void:
	room.queue_free()
	room = null
	_refresh_checkpoint()
	menu.open()
