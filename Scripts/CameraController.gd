extends Node3D

func _ready():
	GameManager.camera = self

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mouse : InputEventMouseMotion = event
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
			rotation.y -= mouse.relative.x * 0.01
			rotation.x -= mouse.relative.y * 0.01
