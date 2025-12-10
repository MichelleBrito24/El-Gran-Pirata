extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -470.0
@onready var recharge_timer = $RechargeTimer
@onready var animationplayer=$AnimationPlayer
@onready var sprite2D=$Sprite2D
@onready var invulnerability_timer = $InvulnerabilityTimer
@onready var jumpsound = $Jump
@onready var Bounce =$Bounce
@onready var hit =$Hit
@onready var score_label: Label = $"Barra de vida/ScoreLabel"
@onready var time_label: Label = $"Barra de vida/TimeLabel"
@onready var game_timer: Timer = $GameTimer

@export var projectile_scene: PackedScene
var Heart_list : Array [TextureRect]
var Healt = 5
var is_invulnerable = false
var is_dead = false
var is_attacking = false
# --- Sistema de Puntuación y Tiempo ---
var score: int = 0
const MAX_GAME_TIME: float = 300.0 
# --- Referencias al HUD de Habilidad ---
# Asegúrate de que estos nombres de nodo coincidan con tu escena HUD
@onready var cooldown_bar: TextureProgressBar = $"Barra de vida/BarraDeHabilidad/CooldownBarra"
@onready var charge_icons_container: HBoxContainer = $"Barra de vida/BarraDeHabilidad/ContenedorCargas"
# --- Sistema de Carga/Cooldown ---
const MAX_CHARGES = 3
var charge_icons: Array[TextureRect] = []
@export var empty_charge_texture: Texture2D # Textura del contenedor vacío (negra)
@export var full_charge_texture: Texture2D # Textura de la espada cargada
const BASE_RECHARGE_TIME = 8.0 # Segundos que tarda en recargar una espada
const KILL_REDUCTION = 2.0     # Reducción de tiempo (en segundos) por eliminar a un enemigo
var current_charges = MAX_CHARGES:
	set(value):
		# 1. Corrección: Limitar el valor a 0-3
		current_charges = clamp(value, 0, MAX_CHARGES)
		# 2. Actualizar la UI
		if is_inside_tree():
			update_charge_display()
func _physics_process(delta: float) -> void:

	if not is_on_floor():
		velocity += get_gravity() * delta

	# salto.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jumpsound.play()
	# ataque
	if Input.is_action_just_pressed("attack"):
		attack()
	# Movimiento
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	
	animations(direction)
	if direction == 1:
		sprite2D.flip_h =false
	elif direction == -1:
		sprite2D.flip_h =true
func _process(delta: float) -> void:
	# Si el juego no ha terminado y el timer está corriendo, actualiza el display
	if not is_dead and not game_timer.is_stopped():
		update_time_display()
		
	# Si ya no está en is_on_floor(), no hay que gestionar la gravedad aquí,
	# pero puedes dejarlo en _physics_process si prefieres.
	# ... (Tu código de _physics_process ya tiene el movimiento)
	
	# Si necesitas actualizar la barra de habilidad en _process, déjalo aquí.
	# if current_charges < MAX_CHARGES:
	#	update_charge_display() 
	pass

# NUEVO: Muestra el tiempo restante en formato MM:SS
func update_time_display():
	var time_left = game_timer.time_left
	var minutes = floor(time_left / 60.0)
	var seconds = fmod(time_left, 60.0)
	time_label.text = "%d:%02d" % [minutes, seconds]
func _on_game_timer_timeout() -> void:
	print("¡Tiempo terminado!")
	die()
	
func attack():
	if is_attacking or current_charges <= 0:
		return
	
	current_charges -= 1 # Llama al setter (Actualiza UI: -1 espada)
	
	# Solo inicia el temporizador si no está ya en marcha Y si hay cargas por recargar
	if recharge_timer.is_stopped() and current_charges < MAX_CHARGES:
		recharge_timer.start(BASE_RECHARGE_TIME)
		# Configura la barra inmediatamente al inicio del cooldown
		cooldown_bar.max_value = BASE_RECHARGE_TIME
		cooldown_bar.value = BASE_RECHARGE_TIME
		cooldown_bar.show()
		
	is_attacking = true
	create_projectile()
	animationplayer.play("Attack1")
	await animationplayer.animation_finished
	is_attacking = false
	
# MODIFICADO: Gestión del fin del temporizador
func _on_recharge_timer_timeout() -> void:
	current_charges += 1 # Llama al setter (Actualiza UI: +1 espada)
	
	if current_charges < MAX_CHARGES:
		recharge_timer.start(BASE_RECHARGE_TIME)
		cooldown_bar.max_value = BASE_RECHARGE_TIME
		cooldown_bar.value = BASE_RECHARGE_TIME
	
	else:
		recharge_timer.stop() 
		cooldown_bar.hide()
#proyectil
func create_projectile():
	if projectile_scene == null:
		return
		
	var sword_instance = projectile_scene.instantiate()
	
	# Dirección basada en hacia dónde mira el jugador
	var dir = 1
	if sprite2D.flip_h: dir = -1
	sword_instance.direction = dir
	
	# Posición inicial (ajustada para que no salga del centro exacto)
	var offset_x = 40 # Ajusta este valor en el editor si es necesario
	var spawn_pos = global_position
	spawn_pos.x += dir * offset_x
	sword_instance.global_position = spawn_pos
	
	# Añadir la espada a la escena principal
	get_parent().add_child(sword_instance)
		
func animations(direction):
	var current = animationplayer.current_animation
	if (current == "Hit" or current == "Dead" or current == "Attack1") and animationplayer.is_playing():
		return

	if is_on_floor():
		if direction == 0:	
			animationplayer.play("Idle")
		else:
			animationplayer.play("Run")
	else:
		if velocity.y < 0:
			animationplayer.play("Jump")
		elif velocity.y > 0:
			animationplayer.play("Fall")
			
	if (animationplayer.current_animation == "Hit" or animationplayer.current_animation == "Dead") and animationplayer.is_playing():
		return
	if is_on_floor():
		if direction == 0:	
			animationplayer.play("Idle")
		else:
			animationplayer.play("Run")
			
	else:
		if velocity.y<0:
			animationplayer.play("Jump")
		elif velocity.y>0:
			animationplayer.play("Fall")



func _ready() -> void:
	var Hearts_Parent = $"Barra de vida/BoxContainer"
	for child in Hearts_Parent.get_children():
		if child is TextureRect:
			Heart_list.append(child)
	Update_Heart_Display() # Mostrar la vida inicial

	setup_charge_icons() # Se añade esta llamada
	game_timer.start(MAX_GAME_TIME)
	update_score_display()
	update_time_display()
	game_timer.timeout.connect(_on_game_timer_timeout)

# : Función para actualizar la UI de los iconos de espada y la barra
func update_charge_display():
	# 1. Actualizar Iconos de Espada
	for i in range(MAX_CHARGES):
		if i < current_charges:
			charge_icons[i].texture = full_charge_texture # Espada cargada
		else:
			charge_icons[i].texture = empty_charge_texture # Contenedor vacío
	
	# 2. Gestionar la Barra de Cooldown
	if current_charges < MAX_CHARGES:
		cooldown_bar.max_value = BASE_RECHARGE_TIME
		cooldown_bar.value = recharge_timer.time_left
		cooldown_bar.show() # Mostrar la barra
	else:
		cooldown_bar.hide() # Ocultar la barra si está lleno

#Función para crear los iconos de espada dinámicamente
func setup_charge_icons():
	# Crear y configurar los TextureRects para los iconos de carga
	for i in range(MAX_CHARGES):
		var icon = TextureRect.new()
		# Ajustes de display para que se vean bien
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size = Vector2(48, 48) # Ajusta el tamaño aquí
		charge_icons_container.add_child(icon)
		charge_icons.append(icon)
	# Esto llama al setter y actualiza la UI al valor inicial (3)
	current_charges = MAX_CHARGES
#recibir daño
func take_damage():
	if not is_invulnerable:
		if Healt > 0:
			Healt -= 1
			$AnimationPlayer.play("Hit")
			hit.play()
	is_invulnerable = true
	invulnerability_timer.start() # Inicia el temporizador
	
	Update_Heart_Display() # Actualiza la UI
	if Healt <= 0:
		die()
# NUEVO: Función para actualizar el Label de Puntuación
func update_score_display():
	score_label.text = "SCORE: %d" % score

# NUEVO: Función para agregar puntos (Llamada desde el enemigo)
func add_points(amount: int):
	if is_dead:
		return
		
	score += amount
	update_score_display()
#Muerte
func die():
	if is_dead:
		return
	is_dead = true
	
	# Reproducir animación
	$AnimationPlayer.play("Dead")
	
	# DETENER TODO EL MOVIMIENTO (IMPORTANTE)
	velocity = Vector2.ZERO # Frena en seco (X e Y)
	
	# Desactivar físicas (Esto apaga la gravedad y el movimiento)
	set_physics_process(false) 
	
	$CollisionShape2D.set_deferred("disabled", true) 
	
	# 5. Esperar los 2 segundos
	await $AnimationPlayer.animation_finished
	
	if get_tree():
		get_tree().reload_current_scene()
	
func Update_Heart_Display():
	for i in range(Heart_list.size()):
		Heart_list[i].visible = i < Healt

func _on_invulnerability_timer_timeout() -> void:
	is_invulnerable = false # Desactiva el estado de invulnerabilidad

#rebote
func bounce():
	# Usamos tu variable de salto existente para impulsarlo
	velocity.y = JUMP_VELOCITY
	Bounce.play()

func apply_cooldown_reduction(reduction_amount: float):
	if current_charges >= MAX_CHARGES:
		return # No se puede reducir si ya está lleno.
		
	if not recharge_timer.is_stopped():
		var remaining_time = recharge_timer.time_left
		
		# Calcula el nuevo tiempo restante
		var new_time = max(0.0, remaining_time - reduction_amount)
		
		recharge_timer.stop()
		
		if new_time == 0.0:
			_on_recharge_timer_timeout()
		else:
			# Reiniciar el Timer con el tiempo reducido
			recharge_timer.start(new_time)


func _on_pirate_flag_body_entered(body: Node2D) -> void:
	get_tree().change_scene_to_file("res://Niveles/nivel_1.tscn")


func _on_zona_de_muerte_3_body_entered(body: Node2D) -> void:
	die()


func _on_area_2d_body_entered(body: Node2D) -> void:
	die()


func _on_zona_de_muete_body_entered(body: Node2D) -> void:
	die()


func _on_pirate_flag_2_body_entered(body: Node2D) -> void:
	get_tree().change_scene_to_file("res://Niveles/nivel_2.tscn")
