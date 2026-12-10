extends CSGBox3D
# Grinder

@onready var portafilter = $"../../PortalifterHead"
@onready var grinding_sound: AudioStreamPlayer3D = $GrindingSound

func _on_grind_coffee_value_changed(new_value: bool) -> void:
	print("Grinder signal received: ", new_value)

	if not new_value:
		return

	if not portafilter.in_grinder:
		print("ERROR: Portafilter not in grinder")
		return

	if not portafilter.is_filter_empty():
		print("ERROR: Portafilter is not empty")
		return

	if portafilter.busy:
		print("ERROR: Portafilter is busy")
		return

	print("Grinding started")

	portafilter.busy = true
	grinding_sound.play()

	await grinding_sound.finished
	portafilter.set_ground()
	portafilter.busy = false

	print("Grinding completed")
