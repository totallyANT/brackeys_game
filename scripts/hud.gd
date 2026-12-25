extends CanvasLayer
## Score, coins and hearts at the top left, the level and time at the top right, and the end-of-run panel.

const HEART: Array[String] = [
	".XX.XX.",
	"XXXXXXX",
	"XXXXXXX",
	".XXXXX.",
	"..XXX..",
	"...X...",
]
const HEART_PIXEL := 4.0
const FULL_COLOR := Color("e43b44")
const EMPTY_COLOR := Color("5a5a6e")

var _hearts := Player.MAX_HEARTS

@onready var _score_label: Label = $Tallies/Score
@onready var _coins_label: Label = $Tallies/Coins
@onready var _level_label: Label = $Level
@onready var _time_label: Label = $Time
@onready var _medals: MedalRow = $EndScreen/Panel/Lines/Medals
@onready var _hearts_view: Control = $Tallies/Hearts
@onready var _end_screen: Control = $EndScreen
@onready var _title: Label = $EndScreen/Panel/Lines/Title
@onready var _summary: Label = $EndScreen/Panel/Lines/Summary
@onready var _hint: Label = $EndScreen/Panel/Lines/Hint


func _ready() -> void:
	_hearts_view.draw.connect(_draw_hearts)
	_end_screen.hide()
	_medals.hide()


func set_level(number: int) -> void:
	_level_label.text = "LEVEL %d" % number


func set_score(score: int) -> void:
	_score_label.text = "SCORE %d" % score


func set_coins(coins: int, total: int) -> void:
	_coins_label.text = "COINS %d/%d" % [coins, total]


func set_time(seconds: float) -> void:
	_time_label.text = Progress.format_time(seconds)


func set_medals(medals: Array[bool]) -> void:
	_medals.show_medals(medals)
	_medals.show()


func set_hearts(hearts: int) -> void:
	_hearts = hearts
	_hearts_view.queue_redraw()


func show_boss(health: int, max_health: int) -> void:
	$Boss/Bar.max_value = max_health
	$Boss/Bar.value = health
	$Boss.visible = health > 0


func hide_end() -> void:
	_end_screen.hide()


func show_end(title: String, hint: String, score: int, coins: int, total: int, time: float) -> void:
	_title.text = title
	_hint.text = hint
	_summary.text = "SCORE %d\nCOINS %d/%d\nTIME %s" % [score, coins, total, Progress.format_time(time)]
	_end_screen.show()


func _draw_hearts() -> void:
	for i in Player.MAX_HEARTS:
		# A black outline keeps hearts readable against any sky.
		_draw_heart(i, Color.BLACK, HEART_PIXEL)
		_draw_heart(i, FULL_COLOR if i < _hearts else EMPTY_COLOR, 0.0)


func _draw_heart(index: int, color: Color, grow: float) -> void:
	for y in HEART.size():
		for x in HEART[y].length():
			if HEART[y][x] == "X":
				var at := Vector2(index * 10 + x, y + 1) * HEART_PIXEL
				_hearts_view.draw_rect(Rect2(at, Vector2.ONE * HEART_PIXEL).grow(grow), color)
