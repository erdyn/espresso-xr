extends CSGCylinder3D

@export var hand_detector: Node
@export var hand: Node3D
@onready var lock_position: Marker3D = $"../EspressoMachine2/LockPosition"
@onready var grind_position: Marker3D = $"../EspressoMachine2/Grinder/portalifterHolderSpace/GrindPosition"
@onready var instruction = $"../../XROrigin3D/XRCamera3D/InstructionsLabel"
@onready var loose_grinds = $LooseGrinds
@onready var tamped_grinds = $TampedGrinds

enum CoffeeState {
	EMPTY,
	GROUND,
	TAMPED,
	LOCKED,
	EXTRACTED
}

var coffee_state: CoffeeState = CoffeeState.EMPTY

var grabbed: bool = false
var grab_offset: Transform3D

var busy: bool = false
var in_grinder: bool = false

# Detect grab with hand pose
func _ready() -> void:
	hand_detector.connect("pose_started", _on_pose_started)
	hand_detector.connect("pose_ended", _on_pose_ended)
	set_coffee_state(CoffeeState.EMPTY)

# Move portafilter with grip
func _process(_delta: float) -> void:
	if grabbed:
		global_transform = hand.global_transform * grab_offset

# Grab with fist pose
func _on_pose_started(p_name: String) -> void:
	if busy or coffee_state == CoffeeState.LOCKED:
		return

	if p_name.to_lower() == "fist" and not grabbed:
		for area in $Area3D.get_overlapping_areas():
			if area.is_in_group("finger_tip") and hand.is_ancestor_of(area):
				grab_offset = hand.global_transform.affine_inverse() * global_transform
				grabbed = true
				in_grinder = false
				break

# Ungrab
func _on_pose_ended(p_name: String) -> void:
	if p_name.to_lower() == "fist":
		grabbed = false

func is_filter_empty() -> bool:
	return coffee_state == CoffeeState.EMPTY
	
func is_ground() -> bool:
	return coffee_state == CoffeeState.GROUND

func is_tamped() -> bool:
	return coffee_state == CoffeeState.TAMPED
	
func is_locked() -> bool:
	return coffee_state == CoffeeState.LOCKED

func is_extracted()-> bool:
	return coffee_state == CoffeeState.EXTRACTED

func set_filter_empty() -> void:
	set_coffee_state(CoffeeState.EMPTY)

func set_tamped() -> void:
	set_coffee_state(CoffeeState.TAMPED)

func set_ground() -> void:
	set_coffee_state(CoffeeState.GROUND)
	
func set_locked() -> void:
	set_coffee_state(CoffeeState.LOCKED)

func set_extracted() -> void:
	set_coffee_state(CoffeeState.EXTRACTED)

# Spin portafilter to lock in
func lock_portafilter() -> void:
	# Safeguard
	if busy or not is_tamped():
		return
	
	busy = true
	grabbed = false
	position_portafilter_to_lock()
	await get_tree().create_timer(1.0).timeout
	
	var lock_angle_tween = create_tween()
	
	lock_angle_tween.tween_property(
		self,
		"global_rotation_degrees:y",
		global_rotation_degrees.y + 45.0,
		1.0
	)
	
	await lock_angle_tween.finished
	set_locked()
	busy = false
	
	
func position_portafilter_to_lock() -> void:
	# Starting orientation 45 degrees left of marker
	var lock_in_starting_orientation = lock_position.global_rotation_degrees
	lock_in_starting_orientation.y -= 45.0
	
	global_position = lock_position.global_position
	global_rotation_degrees = lock_in_starting_orientation

# On entering the insertion area underneath the groundhead
func _on_insert_area_area_entered(_area: Area3D) -> void:
	if not grabbed or busy:
		return

	if is_tamped():
		lock_portafilter()
	elif is_filter_empty() or is_ground():
		instruction.show_instruction("Tamp coffee grinds first")


func _on_grind_area_area_entered(_area: Area3D) -> void:
	if not grabbed or busy:
		return

	if is_filter_empty():
		grabbed = false

		global_position = grind_position.global_position
		global_rotation_degrees = grind_position.global_rotation_degrees

		in_grinder = true
		print("Portafilter placed in grinder")
		print("Portafilter busy: ", busy)
		
# Match appearance to coffee state
func update_appearance() -> void:
	match coffee_state:
		CoffeeState.EMPTY:
			loose_grinds.hide()
			tamped_grinds.hide()

		CoffeeState.GROUND:
			loose_grinds.show()
			tamped_grinds.hide()

		CoffeeState.TAMPED, CoffeeState.LOCKED, CoffeeState.EXTRACTED:
			loose_grinds.hide()
			tamped_grinds.show()

func set_coffee_state(new_state: CoffeeState) -> void:
	coffee_state = new_state
	update_appearance()
