extends CSGCylinder3D
# Grouphead

@onready var portafilter = $"../../PortalifterHead"
@onready var cup = $"../../Cup"
@onready var extraction_sound: AudioStreamPlayer3D = $ExtractionSound
@onready var espresso_pour: GPUParticles3D = $EspressoPour

func _on_extract_espresso_value_changed(new_value: bool) -> void:
	if not new_value:
		return

	if not portafilter.is_locked():
		print("ERROR: Portafilter is not locked")
		return

	if not cup.in_position or cup.grabbed:
		print("ERROR: Cup is not in position")
		return
	
	if cup.contains_coffee:
		print("ERROR: Cup already contains coffee")
		return

	if portafilter.busy or cup.busy:
		return

	print("Extraction started")

	portafilter.busy = true
	cup.busy = true
	extraction_sound.play()
	await get_tree().create_timer(1.5).timeout
	espresso_pour.emitting = true
	await extraction_sound.finished
	cup.fill_cup()
	espresso_pour.emitting = false
	portafilter.set_extracted()

	portafilter.busy = false
	cup.busy = false

	print("Extraction completed")
