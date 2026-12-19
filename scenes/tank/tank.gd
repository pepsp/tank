extends CharacterBody3D
class_name Tank

@onready var cannon_isrotating := false
@onready var is_moving := false
@onready var cannon_SFX = $cannonSFX
@onready var move_SFX = $movingSFX
@onready var cannon: Node3D = $tank/controller/cannon
@onready var body2: Node3D = $tank/controller/body2
@onready var collision: CollisionShape3D = $CollisionShape3D_CB
@onready var rotacion_anterior : float = 0.0
@onready var shoot_SFX = $shootSFX
@export var escena_cb: PackedScene
@onready var punto_disparo: Marker3D = $tank/controller/cannon/cube/PuntoDisparo
@export var max_cbs = 5
var active_cbs := 0



func die():
	queue_free()

func play_cannon_sounds(delta):
	var velocidad_rotacion: float = absf(
		wrapf(cannon.global_rotation.y - rotacion_anterior, -PI, PI)
		) / delta


	rotacion_anterior = cannon.global_rotation.y
	cannon_isrotating = velocidad_rotacion > 0.05

	if cannon_isrotating:
		if not cannon_SFX.playing:
			cannon_SFX.play()

		var intensidad: float = clampf(velocidad_rotacion / 3.0, 0.0, 1.0)

		cannon_SFX.pitch_scale = lerpf(0.9, 1.3, intensidad)
		cannon_SFX.volume_db = lerpf(0.0, 3.0, intensidad)
	else:
		if cannon_SFX.playing:
			cannon_SFX.stop()

func play_move_sounds(delta):
	if is_moving:
		if not move_SFX.playing:
			move_SFX.play()
			
		move_SFX.pitch_scale = lerp(move_SFX.pitch_scale, 1.15, delta * 2)
	else:
		move_SFX.pitch_scale = lerp(move_SFX.pitch_scale, 1.0, delta * 20)
		
		if move_SFX.pitch_scale <= 1.01:
			move_SFX.pitch_scale = 1.0
			move_SFX.stop()

func play_shoot_sounds():
	shoot_SFX.pitch_scale = randf_range(1.0,1.8)
	shoot_SFX.play()
	

func disparar():
	
	if active_cbs >= max_cbs:
		return
		
	var cb = escena_cb.instantiate()
	get_tree().current_scene.add_child(cb)
	cb.global_transform = punto_disparo.global_transform
	cb.disparar(-punto_disparo.global_basis.z)
	active_cbs += 1
	cb.tree_exiting.connect(_on_cb_destroyed)
	play_shoot_sounds()

func _on_cb_destroyed() -> void:
	active_cbs -= 1
	
