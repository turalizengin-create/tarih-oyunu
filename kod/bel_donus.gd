extends SkeletonModifier3D
## Binici pozu: animasyondan sonra bacakları ata oturtur, kolları dizgine ya da yaya götürür,
## beli ve başı nişan yönüne çevirir. İskelet uzayı: ileri +Z, karakterin solu +X.

var binis := true
var nisan := 0.0      ## 0 dizgin, 1 yay pozu
var cekis := 0.0      ## kiriş çekişi 0..1
var yaw := 0.0
var pitch := 0.0
var kilic := -1.0     ## <0 yok; 0..1 kaldırma; 1..2 vuruş
var yay: Node3D
var ok: Node3D
var kilic_dugum: Node3D

func _hizala(sk: Skeleton3D, kemik: int, cocuk: int, hedef: Vector3) -> void:
	var g := sk.get_bone_global_pose(kemik)
	var mevcut := (sk.get_bone_global_pose(cocuk).origin - g.origin).normalized()
	var istenen := (hedef - g.origin).normalized()
	var eksen := mevcut.cross(istenen)
	if eksen.length() < 0.00001:
		return
	g.basis = Basis(eksen.normalized(), mevcut.angle_to(istenen)) * g.basis
	sk.set_bone_global_pose(kemik, g)

func _ik(sk: Skeleton3D, ust: String, orta: String, uc: String, hedef: Vector3, kutup: Vector3) -> void:
	var iu := sk.find_bone(ust)
	var io := sk.find_bone(orta)
	var ic := sk.find_bone(uc)
	var s := sk.get_bone_global_pose(iu).origin
	var a := sk.get_bone_global_pose(io).origin.distance_to(s)
	var b := sk.get_bone_global_pose(ic).origin.distance_to(sk.get_bone_global_pose(io).origin)
	var v := hedef - s
	var d: float = clamp(v.length(), abs(a - b) + 0.01, a + b - 0.004)
	var n := v.normalized()
	var cos_a: float = clamp((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
	var dik := kutup - n * kutup.dot(n)
	if dik.length() < 0.0001:
		dik = Vector3.UP - n * n.y
	dik = dik.normalized()
	var dirsek := s + n * (a * cos_a) + dik * (a * sqrt(max(0.0, 1.0 - cos_a * cos_a)))
	_hizala(sk, iu, io, dirsek)
	_hizala(sk, io, ic, s + n * d)

func _cevir(sk: Skeleton3D, ad: String, b: Basis) -> void:
	var i := sk.find_bone(ad)
	var g := sk.get_bone_global_pose(i)
	g.basis = b * g.basis
	sk.set_bone_global_pose(i, g)

func _yer(sk: Skeleton3D, ad: String) -> Vector3:
	return sk.get_bone_global_pose(sk.find_bone(ad)).origin

func _koy(d: Node3D, yer: Vector3, y_ekseni: Vector3, z_ipucu: Vector3) -> void:
	var y := y_ekseni.normalized()
	var x := y.cross(z_ipucu).normalized()
	if x.length() < 0.001:
		x = y.cross(Vector3.RIGHT).normalized()
	d.transform = Transform3D(Basis(x, y, x.cross(y)), yer)

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or not binis:
		return
	var leg := _yer(sk, "pelvis")
	# bacaklar: atı kavrar
	for yan in [["l", 1.0], ["r", -1.0]]:
		var s: float = yan[1]
		_ik(sk, "thigh_" + yan[0], "calf_" + yan[0], "foot_" + yan[0], leg + Vector3(0.33 * s, -0.6, 0.12), Vector3(0.55 * s, 0.1, 1.0))
		_cevir(sk, "foot_" + yan[0], Basis(Vector3.RIGHT, -0.25))
	# bel ve baş
	var govde_yaw := 0.0
	if nisan > 0.001:
		govde_yaw = clamp(yaw - 1.05, -1.5, 1.5) * nisan
	for k in ["spine_01", "spine_02", "spine_03"]:
		_cevir(sk, k, Basis(Vector3.UP, govde_yaw / 3.0))
	if nisan > 0.001:
		_cevir(sk, "neck_01", Basis(Vector3.UP, clamp(yaw - govde_yaw, -1.3, 1.3) * nisan))
	var d := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var ileri := Vector3(0, 0, 1)
	# eller
	var sol_dizgin := leg + Vector3(0.09, 0.2, 0.34)
	var sag_dizgin := leg + Vector3(-0.09, 0.2, 0.34)
	var omuz_l := _yer(sk, "upperarm_l")
	var omuz_r := _yer(sk, "upperarm_r")
	var sol_yay := omuz_l + d * 0.6
	var sag_yay := sol_yay - d * (0.1 + 0.5 * cekis) + Vector3(0, 0.02, 0)
	var sol := sol_dizgin.lerp(sol_yay, nisan)
	var sag := sag_dizgin.lerp(sag_yay, nisan)
	var sag_kutup := Vector3(-0.6, -1.0, -0.2).lerp(-d + Vector3(0, 0.25, 0) + Vector3(-0.3, 0, 0), nisan)
	if kilic >= 0.0:
		var kaldir := omuz_r + Vector3(-0.22, 0.42, 0.02)
		var vur := omuz_r + Vector3(-0.3, -0.2, 0.5)
		sag = sag_dizgin.lerp(kaldir, clamp(kilic, 0.0, 1.0)).lerp(vur, clamp(kilic - 1.0, 0.0, 1.0))
		sag_kutup = Vector3(-1.0, -0.5, -0.3)
	_ik(sk, "upperarm_l", "lowerarm_l", "hand_l", sol, Vector3(0.5, -1.0, -0.2))
	_ik(sk, "upperarm_r", "lowerarm_r", "hand_r", sag, sag_kutup)
	var el_l := _yer(sk, "hand_l")
	var el_r := _yer(sk, "hand_r")
	if yay:
		var yay_y := Vector3(0.25, 0.75, 0.6).lerp(Vector3(0.12, 1.0, 0.0) - d * d.y, nisan)
		var yay_z := ileri.lerp(d, nisan)
		_koy(yay, el_l + yay_z * 0.04, yay_y, yay_z)
	if ok:
		_koy(ok, el_r + d * 0.4, d, Vector3.UP)
	if kilic_dugum:
		var on := (el_r - _yer(sk, "lowerarm_r")).normalized()
		var yon := (on * 0.5 + Vector3(0, 1.0, 0.3)).normalized()
		if kilic >= 0.0:
			yon = yon.lerp(Vector3(0, 1.0, -0.25), clamp(kilic, 0.0, 1.0)).lerp(Vector3(-0.2, -0.15, 1.0), clamp(kilic - 1.0, 0.0, 1.0)).normalized()
		_koy(kilic_dugum, el_r + yon * 0.42, yon, Vector3.RIGHT)
