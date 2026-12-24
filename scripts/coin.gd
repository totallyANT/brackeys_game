class_name Coin
extends Area2D
## A spinning coin, collected when the knight touches it.

signal collected

var _taken := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body is Player or body.is_dead:
		return
	_taken = true
	set_deferred("monitoring", false)
	collected.emit()
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - 14.0, 0.2).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.chain().tween_callback(queue_free)
