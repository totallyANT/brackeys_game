extends CanvasLayer
## Freezes the level and offers a way out of it.

## Off once a level is finished, so it can't be restarted and counted twice.
var enabled := true

@onready var _menu: Control = $Shade/Center/Menu
@onready var _settings := $Shade/Center/Settings


func _ready() -> void:
	hide()
	$Shade/Center/Menu/Lines/Resume.pressed.connect(resume)
	$Shade/Center/Menu/Lines/Restart.pressed.connect(_on_restart)
	$Shade/Center/Menu/Lines/Settings.pressed.connect(_on_settings)
	$Shade/Center/Menu/Lines/Title.pressed.connect(Transition.change_scene.bind(Game.TITLE))
	_settings.closed.connect(_on_settings_closed)


func _unhandled_input(event: InputEvent) -> void:
	if Transition.busy or not enabled:
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if visible:
			resume()
		else:
			_open()
	elif visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		resume()


func resume() -> void:
	if not visible or Transition.busy:
		return
	hide()
	# Let the key that chose Resume pass before the knight can see it.
	await get_tree().physics_frame
	await get_tree().physics_frame
	# Unpausing in the middle of a physics step upsets the physics server.
	await get_tree().process_frame
	if not visible and is_inside_tree():
		get_tree().paused = false


func _open() -> void:
	get_tree().paused = true
	_menu.show()
	show()
	$Shade/Center/Menu/Lines/Resume.grab_focus()


func _on_restart() -> void:
	Transition.change_scene(get_tree().current_scene.scene_file_path)


func _on_settings() -> void:
	_menu.hide()
	_settings.open()


func _on_settings_closed() -> void:
	_menu.show()
	$Shade/Center/Menu/Lines/Settings.grab_focus()
