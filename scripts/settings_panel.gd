extends PanelContainer
## Volume and effects settings, shared by the title screen and pause menu.

signal closed

@onready var _music: HSlider = $Lines/Grid/Music
@onready var _sfx: HSlider = $Lines/Grid/Sfx
@onready var _effects: CheckButton = $Lines/Effects
@onready var _test_sound: AudioStreamPlayer = $TestSound


func _ready() -> void:
	hide()
	_music.value_changed.connect(func(_value: float) -> void: _apply())
	_sfx.value_changed.connect(_on_sfx_changed)
	_highlight($Lines/Grid/MusicLabel, _music)
	_highlight($Lines/Grid/SfxLabel, _sfx)
	_effects.toggled.connect(func(on: bool) -> void: Progress.screen_effects = on)
	$Lines/Back.pressed.connect(close)


func open() -> void:
	_music.set_value_no_signal(Progress.music_volume)
	_sfx.set_value_no_signal(Progress.sfx_volume)
	_effects.set_pressed_no_signal(Progress.screen_effects)
	show()
	_music.grab_focus()


func close() -> void:
	Progress.save_progress()
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close()


## Sliders barely show focus, so their labels do it.
func _highlight(label: Label, slider: HSlider) -> void:
	slider.focus_entered.connect(label.add_theme_color_override.bind("font_color", Color(1, 0.8, 0.2)))
	slider.focus_exited.connect(label.remove_theme_color_override.bind("font_color"))


func _on_sfx_changed(_value: float) -> void:
	_apply()
	_test_sound.play()


func _apply() -> void:
	Progress.set_volumes(_music.value, _sfx.value)
