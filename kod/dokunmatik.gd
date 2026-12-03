extends Control
## Dokunmatik kontrol: solda sürüş çubuğu, sağda bakış, sağ altta yay düğmesi.

const CUBUK_R := 78.0
const YAY_R := 60.0

var _cubuk_parmak := -1
var _cubuk_merkez := Vector2.ZERO
var _cubuk_uc := Vector2.ZERO
var _bak_parmak := -1
var _yay_parmak := -1

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _yay_merkez() -> Vector2:
	return size - Vector2(120, 130)

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if not Oyun.dokunmatik:
			Oyun.dokunmatik = true
		if Oyun.durum != Oyun.Durum.OYUN:
			return
		if e.pressed:
			if e.position.distance_to(_yay_merkez()) < YAY_R * 1.5 and _yay_parmak == -1:
				_yay_parmak = e.index
				Oyun.girdi_nisan = true
			elif e.position.x < size.x * 0.45 and _cubuk_parmak == -1:
				_cubuk_parmak = e.index
				_cubuk_merkez = e.position
				_cubuk_uc = e.position
			elif _bak_parmak == -1:
				_bak_parmak = e.index
		else:
			if e.index == _cubuk_parmak:
				_cubuk_parmak = -1
				Oyun.girdi_hareket = Vector2.ZERO
				Oyun.girdi_kosu = false
			if e.index == _bak_parmak:
				_bak_parmak = -1
			if e.index == _yay_parmak:
				_yay_parmak = -1
				Oyun.girdi_nisan = false
		queue_redraw()
	elif e is InputEventScreenDrag and Oyun.durum == Oyun.Durum.OYUN:
		if e.index == _cubuk_parmak:
			_cubuk_uc = e.position
			var v: Vector2 = (e.position - _cubuk_merkez) / CUBUK_R
			Oyun.girdi_kosu = v.length() > 1.25
			v = v.limit_length(1.0)
			Oyun.girdi_hareket = Vector2(v.x, -v.y)
			queue_redraw()
		elif e.index == _bak_parmak:
			Oyun.bak += e.relative * 0.0052
		elif e.index == _yay_parmak:
			Oyun.bak += e.relative * 0.0034

func _process(_d: float) -> void:
	visible = Oyun.dokunmatik and Oyun.durum == Oyun.Durum.OYUN
	if Oyun.durum != Oyun.Durum.OYUN:
		_cubuk_parmak = -1
		_bak_parmak = -1
		_yay_parmak = -1

func _draw() -> void:
	var beyaz := Color(1, 1, 1, 0.35)
	if _cubuk_parmak != -1:
		draw_arc(_cubuk_merkez, CUBUK_R, 0, TAU, 40, beyaz, 2.0, true)
		draw_arc(_cubuk_merkez, CUBUK_R * 1.3, 0, TAU, 40, Color(Oyun.ALTIN, 0.25), 1.0, true)
		var uc := _cubuk_merkez + (_cubuk_uc - _cubuk_merkez).limit_length(CUBUK_R * 1.3)
		draw_circle(uc, 26, Color(1, 1, 1, 0.3))
	else:
		draw_arc(Vector2(150, size.y - 150), CUBUK_R, 0, TAU, 40, Color(1, 1, 1, 0.16), 2.0, true)
	var ym := _yay_merkez()
	draw_circle(ym, YAY_R, Color(0, 0, 0, 0.25) if _yay_parmak == -1 else Color(Oyun.ALTIN, 0.35))
	draw_arc(ym, YAY_R, 0, TAU, 40, Color(Oyun.ALTIN, 0.8), 2.0, true)
	# yay simgesi
	draw_arc(ym + Vector2(-8, 0), 26, -1.1, 1.1, 16, Oyun.KREM, 3.0, true)
	draw_line(ym + Vector2(4, -23), ym + Vector2(4, 23), Oyun.KREM, 1.5)
	draw_line(ym + Vector2(-16, 0), ym + Vector2(26, 0), Oyun.KREM, 2.0)
