class_name Reach extends SkeletonModifier3D
## Stretches the right arm towards a point, on top of whatever animation is playing. The elbow bends when the point is close.

const FINGERS := 0.13  ## the hand stops this far short, so the card touches the point

var target := Vector3.ZERO
var amount := 0.0
var hand_at := Vector3.ZERO  ## where the hand ended up, in the world


func _process_modification_with_delta(_delta: float) -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var upper := bone(sk, "upper_arm", "R")
	var fore := bone(sk, "forearm", "R")
	var hand := bone(sk, "hand", "R")
	var shoulder := sk.get_bone_global_pose(upper).origin
	var a := shoulder.distance_to(sk.get_bone_global_pose(fore).origin)
	var b := sk.get_bone_global_pose(fore).origin.distance_to(sk.get_bone_global_pose(hand).origin)
	var tip := sk.global_transform.affine_inverse() * target
	var to := tip - shoulder
	var dir := to.normalized()
	var d := clampf(to.length() - FINGERS, 0.1, a + b - 0.004)
	var x := (a * a - b * b + d * d) / (2.0 * d)
	var down := (Vector3.DOWN - dir * Vector3.DOWN.dot(dir)).normalized()
	var elbow := shoulder + dir * x + down * sqrt(maxf(0.0, a * a - x * x))
	_aim(sk, upper, elbow)
	_aim(sk, fore, shoulder + dir * d)
	_aim(sk, hand, tip)
	hand_at = sk.global_transform * sk.get_bone_global_pose(hand).origin


func _aim(sk: Skeleton3D, b: int, at: Vector3) -> void:
	var pose := sk.get_bone_global_pose(b)
	var turn := Quaternion.IDENTITY.slerp(Quaternion(pose.basis.y.normalized(), (at - pose.origin).normalized()), amount)
	pose.basis = Basis(turn) * pose.basis
	sk.set_bone_global_pose(b, pose)


static func bone(sk: Skeleton3D, part: String, side: String) -> int:
	var b := sk.find_bone(part + "." + side)
	return b if b >= 0 else sk.find_bone(part + "_" + side)
