extends "res://scripts/ui/selection_panel.gd"

signal started(run)

const Run := preload("res://scripts/crypt/run.gd")
const Dungeons := preload("res://scripts/crypt/dungeons.gd")
const Profile := preload("res://scripts/progression/profile.gd")
const Keystones := preload("res://scripts/progression/keystones.gd")
const Armory := preload("res://scripts/progression/armory.gd")
const COLORS := [Color("75ecb1"), Color("ff9759"), Color("c29bff"), Color("ff677d"), Color("bee95d"), Color("84ceff")]

var profile: Profile
var route := 0
var level := 1
var timed := false
var world_seed: int
var preview: Run
var routes: Array[Button] = []
var lower: Button
var higher: Button
var timer: Button
var start: Button
var save: Button
var back: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()
	for i in Run.LARGE.size():
		var tab := _button("Route%d" % i, Rect2(40 + i % 3 * 405, 82 + floori(i / 3.0) * 100, 390, 92))
		tab.accessibility_name = Run.AREAS[Run.LARGE[i]]
		tab.pressed.connect(select_route.bind(i))
		routes.append(tab)
	lower = _button("Lower", Rect2(63, 358, 56, 54))
	higher = _button("Higher", Rect2(264, 358, 56, 54))
	lower.accessibility_name = "Stufe senken"
	higher.accessibility_name = "Stufe erhöhen"
	lower.pressed.connect(_step.bind(-1))
	higher.pressed.connect(_step.bind(1))
	timer = _button("Time", Rect2(63, 438, 416, 48))
	timer.pressed.connect(_toggle_time)
	back = _button("Back", Rect2(40, 634, 163, 58))
	back.accessibility_name = "Zurück"
	back.pressed.connect(closed.emit)
	save = _button("Save", Rect2(217, 634, 338, 58))
	save.pressed.connect(_save)
	start = _button("Start", Rect2(878, 634, 362, 58))
	start.pressed.connect(_start)


func open(store: Profile, index: int) -> void:
	profile = store
	world_seed = randi()
	show()
	select_route(index)
	start.grab_focus()


func select_route(index: int) -> void:
	route = index
	level = profile.keys.available(index)
	_refresh()


func _step(step: int) -> void:
	level = clampi(level + step, 1, profile.keys.available(route))
	_refresh()


func _toggle_time() -> void:
	timed = not timed
	_refresh()


func _save() -> void:
	profile.toggle()
	_refresh()


func _refresh() -> void:
	preview = Run.new()
	preview.world_seed = world_seed
	start.disabled = not preview.start_key(route, level, timed, profile.keys)
	start.accessibility_name = "Schlüsselstein +%d starten" % level
	timer.accessibility_name = "Zeitbonus " + ("an" if timed else "aus")
	save.accessibility_name = "Autospeichern ausschalten" if profile.autosave else "Autospeichern einschalten"
	var focused := get_viewport().gui_get_focus_owner()
	lower.disabled = level == 1
	higher.disabled = level == profile.keys.available(route)
	if focused == lower and lower.disabled:
		higher.grab_focus()
	elif focused == higher and higher.disabled:
		lower.grab_focus()
	queue_redraw()


func _start() -> void:
	if visible and not start.disabled:
		started.emit(preview)


func _draw() -> void:
	if not preview:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("090b15"))
	_label(40, 59, "Schlüsselsteine", 36, GOLD)
	_label(358, 56, "INTO THE ABYSS", 16, MUTED)
	_label(745, 55, "Dungeon   /   Segen wählen   /   Boss besiegen", 18, LIGHT)
	for i in Run.LARGE.size():
		_draw_route(i)
	_label(40, 297, "Pro Spalte wirkt der höhere Siegelrang in allen Schlüsselsteinläufen.", 16, MUTED)
	_label(878, 297, "Ränge bei   +1   /   +5   /   +10   /   +15   /   +20", 16, GOLD)
	_draw_level()
	_draw_modifiers()
	_card(back, false, GOLD)
	_label(40, 670, "Zurück", 20, LIGHT, 163)
	_card(save, false, TEAL)
	_label(217, 668, save.accessibility_name, 16, TEAL, 338)
	if profile.message:
		_label(40, 717, profile.message, 15, Color.SALMON)
	else:
		_label(563, 669, "Kein Schlüsselverlust bei Tod", 17, MUTED, 305)
	_card(start, true, GOLD)
	_label(878, 671, start.accessibility_name, 22, GOLD, 362)


func _draw_route(index: int) -> void:
	var tab := routes[index]
	var x := int(tab.position.x)
	var tint: Color = COLORS[index]
	_card(tab, route == index, tint)
	var y := int(tab.position.y)
	draw_texture_rect(GLOW, Rect2(x + 2, y + 2, 88, 88), false, Color(tint, 0.45))
	var crest: Texture2D = Dungeons.ORNAMENTS[index]
	var icon := crest.get_size() * (76.0 / maxf(crest.get_width(), crest.get_height()))
	draw_texture_rect(crest, Rect2(Vector2(x + 48, y + 46) - icon / 2, icon), false)
	_label(x + 96, y + 30, Run.AREAS[Run.LARGE[index]], 22, tint)
	var highest := profile.keys.highest(index)
	var record := "+%d bezwungen" % highest if highest else "Noch offen"
	_label(x + 97, y + 54, record + "   ·   bis +%d" % profile.keys.available(index), 16, LIGHT)
	var rank := profile.keys.seal(index)
	for n in 5:
		draw_rect(Rect2(x + 296 + n * 16, y + 20, 12, 6), tint if n < rank else Color(tint, 0.19))
	_label(x + 97, y + 77, Keystones.bonus(index, maxi(1, rank)), 15, LIGHT if rank else MUTED)


func _draw_level() -> void:
	draw_rect(Rect2(40, 316, 462, 296), PANEL)
	_label(63, 345, "Schlüsselstufe", 17, GOLD)
	_card(lower, false, GOLD)
	_card(higher, false, GOLD)
	_label(63, 394, "−", 28, MUTED.darkened(0.55) if lower.disabled else LIGHT, 56)
	_label(119, 397, "+%d" % level, 34, COLORS[route], 145)
	_label(264, 394, "+", 28, MUTED.darkened(0.55) if higher.disabled else LIGHT, 56)
	var best: int = profile.keys.records[route][level - 1]
	_label(329, 378, "Bestzeit" if best > 0 else "Status", 16, MUTED, 150)
	var record := Keystones.precise(best) if best > 0 else ("Geschafft" if best == 0 else "Offen")
	_label(329, 405, record, 20, LIGHT, 150)
	_card(timer, timed, TEAL)
	_label(63, 469, timer.accessibility_name, 19, TEAL if timed else LIGHT, 416)
	var target: int = Keystones.TARGET_MS[route]
	if timed:
		_label(63, 521, "Bis %s   +3 Stufen   ·   Bis %s   +2 Stufen" % [
				Keystones.precise(floori(target * 0.75)), Keystones.clock(target)], 17, LIGHT)
		_label(63, 554, "Auch nach Ablauf der Zeit zählt der Sieg.", 16, MUTED)
	else:
		_label(63, 521, "Ohne Uhr spielst du in deinem Tempo.", 17, LIGHT)
		_label(63, 554, "Mit Zeitbonus sind bis zu drei Stufen möglich.", 16, MUTED)
	_label(63, 587, "Sieg   ·   Gespielte Stufe +1, maximal +20", 16, GOLD)


func _draw_modifiers() -> void:
	draw_rect(Rect2(518, 316, 722, 296), PANEL)
	_label(542, 349, Run.BOSSES[preview.boss_type()] + "   ·   " + Run.PHASES[route], 22, COLORS[route])
	_label(542, 379, Run.PHASE_HINTS[route], 17, LIGHT)
	draw_line(Vector2(542, 396), Vector2(1214, 396), Color(GOLD, 0.26))
	var y := 428
	for id in preview.modifiers:
		_label(542, y, Run.CURSES[id], 18, GOLD)
		_label(692, y, Run.EFFECTS[id], 17, LIGHT)
		y += 34
	if preview.modifiers.size() < 4:
		_label(542, y + 6, "Weiterer Modifikator ab +%d" % [4, 8, 12][preview.modifiers.size() - 1], 16, MUTED)
	draw_line(Vector2(542, 553), Vector2(1214, 553), Color(GOLD, 0.26))
	var grade := Keystones.prize_grade(level)
	_label(542, 588, "Truhe   ·   Baupläne bis " + Armory.GRADES[grade], 18, Armory.COLORS[grade])
	if profile.character.level < profile.character.MAX_LEVEL:
		_label(1050, 588, "+%d XP" % (50 + level * 10), 18, GOLD, 166)
