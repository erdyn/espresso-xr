extends CSGCylinder3D

@onready var portafilter = $"../../PortalifterHead"
@onready var cup = $"../../Cup"
@onready var extraction_sound: AudioStreamPlayer3D = $ExtractionSound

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
	await extraction_sound.finished
	portafilter.set_ground()
	portafilter.set_extracted()
	cup.fill_cup()

	portafilter.busy = false
	cup.busy = false
	

	
	print("Extraction completed")
