extends Control
## The title screen.

@onready var _menu: Control = $Menu
@onready var _settings := $Center/Settings


func _ready() -> void:
	Progress.dress($Knight, Progress.equipped_knight())
	$Menu/Play.pressed.connect(func() -> void: Game.play_level(Progress.unlocked))
	$Menu/Levels.pressed.connect(Transition.change_scene.bind("res://scenes/level_select.tscn"))
	$Menu/Knights.pressed.connect(Transition.change_scene.bind("res://scenes/knights.tscn"))
	$Menu/Settings.pressed.connect(_on_settings)
	$Menu/Quit.pressed.connect(get_tree().quit)
	$Menu/Quit.visible = not OS.has_feature("web")
	_settings.closed.connect(_on_settings_closed)
	if Progress.unlocked > 0:
		$Menu/Play.text = "PLAY LEVEL %d" % (Progress.unlocked + 1)
	$Menu/Play.grab_focus()


func _on_settings() -> void:
	_menu.hide()
	_settings.open()


func _on_settings_closed() -> void:
	_menu.show()
	$Menu/Settings.grab_focus()
