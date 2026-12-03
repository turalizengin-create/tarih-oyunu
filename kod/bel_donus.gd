extends SkeletonModifier3D
## Animasyondan sonra beli nişan yönüne çevirir, bacakları ata göre açar.

var yaw := 0.0
var pitch := 0.0
var bacak_ac := 0.0

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var i := sk.find_bone("spine")
	if i >= 0 and (yaw != 0.0 or pitch != 0.0):
		var q := sk.get_bone_pose_rotation(i)
		sk.set_bone_pose_rotation(i, Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.RIGHT, pitch) * q)
	if bacak_ac != 0.0:
		for yan in [["upperleg.l", 1.0], ["upperleg.r", -1.0]]:
			var b := sk.find_bone(yan[0])
			if b >= 0:
				var q2 := sk.get_bone_pose_rotation(b)
				sk.set_bone_pose_rotation(b, Quaternion(Vector3.FORWARD, bacak_ac * yan[1]) * q2)
