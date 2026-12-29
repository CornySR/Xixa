extends Control

const AXE := preload("res://assets/crypt/axe.png")
const SHOTGUN := preload("res://assets/crypt/shotgun.png")
const SKULL := preload("res://assets/crypt/skull.png")
const SHELLS := preload("res://assets/crypt/shells.png")
const FLASH := preload("res://assets/crypt/flash.png")
const SHADE := preload("res://assets/crypt/vignette.png")
const GOLD := Color("f6ce83")
const PAPER := Color("fff3db")
const INK := Color("070916dc")
const RED := Color("e63840")

var knight: CharacterBody3D
var boss: CharacterBody3D
var boss_name := ""
var danger := false
var location := ""
var kills := 0
var total := 0
var message := ""
var message_time := 0.0


func notify(text: String) -> void:
	message = text
	message_time = 1.8


func _process(delta: float) -> void:
	if not get_tree().paused:
		message_time -= delta
		queue_redraw()


func _draw() -> void:
	if not knight:
		return
	draw_texture_rect(SHADE, Rect2(Vector2.ZERO, size), false)
	_weapon()
	if knight.hurt_time > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.9, 0, 0.04, 0.52 * knight.hurt_time))
	var center := size / 2
	for i in 4:
		var arm := Vector2.RIGHT.rotated(i * PI / 2)
		draw_line(center + arm * 5, center + arm * 12, INK, 5)
		draw_line(center + arm * 5, center + arm * 11, PAPER, 2)
		if knight.hit_time > 0:
			arm = arm.rotated(PI / 4)
			draw_line(center + arm * 10, center + arm * 20, RED, 4)

	_panel(Rect2(24, 22, 225, 48))
	draw_texture_rect(SKULL, Rect2(36, 27, 35, 38), false)
	var objective := "Feinde   %d / %d" % [kills, total] if kills < total else "Zum Portal"
	_text(Vector2(84, 55), objective, 21, GOLD)
	_panel(Rect2(924, 22, 332, 48))
	_text(Vector2(924, 54), location, 20, GOLD, 332)
	if is_instance_valid(boss) and boss.health > 0:
		_text(Vector2(0, 49), boss_name, 23, PAPER, size.x)
		draw_rect(Rect2(444, 58, 392, 12), INK)
		draw_rect(Rect2(447, 61, 386.0 * boss.health / boss.max_health, 6), RED)
	_panel(Rect2(24, 626, 238, 70))
	draw_rect(Rect2(42, 649, 28, 10), RED)
	draw_rect(Rect2(51, 640, 10, 28), RED)
	_text(Vector2(87, 664), str(knight.health), 30, PAPER)
	draw_rect(Rect2(42, 677, 200, 6), Color("452533"))
	draw_rect(Rect2(42, 677, 200.0 * knight.health / knight.max_health, 6), RED)

	if knight.weapon == knight.Weapon.SHOTGUN:
		_panel(Rect2(1040, 626, 216, 70))
		draw_texture_rect(SHELLS, Rect2(1055, 640, 36, 42), false)
		_text(Vector2(1102, 670), "%d / %02d" % [knight.loaded, knight.reserve], 28, PAPER)
		if knight.reload_time > 0:
			var progress: float = 1.0 - knight.reload_time / knight.reload_duration
			draw_rect(Rect2(1056, 683, 184 * progress, 4), GOLD)
		elif knight.loaded + knight.reserve == 0:
			_text(Vector2(0, 456), "Keine Munition   ·   Wechsel zur Axt", 20, GOLD, size.x)
	else:
		_panel(Rect2(1054, 637, 202, 59))
		_text(Vector2(1089, 674), "Kriegsaxt", 24, PAPER)
	if message_time > 0:
		_text(Vector2(0, 100), message, 22, GOLD, size.x)
	if danger and knight.position.y < 0.45:
		_text(Vector2(0, 425), "Springen oder ausweichen!", 21, Color("ff9c6c"), size.x)


func _weapon() -> void:
	var bob := Vector2(sin(knight.stride) * 8, sin(knight.stride * 2) * 5)
	bob.y += 230.0 * knight.equip_time / 0.18
	if knight.weapon == knight.Weapon.SHOTGUN:
		var lowered := sin(PI * knight.reload_time / knight.reload_duration)
		var muzzle: Vector2 = Vector2(698, 468) + bob + Vector2(38, -40) * knight.recoil
		muzzle.y += lowered * 198
		if knight.recoil > 0.67:
			draw_texture_rect(FLASH, Rect2(muzzle - Vector2(156, 156), Vector2(312, 312)), false)
		draw_set_transform(muzzle, -knight.recoil * 0.09 + lowered * 0.23, Vector2(2, 2))
		draw_texture(SHOTGUN, Vector2(-54, -10))
	else:
		var t: float = 1.0 - knight.cooldown / knight.SWING_TIME
		var sweep := sin(PI * pow(t, 0.68)) if knight.equip_time == 0 else 0.0
		var hand := Vector2(1055, 698) + bob + Vector2(-269, 20) * sweep
		draw_set_transform(hand, 0.12 - 1.25 * sweep, Vector2(2.45, 2.45))
		draw_texture(AXE, Vector2(-158, -178))
	draw_set_transform(Vector2.ZERO)


func _panel(rect: Rect2) -> void:
	draw_rect(rect, INK)
	draw_line(rect.position, rect.position + Vector2(rect.size.x, 0), Color("ad7941"), 2)


func _text(point: Vector2, text: String, height: int, color: Color, width := -1.0) -> void:
	var font := get_theme_default_font()
	var alignment := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
	draw_string_outline(font, point, text, alignment, width, height, 4, INK)
	draw_string(font, point, text, alignment, width, height, color)
