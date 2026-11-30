extends RichTextLabel

func _ready() -> void:
	
	text = "[img=36x36]res://assets/img/icons/coin.png[/img]:" +\
	str(GameState.gold)
	
	GameState.gold_changed.connect(_on_gold_changed)
	_on_gold_changed(GameState.gold)

func _on_gold_changed(amount: int) -> void:
	text = "[img=36x36]res://assets/img/icons/coin.png[/img]:%d" % amount
