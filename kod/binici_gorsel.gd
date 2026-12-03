class_name BiniciGorsel
extends Node3D
## Rig'li insan (KayKit, CC0). Binici, düşman ya da ayakta duran oba halkı.

const OLCEK := 0.78
const ALT_KEMIK := ["root", "hips", "upperleg.l", "lowerleg.l", "foot.l", "toes.l", "upperleg.r", "lowerleg.r", "foot.r", "toes.r"]

static var _kutuphane: AnimationLibrary

var ust: Node3D
var kaftan: Color
var dusman := false
var ayakta := false
var model_adi := ""
var _model: Node3D
var _ap: AnimationPlayer
var _sk: Skeleton3D
var _bel
var _ok: Node3D
var _hal := ""
var _kaldirdi := false

func _init(k := Color.WHITE, d := false, a := false, m := "") -> void:
	kaftan = k
	dusman = d
	ayakta = a
	model_adi = m

static func _iz_kemigi(a: Animation, t: int) -> String:
	return String(a.track_get_path(t)).get_slice(":", 1)

static func _binis(kaynak: Animation, otur: Animation) -> Animation:
	var a: Animation = kaynak.duplicate(true)
	for t in range(a.get_track_count() - 1, -1, -1):
		if _iz_kemigi(a, t) in ALT_KEMIK:
			a.remove_track(t)
	for t in otur.get_track_count():
		if not (_iz_kemigi(otur, t) in ALT_KEMIK) or otur.track_get_key_count(t) == 0:
			continue
		var tur := otur.track_get_type(t)
		var i := a.add_track(tur)
		a.track_set_path(i, otur.track_get_path(t))
		var v = otur.track_get_key_value(t, 0)
		match tur:
			Animation.TYPE_POSITION_3D: a.position_track_insert_key(i, 0.0, v)
			Animation.TYPE_ROTATION_3D: a.rotation_track_insert_key(i, 0.0, v)
			Animation.TYPE_SCALE_3D: a.scale_track_insert_key(i, 0.0, v)
	return a

static func _kutuphane_al() -> AnimationLibrary:
	if _kutuphane != null:
		return _kutuphane
	var hepsi := {}
	for y in ["CombatRanged", "CombatMelee", "General", "Simulation", "MovementBasic"]:
		var g: Node = load("res://model/anim/Rig_Medium_%s.glb" % y).instantiate()
		var p: AnimationPlayer = g.get_node("AnimationPlayer")
		for ad in p.get_animation_list():
			hepsi[ad] = p.get_animation(ad)
		g.free()
	var lib := AnimationLibrary.new()
	var otur: Animation = hepsi["Sit_Chair_Idle"].duplicate(true)
	otur.loop_mode = Animation.LOOP_LINEAR
	lib.add_animation("Otur", otur)
	for ad in ["Ranged_Bow_Idle", "Ranged_Bow_Draw", "Ranged_Bow_Aiming_Idle", "Ranged_Bow_Release", "Melee_1H_Attack_Chop", "Hit_A"]:
		var a := _binis(hepsi[ad], otur)
		if ad.ends_with("Idle"):
			a.loop_mode = Animation.LOOP_LINEAR
		lib.add_animation("At_" + ad, a)
	for ad in ["Idle_A", "Idle_B", "Death_A", "Cheering", "Sit_Floor_Idle"]:
		var a: Animation = hepsi[ad].duplicate(true)
		if ad != "Death_A":
			a.loop_mode = Animation.LOOP_LINEAR
		lib.add_animation(ad, a)
	_kutuphane = lib
	return lib

func _esya(yol: String, kemik: String) -> Node3D:
	var ba := BoneAttachment3D.new()
	ba.bone_name = kemik
	_sk.add_child(ba)
	var e: Node3D = load(yol).instantiate()
	ba.add_child(e)
	return e

func _ready() -> void:
	var ad := model_adi
	if ad == "":
		ad = "Rogue_Hooded" if dusman else "Ranger"
	_model = load("res://model/insan/%s.glb" % ad).instantiate()
	add_child(_model)
	_model.rotation.y = PI
	_model.scale = Vector3.ONE * OLCEK
	_sk = _model.find_children("*", "Skeleton3D", true, false)[0]
	_ap = AnimationPlayer.new()
	_model.add_child(_ap)
	_ap.add_animation_library("", _kutuphane_al())
	_ap.animation_finished.connect(_bitti)
	var ba := BoneAttachment3D.new()
	ba.bone_name = "chest"
	_sk.add_child(ba)
	ust = ba
	_bel = preload("res://kod/bel_donus.gd").new()
	_sk.add_child(_bel)
	if kaftan != Color.WHITE:
		for m in _model.find_children("*", "MeshInstance3D", true, false):
			for i in m.mesh.get_surface_count():
				var mt: StandardMaterial3D = m.mesh.surface_get_material(i).duplicate()
				mt.albedo_color = mt.albedo_color * kaftan
				m.set_surface_override_material(i, mt)
	if ayakta:
		_ap.play("Idle_A")
		return
	_model.position.y = -0.42
	_bel.bacak_ac = 0.45
	if dusman:
		_esya("res://model/esya/sword_1handed.gltf", "handslot.r")
	else:
		_esya("res://model/esya/bow_withString.gltf", "handslot.l")
		_ok = _esya("res://model/esya/arrow_bow.gltf", "handslot.r")
		_ok.visible = false
	_hal = "surus"
	_ap.play("Otur")

func _bitti(_ad: StringName) -> void:
	if _hal == "birak" or _hal == "vurus":
		_hal = "surus"
		_ap.speed_scale = 1.0
		_ap.play("Otur", 0.25)

func surus() -> void:
	if _hal == "nisan":
		_hal = "birak"
		if _ok:
			_ok.visible = false
		_ap.speed_scale = 1.8
		_ap.play("At_Ranged_Bow_Release", 0.05)

func nisan(c: float, takili: bool) -> void:
	if ayakta:
		return
	if _ok:
		_ok.visible = takili
	if c < 1.0:
		if _hal != "nisan" or _ap.current_animation != "At_Ranged_Bow_Draw":
			_ap.play("At_Ranged_Bow_Draw", 0.12)
			_ap.speed_scale = 0.0
		_ap.seek(c * _ap.current_animation_length * 0.98, true)
	elif _ap.current_animation != "At_Ranged_Bow_Aiming_Idle":
		_ap.speed_scale = 1.0
		_ap.play("At_Ranged_Bow_Aiming_Idle", 0.1)
	_hal = "nisan"

func bakis(yaw: float, pitch: float, k: float) -> void:
	_bel.yaw = lerp_angle(_bel.yaw, yaw, k)
	_bel.pitch = lerp(_bel.pitch, pitch, k)

## düşman: kılıç kaldırma 0..1, 0'a dönünce vuruş oynar
func kilic_kaldir(k: float) -> void:
	if k > 0.0:
		if not _kaldirdi:
			_kaldirdi = true
			_hal = "kaldir"
			_ap.play("At_Melee_1H_Attack_Chop", 0.15)
			_ap.speed_scale = 0.0
		_ap.seek(k * 0.38 * _ap.current_animation_length, true)
	elif _kaldirdi:
		_kaldirdi = false
		_hal = "vurus"
		_ap.speed_scale = 1.5

func sersem() -> void:
	_kaldirdi = false
	_hal = "vurus"
	_ap.speed_scale = 1.0
	_ap.play("At_Hit_A", 0.05)

func dus() -> void:
	_hal = "olu"
	_bel.bacak_ac = 0.0
	_ap.speed_scale = 1.0
	_ap.play("Death_A", 0.1)
