class_name LocalPlayer
extends Node3D

var PLAYER_OBJECT : PackedScene = load("res://Prefabs/PlayerObject.tscn")

var networkId : int = 0
var playerObject : Node
var color : int = -1
var mana : float = 100
var loss : float = false

func spawnObject():
	var object = PLAYER_OBJECT.instantiate()
	object.name = str(networkId)
	object.set_multiplayer_authority(networkId)
	playerObject = object
	NetworkManager.add_child(object)
