class_name Arazi
## Yükseklik fonksiyonu: fizik motoru yerine her şey buna göre yere basar.

const YARICAP := 300.0
static var _g: FastNoiseLite

static func _hazirla() -> void:
	_g = FastNoiseLite.new()
	_g.seed = 732
	_g.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_g.frequency = 0.008
	_g.fractal_octaves = 3

static func yukseklik(x: float, z: float) -> float:
	if _g == null:
		_hazirla()
	var r := sqrt(x * x + z * z)
	var kenar := smoothstep(140.0, 360.0, r)
	var h := _g.get_noise_2d(x, z) * (2.2 + 12.0 * kenar)
	h += kenar * kenar * 34.0 * (0.65 + 0.35 * _g.get_noise_2d(x * 0.4 + 500.0, z * 0.4))
	var kuzey := smoothstep(170.0, 400.0, -z)
	h += kuzey * kuzey * 90.0
	return h

static func normal(x: float, z: float) -> Vector3:
	var e := 1.5
	var dx := yukseklik(x + e, z) - yukseklik(x - e, z)
	var dz := yukseklik(x, z + e) - yukseklik(x, z - e)
	return Vector3(-dx, 2.0 * e, -dz).normalized()

static func yere(x: float, z: float) -> Vector3:
	return Vector3(x, yukseklik(x, z), z)
