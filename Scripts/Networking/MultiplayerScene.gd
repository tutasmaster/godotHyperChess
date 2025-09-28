extends Node3D

func _ready():
	GameManager.requestSpawnPieces.rpc_id(1)

func restart():
	GameManager.requestRestart()

func set_mana(value: int):
	$UI/VBoxContainer/ProgressBar.value = value
	$UI/VBoxContainer/ProgressBar2.value = value
	$UI/VBoxContainer/ProgressBar3.value = value
	$UI/VBoxContainer/ProgressBar4.value = value
	
func _on_restart_pressed() -> void:
	restart()

func setHorses(count):
	var c = $Knight2.get_children()
	for i in range(c.size()):
		if(i < count || i > 3):
			c[i].show()
		else:
			c[i].hide()
