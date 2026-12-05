extends CSGCylinder3D

@export var hand_detector: Node
@export var hand: Node3D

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
