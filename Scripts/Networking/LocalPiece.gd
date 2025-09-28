class_name LocalPiece
extends Node3D

var RED_PLAYER = load("res://Assets/Materials/RedPlayer.tres")
var BLUE_PLAYER = load("res://Assets/Materials/BluePlayer.tres")
var GREEN_PLAYER = load("res://Assets/Materials/GreenPlayer.tres")
var YELLOW_PLAYER = load("res://Assets/Materials/YellowPlayer.tres")
var HOVER_PLAYER = load("res://Assets/Materials/HoverPlayer.tres")

@onready var current_model = $Models/King2/King

var colors = [RED_PLAYER, BLUE_PLAYER, GREEN_PLAYER, YELLOW_PLAYER]

var color : int = 0
var selected : bool = false

var movement_timestamp : float = 0
var start_position = Vector3.ZERO
var piece_ref : GamePiece = null
var moving : bool = false
var target_position : Vector3
var moveSpeed : float = 1
func _ready():
	name = str(piece_ref.id)
	set_multiplayer_authority(1)

func lockPiece():
	if GameManager.player.color != color:
		$Area3D.input_ray_pickable = false

var rotations = [-PI/2, PI/2, 0, -PI]

func start(position : Vector3):
	lockPiece()
	$Models.rotation.y = rotations[color]
	global_position = position
	target_position = position
	$Models/King2.hide()
	$Models/Queen2.hide()
	$Models/Rook2.hide()
	$Models/Bishop2.hide()
	$Models/Knight2.hide()
	$Models/Pawn2.hide()
	if(piece_ref.type == GamePiece.Type.KING):
		current_model = $Models/King2/King
		$Models/King2.show()
	elif(piece_ref.type == GamePiece.Type.QUEEN):
		current_model = $Models/Queen2/Queen	
		$Models/Queen2.show()
	elif(piece_ref.type == GamePiece.Type.ROOK):
		current_model = $Models/Rook2/Rook	
		$Models/Rook2.show()
	elif(piece_ref.type == GamePiece.Type.BISHOP):
		current_model = $Models/Bishop2/Bishop	
		$Models/Bishop2.show()
	elif(piece_ref.type == GamePiece.Type.KNIGHT):
		current_model = $Models/Knight2/Knight
		$Models/Knight2.show()
	elif(piece_ref.type == GamePiece.Type.PAWN):
		current_model = $Models/Pawn2/Pawn
		$Models/Pawn2.show()
	applyPlayerColor(color)
	

@rpc("reliable")
func applyPlayerColor(color : int):
	current_model.set_surface_override_material(0, colors[color])

func _on_area_3d_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if GameManager.player.color != color:
		return
	if moving || piece_ref.dead:
		return
	if event is InputEventMouseButton:
		var mouse : InputEventMouseButton = event
		if (event.button_index == 1 && event.pressed):
			GameManager.clearSelectedPieces()
			GameManager.setSelectedPiece(self)
			selected = true
			current_model.set_surface_override_material(0, HOVER_PLAYER)

func _on_area_3d_mouse_entered() -> void:	
	if GameManager.player.color != color:
		return
	if(selected  || piece_ref.dead):
		return
	current_model.set_surface_override_material(0, HOVER_PLAYER)


func _on_area_3d_mouse_exited() -> void:	
	if GameManager.player.color != color:
		return
	if(selected || piece_ref.dead):
		return
	current_model.set_surface_override_material(0, colors[color])

@rpc("reliable")
func kaboom(id1: int, id2: int):
	NetworkManager.cPrint("kaboom " + str(id1) + ":" + str(id2))
	for p in GameManager.piece_list:
		if(p.id == id1 || p.id == id2):
			p.networked_piece.kill()
			
@rpc("reliable")
func kill():
	$Splat.play()
	NetworkManager.cPrint("kill " + str(piece_ref.id))
	$AnimationPlayer.play("Death")
	$Area3D.monitorable = false
	$Area3D.monitoring = false
	$Area3D.input_ray_pickable = false
	piece_ref.dead = true
	$AudioStreamPlayer3D.stop()
	if NetworkManager.is_server:
		GameManager.checkVictory()

func _process(delta: float) -> void:
	if(!moving || piece_ref.dead):
		return
	var angle = (target_position - start_position).normalized()
	global_position = start_position - (angle * (movement_timestamp - NetworkTime.time) * moveSpeed)
	
	if(NetworkManager.is_server):
		for p in GameManager.piece_list:
			if p.id == piece_ref.id:
				continue;
			if p.dead:
				continue;
			if (global_position - p.networked_piece.global_position).length() < 0.25:
				if(p.moving):
					var angle2 = (p.networked_piece.target_position - p.networked_piece.start_position).normalized()
					var dot = angle.dot(angle2)
					NetworkManager.cPrint("collision at angle " + str(dot))
					if dot < -0.9:
						NetworkManager.cPrint("head on " + str(dot))
						kaboom.rpc(piece_ref.id, p.id)
						kaboom(piece_ref.id, p.id)
					elif dot > 0.8:
						NetworkManager.cPrint("chased " + str(dot))
						kill.rpc()
						kill()
					else:
						NetworkManager.cPrint("other " + str(dot))
						var dot_pos1 = angle.dot((p.networked_piece.global_position - global_position).normalized())
						NetworkManager.cPrint("ids " + str(p.id) + ":" + str(piece_ref.id))
						NetworkManager.cPrint("other " + str(dot) + ":" + str(dot_pos1))
						if dot_pos1 < 0.5:
							kill.rpc()
							kill()
						else:
							p.networked_piece.kill.rpc()
							p.networked_piece.kill()
				else:
					p.networked_piece.kill.rpc()
					p.networked_piece.kill()
	
	if (global_position - target_position).length() < 0.04:
		global_position = target_position
		$AudioStreamPlayer3D.stop()
		moving = false
		if NetworkManager.is_server:
			piece_ref.moving = false
			piece_ref.position = piece_ref.target_position
			if piece_ref.type == GamePiece.Type.PAWN:
				if piece_ref.color == 0 && piece_ref.position.y == GameManager.BOARD_HEIGHT - 1:
					transform_piece(GamePiece.Type.QUEEN)
				if piece_ref.color == 1 && piece_ref.position.y == 0:
					transform_piece(GamePiece.Type.QUEEN)
				if piece_ref.color == 2 && piece_ref.position.x == 0:
					transform_piece(GamePiece.Type.QUEEN)
				if piece_ref.color == 3 && piece_ref.position.x == GameManager.BOARD_WIDTH - 1:
					transform_piece(GamePiece.Type.QUEEN)
				
			endMove.rpc(piece_ref.position)

@rpc("authority", "reliable")
func transform_piece(type : GamePiece.Type):
	if (NetworkManager.is_server):
		transform_piece.rpc(type)
	
	
	piece_ref.type = type
	start(Vector3(piece_ref.position.x, 0, piece_ref.position.y))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse : InputEventMouseButton = event
		if mouse.pressed && mouse.button_index == 2:
			GameManager.clearSelectedPieces()

@rpc("reliable")
func moveTo(timestamp, start, speed, position : Vector2i):
	moveSpeed = speed
	movement_timestamp = timestamp
	start_position = start
	piece_ref.moving = true
	piece_ref.target_position = position
	NetworkManager.cPrint("moving " + str(piece_ref.id) + " to " + str(piece_ref.position))
	target_position = Vector3(position.x, 0, position.y)
	if(!piece_ref.dead):
		$AudioStreamPlayer3D.play()
	moving = true

@rpc("reliable")
func endMove(position: Vector2i):
	piece_ref.target_position = position
	piece_ref.position = position
	NetworkManager.cPrint("ending move " + str(piece_ref.id) + " to " + str(piece_ref.position))
	global_position = Vector3(position.x, 0, position.y)
	target_position = Vector3(position.x, 0, position.y)
	$AudioStreamPlayer3D.stop()
	moving = false
	
