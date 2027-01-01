extends "res://tests/monsters.gd"

const Checkpoint := preload("res://scripts/crypt/checkpoint.gd")
const Ritual := preload("res://scripts/crypt/ritual.gd")
const Kind := Ritual.Kind
var host: Node3D
var ritual: Ritual
var gold: int


func _run() -> void:
	main = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	main.profile.path = ""
	main.checkpoint.path = ""
	root.add_child(main)
	await process_frame
	_plan()
	await _waves()
	await _limits_and_tempo()
	for id in Ritual.NAMES.size():
		await _event(id)
	await _escape()
	await _gate()
	OS.delay_msec(100)
	print("Living Dungeons: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)


func _plan() -> void:
	var checkpoint := Checkpoint.new()
	var old := {"version":4, "legacy_floor":false, "life":85, "seed":20, "depth":2, "slain":48,
			"slot":3, "entry":9, "cache":false, "ranks":{}, "ward":false}
	_check(checkpoint._decode(JSON.stringify(old)).layout(2) == Run.Layout.CATHEDRAL, "Keep version 4 region order")
	old.slain = 49
	_check(not checkpoint._decode(JSON.stringify(old)), "Version 4 retains the old kill limit")
	old.version = 5
	old.slain = 80
	_check(checkpoint._decode(JSON.stringify(old)).slain == 80, "Current format accepts reinforcement kills")
	var run := Run.new()
	_check(run.reserve() == 0, "Opening crypt stays small")
	for index in Run.LARGE.size():
		run.entry = Run.LARGE[index]
		var seen := {}
		for seed_value in 100:
			run.world_seed = seed_value
			var a := Ritual.new()
			var b := Ritual.new()
			a.setup(run, index)
			b.setup(run, index)
			seen[a.kind] = true
			if a.kind != b.kind or a.prize_seed != b.prize_seed:
				_check(false, "Stable event and prize")
		_check(seen.size() == 6, "All events available in " + Run.AREAS[run.entry])
	run.key_level = 1
	_check(run.reserve() == 0, "Competitive routes unchanged")
	run.key_level = 0
	run.depth = 13
	_check(run.reserve() == 64, "Bounded late reserve")


func _floor(id: int) -> void:
	var run := Run.new()
	run.entry = Run.Layout.CATHEDRAL
	var pick := Ritual.new()
	for seed_value in 100:
		run.world_seed = seed_value
		pick.setup(run, 3)
		if pick.kind == id:
			break
	main._start_descent(run)
	_bind_room()
	host = room.director
	ritual = host.ritual
	enemies = host.enemies
	hazards = room.hazards
	for enemy in enemies.get_children():
		enemy.set_physics_process(false)
	await _walk([], 4)
	_check(ritual.kind == id and room.total == 80 and enemies.get_child_count() == 48, "Seeded floor %d" % id)


func _waves() -> void:
	await _floor(Kind.MOON)
	for i in 4:
		enemies.get_child(i).wound(999, Vector3.ZERO)
	await _walk([], 3)
	_check(host.warning > 1.4 and host.marks.size() == 4 and host.reserve == 32, "Advance warning before a pack")
	var point: Vector3 = host.marks[0].position
	var left: float = host.warning
	await _tap(KEY_ESCAPE)
	await _walk([], 12)
	_check(paused and is_equal_approx(left, host.warning), "Pause freezes warning")
	await _tap(KEY_ESCAPE)
	player.position = point
	await _walk([], 100)
	var count := 0
	for enemy in enemies.get_children():
		if enemy.reinforcement:
			count += 1
			_check(player.position.distance_to(enemy.position) >= 5.5 and enemy.recovery > 0, "Recheck distance and grant grace")
	_check(count < 4 and host.reserve + count == 32, "Blocked arrivals remain in reserve")
	player.take_damage(7)
	await _walk([], 3)
	_check(host.rest > 1.4 and not host.can_alert(), "Taking a hit pauses the regular advance")
	await _end()


func _limits_and_tempo() -> void:
	await _floor(Kind.CHEST)
	var group := enemies.get_children()
	for i in 5:
		group[i].wound(999, Vector3.ZERO)
	for i in range(5, 17):
		group[i].active = true
	host.tick(0.01)
	_check(host.marks.is_empty() and host.reserve == 32, "No extra pack at twelve active enemies")
	for i in range(9, 17):
		group[i].active = false
	host.tick(0.36)
	_check(host.marks.size() == 4 and host.beacons.size() == 4, "Visual warning for every planned arrival")
	host.tick(1.61)
	_check(host.delay == 1 and host.reserve == 28 and host.beacons.is_empty(), "Fast streak cuts the next interval")
	for enemy in enemies.get_children():
		if enemy.reinforcement:
			enemy.wound(999, Vector3.ZERO)
	await process_frame
	for enemy in enemies.get_children():
		enemy.active = false
	host.tick(10.0)
	var announced: int = host.marks.size()
	host.tick(1.61)
	_check(announced in range(1, 5) and host.reserve == 28 - announced, "Release only vacant, announced slots")
	_check(host.delay == 2.9, "Quiet period restores normal interval")
	await _end()


func _accept(id: int) -> void:
	await _floor(id)
	host.delay = 6.0
	for i in 6:
		enemies.get_child(i).wound(999, Vector3.ZERO)
	await _walk([], 4)
	_check(ritual.altar and not ritual.running and not ritual.near, "Optional altar after six kills")
	await _tap(KEY_E)
	await _walk([], 2)
	_check(not ritual.running, "Cannot start from across the room")
	gold = main.profile.haven.coins
	var spot: Vector3 = ritual.altar.position
	spot.y = 0.05
	player.position = spot
	await _walk([], 2)
	await _tap(KEY_E)
	await _walk([], 4)
	_check(ritual.running and host.guest_pack and host.warning > 0, "Accept with E and telegraph guests")
	if id == Kind.SECRET:
		_check(player.position.distance_to(spot) > 14.5, "Enter a different wing through the secret portal")
	await _walk([], 100)


func _event(id: int) -> void:
	await _accept(id)
	print(Ritual.NAMES[id], " guests=", ritual.guests.size())
	_check(not ritual.guests.is_empty(), "Guests arrived for " + Ritual.NAMES[id])
	if ritual.guests.is_empty():
		await _end()
		return
	var first := ritual.guests[0]
	match id:
		Kind.CHEST:
			var before := ritual.timer
			await _tap(KEY_ESCAPE)
			await _walk([], 36)
			_check(is_equal_approx(ritual.timer, before), "Pause freezes survival timer")
			await _tap(KEY_ESCAPE)
		Kind.INVASION:
			_check(ritual.guests.size() == 3 and first.kind == "rift", "Three destructible portals")
			await _walk([], 200)
			_check(hazards.fields.living == 3, "Each active portal sends one hound")
		Kind.GOBLIN:
			var start := first.position
			await _walk([], 90)
			_check(first.position.distance_to(start) > 1.0, "Goblin flees along the grid")
		Kind.ARENA:
			await _walk([], 240)
			_check(ritual.wave == 1, "Arena waits for the entire wave")
		Kind.SECRET:
			_check(room.hud.boss == first and first.kind == "lord", "Miniboss health bar")
			first._attack(7.0)
			_check(hazards.bolts.size() == 5, "Aimed fan")
			first._attack(7.0)
			_check(hazards.bounces.count(2) >= 12, "Reflecting ring")
	var removed := 0
	var ticks := 0
	while ritual.running and ticks < 3000:
		for guest in ritual.guests.duplicate():
			guest.wound(1000, Vector3.ZERO)
			removed += 1
		await physics_frame
		ticks += 1
	_check(ritual.won and not ritual.running, "Resolve " + Ritual.NAMES[id])
	if id == Kind.CHEST:
		_check(ticks >= 2580 and ticks < 2610 and removed >= 12, "Survive 45 seconds in actual simulation time")
	if id == Kind.MOON:
		_check(removed == 16, "Four rapid four-member packs")
	if id == Kind.ARENA:
		_check(removed == 11, "Three successive arena waves")
	_check(room.kills == 6 and host.reserve == 32, "Optional kills cannot replace regular foes")
	_check(main.profile.haven.coins == gold + Ritual.REWARD and player.barrage_time > 7.8, "Pay once")
	_check(room.hud.kills == 6 + removed and room.hud.total == 80 + removed + hazards.fields.living,
			"HUD includes guests, reinforcements and summons")
	await _tap(KEY_E)
	await _walk([], 4)
	_check(not ritual.running and main.profile.haven.coins == gold + Ritual.REWARD, "No repeated payout")
	await _end()


func _escape() -> void:
	await _accept(Kind.GOBLIN)
	ritual.timer = 0.02
	await _walk([], 5)
	_check(not ritual.running and not ritual.won and ritual.guests.is_empty(), "Escaped goblin leaves the floor")
	_check(main.profile.haven.coins == gold and room.hud.total == room.total, "Escape gives no credit or unreachable target")
	await _end()

func _gate() -> void:
	await _accept(Kind.GOBLIN)
	# Exercise a last-second acceptance. Clear all regular opposition while
	# leaving the event target intact, then let its timer finish.
	host.reserve = 0
	room.total = Run.LARGE_COUNT
	room.hud.total = room.total + 1
	for enemy in enemies.get_children():
		if not enemy.guest:
			enemy.wound(9999, Vector3.ZERO)
	for enemy in enemies.get_children():
		if enemy.summoned:
			enemy.wound(9999, Vector3.ZERO)
	_check(room.kills == room.total and not hazards.cleared, "Accepted event holds the gate")
	ritual.timer = 0.02
	await _walk([], 6)
	_check(hazards.cleared and room.hud.kills == room.hud.total and not ritual.running,
			"Escape releases gate without an extra kill")
	await _end()
