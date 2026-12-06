extends CSGCylinder3D

@export var hand_detector: Node
@export var hand: Node
@onready var tamp_position: Marker3D = $"../PortalifterHead/Marker3D"
@onready var portafilter = $"../PortalifterHead"
@onready var instruction = $"../../XROrigin3D/XRCamera3D/InstructionsLabel"


var grabbed: bool = false
var grab_offset: Transform3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	hand_detector.connect("pose_started", _on_pose_started)
	hand_detector.connect("pose_ended", _on_pose_ended)
	
	
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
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
	grabbed = false
	# Position tamper properly for animation
	await get_tree().create_timer(0.5).timeout
	global_position = tamp_position.global_position
	global_rotation = tamp_position.global_rotation
	
	portafilter.set_tamped()

# User puts tamper on portafilter head
func _on_tamp_area_area_entered(area: Area3D) -> void:
	if not grabbed:
		return
	
	# If coffee grinds are on portafilter
	if portafilter.is_ground():
		tamp()
	elif portafilter.is_tamped():
		instruction.show_instruction("Already tamped. Extract coffee")
	else:
		instruction.show_instruction("Add coffee grounds before tamping")
