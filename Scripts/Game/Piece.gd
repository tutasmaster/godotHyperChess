class_name GamePiece

var owner : int = 0 #0 - Server, players = WHATEVER

enum Type {
	KING,
	QUEEN,
	ROOK,
	BISHOP,
	KNIGHT,
	PAWN
}

var position : Vector2i = Vector2(0,0)
var target_position : Vector2i = Vector2(0,0)
var moving : bool = false
var type : Type = Type.KING
var color : int = 0
var networked_piece : LocalPiece

var dead : bool = false

var id = 0

func _init(_id: int, _type: Type, _position : Vector2i, _color : int = 0):
	self.id = _id
	self.type = _type
	self.position = _position
	self.color = _color
