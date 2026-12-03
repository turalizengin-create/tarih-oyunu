class_name AtGorsel
extends Node3D
## Şekillerden kurulmuş, adımı hıza göre canlanan at. İleri yön: -Z.

var faz := 0.0
var _govde: Node3D
var _bacak: Array = []
var _diz: Array = []
var _boyun: Node3D
var _kuyruk: Node3D
var renk: Color

func _init(r := Color("7a4a2a")) -> void:
	renk = r

func _ready() -> void:
	var koyu := renk.darkened(0.55)
	_govde = Gorsel.dugum(self, Vector3(0, 1.25, 0))
	var g := Gorsel.kapsul(_govde, 0.36, 1.75, renk)
	g.rotation.x = PI / 2
	Gorsel.kutu(_govde, Vector3(0.62, 0.5, 0.75), renk, Vector3(0, 0.02, 0.45))
	Gorsel.kutu(_govde, Vector3(0.58, 0.5, 0.6), renk, Vector3(0, 0.05, -0.5))
	# eyer ve örtü
	Gorsel.kutu(_govde, Vector3(0.74, 0.08, 0.8), Oyun.KIRMIZI, Vector3(0, 0.36, 0.05))
	Gorsel.kutu(_govde, Vector3(0.5, 0.12, 0.55), Color("3b2a1c"), Vector3(0, 0.43, 0.05))
	_boyun = Gorsel.dugum(_govde, Vector3(0, 0.2, -0.75))
	var b := Gorsel.kutu(_boyun, Vector3(0.3, 0.95, 0.42), renk, Vector3(0, 0.4, -0.18))
	b.rotation.x = -0.55
	Gorsel.kutu(_boyun, Vector3(0.08, 0.9, 0.16), koyu, Vector3(0, 0.5, 0.02)).rotation.x = -0.55
	var kafa := Gorsel.dugum(_boyun, Vector3(0, 0.82, -0.5))
	Gorsel.kutu(kafa, Vector3(0.26, 0.3, 0.62), renk, Vector3(0, 0, -0.2)).rotation.x = 0.5
	Gorsel.kutu(kafa, Vector3(0.2, 0.2, 0.2), koyu, Vector3(0, -0.2, -0.5))
	Gorsel.kutu(kafa, Vector3(0.06, 0.16, 0.06), renk, Vector3(0.09, 0.22, 0.0))
	Gorsel.kutu(kafa, Vector3(0.06, 0.16, 0.06), renk, Vector3(-0.09, 0.22, 0.0))
	_kuyruk = Gorsel.dugum(_govde, Vector3(0, 0.15, 0.9))
	Gorsel.kutu(_kuyruk, Vector3(0.12, 0.8, 0.12), koyu, Vector3(0, -0.38, 0.06))
	_kuyruk.rotation.x = 0.35
	for i in 4:
		var on := i < 2
		var x := 0.2 if i % 2 == 0 else -0.2
		var kalca := Gorsel.dugum(_govde, Vector3(x, -0.2, -0.55 if on else 0.6))
		Gorsel.kutu(kalca, Vector3(0.17, 0.55, 0.2), renk, Vector3(0, -0.27, 0))
		var diz := Gorsel.dugum(kalca, Vector3(0, -0.54, 0))
		Gorsel.kutu(diz, Vector3(0.12, 0.5, 0.13), renk.darkened(0.15), Vector3(0, -0.25, 0))
		Gorsel.kutu(diz, Vector3(0.15, 0.1, 0.17), koyu, Vector3(0, -0.5, 0))
		_bacak.append(kalca)
		_diz.append(diz)

## hiz_orani: 0 durma, 1 tam dörtnal
func guncelle(hiz: float, dt: float) -> void:
	var o: float = clamp(hiz / 17.0, 0.0, 1.0)
	faz += dt * (2.5 + hiz * 0.85) * (1.0 if hiz > 0.2 else 0.0)
	var genlik: float = lerp(0.0, 0.85, clamp(hiz / 9.0, 0.0, 1.0))
	var kayma := [0.0, 0.35, PI * 0.9, PI * 0.9 + 0.35] if o > 0.45 else [0.0, PI, PI, 0.0]
	for i in 4:
		var a := sin(faz + kayma[i])
		_bacak[i].rotation.x = a * genlik
		_diz[i].rotation.x = -max(0.0, cos(faz + kayma[i])) * genlik * 1.3 * (1.0 if i < 2 else -0.6)
	var zipla := sin(faz * (1.0 if o > 0.45 else 2.0))
	_govde.position.y = 1.25 + zipla * 0.06 * o + abs(zipla) * 0.02
	_govde.rotation.x = sin(faz + 0.6) * 0.07 * o
	_boyun.rotation.x = -0.25 * o + sin(faz) * 0.08 * o + (sin(Oyun.simdi() * 0.7) * 0.03 if hiz < 0.2 else 0.0)
	_kuyruk.rotation.x = 0.35 + 0.7 * o + sin(faz * 0.5) * 0.1
	_kuyruk.rotation.z = sin(Oyun.simdi() * 1.3) * 0.12

func eyer_yuksekligi() -> float:
	return _govde.position.y + 0.48

func govde_egimi() -> float:
	return _govde.rotation.x
