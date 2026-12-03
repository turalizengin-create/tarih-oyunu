extends SceneTree
## UAL animasyon paketlerinden gereken klipleri küçük bir kütüphaneye çıkarır.
##   godot --headless -s araclar/anim_cikar.gd -- <UAL1.glb> <UAL2.glb>
const ISTENEN := ["Idle_Loop", "Idle_Talking_Loop", "Idle_LookAround_Loop", "Sitting_Idle_Loop", "GroundSit_Idle_Loop", "Jog_Fwd_Loop", "Walk_Loop",
	"Death01", "Death02", "Hit_Chest", "Hit_Head", "Sword_Attack", "Sword_Idle", "Celebration", "Idle_FoldArms_Loop", "Hit_Knockback", "Sword_Regular_A"]
func _init() -> void:
	var lib := AnimationLibrary.new()
	for yol in OS.get_cmdline_user_args():
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file(yol, st) != OK:
			print("açılamadı ", yol)
			continue
		var sahne := doc.generate_scene(st)
		var ap: AnimationPlayer = sahne.find_children("*", "AnimationPlayer", true, false)[0]
		for ad in ap.get_animation_list():
			if ad in ISTENEN and not lib.has_animation(ad):
				var a: Animation = ap.get_animation(ad).duplicate(true)
				if ad.ends_with("_Loop"):
					a.loop_mode = Animation.LOOP_LINEAR
				lib.add_animation(ad, a)
		sahne.free()
	print("klip: ", lib.get_animation_list())
	print("kayıt: ", ResourceSaver.save(lib, "res://model/anim/ual.res", ResourceSaver.FLAG_COMPRESS))
	for e in ["wooden_bow", "arrow", "sword", "spear", "shield_round"]:
		var s = load("res://model/esya/%s.glb" % e).instantiate()
		for m in s.find_children("*", "MeshInstance3D", true, false):
			print(e, " ", m.name, " aabb=", m.get_aabb(), " xf=", m.transform.basis.get_scale(), m.transform.origin, " ust=", m.get_parent().transform.basis.get_scale())
	quit()
