extends CanvasLayer
## Autoload. Fades to black, swaps the scene, and fades back in.

const FADE_TIME := 0.2

var busy := false

var _cover := ColorRect.new()


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cover.color = Color(0, 0, 0, 0)
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cover)


func change_scene(scene: String) -> void:
	if busy:
		return
	busy = true
	_cover.mouse_filter = Control.MOUSE_FILTER_STOP
	await _fade(1.0)
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().change_scene_to_file(scene)
	await get_tree().scene_changed
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	busy = false
	await _fade(0.0)


func _fade(alpha: float) -> void:
	var tween := create_tween().set_ignore_time_scale()
	tween.tween_property(_cover, "color:a", alpha, FADE_TIME)
	await tween.finished
