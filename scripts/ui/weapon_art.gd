extends RefCounted

const Armory := preload("res://scripts/progression/armory.gd")
const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const IVORY := Color("fff7cf")
const INK := Color("231725")

# These pixel inlays follow the weapon's recoil in the HUD and appear in the workbench.
static func paint(canvas: Control, origin: Vector2, gun: int, book: Armory) -> void:
	var id: String = book.equipped[gun][Armory.Slot.UNIQUE]
	if id == "":
		canvas.draw_texture(Arsenal.ART[gun], origin)
		return
	var color: Color = Armory.COLORS[book.grades[id]]
	canvas.draw_texture(Arsenal.ART[gun], origin, Color(1.28, 1.04, 0.81))
	match gun:
		Arsenal.Weapon.SHOTGUN:
			for i in 3:
				_rail(canvas, origin + Vector2(36, 16) + Vector2(22, 23) * i, Vector2(16, 17), color)
				_rail(canvas, origin + Vector2(66, 15) + Vector2(32, 21) * i, Vector2(23, 15), color)
			_gem(canvas, origin + Vector2(203, 149), color)
		Arsenal.Weapon.RIVETER:
			for i in 5:
				_rail(canvas, origin + Vector2(75 + i * 10, 36 + i * 7), Vector2(20, -1), color)
			_rail(canvas, origin + Vector2(156, 95), Vector2(41, -4), color)
			_rail(canvas, origin + Vector2(171, 100), Vector2(40, -4), color)
		Arsenal.Weapon.LANCE:
			for i in 8:
				var p := origin + Vector2(189, 120) + (Vector2.RIGHT.rotated(i * TAU / 8) * 31).round()
				canvas.draw_rect(Rect2(p - Vector2(2, 2), Vector2(5, 5)), color)
			_gem(canvas, origin + Vector2(189, 120), color)
		Arsenal.Weapon.LAUNCHER:
			for i in 3:
				var p := origin + Vector2(83 + 23 * i, 57 + 15 * i)
				_rail(canvas, p, Vector2(24, -4), color)
			_gem(canvas, origin + Vector2(198, 165), color)


static func _rail(canvas: Control, start: Vector2, offset: Vector2, color: Color) -> void:
	canvas.draw_line(start, start + offset, INK, 5)
	canvas.draw_line(start, start + offset, color, 3)
	canvas.draw_line(start, start + offset * 0.55, IVORY, 1)


static func _gem(canvas: Control, center: Vector2, color: Color) -> void:
	for i in range(-4, 5):
		var span := 10 - absi(i) * 2
		canvas.draw_rect(Rect2(center + Vector2(-span, i * 2), Vector2(span * 2, 2)), color)
	canvas.draw_rect(Rect2(center - Vector2(2, 5), Vector2(4, 10)), IVORY)
