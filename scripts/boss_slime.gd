class_name BossSlime
extends Area2D
## The giant slime. Walks at the knight, winds up, then hops at them. Every
## stomp makes it faster. Its origin is at its base.

signal health_changed(health: int)
signal minion_spawned(slime: Slime)
signal landed
signal defeated(points: int, at: Vector2)

enum State { ASLEEP, WALK, WINDUP, HOP, HURT, DEAD }

const SLIME := preload("res://scenes/slime.tscn")
const MAX_HEALTH := 5
const POINTS := 1000
const WALK_SPEED := 32.0
## Extra speed, as a fraction, for each stomp taken.
const ANGER := 0.18
const WALK_TIME := 1.6
const WINDUP_TIME := 0.7
const HOP_TIME := 0.8
const HOP_HEIGHT := 64.0
const HOP_RANGE := 130.0
const HURT_TIME := 1.1
const STOMP_HEIGHT := 18.0
const HALF_WIDTH := 20.0
## At this health and below, landing brings out small slimes.
const MINION_HEALTH := 2
const MAX_MINIONS := 2

## The boss keeps between these two x positions.
@export var arena_left := 0.0
@export var arena_right := 368.0

var health := MAX_HEALTH

var _state := State.ASLEEP
var _left := 0.0
var _direction := -1.0
var _hop_from := 0.0
var _hop_to := 0.0
var _player: Player
var _minions: Array[Slime] = []

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _ground := position.y


func _ready() -> void:
	_sprite.play("purple")


func wake(player: Player) -> void:
	if _state == State.ASLEEP:
		_player = player
		_enter(State.WINDUP)


func _physics_process(delta: float) -> void:
	if _state == State.ASLEEP or _state == State.DEAD:
		return
	# Walks and hops speed up with anger; being hurt always lasts as long.
	var pace := 1.0 if _state == State.HURT else 1.0 + ANGER * (MAX_HEALTH - health)
	_left -= delta * pace
	match _state:
		State.WALK:
			position.x = _keep_inside(position.x + WALK_SPEED * pace * _direction * delta)
		State.WINDUP:
			var squash := 1.0 - maxf(_left, 0.0) / WINDUP_TIME
			_sprite.scale = Vector2(1.0 + 0.25 * squash, 1.0 - 0.3 * squash) * 3.0
			_sprite.modulate = Color.WHITE.lerp(Color(1.6, 1.3, 0.7), squash)
		State.HOP:
			var progress := clampf(1.0 - _left / HOP_TIME, 0.0, 1.0)
			position.x = lerpf(_hop_from, _hop_to, progress)
			position.y = _ground - HOP_HEIGHT * 4.0 * progress * (1.0 - progress)
		State.HURT:
			position.y = move_toward(position.y, _ground, 200.0 * delta)
			_sprite.modulate.a = 0.4 if fmod(_left, 0.16) < 0.08 else 1.0

	if _left <= 0.0:
		_next()
	for body in get_overlapping_bodies():
		if body is Player:
			_touch(body)


func _next() -> void:
	match _state:
		State.WALK:
			_enter(State.WINDUP)
		State.WINDUP:
			_enter(State.HOP)
		State.HOP:
			landed.emit()
			_spawn_minion()
			_enter(State.WALK)
		State.HURT:
			_enter(State.WINDUP)


func _enter(state: State) -> void:
	_state = state
	_sprite.modulate = Color.WHITE
	_sprite.scale = Vector2.ONE * 3.0
	_direction = signf(_player.global_position.x - global_position.x)
	if _direction == 0.0:
		_direction = 1.0
	_sprite.flip_h = _direction < 0.0
	if state != State.HURT:
		_sprite.play("purple")
	match state:
		State.WALK:
			position.y = _ground
			_left = WALK_TIME
		State.WINDUP:
			position.y = _ground
			_left = WINDUP_TIME
		State.HOP:
			_left = HOP_TIME
			_hop_from = position.x
			var reach := clampf(_player.global_position.x - global_position.x, -HOP_RANGE, HOP_RANGE)
			_hop_to = _keep_inside(position.x + reach)
		State.HURT:
			_left = HURT_TIME
			_sprite.play("purple_hit")


func _keep_inside(x: float) -> float:
	return clampf(x, arena_left + HALF_WIDTH, arena_right - HALF_WIDTH)


func _touch(player: Player) -> void:
	if _state == State.HURT or _state == State.DEAD or not player.can_touch_enemies():
		return
	if player.is_landing_from_above(global_position.y - STOMP_HEIGHT):
		player.bounce()
		_take_stomp()
	else:
		player.take_hit(global_position.x)


func _take_stomp() -> void:
	health -= 1
	health_changed.emit(health)
	if health > 0:
		_enter(State.HURT)
		return
	_state = State.DEAD
	set_deferred("monitoring", false)
	for slime in _minions:
		if is_instance_valid(slime):
			slime.queue_free()
	defeated.emit(POINTS, global_position + Vector2(0, -24))
	_sprite.play("purple_hit")
	var tween := create_tween()
	tween.tween_property(self, "position:y", _ground, 0.15)
	tween.tween_property(self, "scale", Vector2(1.5, 0.15), 0.4)
	tween.tween_property(self, "modulate:a", 0.0, 0.4)
	tween.tween_callback(queue_free)


func _spawn_minion() -> void:
	_minions = _minions.filter(func(slime: Variant) -> bool: return is_instance_valid(slime))
	if health > MINION_HEALTH or _minions.size() >= MAX_MINIONS:
		return
	# Comes out on the far side, so it never appears on top of the knight.
	var away := -signf(_player.global_position.x - global_position.x)
	if away == 0.0:
		away = 1.0
	var slime: Slime = SLIME.instantiate()
	slime.kind = Slime.Kind.GREEN
	slime.direction = 1 if away > 0.0 else -1
	slime.position = Vector2(clampf(position.x + 30.0 * away, arena_left + 12.0, arena_right - 12.0), _ground)
	_minions.append(slime)
	minion_spawned.emit(slime)
