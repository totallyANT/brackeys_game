extends Node
## Autoload. Everything that outlives a single run: the coin wallet, knight
## colors, unlocked levels, best results and settings.

const DEFAULT_PATH := "user://progress.cfg"
const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const RECOLOR := preload("res://assets/knight_recolor.gdshader")

## The first knight is free. Plume, trim and cloth replace the red, gold and
## green of the original sprite; metal tints the armor.
const KNIGHTS: Array[Dictionary] = [
	{ "id": "classic", "name": "CLASSIC", "price": 0, "plume": Color("d2202c"), "trim": Color("eba724"), "cloth": Color("0a7030"), "metal": Color.WHITE },
	{ "id": "frost", "name": "FROST", "price": 40, "plume": Color("3fa7f0"), "trim": Color("bfe8ff"), "cloth": Color("2456b8"), "metal": Color("dcefff") },
	{ "id": "violet", "name": "VIOLET", "price": 80, "plume": Color("b04ae0"), "trim": Color("f08bd0"), "cloth": Color("5a2a9a"), "metal": Color("f0e0ff") },
	{ "id": "shadow", "name": "SHADOW", "price": 120, "plume": Color("e43b44"), "trim": Color("70283c"), "cloth": Color("3a3a52"), "metal": Color("6c6c86") },
	{ "id": "golden", "name": "GOLDEN", "price": 200, "plume": Color("ffffff"), "trim": Color("c8641e"), "cloth": Color("9a3a1e"), "metal": Color("ffd042") },
]

var path := DEFAULT_PATH

var wallet := 0
var owned: Array[String] = ["classic"]
var equipped := "classic"
## Index of the furthest level that may be played.
var unlocked := 0
var music_volume := 0.8
var sfx_volume := 0.8
var screen_effects := true

## Level index -> { score, coins, total, time }. Present once finished.
var _best := {}


func _ready() -> void:
	load_progress()


func load_progress() -> void:
	wallet = 0
	owned = ["classic"]
	equipped = "classic"
	unlocked = 0
	music_volume = 0.8
	sfx_volume = 0.8
	screen_effects = true
	_best = {}

	var file := ConfigFile.new()
	# A missing or unreadable file just means starting fresh.
	if file.load(path) == OK:
		_read(file)
	_apply_volumes()


func save_progress() -> void:
	var file := ConfigFile.new()
	file.set_value("knight", "wallet", wallet)
	file.set_value("knight", "owned", owned)
	file.set_value("knight", "equipped", equipped)
	file.set_value("levels", "unlocked", unlocked)
	for level: int in _best:
		file.set_value("levels", "best_%d" % level, _best[level])
	file.set_value("settings", "music", music_volume)
	file.set_value("settings", "sfx", sfx_volume)
	file.set_value("settings", "effects", screen_effects)
	var error := file.save(path)
	if error != OK:
		push_warning("Could not save progress: %s" % error_string(error))


## Banks a finished level: pays its coins, keeps the best of each result and
## unlocks the next level.
func record_level(level: int, score: int, coins: int, total: int, time: float) -> void:
	wallet += coins
	unlocked = clampi(level + 1, unlocked, Game.LEVELS.size() - 1)
	var old := best(level)
	_best[level] = {
		"score": maxi(score, old.get("score", 0)),
		"coins": maxi(coins, old.get("coins", 0)),
		"total": total,
		"time": minf(time, old.get("time", INF)),
	}
	save_progress()


## Best results for a level, or an empty dictionary if it was never finished.
func best(level: int) -> Dictionary:
	return _best.get(level, {})


## Whether each medal is held: finished, every coin, target time.
func medals(level: int) -> Array[bool]:
	var result := best(level)
	if result.is_empty():
		return [false, false, false]
	return medals_for(level, result.coins, result.total, result.time)


func medals_for(level: int, coins: int, total: int, time: float) -> Array[bool]:
	return [true, coins >= total, time <= Game.TARGET_TIMES[level]]


func buy(knight: Dictionary) -> bool:
	if knight.id in owned or wallet < knight.price:
		return false
	wallet -= knight.price
	owned.append(knight.id)
	equip(knight)
	return true


func equip(knight: Dictionary) -> void:
	if knight.id in owned:
		equipped = knight.id
		save_progress()


func equipped_knight() -> Dictionary:
	for knight in KNIGHTS:
		if knight.id == equipped:
			return knight
	return KNIGHTS[0]


## Recolors anything that draws the knight sprite.
func dress(sprite: CanvasItem, knight: Dictionary) -> void:
	var recolor := ShaderMaterial.new()
	recolor.shader = RECOLOR
	for part: String in ["plume", "trim", "cloth", "metal"]:
		recolor.set_shader_parameter(part, knight[part])
	sprite.material = recolor


func set_volumes(music: float, sfx: float) -> void:
	music_volume = clampf(music, 0.0, 1.0)
	sfx_volume = clampf(sfx, 0.0, 1.0)
	_apply_volumes()


static func format_time(seconds: float) -> String:
	var tenths := int(seconds * 10.0)
	@warning_ignore("integer_division")
	return "%d:%02d.%d" % [tenths / 600, tenths / 10 % 60, tenths % 10]


func _apply_volumes() -> void:
	_set_bus(MUSIC_BUS, music_volume)
	_set_bus(SFX_BUS, sfx_volume)


func _set_bus(bus: StringName, volume: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index == -1:
		return
	AudioServer.set_bus_volume_linear(index, volume)
	AudioServer.set_bus_mute(index, volume <= 0.0)


## Takes only values of the right type and range, so a hand-edited or damaged
## file can't break the game.
func _read(file: ConfigFile) -> void:
	wallet = maxi(_value(file, "knight", "wallet", 0), 0)
	var saved_owned: Array = _value(file, "knight", "owned", [])
	for knight in KNIGHTS:
		if knight.id in saved_owned and not knight.id in owned:
			owned.append(knight.id)
	var saved_equipped: String = _value(file, "knight", "equipped", "classic")
	if saved_equipped in owned:
		equipped = saved_equipped
	unlocked = clampi(_value(file, "levels", "unlocked", 0), 0, Game.LEVELS.size() - 1)
	for level in Game.LEVELS.size():
		var saved: Dictionary = _value(file, "levels", "best_%d" % level, {})
		if saved.get("score") is int and saved.get("coins") is int \
				and saved.get("total") is int and saved.get("time") is float:
			_best[level] = saved
	music_volume = clampf(_value(file, "settings", "music", 0.8), 0.0, 1.0)
	sfx_volume = clampf(_value(file, "settings", "sfx", 0.8), 0.0, 1.0)
	screen_effects = _value(file, "settings", "effects", true)


func _value(file: ConfigFile, section: String, key: String, default: Variant) -> Variant:
	var value: Variant = file.get_value(section, key, default)
	return value if typeof(value) == typeof(default) else default
