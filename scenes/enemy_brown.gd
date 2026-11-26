extends CharacterBody3D

@export var escena_cb: PackedScene
@export var vel_giro_canon: float = 3.2
@export var tolerancia_apuntado: float = 0.05

@onready var punto_disparo: Marker3D = $tank/controller/cannon/cube/PuntoDisparo
@onready var cannon: Node3D = $tank/controller/cannon
@onready var area_3d: Area3D = $PlayerDetection
@onready var detect_timer: Timer = $DetectTimer
@onready var cooldown_timer: Timer = $CooldownTimer

var objetivo: CharacterBody3D = null
var posicion_objetivo: Vector3
var apuntando: bool = false


func _ready() -> void:
	detect_timer.start()


func _physics_process(delta: float) -> void:
	if apuntando:
		apuntar(delta)


func get_jugador() -> CharacterBody3D:
	for body in area_3d.get_overlapping_bodies():
		if body != self and body.is_in_group("players"):
			return body
	return null


func apuntar(delta: float) -> void:
	var direccion = posicion_objetivo - cannon.global_position
	direccion.y = 0

	if direccion.length_squared() < 0.001:
		return

	var angulo_objetivo = atan2(-direccion.x, -direccion.z)

	cannon.global_rotation.y = lerp_angle(
		cannon.global_rotation.y,
		angulo_objetivo,
		vel_giro_canon * delta
	)

	if absf(angle_difference(
		cannon.global_rotation.y,
		angulo_objetivo
	)) < tolerancia_apuntado:

		apuntando = false
		disparar()
		cooldown_timer.start()


func disparar() -> void:
	if escena_cb == null:
		return

	var cb = escena_cb.instantiate()
	get_tree().current_scene.add_child(cb)

	cb.global_transform = punto_disparo.global_transform
	cb.disparar(-punto_disparo.global_basis.z)


func _on_cooldown_timer_timeout() -> void:
	objetivo = get_jugador()

	if objetivo != null:
		posicion_objetivo = objetivo.global_position

	apuntando = true



func _on_detect_timer_timeout() -> void:
	objetivo = get_jugador()
	if objetivo != null:
		posicion_objetivo = objetivo.global_position
		detect_timer.stop()
		apuntando = true
