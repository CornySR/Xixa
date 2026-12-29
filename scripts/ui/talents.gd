extends Control

signal closed

const Character := preload("res://scripts/progression/character.gd")
const Profile := preload("res://scripts/progression/profile.gd")
const ICONS := preload("res://assets/ui/talents.png")
const GLOW := preload("res://assets/world/glow.png")
const GOLD := Color("f5ce86")
const IVORY := Color("fff3db")
const MUTED := Color("b5b4c3")
const DARK := Color("0d0e1b")
const COLORS := [Color("ff6870"), Color("fac064"), Color("ff894c"), Color("61e4df")]
const OFFSETS := [Vector2(0, 153), Vector2(-72, 251), Vector2(72, 251),
		Vector2(-72, 349), Vector2(72, 349), Vector2(0, 447)]

var profile: Profile
var character: Character
var nodes := {}
var selected := "thirst"
var save_button: Button
var reset_button: Button
var back: Button
var confirming := false
var allow_reset := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()
	var empty := StyleBoxEmpty.new()
	for branch in Character.TREE.size():
		for i in Character.TREE[branch].size():
			var id: String = Character.TREE[branch][i]
			var center := _position(branch, i)
			var button := _button(id, "", Rect2(center - Vector2(69, 32), Vector2(138, 88)))
			button.accessibility_name = Character.TALENTS[id][0]
			for style in ["normal", "hover", "pressed", "focus"]:
				button.add_theme_stylebox_override(style, empty)
			button.focus_entered.connect(_select.bind(id))
			button.pressed.connect(_learn.bind(id))
			nodes[id] = button
	save_button = _button("Autosave", "", Rect2(48, 620, 386, 58))
	reset_button = _button("Reset", "Neu verteilen", Rect2(445, 620, 390, 58))
	back = _button("Back", "Zurück   ·   Esc", Rect2(846, 620, 386, 58))
	save_button.pressed.connect(_toggle_save)
	reset_button.pressed.connect(_reset)
	reset_button.focus_exited.connect(_cancel_reset)
	back.pressed.connect(closed.emit)


func _button(id: String, title: String, rect: Rect2) -> Button:
	var button := Button.new()
	button.name = id
	button.text = title
	button.position = rect.position
	button.size = rect.size
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 19)
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(queue_redraw)
	button.focus_exited.connect(queue_redraw)
	add_child(button)
	return button


func open(store: Profile, at_menu: bool) -> void:
	profile = store
	character = store.character
	allow_reset = at_menu
	reset_button.disabled = not at_menu or character.chosen.is_empty()
	reset_button.text = "Neu verteilen" if at_menu else "Neu verteilen im Hauptmenü"
	confirming = false
	show()
	nodes[selected].grab_focus()
	_refresh()


func _refresh() -> void:
	save_button.text = "Autospeichern ausschalten" if profile.autosave else "Autospeichern einschalten"
	queue_redraw()


func _toggle_save() -> void:
	profile.toggle()
	_refresh()


func _cancel_reset() -> void:
	if confirming:
		reset_button.text = "Neu verteilen"
		confirming = false


func _reset() -> void:
	if not allow_reset:
		return
	if not confirming:
		confirming = true
		reset_button.text = "Alle Punkte zurückholen?"
		return
	character.reset()
	reset_button.disabled = true
	profile.flush()
	nodes[selected].grab_focus()
	_cancel_reset()
	_refresh()


func _select(id: String) -> void:
	selected = id
	queue_redraw()


func _learn(id: String) -> void:
	_select(id)
	if character.learn(id):
		profile.flush()
		if allow_reset:
			reset_button.disabled = false
	_refresh()


func _position(branch: int, index: int) -> Vector2:
	return Vector2(184 + branch * 304, 0) + OFFSETS[index]


func _label(center: Vector2, value: String, height: int, color: Color) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, height).x
	var point := (center - Vector2(width / 2, 0)).round()
	draw_string(font, point, value, HORIZONTAL_ALIGNMENT_LEFT, -1, height, color)


func _draw() -> void:
	if not character:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("080914f8"))
	_label(Vector2(640, 50), "Talentbaum", 35, IVORY)
	var current := character.level
	_label(Vector2(186, 35), "Stufe %d" % current, 22, GOLD)
	var text := "Höchststufe erreicht" if current == Character.MAX_LEVEL else "%d / %d XP" % [
			character.xp, Character.threshold(current + 1)]
	_label(Vector2(186, 59), text, 16, MUTED)
	var available := character.points()
	_label(Vector2(1096, 43), "%d Talentpunkt%s frei" % [available, "" if available == 1 else "e"], 21, GOLD)
	for branch in Character.TREE.size():
		_draw_branch(branch)
	var data: Array = Character.TALENTS[selected]
	var hint := "Freigeschaltet"
	if not character.has(selected):
		if not character.unlocked(selected):
			var names := PackedStringArray()
			for parent in character.parents(selected):
				names.append(Character.TALENTS[parent][0])
			hint = "Benötigt " + " oder ".join(names)
		elif available > 0:
			hint = "Klick oder Enter   ·   1 Punkt"
		else:
			hint = "Nächste Stufe für einen Punkt" if current < Character.MAX_LEVEL else "Keine Punkte frei"
	_label(Vector2(640, 554), "%s   ·   %s" % [data[0], hint], 20, GOLD)
	_label(Vector2(640, 589), data[1], 19, IVORY)
	draw_line(Vector2(64, 607), Vector2(1216, 607), Color("5b4938"))
	var note := "XP und Talente bleiben bis zum Beenden erhalten. Für spätere Sitzungen Autospeichern einschalten."
	if profile.autosave:
		note = "XP und Talente werden lokal gesichert. Der Ebenenstart bleibt ein eigener manueller Speicherpunkt."
	if profile.message != "":
		note = profile.message
	_label(Vector2(640, 703), note, 16, MUTED if profile.message == "" else COLORS[0])


func _draw_branch(branch: int) -> void:
	var color: Color = COLORS[branch]
	var x := _position(branch, 0).x
	var panel := Rect2(x - 145, 78, 290, 441)
	draw_rect(panel, DARK)
	draw_texture_rect(GLOW, Rect2(x - 141, 80, 282, 300), false, Color(color, 0.13))
	draw_rect(panel, Color(color, 0.28), false, 1)
	draw_line(Vector2(x - 144, 78), Vector2(x + 144, 78), color, 2)
	_label(Vector2(x, 109), Character.BRANCHES[branch], 23, color)
	var ids: Array = Character.TREE[branch]
	for i in ids.size():
		var point := _position(branch, i)
		for parent in Character.PARENTS[i]:
			var source := _position(branch, parent) + Vector2(0, 56)
			var line_color := color if character.has(ids[parent]) else Color("4a4652")
			draw_polyline(PackedVector2Array([source, source + Vector2(0, 5),
					point - Vector2(0, 32), point - Vector2(0, 25)]), line_color, 2)
	for i in ids.size():
		_draw_node(ids[i], branch, i)


func _draw_node(id: String, branch: int, index: int) -> void:
	var point := _position(branch, index)
	var accent: Color = COLORS[branch]
	var active := character.has(id)
	var unlocked := character.unlocked(id)
	var focused: bool = nodes[id].has_focus()
	var rect := Rect2(point - Vector2(24, 24), Vector2(48, 48))
	if focused:
		draw_rect(rect.grow(5), GOLD, false, 2)
	if active:
		draw_texture_rect(GLOW, rect.grow(22), false, Color(accent, 0.5))
	var edge := accent if unlocked else Color("514858")
	draw_rect(rect, DARK.lerp(accent, 0.3 if active else 0.04))
	draw_rect(rect, edge, false, 2 if active else 1)
	var icon := Rect2(index * 32, branch * 32, 32, 32)
	draw_texture_rect_region(ICONS, rect.grow(-2), icon, Color.WHITE if unlocked else Color("837a91"))
	if active:
		var tick := point + Vector2(20, 20)
		draw_circle(tick, 9, accent)
		draw_polyline(PackedVector2Array([tick - Vector2(5, 0), tick + Vector2(-1, 4), tick + Vector2(5, -4)]), DARK, 2)
	elif unlocked and character.points() > 0:
		_label(point + Vector2(36, 7), "+", 22, GOLD)
	var tint := IVORY if focused else (accent if active else MUTED)
	_label(point + Vector2(0, 49), Character.TALENTS[id][0], 16, tint)
