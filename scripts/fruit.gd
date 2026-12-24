class_name Fruit
extends Area2D
## Restores one heart. Stays put if the knight is already at full health.

signal eaten

var _taken := false


func _physics_process(_delta: float) -> void:
	if _taken:
		return
	for body in get_overlapping_bodies():
		if body is Player and body.heal():
			_taken = true
			eaten.emit()
			var tween := create_tween()
			tween.tween_property(self, "scale", Vector2.ZERO, 0.15)
			tween.tween_callback(queue_free)
			return
