extends Control


# Called when the node enters the scene tree for the first time.


@onready var boton_principal: VBoxContainer = $"Boton principal"
@onready var opcion: Panel = $Opcion

	
func _ready():
	boton_principal.visible = true
	opcion.visible = false


func _on_inicio_pressed() -> void:
	get_tree().change_scene_to_file("res://Niveles/nivel_1.tscn")


func _on_opciones_pressed() -> void:
	print("Setting pressed")
	boton_principal.visible = false
	opcion.visible = true

func _on_salir_pressed() -> void:
	get_tree().quit()


func _on_atras_Opciones_pressed() -> void:
	_ready()
