class_name Spring
extends Area2D
## Throws the knight higher than a jump can. Its origin is at its base.

@export var launch_speed := 480.0

var _stretch := 0.0


func _physics_process(_delta: float) -> void:
	for body in get_overlapping_bodies():
		if body is Player and body.velocity.y >= 0.0 and not body.is_dead and not body.has_won:
			body.spring(launch_speed)
			_bounce()


func _bounce() -> void:
	var tween := create_tween()
	tween.tween_method(_set_stretch, 1.0, 0.0, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _set_stretch(value: float) -> void:
	_stretch = value
	queue_redraw()


func _draw() -> void:
	var top := -7.0 - 7.0 * _stretch
	draw_rect(Rect2(-7, -3, 14, 3), Color.BLACK)
	draw_rect(Rect2(-6, -2, 12, 1), Color("7c776f"))
	for i in 3:
		var y := lerpf(-3.0, top, (i + 0.5) / 3.0)
		draw_rect(Rect2(-4 + i % 2 * 2, y - 1, 6, 1.5), Color("b3aaa1"))
	draw_rect(Rect2(-8, top - 3, 16, 4), Color.BLACK)
	draw_rect(Rect2(-7, top - 2, 14, 2), Color("e43b44"))
