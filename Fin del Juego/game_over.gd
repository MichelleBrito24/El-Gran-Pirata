extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$"Centro/Game Over".text = "[center][wave]GAME OVER SCORE: %s [/wave][/center]" % Main.score
	Main.score = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_timer_timeout() -> void:
	pass # Replace with function body.
