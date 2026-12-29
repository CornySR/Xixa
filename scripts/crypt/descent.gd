extends Control

signal talent_requested
signal armory_requested
signal return_requested
signal retry_requested
signal advance_requested(run)

const Profile := preload("res://scripts/progression/profile.gd")
const Run := preload("res://scripts/crypt/run.gd")
const Checkpoint := preload("res://scripts/crypt/checkpoint.gd")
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
const EXTRA_SPAWNS := [
	Vector3(-6, 0, -5.8), Vector3(6, 0, -7.5), Vector3(1, 0, -8.7),
	Vector3(6.2, 0, -2.3), Vector3(-3.3, 0, -11.2), Vector3(-6.3, 0, -2.5),
]

@onready var crypt := $View/Dungeon/Crypt
@onready var knight := $View/Dungeon/Crypt/Knight
@onready var hud := $HUD
@onready var actions := $Overlay/Actions
@onready var blessings: VBoxContainer = $Overlay/Actions/Blessings
@onready var hazards := $View/Dungeon/Crypt/Hazards
@onready var first_frame := Engine.get_process_frames()
var run := Run.new()
var profile := Profile.new()
var skills_open := false
var checkpoint := Checkpoint.new()
var confirming := false
var supplies: Array[Sprite3D] = []
var kills := 0
var total := 0
var finished := false


func _enter_tree() -> void:
	$View/Dungeon/Crypt.layout = run.layout(run.depth)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$View.process_mode = Node.PROCESS_MODE_PAUSABLE
	knight.character = profile.character
	knight.armory = profile.armory
	knight.apply_run(run)
	profile.character.advanced.connect(_level_up)
	actions.get_node("Talents").pressed.connect(talent_requested.emit)
	actions.get_node("Armory").pressed.connect(armory_requested.emit)
	knight.impact.connect(crypt.get_node("Remains").impact)
	knight.sound_requested.connect(_sound)
	knight.fallen.connect(_show_overlay.bind("Gefallen", true))
	var curse := run.curse(run.depth)
	hazards.knight = knight
	hazards.burning = curse == Run.Curse.SIGILS
	if curse:
		hud.notify("%s · %s" % [Run.CURSES[curse], Run.EFFECTS[curse]])
		hud.message_time = 3.25
	var lineup := run.lineup()
	var points: Array = crypt.dungeon.enemies if crypt.dungeon else SPAWNS + EXTRA_SPAWNS
	total = lineup.size()
	for i in total:
		var guard := GUARD.instantiate()
		guard.position = points[i]
		if i == 0 and crypt.layout == Run.Layout.ARENA:
			guard.position.x = -2.35
		guard.configure(lineup[i], run, crypt)
		if guard.kind == "regent":
			guard.position = Vector3(0, 0, -0.5)
			hud.boss = guard
			hud.boss_name = Run.BOSSES[run.boss_type()]
		guard.wounded.connect(_on_wound.bind(guard))
		crypt.get_node("Enemies").add_child(guard)
	if crypt.dungeon:
		for point in crypt.dungeon.tonics:
			_supply(TONIC, point)
		for point in crypt.dungeon.crates:
			_supply(SHELLS, point)
		hud.arena = crypt
	else:
		_supply(TONIC, Vector3(-6, 0.34, 6))
		_supply(TONIC, Vector3(5.6, 0.34, -4))
		_supply(SHELLS, Vector3(6, 0.34, 6))
		_supply(SHELLS, Vector3(-4.4, 0.34, -3))
	hud.knight = knight
	hud.total = total
	hud.location = "Ebene %d  ·  %s" % [run.depth, Run.AREAS[crypt.layout]]
	for button in [actions.get_node("Resume"), actions.get_node("Save"), actions.get_node("Talents"),
			actions.get_node("Armory"), actions.get_node("Retry"), actions.get_node("Menu")]:
		button.mouse_entered.connect(button.grab_focus)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if skills_open:
		return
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
		if blessings.visible and event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_1, KEY_2, KEY_3]:
				get_viewport().set_input_as_handled()
				blessings.get_child(event.keycode - KEY_1).pressed.emit()
		return
	if event is InputEventMouseMotion and Engine.get_process_frames() > first_frame + 1:
		knight.look(event.screen_relative)
	elif event.is_action_pressed("attack"):
		knight.wants_attack = true
	elif event.is_action_pressed("reload"):
		knight.reload()
	elif event.is_action_pressed("axe"):
		knight.equip(knight.Weapon.AXE)
	elif event.is_action_pressed("shotgun"):
		knight.equip(knight.Weapon.SHOTGUN)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_3, KEY_4, KEY_5]:
		knight.equip(event.keycode - KEY_1)
	elif event.is_action_pressed("switch_weapon"):
		var step := -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1
		knight.equip(wrapi(knight.weapon + step, 0, knight.Weapon.size()))


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and not $Overlay.visible and not skills_open:
		_show_overlay("Pause")


func _physics_process(delta: float) -> void:
	if skills_open or $Overlay.visible:
		return
	if kills == total:
		crypt.portal.rotate_object_local(Vector3.BACK, delta * 0.36)
	hud.danger = hazards.sigil and hazards.sigil.position.distance_to(knight.position) < hazards.RADIUS
	hud.explosive = false
	for enemy in crypt.get_node("Enemies").get_children():
		if enemy.threatens():
			hud.danger = true
			if enemy.kind == "bomber":
				hud.explosive = true
				break
	for i in range(supplies.size() - 1, -1, -1):
		var item := supplies[i]
		if knight.position.distance_to(item.position) > 1.15:
			continue
		if item.texture == TONIC:
			if knight.health == knight.max_health:
				continue
			knight.health = mini(knight.max_health, knight.health + 35)
			hud.notify("Heiltrank")
		else:
			knight.arsenal.replenish()
			hud.notify("Munition für alle Schusswaffen")
		_sound(CHIME)
		supplies.remove_at(i)
		item.queue_free()
	if kills == total and knight.position.distance_to(crypt.exit_point) < 1.65:
		_offer_blessings()


func _supply(texture: Texture2D, point: Vector3) -> void:
	var item := Sprite3D.new()
	item.texture = texture
	item.position = point
	item.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	item.pixel_size = 0.024
	item.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	crypt.add_child(item)
	supplies.append(item)


func _level_up(_level: int) -> void:
	hud.level_time = 3.2
	_sound(CHIME)


func _on_wound(point: Vector3, direction: Vector3, lethal: bool, melee: bool,
		critical: bool, blast: bool, enemy: CharacterBody3D) -> void:
	crypt.get_node("Remains").splatter(point, direction, lethal)
	_sound(CRUNCH)
	if lethal:
		kills += 1
		hud.kills = kills
		var before: int = profile.character.xp
		knight.effects.defeated(enemy, kills, critical, blast)
		var drop := profile.armory.loot(run.world_seed, run.depth, kills, enemy.kind == "regent")
		if drop != "":
			knight.refresh_mods()
			hud.show_loot(drop)
			if profile.armory.grades[drop] >= 2:
				_sound(CHIME)
		if profile.character.xp > before:
			hud.show_xp(profile.character.xp - before)
		if melee:
			knight.health = mini(knight.max_health, knight.health + run.rank("leech") * 3)
		if kills == total:
			hazards.stop()
			crypt.open_gate()
			_sound(CHIME)
			hud.notify("Das Portal ist offen")
			return
		if run.curse(run.depth) == Run.Curse.SHARDS:
			hazards.burst(Vector3(point.x, 0.8, point.z), Vector3.FORWARD, 6, TAU / 6, 3.4)
		if kills == 3 and not crypt.dungeon:
			for other in crypt.get_node("Enemies").get_children():
				other.active = true


func _sound(clip: AudioStream) -> void:
	var voice := AudioStreamPlayer.new()
	voice.stream = clip
	voice.volume_db = -6
	voice.finished.connect(voice.queue_free)
	$View.add_child(voice)
	voice.play()


func refresh_talents() -> void:
	var count := profile.armory.fresh.size()
	actions.get_node("Armory").text = "Arsenal   ·   %d neu   [I]" % count if count else "Arsenal   ·   I"
	actions.get_node("Talents").text = "Talentbaum   ·   Stufe %d   ·   %d Punkt%s frei   [T]" % [
			profile.character.level, profile.character.points(), "" if profile.character.points() == 1 else "e"]


func _show_overlay(title: String, end := false) -> void:
	profile.flush()
	refresh_talents()
	finished = end
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Overlay.show()
	actions.get_node("Title").text = title
	var curse := run.curse(run.depth)
	var info := "Ebene %d   ·   %d / %d Feinde   ·   %d insgesamt" % [run.depth, kills, total, run.slain + kills]
	if curse:
		info += "\n" + Run.EFFECTS[curse]
	var built: PackedStringArray = []
	for id in run.ranks:
		built.append("%s %d" % [Run.BLESSINGS[id][0], run.rank(id)])
		if built.size() == 3:
			info += "\n" + "  ·  ".join(built)
			built.clear()
	if not built.is_empty():
		info += "\n" + "  ·  ".join(built)
	actions.get_node("Details").text = info
	actions.get_node("Resume").visible = not end
	actions.get_node("Save").visible = not end
	actions.get_node("Save").text = "Ebenenstart speichern"
	confirming = false
	actions.get_node("Retry" if end else "Resume").grab_focus()


func _save() -> void:
	var button: Button = actions.get_node("Save")
	if checkpoint.exists() and not confirming:
		var saved := checkpoint.read()
		if not saved:
			button.text = "Ungültiger Spielstand bleibt geschützt"
			return
		confirming = true
		button.text = "Stand von Ebene %d ersetzen? Erneut bestätigen" % saved.depth
		return
	var result := checkpoint.save(run, confirming)
	confirming = false
	if result == OK:
		button.text = "Ebenenstart gespeichert"
		actions.get_node("Resume").grab_focus()
	else:
		button.text = "Speichern fehlgeschlagen · " + error_string(result)


func _offer_blessings() -> void:
	var previous: int = profile.character.xp
	profile.character.award(25)
	var gained: int = profile.character.xp - previous
	_show_overlay("Wähle deinen Segen", true)
	var next := run.depth + 1
	var info := "Ebene %d  ·  %s  ·  bis zu 25 Leben zurück" % [next, Run.AREAS[run.layout(next)]]
	if gained:
		info += "  ·  +%d XP" % gained
	if run.curse(next):
		info += "\n" + Run.CURSES[run.curse(next)] + "  ·  " + Run.EFFECTS[run.curse(next)]
	actions.get_node("Details").text = info
	blessings.show()
	for id in run.offers():
		var option := Button.new()
		var blessing: Array = Run.BLESSINGS[id]
		var title: String = blessing[0]
		if blessing[2] > 0:
			title += " %d" % (run.rank(id) + 1)
		option.custom_minimum_size.y = 62
		option.add_theme_font_size_override("font_size", 20)
		option.text = "%d    %s   ·   %s" % [blessings.get_child_count() + 1, title, blessing[1]]
		option.pressed.connect(_choose.bind(id))
		option.mouse_entered.connect(option.grab_focus)
		blessings.add_child(option)
	blessings.get_child(0).grab_focus()


func _choose(id: String) -> void:
	run.advance(id, knight, kills)
	get_tree().paused = false
	advance_requested.emit(run)


func _resume() -> void:
	$Overlay.hide()
	first_frame = Engine.get_process_frames()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().paused = false


func _retry() -> void:
	get_tree().paused = false
	retry_requested.emit()


func _leave() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return_requested.emit()
