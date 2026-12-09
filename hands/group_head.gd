extends CSGCylinder3D

@onready var portafilter = $"../../PortalifterHead"
@onready var cup = $"../../Cup"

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

	await get_tree().create_timer(5.0).timeout
	cup.fill_cup()
	portafilter.set_extracted()

	portafilter.busy = false
	cup.busy = false
	

	
	print("Extraction completed")
