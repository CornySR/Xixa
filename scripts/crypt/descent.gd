extends Control

signal return_requested
signal retry_requested

const GUARD := preload("res://scenes/crypt/skeleton.tscn")
const TONIC := preload("res://assets/crypt/tonic.png")
const SHELLS := preload("res://assets/crypt/shells.png")
const CHIME := preload("res://assets/crypt/chime.wav")
const CRUNCH := preload("res://assets/crypt/crunch.wav")
const SPAWNS := [
	Vector3(0, 0, 4), Vector3(-5.4, 0, 2.8), Vector3(5.3, 0, 2.1),
	Vector3(-1.3, 0, -3.2), Vector3(2.2, 0, -6.4), Vector3(-5.4, 0, -8.7),
	Vector3(0, 0, -10.8), Vector3(5.6, 0, -10.4),
]

@onready var crypt := $View/Dungeon/Crypt
@onready var knight := $View/Dungeon/Crypt/Knight
@onready var hud := $HUD
@onready var actions := $Overlay/Actions
var supplies: Array[Sprite3D] = []
var kills := 0
var finished := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$View.process_mode = Node.PROCESS_MODE_PAUSABLE
	knight.impact.connect(crypt.get_node("Remains").impact)
	knight.sound_requested.connect(_sound)
	knight.fallen.connect(_show_overlay.bind("Gefallen", true))
	for point in SPAWNS:
		var guard := GUARD.instantiate()
		guard.position = point
		guard.target = knight
		guard.grid = crypt.paths
		guard.wounded.connect(_on_wound)
		crypt.get_node("Enemies").add_child(guard)
	_supply(TONIC, Vector3(-6, 0.34, 6))
	_supply(TONIC, Vector3(5.6, 0.34, -4))
	_supply(SHELLS, Vector3(6, 0.34, 6))
	_supply(SHELLS, Vector3(-4.4, 0.34, -3))
	hud.knight = knight
	hud.total = SPAWNS.size()
	for button in [actions.get_node("Resume"), actions.get_node("Retry"), actions.get_node("Menu")]:
		button.mouse_entered.connect(button.grab_focus)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if finished:
			_leave()
		elif $Overlay.visible:
			_resume()
		else:
			_show_overlay("Pause")
		return
	if $Overlay.visible:
		return
	if event is InputEventMouseMotion:
		knight.look(event.screen_relative)
	elif event.is_action_pressed("attack"):
		knight.wants_attack = true
	elif event.is_action_pressed("reload"):
		knight.reload()
	elif event.is_action_pressed("axe"):
		knight.equip(knight.Weapon.AXE)
	elif event.is_action_pressed("shotgun"):
		knight.equip(knight.Weapon.SHOTGUN)
	elif event.is_action_pressed("switch_weapon"):
		knight.equip(knight.Weapon.AXE if knight.weapon == knight.Weapon.SHOTGUN else knight.Weapon.SHOTGUN)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not $Overlay.visible:
		_show_overlay("Pause")


func _physics_process(delta: float) -> void:
	if $Overlay.visible:
		return
	crypt.portal.rotate_object_local(Vector3.BACK, delta * 0.36 if kills == SPAWNS.size() else 0.0)
	for i in range(supplies.size() - 1, -1, -1):
		var item := supplies[i]
		if knight.position.distance_to(item.position) > 1.15:
			continue
		if item.texture == TONIC:
			if knight.health == 100:
				continue
			knight.health = mini(100, knight.health + 35)
			hud.notify("Heiltrank")
		else:
			knight.reserve += 6
			hud.notify("+6 Patronen")
		_sound(CHIME)
		supplies.remove_at(i)
		item.queue_free()
	if kills == SPAWNS.size() and knight.position.distance_to(crypt.EXIT) < 1.65:
		_show_overlay("Abstieg geschafft", true)


func _supply(texture: Texture2D, point: Vector3) -> void:
	var item := Sprite3D.new()
	item.texture = texture
	item.position = point
	item.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	item.pixel_size = 0.024
	item.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	crypt.add_child(item)
	supplies.append(item)


func _on_wound(point: Vector3, direction: Vector3, lethal: bool) -> void:
	crypt.get_node("Remains").splatter(point, direction, lethal)
	_sound(CRUNCH)
	if lethal:
		kills += 1
		hud.kills = kills
		if kills == SPAWNS.size():
			crypt.open_gate()
			_sound(CHIME)
			hud.notify("Das Siegel im zweiten Gewölbe ist offen")
		elif kills >= 3:
			for enemy in crypt.get_node("Enemies").get_children():
				enemy.active = true


func _sound(clip: AudioStream) -> void:
	var voice := AudioStreamPlayer.new()
	voice.stream = clip
	voice.volume_db = -6
	voice.finished.connect(voice.queue_free)
	$View.add_child(voice)
	voice.play()


func _show_overlay(title: String, end := false) -> void:
	finished = end
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Overlay.show()
	actions.get_node("Title").text = title
	actions.get_node("Details").text = "%d von %d Wächtern besiegt" % [kills, SPAWNS.size()]
	actions.get_node("Resume").visible = not end
	actions.get_node("Retry" if end else "Resume").grab_focus()


func _resume() -> void:
	$Overlay.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false


func _retry() -> void:
	get_tree().paused = false
	retry_requested.emit()


func _leave() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return_requested.emit()
