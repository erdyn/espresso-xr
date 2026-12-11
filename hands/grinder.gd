extends CSGBox3D
# Grinder

@onready var portafilter = $"../../PortalifterHead"
@onready var grinding_sound: AudioStreamPlayer3D = $GrindingSound
@onready var instruction = $"../../../XROrigin3D/XRCamera3D/InstructionsLabel"
@onready var progress = $"../../EspressoInstructions"
@onready var button_click: AudioStreamPlayer3D = $"../GrindCoffee/ButtonClickSound"

func _on_grind_coffee_value_changed(new_value: bool) -> void:
	if not new_value:
		return

	if not portafilter.in_grinder:
		instruction.show_instruction("Place the portafilter in the grinder first")
		return

	if portafilter.busy:
		instruction.show_instruction("Grinding is in progress. Please wait")
		return

	if not portafilter.is_filter_empty():
		portafilter.show_next_instruction()
		return
	
	button_click.play()
	print("Grinding started")

	portafilter.busy = true
	instruction.show_instruction("Grinding coffee. Please wait...")

	grinding_sound.play()
	await grinding_sound.finished

	portafilter.set_ground()
	portafilter.busy = false

	progress.complete_step(0)

	instruction.show_instruction(
		"Grinding increases the coffee's surface area for better\n
		flavour extraction. Tamp the grounds next.",
		8.0
	)

	print("Grinding completed")
