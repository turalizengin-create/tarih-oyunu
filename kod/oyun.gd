extends Node
## Ortak oyun durumu, girdi ve zaman ölçeği. Autoload: Oyun

signal kart_kazanildi(kart: Dictionary)
signal altyazi(kim: String, metin: String, sure: float)
signal sarsinti(guc: float)
signal durum_degisti

enum Durum { BASLANGIC, OYUN, DUELLO, BITIS }

const ALTIN := Color("d9a441")
const KIRMIZI := Color("a8322a")
const GOK := Color("2f6f9f")
const KREM := Color("efe3c8")
const KOYU := Color("1d1a17")

var durum: Durum = Durum.BASLANGIC
var girdi_hareket := Vector2.ZERO
var girdi_kosu := false
var girdi_nisan := false
var bak := Vector2.ZERO
var dokunmatik := false
var vitrin := false
var vitrin_aci := 0.0

var oyuncu: Node3D
var kamera: Camera3D
var dusmanlar: Array = []
var hedefler: Array = []
var saldiran: Node = null
var son_saldiri := -10.0

var kartlar: Array = []
var net := 0
var veri: Dictionary = {}

var nisan_yavas := false
var _kritik_bitis := 0.0
var _hitstop_bitis := 0.0
var _sesler: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var f := FileAccess.open("res://veri/cag1.json", FileAccess.READ)
	if f:
		veri = JSON.parse_string(f.get_as_text())

var _saat := 0.0

## Zaman ölçeğinden etkilenmeyen oyun saati (saniye).
func simdi() -> float:
	return _saat

func _process(d: float) -> void:
	_saat += min(d / max(Engine.time_scale, 0.01), 0.25)
	var t := simdi()
	var s := 1.0
	if nisan_yavas and durum == Durum.OYUN:
		s = 0.45
	if t < _kritik_bitis:
		s = 0.25
	if t < _hitstop_bitis:
		s = 0.03
	Engine.time_scale = s

func hitstop(sure := 0.045) -> void:
	_hitstop_bitis = simdi() + sure

func kritik_an(sure := 0.4) -> void:
	_kritik_bitis = simdi() + sure

func durum_yap(d: Durum) -> void:
	durum = d
	durum_degisti.emit()

func kart_ver(kimlik: String) -> void:
	for k in kartlar:
		if k.get("kimlik") == kimlik:
			return
	for k in veri.get("kartlar", []):
		if k.get("kimlik") == kimlik:
			kartlar.append(k)
			kart_kazanildi.emit(k)
			ses("kart")
			return

func soyle(kim: String, metin: String, sure := 4.5) -> void:
	altyazi.emit(kim, metin, sure)

func saldiri_izni(kim: Node) -> bool:
	if saldiran != null and is_instance_valid(saldiran):
		return false
	if simdi() - son_saldiri < 1.6:
		return false
	saldiran = kim
	return true

func saldiri_bitti(kim: Node) -> void:
	if saldiran == kim:
		saldiran = null
		son_saldiri = simdi()

func ses(ad: String, yer = null, perde := 1.0, db := 0.0) -> void:
	if not _sesler.has(ad):
		var s = null
		for uz in ["ogg", "wav", "mp3"]:
			var yol := "res://ses/%s.%s" % [ad, uz]
			if ResourceLoader.exists(yol):
				s = load(yol)
				break
		_sesler[ad] = s
	var akis = _sesler[ad]
	if akis == null:
		return
	var p
	if yer is Vector3:
		p = AudioStreamPlayer3D.new()
		p.unit_size = 14.0
		p.max_distance = 160.0
	else:
		p = AudioStreamPlayer.new()
	p.stream = akis
	p.pitch_scale = perde * randf_range(0.95, 1.05)
	p.volume_db = db
	add_child(p)
	if yer is Vector3:
		p.global_position = yer
	p.finished.connect(p.queue_free)
	p.play()
