extends "res://scenes/tank/tank.gd"

@export var vel_giro_canon: float = 2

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





func _on_shoot_timer_timeout() -> void:
	disparar()
