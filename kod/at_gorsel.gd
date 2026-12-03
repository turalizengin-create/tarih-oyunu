class_name AtGorsel
extends Node3D
## Rig'li at modeli (Quaternius, CC0). İleri yön: -Z. Adım animasyonu hıza göre seçilir.

const SAHNE := preload("res://model/at/Horse.glb")
const SIRT_YUKSEKLIGI := 1.5

var renk: Color
var _model: Node3D
var _ap: AnimationPlayer
var _sk: Skeleton3D
var _sirt := -1
var _simdiki := ""
var _eyer: Node3D

func _init(r := Color.WHITE) -> void:
	renk = r

func _goreli(n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var d: Node = n
	while d != self and d != null:
		if d is Node3D:
			t = d.transform * t
		d = d.get_parent()
	return t

func _kemik_yeri(ad: String, poz := false) -> Vector3:
	var i := _sk.find_bone(ad)
	var k := _sk.get_bone_global_pose(i) if poz else _sk.get_bone_global_rest(i)
	return (_goreli(_sk) * k).origin

func _ready() -> void:
	_model = SAHNE.instantiate()
	add_child(_model)
	_sk = _model.find_children("*", "Skeleton3D", true, false)[0]
	_ap = _model.get_node("AnimationPlayer")
	_sirt = _sk.find_bone("Torso")
	var d := _kemik_yeri("Head") - _kemik_yeri("Tail1")
	_model.rotation.y = PI - atan2(d.x, d.z)
	var h := _kemik_yeri("Back").y
	if h > 0.0001:
		_model.scale = Vector3.ONE * (SIRT_YUKSEKLIGI / h)
	for ad in ["Idle", "Walk", "Gallop"]:
		if _ap.has_animation(ad):
			_ap.get_animation(ad).loop_mode = Animation.LOOP_LINEAR
	if renk != Color.WHITE:
		for m in _model.find_children("*", "MeshInstance3D", true, false):
			for i in m.mesh.get_surface_count():
				var mt: StandardMaterial3D = m.mesh.surface_get_material(i).duplicate()
				mt.albedo_color = mt.albedo_color * renk
				m.set_surface_override_material(i, mt)
	# eyer örtüsü
	_eyer = Gorsel.dugum(self)
	Gorsel.kutu(_eyer, Vector3(0.62, 0.07, 0.8), Oyun.KIRMIZI if renk == Color.WHITE else Color("2a1a1a"), Vector3(0, 0, 0))
	Gorsel.kutu(_eyer, Vector3(0.64, 0.075, 0.08), Oyun.ALTIN if renk == Color.WHITE else Color("5a2020"), Vector3(0, 0, 0.36))
	Gorsel.kutu(_eyer, Vector3(0.64, 0.075, 0.08), Oyun.ALTIN if renk == Color.WHITE else Color("5a2020"), Vector3(0, 0, -0.36))
	Gorsel.kutu(_eyer, Vector3(0.4, 0.1, 0.5), Color("3b2a1c"), Vector3(0, 0.06, 0))
	_oynat("Idle")

func _oynat(ad: String) -> void:
	if ad != _simdiki and _ap.has_animation(ad):
		_simdiki = ad
		_ap.play(ad, 0.3)

func guncelle(hiz: float, _dt: float) -> void:
	if hiz < 0.3:
		_oynat("Idle")
		_ap.speed_scale = 1.0
	elif hiz < 6.5:
		_oynat("Walk")
		_ap.speed_scale = clamp(hiz / 2.6, 0.6, 2.3)
	else:
		_oynat("Gallop")
		_ap.speed_scale = clamp(hiz / 12.5, 0.8, 1.45)
	var s := _kemik_yeri("Torso", true)
	_eyer.position = Vector3(0, s.y + 0.02, s.z * 0.0 + 0.1)

func eyer_yuksekligi() -> float:
	return _kemik_yeri("Torso", true).y + 0.05

func govde_egimi() -> float:
	return 0.0
