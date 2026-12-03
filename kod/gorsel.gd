class_name Gorsel
## Basit şekillerden görsel üreten yardımcılar.

static var _matlar: Dictionary = {}

static func mat(renk: Color, isik := 0.0) -> StandardMaterial3D:
	var anahtar := "%s_%s" % [renk.to_html(), isik]
	if _matlar.has(anahtar):
		return _matlar[anahtar]
	var m := StandardMaterial3D.new()
	m.albedo_color = renk
	m.roughness = 0.95
	if isik > 0.0:
		m.emission_enabled = true
		m.emission = renk
		m.emission_energy_multiplier = isik
	if renk.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_matlar[anahtar] = m
	return m

static func _ekle(ust: Node3D, ag: Mesh, renk: Color, yer: Vector3, isik := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = ag
	mi.material_override = mat(renk, isik)
	mi.position = yer
	if ust:
		ust.add_child(mi)
	return mi

static func kutu(ust: Node3D, boyut: Vector3, renk: Color, yer := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = boyut
	return _ekle(ust, b, renk, yer)

static func silindir(ust: Node3D, r_ust: float, r_alt: float, h: float, renk: Color, yer := Vector3.ZERO, kenar := 10, isik := 0.0) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = r_ust
	c.bottom_radius = r_alt
	c.height = h
	c.radial_segments = kenar
	c.rings = 1
	return _ekle(ust, c, renk, yer, isik)

static func kure(ust: Node3D, r: float, renk: Color, yer := Vector3.ZERO, isik := 0.0) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 10
	s.rings = 6
	return _ekle(ust, s, renk, yer, isik)

static func kapsul(ust: Node3D, r: float, h: float, renk: Color, yer := Vector3.ZERO) -> MeshInstance3D:
	var c := CapsuleMesh.new()
	c.radius = r
	c.height = h
	c.radial_segments = 10
	c.rings = 3
	return _ekle(ust, c, renk, yer)

static func dugum(ust: Node3D, yer := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.position = yer
	if ust:
		ust.add_child(n)
	return n

## Hazır bir eşya modelini yükler: uzun ekseni +Y olur, ortası merkezde durur, boyu `uzunluk` metre olur.
## derinlik_z: ikinci büyük eksen +Z'ye getirilir (yay gibi düz nesneler için).
static func esya(yol: String, uzunluk: float, derinlik_z := false) -> Node3D:
	var tutucu := Node3D.new()
	var s: Node3D = load(yol).instantiate()
	tutucu.add_child(s)
	var kutu := AABB()
	var ilk := true
	for m in s.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var d: Node = m
		while d != tutucu:
			t = d.transform * t
			d = d.get_parent()
		var k: AABB = t * m.get_aabb()
		kutu = k if ilk else kutu.merge(k)
		ilk = false
	var b := kutu.size
	var r := Basis.IDENTITY
	if b.x >= b.y and b.x >= b.z:
		r = Basis(Vector3.BACK, PI / 2)
	elif b.z >= b.y and b.z >= b.x:
		r = Basis(Vector3.RIGHT, -PI / 2)
	if derinlik_z:
		var b2: Vector3 = (r * b).abs()
		if b2.x > b2.z:
			r = Basis(Vector3.UP, PI / 2) * r
	var olcek: float = uzunluk / max(b.x, max(b.y, b.z))
	var merkez := kutu.get_center()
	s.transform = Transform3D(r.scaled(Vector3.ONE * olcek), -(r * merkez) * olcek)
	return tutucu
