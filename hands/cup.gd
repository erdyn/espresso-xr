extends CSGSphere3D
# Cup

@export var hand_detector: Node
@export var hand: Node3D

@onready var handle_grab_area: Area3D = $Handle/handleGrapArea
@onready var cup_position: Marker3D = $"../EspressoMachine2/CupPosition"
@onready var coffee_liquid = $coffeeLiquid
@onready var progress = $"../EspressoInstructions"
@onready var instruction = $"../../XROrigin3D/XRCamera3D/InstructionsLabel"
@onready var spill_sound: AudioStreamPlayer3D = $SpillSound
var contains_coffee: bool = false

var grabbed: bool = false
var grab_offset: Transform3D
var in_position: bool = false
var busy: bool = false


func _ready() -> void:
	hand_detector.connect("pose_started", _on_pose_started)
	hand_detector.connect("pose_ended", _on_pose_ended)
	coffee_liquid.hide()


func _process(_delta: float) -> void:
	if grabbed:
		global_transform = hand.global_transform * grab_offset

	# Dot product: cup's upward direction aligns with the world's upward direction.
	# -0.3: if cup is tilted 107 degrees
	if contains_coffee:
		if global_transform.basis.y.normalized().dot(Vector3.UP) < -0.3:
			empty_cup()

func _on_pose_started(p_name: String) -> void:
	if grabbed:
		return

	for area in handle_grab_area.get_overlapping_areas():
		if area.is_in_group("finger_tip") and hand.is_ancestor_of(area):

			# Correct an incorrect grabbing gesture
			if p_name.to_lower() == "fist":
				instruction.show_instruction("Use a pinch gesture to pick up the cup")
				return

			if p_name.to_lower() != "index pinch":
				return

			# Prevent pickup during extraction
			if busy:
				instruction.show_instruction("Wait until extraction is complete")
				return

			grab_offset = hand.global_transform.affine_inverse() * global_transform
			grabbed = true
			in_position = false

			if not contains_coffee:
				progress.uncomplete_step(3)
				instruction.show_instruction("Place the cup underneath the group head")
			else:
				instruction.show_instruction("Enjoy your espresso!")

			print("Cup grabbed")
			break


func _on_pose_ended(p_name: String) -> void:
	if p_name.to_lower() == "index pinch":
		grabbed = false


func _on_cup_placement_area_area_entered(area: Area3D) -> void:
	if not grabbed or busy:
		return

	if area != handle_grab_area:
		return

	grabbed = false

	global_position = cup_position.global_position
	global_rotation_degrees = cup_position.global_rotation_degrees

	in_position = true
	progress.complete_step(3)

	if not contains_coffee:
		instruction.show_instruction(
			"Cup positioned correctly!\n\nOnce the portafilter is locked, press Extract.",
			6.0
		)

	print("Cup placed")


func fill_cup() -> void:
	coffee_liquid.show()
	contains_coffee = true
	
func empty_cup() -> void:
	spill_sound.play()
	coffee_liquid.hide()
	contains_coffee = false

	instruction.show_instruction("Cup emptied")

	progress.check_reset()
