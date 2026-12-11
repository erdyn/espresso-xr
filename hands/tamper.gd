extends CSGCylinder3D
# Tamper

@export var hand_detector: Node
@export var hand: Node
@onready var tamp_position: Marker3D = $"../PortalifterHead/Marker3D"
@onready var portafilter = $"../PortalifterHead"
@onready var instruction = $"../../XROrigin3D/XRCamera3D/InstructionsLabel"
@onready var progress = $"../EspressoInstructions"
@onready var tamp_sound: AudioStreamPlayer3D = $TampSound
var grabbed: bool = false
var grab_offset: Transform3D
var busy: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_detector.connect("pose_started", _on_pose_started)
	hand_detector.connect("pose_ended", _on_pose_ended)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if busy:
		return

	if grabbed:
		global_transform = hand.global_transform * grab_offset


func _on_pose_started(p_name: String) -> void:
	if p_name.to_lower() == "fist" and not grabbed:
		for area in $Area3D.get_overlapping_areas():
			if area.is_in_group("finger_tip") and hand.is_ancestor_of(area):
				grab_offset = hand.global_transform.affine_inverse() * global_transform
				grabbed = true
				break
				
func _on_pose_ended(p_name: String) -> void:
	if p_name.to_lower() == "fist":
		grabbed = false
		
func tamp() -> void:
	if busy or portafilter.busy:
		return

	busy = true
	portafilter.busy = true
	grabbed = false
	instruction.show_instruction("Compressing the coffee grounds...")

	var press_position = tamp_position.global_position
	var raised_position = press_position + Vector3(0, 0.03, 0)

	# Smoothly align above the portafilter
	var align_tween = create_tween().set_parallel(true)

	align_tween.tween_property(
		self, "global_position", raised_position, 0.25
	)
	align_tween.tween_property(
		self, "global_rotation", tamp_position.global_rotation, 0.25
	)

	await align_tween.finished

	# Press down into the coffee
	var press_tween = create_tween()
	press_tween.tween_property(
		self, "global_position", press_position, 0.3
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	await press_tween.finished
	tamp_sound.play()
	portafilter.set_tamped()

	# Lift the tamper after compression
	var lift_tween = create_tween()
	lift_tween.tween_property(
		self, "global_position", raised_position, 0.25
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	await lift_tween.finished

	busy = false
	portafilter.busy = false
	progress.complete_step(1)
	instruction.show_instruction(
		"Tamping creates an even coffee bed,\nhelping water flow evenly through\nthe grounds.\n\nInsert the portafilter into the group head.",
		8.0
	)

# User puts tamper on portafilter head
func _on_tamp_area_area_entered(area: Area3D) -> void:
	if busy or not grabbed:
		return

	if portafilter.busy:
		instruction.show_instruction("Wait for the current action to finish")
		return

	if portafilter.is_ground():
		tamp()

	elif portafilter.is_tamped():
		instruction.show_instruction("Already tamped. Insert the portafilter into the group head")

	elif portafilter.is_locked():
		instruction.show_instruction("The portafilter is already locked")

	elif portafilter.is_extracted():
		instruction.show_instruction("These coffee grounds have already been used")

	else:
		instruction.show_instruction("Add coffee grounds before tamping")
