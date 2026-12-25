class_name MedalRow
extends Control
## Three pixel medals: finished, every coin, target time.

const ICONS: Array = [
	["X....", "XXX..", "XXXXX", "XXX..", "X....", "X...."],
	[".XXX.", "XX.XX", "X.X.X", "X.X.X", "XX.XX", ".XXX."],
	[".XXX.", "X.X.X", "X.X.X", "X.XXX", "X...X", ".XXX."],
]
const EARNED: Array[Color] = [Color("63c74d"), Color("ffcc33"), Color("4fc3f7")]
const MISSING := Color("4a4a5e")
const PIXEL := 4.0

var _medals: Array[bool] = [false, false, false]


func _ready() -> void:
	custom_minimum_size = Vector2(23, 8) * PIXEL


func show_medals(medals: Array[bool]) -> void:
	_medals = medals
	queue_redraw()


func _draw() -> void:
	var left := (size.x - 21.0 * PIXEL) / 2.0
	for i in ICONS.size():
		_draw_icon(i, left, Color.BLACK, PIXEL)
		_draw_icon(i, left, EARNED[i] if _medals[i] else MISSING, 0.0)


func _draw_icon(index: int, left: float, color: Color, grow: float) -> void:
	var rows: Array = ICONS[index]
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "X":
				var at := Vector2(left + (index * 8 + x) * PIXEL, (y + 1) * PIXEL)
				draw_rect(Rect2(at, Vector2.ONE * PIXEL).grow(grow), color)
