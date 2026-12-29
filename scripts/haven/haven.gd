extends Control

signal leave
signal depart(layout: int)
signal continue_requested
signal keys_requested
signal armory_requested

const Profile := preload("res://scripts/progression/profile.gd")
const Stations := preload("res://scripts/haven/stations.gd")

@onready var hall := $View/Sanctuary/Hall
@onready var hero: CharacterBody3D = $View/Sanctuary/Hall/Knight
@onready var eyes: Camera3D = $View/Sanctuary/Hall/Knight/Eyes
@onready var guide := $Guide
var profile: Profile
var can_continue := false
var external := false
var focus_frame := 0
var stride := 0.0


func _ready() -> void:
	$View.process_mode = Node.PROCESS_MODE_PAUSABLE
	guide.profile = profile
	guide.can_continue = can_continue
	guide.home = profile.haven
	guide.leave.connect(leave.emit)
	guide.depart.connect(depart.emit)
	guide.continue_requested.connect(continue_requested.emit)
	guide.keys_requested.connect(keys_requested.emit)
	guide.armory_requested.connect(armory_requested.emit)
	guide.closed.connect(refresh_mouse)
	guide.chime.connect(_sound)
	$Chime.stream = preload("res://assets/crypt/chime.wav")
	if profile.haven.arrive():
		guide.notify("Bronzene Wegmarke geborgen   ·   Neue Trophäe")
		_sound()
	profile.flush()
	hall.build(guide.awards())
	refresh_mouse()


func _sound() -> void:
	$Chime.play()


func refresh_mouse() -> void:
	focus_frame = Engine.get_process_frames()
	external = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if guide.browsing else Input.MOUSE_MODE_CAPTURED
	guide.queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not external and not guide.browsing:
		guide.open()


func _input(event: InputEvent) -> void:
	if external or is_queued_for_deletion():
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_focus_next") and not guide.browsing:
		get_viewport().set_input_as_handled()
		if guide.browsing:
			guide.close()
		else:
			guide.open()
		return
	if guide.browsing:
		if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			guide.turn(-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1)
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and Engine.get_process_frames() > focus_frame + 1:
		hero.rotate_y(-event.screen_relative.x * 0.0026)
		eyes.rotation.x = clampf(eyes.rotation.x - event.screen_relative.y * 0.0026, -1.32, 1.32)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		if guide.nearby >= 0:
			guide.open(guide.nearby)
		else:
			guide.notify("Gehe näher heran oder öffne den Wegweiser mit Tab")


func _physics_process(delta: float) -> void:
	if external or guide.browsing:
		return
	var move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := hero.basis * Vector3(move.x, 0, move.y)
	var velocity := direction * (7.3 if Input.is_action_pressed("sprint") else 4.8)
	velocity.y = -0.5
	hero.velocity = velocity
	hero.move_and_slide()
	stride += delta * hero.get_real_velocity().length() * 2.4
	eyes.position.y = 1.52 + sin(stride * 2) * 0.025
	var nearest := -1
	var distance := 3.25
	for i in Stations.SPOTS.size():
		var offset: Vector3 = Stations.SPOTS[i] - hero.position
		if offset.length() < distance and -hero.basis.z.dot(offset.normalized()) > 0.14:
			nearest = i
			distance = offset.length()
	if guide.nearby != nearest:
		guide.nearby = nearest
		guide.queue_redraw()
