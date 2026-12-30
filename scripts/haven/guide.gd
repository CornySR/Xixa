extends "res://scripts/ui/selection_panel.gd"

signal leave
signal depart(layout: int)
signal continue_requested
signal keys_requested
signal armory_requested
signal chime

const Stations := preload("res://scripts/haven/stations.gd")
const Place := Stations.Place
const Profile := preload("res://scripts/progression/profile.gd")
const Home := preload("res://scripts/progression/haven_data.gd")
const Armory := preload("res://scripts/progression/armory.gd")
const Enemy := preload("res://scripts/crypt/skeleton.gd")
const Run := preload("res://scripts/crypt/run.gd")
const SHADE := preload("res://assets/crypt/vignette.png")
const CREST := preload("res://assets/ui/crest.png")
const ROWS := 6
const HONORS := [
	["Bronzene Wegmarke", "Kehre vom Portal der Siegelgruft zurück."],
	["Kronenbrecher", "Besiege einen Regenten."],
	["Sohlenschreiber", "Erfasse 14 Feindarten im Bestiarium."],
	["Unter der Stadt", "Schließe Ebene 10 im Endlosabstieg ab."],
	["Drei Siegel", "Bezwinge die drei ursprünglichen Schlüsselsteine."],
	["Meisterjäger", "Erfasse 26 Feindarten im Bestiarium."],
	["Dreifache Krone", "Besiege Blutseraph, Sumpfmutter und Knochenmarschall."],
]

var profile: Profile
var home: Home
var can_continue := false
var nearby := -1
var browsing := false
var place := -1
var page := 0
var selected := 0
var items: Array = []
var tabs: Array[Button] = []
var rows: Array[Button] = []
var forward: Button
var previous: Button
var action: Button
var back: Button
var exit_button: Button
var save: Button
var main: Button
var message := ""
var message_time := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in Stations.NAMES.size():
		var tab := _make("Place%d" % i, Rect2(56 + (i % 2) * 594, 133 + floori(i / 2.0) * 111, 574, 99),
				Stations.NAMES[i], open.bind(i))
		tabs.append(tab)
	for i in ROWS:
		var row := _make("Row%d" % i, Rect2(56, 134 + i * 72, 511, 65), "", _select.bind(i))
		# Crossing the list on the way to the confirm button must not change the order.
		row.mouse_entered.disconnect(row.grab_focus)
		row.focus_entered.connect(_highlight.bind(i))
		rows.append(row)
	previous = _make("Previous", Rect2(56, 569, 163, 46), "Zurückblättern", turn.bind(-1))
	forward = _make("Next", Rect2(404, 569, 163, 46), "Weiterblättern", turn.bind(1))
	action = _make("Action", Rect2(679, 515, 460, 60), "", _apply)
	back = _make("Directory", Rect2(56, 642, 208, 54), "Wegweiser", open)
	main = _make("Main", Rect2(56, 642, 208, 54), "Hauptmenü", leave.emit)
	save = _make("Save", Rect2(281, 642, 318, 54), "", _toggle_save)
	exit_button = _make("Back", Rect2(993, 642, 231, 54), "Zur Halle   ·   Esc", close)


func _make(id: String, area: Rect2, title: String, callback: Callable) -> Button:
	var button := _button(id, area)
	button.accessibility_name = title
	button.pressed.connect(callback)
	button.hide()
	return button


func _crowns() -> int:
	var count := 0
	for kind in Run.Bosses.IDS.slice(3):
		count += int(home.slain.has(kind))
	return count


func awards() -> Array:
	return [home.token == 2, home.slain.has("regent"), home.slain.size() >= 14,
			home.deepest >= 10, profile.keys.highest(0) > 0 and profile.keys.highest(1) > 0 and profile.keys.highest(2) > 0,
			home.slain.size() >= 26, _crowns() == 3]


func notify(value: String) -> void:
	message = value
	message_time = 3.2
	queue_redraw()


func _process(delta: float) -> void:
	if message_time > 0:
		message_time -= delta
		if message_time <= 0:
			message = ""
			queue_redraw()


func close() -> void:
	browsing = false
	message = ""
	for button in get_children():
		button.hide()
	closed.emit()
	queue_redraw()


func open(index := -1) -> void:
	if index == Place.ARMORY:
		armory_requested.emit()
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	browsing = true
	place = index
	message = ""
	page = 0
	selected = 0
	for tab in tabs:
		tab.visible = place < 0
	back.visible = place >= 0
	main.visible = place < 0
	exit_button.show()
	save.show()
	items.clear()
	match place:
		Place.GATE:
			items = [Run.Layout.CRYPT, Run.Layout.GARDEN, Run.Layout.FOUNDRY, Run.Layout.VAULT, -1]
			if can_continue:
				items.append(-2)
			items.append_array(Run.LARGE.slice(3))
		Place.FORGE:
			for group in Armory.OPTIONS:
				items.append_array(group)
		Place.LAB, Place.CHEST: items = range(Home.BREWS.size())
		Place.MARKET: items = range(Home.TRADES.size())
		Place.BOOK:
			for found in [true, false]:
				for kind in Home.BESTIARY:
					if home.slain.has(kind) == found:
						items.append(kind)
		Place.TROPHIES: items = range(HONORS.size())
	_refresh()
	if place < 0:
		tabs[maxi(nearby, 0)].grab_focus()
	else:
		rows[0].grab_focus()


func turn(step: int) -> void:
	var target := page + step
	if target < 0 or target * ROWS >= items.size():
		return
	page = target
	selected = page * ROWS
	message = ""
	_refresh()
	rows[0].grab_focus()


func _highlight(row: int) -> void:
	if row + page * ROWS >= items.size():
		return
	selected = page * ROWS + row
	message = ""
	_refresh()


func _select(row: int) -> void:
	_highlight(row)
	if place == Place.GATE:
		_apply()
	elif action.visible and not action.disabled:
		action.grab_focus()


func _toggle_save() -> void:
	profile.toggle()
	_refresh()


func _refresh() -> void:
	save.accessibility_name = "Autospeichern ausschalten" if profile.autosave else "Autospeichern einschalten"
	previous.visible = items.size() > ROWS
	forward.visible = previous.visible
	previous.disabled = page == 0
	forward.disabled = (page + 1) * ROWS >= items.size()
	for i in rows.size():
		var item := i + page * ROWS
		rows[i].visible = item < items.size()
		if rows[i].visible:
			rows[i].accessibility_name = _entry(item)[0]
	action.visible = not items.is_empty() and place not in [Place.TROPHIES, Place.BOOK]
	if action.visible:
		var details := _entry(selected)
		action.accessibility_name = details[4]
		action.disabled = not details[5]
	queue_redraw()


func _apply() -> void:
	if not browsing or not action.visible or action.disabled:
		return
	var item: Variant = items[selected]
	var ok := false
	var feedback := ""
	match place:
		Place.GATE:
			if item == -1:
				keys_requested.emit()
			elif item == -2:
				continue_requested.emit()
			else:
				depart.emit(item)
			return
		Place.FORGE:
			ok = home.forge(profile.armory, item)
			feedback = Armory.MODS[item][0] + " geschmiedet"
		Place.LAB:
			ok = home.brew(item)
			feedback = Home.BREWS[item][0] + " gebraut"
		Place.MARKET:
			ok = home.trade(item)
			feedback = "Handel abgeschlossen"
		Place.CHEST:
			ok = home.equip(item)
			feedback = Home.BREWS[item][0] + " am Gürtel"
	if ok:
		profile.flush()
		chime.emit()
	_refresh()
	if action.disabled:
		rows[selected % ROWS].grab_focus()
	notify(feedback if ok else "Vorrat prüfen")


# List title, subtitle, two detail lines, action, enabled.
func _entry(index: int) -> Array:
	var item: Variant = items[index]
	match place:
		Place.GATE:
			if item == -1:
				return ["Schlüsselsteine", "Into the Abyss", "Zwei Räume, ein Boss und eine Truhe.",
						"Wähle Dungeon, Stufe und Zeitbonus.", "Schlüssel auswählen", true]
			if item == -2:
				return ["Fortsetzen", "Gesicherter Ebenenstart", "Kehre zum letzten Speicherpunkt zurück.",
						"Dein aktueller Charakter begleitet dich.", "Fortsetzen", true]
			var classic: bool = item == Run.Layout.CRYPT
			return [Run.AREAS[item], "Klassischer Abstieg" if classic else "Großer Dungeon",
					"%d Gegner und ein bronzener Fund." % Run.OPENING.size() if classic
					else "%d Gegner und mehrere Wege zum Portal." % Run.LARGE_COUNT,
					"Dein gespeicherter Ebenenstart bleibt erhalten.", "Abstieg beginnen", true]
		Place.FORGE:
			var rank: int = profile.armory.grades.get(item, -1)
			var cost := Home.forge_cost(rank + 1)
			var grade: String = Armory.GRADES[rank] if rank >= 0 else "Fehlt"
			var next := mini(3, rank + 1)
			var effect: String = Armory.MODS[item][1] % Armory.magnitude(item, next)
			var caption: String = "Schmieden   ·   " + Armory.GRADES[next] if rank < 3 else "Höchster Rang"
			var price := "%d Taler   ·   %d Eisen" % [cost.x, cost.y] if rank < 3 else "Vollständig verbessert"
			return [Armory.MODS[item][0], Armory.SLOTS[Armory.slot_of(item)] + "   ·   " + grade,
					effect, price, caption, rank < 3 and home.coins >= cost.x and home.iron >= cost.y]
		Place.LAB, Place.CHEST:
			var recipe: Array = Home.BREWS[item]
			var count: int = home.stock[item]
			var lab := place == Place.LAB
			var belt: bool = home.belt == item
			var status := "%d / %d im Lager" % [count, Home.LIMIT]
			if belt and count:
				status += "   ·   Gürtel"
			var price := "Zutaten   ·   %d Kräuter" % recipe[2] if lab else "Mit Q einmal pro Ebene trinken."
			var ready: bool = count < Home.LIMIT and home.herbs >= recipe[2] if lab else count > 0 and not belt
			var verb := "Brauen" if lab else ("Am Gürtel" if belt and count else "An den Gürtel legen")
			return [recipe[0], status, recipe[1], price, verb, ready]
		Place.MARKET:
			var deal: Array = Home.TRADES[item]
			var ready: bool = home.coins + deal[2] >= 0 and home.iron + deal[3] >= 0 and home.herbs + deal[4] >= 0
			return [deal[0], deal[1], "„Die alten Straßen kosten heute Zoll.“", deal[1], "Handeln", ready]
		Place.BOOK:
			var count: int = home.slain.get(item, 0)
			var beast: Array = Home.BESTIARY[item]
			return [beast[0] if count else "Unbekannt", "%d besiegt" % count if count else "Noch nicht entdeckt",
					beast[1] if count else "Besiege diesen Feind, um ihn einzutragen.",
					"%d LP   ·   Grundwert" % Enemy.TYPES[item][1] if count else ""]
		Place.TROPHIES:
			var done: bool = awards()[index]
			var detail: String = HONORS[index][1]
			if index == 0 and done:
				detail = "Die Inschrift nennt das Viertel Kupfersteg."
			var stats := ["Bronzene Wegmarke", "%d Regenten" % home.slain.get("regent", 0),
					"%d / 14 Arten" % mini(home.slain.size(), 14), "Tiefste Ebene   ·   %d" % home.deepest,
					"Schlüssel   ·   +%d   /   +%d   /   +%d" % [profile.keys.highest(0), profile.keys.highest(1), profile.keys.highest(2)],
					"%d / 26 Arten" % mini(home.slain.size(), 26), "%d / 3 Bosse" % _crowns()]
			return [HONORS[index][0], "Ausgestellt" if done else "Offen", detail, stats[index]]
	return []


func _draw() -> void:
	if not home:
		return
	draw_texture_rect(SHADE, Rect2(Vector2.ZERO, size), false)
	if not browsing:
		_hud()
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("090b15ee"))
	_label(56, 65, "Xixa Haven" if place < 0 else Stations.NAMES[place], 36, GOLD)
	var funds := "%d Taler     ·     %d Eisen     ·     %d Kräuter" % [home.coins, home.iron, home.herbs]
	_label(582, 60, funds, 19, LIGHT, 642)
	var hint := "Wähle eine Station oder gehe mit Esc zurück in die Halle."
	if place >= 0:
		hint = Stations.HELP[place]
		if place == Place.BOOK:
			hint += "   ·   %d / %d entdeckt" % [home.slain.size(), Home.BESTIARY.size()]
	_label(56, 105, hint, 18, MUTED)
	draw_line(Vector2(56, 121), Vector2(1224, 121), Color(GOLD, 0.34))
	if place < 0:
		for i in tabs.size():
			var btn := tabs[i]
			_card(btn, false, Stations.TINT[i])
			_icon(i, btn.position + Vector2(53, 49), 60)
			_label(int(btn.position.x) + 99, int(btn.position.y) + 41, Stations.NAMES[i], 22, Stations.TINT[i])
			_label(int(btn.position.x) + 99, int(btn.position.y) + 74, Stations.HELP[i], 17, LIGHT)
		var belt := "Leer"
		if home.stock[home.belt]:
			belt = "%s ×%d" % [Home.BREWS[home.belt][0], home.stock[home.belt]]
		_label(56, 609, "Gürtel   ·   %s      /      I   Arsenal      /      T   Talente      /      K   Schlüsselsteine" % belt, 17, MUTED, 1168)
	else:
		_list()
	for button in [previous, forward, main, back, save, exit_button]:
		if button.visible:
			_caption(button, TEAL if button == save else GOLD)
	var note: String = profile.message if profile.message else message
	if not note and not profile.autosave:
		note = "Fortschritt nur für diese Sitzung"
	_label(607, 676, note, 15, Color.SALMON if profile.message else TEAL, 379)


func _hud() -> void:
	draw_rect(Rect2(24, 21, 233, 74), Color("08091bdc"))
	draw_line(Vector2(24, 21), Vector2(257, 21), GOLD, 2)
	_label(24, 55, "Xixa Haven", 25, GOLD, 233)
	_label(24, 81, "Stufe %d   ·   %d Taler" % [profile.character.level, home.coins], 16, LIGHT, 233)
	draw_rect(Rect2(992, 21, 264, 52), Color("08091bdc"))
	_label(992, 54, "Tab   ·   Wegweiser", 19, LIGHT, 264)
	draw_circle(size / 2, 3, GOLD)
	if nearby >= 0 or message:
		draw_rect(Rect2(320, 590, 640, 90), Color("08091be8"))
		if message:
			_label(320, 642, message, 20, GOLD, 640)
		else:
			_label(320, 627, "E   ·   " + Stations.NAMES[nearby], 24, Stations.TINT[nearby], 640)
			_label(320, 658, Stations.HELP[nearby], 17, LIGHT, 640)
	else:
		_label(0, 680, "WASD   Gehen      ·      E   Benutzen      ·      Esc   Menü", 18, LIGHT, 1280)


func _list() -> void:
	var accent: Color = Stations.TINT[place]
	for i in rows.size():
		var row := rows[i]
		var item := page * ROWS + i
		if not row.visible:
			continue
		var text := _entry(item)
		_card(row, item == selected, accent)
		_label(78, int(row.position.y) + 27, text[0], 19, LIGHT)
		_label(78, int(row.position.y) + 52, text[1], 16, accent if item == selected else MUTED)
	if previous.visible:
		_label(219, 599, "%d   /   %d" % [page + 1, ceili(items.size() / float(ROWS))], 18, LIGHT, 185)
	var details := _entry(selected)
	draw_rect(Rect2(594, 134, 630, 481), PANEL)
	var point := Vector2(909, 277)
	draw_texture_rect(GLOW, Rect2(707, 130, 404, 294), false, Color(accent, 0.35))
	for radius in [102, 110]:
		draw_arc(point, radius, 0, TAU, 48, Color(accent, 0.32))
	if place == Place.BOOK and home.slain.has(items[selected]):
		var sheet: Texture2D = Enemy.TYPES[items[selected]][0]
		var rect := Rect2(0, 0, sheet.get_width() / 6.0, sheet.get_height())
		draw_texture_rect_region(sheet, Rect2(point - rect.size, rect.size * 2), rect)
	elif place == Place.TROPHIES:
		var tint := Color.WHITE if awards()[selected] else Color("787286")
		draw_texture_rect(Stations.award(selected), Rect2(834, 202, 150, 150), false, tint)
	elif place == Place.MARKET:
		draw_texture_rect(Stations.trader(), Rect2(846, 192, 125, 170), false)
	elif place == Place.GATE and items[selected] in Run.LARGE:
		var art: Texture2D = preload("res://scripts/crypt/dungeons.gd").ORNAMENTS[items[selected] - Run.Layout.GARDEN]
		draw_texture(art, point - art.get_size() / 2)
	else:
		_icon(place, point, 135)
	_label(594, 425, details[0], 26, accent, 630)
	_label(594, 464, details[2], 18, LIGHT, 630)
	_label(594, 494, details[3], 17, GOLD, 630)
	if action.visible:
		_caption(action, accent)
	else:
		draw_texture(CREST, Vector2(827, 537))
	if place in [Place.LAB, Place.CHEST, Place.MARKET]:
		_label(56, 423, "Material aus dem Dungeon", 21, GOLD)
		_label(56, 461, "Jeder Gegner bringt einen Taler, Bosse zehn.", 17, LIGHT)
		_label(56, 492, "Jeder dritte Gegner einer Ebene gibt Eisen,", 17, LIGHT)
		_label(56, 523, "jeder vierte ein Kraut.", 17, LIGHT)


func _icon(index: int, center: Vector2, width: int) -> void:
	var dimensions := Vector2.ONE * width
	draw_texture_rect(Stations.icon(index), Rect2((center - dimensions * 0.5).round(), dimensions), false)


func _caption(button: Button, color: Color) -> void:
	_card(button, button == action and not button.disabled, color)
	_label(int(button.position.x), int(button.position.y + button.size.y / 2) + 7, button.accessibility_name,
			18, MUTED.darkened(0.42) if button.disabled else color, int(button.size.x))
