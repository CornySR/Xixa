extends Control

signal start_requested
signal explore_requested


func _ready() -> void:
	for button in $Options.get_children():
		button.mouse_entered.connect(button.grab_focus)
	$Version.text = "v" + ProjectSettings.get_setting("application/config/version")
	open()


func open() -> void:
	show()
	$Options/Start.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and $Help.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_hide_controls()


func _on_start_pressed() -> void:
	start_requested.emit()


func _on_explore_pressed() -> void:
	explore_requested.emit()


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
