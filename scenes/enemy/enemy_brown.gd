extends "res://scenes/enemy/enemy.gd"



func _physics_process(delta: float) -> void:
	play_cannon_sounds(delta)
	if not cooldown_timer.is_stopped():
		return

	var overlapping_bodies = area_3d.get_overlapping_bodies()

	for body in overlapping_bodies:
		if body is CharacterBody3D:
			var objetivo: Vector3 = body.global_position
			apuntar(objetivo, delta)

			var detectado = (
				vision_ce.get_collider() == body
				or vision_iz.get_collider() == body
				or vision_de.get_collider() == body
			)
			if !detectado:
				shoot_timer.stop()
				return
			if detectado and shoot_timer.is_stopped():
				shoot_timer.start()
