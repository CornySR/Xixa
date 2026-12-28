extends Node2D

signal return_requested
signal seal_activated

@export var exploration := true

@onready var seals: Node2D = $Seals
@onready var objective: Label = $HUD/Objective
var activated := 0


func _ready() -> void:
	var camera: Camera2D = $Objects/Player/Camera2D
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = $Hall.texture.get_width()
	camera.limit_bottom = $Hall.texture.get_height()
	if not exploration:
		$HUD.hide()
		set_process_unhandled_input(false)
		# Alle Geschosse und Gegner bleiben im Blick.
		camera.top_level = true
		camera.position = Vector2(320, 200)
		camera.zoom = Vector2(2, 2)
	for seal in seals.get_children():
		seal.activated.connect(_on_seal_activated, CONNECT_ONE_SHOT)
	_update_objective()


func _on_seal_activated() -> void:
	activated += 1
	seal_activated.emit()
	_update_objective()


func _update_objective() -> void:
	var total := seals.get_child_count()
	var prompt := "Betritt die Siegel" if activated < total else "Alle Siegel erweckt"
	objective.text = "%s   ·   %d / %d" % [prompt, activated, total]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_return_to_menu()


func _return_to_menu() -> void:
	return_requested.emit()
