extends CSGCylinder3D
# Grouphead

@onready var portafilter = $"../../PortalifterHead"
@onready var cup = $"../../Cup"
@onready var extraction_sound: AudioStreamPlayer3D = $ExtractionSound
@onready var espresso_pour: GPUParticles3D = $EspressoPour
@onready var progress = $"../../EspressoInstructions"
@onready var instruction = $"../../../XROrigin3D/XRCamera3D/InstructionsLabel"

func _on_extract_espresso_value_changed(new_value: bool) -> void:
	if not new_value:
		return

	# Prevent extraction during other actions
	if portafilter.busy or cup.busy:
		instruction.show_instruction("Wait for the current action to finish")
		return

	# Check the portafilter state
	if not portafilter.is_locked():
		portafilter.show_next_instruction()
		return

	# Check cup placement
	if not cup.in_position or cup.grabbed:
		instruction.show_instruction(
			"Place the cup underneath the group head"
		)
		return

	# Prevent filling an already filled cup
	if cup.contains_coffee:
		instruction.show_instruction(
			"The cup already contains coffee"
		)
		return

	print("Extraction started")

	portafilter.busy = true
	cup.busy = true

	instruction.show_instruction(
		"Extracting espresso. Please wait...",
		extraction_sound.stream.get_length()
	)

	extraction_sound.play()

	await get_tree().create_timer(1.5).timeout
	espresso_pour.emitting = true

	await extraction_sound.finished

	espresso_pour.emitting = false
	cup.fill_cup()
	portafilter.set_extracted()

	portafilter.busy = false
	cup.busy = false

	# Update the preparation checklist
	progress.complete_step(4)

	# Educational feedback and completion
	instruction.show_instruction(
		"Espresso successfully prepared!\n\nPressurised hot water extracts flavour and oils\nfrom the coffee grounds.\n\nPinch the cup handle to collect your espresso.",
		12.0
	)

	print("Extraction completed")
