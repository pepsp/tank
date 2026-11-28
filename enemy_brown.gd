extends "res://scenes/enemy.gd"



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
