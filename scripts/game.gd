extends Node2D
## Runs one attempt at a level: keeps both tallies and handles dying, winning
## and moving between levels. Every level scene uses this script.

## Play order. Add a scene here to add a level.
const LEVELS: Array[String] = [
	"res://scenes/game.tscn",
	"res://scenes/level_2.tscn",
	"res://scenes/level_3.tscn",
]

const END_DELAY := 1.0
const POPUP_FONT := preload("res://brackeys_platformer_assets/fonts/PixelOperator8.ttf")

## Tallies from finished levels. Static, so they survive the scene change.
static var banked_score := 0
static var banked_coins := 0
static var banked_total := 0

## Kills only.
var score := 0
## Kept separate from the score.
var coins := 0
## Coins in this level plus those in the levels already finished.
var total_coins := 0

var _level := 0
var _run_over := false
var _can_continue := false
var _next_scene := ""

@onready var _player: Player = $Player
@onready var _hud := $HUD
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	_level = LEVELS.find(scene_file_path)
	if _level == 0:
		banked_score = 0
		banked_coins = 0
		banked_total = 0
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
	_player.health_changed.connect(_hud.set_hearts)
	_player.died.connect(_on_player_died)
	$Finish.body_entered.connect(_on_finish_entered)
	_music.finished.connect(_music.play)
	_music.play()
	_hud.set_level(_level + 1)
	_hud.set_score(score)
	_hud.set_coins(coins, total_coins)
	_hud.set_hearts(_player.hearts)


func _unhandled_input(event: InputEvent) -> void:
	if _can_continue and event.is_action_pressed("jump"):
		_can_continue = false
		get_tree().change_scene_to_file(_next_scene)


func _on_coin_collected() -> void:
	coins += 1
	_hud.set_coins(coins, total_coins)
	$CoinSound.play()


func _on_slime_squashed(points: int, at: Vector2) -> void:
	score += points
	_hud.set_score(score)
	$SquashSound.play()
	_show_popup("+%d" % points, at)


func _on_player_died(_fell: bool) -> void:
	$DeathSound.play()
	_end_run("GAME OVER", "PRESS JUMP TO RETRY LEVEL %d" % (_level + 1))


func _on_finish_entered(body: Node2D) -> void:
	if body == _player and not _run_over:
		_player.win()
		$FruitSound.play()
		_finish_level()


func _finish_level() -> void:
	if _level + 1 < LEVELS.size():
		banked_score = score
		banked_coins = coins
		banked_total = total_coins
		_next_scene = LEVELS[_level + 1]
		_end_run("LEVEL %d COMPLETE" % (_level + 1), "PRESS JUMP FOR LEVEL %d" % (_level + 2))
	else:
		_next_scene = LEVELS[0]
		_end_run("YOU WIN!", "PRESS JUMP TO PLAY AGAIN")


func _end_run(title: String, hint: String) -> void:
	if _run_over:
		return
	_run_over = true
	_music.stop()
	await get_tree().create_timer(END_DELAY).timeout
	_hud.show_end(title, hint, score, coins, total_coins)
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
