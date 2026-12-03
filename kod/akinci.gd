extends Node3D
## Kara Boy akıncısı (atlı): yaklaşır, çevreler, belli ederek hücum eder.

signal oldu(kim)

enum D { YAKLAS, CEVRELE, HAZIRLAN, SALDIR, GERI, SERSEM, OLU }

var durum: D = D.YAKLAS
var can := 100.0
var yon := 0.0
var hiz := 0.0
var _sure := 0.0
var _taraf := 1.0
var _at: AtGorsel
var _binici: BiniciGorsel
var _uyari: MeshInstance3D
var _vurdu := false
var _hiz_v := Vector3.ZERO
var _saldiri_yonu := Vector3.ZERO
var _onceki: D = D.CEVRELE

func _ready() -> void:
	_at = AtGorsel.new(Color("2b2622"))
	add_child(_at)
	_binici = BiniciGorsel.new(Color("3b1414"), true)
	add_child(_binici)
	_uyari = Gorsel.kure(self, 0.22, Color("ff3b2a"), Vector3(0, 3.6, 0), 3.0)
	_uyari.visible = false
	_taraf = 1.0 if randf() > 0.5 else -1.0
	Oyun.dusmanlar.append(self)
	Oyun.hedefler.append(self)

func canli() -> bool:
	return durum != D.OLU

func merkez() -> Vector3:
	return global_position + Vector3(0, 2.0, 0)

func hiz_vektoru() -> Vector3:
	return _hiz_v

func bolgeler() -> Array:
	return [
		[global_position + Vector3(0, 2.75, 0), 0.3, true],
		[global_position + Vector3(0, 2.1, 0), 0.6, false],
		[global_position + Vector3(0, 1.25, 0) + ileri() * 0.3, 0.8, false],
		[global_position + Vector3(0, 1.25, 0) - ileri() * 0.5, 0.8, false],
	]

func sapla_dugumu() -> Node3D:
	return _binici.ust

func ileri() -> Vector3:
	return Vector3(-sin(yon), 0, -cos(yon))

func ok_isabet(_nokta: Vector3, kritik: bool, _yonu: Vector3) -> void:
	can -= 100.0 if kritik else 50.0
	if can <= 0.0:
		_ol()
		return
	Oyun.saldiri_bitti(self)
	_uyari.visible = false
	_binici.kilic_kaldir(0.0)
	durum = D.SERSEM
	_sure = 0.7
	hiz *= 0.4
	Oyun.ses("inilti", global_position)

func _ol() -> void:
	durum = D.OLU
	Oyun.saldiri_bitti(self)
	_uyari.visible = false
	Oyun.dusmanlar.erase(self)
	Oyun.hedefler.erase(self)
	Oyun.ses("dusme", global_position)
	oldu.emit(self)
	# binici attan düşer, at kaçar
	var b := _binici
	var tut := b.global_transform
	remove_child(b)
	get_parent().add_child(b)
	b.global_transform = tut
	var yer := Arazi.yere(tut.origin.x + randf_range(-1, 1), tut.origin.z + randf_range(-1, 1)) + Vector3(0, 0.35, 0)
	var tw := b.create_tween()
	tw.set_parallel(true)
	tw.tween_property(b, "global_position", yer, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_property(b, "rotation:x", -1.5, 0.55)
	tw.tween_property(b, "rotation:z", randf_range(-0.6, 0.6), 0.55)
	tw.chain().tween_interval(9.0)
	tw.chain().tween_property(b, "scale", Vector3.ONE * 0.01, 0.6)
	tw.chain().tween_callback(b.queue_free)
	_sure = 7.0

func _process(dt: float) -> void:
	var o: Node3D = Oyun.oyuncu
	if o == null:
		return
	var eski := global_position
	var bana := o.global_position - global_position
	bana.y = 0
	var uzak := bana.length()
	var istek_yon := yon
	var istek_hiz := 0.0
	_sure -= dt
	match durum:
		D.YAKLAS:
			istek_yon = atan2(-bana.x, -bana.z)
			istek_hiz = 13.0
			if uzak < 24.0:
				durum = D.CEVRELE
				_sure = randf_range(1.5, 3.5)
		D.CEVRELE:
			var teget := Vector3(-bana.z, 0, bana.x).normalized() * _taraf
			var itki := (uzak - 16.0) * 0.08
			var v: Vector3 = (teget + bana.normalized() * clamp(itki, -0.8, 0.8)).normalized()
			istek_yon = atan2(-v.x, -v.z)
			istek_hiz = 11.0
			if uzak > 45.0:
				durum = D.YAKLAS
			elif _sure <= 0.0 and Oyun.durum == Oyun.Durum.OYUN and Oyun.saldiri_izni(self):
				durum = D.HAZIRLAN
				_sure = 0.95
				_uyari.visible = true
				Oyun.ses("uyari", global_position)
		D.HAZIRLAN:
			istek_yon = atan2(-bana.x, -bana.z)
			istek_hiz = 5.0
			_binici.kilic_kaldir(clamp(1.0 - _sure / 0.95, 0.0, 1.0))
			_uyari.scale = Vector3.ONE * (1.0 + sin(Oyun.simdi() * 30.0) * 0.3)
			if _sure <= 0.0:
				var t: float = uzak / 20.0
				var hedef: Vector3 = o.global_position + o.hiz_vektoru * t * 0.7
				_saldiri_yonu = (hedef - global_position)
				_saldiri_yonu.y = 0
				_saldiri_yonu = _saldiri_yonu.normalized()
				durum = D.SALDIR
				_sure = 2.4
				_vurdu = false
				_uyari.visible = false
		D.SALDIR:
			istek_yon = atan2(-_saldiri_yonu.x, -_saldiri_yonu.z)
			istek_hiz = 20.0
			if not _vurdu and uzak < 2.1:
				_vurdu = true
				_binici.kilic_kaldir(0.0)
				o.hasar_al(18.0, global_position)
			if _sure <= 0.0 or (_vurdu and _sure < 1.6) or bana.dot(_saldiri_yonu) < -6.0:
				durum = D.GERI
				_sure = randf_range(2.0, 3.0)
				_binici.kilic_kaldir(0.0)
				Oyun.saldiri_bitti(self)
		D.GERI:
			istek_yon = atan2(bana.x, bana.z) + 0.5 * _taraf
			istek_hiz = 13.0
			if _sure <= 0.0:
				durum = D.CEVRELE
				_sure = randf_range(2.0, 4.5)
				_taraf = -_taraf if randf() > 0.6 else _taraf
		D.SERSEM:
			istek_hiz = 3.0
			_at.rotation.z = sin(Oyun.simdi() * 25.0) * 0.05
			if _sure <= 0.0:
				_at.rotation.z = 0
				durum = D.GERI
				_sure = 1.5
		D.OLU:
			istek_yon = atan2(bana.x, bana.z)
			istek_hiz = 15.0
			if _sure <= 0.0:
				queue_free()
				return
	# diğer akıncılardan uzak dur
	for d in Oyun.dusmanlar:
		if d != self and is_instance_valid(d):
			var a: Vector3 = global_position - d.global_position
			if a.length() < 5.0 and a.length() > 0.01 and durum != D.SALDIR:
				global_position += a.normalized() * dt * 3.0
	var donus_hizi := 2.6 if durum != D.SALDIR else 0.5
	yon = rotate_toward(yon, istek_yon, donus_hizi * dt)
	hiz = move_toward(hiz, istek_hiz, 9.0 * dt)
	var p := global_position + ileri() * hiz * dt
	p.y = Arazi.yukseklik(p.x, p.z)
	global_position = p
	rotation.y = yon
	_hiz_v = (p - eski) / max(dt, 0.0001)
	_at.guncelle(hiz, dt)
	if durum != D.OLU:
		_binici.position = Vector3(0, _at.eyer_yuksekligi() + 0.02, 0.05)
