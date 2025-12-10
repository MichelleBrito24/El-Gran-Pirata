extends CharacterBody2D

@onready var camera : Camera2D = get_tree().get_first_node_in_group("camera")

const SPEED = 300.0
@onready var edge_checker = $RayCast2D
const JUMP_VELOCITY = -400.0
@export var score_value: int = 10


const speed = 120
const Gravedad = 98
func _ready():
	velocity.x = -speed
	$AnimationPlayer.play("Run")
	
func _physics_process(delta):
	velocity.y += Gravedad
	
	if is_on_wall():
		if !$Sprite2D.flip_h:
			velocity.x = speed
		else:
			velocity.x = -speed
			
	if velocity.x < 0:
		$Sprite2D.flip_h = false
	elif velocity.x > 0:
		$Sprite2D.flip_h = true
		
	move_and_slide()


var player_in_area: Node2D = null
func _on_damage_timer_timeout() -> void:
		# 1. Solo hacemos daño si el personaje sigue en el área (la referencia no es null)
	if player_in_area != null:
		
		# 2. Llama a la función de daño del personaje
		player_in_area.take_damage()
func _on_attack_hitbox_body_entered(body: Node2D) -> void:
	if body.name == "Pirate":
		body.take_damage()


func _on_attack_hitbox_body_exited(body: Node2D) -> void:
	if body.name == "Pirate":
		# 1. Quita la referencia (ya no está en el área)
		player_in_area = null
		# 2. Detiene el temporizador para que no cause más daño
		$DamageTimer.stop()

func die():
	
	var player_node = get_tree().get_first_node_in_group("player")
	if player_node:
		# 2. Llamar a la función del jugador para agregar puntos
		player_node.add_points(score_value)
	# Desactiva colisiones para que no haga daño mientras desaparece
	set_physics_process(false)
	$AreaCabeza/CollisionShape2D.set_deferred("disabled", true) 
	$AreaCabeza/CollisionShape2D.set_deferred("disabled", true)
	queue_free()

func _on_area_cabeza_body_entered(body: Node2D) -> void:
	if body.name == "Pirate":
		if body.velocity.y > 0:
			body.bounce()
			$AnimationPlayer.play("Dead Hit")
			die()
	
