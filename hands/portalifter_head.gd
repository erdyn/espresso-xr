extends CSGCylinder3D
# Portafilter

@export var hand_detector: Node
@export var hand: Node3D
@onready var lock_position: Marker3D = $"../EspressoMachine2/LockPosition"
@onready var grind_position: Marker3D = $"../EspressoMachine2/Grinder/portalifterHolderSpace/GrindPosition"
@onready var instruction = $"../../XROrigin3D/XRCamera3D/InstructionsLabel"
@onready var loose_grinds = $LooseGrinds
@onready var tamped_grinds = $TampedGrinds
@onready var progress = $"../EspressoInstructions"
@onready var empty_plop_sound: AudioStreamPlayer3D = $EmptySound
@onready var lock_in_sound: AudioStreamPlayer3D = $"../EspressoMachine2/GroupHead/AttachPortafilterSound"
@onready var place_filter_sound: AudioStreamPlayer3D = $"../EspressoMachine2/Grinder/portalifterHolder/PlacePortafilterSound"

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

var previous_position: Vector3
var shake_threshold: float = 0.6

# Detect grab with hand pose
func _ready() -> void:
	hand_detector.connect("pose_started", _on_pose_started)
	hand_detector.connect("pose_ended", _on_pose_ended)
	set_coffee_state(CoffeeState.EMPTY)

# Move portafilter with grip, or empty it
func _process(delta: float) -> void:
	if grabbed:
		global_transform = hand.global_transform * grab_offset

		var movement_speed = global_position.distance_to(previous_position) / delta
		previous_position = global_position

		if is_extracted():
			var upside_down = global_transform.basis.y.normalized().dot(Vector3.UP) < -0.7

			if upside_down and movement_speed > shake_threshold:
				empty_portafilter()

# Grab with fist pose
func _on_pose_started(p_name: String) -> void:
	if p_name.to_lower() != "fist" or grabbed:
		return

	for area in $Area3D.get_overlapping_areas():
		if area.is_in_group("finger_tip") and hand.is_ancestor_of(area):
			if busy:
				instruction.show_instruction("Please wait for the current action to finish")
				return
			if is_locked():
				instruction.show_instruction("Portafilter is locked. Complete extraction first")
				return
			grab_offset = hand.global_transform.affine_inverse() * global_transform
			grabbed = true
			previous_position = global_position
			in_grinder = false
			
			show_next_instruction()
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
	instruction.show_instruction("Securing the portafilter...")
	position_portafilter_to_lock()
	await get_tree().create_timer(0.4).timeout
	
	lock_in_sound.play()
	var lock_angle_tween = create_tween()
	
	lock_angle_tween.tween_property(
		self,
		"global_rotation_degrees:y",
		global_rotation_degrees.y + 45.0,
		0.9
	)
	
	await lock_angle_tween.finished
	set_locked()
	busy = false
	progress.complete_step(2)
	show_next_instruction()
	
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
	else:
		show_next_instruction()


func _on_grind_area_area_entered(_area: Area3D) -> void:
	if not grabbed or busy:
		return

	if is_filter_empty():
		grabbed = false
		place_filter_sound.play()
		global_position = grind_position.global_position
		global_rotation_degrees = grind_position.global_rotation_degrees

		in_grinder = true
		instruction.show_instruction("Press the Grind button")
	else:
		show_next_instruction()
		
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

func show_next_instruction() -> void:
	match coffee_state:
		CoffeeState.EMPTY:
			instruction.show_instruction("Place the portafilter in the grinder holder")

		CoffeeState.GROUND:
			instruction.show_instruction("Use the tamper to compress the coffee grounds")

		CoffeeState.TAMPED:
			instruction.show_instruction("Insert the portafilter underneath the group head")

		CoffeeState.LOCKED:
			instruction.show_instruction("Position the cup on the drip tray and press Extract")

		CoffeeState.EXTRACTED:
			instruction.show_instruction("Remove the used coffee grounds")
			

func empty_portafilter() -> void:
	empty_plop_sound.play()
	set_filter_empty()
	instruction.show_instruction(
		"Used coffee grounds removed!",
		5.0
	)
	progress.check_reset()
