extends Sprite3D

enum Kind { NONE, WARDEN, STORM, DEVOURER }
const NAMES := ["", "Kronenwächter", "Sturmrufer", "Blutfresser"]
const HINTS := ["", "Dämpft den ersten Treffer", "Feuert zusätzliche Salven", "Heilt sich bei nahen Todesfällen"]
const COLORS := [Color.WHITE, Color("ffc264"), Color("d193ff"), Color("ff5360")]
const CROWN := [
	"       +       ",
	"      +#+      ",
	"+      #      +",
	"##    ###    ##",
	" ##  ####+  ## ",
	"  ####+######  ",
	"  ##+###++###  ",
	"   #########   ",
	"               ",
	"   +#######+   ",
]
static var crown_texture: ImageTexture

var kind: int
var guarded := false
var cooldown := 3.8
var owner_body: CharacterBody3D


func setup(body: CharacterBody3D, role: int) -> void:
	owner_body = body
	kind = role
	guarded = kind == Kind.WARDEN
	if not crown_texture:
		var pixels := Image.create(15, 10, false, Image.FORMAT_RGBA8)
		for y in CROWN.size():
			for x in CROWN[y].length():
				var mark: String = CROWN[y][x]
				if mark != " ":
					pixels.set_pixel(x, y, Color.WHITE if mark == "#" else Color(2, 2, 2))
		crown_texture = ImageTexture.create_from_image(pixels)
	texture = crown_texture
	modulate = COLORS[kind]
	billboard = BaseMaterial3D.BILLBOARD_ENABLED
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pixel_size = 0.044
	position.y = body.get_node("Shape").shape.height + 0.25
	body.add_child(self)


func absorb(amount: int) -> int:
	if not guarded:
		return amount
	guarded = false
	modulate = COLORS[kind].darkened(0.35)
	return maxi(1, roundi(amount * 0.3))


func feed(point: Vector3) -> void:
	if kind != Kind.DEVOURER or owner_body.health <= 0 or owner_body.health >= owner_body.max_health:
		return
	var origin := owner_body.position + Vector3.UP
	if origin.distance_squared_to(point) > 36.0:
		return
	var ray := PhysicsRayQueryParameters3D.create(origin, point, 1)
	if get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		owner_body.health = mini(owner_body.max_health, owner_body.health + ceili(owner_body.max_health * 0.2))
		owner_body.healed = 0.36


func tick(delta: float, distance: float) -> void:
	if kind != Kind.STORM:
		return
	cooldown -= delta
	if cooldown < 0.78:
		modulate = Color.WHITE if int(cooldown * 12) % 2 else COLORS[kind]
	if cooldown > 0:
		return
	if distance <= 16 and owner_body._visible():
		var aim := owner_body.position.direction_to(owner_body.target.position)
		aim.y = 0
		owner_body.hazards.burst(owner_body.position + Vector3.UP, aim.normalized(), 5, 0.24, 5.2)
		cooldown = 4.8
		modulate = COLORS[kind]
	else:
		cooldown = 1.0
