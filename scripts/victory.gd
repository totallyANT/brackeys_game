extends Control
## Totals for the run and the credits.


func _ready() -> void:
	Progress.dress($Knight, Progress.equipped_knight())
	$Center/Panel/Lines/Totals.text = "SCORE %d\nCOINS %d/%d\nTIME %s" % [
		Game.banked_score, Game.banked_coins, Game.banked_total, Progress.format_time(Game.banked_time)]
	$Center/Panel/Lines/Title.pressed.connect(Transition.change_scene.bind(Game.TITLE))
	$Center/Panel/Lines/Title.grab_focus()
