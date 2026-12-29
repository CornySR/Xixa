extends Control

signal closed

const GLOW := preload("res://assets/world/glow.png")
const GOLD := Color("f6c477")
const LIGHT := Color("fff3dc")
const MUTED := Color("aaaabe")
const TEAL := Color("69e2d3")
const PANEL := Color("121420")


func _button(id: String, area: Rect2) -> Button:
	var button := Button.new()
	button.name = id
	button.position = area.position
	button.size = area.size
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var empty := StyleBoxEmpty.new()
	for state in ["normal", "focus", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, empty)
	button.mouse_entered.connect(button.grab_focus)
	button.focus_entered.connect(queue_redraw)
	button.focus_exited.connect(queue_redraw)
	add_child(button)
	return button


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
