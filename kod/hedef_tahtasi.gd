extends Node3D
## Talim hedefi: saman kalkan, vurulunca sallanır.

signal vuruldu(kim)

var _vuruldu := false
var _govde: Node3D

func _ready() -> void:
	Gorsel.kutu(self, Vector3(0.12, 1.6, 0.12), Color("5a3d24"), Vector3(-0.5, 0.8, 0.15))
	Gorsel.kutu(self, Vector3(0.12, 1.6, 0.12), Color("5a3d24"), Vector3(0.5, 0.8, 0.15))
	_govde = Gorsel.dugum(self, Vector3(0, 1.7, 0))
	for i in 3:
		var r := 0.85 - i * 0.28
		var c := Gorsel.silindir(_govde, r, r, 0.14 + i * 0.02, [Oyun.KREM, Oyun.KIRMIZI, Oyun.ALTIN][i], Vector3.ZERO, 16)
		c.rotation.x = PI / 2
	Oyun.hedefler.append(self)

func canli() -> bool:
	return not _vuruldu

func merkez() -> Vector3:
	return global_position + Vector3(0, 1.7, 0)

func hiz_vektoru() -> Vector3:
	return Vector3.ZERO

func bolgeler() -> Array:
	return [[merkez(), 0.3, true], [merkez(), 0.95, false]]

func sapla_dugumu() -> Node3D:
	return _govde

func ok_isabet(_n: Vector3, _k: bool, _y: Vector3) -> void:
	_vuruldu = true
	Oyun.hedefler.erase(self)
	var tw := create_tween()
	tw.tween_property(_govde, "rotation:x", -0.5, 0.08)
	tw.tween_property(_govde, "rotation:x", 0.25, 0.15)
	tw.tween_property(_govde, "rotation:x", 0.0, 0.2)
	vuruldu.emit(self)
