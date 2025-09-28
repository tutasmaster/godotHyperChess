extends Node

const BOARD_WIDTH = 8
const BOARD_HEIGHT = 8

var piece_list : Array[GamePiece] = []

var player : LocalPlayer
var camera : Node3D

var selected_piece : LocalPiece

var board : Node3D

var piece_holder : Node3D
var PIECE_OBJECT : PackedScene = load("res://Prefabs/PieceObject.tscn")
var CURRENT_ID = 0

func start():
	for p in NetworkManager.playerList:
		p.loss = false
		p.mana = 100
	piece_list = []
	generatePiece(GamePiece.new(0, GamePiece.Type.KING, Vector2i(3,0), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.QUEEN, Vector2i(4,0), 0))
	generatePiece(GamePiece.new(0, GamePiece.Type.ROOK, Vector2i(5,0), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(1,0), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(2,0), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.KNIGHT, Vector2i(6,0), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(2,1), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(3,1), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(4,1), 0))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(5,1), 0))
	
	generatePiece(GamePiece.new(1, GamePiece.Type.KING, Vector2i(4,7), 1))
	generatePiece(GamePiece.new(3, GamePiece.Type.QUEEN, Vector2i(3,7), 1))
	generatePiece(GamePiece.new(0, GamePiece.Type.ROOK, Vector2i(2,7), 1))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(5,7), 1))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(6,7), 1))
	generatePiece(GamePiece.new(2, GamePiece.Type.KNIGHT, Vector2i(1,7), 1))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(2,6), 1))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(3,6), 1))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(4,6), 1))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(5,6), 1))
	
	generatePiece(GamePiece.new(4, GamePiece.Type.KING, Vector2i(0,4), 2))
	generatePiece(GamePiece.new(5, GamePiece.Type.QUEEN, Vector2i(0,3), 2))
	generatePiece(GamePiece.new(0, GamePiece.Type.ROOK, Vector2i(0,2), 2))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(0,5), 2))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(0,6), 2))
	generatePiece(GamePiece.new(2, GamePiece.Type.KNIGHT, Vector2i(0,1), 2))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(1,2), 2))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(1,3), 2))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(1,4), 2))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(1,5), 2))
	
	generatePiece(GamePiece.new(6, GamePiece.Type.KING, Vector2i(7,4), 3))
	generatePiece(GamePiece.new(7, GamePiece.Type.QUEEN, Vector2i(7,3), 3))
	generatePiece(GamePiece.new(0, GamePiece.Type.ROOK, Vector2i(7,5), 3))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(7,1), 3))
	generatePiece(GamePiece.new(2, GamePiece.Type.BISHOP, Vector2i(7,2), 3))
	generatePiece(GamePiece.new(2, GamePiece.Type.KNIGHT, Vector2i(7,6), 3))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(6,2), 3))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(6,3), 3))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(6,4), 3))
	generatePiece(GamePiece.new(2, GamePiece.Type.PAWN, Vector2i(6,5), 3))

func checkVictory():
	for p in NetworkManager.playerList:
		if(p.loss):
			continue
		var kingsCounted = 0
		for pi in piece_list:
			if pi.color == p.color && pi.type == GamePiece.Type.KING && !pi.dead:
				kingsCounted += 1
				break
		if kingsCounted == 0:
			p.loss = true
			NetworkManager.cPrint(str(p.networkId) + " has loss")
	pass
	

func generatePiece(piece : GamePiece):
	piece.id = CURRENT_ID
	piece_list.push_back(piece)
	CURRENT_ID += 1

func generateLocalPieces():
	for p in piece_holder.get_children():
		p.queue_free()
	
	for p in piece_list:
		var piece : Node3D = PIECE_OBJECT.instantiate()
		piece.piece_ref = p
		piece.color = p.color
		p.networked_piece = piece
		piece_holder.add_child(piece)
		piece.start(Vector3(p.position.x, 0, p.position.y))

func generateNetworkedPieces(id: int):
	for p in piece_list:
		spawnPiece.rpc_id(id, p.id, p.type, p.position, p.color, p.dead)
	
func clearSelectedPieces():
	selected_piece = null
	board.clearHighlights()
	for p in piece_holder.get_children():
		p.selected = false
		p.applyPlayerColor(p.color)

func setSelectedPiece(p : LocalPiece):
	selected_piece = p
	for tile in board.get_children():
		tile.highlighted = false
		tile.applyColor()
	var offsets = []
	if(p.piece_ref.type == GamePiece.Type.KING):
		offsets = [
		Vector2i(-1,-1),
		Vector2i(0,-1),
		Vector2i(1,-1),
		Vector2i(-1,0),
		Vector2i(1,0),
		Vector2i(-1,1),
		Vector2i(0,1),
		Vector2i(1,1)]
	elif(p.piece_ref.type == GamePiece.Type.QUEEN):
		offsets = []
		for i in board.WIDTH:
			offsets.push_back(Vector2i(i,0))
			offsets.push_back(Vector2i(-i,0))
			offsets.push_back(Vector2i(0,i))
			offsets.push_back(Vector2i(0,-i))
			offsets.push_back(Vector2i(i,i))
			offsets.push_back(Vector2i(i,-i))
			offsets.push_back(Vector2i(-i,i))
			offsets.push_back(Vector2i(-i,-i))
	elif(p.piece_ref.type == GamePiece.Type.ROOK):
		offsets = []
		for i in board.WIDTH:
			offsets.push_back(Vector2i(i,0))
			offsets.push_back(Vector2i(-i,0))
			offsets.push_back(Vector2i(0,i))
			offsets.push_back(Vector2i(0,-i))
	elif(p.piece_ref.type == GamePiece.Type.BISHOP):
		offsets = []
		for i in board.WIDTH:
			offsets.push_back(Vector2i(i,i))
			offsets.push_back(Vector2i(i,-i))
			offsets.push_back(Vector2i(-i,i))
			offsets.push_back(Vector2i(-i,-i))
	elif(p.piece_ref.type == GamePiece.Type.KNIGHT):
		offsets = [
			Vector2i(-2,-1),
			Vector2i(-2,1),
			Vector2i(-1,2),
			Vector2i(1,2),
			Vector2i(2,-1),
			Vector2i(2,1),
			Vector2i(-1,-2),
			Vector2i(1,-2)]
	elif(p.piece_ref.type == GamePiece.Type.PAWN):
		var has_popped = false
		if(p.piece_ref.color == 0):
			offsets = [
				Vector2i(-1,1),
				Vector2i(1,1),
				Vector2i(0,1)
			]
			if(p.piece_ref.position.y < 2):
				offsets.push_back(offsets[2] * 2)
			else:
				has_popped = true
		elif(p.piece_ref.color == 1):
			offsets = [
				Vector2i(-1,-1),
				Vector2i(1,-1),
				Vector2i(0,-1)
			]
			if(p.piece_ref.position.y > 5):
				offsets.push_back(offsets[2] * 2)
			else:
				has_popped = true
		elif(p.piece_ref.color == 2):
			offsets = [
				Vector2i(1,-1),
				Vector2i(1,1),
				Vector2i(1,0)
			]
			if(p.piece_ref.position.x > 5):
				offsets.push_back(offsets[2] * 2)
			else:
				has_popped = true
		elif(p.piece_ref.color == 3):
			offsets = [
				Vector2i(-1,-1),
				Vector2i(-1,1),
				Vector2i(-1,0)
			]
			if(p.piece_ref.position.x < 2):
				offsets.push_back(offsets[2] * 2)
			else:
				has_popped = true
			
		if !has_popped && getPieceAt(offsets[3] + p.piece_ref.position):
			offsets.pop_back()
			has_popped = true
		if getPieceAt(offsets[2] + p.piece_ref.position):
			offsets.pop_back()
			if(!has_popped):
				offsets.pop_back()
			
	for o in offsets:
		if(o == Vector2i(0,0)):
			continue
		var tile = board.getTileAt(o + p.piece_ref.position)
		if tile != null:
			tile.highlighted = true
			tile.highlight()

func getPieceAt(pos : Vector2i):
	for p in piece_list:
		if(p.position == pos && !p.dead):
			return p
	return null

@rpc("any_peer", "reliable")
func requestSpawnPieces():
	if(NetworkManager.is_server):
		generateNetworkedPieces(multiplayer.get_remote_sender_id())

@rpc("reliable")
func spawnPiece(id: int, type: GamePiece.Type, position : Vector2i, color : int, dead : bool):
	var genericPiece = GamePiece.new(id, type, position, color)
	var piece : Node3D = PIECE_OBJECT.instantiate()
	genericPiece.dead = dead
	piece.color = color
	piece.piece_ref = genericPiece
	piece_holder.add_child(piece)
	genericPiece.networked_piece = piece
	piece_list.push_back(genericPiece)
	piece.start(Vector3(position.x, 0, position.y))
	
	
@rpc("any_peer", "reliable")
func requestRestart():
	if(!NetworkManager.is_server):
		requestRestart.rpc_id(1)
		return
		
	var kingsCounted = 0
	
	for p in NetworkManager.playerList:
		if p.color >= 0 && p.color <= 3:
			for pi in piece_list:
				if pi.color == p.color && pi.type == GamePiece.Type.KING && !pi.dead:
					kingsCounted += 1
					break
	
	if kingsCounted > 1:
		return
	NetworkManager.reset()
