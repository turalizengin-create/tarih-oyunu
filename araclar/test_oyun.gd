extends SceneTree
## Oyunu baştan sona kendi kendine oynayan test. Çalıştırma:
##   godot --headless --fixed-fps 30 -s araclar/test_oyun.gd
var Dunya
var Oyun: Node

var kare := 0
var basladi := false
var gorev
var arayuz
var nisan_sayac := 0
var son_adim := -2
var olay: Array = []
var hasar_toplam := 0.0
var son_can := 100.0
var atilan := 0

func _initialize() -> void:
	change_scene_to_file("res://sahne/ana.tscn")

func _bul(tur_yolu: String):
	for c in current_scene.get_children():
		if c.get_script() and c.get_script().resource_path == tur_yolu:
			return c
	return null

func _yonel(hedef: Vector3, sur: bool) -> void:
	var o = Oyun.oyuncu
	var kp: Vector3 = Oyun.kamera.global_position if not sur else o.global_position + Vector3(0, 2.3, 0)
	var v := hedef - kp
	o.kam_yon = atan2(-v.x, -v.z)
	o.kam_egim = atan2(v.y, Vector2(v.x, v.z).length())
	o._son_bak = Oyun.simdi()

func _process(_d: float) -> bool:
	kare += 1
	if Oyun == null:
		Oyun = root.get_node_or_null("Oyun")
		Dunya = load("res://kod/dunya.gd")
		return false
	if current_scene == null or Oyun.oyuncu == null:
		return false
	if not basladi:
		basladi = true
		gorev = _bul("res://kod/gorev.gd")
		arayuz = _bul("res://kod/arayuz.gd")
		arayuz._orta_temizle()
		Oyun.dokunmatik = true  # klavye okumasını kapat, girdiyi test yazar
		Oyun.durum_yap(Oyun.Durum.OYUN)
	var o = Oyun.oyuncu
	if o.can < son_can:
		hasar_toplam += son_can - o.can
	son_can = o.can
	if gorev.adim != son_adim:
		son_adim = gorev.adim
		olay.append("kare %d: adım %d (ok %d, can %d)" % [kare, son_adim, o.ok_sayisi, int(o.can)])
		print(olay[-1])
	Oyun.girdi_hareket = Vector2.ZERO
	Oyun.girdi_kosu = false
	if Oyun.durum == Oyun.Durum.OYUN:
		match gorev.adim:
			0:
				var h := Arazi.yere(Dunya.TALIM.x, Dunya.TALIM.y + 26)
				_yonel(h, true)
				Oyun.girdi_hareket = Vector2(0, 1)
				Oyun.girdi_kosu = true
			1, 2:
				var en = null
				var en_u := 1e9
				for h in Oyun.hedefler:
					if is_instance_valid(h) and h.canli():
						var u: float = o.global_position.distance_to(h.merkez())
						if u < en_u:
							en_u = u
							en = h
				if gorev.adim == 2:
					Oyun.girdi_hareket = Vector2(0, 1)
				if en != null and en_u < 60.0:
					_yonel(en.merkez(), false)
					nisan_sayac += 1
					Oyun.girdi_nisan = nisan_sayac % 34 < 26
					if nisan_sayac % 34 == 26:
						atilan += 1
				else:
					Oyun.girdi_nisan = false
					if en != null:
						_yonel(en.merkez(), true)
						Oyun.girdi_hareket = Vector2(0, 1)
			3:
				Oyun.girdi_nisan = false
				_yonel(Arazi.yere(Dunya.BENGU.x, Dunya.BENGU.y), true)
				Oyun.girdi_hareket = Vector2(0, 1)
				Oyun.girdi_kosu = true
			_:
				Oyun.girdi_nisan = false
	elif Oyun.durum == Oyun.Durum.DUELLO and kare % 20 == 0:
		for b in arayuz.find_children("*", "Button", true, false):
			if not b.disabled and b.is_inside_tree():
				b.pressed.emit()
				break
	elif Oyun.durum == Oyun.Durum.BITIS:
		print("BİTTİ kare=%d net=%d kart=%d atılan_ok=%d kalan_ok=%d alınan_hasar=%d" % [kare, Oyun.net, Oyun.kartlar.size(), atilan, o.ok_sayisi, int(hasar_toplam)])
		print("TEST GEÇTİ")
		return true
	if kare > 30 * 60 * 8:
		print("ZAMAN AŞIMI adım=%d düşman=%d hedef=%d ok=%d can=%d atılan=%d" % [gorev.adim, Oyun.dusmanlar.size(), Oyun.hedefler.size(), o.ok_sayisi, int(o.can), atilan])
		print("TEST KALDI")
		return true
	return false
