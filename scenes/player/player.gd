
extends "res://scenes/tank/tank.gd"

@export var escena_cb: PackedScene
@onready var punto_disparo: Marker3D = $tank/controller/cannon/cube/PuntoDisparo
@onready var shots_timer = $ShotsTimer
@onready var movement_timer = $MovementTimer
@onready var raycast_colision = $tank/controller/cannon/cube/RayCast3D
@export var max_cbs = 5
var active_cbs := 0



@export var vel_giro: float = 9.1
@export var vel_giro_canon: float = 8.5
@export var velocidad: float = 4.2

@onready var cannon: Node3D = $tank/controller/cannon
@onready var body2: Node3D = $tank/controller/body2
@onready var collision: CollisionShape3D = $CollisionShape3D_CB


func _process(delta: float) -> void:
	_apuntar_canon(delta)
	if Input.is_action_just_pressed("shoot") and shots_timer.is_stopped():
		disparar()
		shots_timer.start()

func _physics_process(delta: float) -> void:
	if movement_timer.is_stopped():
		_mover_tanque(delta)
		move_and_slide()

func _apuntar_canon(delta: float) -> void:
	var camara := get_viewport().get_camera_3d()
	if camara == null:
		return

	var mouse_pos := get_viewport().get_mouse_position()
	var origen := camara.project_ray_origin(mouse_pos)
	var dir := camara.project_ray_normal(mouse_pos)

	# Plano horizontal a la altura del cañón
	var plano := Plane(Vector3.UP, cannon.global_position.y)
	var punto = plano.intersects_ray(origen, dir)
	if punto == null:
		return

	var hacia_mouse: Vector3 = punto - cannon.global_position
	hacia_mouse.y = 0.0

	# Zona muerta: mouse casi encima del cañón
	if hacia_mouse.length() < 0.3:
		return

	# Frente del cañón = -Z
	var angulo_global := atan2(-hacia_mouse.x, -hacia_mouse.z)
	cannon.global_rotation.y = lerp_angle(cannon.global_rotation.y, angulo_global, vel_giro_canon * delta)

func _mover_tanque(delta: float) -> void:
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction := Vector3(input_dir.x, 0, input_dir.y).normalized()

	if direction:
		var rot_actual: float = body2.rotation.y
		var angulo_cuerpo: float = atan2(-direction.x, -direction.z)
		var diferencia: float = wrapf(angulo_cuerpo - rot_actual, -PI, PI)
		var velocidad_final: float = velocidad

		# Si el giro es mayor a 90°, el tanque va en reversa en vez de girar
		if abs(diferencia) > PI / 2:
			if diferencia > 0:
				angulo_cuerpo = rot_actual + (diferencia - PI)
			else:
				angulo_cuerpo = rot_actual + (diferencia + PI)
			velocidad_final = velocidad * 0.8

		velocity.x = direction.x * velocidad_final
		velocity.z = direction.z * velocidad_final
		body2.rotation.y = lerp_angle(rot_actual, angulo_cuerpo, vel_giro * delta)
		collision.global_rotation.y = body2.global_rotation.y
	else:
		velocity.x = move_toward(velocity.x, 0, velocidad)
		velocity.z = move_toward(velocity.z, 0, velocidad)

func disparar():
	if active_cbs >= max_cbs:
		return
	raycast_colision.force_raycast_update()
	if raycast_colision.is_colliding():
		return
		
	var cb = escena_cb.instantiate()
	get_tree().current_scene.add_child(cb)
	cb.global_transform = punto_disparo.global_transform
	cb.disparar(-punto_disparo.global_basis.z)
	active_cbs += 1
	cb.tree_exiting.connect(_on_cb_destroyed)
	movement_timer.start()
	
func _on_cb_destroyed() -> void:
	active_cbs -= 1
	
	
	
