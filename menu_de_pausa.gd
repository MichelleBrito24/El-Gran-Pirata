extends CanvasLayer

func _ready() -> void:
	visible = false
	get_tree().paused = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_focus_next"):
		toggle_pause()


func _on_reanudar_pressed() -> void:
	toggle_pause()


func _on_opcion_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")

func toggle_pause():
	var is_paused = get_tree().paused
	get_tree().paused = not is_paused
	visible = not is_paused

func _on_salir_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://menu.tscn")
