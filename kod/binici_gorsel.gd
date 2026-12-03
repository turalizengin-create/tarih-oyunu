class_name BiniciGorsel
extends Node3D
## At üstünde oturan binici. Üst gövde nişan yönüne döner.

var ust: Node3D
var _sol_kol: Node3D
var _sag_kol: Node3D
var _sag_on: Node3D
var _yay: Node3D
var _kiris_ust: MeshInstance3D
var _kiris_alt: MeshInstance3D
var _ok: Node3D
var _kilic: Node3D
var kaftan: Color
var dusman := false

func _init(k := Oyun.GOK, d := false) -> void:
	kaftan = k
	dusman = d

func _ready() -> void:
	var ten := Color("c99a6b")
	var deri := Color("4a3423")
	# bacaklar
	for s in [-1.0, 1.0]:
		var b := Gorsel.kutu(self, Vector3(0.17, 0.62, 0.2), deri, Vector3(0.33 * s, -0.22, -0.05))
		b.rotation.z = 0.28 * s
		b.rotation.x = 0.25
		Gorsel.kutu(self, Vector3(0.15, 0.4, 0.2), deri.darkened(0.3), Vector3(0.42 * s, -0.62, 0.02))
	ust = Gorsel.dugum(self, Vector3(0, 0.1, 0))
	Gorsel.kutu(ust, Vector3(0.48, 0.62, 0.3), kaftan, Vector3(0, 0.33, 0))
	Gorsel.kutu(ust, Vector3(0.5, 0.09, 0.32), Oyun.ALTIN if not dusman else Color("2a2a2a"), Vector3(0, 0.08, 0))
	Gorsel.kutu(ust, Vector3(0.1, 0.6, 0.31), kaftan.darkened(0.35), Vector3(0, 0.33, -0.005))
	var kafa := Gorsel.dugum(ust, Vector3(0, 0.82, 0))
	Gorsel.kure(kafa, 0.17, ten)
	# börk
	Gorsel.silindir(kafa, 0.2, 0.21, 0.09, Color("3a2a1e") if not dusman else Color("111111"), Vector3(0, 0.1, 0))
	Gorsel.silindir(kafa, 0.02, 0.17, 0.24, kaftan.darkened(0.2) if not dusman else Color("3a0d0d"), Vector3(0, 0.26, 0))
	if dusman:
		Gorsel.kutu(kafa, Vector3(0.3, 0.12, 0.2), Color("111111"), Vector3(0, -0.08, -0.08))
	else:
		Gorsel.kutu(kafa, Vector3(0.09, 0.4, 0.07), Color("1a1410"), Vector3(0, -0.15, 0.15))
	# sadak
	var sadak := Gorsel.silindir(ust, 0.07, 0.06, 0.5, deri, Vector3(0.2, 0.3, 0.2), 8)
	sadak.rotation.z = -0.5
	# kollar: omuz düğümü, kol -Z yönüne uzanır
	_sol_kol = Gorsel.dugum(ust, Vector3(-0.3, 0.55, 0))
	Gorsel.kutu(_sol_kol, Vector3(0.13, 0.13, 0.6), kaftan, Vector3(0, 0, -0.3))
	Gorsel.kure(_sol_kol, 0.08, ten, Vector3(0, 0, -0.62))
	_sag_kol = Gorsel.dugum(ust, Vector3(0.3, 0.55, 0))
	Gorsel.kutu(_sag_kol, Vector3(0.13, 0.13, 0.32), kaftan, Vector3(0, 0, -0.16))
	_sag_on = Gorsel.dugum(_sag_kol, Vector3(0, 0, -0.32))
	Gorsel.kutu(_sag_on, Vector3(0.11, 0.11, 0.3), kaftan, Vector3(0, 0, -0.15))
	Gorsel.kure(_sag_on, 0.08, ten, Vector3(0, 0, -0.32))
	if dusman:
		_kilic = Gorsel.dugum(_sag_on, Vector3(0, 0, -0.32))
		Gorsel.kutu(_kilic, Vector3(0.05, 0.9, 0.09), Color("c8ccd2"), Vector3(0, 0.5, 0))
		Gorsel.kutu(_kilic, Vector3(0.2, 0.05, 0.1), Color("3a2a1e"), Vector3(0, 0.05, 0))
	else:
		_yay_kur()
	surus()

func _yay_kur() -> void:
	_yay = Gorsel.dugum(_sol_kol, Vector3(0, 0, -0.64))
	var ahsap := Color("6b3f1f")
	for s in [-1.0, 1.0]:
		var p := Gorsel.kutu(_yay, Vector3(0.05, 0.42, 0.06), ahsap, Vector3(0, 0.2 * s, 0.03))
		p.rotation.x = -0.28 * s
		var u := Gorsel.kutu(_yay, Vector3(0.04, 0.34, 0.05), ahsap.lightened(0.15), Vector3(0, 0.53 * s, 0.17))
		u.rotation.x = -0.75 * s
	_kiris_ust = Gorsel.kutu(_yay, Vector3(0.012, 0.68, 0.012), Color("e8e0d0"))
	_kiris_alt = Gorsel.kutu(_yay, Vector3(0.012, 0.68, 0.012), Color("e8e0d0"))
	_ok = Gorsel.dugum(_yay)
	var sap := Gorsel.kutu(_ok, Vector3(0.025, 0.025, 0.95), Color("d8c9a0"), Vector3(0, 0, -0.1))
	sap.name = "sap"
	Gorsel.kutu(_ok, Vector3(0.05, 0.05, 0.1), Color("9aa0a8"), Vector3(0, 0, -0.62))
	Gorsel.kutu(_ok, Vector3(0.09, 0.01, 0.14), Oyun.KIRMIZI, Vector3(0, 0, 0.3))
	cekis_yap(0.0, false)

func surus() -> void:
	_sol_kol.rotation = Vector3(-0.75, 0.25, 0)
	_sag_kol.rotation = Vector3(-0.8, -0.3, 0)
	_sag_on.rotation = Vector3(0.5, 0.2, 0)
	if _yay:
		_yay.rotation = Vector3(0.75, 0, 0.9)

## cekis 0..1; ok takılı mı
func cekis_yap(c: float, takili: bool) -> void:
	if _yay == null:
		return
	var geri := 0.3 + c * 0.42
	var yukari := 0.66
	for i in 2:
		var s := 1.0 if i == 0 else -1.0
		var k: MeshInstance3D = _kiris_ust if i == 0 else _kiris_alt
		var uc := Vector3(0, yukari * s, 0.3)
		var orta := Vector3(0, 0, geri)
		k.position = (uc + orta) * 0.5
		k.scale.y = uc.distance_to(orta) / 0.68
		k.rotation.x = atan2((orta.z - uc.z), (uc.y - orta.y)) * 1.0
	_ok.visible = takili
	_ok.position = Vector3(0, 0, geri - 0.42)

func nisan(c: float, takili: bool) -> void:
	_sol_kol.rotation = Vector3(0.0, 0.0, 0)
	_yay.rotation = Vector3.ZERO
	_sag_kol.rotation = Vector3(0.0, -0.9 - c * 0.5, 0)
	_sag_on.rotation = Vector3(0, 1.6 + c * 0.6, 0)
	cekis_yap(c, takili)

## düşman: kılıç kaldırma 0..1
func kilic_kaldir(k: float) -> void:
	_sag_kol.rotation = Vector3(lerp(-0.8, 1.9, k), -0.3, 0)
	_sag_on.rotation = Vector3(lerp(0.5, 0.0, k), 0.2, 0)
