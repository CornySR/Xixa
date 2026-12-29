extends Node

const Profile := preload("res://scripts/progression/profile.gd")
const Workshop := preload("res://scripts/ui/workshop.gd")
const TalentTree := preload("res://scripts/ui/talents.gd")
const ROOM := preload("res://scenes/crypt/descent.tscn")
const Run := preload("res://scripts/crypt/run.gd")
const Checkpoint := preload("res://scripts/crypt/checkpoint.gd")

@onready var menu := $MenuLayer/MainMenu
var room: Control
var checkpoint := Checkpoint.new()
var profile := Profile.new()
var talents := TalentTree.new()
var workshop := Workshop.new()
var previous_focus: Control
var was_paused := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	profile.open()
	talents.name = "TalentTree"
	workshop.name = "Workshop"
	for panel in [talents, workshop]:
		panel.theme = menu.theme
		$MenuLayer.add_child(panel)
		panel.closed.connect(_close_panel)
	menu.get_node("Options/Armory").pressed.connect(_open_workshop)
	menu.get_node("Options/Talents").pressed.connect(_open_talents)
	_update_level()
	menu.get_node("Options/Continue").pressed.connect(_continue)
	menu.route_requested.connect(_start_route)
	_refresh_checkpoint()


func _exit_tree() -> void:
	profile.flush()


func _update_level() -> void:
	var found := profile.armory.fresh.size()
	menu.get_node("Options/Armory").text = "Arsenal   ·   %d neu" % found if found else "Arsenal   ·   I"
	menu.get_node("Options/Talents").text = "Talentbaum   ·   Stufe %d" % profile.character.level


func _input(event: InputEvent) -> void:
	var key: int = event.keycode if event is InputEventKey and event.pressed and not event.echo else 0
	if talents.visible or workshop.visible:
		if event.is_action_pressed("ui_cancel") or key == (KEY_T if talents.visible else KEY_I):
			get_viewport().set_input_as_handled()
			_close_panel()
		elif workshop.visible and key in [KEY_2, KEY_3, KEY_4, KEY_5]:
			get_viewport().set_input_as_handled()
			workshop.select_gun(key - KEY_1)
	elif key in [KEY_T, KEY_I] and (room or menu.get_node("Options").visible):
		get_viewport().set_input_as_handled()
		if key == KEY_T:
			_open_talents()
		else:
			_open_workshop()


func _open_talents() -> void:
	_pause_for_panel()
	talents.open(profile, room == null)


func _open_workshop() -> void:
	_pause_for_panel()
	workshop.open(profile, room.knight if room else null)


func _pause_for_panel() -> void:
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


func _close_panel() -> void:
	talents.hide()
	workshop.hide()
	get_tree().paused = was_paused
	if room:
		room.skills_open = false
		room.knight.refresh_limit(room.run.max_life())
		room.knight.refresh_mods()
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
	room.armory_requested.connect(_open_workshop)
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
