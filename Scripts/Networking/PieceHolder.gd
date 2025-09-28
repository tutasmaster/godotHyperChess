extends Node3D

func _enter_tree():
	GameManager.piece_holder = self
	if (NetworkManager.is_server):
		GameManager.generateLocalPieces()
