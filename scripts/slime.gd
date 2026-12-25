class_name Slime
extends Area2D
## Patrols its ledge, turning at walls and drops. Its origin is at its base.

signal squashed(points: int, at: Vector2)

## Spiked slimes can't be stomped, only rolled past.
enum Kind { GREEN, PURPLE, SPIKED }

const SPEEDS: Dictionary = { Kind.GREEN: 28.0, Kind.PURPLE: 52.0, Kind.SPIKED: 36.0 }
const POINTS: Dictionary = { Kind.GREEN: 100, Kind.PURPLE: 200, Kind.SPIKED: 0 }
## How far above the base the knight's feet must have been to count as a stomp.
const STOMP_HEIGHT := 7.0

@export var kind := Kind.GREEN
@export_enum("Left:-1", "Right:1") var direction := -1

var _squashed := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _wall_ray: RayCast2D = $WallRay
@onready var _ledge_ray: RayCast2D = $LedgeRay


func _ready() -> void:
	_sprite.play("purple" if kind == Kind.PURPLE else "green")
	if kind == Kind.SPIKED:
		_sprite.modulate = Color(1.5, 0.7, 0.5)
	_face(direction)


func _physics_process(delta: float) -> void:
	if _squashed:
		return
	if _wall_ray.is_colliding() or not _ledge_ray.is_colliding():
		_face(-direction)
	position.x += SPEEDS[kind] * direction * delta

	for body in get_overlapping_bodies():
		if body is Player:
			_touch(body)


## Drawn behind the sprite, so only the tips show.
func _draw() -> void:
	if kind == Kind.SPIKED:
		Spikes.draw_row(self, 2, -8.0, 10.0)


func _face(new_direction: int) -> void:
	direction = new_direction
	_sprite.flip_h = direction < 0
	_wall_ray.target_position.x = 9.0 * direction
	_ledge_ray.position.x = 7.0 * direction
	_wall_ray.force_raycast_update()
	_ledge_ray.force_raycast_update()


func _touch(player: Player) -> void:
	if not player.can_touch_enemies():
		return
	if kind != Kind.SPIKED and player.is_landing_from_above(global_position.y - STOMP_HEIGHT):
		player.bounce()
		_squash()
	else:
		player.take_hit(global_position.x)


func _squash() -> void:
	_squashed = true
	set_deferred("monitoring", false)
	squashed.emit(POINTS[kind], global_position)
	_sprite.play("green_hit" if kind == Kind.GREEN else "purple_hit")
	var tween := create_tween()
	tween.tween_property(self, "scale", Vector2(1.4, 0.2), 0.12)
	tween.tween_property(self, "modulate:a", 0.0, 0.2)
	tween.tween_callback(queue_free)
