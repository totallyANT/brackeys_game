class_name Gate
extends StaticBody2D
## A crate wall that can open and shut. Its origin is at its base.

@export var starts_shut := false

@onready var _shape: CollisionShape2D = $Shape
@onready var _crates: Sprite2D = $Crates


func _ready() -> void:
	_shape.disabled = not starts_shut
	_crates.modulate.a = 1.0 if starts_shut else 0.0


func shut() -> void:
	_shape.set_deferred("disabled", false)
	create_tween().tween_property(_crates, "modulate:a", 1.0, 0.2)


func open() -> void:
	_shape.set_deferred("disabled", true)
	create_tween().tween_property(_crates, "modulate:a", 0.0, 0.4)
