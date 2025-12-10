extends CharacterBody2D

const GRAVITY = 16
@onready var edge_checker = $RayCast2D
var current_direction = 1.0 
@export var score_value: int = 10

const speed = 120
func _ready():
	velocity.x = -speed
	$AnimationPlayer.play("Run")
	
func _physics_process(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
	if is_on_floor() and (not edge_checker.is_colliding() or is_on_wall()):
		current_direction *= -1
		edge_checker.target_position.x *= -1
	velocity.x = current_direction * speed
	
	if current_direction > 0: # Si va a la derecha
		$Sprite2D.flip_h = false
	elif current_direction < 0: # Si va a la izquierda
		$Sprite2D.flip_h = true
	
	
	move_and_slide()

var player_in_area: Node2D = null
func _on_damage_timer_timeout() -> void:
	# 1. Solo hacemos daño si el personaje sigue en el área (la referencia no es null)
	if player_in_area != null:
		
		# 2. Llama a la función de daño del personaje
		player_in_area.take_damage()


func _on_area_2d_body_entered(body: CharacterBody2D) -> void:
	if body.name == "Pirate":
		body.take_damage()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Pirate":
		
		# 1. Quita la referencia (ya no está en el área)
		player_in_area = null
		
		# 2. Detiene el temporizador para que no cause más daño
		$DamageTimer.stop()

func die():
	# 1. Intentar encontrar y notificar al jugador para la reducción de cooldown
	# Nota: Requiere que el nodo del jugador esté en el grupo "player".
	var player_node = get_tree().get_first_node_in_group("player")
	if player_node:
		# 2. Llamar a la función del jugador para agregar puntos
		player_node.add_points(score_value)
	if player_node:
		# Llama a la función en el script del jugador, pasando 1.0 segundo de reducción
		if player_node.has_method("apply_cooldown_reduction"):
			player_node.apply_cooldown_reduction(1.0) 
			
	# 2. Desactivar colisiones para que no haga daño mientras desaparece
	set_physics_process(false)
	# Nota: Estás deshabilitando CollisionShape2D dos veces, quizás un error tipográfico
	$AreaCabeza/CollisionShape2D.set_deferred("disabled", true)
	# $AreaCabeza/CollisionShape2D.set_deferred("disabled", true) <-- Línea duplicada
	
	# 3. Eliminar el nodo
	queue_free()

func _on_area_cabeza_body_entered(body: Node2D) -> void:
	if body.name == "Pirate":
		if body.velocity.y > 0:
			body.bounce()
			$AnimationPlayer.play("Death")
			die()
	
