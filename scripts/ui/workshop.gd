extends Control

signal closed

const Armory := preload("res://scripts/progression/armory.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const WeaponArt := preload("res://scripts/ui/weapon_art.gd")
const Profile := preload("res://scripts/progression/profile.gd")
const GLOW := preload("res://assets/world/glow.png")
const GOLD := Color("f6c477")
const LIGHT := Color("fff3dc")
const MUTED := Color("aaaabe")
const TEAL := Color("69e2d3")
const PANEL := Color("121420")
const ICONS := [
	["       ###  ", "      #++#  ", "     #++##  ", "    #++##   ", "   #++##    ", "  #++##     ", " #++##      ", "#++##       ", " ###        "],
	["  #######   ", "  #+++++#   ", "  #######   ", "  #+#+#+#   ", "  #+#+#+#   ", "  #+#+#+#   ", "  #+#+#+#   ", "  #+++++#   ", " #########  "],
	["  #   #   # ", " #+# #+# #+#", " #+# #+# #+#", " ### ### ###", " #+# #+# #+#", " #+# #+# #+#", " #+# #+# #+#", " #+# #+# #+#", " ### ### ###"],
	["    ####    ", "   #++++#   ", "  #+####+#  ", " #+##++##+# ", " #+#++++#+# ", " #+##++##+# ", "  #+####+#  ", "   #++++#   ", "    ####    "],
	["     ##     ", " #   ##   # ", " #+####+++# ", "  #++##++#  ", "  #++++++#  ", "   #++++#   ", "   ######   ", "            ", "   ######   "],
]

var profile: Profile
var book: Armory
var gun := 1
var slot := 0
var preview := ""
var viewed: Array[String] = []
var options: Array = []
var tabs: Array[Button] = []
var slots: Array[Button] = []
var choices: Array[Button] = []
var save_button: Button
var back: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()
	hidden.connect(_mark_viewed)
	for i in 4:
		var button := _button("Gun%d" % i, Rect2(40 + i * 302, 81, 294, 52))
		button.pressed.connect(select_gun.bind(i + 1))
		tabs.append(button)
	for i in 5:
		var button := _button("Slot%d" % i, Rect2(40, 191 + i * 83, 318, 75))
		button.pressed.connect(select_slot.bind(i))
		slots.append(button)
	for i in 3:
		var button := _button("Choice%d" % i, Rect2(768, 191 + i * 121, 472, 113))
		button.focus_entered.connect(_preview.bind(i))
		button.pressed.connect(_install.bind(i))
		choices.append(button)
	save_button = _button("Save", Rect2(704, 640, 342, 54))
	back = _button("Back", Rect2(1060, 640, 180, 54))
	save_button.pressed.connect(_save)
	back.pressed.connect(closed.emit)
	back.accessibility_name = "Zurück"


func _button(id: String, area: Rect2) -> Button:
	var button := Button.new()
	button.name = id
	button.position = area.position
	button.size = area.size
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "focus", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, empty)
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(queue_redraw)
	button.focus_exited.connect(queue_redraw)
	add_child(button)
	return button


func open(store: Profile, player: CharacterBody3D) -> void:
	profile = store
	book = store.armory
	if player and player.weapon > 0:
		gun = player.weapon
	if not book.fresh.is_empty():
		var id := book.fresh.back() as String
		slot = Armory.slot_of(id)
		if slot == Armory.Slot.UNIQUE:
			gun = Armory.UNIQUE.find(id)
	show()
	select_slot(slot)


func _mark_viewed() -> void:
	for id in viewed:
		book.fresh.erase(id)
	viewed.clear()


func select_gun(which: int) -> void:
	gun = which
	select_slot(slot)
	tabs[gun - 1].grab_focus()


func select_slot(which: int) -> void:
	slot = which
	preview = ""
	options = [Armory.UNIQUE[gun]] if slot == Armory.Slot.UNIQUE else Armory.OPTIONS[slot]
	for id in options:
		if id in book.fresh and id not in viewed:
			viewed.append(id)
	for i in choices.size():
		choices[i].visible = i < options.size()
		if choices[i].visible:
			choices[i].accessibility_name = Armory.MODS[options[i]][0]
			choices[i].focus_neighbor_left = choices[i].get_path_to(slots[slot])
	for i in slots.size():
		slots[i].accessibility_name = Armory.SLOTS[i]
		slots[i].focus_neighbor_right = slots[i].get_path_to(choices[0])
	for i in tabs.size():
		tabs[i].accessibility_name = Arsenal.NAMES[i + 1]
		tabs[i].focus_neighbor_bottom = tabs[i].get_path_to(slots[slot] if i < 2 else choices[0])
	slots[slot].grab_focus()
	queue_redraw()


func _preview(i: int) -> void:
	if i < options.size():
		preview = options[i]
		queue_redraw()


func _install(i: int) -> void:
	var id: String = options[i]
	var current: String = book.equipped[gun][slot]
	if book.install(gun, slot, "" if id == current else id):
		profile.flush()
	queue_redraw()


func _save() -> void:
	profile.toggle()
	queue_redraw()


func _label(x: int, y: int, value: String, height: int, color: Color, width := -1) -> void:
	var align := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string(get_theme_default_font(), Vector2(x, y), value, align, width, height, color)


func _card(button: Button, active: bool, accent: Color) -> void:
	var area := button.get_rect()
	var selected := active or button.has_focus()
	draw_rect(area, PANEL.lerp(accent, 0.095 if selected else 0.0))
	draw_rect(area, accent if button.has_focus() else Color(accent, 0.36 if active else 0.15), false, 1)
	if active:
		draw_rect(Rect2(area.position, Vector2(4, area.size.y)), accent)


func _icon(index: int, origin: Vector2, color: Color) -> void:
	for y in ICONS[index].size():
		var row: String = ICONS[index][y]
		for x in row.length():
			if row[x] != " ":
				var tint := color if row[x] == "#" else color.darkened(0.52)
				draw_rect(Rect2(origin + Vector2(x, y) * 3, Vector2(3, 3)), tint)


func _draw() -> void:
	if not book:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("080914fc"))
	_label(40, 55, "Arsenal", 36, LIGHT)
	_label(210, 51, "%d / %d Baupläne" % [book.grades.size(), Armory.MODS.size()], 18, GOLD)
	_label(747, 50, "2 – 5   Waffe wählen       I   Arsenal schließen", 17, MUTED, 500)
	for i in tabs.size():
		_card(tabs[i], gun == i + 1, GOLD)
		var fresh: bool = Armory.UNIQUE[i + 1] in book.fresh
		var text := "%d   ·   %s" % [i + 2, Arsenal.NAMES[i + 1]]
		_label(40 + i * 302, 115, text, 20, GOLD if gun == i + 1 else LIGHT, 294)
		if fresh:
			_label(310 + i * 302, 112, "+", 20, TEAL)
	_label(40, 172, "Modifikationen", 21, GOLD)
	_label(768, 172, Armory.SLOTS[slot] + "   ·   Baupläne", 21, GOLD)
	for i in slots.size():
		var id: String = book.equipped[gun][i]
		var accent: Color = Armory.COLORS[book.grades[id]] if id else GOLD
		_card(slots[i], i == slot, accent)
		var y := 191 + i * 83
		_icon(i, Vector2(58, y + 24), accent if i == slot or id else MUTED)
		_label(112, y + 29, Armory.SLOTS[i], 17, LIGHT)
		_label(112, y + 55, Armory.MODS[id][0] if id else "Leer", 16, accent if id else MUTED)
		for found in book.fresh:
			if Armory.slot_of(found) == i and (i < 4 or found == Armory.UNIQUE[gun]):
				_label(327, y + 43, "+", 21, TEAL)
				break
	_draw_weapon()
	_draw_choices()
	draw_line(Vector2(40, 625), Vector2(1240, 625), Color("5b4938"))
	_label(40, 660, "Klick oder Enter zum Einsetzen und Entfernen", 18, LIGHT)
	var status := "Nur diese Sitzung. Aktiviere Autospeichern für spätere Abstiege."
	if profile.autosave:
		status = "Autospeichern aktiv. Deine Baupläne bleiben beim Charakter."
	_label(40, 689, profile.message if profile.message else status, 16, MUTED if not profile.message else Color.SALMON)
	for button in [save_button, back]:
		_card(button, false, GOLD)
	save_button.accessibility_name = "Autospeichern ausschalten" if profile.autosave else "Autospeichern einschalten"
	_label(704, 674, save_button.accessibility_name, 18, LIGHT, 342)
	_label(1060, 674, "Zurück   ·   Esc", 18, GOLD, 180)


func _draw_choices() -> void:
	for i in options.size():
		var id: String = options[i]
		var unlocked := book.grades.has(id)
		var active: bool = book.equipped[gun][slot] == id
		var accent: Color = Armory.COLORS[book.grades[id]] if unlocked else MUTED
		_card(choices[i], active, accent)
		var y := 191 + i * 121
		_label(788, y + 29, Armory.MODS[id][0], 20, accent)
		var state := "Ausgerüstet" if active else ("Neu" if id in book.fresh else "Verfügbar")
		_label(1101, y + 29, state if unlocked else "Fehlt", 15, TEAL if unlocked else MUTED, 125)
		_label(788, y + 59, book.describe(id), 16, LIGHT if unlocked else MUTED)
		var tier: String = Armory.GRADES[book.grades[id]] if unlocked else "Vorschau   ·   Grundwert"
		_label(788, y + 91, tier, 16, accent)
		if unlocked:
			_label(1101, y + 91, "Entfernen" if active else "Einsetzen", 16, GOLD, 125)
	if slot == Armory.Slot.UNIQUE:
		var notes := [
			["+35 % Schaden, zwei weitere Schrotkugeln", "und 20 % kürzere Nachladezeit.", "Splitter treffen nahe Feinde für je 38 Schaden."],
			["Eine Niete lässt einen Blitz auf einen zweiten", "Gegner überspringen. Der Blitz verursacht", "32 Schaden und reicht acht Meter weit."],
			["Der Strahl wird mit jedem durchbohrten", "Gegner stärker. Ziehe mehrere Feinde in", "eine Linie und ziele auf den vordersten."],
			["Die zweite Explosion nutzt deine Talente", "für Radius, Sprengkraft und Kettenreaktionen.", "Der Einschlag bleibt auch beim Wechsel aktiv."],
		]
		for i in 3:
			_label(785, 351 + i * 29, notes[gun - 1][i], 17, LIGHT)
		_label(785, 478, "Fundort   ·   Regenten und seltene Gegnerbeute", 17, GOLD)
		_label(785, 509, "Mythisch ab Ebene 6   ·   Uralt ab Ebene 12", 16, MUTED)
	var hint := "Baupläne gelten für alle vier Schusswaffen."
	if slot == Armory.Slot.UNIQUE:
		hint = "Der erste Regent garantiert die legendäre Flinte."
	elif book.grades.is_empty():
		hint = "Erster Fund spätestens beim dritten Gegner."
	_label(768, 586, hint, 17, MUTED, 472)


func _stats(build: Dictionary) -> Array:
	var base: int = [0, 10 * Arsenal.pellets(build), 17, 112, 152][gun]
	return [roundi(base * Arsenal.multiplier(build)), Arsenal.capacity(gun, build),
			Arsenal.interval(gun, build, false), Arsenal.reload_seconds(gun, build, 0, false), build.razor]


func _draw_weapon() -> void:
	var id: String = book.equipped[gun][Armory.Slot.UNIQUE]
	var accent: Color = Armory.COLORS[book.grades[id]] if id else GOLD
	_label(377, 172, Armory.MODS[id][0] if id else Arsenal.NAMES[gun], 21, accent, 371)
	draw_rect(Rect2(378, 191, 370, 224), PANEL)
	draw_texture_rect(GLOW, Rect2(380, 181, 357, 244), false, Color(accent, 0.39))
	for radius in [80, 90]:
		draw_arc(Vector2(558, 303), radius, 0, TAU, 48, Color(accent, 0.28), 1.0)
	WeaponArt.paint(self, Vector2(431, 205), gun, book)
	var build: Dictionary = book.builds[gun]
	var before := _stats(build)
	var after := before
	var compare := book.grades.has(preview) and choices.any(func(c): return c.has_focus())
	if compare:
		var proposed := build.duplicate()
		var old: String = book.equipped[gun][slot]
		if old:
			proposed[old] = 0
		if old != preview:
			proposed[preview] = Armory.magnitude(preview, book.grades[preview])
		after = _stats(proposed)
	_label(379, 445, "Ohne Segen und Talente", 14, MUTED)
	_label(588, 445, "Jetzt", 14, MUTED, 70)
	if compare:
		_label(669, 445, "Danach", 14, GOLD, 77)
	for i in before.size():
		var y := 474 + 30 * i
		var label: String = ["Max. Basisschaden", "Magazin", "Schusspause", "Nachladen", "Kritische Chance"][i]
		var pattern: String = ["%d", "%d", "%.2f s", "%.2f s", "%d %%"][i]
		_label(379, y, label, 17, LIGHT)
		_label(580, y, (pattern % before[i]).replace(".", ","), 17, LIGHT, 86)
		if compare:
			var better: bool = after[i] < before[i] if i in [2, 3] else after[i] > before[i]
			var color := MUTED if after[i] == before[i] else (TEAL if better else Color.SALMON)
			_label(664, y, (pattern % after[i]).replace(".", ","), 17, color, 86)
