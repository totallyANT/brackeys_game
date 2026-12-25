class_name Player
extends CharacterBody2D
## The knight. Its origin is at its feet.

signal health_changed(hearts: int)
## fell is true when the knight dropped into a pit.
signal died(fell: bool)

const MAX_HEARTS := 3
const SPEED := 130.0
const ACCELERATION := 900.0
const AIR_ACCELERATION := 650.0
const JUMP_VELOCITY := -310.0
const STOMP_BOUNCE := -240.0
const GRAVITY := 900.0
const MAX_FALL_SPEED := 320.0
const COYOTE_TIME := 0.1
const JUMP_BUFFER := 0.12
const ROLL_SPEED := 200.0
const ROLL_TIME := 0.45
const ROLL_COOLDOWN := 0.3
const HURT_LOCK := 0.3
const INVINCIBLE_TIME := 1.0
## Physics frames for which having been above a slime still counts as a stomp.
const STOMP_MEMORY := 5
const DUST_FALL_SPEED := 180.0
const SHAKE_FADE := 20.0
const KNOCKBACK := Vector2(140, -160)

## Falling below this height is fatal.
@export var pit_y := 290.0

var hearts := MAX_HEARTS
var is_dead := false
var has_won := false

var _facing := 1.0
var _coyote := 0.0
var _jump_buffer := 0.0
var _roll_left := 0.0
var _roll_cooldown := 0.0
var _hurt_left := 0.0
var _invincible_left := 0.0
var _recent_heights: Array[float] = []
var _shake := 0.0
## A spring launch always goes to full height, unlike a jump.
var _sprung := false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _camera: Camera2D = $Camera
@onready var _dust: CPUParticles2D = $Dust
@onready var _jump_sound: AudioStreamPlayer = $JumpSound
@onready var _hurt_sound: AudioStreamPlayer = $HurtSound


func _ready() -> void:
	Progress.dress(_sprite, Progress.equipped_knight())


func _process(delta: float) -> void:
	_shake = move_toward(_shake, 0.0, SHAKE_FADE * delta)
	_camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))


func _physics_process(delta: float) -> void:
	_tick_timers(delta)

	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)

	if is_dead or has_won:
		velocity.x = move_toward(velocity.x, 0.0, ACCELERATION * delta)
	elif _hurt_left <= 0.0:
		_handle_controls(delta)

	var fall_speed := velocity.y
	var was_on_floor := is_on_floor()
	move_and_slide()
	if is_on_floor():
		_sprung = false
		if not was_on_floor and fall_speed > DUST_FALL_SPEED:
			_dust.restart()
	_recent_heights.append(global_position.y)
	if _recent_heights.size() > STOMP_MEMORY:
		_recent_heights.pop_front()
	_update_animation()

	if global_position.y > pit_y and not is_dead and not has_won:
		_die(true)


func is_rolling() -> bool:
	return _roll_left > 0.0


## False when slimes should ignore the knight completely.
func can_touch_enemies() -> bool:
	return not (is_dead or has_won or is_rolling())


## True when coming down from above the given height. Contact is reported a
## frame or two late, so this looks at where the knight has just been.
func is_landing_from_above(height: float) -> bool:
	return velocity.y >= 0.0 and _recent_heights.any(func(y: float) -> bool: return y < height)


func bounce() -> void:
	velocity.y = STOMP_BOUNCE


## Rolling dodges slimes, but not hazards that pass through_roll.
func take_hit(from_x: float, through_roll := false) -> void:
	if is_dead or has_won or _invincible_left > 0.0 or (is_rolling() and not through_roll):
		return
	_roll_left = 0.0
	shake(4.0)
	hearts -= 1
	health_changed.emit(hearts)
	var away := signf(global_position.x - from_x)
	if away == 0.0:
		away = -_facing
	velocity = Vector2(KNOCKBACK.x * away, KNOCKBACK.y)
	if hearts <= 0:
		_die(false)
		return
	_hurt_left = HURT_LOCK
	_invincible_left = INVINCIBLE_TIME
	_hurt_sound.play()


## Restores one heart. Returns false when already at full health.
func heal() -> bool:
	if is_dead or hearts >= MAX_HEARTS:
		return false
	hearts += 1
	health_changed.emit(hearts)
	return true


func spring(speed: float) -> void:
	velocity.y = -speed
	_sprung = true
	_roll_left = 0.0
	_coyote = 0.0
	_jump_sound.play()


func shake(strength: float) -> void:
	if Progress.screen_effects:
		_shake = maxf(_shake, strength)


## Back on their feet at a checkpoint, with full hearts.
func respawn(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	hearts = MAX_HEARTS
	health_changed.emit(hearts)
	is_dead = false
	_hurt_left = 0.0
	_jump_buffer = 0.0
	_invincible_left = INVINCIBLE_TIME
	_recent_heights.clear()
	show()
	set_physics_process(true)
	_camera.reset_smoothing()


func win() -> void:
	has_won = true
	_roll_left = 0.0


func _tick_timers(delta: float) -> void:
	_coyote = COYOTE_TIME if is_on_floor() else maxf(_coyote - delta, 0.0)
	_jump_buffer = maxf(_jump_buffer - delta, 0.0)
	_roll_left = maxf(_roll_left - delta, 0.0)
	_roll_cooldown = maxf(_roll_cooldown - delta, 0.0)
	_hurt_left = maxf(_hurt_left - delta, 0.0)
	_invincible_left = maxf(_invincible_left - delta, 0.0)


func _handle_controls(delta: float) -> void:
	var direction := signf(Input.get_axis("move_left", "move_right"))

	if Input.is_action_just_pressed("jump"):
		_jump_buffer = JUMP_BUFFER
	if _jump_buffer > 0.0 and _coyote > 0.0:
		_jump_buffer = 0.0
		_coyote = 0.0
		_roll_left = 0.0
		velocity.y = JUMP_VELOCITY
		_jump_sound.play()
	# Letting go early makes a shorter jump.
	if Input.is_action_just_released("jump") and velocity.y < 0.0 and not _sprung:
		velocity.y *= 0.5

	if is_rolling():
		velocity.x = ROLL_SPEED * _facing
		return
	if direction != 0.0:
		_facing = direction
	if Input.is_action_just_pressed("roll") and is_on_floor() and _roll_cooldown <= 0.0:
		_roll_left = ROLL_TIME
		_roll_cooldown = ROLL_TIME + ROLL_COOLDOWN
		_dust.restart()
		velocity.x = ROLL_SPEED * _facing
		return

	var rate := ACCELERATION if is_on_floor() else AIR_ACCELERATION
	velocity.x = move_toward(velocity.x, direction * SPEED, rate * delta)


func _die(fell: bool) -> void:
	is_dead = true
	_roll_left = 0.0
	_invincible_left = 0.0
	if fell:
		hide()
		set_physics_process(false)
	died.emit(fell)


func _update_animation() -> void:
	_sprite.flip_h = _facing < 0.0
	var flash_off := _invincible_left > 0.0 and fmod(_invincible_left, 0.16) < 0.08
	_sprite.modulate.a = 0.3 if flash_off else 1.0

	if is_dead:
		_sprite.play("death")
	elif _hurt_left > 0.0:
		_sprite.play("hit")
	elif is_rolling():
		_sprite.play("roll")
	elif not is_on_floor():
		_sprite.play("air")
	elif absf(velocity.x) > 10.0:
		_sprite.play("run")
	else:
		_sprite.play("idle")
