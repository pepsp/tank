extends CharacterBody3D

@export var escena_cb: PackedScene
@export var vel_giro_canon: float = 3.6

@onready var punto_disparo: Marker3D = $tank/controller/cannon/cube/PuntoDisparo
@onready var cannon: Node3D = $tank/controller/cannon
@onready var area_3d: Area3D = $PlayerDetection
@onready var shoot_timer: Timer = $ShootTimer
@onready var cooldown_timer: Timer = $CoolDownTimer


var apuntando: bool = false


func _ready() -> void:
	pass
	


func _physics_process(delta: float) -> void:
	if cooldown_timer.is_stopped():
		var overlapping_bodies = area_3d.get_overlapping_bodies()
		for body in overlapping_bodies:
			if body is CharacterBody3D:
				var objetivo: Vector3 = body.global_position
				apuntar(objetivo, delta)
				if shoot_timer.is_stopped():
					shoot_timer.start()
	else:
		return



func apuntar(objetivo: Vector3, delta) -> void:
	var direccion = objetivo - cannon.global_position
	direccion.y = 0
	var angulo_objetivo = atan2(direccion.x, direccion.z)
	
	cannon.rotation.y = lerp_angle(
		cannon.rotation.y,
		angulo_objetivo,
		vel_giro_canon * delta
	)


func disparar() -> void:
	if escena_cb == null:
		return

	var cb = escena_cb.instantiate()
	get_tree().current_scene.add_child(cb)

	cb.global_transform = punto_disparo.global_transform
	cb.disparar(-punto_disparo.global_basis.z)
	cooldown_timer.start()


func _on_shoot_timer_timeout() -> void:
	disparar()
