extends Control
## The knight shop: spend saved coins on new colors.

var _cards: Array[Control] = []

@onready var _row: Container = $Center/Lines/Cards
@onready var _wallet: Label = $Center/Lines/Wallet


func _ready() -> void:
	var template: Control = _row.get_node("Card")
	for i in Progress.KNIGHTS.size():
		var knight := Progress.KNIGHTS[i]
		var card := template if i == 0 else template.duplicate()
		if i > 0:
			_row.add_child(card)
		_cards.append(card)
		card.get_node("Name").text = knight.name
		Progress.dress(card.get_node("Preview"), knight)
		card.get_node("Choose").pressed.connect(_on_chosen.bind(knight))
		if knight.id == Progress.equipped:
			card.get_node("Choose").grab_focus()
	$Center/Lines/Back.pressed.connect(_go_back)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_go_back()


func _on_chosen(knight: Dictionary) -> void:
	if knight.id in Progress.owned:
		Progress.equip(knight)
	elif Progress.buy(knight):
		$BuySound.play()
	else:
		$DeniedSound.play()
		_wallet.text = "YOU NEED %d MORE COINS" % (knight.price - Progress.wallet)
		return
	_refresh()


func _refresh() -> void:
	_wallet.text = "YOU HAVE %d COINS" % Progress.wallet
	for i in _cards.size():
		var knight := Progress.KNIGHTS[i]
		var button: Button = _cards[i].get_node("Choose")
		if knight.id == Progress.equipped:
			button.text = "WEARING"
		elif knight.id in Progress.owned:
			button.text = "WEAR"
		else:
			button.text = "%d COINS" % knight.price
		_cards[i].get_node("Preview").self_modulate.a = 1.0 if knight.id in Progress.owned else 0.75


func _go_back() -> void:
	Transition.change_scene(Game.TITLE)
