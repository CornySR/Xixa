extends RefCounted

const Arsenal := preload("res://scripts/crypt/arsenal.gd")
const Weapon := Arsenal.Weapon
const Art := preload("res://scripts/ui/weapon_art.gd")
const FLASH := preload("res://assets/crypt/flash.png")
const LIFT := [Vector2.ZERO, Vector2(51, -54), Vector2(11, -16), Vector2(45, -19), Vector2(61, -60)]
const ROLL := [0.0, -0.145, -0.043, -0.04, -0.17]
const MAX_CASINGS := 10

# Ballistic motion in HUD space, independent of the camera and gameplay RNG.
class Casing:
	var shell: bool
	var origin: Vector2
	var impulse: Vector2
	var spin: float
	var age := 0.0

var brass: Array[Casing] = []
var cycle := 0


func eject(shell: bool, count: int) -> void:
	for i in count:
		var piece := Casing.new()
		piece.shell = shell
		piece.origin = Vector2(906 + 34 * i, 570) if shell else Vector2(1010, 565)
		if shell:
			piece.impulse = Vector2(280 + 140 * i, -820 + 95 * i)
			piece.spin = -12.0 if i % 2 else 16.0
		else:
			cycle = (cycle + 1) % 6
			piece.impulse = Vector2(340 + 47 * cycle, -580 - 63 * (cycle % 4))
			piece.spin = 17 + 3 * cycle
		if brass.size() >= MAX_CASINGS:
			brass.pop_front()
		brass.append(piece)


func tick(delta: float) -> void:
	for i in range(brass.size() - 1, -1, -1):
		brass[i].age += delta
		if brass[i].age > 0.68:
			brass.remove_at(i)


func draw_brass(canvas: Control) -> void:
	for piece in brass:
		var t := piece.age
		var point := piece.origin + piece.impulse * t + Vector2.DOWN * (1750.0 * t * t)
		var scale := Vector2.ONE * (2.3 if piece.shell else 1.45)
		canvas.draw_set_transform(point.round(), piece.spin * t - 0.7, scale)
		canvas.draw_rect(Rect2(-10, -5, 20, 10), Color("210e20"))
		canvas.draw_rect(Rect2(-9, -4, 17, 8), Color("9b1727") if piece.shell else Color("ad5620"))
		canvas.draw_rect(Rect2(-9, -3, 17, 3), Color("ff5940") if piece.shell else Color("ffc24a"))
		canvas.draw_rect(Rect2(4, -4, 5, 8), Color("da872f"))
		canvas.draw_rect(Rect2(6, -5, 2, 9), Color("ffdd71"))
		canvas.draw_rect(Rect2(4, -3, 5, 2), Color("fffddb"))
	canvas.draw_set_transform(Vector2.ZERO)


func draw_gun(canvas: Control, knight: CharacterBody3D, bob: Vector2) -> void:
	var gun: int = knight.weapon
	var lowered := sin(PI * knight.reload_time / knight.reload_duration)
	var recoil: float = knight.recoil
	# Snap up, dip past rest, then settle exactly at the original aim point.
	var kick := recoil * cos((1.0 - recoil) * 2.85)
	var muzzle: Vector2 = Vector2(698, 468 + lowered * 198) + bob + LIFT[gun] * kick
	if gun == Weapon.RIVETER:
		muzzle.x += (4 if cycle % 2 else -4) * recoil
	var angle: float = ROLL[gun] * kick + lowered * 0.23
	canvas.draw_set_transform(muzzle.round(), angle)
	if recoil > 0.65:
		var size := lerpf(0.35, 1.0, (recoil - 0.65) / 0.35)
		match gun:
			Weapon.SHOTGUN:
				var x := 37 if knight.right_barrel else -37
				_flash(canvas, Vector2(x, 0), 111 * size, Color("ffefbf"))
			Weapon.RIVETER:
				_flash(canvas, Vector2.ZERO, 73 * size, Arsenal.TINT[gun])
			Weapon.LANCE:
				_flash(canvas, Vector2.ZERO, 84 * size, Arsenal.TINT[gun])
			Weapon.LAUNCHER:
				_flash(canvas, Vector2.ZERO, 143 * size, Arsenal.TINT[gun])
	if gun == Weapon.LANCE and recoil > 0.24:
		var pulse := Color("58fff7")
		pulse.a = recoil
		canvas.draw_arc(Vector2.ZERO, 25 + (1 - recoil) * 95, 0, TAU, 12, pulse, 5)
	canvas.draw_set_transform(muzzle.round(), angle, Vector2(2, 2))
	Art.paint(canvas, Vector2(-54, -10), gun, knight.armory)
	canvas.draw_set_transform(Vector2.ZERO)


func _flash(canvas: Control, point: Vector2, radius: float, color: Color) -> void:
	var extent := Vector2.ONE * roundf(radius)
	canvas.draw_texture_rect(FLASH, Rect2(point - extent, extent * 2), false, color)
