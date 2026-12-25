class_name Spikes
extends Area2D
## Costs a heart on contact, even mid-roll. Its origin is at its base.

const SPIKE_WIDTH := 8.0
const HEIGHT := 9.0

## Width in tiles.
@export_range(1, 8) var tiles := 2


func _ready() -> void:
	var box := RectangleShape2D.new()
	box.size = Vector2(tiles * 16.0 - 4.0, 6.0)
	$Shape.shape = box


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Player:
			body.take_hit(global_position.x, true)


func _draw() -> void:
	draw_row(self, tiles * 2, 0.0, HEIGHT)


## Draws a row of spikes centered on x = 0.
static func draw_row(canvas: CanvasItem, count: int, base: float, height: float) -> void:
	for i in count:
		var x := (i - count / 2.0) * SPIKE_WIDTH
		var tip := Vector2(x + SPIKE_WIDTH / 2.0, base - height)
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(x, base), tip, Vector2(x + SPIKE_WIDTH, base)]), Color("1a1a24"))
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(x + 1.5, base), tip + Vector2(0, 2.5), Vector2(x + SPIKE_WIDTH - 1.5, base)]), Color("e8743b"))
