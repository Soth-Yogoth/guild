extends Control

@onready var tabs: Array[Control] = [$GuildTab, $HeroesTab, $QuestsTab, $DungeonsTab]

func _show_tab(tab_path: NodePath) -> void:
	var selected_tab := get_node(tab_path)
	for tab in tabs:
		tab.visible = tab == selected_tab
