extends Control

signal talent_requested
signal armory_requested
signal haven_requested
signal return_requested
signal retry_requested
signal advance_requested(run)

const Profile := preload("res://scripts/progression/profile.gd")
const Keystones := preload("res://scripts/progression/keystones.gd")
const Armory := preload("res://scripts/progression/armory.gd")
const Run := preload("res://scripts/crypt/run.gd")
const Checkpoint := preload("res://scripts/crypt/checkpoint.gd")
const Director := preload("res://scripts/crypt/director.gd")
const GUARD := preload("res://scenes/crypt/skeleton.tscn")
const TONIC := preload("res://assets/crypt/tonic.png")
const SHELLS := preload("res://assets/crypt/shells.png")
const CHIME := preload("res://assets/crypt/chime.wav")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const BREECH := preload("res://assets/crypt/breech.wav")
const DEFLECT := preload("res://assets/crypt/deflect.wav")
const SHATTER := preload("res://assets/crypt/shatter.wav")
const HIT := preload("res://assets/crypt/hit.wav")
const CRUNCH := preload("res://assets/crypt/crunch.wav")
const SPAWNS := [
	Vector3(0, 0, 4), Vector3(-5.4, 0, 2.8), Vector3(5.3, 0, 2.1),
	Vector3(-1.3, 0, -3.2), Vector3(2.2, 0, -6.4), Vector3(-5.4, 0, -8.7),
	Vector3(0, 0, -10.8), Vector3(5.6, 0, -10.4),
]
const EXTRA_SPAWNS := [
	Vector3(-1.35, 0, 4.65), Vector3(1.75, 0, 3.65),
	Vector3(-6, 0, -5.8), Vector3(6, 0, -7.5), Vector3(1, 0, -8.7),
	Vector3(6.2, 0, -2.3), Vector3(-3.3, 0, -11.2), Vector3(-6.3, 0, -2.5),
	Vector3(-4.2, 0, 1.8), Vector3(4.5, 0, 3.4), Vector3(0.55, 0, -4.7),
	Vector3(3.8, 0, -9.4), Vector3(-1.85, 0, -7.7),
	Vector3(4.5, 0, -2.7), Vector3(-4.4, 0, -3.1),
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
var won := false
var result_text := ""
var prize := ""
var potion := 35
var director: Director
var alert_delay := 0.0
var last_impact := {}
var sound_index := 0


func _enter_tree() -> void:
	$View/Dungeon/Crypt.layout = run.layout(run.depth)
	if run.layout(run.depth) == Run.Layout.ARENA:
		if run.key_level:
			$View/Dungeon/Crypt.keeper = run.route
		elif run.boss_type() >= 3:
			$View/Dungeon/Crypt.keeper = run.boss_type()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	$View.process_mode = Node.PROCESS_MODE_PAUSABLE
	hud.home = profile.haven
	actions.get_node("Haven").pressed.connect(_visit_haven)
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
	hud.hazards = hazards
	hazards.fields.summoned.connect(_summon)
	hazards.burning = run.has_effect(Run.Curse.SIGILS)
	hazards.mirror = run.has_effect(Run.Curse.MIRROR)
	hazards.speed_scale = 1.25 if run.has_effect(Run.Curse.STORM) else 1.0
	potion = 18 if run.has_effect(Run.Curse.FAMINE) else 35
	if run.key_level:
		crypt.get_node("Remains").fallen(knight.position + Vector3(-1.6, 0, -3.4))
		hud.trial = run
		actions.get_node("Retry").text = "Schlüsselstein erneut beginnen"
		actions.get_node("Menu").text = "Zur Schlüsselauswahl"
	if curse:
		hud.notify("%s · %s" % [Run.CURSES[curse], Run.EFFECTS[curse]])
		hud.message_time = 3.25
	var lineup := run.lineup()
	var points: Array = crypt.dungeon.enemies if crypt.dungeon else SPAWNS + EXTRA_SPAWNS
	var elites := run.elite_slots(lineup)
	hud.elite_count = elites.size()
	total = lineup.size()
	for i in total:
		var guard := GUARD.instantiate()
		guard.position = points[i]
		if i == 0 and crypt.layout == Run.Layout.ARENA:
			guard.position.x = -2.35
		guard.configure(lineup[i], run, crypt, elites.get(i, 0))
		if guard.is_boss():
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
		if run.reserve() > 0:
			director = Director.new()
			crypt.add_child(director)
			director.setup(self)
			hud.director = director
			total += run.reserve()
	else:
		_supply(TONIC, Vector3(-6, 0.34, 6))
		_supply(TONIC, Vector3(5.6, 0.34, -4))
		_supply(SHELLS, Vector3(6, 0.34, 6))
		_supply(SHELLS, Vector3(-4.4, 0.34, -3))
	hud.knight = knight
	knight.casings_ejected.connect(hud.guns.eject)
	hud.total = total
	hud.location = "Ebene %d  ·  %s" % [run.depth, Run.AREAS[crypt.layout]]
	if run.key_level:
		hud.location = "+%d   ·   %s   ·   %d/2" % [run.key_level, Run.AREAS[run.entry], run.depth]
	for button in [actions.get_node("Resume"), actions.get_node("Save"), actions.get_node("Talents"),
			actions.get_node("Armory"), actions.get_node("Retry"), actions.get_node("Haven"), actions.get_node("Menu")]:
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
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
			get_viewport().set_input_as_handled()
			_visit_haven()
			return
		if blessings.visible and event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_1, KEY_2, KEY_3]:
				get_viewport().set_input_as_handled()
				blessings.get_child(event.keycode - KEY_1).pressed.emit()
		return
	if director and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		director.ritual.requested = true
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_Q:
		var home := profile.haven
		if home.drink(knight):
			_sound(CHIME)
			hud.notify(home.BREWS[home.belt][0])
			profile.flush()
		elif knight.used_flask:
			hud.notify("Nächster Trank auf der nächsten Ebene")
		elif home.stock[home.belt] == 0:
			hud.notify("Gürtel leer   ·   Tränke gibt es in Haven")
		else:
			hud.notify("Leben bereits voll")
	elif event is InputEventMouseMotion and Engine.get_process_frames() > first_frame + 1:
		knight.look(event.screen_relative)
	elif event.is_action_pressed("attack"):
		knight.request_attack()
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
	if run.timed:
		run.elapsed += delta
	if hazards.cleared:
		crypt.portal.rotate_object_local(Vector3.BACK, delta * 0.36)
	elif knight.has_fired or kills > 0:
		if director:
			director.tick(delta)
		alert_delay -= delta
		if alert_delay <= 0 and (not director or director.can_alert()):
			_alert_pack()
			alert_delay = 0.40 if crypt.dungeon and knight.has_fired else 0.6
	hud.danger = hazards.danger()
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
			knight.health = mini(knight.max_health, knight.health + potion)
			hud.notify("Heiltrank")
		else:
			knight.barrage(Run.Arsenal.CRATE_SECONDS)
			hud.notify("+%d s Dauerfeuer   ·   Schnellere Regeneration" % Run.Arsenal.CRATE_SECONDS)
		_sound(CHIME)
		supplies.remove_at(i)
		item.queue_free()
	if hazards.cleared and knight.position.distance_to(crypt.exit_point) < 1.65:
		if run.key_level and run.depth == 2:
			_finish_key()
		else:
			_offer_blessings()


# Pull existing enemies through nearby doors in pairs. Direct sight and hits
# still wake enemies independently. Send the last survivors after the player.
func _alert_pack() -> void:
	var enemies := crypt.get_node("Enemies").get_children()
	var pressure := 7 if crypt.dungeon else 5
	var active := 0
	var closest: CharacterBody3D
	var second: CharacterBody3D
	var nearest := INF
	var next := INF
	for enemy in enemies:
		if enemy.health <= 0:
			continue
		if total - kills - (director.reserve if director else 0) <= pressure:
			enemy.active = true
			continue
		if enemy.active:
			active += 1
			if active >= pressure:
				return
			continue
		var distance: float = enemy.position.distance_squared_to(knight.position)
		if distance < nearest:
			second = closest
			next = nearest
			closest = enemy
			nearest = distance
		elif distance < next:
			second = enemy
			next = distance
	var radius_sq := 22.0 * 22.0 if crypt.dungeon and active >= 2 else INF
	if closest and nearest <= radius_sq:
		closest.active = true
	if second and next <= radius_sq and active + 1 < pressure:
		second.active = true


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


func _summon(kind: String, point: Vector3) -> void:
	var minion := GUARD.instantiate()
	minion.position = point
	minion.configure(kind, run, crypt)
	minion.summoned = true
	minion.active = true
	minion.max_health = ceili(minion.max_health * 0.5)
	minion.health = minion.max_health
	minion.recovery = hazards.fields.SUMMON_GRACE
	minion.wounded.connect(_on_wound.bind(minion))
	crypt.get_node("Enemies").add_child(minion)
	hud.total += 1


func reward_ritual(seed_value: int) -> void:
	var home := profile.haven
	home.coins = mini(home.CAP, home.coins + director.ritual.REWARD)
	home.changed.emit()
	var loot := profile.armory.chest(seed_value, 3 if run.depth >= 4 else 2)
	if loot != "":
		knight.refresh_mods()
		hud.show_loot(loot)
	knight.barrage(8)
	hud.spoils_time = 3.5
	hud.notify("Geschafft   ·   +25 Taler   ·   +8 s Dauerfeuer")
	_sound(CHIME)


func _check_gate() -> bool:
	if hazards.cleared or kills != total or hazards.fields.living > 0:
		return false
	if director:
		if director.ritual.running or not director.ritual.guests.is_empty():
			return false
		director.ritual.close()
	hazards.stop()
	crypt.open_gate()
	_sound(CHIME)
	hud.notify("Das Portal ist offen")
	return true


func _on_wound(point: Vector3, direction: Vector3, lethal: bool, melee: bool,
		critical: bool, blast: bool, enemy: CharacterBody3D) -> void:
	var remains := crypt.get_node("Remains")
	if enemy.impact == enemy.Impact.BREAK:
		remains.shatter_shield(point, direction)
		_impact_sound(SHATTER)
	elif enemy.impact == enemy.Impact.SHIELD:
		remains.impact(point, -direction)
		_impact_sound(DEFLECT)
	else:
		remains.splatter(point, direction, lethal)
		_impact_sound(CRUNCH if lethal else HIT)
	if enemy.elite:
		hud.show_elite(enemy)
	if lethal:
		# The HUD counts every combatant. Optional events pay out once and
		# summons never contribute to the persistent kill count.
		hud.kills += 1
		knight.record_kill()
		if enemy.guest:
			director.ritual.guests.erase(enemy)
			_check_gate()
			return
		if enemy.summoned:
			hazards.fields.living -= 1
			_check_gate()
			return
		hazards.fields.remember(enemy)
		if run.key_level:
			if enemy.elite:
				hud.elite_count -= 1
			for other in crypt.get_node("Enemies").get_children():
				if other.elite:
					other.elite.feed(point)
		kills += 1
		if director:
			director.record_kill()
		profile.haven.record(enemy.kind, kills)
		hud.spoils_time = 2.2
		var before: int = profile.character.xp
		knight.effects.defeated(enemy, kills, critical, blast)
		var loot_seed := hash([run.world_seed, run.route, run.depth]) if run.key_level else run.world_seed
		var drop := profile.armory.loot(loot_seed, maxi(run.depth, run.key_level), kills, enemy.is_boss())
		if drop != "":
			knight.refresh_mods()
			hud.show_loot(drop)
			if profile.armory.grades[drop] >= 2:
				_sound(CHIME)
		if profile.character.xp > before:
			hud.show_xp(profile.character.xp - before)
		if melee:
			knight.health = mini(knight.max_health, knight.health + run.rank("leech") * 3)
		if _check_gate():
			return
		if run.has_effect(Run.Curse.ECHO) and kills % 3 == 0:
			hazards.mark_floor(point)
		if run.has_effect(Run.Curse.SHARDS):
			hazards.burst(Vector3(point.x, 0.8, point.z), Vector3.FORWARD, 6, TAU / 6, 3.4)


func _impact_sound(clip: AudioStream) -> void:
	# A single explosion or lance can hit a whole crowd on the same tick.
	var frame := Engine.get_physics_frames()
	if frame - last_impact.get(clip, -3) >= 3:
		last_impact[clip] = frame
		_sound(clip)


func _sound(clip: AudioStream) -> void:
	var voice := AudioStreamPlayer.new()
	if clip == knight.RATTLE and knight.weapon == Arsenal.Weapon.SHOTGUN:
		clip = BREECH
	voice.stream = clip
	voice.volume_db = -9 if clip == HIT or clip == DEFLECT else -6
	if clip in Arsenal.SOUNDS or clip in [CRUNCH, HIT, DEFLECT]:
		# Pitch variation without advancing any simulation's random stream.
		sound_index = (sound_index + 5) % 13
		voice.pitch_scale = 0.97 + sound_index * 0.005
	voice.finished.connect(voice.queue_free)
	$View.add_child(voice)
	voice.play()


func refresh_talents() -> void:
	if won:
		var info := result_text
		if profile.message:
			info += "\n" + profile.message
		elif not profile.autosave:
			info += "\nAutospeichern aus   ·   T öffnet die Speicheroption"
		actions.get_node("Details").text = info
	var count := profile.armory.fresh.size()
	actions.get_node("Armory").text = "Arsenal   ·   %d neu   [I]" % count if count else "Arsenal   ·   I"
	actions.get_node("Talents").text = "Talentbaum   ·   Stufe %d   ·   %d Punkt%s frei   [T]" % [
			profile.character.level, profile.character.points(), "" if profile.character.points() == 1 else "e"]


func _show_overlay(title: String, end := false) -> void:
	profile.flush()
	finished = end
	knight.attack_ticks = 0
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$Overlay.show()
	actions.get_node("Title").text = title
	var curse := run.curse(run.depth)
	var info := "Ebene %d   ·   %d / %d Feinde   ·   %d insgesamt" % [run.depth, hud.kills, hud.total, run.slain + kills]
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
	if run.key_level:
		info = "+%d   ·   %s   ·   %d / %d Feinde" % [run.key_level, Run.AREAS[run.entry], hud.kills, hud.total]
		if run.timed:
			info += "   ·   " + Keystones.clock(run.time_ms())
		if end:
			info += "\nDer Schlüssel bleibt erhalten. Du kannst sofort neu starten."
		else:
			for id in run.modifiers:
				info += "\n%s   ·   %s" % [Run.CURSES[id], Run.EFFECTS[id]]
	actions.get_node("Details").text = info
	refresh_talents()
	if not end:
		actions.get_node("Haven").text = "Lauf beenden und nach Haven   ·   H"
	else:
		actions.get_node("Haven").text = "Nach Haven   ·   H"
	actions.get_node("Resume").visible = not end
	actions.get_node("Save").visible = not end and run.key_level == 0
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


func _finish_key() -> void:
	if finished or won or run.depth != 2 or not run.key_level or not hazards.cleared or knight.health <= 0:
		return
	var route := run.route
	var level := run.key_level
	var ms := run.time_ms()
	var old_record: int = profile.keys.records[route][level - 1]
	var old_seal := profile.keys.bonus_rank(route)
	var old_limit := profile.keys.available(route)
	if not profile.keys.complete(route, level, ms):
		return
	won = true
	var before := profile.character.xp
	profile.character.award(50 + level * 10)
	prize = profile.armory.chest(run.world_seed, Keystones.prize_grade(level))
	var parts := PackedStringArray()
	var summary := "%s   ·   +%d   ·   %d Feinde" % [Run.AREAS[run.entry], level, run.slain + kills]
	if run.timed:
		summary += "   ·   " + Keystones.precise(ms)
		if old_record <= 0 or ms < old_record:
			summary += "   ·   Bestzeit"
	parts.append(summary)
	var unlocked := profile.keys.available(route)
	if unlocked > old_limit:
		parts.append("Schlüssel auf +%d verbessert   ·   %d Stufe%s gewonnen" % [
				unlocked, unlocked - old_limit, "" if unlocked - old_limit == 1 else "n"])
	else:
		parts.append("Höchster Schlüssel   ·   +%d" % unlocked)
	if profile.keys.bonus_rank(route) > old_seal:
		parts.append("Siegel verstärkt   ·   " + Keystones.bonus(route, profile.keys.bonus_rank(route)))
	var loot := "Truhe   ·   Alle verfügbaren Baupläne gesammelt"
	if prize:
		loot = "%s   ·   %s" % [Armory.MODS[prize][0], Armory.GRADES[profile.armory.grades[prize]]]
	if profile.character.xp > before:
		loot += "   ·   +%d XP" % (profile.character.xp - before)
	parts.append(loot)
	result_text = "\n".join(parts)
	_show_overlay("Schlüsselstein bezwungen", true)
	actions.get_node("Menu").grab_focus()


func _offer_blessings() -> void:
	if not run.key_level:
		profile.haven.clear_floor(run.depth, crypt.layout == Run.Layout.CRYPT)
	var previous: int = profile.character.xp
	profile.character.award(25)
	var gained: int = profile.character.xp - previous
	_show_overlay("Wähle deinen Segen", true)
	var next := run.depth + 1
	var info := "Ebene %d  ·  %s  ·  bis zu 25 Leben zurück" % [next, Run.AREAS[run.layout(next)]]
	if run.key_level:
		info = "%s   ·   %s" % [Run.BOSSES[run.boss_type()], Run.PHASES[run.route]]
		info += "\n" + Run.PHASE_HINTS[run.route]
	if gained:
		info += "  ·  +%d XP" % gained
	if run.curse(next):
		info += "\n" + Run.CURSES[run.curse(next)] + "  ·  " + Run.EFFECTS[run.curse(next)]
	actions.get_node("Details").text = info
	if profile.haven.token == 1:
		actions.get_node("Haven").text = "Bronzene Wegmarke nach Haven bringen   ·   H"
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


func _visit_haven() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	haven_requested.emit()


func _leave() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return_requested.emit()
