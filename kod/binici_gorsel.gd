class_name BiniciGorsel
extends Node3D
## Yetişkin oranlı insan (Quaternius Universal Base Characters + Fantasy Outfits, CC0).
## Binici, düşman ya da ayakta duran oba halkı. İleri yön: -Z.

const YOL := "res://model/kisi/"
const EYER_PELVIS := 0.95

var ust: Node3D
var kaftan: Color
var dusman := false
var ayakta := false
var gorunum := ""
var _model: Node3D
var _ap: AnimationPlayer
var _sk: Skeleton3D
var _poz
var _hal := ""
var _kaldirdi := false
var _nisan_hedef := 0.0

## gorunum: "" (role göre), "bilge"
func _init(k := Color.WHITE, d := false, a := false, g := "") -> void:
	kaftan = k
	dusman = d
	ayakta = a
	gorunum = g

func _ekle(dosya: String, renk := Color.WHITE, haric: Array = []) -> void:
	var s: Node3D = load(YOL + dosya + ".gltf").instantiate()
	for m in s.find_children("*", "MeshInstance3D", true, false):
		var atla := false
		for h in haric:
			if String(m.name).contains(h):
				atla = true
		if atla:
			continue
		m.owner = null
		m.get_parent().remove_child(m)
		_sk.add_child(m)
		m.skeleton = NodePath("..")
		if renk != Color.WHITE:
			_boya(m, renk)
	s.free()

static var _bas_ag: ArrayMesh

## Taban gövde kıyafetin altından taşmasın: yalnızca baş ve boyun üçgenleri kalır.
func _yalniz_bas() -> void:
	var mi: MeshInstance3D = _sk.get_node_or_null("SuperHero_Male")
	if mi == null:
		for m in _sk.find_children("*", "MeshInstance3D", true, false):
			if String(m.name).begins_with("SuperHero"):
				mi = m
	if mi == null:
		return
	if _bas_ag == null:
		var kemikler := {}
		for ad in ["Head", "neck_01"]:
			kemikler[_sk.find_bone(ad)] = true
		# Baş kemiğinin çocukları (çene, göz vb.) da baş sayılır
		for i in _sk.get_bone_count():
			var p := _sk.get_bone_parent(i)
			if p >= 0 and kemikler.has(p):
				kemikler[i] = true
		_bas_ag = ArrayMesh.new()
		for si in mi.mesh.get_surface_count():
			var a: Array = mi.mesh.surface_get_arrays(si)
			var kem: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var agr: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var ind: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			var n: int = a[Mesh.ARRAY_VERTEX].size()
			var w: int = kem.size() / n
			var bas := PackedByteArray()
			bas.resize(n)
			for v in n:
				var t := 0.0
				for j in w:
					if kemikler.has(kem[v * w + j]):
						t += agr[v * w + j]
				bas[v] = 1 if t > 0.5 else 0
			var yeni := PackedInt32Array()
			for t in range(0, ind.size(), 3):
				if bas[ind[t]] + bas[ind[t + 1]] + bas[ind[t + 2]] >= 2:
					yeni.append(ind[t]); yeni.append(ind[t + 1]); yeni.append(ind[t + 2])
			a[Mesh.ARRAY_INDEX] = yeni
			var bicim: int = mi.mesh.surface_get_format(si)
			_bas_ag.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, bicim & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
			_bas_ag.surface_set_material(si, mi.mesh.surface_get_material(si))
	mi.mesh = _bas_ag

func _boya(m: MeshInstance3D, renk: Color) -> void:
	for i in m.mesh.get_surface_count():
		var mt = m.mesh.surface_get_material(i)
		if mt is StandardMaterial3D:
			mt = mt.duplicate()
			mt.albedo_color = mt.albedo_color * renk
			m.set_surface_override_material(i, mt)

func _bork(renk: Color, kurk: Color) -> void:
	var ba := BoneAttachment3D.new()
	ba.bone_name = "Head"
	_sk.add_child(ba)
	var b := Gorsel.dugum(ba, Vector3(0, 0.13, 0.0))
	Gorsel.silindir(b, 0.118, 0.122, 0.07, kurk, Vector3(0, 0.0, 0), 12)
	Gorsel.silindir(b, 0.035, 0.112, 0.15, renk, Vector3(0, 0.1, 0), 12)
	Gorsel.kure(b, 0.03, Oyun.ALTIN, Vector3(0, 0.185, 0))

func _ready() -> void:
	_model = load(YOL + "Superhero_Male_FullBody.gltf").instantiate()
	add_child(_model)
	_model.rotation.y = PI
	_sk = _model.find_children("*", "Skeleton3D", true, false)[0]
	_yalniz_bas()
	var g := gorunum
	if g == "":
		g = "akinci" if dusman else "yigit"
	match g:
		"yigit":
			_ekle("Male_Ranger", kaftan, ["Hood"])
			_ekle("Hair_Long", Color(0.28, 0.24, 0.22))
			_bork(Oyun.GOK.darkened(0.25), Color("5a4332"))
		"akinci":
			_ekle("Male_Ranger", Color(0.38, 0.3, 0.3))
			_ekle("Hair_Beard", Color(0.2, 0.18, 0.17))
		"bilge":
			_ekle("Male_Peasant", Color(0.75, 0.78, 0.9))
			_ekle("Hair_Beard", Color(1.7, 1.7, 1.7))
			_ekle("Hair_Long", Color(1.7, 1.7, 1.7))
			_bork(Color("5a3d28"), Color("b9a58a"))
		_:
			_ekle("Male_Peasant", kaftan)
			_ekle("Hair_SimpleParted", Color(0.3, 0.26, 0.24))
	_ap = AnimationPlayer.new()
	_model.add_child(_ap)
	_ap.add_animation_library("", load("res://model/anim/ual.res"))
	_ap.animation_finished.connect(_bitti)
	var ba := BoneAttachment3D.new()
	ba.bone_name = "spine_03"
	_sk.add_child(ba)
	ust = ba
	_poz = preload("res://kod/bel_donus.gd").new()
	_sk.add_child(_poz)
	if ayakta:
		_poz.binis = false
		_ap.play("Idle_Talking_Loop" if g == "bilge" else "Idle_Loop")
		return
	_model.position.y = -EYER_PELVIS
	if dusman:
		_poz.kilic_dugum = Gorsel.esya("res://model/esya/sword.glb", 0.95)
		_sk.add_child(_poz.kilic_dugum)
	else:
		_poz.yay = Gorsel.esya("res://model/esya/wooden_bow.glb", 1.15, true)
		_sk.add_child(_poz.yay)
		_poz.ok = Gorsel.esya("res://model/esya/arrow.glb", 0.85)
		_sk.add_child(_poz.ok)
		_poz.ok.visible = false
	_hal = "surus"
	_ap.play("Idle_Loop")

func _process(dt: float) -> void:
	if _poz and not ayakta:
		var gdt: float = dt / max(Engine.time_scale, 0.01)
		_poz.nisan = move_toward(_poz.nisan, _nisan_hedef, gdt / 0.16)

func _bitti(_ad: StringName) -> void:
	if _hal == "sersem":
		_hal = "surus"
		_ap.play("Idle_Loop", 0.25)

func surus() -> void:
	if _hal == "nisan":
		_hal = "surus"
		_nisan_hedef = 0.0
		_poz.cekis = 0.0
		if _poz.ok:
			_poz.ok.visible = false

func nisan(c: float, takili: bool) -> void:
	if ayakta:
		return
	_hal = "nisan"
	_nisan_hedef = 1.0
	_poz.cekis = c
	if _poz.ok:
		_poz.ok.visible = takili and _poz.nisan > 0.6

func bakis(yaw: float, pitch: float, k: float) -> void:
	_poz.yaw = lerp_angle(_poz.yaw, yaw, k)
	_poz.pitch = lerp(_poz.pitch, pitch, k)

## düşman: kılıç kaldırma 0..1; 0'a dönünce vuruş oynar
func kilic_kaldir(k: float) -> void:
	if k > 0.0:
		_kaldirdi = true
		_poz.kilic = k
	elif _kaldirdi:
		_kaldirdi = false
		var tw := create_tween()
		tw.tween_property(_poz, "kilic", 2.0, 0.16).from(1.0)
		tw.tween_interval(0.25)
		tw.tween_property(_poz, "kilic", 0.0, 0.3)
		tw.tween_callback(func(): _poz.kilic = -1.0)

func sersem() -> void:
	_kaldirdi = false
	_poz.kilic = -1.0
	_hal = "sersem"
	_ap.play("Hit_Chest", 0.05)

func dus() -> void:
	_hal = "olu"
	_poz.binis = false
	if _poz.kilic_dugum:
		_poz.kilic_dugum.visible = false
	_ap.play("Death01", 0.1)
	create_tween().tween_property(_model, "position:y", 0.0, 0.4)
