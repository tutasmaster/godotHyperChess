extends Node

var mana = 100 

func _enter_tree():
	set_multiplayer_authority(name.to_int())

@rpc("reliable")
func movePiece(id : int, position : Vector2i):
	NetworkManager.cPrint("MOVING PIECE" + str(id))
	if(NetworkManager.is_server):
		for p in GameManager.piece_list:
			if(p.id == id):
				for pl in NetworkManager.playerList:
					if p.color != pl.color:
						continue
					if pl.loss:
						return
					if pl.mana < 25:
						return
					pl.mana -= 25
				p.target_position = position
				var speed = 1
				if p.type == GamePiece.Type.BISHOP:
					speed = 2
				if p.networked_piece != null:
					p.networked_piece.movement_timestamp = NetworkTime.time
					p.networked_piece.start_position = p.networked_piece.global_position
					p.networked_piece.moveTo.rpc(p.networked_piece.movement_timestamp, p.networked_piece.start_position, speed, position)
					p.networked_piece.moveTo(p.networked_piece.movement_timestamp, p.networked_piece.start_position, speed, position)
