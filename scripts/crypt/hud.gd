extends Control

const HavenData := preload("res://scripts/progression/haven_data.gd")
const Run := preload("res://scripts/crypt/run.gd")
const Keystones := preload("res://scripts/progression/keystones.gd")
const Elite := preload("res://scripts/crypt/elite.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const Armory := preload("res://scripts/progression/armory.gd")
const Ritual := preload("res://scripts/crypt/ritual.gd")
const GunFeedback := preload("res://scripts/ui/gun_feedback.gd")
const SKULL := preload("res://assets/crypt/skull.png")
const SHADE := preload("res://assets/crypt/vignette.png")
const GOLD := Color("f6ce83")
const PAPER := Color("fff3db")
const INK := Color("070916dc")
const RED := Color("e63840")
const TEAL := Color("60ffe0")

var guns := GunFeedback.new()
var home: HavenData
var spoils_time := 0.0
var trial: Run
var hazards: Node3D
var elite_count := 0
var elite_target: CharacterBody3D
var elite_time := 0.0
var director: Node3D
var arena: Node3D
var knight: CharacterBody3D
var boss: CharacterBody3D
var boss_name := ""
var danger := false
var explosive := false
var location := ""
var kills := 0
var total := 0
var message := ""
var message_time := 0.0
var level_time := 0.0
var xp_time := 0.0
var gained := 0
var loot_time := 0.0
var loot_id := ""


func show_elite(enemy: CharacterBody3D) -> void:
	elite_target = enemy
	elite_time = 2.4


func show_loot(id: String) -> void:
	if loot_time <= 0 or knight.armory.grades[id] >= knight.armory.grades[loot_id]:
		loot_id = id
		loot_time = 3.2


func show_xp(amount: int) -> void:
	gained = gained + amount if xp_time > 0 else amount
	xp_time = 1.15


func notify(text: String) -> void:
	message = text
	message_time = 1.8


func _process(delta: float) -> void:
	if not get_tree().paused:
		guns.tick(delta)
		message_time -= delta
		elite_time -= delta
		level_time -= delta
		xp_time -= delta
		spoils_time -= delta
		loot_time -= delta
		queue_redraw()


func _draw() -> void:
	if not knight:
		return
	draw_texture_rect(SHADE, Rect2(Vector2.ZERO, size), false)
	_weapon()
	if knight.hurt_time > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.9, 0, 0.04, 0.52 * knight.hurt_time))
	var center := size / 2
	var bloom: float = knight.arsenal.heat_penalty() if knight.weapon == Arsenal.Weapon.RIVETER else 0.0
	var gap := 5.0 + roundf(11.0 * bloom)
	for i in 4:
		var arm := Vector2.RIGHT.rotated(i * PI / 2)
		draw_line(center + arm * gap, center + arm * (gap + 7), INK, 5)
		draw_line(center + arm * gap, center + arm * (gap + 6), PAPER.lerp(Color("ff853b"), bloom), 2)
		if knight.hit_time > 0 or knight.kill_time > 0:
			arm = arm.rotated(PI / 4)
			var radius: float = gap + 5.0
			var color := GOLD if knight.critical_time > 0 else RED
			if knight.kill_time > 0:
				radius += 13.0 * (1.0 - knight.kill_time / 0.17)
				draw_line(center + arm * radius, center + arm * (radius + 14), INK, 8)
				draw_line(center + arm * (radius + 7), center + arm * (radius + 14), PAPER, 5)
			draw_line(center + arm * radius, center + arm * (radius + 9), color, 4)

	_panel(Rect2(24, 22, 225, 48))
	draw_texture_rect(SKULL, Rect2(36, 27, 35, 38), false)
	var objective := "Feinde   %d / %d" % [kills, total] if kills < total else "Zum Portal"
	if director and director.ritual.running and kills >= total:
		objective = "Ereignis läuft"
	_text(Vector2(84, 55), objective, 21, GOLD)
	_panel(Rect2(924, 22, 332, 48))
	_text(Vector2(924, 54), location, 20, GOLD, 332)
	if is_instance_valid(boss) and boss.health > 0:
		_text(Vector2(0, 49), boss_name, 23, PAPER, size.x)
		draw_rect(Rect2(444, 58, 392, 12), INK)
		draw_rect(Rect2(447, 61, 386.0 * boss.health / boss.max_health, 6), RED)
		if boss.phase_route >= 0:
			for x in [576, 704]:
				draw_rect(Rect2(x, 58, 2, 12), GOLD)
	if trial:
		_draw_key()
	if not hazards.phases.is_empty():
		var hint: String = Run.PHASE_HINTS[hazards.phases[0].route]
		var width := get_theme_default_font().get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 36
		_panel(Rect2(center.x - width * 0.5, 113, width, 39))
		_text(Vector2(0, 140), hint, 21, GOLD, size.x)
	if knight.critical_time > 0:
		_text(Vector2(0, 320), "Kritisch", 18, GOLD, size.x)
	_progress()
	_panel(Rect2(24, 626, 238, 70))
	draw_rect(Rect2(42, 649, 28, 10), RED)
	draw_rect(Rect2(51, 640, 10, 28), RED)
	_text(Vector2(87, 664), str(knight.health), 30, PAPER)
	draw_rect(Rect2(42, 677, 200, 6), Color("452533"))
	draw_rect(Rect2(42, 677, 200.0 * knight.health / knight.max_health, 6), RED)

	if knight.weapon != knight.Weapon.AXE:
		_panel(Rect2(1040, 626, 216, 70))
		var id: String = knight.armory.equipped[knight.weapon][Armory.Slot.UNIQUE]
		var name_text: String = Armory.MODS[id][0] if id else Arsenal.NAMES[knight.weapon]
		var color: Color = Armory.COLORS[knight.armory.grades[id]] if id else GOLD
		_text(Vector2(1040, 648), "%d · %s" % [knight.weapon + 1, name_text], 16, color, 216)
		_gauge()
	else:
		_panel(Rect2(1054, 637, 202, 59))
		_text(Vector2(1089, 674), "Kriegsaxt", 24, PAPER)
	if knight.streak > 0 or knight.barrage_time > 0:
		_draw_streak()
	_spares()
	if arena:
		_map()
	if home and spoils_time > 0:
		_text(Vector2(872, 129), "%d Taler   ·   %d Eisen   ·   %d Kräuter" % [
				home.coins, home.iron, home.herbs], 16, GOLD, 384)
	if loot_time > 0:
		var rank: int = knight.armory.grades[loot_id]
		_panel(Rect2(952, 534, 304, 70))
		_text(Vector2(952, 561), Armory.MODS[loot_id][0], 19, Armory.COLORS[rank], 304)
		_text(Vector2(952, 587), "%s    ·    I zum Arsenal" % Armory.GRADES[rank], 15, PAPER, 304)
	elif not knight.armory.fresh.is_empty():
		_text(Vector2(1040, 612), "I   ·   Arsenal   +%d" % knight.armory.fresh.size(), 17, GOLD, 216)
	if message_time > 0:
		_text(Vector2(0, 100), message, 22, GOLD, size.x)
	if knight.slowed > 0:
		_text(Vector2(0, 559), "Im Netz · Bewegung verlangsamt", 19, Color("b0ffb3"), size.x)
	if explosive:
		_text(Vector2(0, 425), "Explosion · Abstand halten!", 21, Color("ff9c6c"), size.x)
	elif hazards.impact_time > 0:
		var remaining: float = hazards.impact_time
		var warning := Color("ff6646") if remaining < 0.36 else Color("ffbd57")
		var title := "Einschlag"
		if hazards.poison_impact:
			warning = Color("c7ff60")
			title = "Giftblase"
		var seconds := ("%.1f" % (ceilf(remaining * 10) / 10)).replace(".", ",")
		draw_rect(Rect2(center.x - 117, 397, 234, 40), INK)
		_text(Vector2(0, 422), "%s in %s s" % [title, seconds], 19, warning, size.x)
		var width: float = 226 * remaining / hazards.impact_duration
		draw_rect(Rect2(center.x - width * 0.5, 431, width, 3), warning)
	elif not hazards.cleared and hazards.fields.toxic:
		_text(Vector2(0, 425), "Raus aus dem Gift!", 21, Color("c7ff60"), size.x)
	elif danger and knight.position.y < 0.45:
		_text(Vector2(0, 425), "Springen oder ausweichen!", 21, Color("ff9c6c"), size.x)


func _gauge() -> void:
	var gun: int = knight.weapon
	var guns: Arsenal = knight.arsenal
	var tint := TEAL if knight.barrage_time > 0 else PAPER
	if gun in Arsenal.CHARGED:
		var cap := Arsenal.capacity(gun, knight.armory.builds[gun])
		var amount: float = knight.loaded + guns.recovery[gun]
		var caption := "Glut   %d / %d" % [knight.loaded, cap]
		if gun == Arsenal.Weapon.LANCE:
			caption = "Energie   %d / %d" % [floori(amount * Arsenal.SOUL_COST), cap * Arsenal.SOUL_COST]
		if knight.loaded == 0:
			var left: float = guns.charge_seconds(knight, gun) * (1.0 - guns.recovery[gun])
			caption = ("Lädt   %.1f s" % (ceilf(left * 10) / 10)).replace(".", ",")
		_text(Vector2(1040, 674), caption, 18, tint, 216)
		_segments(Vector2(1056, 681), 184, gun, amount)
		return
	if gun == Arsenal.Weapon.RIVETER:
		_text(Vector2(1052, 675), "%d / ∞" % knight.loaded, 22, tint, 80)
		var hot := GOLD.lerp(Color("ff603d"), guns.heat_penalty())
		_text(Vector2(1132, 674), "Hitze %d %%" % roundi(guns.heat * 100), 15, hot, 115)
		draw_rect(Rect2(1056, 681, 184, 5), Color("47363b"))
		draw_rect(Rect2(1056, 681, 184 * guns.heat, 5), hot)
		draw_rect(Rect2(1056 + 184 * Arsenal.WARM, 679, 2, 9), PAPER)
	else:
		_text(Vector2(1040, 678), "%d / ∞" % knight.loaded, 26, tint, 216)
	if knight.reload_time > 0:
		var progress: float = 1.0 - knight.reload_time / knight.reload_duration
		draw_rect(Rect2(1056, 689, 184 * progress, 3), TEAL)


func _segments(point: Vector2, width: float, gun: int, amount: float) -> void:
	var count := Arsenal.capacity(gun, knight.armory.builds[gun])
	var step := (width + 3.0) / count
	for i in count:
		var start := point + Vector2(i * step, 0)
		draw_rect(Rect2(start, Vector2(step - 3, 6)), Color("443944"))
		var part := clampf(amount - i, 0.0, 1.0)
		draw_rect(Rect2(start, Vector2((step - 3) * part, 6)), Arsenal.TINT[gun])


func _spares() -> void:
	# Only show resources that need time before they are full again.
	var y := 626
	var guns: Arsenal = knight.arsenal
	for gun in [Arsenal.Weapon.RIVETER, Arsenal.Weapon.LANCE, Arsenal.Weapon.LAUNCHER]:
		if gun == knight.weapon:
			continue
		if gun == Arsenal.Weapon.RIVETER:
			if guns.heat <= 0:
				continue
		elif guns.rounds[gun] >= Arsenal.capacity(gun, knight.armory.builds[gun]):
			continue
		draw_rect(Rect2(906, y, 128, 22), INK)
		_text(Vector2(913, y + 16), str(gun + 1), 14, Arsenal.TINT[gun])
		if gun == Arsenal.Weapon.RIVETER:
			draw_rect(Rect2(932, y + 8, 94, 6), Color("443944"))
			draw_rect(Rect2(932, y + 8, 94 * guns.heat, 6), GOLD)
		else:
			_segments(Vector2(932, y + 8), 94, gun, guns.rounds[gun] + guns.recovery[gun])
		y += 24


func _draw_streak() -> void:
	_panel(Rect2(272, 626, 204, 70))
	var live: bool = knight.barrage_time > 0
	var color := TEAL if live else GOLD
	var title := "Serie   ×%d" % knight.streak
	if live:
		title = "Dauerfeuer   %d s" % ceili(knight.barrage_time)
	_text(Vector2(272, 654), title, 19, color, 204)
	var progress: int = knight.streak % knight.STREAK_KILLS
	if knight.streak > 0 and progress == 0:
		progress = knight.STREAK_KILLS
	var step: float = 176.0 / knight.STREAK_KILLS
	for i in knight.STREAK_KILLS:
		draw_rect(Rect2(288 + step * i, 665, step - 4, 7), color if i < progress else Color("493849"))
	draw_rect(Rect2(288, 679, 172 * knight.streak_time / knight.STREAK_WINDOW, 3), PAPER)


func _draw_key() -> void:
	var y := 278 if arena else 80
	var height := 49 + 22 * trial.modifiers.size() + (30 if trial.timed else 0)
	_panel(Rect2(24, y, 184, height))
	if trial.timed:
		var goal: int = Keystones.TARGET_MS[trial.route]
		var ms := trial.time_ms()
		var timer := Keystones.clock(ms) + " / " + Keystones.clock(goal)
		_text(Vector2(24, y + 29), timer, 19, Color("7dfaff") if ms <= goal else GOLD, 184)
		y += 30
	_text(Vector2(40, y + 29), "Eliten übrig   ·   %d" % elite_count, 17, GOLD)
	for id in trial.modifiers:
		y += 22
		_text(Vector2(40, y + 31), Run.CURSES[id], 16, PAPER)
	if elite_time > 0 and is_instance_valid(elite_target) and elite_target.health > 0:
		var kind: int = elite_target.elite.kind
		_text(Vector2(0, 170), Elite.NAMES[kind], 20, Elite.COLORS[kind], size.x)
		_text(Vector2(0, 193), Elite.HINTS[kind], 16, PAPER, size.x)
		draw_rect(Rect2(550, 201, 180, 5), INK)
		draw_rect(Rect2(550, 201, 180.0 * elite_target.health / elite_target.max_health, 5), Elite.COLORS[kind])


func _progress() -> void:
	var character = knight.character
	var level: int = character.level
	var fill := 1.0
	if level < character.MAX_LEVEL:
		var low: int = character.threshold(level)
		fill = float(character.xp - low) / (character.threshold(level + 1) - low)
	_panel(Rect2(24, 573, 238, 47))
	_text(Vector2(41, 600), "Stufe %d" % level, 17, GOLD)
	var hint := "T  ·  Talente"
	if character.points() > 0:
		hint = "T  ·  +%d" % character.points()
	_text(Vector2(147, 600), hint, 16, PAPER)
	draw_rect(Rect2(42, 607, 200, 5), Color("254355"))
	draw_rect(Rect2(42, 607, 200 * fill, 5), Color("56e5d6"))
	if home and (home.stock[home.belt] > 0 or knight.used_flask):
		var active: int = ceili(maxf(knight.stone_time, knight.fire_time))
		var flask := "Q   ·   %s   ×%d" % [home.BREWS[home.belt][0], home.stock[home.belt]]
		if knight.used_flask:
			flask = "%s   ·   %d s" % [home.BREWS[home.belt][0], active] if active else "Q   ·   Verbraucht"
		_text(Vector2(42, 531), flask, 17, Color("9cf3cd"))
	if xp_time > 0:
		_text(Vector2(42, 559), "+%d XP" % gained, 18, Color("7dfaff"))
	if character.has("harvest"):
		var seconds: int = ceili(knight.effects.lifetime)
		var count := "Geist   ·   %d s" % seconds if seconds > 0 else "Seelen   ·   %d / 10" % character.souls
		_text(Vector2(1045, 98), count, 17, Color("7dfaff"), 210)
	if level_time > 0:
		_text(Vector2(0, 137), "Stufe %d   ·   T für den Talentbaum" % level, 22, GOLD, size.x)


func _weapon() -> void:
	var bob := Vector2(sin(knight.stride) * 8, sin(knight.stride * 2) * 5)
	bob.y += 230.0 * knight.equip_time / 0.18
	if knight.weapon != knight.Weapon.AXE:
		guns.draw_gun(self, knight, bob)
	else:
		var t: float = 1.0 - knight.cooldown / knight.SWING_TIME
		var sweep := sin(PI * pow(t, 0.68)) if knight.equip_time == 0 else 0.0
		var hand := Vector2(1055, 698) + bob + Vector2(-269, 20) * sweep
		draw_set_transform(hand, 0.12 - 1.25 * sweep, Vector2(2.45, 2.45))
		draw_texture(Arsenal.ART[0], Vector2(-158, -178))
		draw_set_transform(Vector2.ZERO)
	guns.draw_brass(self)


func _panel(rect: Rect2) -> void:
	draw_rect(rect, INK)
	draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), Color("ad7941"), 2)


func _text(point: Vector2, text: String, height: int, color: Color, width := -1.0) -> void:
	var font := get_theme_default_font()
	var alignment := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string_outline(font, point, text, alignment, width, height, 4, INK)
	draw_string(font, point, text, alignment, width, height, color)


func _map() -> void:
	var dungeon = arena.dungeon
	var origin := Vector2(104, 173)
	_panel(Rect2(24, 80, 160, 186))
	var map_size: Vector2 = dungeon.map_texture.get_size()
	var zoom := minf(150.0 / map_size.x, 170.0 / map_size.y)
	var factor: float = zoom * 10.0 / dungeon.SIZE
	draw_texture_rect(dungeon.map_texture, Rect2(origin - map_size * zoom * 0.5, map_size * zoom), false)
	var gate: Vector3 = arena.exit_point
	draw_arc(origin + Vector2(gate.x, gate.z) * factor, 4, 0, TAU, 12,
			Color("41ffcb") if kills == total else GOLD, 2)
	for enemy in arena.get_node("Enemies").get_children():
		var marker := origin + Vector2(enemy.position.x, enemy.position.z) * factor
		if enemy.guest:
			draw_circle(marker, 4, INK)
			draw_circle(marker, 3, GOLD)
		elif enemy.summoned:
			draw_circle(marker, 2.25, TEAL)
		elif enemy.elite:
			draw_rect(Rect2(marker - Vector2.ONE * 4, Vector2.ONE * 8), GOLD)
			draw_rect(Rect2(marker - Vector2.ONE * 3, Vector2.ONE * 6), INK)
			draw_circle(marker, 2.25, Elite.COLORS[enemy.elite.kind])
		else:
			draw_circle(marker, 2.25, Color("ff715f"))
	if director:
		for ring in director.marks:
			var pin := origin + Vector2(ring.position.x, ring.position.z) * factor
			draw_arc(pin, 5 + director.warning * 2.0, 0, TAU, 12, GOLD, 2)
		if director.warning > 0:
			var seconds := ("%.1f" % director.warning).replace(".", ",")
			_panel(Rect2(24, 268, 160, 30))
			_text(Vector2(24, 290), "Nachschub · %s s" % seconds, 16, GOLD, 160)
			draw_rect(Rect2(24, 296, 160 * director.warning / director.WARNING, 3), GOLD)
		elif director.rest > 0 and director.reserve > 0 and not director.ritual.running:
			_panel(Rect2(24, 268, 160, 30))
			_text(Vector2(24, 290), "Atempause", 16, TEAL, 160)
		_ritual(director.ritual, origin, factor)
	var player := origin + Vector2(knight.position.x, knight.position.z) * factor
	var forward := Vector2(-knight.basis.z.x, -knight.basis.z.z)
	draw_colored_polygon(PackedVector2Array([player + forward * 7, player + forward.rotated(2.4) * 5,
			player + forward.rotated(-2.4) * 5]), Color("61ffe6"))

func _ritual(event: Ritual, origin: Vector2, factor: float) -> void:
	if not event.altar and not event.running:
		return
	if event.altar:
		var pin := origin + Vector2(event.altar.position.x, event.altar.position.z) * factor
		draw_arc(pin, 7.0 + sin(event.age * 4.0), 0, TAU, 4, INK, 5)
		draw_arc(pin, 7.0 + sin(event.age * 4.0), 0, TAU, 4, GOLD, 2)
	var detail := event.progress() if event.running else "Optional   ·   %d m" % ceili(event.distance)
	var tint: Color = Ritual.COLORS[event.kind]
	_panel(Rect2(24, 310, 238, 66))
	draw_rect(Rect2(24, 310, 3, 66), tint)
	draw_texture_rect_region(event.ICONS, Rect2(31, 313, 48, 60), Rect2(event.kind * 64, 0, 64, 80))
	_text(Vector2(82, 337), event.NAMES[event.kind], 17, tint)
	_text(Vector2(82, 361), detail, 15, PAPER)
	if event.near and not event.running:
		_panel(Rect2(425, 463, 430, 67))
		_text(Vector2(0, 490), "[E]   " + event.HINTS[event.kind], 20, PAPER, size.x)
		_text(Vector2(0, 516), "25 Taler   ·   8 s Dauerfeuer   ·   Chance auf einen Bauplan", 14, GOLD, size.x)
