extends Control

var ADDRESS_LINE_EDIT : LineEdit
var PORT_LINE_EDIT : LineEdit
var NICKNAME_LINE_EDIT : LineEdit

func _ready() -> void:
	ADDRESS_LINE_EDIT = $HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/ADDRESS_CONTAINER/LineEdit
	PORT_LINE_EDIT = $HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/ADDRESS_CONTAINER/LineEdit2
	NICKNAME_LINE_EDIT = $HBoxContainer/VBoxContainer/PanelContainer/VBoxContainer/NICK_CONTAINER/LineEdit

func _on_host_pressed() -> void:
	NetworkManager.host(int(PORT_LINE_EDIT.text))
	hide()


func _on_join_pressed() -> void:
	NetworkManager.join(ADDRESS_LINE_EDIT.text, int(PORT_LINE_EDIT.text), NICKNAME_LINE_EDIT.text)
	hide()
