extends Node3D
## Oyuncu: at + binici, üçüncü şahıs kamera, atlı okçuluk.

const YURUME := 6.0
const DORTNAL := 12.0
const SPRINT := 18.0

var yon := 0.0
var hiz := 0.0
var hedef_hiz := 0.0
var can := 100.0
var dayaniklilik := 100.0
var odak := 1.0
var ok_sayisi := 24
var cekis := 0.0
var nisanda := false
var hiz_vektoru := Vector3.ZERO

var kam_yon := 0.0
var kam_egim := -0.18
var _son_bak := 0.0
var _kam: Camera3D
var _kam_uzaklik := 7.5
var _kam_yan := 0.0
var _sarsinti := 0.0
var _at: AtGorsel
var _binici: BiniciGorsel
var _egim := 0.0
var _yatis := 0.0
var _toz: CPUParticles3D
var _nal_faz := 0.0
var _hasar_ani := -10.0

func _ready() -> void:
	Oyun.oyuncu = self
	_at = AtGorsel.new(Color("8a5a34"))
	add_child(_at)
	_binici = BiniciGorsel.new(Oyun.GOK, false)
	add_child(_binici)
	_kam = Camera3D.new()
	_kam.top_level = true
	_kam.far = 900.0
	_kam.near = 0.2
	add_child(_kam)
	_kam.make_current()
	Oyun.kamera = _kam
	Oyun.sarsinti.connect(func(g): _sarsinti = max(_sarsinti, g))
	_toz = CPUParticles3D.new()
	_toz.amount = 40
	_toz.lifetime = 1.1
	_toz.emitting = false
	_toz.direction = Vector3(0, 1, 0.6)
	_toz.spread = 35.0
	_toz.initial_velocity_min = 1.0
	_toz.initial_velocity_max = 3.0
	_toz.gravity = Vector3(0, -1.5, 0)
	_toz.scale_amount_min = 0.25
	_toz.scale_amount_max = 0.7
	var tm := SphereMesh.new()
	tm.radius = 0.5
	tm.height = 1.0
	tm.radial_segments = 6
	tm.rings = 3
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.78, 0.68, 0.5, 0.35)
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.material = tmat
	_toz.mesh = tm
	_toz.position = Vector3(0, 0.2, 0.9)
	add_child(_toz)
	kam_yon = yon
	_kamera_guncelle(1.0, true)

func ileri() -> Vector3:
	return Vector3(-sin(yon), 0, -cos(yon))

func _unhandled_input(e: InputEvent) -> void:
	if Oyun.durum != Oyun.Durum.OYUN or Oyun.dokunmatik:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Oyun.bak += e.relative * 0.0026
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _klavye() -> void:
	if Oyun.dokunmatik:
		return
	var h := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): h.y += 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): h.y -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): h.x += 1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): h.x -= 1
	Oyun.girdi_hareket = h.limit_length(1.0)
	Oyun.girdi_kosu = Input.is_physical_key_pressed(KEY_SHIFT)
	var fare := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	Oyun.girdi_nisan = fare or Input.is_physical_key_pressed(KEY_SPACE)
	if Input.is_physical_key_pressed(KEY_Q): Oyun.bak.x -= 0.03
	if Input.is_physical_key_pressed(KEY_E): Oyun.bak.x += 0.03

func _process(dt: float) -> void:
	var gdt: float = dt / max(Engine.time_scale, 0.01)
	gdt = min(gdt, 0.05)
	if Oyun.durum != Oyun.Durum.OYUN:
		Oyun.girdi_hareket = Vector2.ZERO
		Oyun.girdi_nisan = false
		Oyun.nisan_yavas = false
		hedef_hiz = 0.0
	else:
		_klavye()
	_bakis(gdt)
	_hareket(dt)
	_okculuk(dt, gdt)
	_kamera_guncelle(gdt, false)
	if can < 100.0 and Oyun.simdi() - _hasar_ani > 5.0:
		can = min(100.0, can + 6.0 * dt)

func _bakis(gdt: float) -> void:
	var b := Oyun.bak
	Oyun.bak = Vector2.ZERO
	if b.length() > 0.0001:
		_son_bak = Oyun.simdi()
	kam_yon -= b.x
	kam_egim = clamp(kam_egim - b.y, -1.0, 0.45)
	# bakılmıyorsa kamera yavaşça atın arkasına döner
	if not nisanda and hiz > 2.0 and Oyun.simdi() - _son_bak > 1.4:
		kam_yon = lerp_angle(kam_yon, yon, 1.0 - exp(-1.6 * gdt))
		kam_egim = lerp(kam_egim, -0.18, 1.0 - exp(-1.0 * gdt))

func _hareket(dt: float) -> void:
	var g := Oyun.girdi_hareket
	var donus := 0.0
	if nisanda:
		# nişanda at kendi yönünde koşmaya devam eder, hafif dümen
		donus = -g.x * 0.9
		hedef_hiz = clamp(hedef_hiz + g.y * 6.0 * dt, 0.0, DORTNAL)
	elif g.length() > 0.12:
		var istek := kam_yon - atan2(g.x, g.y)
		var fark := angle_difference(yon, istek)
		var oran: float = clamp(hiz / SPRINT, 0.0, 1.0)
		var azami: float = lerp(3.4, 1.25, oran)
		donus = clamp(fark * 3.5, -azami, azami)
		var kosu := Oyun.girdi_kosu and dayaniklilik > 1.0
		hedef_hiz = g.length() * (SPRINT if kosu else DORTNAL)
		if abs(fark) > 1.9:
			hedef_hiz = min(hedef_hiz, 3.5)
		if kosu:
			dayaniklilik = max(0.0, dayaniklilik - 16.0 * dt)
	else:
		hedef_hiz = 0.0
	if not (Oyun.girdi_kosu and hiz > DORTNAL):
		dayaniklilik = min(100.0, dayaniklilik + 11.0 * dt)
	yon += donus * dt
	var ivme := 6.5 if hedef_hiz > hiz else 9.0
	hiz = move_toward(hiz, hedef_hiz, ivme * dt)
	var eski := global_position
	var p := global_position + ileri() * hiz * dt
	var r := Vector2(p.x, p.z).length()
	if r > Arazi.YARICAP:
		var c := Vector2(p.x, p.z) * (Arazi.YARICAP / r)
		p.x = c.x
		p.z = c.y
	p.y = Arazi.yukseklik(p.x, p.z)
	global_position = p
	hiz_vektoru = (p - eski) / max(dt, 0.0001)
	# eğim ve yatış
	var n := Arazi.normal(p.x, p.z)
	var hedef_egim := -asin(clamp(n.dot(ileri()), -1.0, 1.0))
	_egim = lerp(_egim, hedef_egim, 1.0 - exp(-6.0 * dt))
	_yatis = lerp(_yatis, -donus * hiz * 0.012, 1.0 - exp(-5.0 * dt))
	rotation = Vector3(-_egim, yon, _yatis)
	_at.guncelle(hiz, dt)
	_binici.position = Vector3(0, _at.eyer_yuksekligi() + 0.02, 0.05)
	_binici.rotation.x = _at.govde_egimi() * 0.5 - clamp(hiz / SPRINT, 0, 1) * 0.12
	_toz.emitting = hiz > 7.0
	# nal sesi
	if hiz > 1.0:
		_nal_faz += dt * (1.6 + hiz * 0.45)
		if _nal_faz > 1.0:
			_nal_faz = 0.0
			Oyun.ses("nal", null, 0.9 + hiz * 0.02, -8.0 + hiz * 0.25)

func _okculuk(dt: float, gdt: float) -> void:
	var ister := Oyun.girdi_nisan and Oyun.durum == Oyun.Durum.OYUN
	if ister and not nisanda and ok_sayisi > 0:
		nisanda = true
		cekis = 0.0
		hedef_hiz = min(hiz, DORTNAL)
		Oyun.ses("yay_ger")
	if nisanda:
		cekis = min(1.0, cekis + gdt / 0.55)
		odak = max(0.0, odak - gdt / 3.0)
		Oyun.nisan_yavas = odak > 0.0
		var goreli := angle_difference(yon, kam_yon)
		_binici.ust.rotation.y = lerp_angle(_binici.ust.rotation.y, goreli, 1.0 - exp(-14.0 * gdt))
		_binici.ust.rotation.x = lerp(_binici.ust.rotation.x, kam_egim * 0.6 + 0.1, 1.0 - exp(-14.0 * gdt))
		_binici.nisan(cekis, true)
		if not ister:
			nisanda = false
			Oyun.nisan_yavas = false
			if cekis > 0.3:
				_at_ok()
			cekis = 0.0
	else:
		odak = min(1.0, odak + gdt / 4.0)
		_binici.ust.rotation.y = lerp_angle(_binici.ust.rotation.y, 0.0, 1.0 - exp(-8.0 * dt))
		_binici.ust.rotation.x = lerp(_binici.ust.rotation.x, 0.0, 1.0 - exp(-8.0 * dt))
		_binici.surus()

func nisan_noktasi() -> Vector3:
	return _kam.global_position + (-_kam.global_transform.basis.z) * 90.0

func _at_ok() -> void:
	ok_sayisi -= 1
	var cikis := global_position + Vector3(0, 2.25, 0) + (-_kam.global_transform.basis.z) * 0.9
	var surat := 46.0 + 26.0 * cekis
	var yercekimi := 7.0
	var hedef := nisan_noktasi()
	# hafif nişan yardımı: bakış ışınına en yakın hedef
	var bak_yonu := -_kam.global_transform.basis.z
	var en_iyi = null
	var en_aci := deg_to_rad(7.0 if Oyun.dokunmatik else 4.0)
	for h in Oyun.hedefler:
		if not is_instance_valid(h) or not h.canli():
			continue
		var m: Vector3 = h.merkez()
		var v := m - _kam.global_position
		if v.length() > 110.0:
			continue
		var aci := bak_yonu.angle_to(v.normalized())
		if aci < en_aci:
			en_aci = aci
			en_iyi = h
	if en_iyi != null:
		var m: Vector3 = en_iyi.merkez()
		var t := cikis.distance_to(m) / surat
		hedef = m + en_iyi.hiz_vektoru() * t
		t = cikis.distance_to(hedef) / surat
		hedef.y += 0.5 * yercekimi * t * t
	else:
		var t := cikis.distance_to(hedef) / surat
		hedef.y += 0.5 * yercekimi * t * t * 0.5
	var ok := preload("res://kod/ok.gd").new()
	ok.hiz = (hedef - cikis).normalized() * surat
	ok.yercekimi = yercekimi
	ok.baslangic = cikis
	get_parent().add_child(ok)
	ok.global_position = cikis
	Oyun.ses("ok_at")
	_sarsinti = max(_sarsinti, 0.12)

func hasar_al(m: float, nereden: Vector3) -> void:
	if Oyun.durum != Oyun.Durum.OYUN:
		return
	can = max(0.0, can - m)
	_hasar_ani = Oyun.simdi()
	_sarsinti = 0.6
	Oyun.hitstop(0.06)
	Oyun.ses("darbe")
	hiz *= 0.6
	if can <= 0.0:
		can = 60.0
		Oyun.soyle("", "Atın seni obaya geri taşıdı. Nefeslen, yeniden dene.", 4.0)
		global_position = Arazi.yere(0, 14)

func _kamera_guncelle(gdt: float, aninda: bool) -> void:
	var oran: float = clamp(hiz / SPRINT, 0.0, 1.0)
	var h_uzak: float = lerp(6.8, 9.6, oran)
	var h_fov: float = lerp(62.0, 80.0, oran * oran)
	var h_yan := 0.0
	if nisanda:
		h_uzak = 4.2
		h_fov = 50.0
		h_yan = 1.15
	var k := 1.0 if aninda else 1.0 - exp(-6.0 * gdt)
	_kam_uzaklik = lerp(_kam_uzaklik, h_uzak, k)
	_kam_yan = lerp(_kam_yan, h_yan, k)
	_kam.fov = lerp(_kam.fov, h_fov, k)
	var merkez := global_position + Vector3(0, 2.3, 0)
	var b := Basis.from_euler(Vector3(kam_egim, kam_yon, 0))
	var yer := merkez + b.z * _kam_uzaklik + b.x * _kam_yan + Vector3(0, 0.6, 0)
	var zemin := Arazi.yukseklik(yer.x, yer.z) + 0.7
	if yer.y < zemin:
		yer.y = zemin
	_sarsinti = max(0.0, _sarsinti - gdt * 2.2)
	var s := _sarsinti + (0.035 * oran if hiz > DORTNAL + 1.0 else 0.0)
	var t := Oyun.simdi()
	yer += b.x * sin(t * 37.0) * s * 0.25 + b.y * sin(t * 43.0 + 1.3) * s * 0.25
	_kam.global_position = yer
	_kam.global_transform.basis = b
