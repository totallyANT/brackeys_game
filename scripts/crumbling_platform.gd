extends StaticBody2D
## Shakes when stood on, falls away, then comes back.

const SHAKE_TIME := 0.5
const FALL_TIME := 0.4
const RETURN_DELAY := 2.0

var _falling := false

@onready var _sprite: Sprite2D = $Sprite
@onready var _shape: CollisionShape2D = $Shape
@onready var _top: Area2D = $Top
@onready var _home := _sprite.position


func _physics_process(_delta: float) -> void:
	if _falling:
		return
	for body in _top.get_overlapping_bodies():
		if body is Player and body.is_on_floor():
			_crumble()
			return


func _crumble() -> void:
	_falling = true
	var tween := create_tween()
	tween.tween_method(_shake, 0.0, 1.0, SHAKE_TIME)
	tween.tween_callback(_shape.set_deferred.bind("disabled", true))
	tween.tween_property(_sprite, "position:y", _home.y + 60.0, FALL_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(_sprite, "modulate:a", 0.0, FALL_TIME)
	tween.tween_interval(RETURN_DELAY)
	tween.tween_callback(_shape.set_deferred.bind("disabled", false))
	tween.tween_property(_sprite, "position", _home, 0.0)
	tween.tween_property(_sprite, "modulate:a", 1.0, 0.2)
	tween.tween_callback(func() -> void: _falling = false)


func _shake(progress: float) -> void:
	_sprite.position = _home + Vector2(sin(progress * 50.0) * 1.5, 0)
