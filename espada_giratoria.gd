extends Area2D

# 1. Asegúrate de que esta velocidad sea un número ALTO.
const SPEED = 400

# 2. Esta variable DEBE existir, la asigna el jugador.
var direction = 1 

@onready var sprite_2d = $Sprite2D


func _ready():

	# Establece la orientación inicial del sprite
	if direction == -1:
		sprite_2d.flip_h = true
	
	# Conexión para limpiar la escena
	if has_node("VisibleOnScreenNotifier2D"):
		$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)

func _physics_process(delta): 
	# La clave del movimiento: Usa la dirección y la velocidad para calcular el desplazamiento.
	var movement = Vector2(direction * SPEED * delta, 0)
	
	# Aplicar el movimiento directamente a la posición global
	global_position += movement
	
	# DEBUG: Comprueba si la posición X está cambiando en la consola
	# ¡Descomenta esta línea si aún no ves el movimiento!
	# print("DEBUG POSICION X:", global_position.x)
	
	# Voltear el sprite continuamente (por si acaso)
	if direction == -1:
		sprite_2d.flip_h = true
	else:
		sprite_2d.flip_h = false


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
	queue_free()
