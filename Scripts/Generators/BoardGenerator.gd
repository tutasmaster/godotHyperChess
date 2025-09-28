extends Node3D
@export var WIDTH : int = 8
@export var HEIGHT : int = 8

var TILE_WHITE = load("res://Assets/Materials/TileWhite.tres")
var TILE_BLACK = load("res://Assets/Materials/TileBlack.tres")
@onready var TILE_PREFAB : PackedScene = load("res://Prefabs/Tile.tscn")

var tiles : Array[Array] = []

func getTileAt(pos: Vector2i) -> Node3D:
	if(pos.x < 0 || pos.y < 0 || pos.x >= WIDTH || pos.y >= HEIGHT):
		return null
	return tiles[pos.y][pos.x]
	
func clearHighlights():
	for i in tiles:
		for j in i:
			j.highlighted = false
			j.applyColor()

func generate():
	tiles = []
	for y in range(HEIGHT):
		var row : Array[Node3D] = []
		for x in range(WIDTH):
			var new_tile : MeshInstance3D = TILE_PREFAB.instantiate()
			var tile_val = (x + y) % 2
			new_tile.color = tile_val
			new_tile.pos = Vector2i(x, y)
			add_child(new_tile)
			new_tile.global_position = Vector3(x, 0, y)
			row.push_back(new_tile)
		tiles.push_back(row)

func _ready() -> void:
	GameManager.board = self
	generate()
