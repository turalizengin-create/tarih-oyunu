extends Node3D
## Uçan ok: yerçekimi, isabet, saplanma ve geri toplama.

var hiz := Vector3.ZERO
var yercekimi := 7.0
var baslangic := Vector3.ZERO
var _saplandi := false
var _omur := 0.0
var _iz: MeshInstance3D

func _ready() -> void:
	Gorsel.kutu(self, Vector3(0.03, 0.03, 0.95), Color("d8c9a0"))
	Gorsel.kutu(self, Vector3(0.055, 0.055, 0.1), Color("9aa0a8"), Vector3(0, 0, -0.5))
	Gorsel.kutu(self, Vector3(0.1, 0.012, 0.16), Oyun.KIRMIZI, Vector3(0, 0, 0.4))
	Gorsel.kutu(self, Vector3(0.012, 0.1, 0.16), Oyun.KIRMIZI, Vector3(0, 0, 0.4))
	_iz = Gorsel.kutu(self, Vector3(0.02, 0.02, 3.2), Color(1, 0.95, 0.8, 0.35), Vector3(0, 0, 2.0))
	_iz.material_override = _iz.material_override.duplicate()
	_iz.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _process(dt: float) -> void:
	_omur += dt
	if _saplandi:
		if _omur > 1.0 and get_parent() == get_tree().current_scene and is_instance_valid(Oyun.oyuncu):
			if global_position.distance_to(Oyun.oyuncu.global_position) < 3.0:
				Oyun.oyuncu.ok_sayisi += 1
				Oyun.ses("topla")
				queue_free()
				return
		if _omur > 45.0:
			queue_free()
		return
	var a := global_position
	hiz.y -= yercekimi * dt
	var b := a + hiz * dt
	for h in Oyun.hedefler:
		if not is_instance_valid(h) or not h.canli():
			continue
		for bolge in h.bolgeler():
			var m: Vector3 = bolge[0]
			var r: float = bolge[1]
			var en_yakin := Geometry3D.get_closest_point_to_segment(m, a, b)
			if en_yakin.distance_to(m) <= r:
				_isabet(h, en_yakin, bolge[2])
				return
	if b.y <= Arazi.yukseklik(b.x, b.z):
		b.y = Arazi.yukseklik(b.x, b.z) + 0.05
		global_position = b
		_sapla(get_parent())
		Oyun.ses("ok_yer", b, 1.0, -6.0)
		return
	global_position = b
	if hiz.length() > 0.1:
		look_at(b + hiz, Vector3.UP)
	if _omur > 8.0:
		queue_free()

func _sapla(_ust: Node) -> void:
	_saplandi = true
	_omur = 0.0
	_iz.visible = false

func _isabet(h: Node, nokta: Vector3, kritik: bool) -> void:
	var uzak := baslangic.distance_to(nokta) > 45.0
	global_position = nokta
	if hiz.length() > 0.1:
		look_at(nokta + hiz, Vector3.UP)
	_sapla(h)
	var tut := global_transform
	get_parent().remove_child(self)
	h.sapla_dugumu().add_child(self)
	global_transform = tut
	_kivilcim(nokta, h.get_tree().current_scene)
	h.ok_isabet(nokta, kritik or uzak, hiz.normalized())
	Oyun.hitstop(0.04)
	Oyun.sarsinti.emit(0.25)
	if kritik or uzak:
		Oyun.kritik_an(0.45)
		Oyun.ses("kritik")
	Oyun.ses("ok_isabet", nokta)

func _kivilcim(nokta: Vector3, sahne: Node) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.45
	p.direction = -hiz.normalized()
	p.spread = 55.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 8.0
	p.gravity = Vector3(0, -12, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var m := BoxMesh.new()
	m.size = Vector3(0.07, 0.07, 0.07)
	m.material = Gorsel.mat(Color("ffd27a"), 2.0)
	p.mesh = m
	sahne.add_child(p)
	p.global_position = nokta
	p.emitting = true
	sahne.get_tree().create_timer(1.2).timeout.connect(p.queue_free)
