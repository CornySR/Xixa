extends "res://tests/descent.gd"

const Run := preload("res://scripts/crypt/run.gd")
const Enemy := preload("res://scripts/crypt/skeleton.gd")
const Home := preload("res://scripts/progression/haven_data.gd")


# Use the actual dungeon and damage signals with a controlled set of opponents.
class Encounter extends Run:
	var roster: Array

	func lineup() -> Array:
		return roster


var enemies: Node3D
var foe: CharacterBody3D
var hazards: Node3D
var fields: Node3D


func _run() -> void:
	main = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	main.profile.path = ""
	main.checkpoint.path = ""
	root.add_child(main)
	await process_frame
	await _catalog()
	await _raise()
	await _split()
	await _link()
	await _wall()
	await _avoid_wall()
	await _ambush()
	await _leap()
	await _poison()
	await _chain()
	await _bombard()
	await _patterns()
	await _mirrors()
	await _limits()
	OS.delay_msec(100)
	print("Monsters: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _catalog() -> void:
	var seen := {}
	var run := Run.new()
	for seed_value in 40:
		run.world_seed = seed_value
		run.depth = 1
		var valid := true
		for i in Run.LARGE.size():
			run.entry = Run.LARGE[i]
			var pack := run.lineup()
			valid = valid and pack == run.lineup() and pack.size() == Run.LARGE_COUNT
			for kind in Run.SPECIALISTS[i]:
				valid = valid and pack.count(kind) == Run.SPECIALISTS[i].count(kind)
				seen[kind] = true
			run.key_level = 4
			var advanced := run.lineup()
			for kind in Run.MONSTERS:
				valid = valid and advanced.has(kind)
			run.key_level = 0
		_check(valid, "Stable themed encounters, seed %d" % seed_value)
	_check(seen.size() == 18 and Enemy.TYPES.size() == 35, "All new enemies available from the menu")
	for kind in Run.MONSTERS:
		var sheet: Texture2D = Enemy.TYPES[kind][0]
		_check(seen.has(kind) and Home.BESTIARY.has(kind) and sheet.get_size() == Vector2(504, 108),
				"Six-frame sheet and bestiary entry for " + kind)
	main._visit_haven()
	var guide: Control = main.haven.guide
	var relics: Array = main.haven.hall.relics
	_check(relics.size() == 7 and is_zero_approx(relics[0].position.x + relics[-1].position.x)
			and absf(relics[-1].position.x) + 0.31 < 2.5, "All seven trophy bases fit on the centered display")
	var home: Home = main.profile.haven
	for id in Home.BESTIARY:
		if id not in Run.MONSTERS:
			home.record(id, home.slain.size() + 1)
	_check(guide.awards()[2] and not guide.awards()[5], "Legacy collection keeps Sohlenschreiber")
	for kind in Run.MONSTERS:
		home.record(kind, home.slain.size() + 1)
	var restored := Home.new()
	_check(restored.restore(JSON.parse_string(JSON.stringify(home.snapshot()))) and restored.slain == home.slain,
			"Round trip all species")
	guide.open(guide.Place.TROPHIES)
	_check(guide.awards()[2] and guide.awards()[5] and guide._entry(5)[3] == "26 / 26 Arten", "Complete bestiary medal")
	main._leave_haven()
	await process_frame


func _start(roster: Array, distance := 6.0) -> void:
	var run := Encounter.new()
	run.roster = roster
	run.world_seed = 20
	main._start_descent(run)
	_bind_room()
	enemies = room.crypt.get_node("Enemies")
	hazards = room.hazards
	fields = hazards.fields
	foe = enemies.get_child(0)
	for enemy in enemies.get_children():
		enemy.set_physics_process(false)
	foe.position = Vector3(0, 0, player.position.z - distance)
	if enemies.get_child_count() > 1:
		enemies.get_child(1).position = Vector3(2, 0, 6)
	await _walk([], 4)
	foe.set_physics_process(true)


func _attack() -> void:
	var count: int = foe.attacks
	await _walk([], 3)
	_check(foe.windup > 0 and foe.sprite.frame == 4, "Telegraph for " + foe.kind)
	for frame in 90:
		if foe.attacks > count:
			break
		await physics_frame
	_check(foe.attacks == count + 1, "Resolve attack for " + foe.kind)


func _end() -> void:
	room._leave()
	await process_frame


func _rewards() -> Array:
	return [main.profile.haven.snapshot(), player.character.xp, player.armory.snapshot(), room.kills]


func _raise() -> void:
	await _start(["necromancer", "guard", "hound"])
	enemies.get_child(1).wound(999, Vector3.ZERO)
	await _attack()
	_check(fields.living == 1 and fields.corpses.is_empty() and foe.moves.raised, "Consume a corpse once")
	var revived: CharacterBody3D = enemies.get_child(-1)
	_check(revived.summoned and revived.kind == "guard" and revived.health == 36 and revived.recovery > 0,
			"Revived guard has half life and gives time to react")
	var rewards := _rewards()
	revived.wound(999, Vector3.ZERO)
	_check(fields.living == 0 and fields.corpses.is_empty() and _rewards() == rewards, "No resurrection loop or extra loot")
	enemies.get_child(1).wound(999, Vector3.ZERO)
	foe._attack(6)
	_check(hazards.bolts.size() == 3 and fields.living == 0, "One resurrection per caster then ordinary salvo")
	foe.wound(999, Vector3.ZERO)
	await _walk([], 2)
	_check(hazards.cleared and hazards.get_child_count() == 0 and room.hud.kills == 4 and room.kills == 3,
			"Portal clears projectiles, HUD includes revived foe only once")
	await _end()


func _split() -> void:
	await _start(["colossus"], 2.0)
	await _attack()
	_check(player.health == 82, "Heavy melee hit")
	foe.wound(999, Vector3.ZERO)
	await _walk([], 3)
	_check(enemies.get_child_count() == 2 and fields.living == 2 and not hazards.cleared, "Last colossus leaves two minions")
	var rewards := _rewards()
	var first := enemies.get_child(0)
	var second := enemies.get_child(1)
	_check(first.position.distance_to(second.position) >= 0.8 and first.kind == "leech" and second.kind == "leech",
			"Separate leeches")
	first.wound(999, Vector3.ZERO)
	_check(not hazards.cleared and room.hud.kills == 2 and room.hud.total == 3, "Portal waits for final minion")
	player.position = room.crypt.exit_point
	await _walk([], 4)
	_check(not room.blessings.visible and not paused, "Standing at the gate cannot skip the last leech")
	second.wound(999, Vector3.ZERO)
	_check(hazards.cleared and room.crypt.portal.modulate == Color.WHITE and room.hud.kills == room.hud.total,
			"Last minion opens gate")
	_check(_rewards() == rewards and room.kills == 1 and player.streak == 3, "Separate run rewards from kill streak")
	await _walk([], 3)
	_check(room.blessings.visible and paused, "Enter gate after defeating the last leech")
	await _end()


func _link() -> void:
	await _start(["priest", "guard"])
	var guard: CharacterBody3D = enemies.get_child(1)
	await _attack()
	_check(guard.warded_by == foe and is_instance_valid(foe.moves.link), "Blood priest visibly guards an ally")
	guard.wound(20, Vector3.ZERO)
	_check(foe.health == 79 and guard.health == 61, "Share 45 percent without duplicating damage")
	guard.position = Vector3(0, 0, -8)
	await _walk([], 3)
	_check(guard.warded_by == null and foe.moves.link == null, "Distance breaks blood link")
	guard.position = Vector3(2, 0, 6)
	foe._attack(6)
	foe.wound(78, Vector3.ZERO)
	guard.wound(20, Vector3.ZERO)
	_check(guard.warded_by == null and room.kills == 1 and guard.health == 42, "Last shared hit limited by remaining priest life")
	await _end()


func _wall() -> void:
	await _start(["mason"])
	_check(not fields.raise_wall(player.position, Vector3.FORWARD), "Cannot trap player inside a wall")
	await _attack()
	foe.set_physics_process(false)
	await _walk([], 3)
	_check(fields.walls.size() == 1 and not foe._visible(), "Bone wall blocks sight")
	player._shoot()
	_check(foe.health == foe.max_health, "Wall absorbs player shot")
	await _tap(KEY_ESCAPE)
	var left: float = fields.walls[0].left
	await _walk([], 45)
	_check(fields.walls[0].left == left, "Pause freezes wall")
	await _tap(KEY_ESCAPE)
	await _walk([KEY_W], 57)
	_check(player.position.z > foe.lock.z and player.position.z < foe.lock.z + 0.7, "Wall collides with player")
	await _walk([], 108)
	_check(fields.walls.is_empty() and foe._visible(), "Wall and collision expire together")
	await _end()


func _avoid_wall() -> void:
	await _start(["mason"])
	await _walk([], 30)
	_check(is_instance_valid(foe.moves.wall_hint) and fields.walls.is_empty() and foe._visible(),
			"Rising bones warn before the wall is solid")
	await _walk([KEY_W], 34)
	await _walk([], 5)
	_check(fields.walls.is_empty() and foe.moves.wall_hint == null and hazards.bolts.size() == 5,
			"Crossing the marked position prevents a wall forming on the player")
	await _end()
	await _start(["mason"])
	await _walk([], 30)
	foe.wound(1, Vector3.ZERO, true)
	await _walk([], 4)
	_check(foe.moves.wall_hint == null and fields.get_child_count() == 0, "Interrupt clears preview")
	await _end()


func _ambush() -> void:
	await _start(["shade"])
	await _walk([], 5)
	_check(foe.moves.eyes.visible and not foe.sprite.visible, "Eyes remain visible in stealth")
	foe.wound(1, Vector3.ZERO)
	_check(foe.sprite.visible and not foe.moves.eyes.visible, "Hit reveals the shade")
	await _walk([], 14)
	_check(foe.moves.eyes.visible, "Stealth returns while moving")
	await _walk([], 24)
	_check(foe.windup > 0 and foe.sprite.visible, "Visible before dash")
	await _walk([KEY_D], 40)
	_check(foe.attacks == 1 and player.health == 100, "Sidestep locked dash")
	await _end()


func _leap() -> void:
	await _start(["leech"], 4.3)
	foe.health = 14
	await _attack()
	await _walk([], 12)
	_check(foe.position.y > 0.35 and player.health == 100, "Leech leaves floor before impact")
	await _walk([], 26)
	_check(player.health == 91 and foe.health == 32 and foe.is_on_floor(), "One contact drains actual life and lands")
	await _end()
	await _start(["leech"], 4.3)
	foe.health = 14
	await _attack()
	await _walk([KEY_A], 38)
	_check(player.health == 100 and foe.health == 14, "Dodge denies leech healing")
	await _end()


func _poison() -> void:
	await _start(["plague", "guard"], 1.25)
	await _attack()
	_check(hazards.sticky.count(true) == 3, "Three slowing shots")
	foe.wound(999, Vector3.ZERO)
	await _walk([], 15)
	_check(fields.toxic and hazards.danger() and fields.clouds.size() == 1, "Gas warning before first pulse")
	_check(player.health == 94 and player.hurt_time > 0, "Volley grants the usual hit protection")
	await _walk([], 26)
	_check(player.health == 94, "First pulse respects hit protection")
	await _walk([], 45)
	_check(player.health == 87, "Next pulse burns on the ground")
	await _walk([KEY_D], 35)
	_check(not fields.toxic, "Step out of the cloud")
	var before: int = player.health
	await _walk([], 150)
	_check(player.health == before and fields.clouds.is_empty(), "Cloud expires")
	await _end()


func _chain() -> void:
	await _start(["jailer"])
	await _walk([], 10)
	_check(is_instance_valid(foe.sight) and player.pull == Vector3.ZERO, "Orange line warns before pull")
	await _walk([KEY_D], 25)
	await _walk([], 45)
	_check(foe.attacks == 1 and player.health == 100 and not is_instance_valid(foe.sight), "Sidestep evades pull")
	await _end()
	await _start(["jailer"])
	var start := player.position
	await _attack()
	_check(player.pull.z < 0 and player.health == 93 and is_instance_valid(foe.moves.chain),
			"Grapple towards the caster")
	await _walk([], 32)
	_check(player.pull == Vector3.ZERO and foe.moves.chain == null
			and start.z - player.position.z > 2.0 and start.z - player.position.z < 2.6,
			"Pull releases after a bounded displacement")
	await _end()


func _bombard() -> void:
	await _start(["mortar"])
	await _attack()
	_check(hazards.circles.size() == 3 and hazards.danger() and player.health == 100, "Three markers before shells")
	await _walk([], 35)
	_check(hazards.circles[0].shell.position.y < 3 and player.health == 100
			and hazards.impact_time > 0 and hazards.impact_time < 0.3, "Shell descends during countdown")
	await _walk([], 20)
	_check(hazards.circles.size() == 2 and player.health == 82 and hazards.impact_time == 0, "Center lands first")
	await _walk([], 20)
	_check(hazards.circles.is_empty() and player.health == 82, "Staggered side strikes")
	await _end()
	await _start(["mortar"])
	await _attack()
	await _walk([KEY_W], 35)
	_check(hazards.impact_time == 0 and hazards.circles.size() == 3, "Leaving the target area clears countdown")
	await _walk([], 42)
	_check(player.health == 100 and not hazards.danger(), "Leave the marked lane")
	await _end()


func _patterns() -> void:
	await _start(["gunner"])
	await _attack()
	_check(hazards.bolts.size() == 14, "First ring")
	var direction: Vector3 = hazards.velocities[0]
	await _walk([], 30)
	_check(hazards.bolts.size() == 28 and is_equal_approx(direction.angle_to(hazards.velocities[14]), PI / 14),
			"Delayed ring bisects the first")
	await _end()
	await _start(["spinner"])
	await _attack()
	_check(hazards.bolts.size() == 4, "Four spiral arms")
	await _walk([], 46)
	_check(hazards.bolts.size() == 24 and foe.moves.salvo == 0, "Six waves")
	var turn: float = hazards.velocities[0].signed_angle_to(hazards.velocities[4], Vector3.UP)
	_check(is_equal_approx(turn, 0.25), "Quarter radian steps")
	foe._attack(6)
	await _walk([], 10)
	_check(is_equal_approx(hazards.velocities[24].signed_angle_to(hazards.velocities[28], Vector3.UP), -turn),
			"Spin reverses on second attack")
	foe.wound(1, Vector3.ZERO, true)
	_check(foe.moves.salvo == 0, "Axe interrupts remaining waves")
	await _end()


func _mirrors() -> void:
	await _start(["illusionist"])
	await _walk([], 5)
	_check(foe.moves.copies.size() == 2 and enemies.get_child_count() == 1, "Mirrors are not real targets")
	foe.wound(1, Vector3.ZERO)
	_check(foe.moves.copies.is_empty(), "Direct hit dispels copies")
	await _walk([], 66)
	_check(hazards.bolts.size() == 3, "Dispelled mirrors cannot fire")
	await _end()
	await _start(["illusionist"])
	await _attack()
	_check(hazards.bolts.size() == 5, "Living mirrors add crossfire")
	foe.wound(999, Vector3.ZERO)
	await _walk([], 2)
	_check(hazards.cleared and hazards.get_child_count() == 0, "No lingering mirrors")
	await _end()


func _limits() -> void:
	await _start(["guard"])
	foe.set_physics_process(false)
	for i in 6:
		_check(fields.summon("leech", Vector3.ZERO), "Summon %d" % i)
	_check(not fields.summon("leech", Vector3.ZERO) and fields.living == 6, "Six simultaneous minions at most")
	for i in 15:
		fields.poison(Vector3.ZERO)
		hazards.mark_floor(player.position, 1.4, 0.9, true)
	_check(fields.clouds.size() == 6 and hazards.circles.size() == 12, "Bounded gas and bombardment")
	for enemy in enemies.get_children():
		enemy.wound(999, Vector3.ZERO)
	await _walk([], 70)
	_check(hazards.cleared and hazards.get_child_count() == 0 and not hazards.danger() and player.health == 100,
			"Portal disarms pending shells and clouds")
	await _end()
