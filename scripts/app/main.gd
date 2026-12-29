extends Node

const Profile := preload("res://scripts/progression/profile.gd")
const TalentTree := preload("res://scripts/ui/talents.gd")
const ROOM := preload("res://scenes/crypt/descent.tscn")
const Run := preload("res://scripts/crypt/run.gd")
const Checkpoint := preload("res://scripts/crypt/checkpoint.gd")

@onready var menu := $MenuLayer/MainMenu
var room: Control
var checkpoint := Checkpoint.new()
var profile := Profile.new()
var talents := TalentTree.new()
var previous_focus: Control
var was_paused := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	profile.open()
	talents.name = "TalentTree"
	talents.theme = menu.theme
	$MenuLayer.add_child(talents)
	talents.closed.connect(_close_talents)
	menu.get_node("Options/Talents").pressed.connect(_open_talents)
	_update_level()
	menu.get_node("Options/Continue").pressed.connect(_continue)
	menu.route_requested.connect(_start_route)
	_refresh_checkpoint()


func _exit_tree() -> void:
	profile.flush()


func _update_level() -> void:
	menu.get_node("Options/Talents").text = "Talentbaum   ·   Stufe %d" % profile.character.level


func _input(event: InputEvent) -> void:
	var toggle: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_T
	if talents.visible:
		if toggle or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_close_talents()
	elif toggle and (room or menu.get_node("Options").visible):
		get_viewport().set_input_as_handled()
		_open_talents()


func _open_talents() -> void:
	previous_focus = get_viewport().gui_get_focus_owner()
	was_paused = get_tree().paused
	if room:
		room.skills_open = true
		room.actions.hide()
	else:
		menu.get_node("Options").hide()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	profile.flush()
	talents.open(profile, room == null)


func _close_talents() -> void:
	talents.hide()
	get_tree().paused = was_paused
	if room:
		room.skills_open = false
		room.knight.refresh_limit(room.run.max_life())
		room.actions.show()
		room.refresh_talents()
		if not was_paused:
			room._resume()
	else:
		menu.get_node("Options").show()
		_update_level()
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()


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
	room.profile = profile
	room.talent_requested.connect(_open_talents)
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
	_update_level()
	menu.open()
