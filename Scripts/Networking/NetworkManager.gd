extends Node

const DEFAULT_PORT = 7777

var SCENE_MULTIPLAYER : Node3D

var is_server : bool = false
var connected_to_server : bool = false
var networking : bool = false
var nickname : String = "PLAYER"

@export var playerList : Array[LocalPlayer] = []

var SERVER_UI_PREFAB = load("res://Scenes/ServerUI.tscn")
var SERVER_UI : Node3D 

var CURRENT_COLOR = 0

func _ready():
	NetworkTime.on_tick.connect(_tick)
	multiplayer.peer_connected.connect(_peer_connected)
	multiplayer.peer_disconnected.connect(_peer_disconnected)
	multiplayer.server_disconnected.connect(_server_disconnected)
	multiplayer.connection_failed.connect(_connection_failed)
	multiplayer.connected_to_server.connect(_connected_to_server)
	pass
	
func host(port : int):
	if(connected_to_server):
		print("WON'T JOIN A SERVER WHILE CURRENTLY CONNECTED")
		return
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(port);
	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		print("FAILED TO START SERVER")
	else:
		is_server = true
		print("STARTED A SERVER")
		multiplayer.multiplayer_peer = peer;
		networking = true
		GameManager.start()
		connect_player(multiplayer.multiplayer_peer.get_unique_id())
		SCENE_MULTIPLAYER = load("res://Scenes/Multiplayer.tscn").instantiate()
		get_tree().root.add_child(SCENE_MULTIPLAYER)
		var server_ui = SERVER_UI_PREFAB.instantiate()
		add_child(server_ui)
		return
		
func join(ip,port : int,nick="PLAYER"):
	nick = nickname
	if(connected_to_server):
		print("WON'T JOIN A SERVER WHILE CURRENTLY CONNECTED")
		return
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(ip,port)
	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		print("FAILED TO START CLIENT")
		return
	else:
		print("JOINED " + ip + ":" + str(port))
		multiplayer.multiplayer_peer = peer
		networking = true

func connect_player(id):
	var player = LocalPlayer.new()
	player.networkId = id
	if(id == multiplayer.get_unique_id()):
		GameManager.player = player
	playerList.push_back(player)
	player.spawnObject()
	return player

func disconnect_player(id):
	var step = 0
	for p in playerList:
		if(p.networkId == id):
			if(p.playerObject != null):
				p.playerObject.queue_free()
			playerList.remove_at(step)
			break
		step+=1

func cPrint(value):
	print(str(multiplayer.multiplayer_peer.get_unique_id()) + " - " + value)

func _peer_connected(id):
	cPrint("PEER CONNECTED " + str(id))
	if(id == 1):
		connected_to_server = true
	
	if(is_server):
		var player = connect_player(id)
		player.color = CURRENT_COLOR
		CURRENT_COLOR += 1
		sendPlayerColor.rpc_id(id, player.color)
	else:
		connect_player(id)
		#SCENE_MULTIPLAYER.updatePlayerCount.rpc(game.players.size())
		#settings_scene.setPlayerCount(game.players.size())
	
	SCENE_MULTIPLAYER.setHorses(playerList.size() - 1)
	pass

func _peer_disconnected(id):
	print("PEER DISCONNECTED " + str(id))
	if(id == 1):
		connected_to_server = false
		return
	if(is_multiplayer_authority()):
		disconnect_player(id)
		#syncTable()
		#syncHands()
		#settings_scene.setPlayerCount(playerList.size())
	pass
	
func _server_disconnected():
	print("SERVER DISCONNECTED")
	networking = false
	multiplayer.multiplayer_peer = null
	connected_to_server = false
	if(SCENE_MULTIPLAYER != null):
		SCENE_MULTIPLAYER.queue_free()
	if(SERVER_UI != null):
		SERVER_UI.queue_free() 
	
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()
	pass
	
func _connection_failed():
	print("CONNECTION FAILED")
	networking = false
	connected_to_server = false
	if(SCENE_MULTIPLAYER != null):
		SCENE_MULTIPLAYER.queue_free()
	if(SERVER_UI != null):
		SERVER_UI.queue_free() 
	pass


func _connected_to_server():
	print("CONNECTED TO SERVER")
	networking = true
	connected_to_server = true
	
	connect_player(multiplayer.multiplayer_peer.get_unique_id())
	SCENE_MULTIPLAYER = load("res://Scenes/Multiplayer.tscn").instantiate()
	get_tree().root.add_child(SCENE_MULTIPLAYER)

func _tick(delta, _ticklol) -> void:
	if(!is_server):
		return
	for p in playerList:
		if p.networkId == 1:
			continue
		p.mana += delta * 5
		p.mana = clamp(p.mana, 0, 100)
		setMana.rpc_id(p.networkId, p.mana)
	
@rpc("unreliable_ordered")
func setMana(mana):
	GameManager.player.mana = mana
	SCENE_MULTIPLAYER.set_mana(mana)
		

@rpc("reliable")
func reset():
	if(is_server):
		GameManager.start()
		GameManager.generateLocalPieces()
		reset.rpc()
		return
	GameManager.piece_list = []
	for p in GameManager.piece_holder.get_children():
		p.queue_free()
	GameManager.requestSpawnPieces.rpc_id(1)
	GameManager.clearSelectedPieces()
	
@rpc("reliable")
func sendPlayerColor(color: int):
	GameManager.player.color = color
	GameManager.camera.rotation.y = PI * (1 + color)
	for p in GameManager.piece_holder.get_children():
		p.lockPiece()
