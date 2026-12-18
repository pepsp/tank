extends CharacterBody3D
class_name Tank

@onready var cannon_isrotating := false
@onready var cannon_SFX = $cannonSFX
@onready var cannon: Node3D = $tank/controller/cannon
@onready var body2: Node3D = $tank/controller/body2
@onready var collision: CollisionShape3D = $CollisionShape3D_CB
@onready var rotacion_anterior : float = 0.0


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
