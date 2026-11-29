extends RichTextLabel

func _ready() -> void:
	
	text = "[img=36x36]res://assets/img/icons/coin.png[/img]:" +\
	 str(GameState.gold)
