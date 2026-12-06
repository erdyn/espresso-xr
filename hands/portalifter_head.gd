extends CSGCylinder3D

@export var hand_detector: Node
@export var hand: Node3D
@onready var lock_position: Marker3D = $"../EspressoMachine2/LockPosition"
@onready var grind_position: Marker3D = $"../EspressoMachine2/Grinder/portalifterHolderSpace/GrindPosition"
@onready var instruction = $"../../XROrigin3D/XRCamera3D/InstructionsLabel"
@onready var coffee_grinds = $LooseGrinds
@onready var loose_grinds = $TampedGrinds


enum CoffeeState {
	EMPTY,
	GROUND,
	TAMPED,
	LOCKED,
	EXTRACTED
}
var coffee_state: CoffeeState = CoffeeState.GROUND

var grabbed: bool = false
var grab_offset: Transform3D

func _ready() -> void:
	hand_detector.connect("pose_started", _on_pose_started)
	hand_detector.connect("pose_ended", _on_pose_ended)


func _process(_delta: float) -> void:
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
		
func can_tamp() -> bool:
	return coffee_state == CoffeeState.GROUND

func can_lock() -> bool:
	return coffee_state == CoffeeState.TAMPED

func set_tamped() -> void:
	coffee_state = CoffeeState.TAMPED

# Spin portafilter to lock in
func lock_portafilter() -> void:
	var lock_angle_tween = create_tween()
	
	lock_angle_tween.tween_property(
		self,
		"rotation_degrees:y",
		rotation_degrees.y + 45.0,
		1.0
	)
	
func snap_to_lock() -> void:
	
	global_position = lock_position.global_position
	
	# Starting orientation 45 degrees left of marker
	var lock_in_starting_orientation = lock_position.global_rotation_degrees
	lock_in_starting_orientation.y -= 45.0
	
	# Rotate 45 degrees to the left
	global_rotation_degrees = lock_in_starting_orientation

# On entering the insertion area underneath the groundhead
# lock in portafilter
func _on_insert_area_area_entered(area: Area3D) -> void:
	if can_lock():
		await get_tree().create_timer(1.0).timeout
		grabbed = false
		snap_to_lock()
		await get_tree().create_timer(1)
		lock_portafilter()
	else:
		instruction.show_instruction("Tamp coffee grinds first")


func _on_grind_area_area_entered(area: Area3D) -> void:
	grabbed = false
	coffee_grinds.show()
	global_position = grind_position.global_position
	global_rotation_degrees = grind_position.global_rotation_degrees
