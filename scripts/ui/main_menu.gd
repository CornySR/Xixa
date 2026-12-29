extends Control

signal start_requested
signal route_requested(layout: int)

const Run := preload("res://scripts/crypt/run.gd")


func _ready() -> void:
	for button in $Options.get_children():
		button.mouse_entered.connect(button.grab_focus)
	$Options/Dungeons.pressed.connect(_routes)
	$Routes/Back.pressed.connect(_back)
	for i in Run.LARGE.size():
		var button := $Routes.get_child(i + 1)
		button.pressed.connect(_select.bind(Run.LARGE[i]))
	for button in $Routes.get_children():
		if button is Button:
			button.mouse_entered.connect(button.grab_focus)
	$Version.text = "v" + ProjectSettings.get_setting("application/config/version")
	open()


func _routes() -> void:
	$Options.hide()
	$Routes.show()
	$Routes/Garden.grab_focus()


func _back() -> void:
	$Routes.hide()
	$Options.show()
	$Options/Dungeons.grab_focus()


func _select(layout: int) -> void:
	_back()
	route_requested.emit(layout)


func open() -> void:
	show()
	$Options/Start.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and $Routes.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_back()
	elif is_visible_in_tree() and $Help.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_hide_controls()


func _on_start_pressed() -> void:
	start_requested.emit()


func _show_controls() -> void:
	$Options.hide()
	$Help.show()
	$Help/Back.grab_focus()


func _hide_controls() -> void:
	$Help.hide()
	$Options.show()
	$Options/Controls.grab_focus()


func _quit() -> void:
	get_tree().quit()
