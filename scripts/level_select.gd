extends Control
## Every level with its best results. Levels unlock in order.

@onready var _cards: Container = $Center/Lines/Cards


func _ready() -> void:
	var template: Control = _cards.get_node("Card")
	for level in Game.LEVELS.size():
		var card := template if level == 0 else template.duplicate()
		if level > 0:
			_cards.add_child(card)
		_fill(card, level)
	$Center/Lines/Back.pressed.connect(_go_back)
	_cards.get_child(Progress.unlocked).get_node("Play").grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back()


func _fill(card: Control, level: int) -> void:
	var play: Button = card.get_node("Play")
	var best := Progress.best(level)
	play.text = "LEVEL %d" % (level + 1)
	play.disabled = level > Progress.unlocked
	play.focus_mode = Control.FOCUS_NONE if play.disabled else Control.FOCUS_ALL
	play.pressed.connect(Game.play_level.bind(level))
	(card.get_node("Medals") as MedalRow).show_medals(Progress.medals(level))
	var results: Label = card.get_node("Results")
	if play.disabled:
		results.text = "LOCKED\n\n"
	elif best.is_empty():
		results.text = "NOT FINISHED\n\n"
	else:
		results.text = "SCORE %d\nCOINS %d/%d\nTIME %s" % [
			best.score, best.coins, best.total, Progress.format_time(best.time)]
	card.get_node("Target").text = "TARGET %s" % Progress.format_time(Game.TARGET_TIMES[level])


func _go_back() -> void:
	Transition.change_scene(Game.TITLE)
