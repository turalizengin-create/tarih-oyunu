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
