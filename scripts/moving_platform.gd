extends AnimatableBody2D
## Glides back and forth between its start point and start + travel.

@export var travel := Vector2(80, 0)
## Seconds for a full there-and-back trip.
@export var period := 4.0

var _time := 0.0

@onready var _start := position


func _physics_process(delta: float) -> void:
	_time += delta
	position = _start + travel * (0.5 - 0.5 * cos(TAU * _time / period))
