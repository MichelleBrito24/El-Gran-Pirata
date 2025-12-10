extends Camera2D

@onready var pirate: Node2D = get_parent().get_node("Pirate")

func _ready() -> void:
	make_current() # Activar esta cámara

func _process(delta: float) -> void:
	if pirate:
		global_position.x = pirate.global_position.x
