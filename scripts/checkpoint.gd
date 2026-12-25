class_name Checkpoint
extends Area2D
## A flag that turns green once touched. Its origin is at its base.

signal reached(at: Vector2)

var _raised := false
var _flag_height := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _raised or not body is Player or body.is_dead:
		return
	_raised = true
	reached.emit(global_position)
	var tween := create_tween()
	tween.tween_method(_raise, 0.0, 1.0, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _raise(amount: float) -> void:
	_flag_height = amount
	queue_redraw()


func _draw() -> void:
	var y := lerpf(-14.0, -29.0, _flag_height)
	draw_rect(Rect2(-2, -32, 4, 32), Color.BLACK)
	draw_rect(Rect2(-1, -31, 2, 30), Color("b3aaa1"))
	draw_rect(Rect2(1, y - 1, 14, 11), Color.BLACK)
	draw_rect(Rect2(2, y, 12, 9), Color("63c74d") if _raised else Color("7c776f"))
