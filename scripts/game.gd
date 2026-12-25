class_name Game
extends Node2D
## Runs one attempt at a level: keeps both tallies and handles dying, winning
## and moving between levels. Every level scene uses this script.

## Play order. Add a scene here to add a level.
const LEVELS: Array[String] = [
	"res://scenes/game.tscn",
	"res://scenes/level_2.tscn",
	"res://scenes/level_3.tscn",
	"res://scenes/level_4.tscn",
]

const TITLE := "res://scenes/title.tscn"
const VICTORY := "res://scenes/victory.tscn"

## Seconds to beat for each level's time medal.
const TARGET_TIMES: Array[float] = [40.0, 45.0, 55.0, 45.0]
## One track, played at a different speed on each level.
const MUSIC_PITCH: Array[float] = [1.0, 1.06, 0.92, 1.2]
const FREEZE_TIME := 0.06

const END_DELAY := 1.0
const POPUP_FONT := preload("res://brackeys_platformer_assets/fonts/PixelOperator8.ttf")

## Tallies from finished levels. Static, so they survive the scene change.
static var banked_score := 0
static var banked_coins := 0
static var banked_total := 0
static var banked_time := 0.0

## Kills only.
var score := 0
## Kept separate from the score.
var coins := 0
## Coins in this level plus those in the levels already finished.
var total_coins := 0
## Seconds spent on this level.
var time := 0.0

var _level := 0
var _run_over := false
var _can_continue := false
var _next_scene := ""
var _hearts := Player.MAX_HEARTS
## Where to come back after dying, once a flag has been touched.
var _checkpoint := Vector2.INF

@onready var _player: Player = $Player
@onready var _hud := $HUD
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	_level = LEVELS.find(scene_file_path)
	score = banked_score
	coins = banked_coins
	total_coins = banked_total
	# Dying replays this level with the tallies it started with.
	_next_scene = scene_file_path
	$Player/Camera.limit_right = int($Edges/Right.position.x)
	for coin: Coin in $Coins.get_children():
		coin.collected.connect(_on_coin_collected)
		total_coins += 1
	for slime: Slime in $Slimes.get_children():
		slime.squashed.connect(_on_slime_squashed)
	for fruit: Fruit in $Fruits.get_children():
		fruit.eaten.connect($FruitSound.play)
	_player.health_changed.connect(_on_health_changed)
	_player.died.connect(_on_player_died)
	$Finish.body_entered.connect(_on_finish_entered)
	if has_node("Extras/Checkpoint"):
		$Extras/Checkpoint.reached.connect(_on_checkpoint_reached)
	if has_node("Boss"):
		_connect_boss()
	_music.pitch_scale = MUSIC_PITCH[_level]
	_music.finished.connect(_music.play)
	_music.play()
	_hud.set_level(_level + 1)
	_hud.set_score(score)
	_hud.set_coins(coins, total_coins)
	_hud.set_hearts(_player.hearts)


## Starts a fresh run from the given level.
static func play_level(level: int) -> void:
	banked_score = 0
	banked_coins = 0
	banked_total = 0
	banked_time = 0.0
	Transition.change_scene(LEVELS[level])


func _process(delta: float) -> void:
	if not _run_over:
		time += delta
		_hud.set_time(time)


func _unhandled_input(event: InputEvent) -> void:
	if _can_continue and event.is_action_pressed("jump"):
		_can_continue = false
		if _player.is_dead and _checkpoint.is_finite():
			_return_to_checkpoint()
		else:
			Transition.change_scene(_next_scene)


func _on_coin_collected() -> void:
	coins += 1
	_hud.set_coins(coins, total_coins)
	$CoinSound.play()


func _on_slime_squashed(points: int, at: Vector2) -> void:
	score += points
	_hud.set_score(score)
	$SquashSound.play()
	_player.shake(1.5)
	_freeze()
	_show_popup("+%d" % points, at)


func _on_player_died(_fell: bool) -> void:
	$DeathSound.play()
	if _checkpoint.is_finite():
		_end_run("GAME OVER", "PRESS JUMP TO RETURN TO THE FLAG")
	else:
		_end_run("GAME OVER", "PRESS JUMP TO RETRY LEVEL %d" % (_level + 1))


func _on_health_changed(hearts: int) -> void:
	if hearts < _hearts:
		_freeze()
	_hearts = hearts
	_hud.set_hearts(hearts)


func _on_checkpoint_reached(at: Vector2) -> void:
	_checkpoint = at
	$FruitSound.play()
	_show_popup("CHECKPOINT", at)


## Picks up where the level left off: coins, slimes and time all stay.
func _return_to_checkpoint() -> void:
	_hud.hide_end()
	# Let the key press pass, so the knight doesn't jump straight away.
	await get_tree().physics_frame
	await get_tree().physics_frame
	_player.respawn(_checkpoint)
	_run_over = false
	_music.play()


func _connect_boss() -> void:
	var boss: BossSlime = $Boss
	$Arena/Trigger.body_entered.connect(_on_arena_entered, CONNECT_ONE_SHOT)
	boss.health_changed.connect(_on_boss_hit)
	boss.landed.connect(_player.shake.bind(3.0))
	boss.minion_spawned.connect(_on_minion_spawned)
	boss.defeated.connect(_on_boss_defeated)


func _on_arena_entered(_body: Node2D) -> void:
	$Arena/Entry.shut()
	$Player/Camera.limit_left = int($Arena/Entry.position.x) - 8
	$Player/Camera.limit_right = int($Arena/Exit.position.x) + 8
	$Boss.wake(_player)
	_hud.show_boss(BossSlime.MAX_HEALTH, BossSlime.MAX_HEALTH)


func _on_boss_hit(health: int) -> void:
	_hud.show_boss(health, BossSlime.MAX_HEALTH)
	$SquashSound.play()
	_player.shake(3.0)
	_freeze()


func _on_minion_spawned(slime: Slime) -> void:
	slime.squashed.connect(_on_slime_squashed)
	$Slimes.add_child(slime)


func _on_boss_defeated(points: int, at: Vector2) -> void:
	score += points
	_hud.set_score(score)
	_show_popup("+%d" % points, at)
	$DeathSound.play()
	$Arena/Exit.open()
	$Player/Camera.limit_right = int($Edges/Right.position.x)


## A very short stop that gives stomps and hits some weight.
func _freeze() -> void:
	if not Progress.screen_effects:
		return
	Engine.time_scale = 0.05
	await get_tree().create_timer(FREEZE_TIME, true, false, true).timeout
	Engine.time_scale = 1.0


func _on_finish_entered(body: Node2D) -> void:
	if body == _player and not _run_over:
		_player.win()
		$FruitSound.play()
		_finish_level()


func _finish_level() -> void:
	$HUD/PauseMenu.enabled = false
	var level_coins := coins - banked_coins
	var level_total := total_coins - banked_total
	Progress.record_level(_level, score - banked_score, level_coins, level_total, time)
	_hud.set_medals(Progress.medals_for(_level, level_coins, level_total, time))
	banked_score = score
	banked_coins = coins
	banked_total = total_coins
	banked_time += time
	if _level + 1 < LEVELS.size():
		_next_scene = LEVELS[_level + 1]
		_end_run("LEVEL %d COMPLETE" % (_level + 1), "PRESS JUMP FOR LEVEL %d" % (_level + 2))
	else:
		_next_scene = VICTORY
		_end_run("LEVEL %d COMPLETE" % (_level + 1), "PRESS JUMP TO CONTINUE")


func _end_run(title: String, hint: String) -> void:
	if _run_over:
		return
	_run_over = true
	_music.stop()
	await get_tree().create_timer(END_DELAY, false).timeout
	_hud.show_end(title, hint, score, coins, total_coins, time)
	_can_continue = true


func _show_popup(text: String, at: Vector2) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_override("font", POPUP_FONT)
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 2)
	label.position = at + Vector2(-14, -26)
	label.z_index = 10
	add_child(label)
	var tween := create_tween()
	tween.tween_property(label, "position:y", label.position.y - 18.0, 0.7)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.7).set_ease(Tween.EASE_IN)
	tween.tween_callback(label.queue_free)
