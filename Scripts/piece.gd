class_name Piece extends Area2D

var scrapTexture = preload("res://Assets/Pieces/scrap.png")
var missileTexture = preload("res://Assets/Pieces/missile.png")

@export var type = pieceType.SCRAP

enum pieceType {SCRAP, MISSILE}
signal grabbed(piece : Piece)

# Called when the node enters the scene tree for the first time.
func _ready():
	match type:
		pieceType.SCRAP:
			$Sprite.texture = scrapTexture
		pieceType.MISSILE:
			$Sprite.texture = missileTexture

func _on_body_entered(body):
	if body is Player:
		emit_signal("grabbed", self)
