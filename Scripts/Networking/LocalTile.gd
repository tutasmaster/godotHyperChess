extends MeshInstance3D

var TILE_BLACK = load("res://Assets/Materials/TileBlack.tres")
var TILE_WHITE = load("res://Assets/Materials/TileWhite.tres")
var TILE_SELECTED = load("res://Assets/Materials/TileSelected.tres")
var TILE_HIGHLIGHT = load("res://Assets/Materials/TileHighlight.tres")

var colors = [TILE_WHITE, TILE_BLACK]
var color = 0

var highlighted = false

var pos : Vector2i = Vector2(0,0)

func _ready():
	applyColor()

func applyColor():
	set_surface_override_material(0, colors[color])

func _on_area_3d_mouse_entered() -> void:
	set_surface_override_material(0, TILE_SELECTED)

func _on_area_3d_mouse_exited() -> void:
	if(!highlighted):
		applyColor()
	else:
		highlight()

func highlight():
	set_surface_override_material(0, TILE_HIGHLIGHT)

func _on_area_3d_input_event(camera: Node, event: InputEvent, event_position: Vector3, normal: Vector3, shape_idx: int) -> void:
	if event is InputEventMouseButton:
		var mouse : InputEventMouseButton = event
		if (event.button_index == 1 && event.pressed):
			if GameManager.selected_piece && highlighted:
				NetworkManager.cPrint("tried to move a piece")
				GameManager.player.playerObject.movePiece.rpc_id(1,GameManager.selected_piece.piece_ref.id, pos)
				GameManager.selected_piece.applyPlayerColor(GameManager.selected_piece.color)
				GameManager.clearSelectedPieces()
