extends "res://scenes/tank/tank.gd"

@export var escena_cb: PackedScene
@export var vel_giro_canon: float = 4

@onready var punto_disparo: Marker3D = $tank/controller/cannon/cube/PuntoDisparo
@onready var cannon: Node3D = $tank/controller/cannon
@onready var area_3d: Area3D = $PlayerDetection
@onready var cooldown_timer: Timer = $CoolDownTimer
@onready var shoot_timer: Timer = $ShootTimer

@onready var vision_ce: RayCast3D = $tank/controller/cannon/cube/VisionRayCast
@onready var vision_iz: RayCast3D = $tank/controller/cannon/cube/VisionRayCast2
@onready var vision_de: RayCast3D = $tank/controller/cannon/cube/VisionRayCast3



func apuntar(objetivo: Vector3, delta) -> void:
	var direccion = to_local(objetivo)

	direccion.y = 0

	var angulo_objetivo = atan2(direccion.x, direccion.z) + PI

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
