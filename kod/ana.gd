extends Node3D
## Ana sahne: dünyayı, oyuncuyu, arayüzü ve görevi kurar.

const Dunya := preload("res://kod/dunya.gd")

func _ready() -> void:
	randomize()
	Oyun.dusmanlar.clear()
	Oyun.hedefler.clear()
	var dunya := Dunya.new()
	add_child(dunya)
	var oyuncu := preload("res://kod/oyuncu.gd").new()
	add_child(oyuncu)
	oyuncu.global_position = Arazi.yere(0, 14)
	oyuncu.yon = -1.2
	oyuncu.kam_yon = -1.2
	var arayuz := preload("res://kod/arayuz.gd").new()
	add_child(arayuz)
	arayuz.add_child(preload("res://kod/dokunmatik.gd").new())
	var gorev := preload("res://kod/gorev.gd").new()
	gorev.arayuz = arayuz
	gorev.sahne = self
	add_child(gorev)
	gorev.basla()
	for i in 3:
		var h := preload("res://kod/hedef_tahtasi.gd").new()
		add_child(h)
		h.global_position = Arazi.yere(Dunya.TALIM.x - 9.0 + i * 9.0, Dunya.TALIM.y - i * 4.0)
		h.vuruldu.connect(gorev.hedef_vuruldu)
	# obadaki insanlar
	var bilge := BiniciGorsel.new(Color.WHITE, false, true, "bilge")
	add_child(bilge)
	bilge.global_position = Arazi.yere(2.5, 3.0)
	bilge.rotation.y = 2.6
	if OS.has_feature("web") and JavaScriptBridge.eval("new URLSearchParams(location.search).has('oto')", true):
		arayuz._orta_temizle()
		Oyun.durum_yap(Oyun.Durum.OYUN)
		Oyun.vitrin = JavaScriptBridge.eval("new URLSearchParams(location.search).has('vitrin')", true)
		if Oyun.vitrin:
			Oyun.vitrin_aci = float(JavaScriptBridge.eval("new URLSearchParams(location.search).get('vitrin')", true))
			oyuncu.global_position = Arazi.yere(30, 40)
			var i := 0
			for g in ["yigit", "akinci", "bilge"]:
				var k := BiniciGorsel.new(Color.WHITE, g == "akinci", true, g)
				add_child(k)
				k.global_position = oyuncu.global_position + oyuncu.ileri().rotated(Vector3.UP, 1.2) * (2.2 + i * 1.3) + oyuncu.ileri() * 1.0
				k.global_position.y = Arazi.yukseklik(k.global_position.x, k.global_position.z)
				k.rotation.y = oyuncu.yon + Oyun.vitrin_aci
				i += 1
		var a = JavaScriptBridge.eval("new URLSearchParams(location.search).get('adim')", true)
		if a != null:
			gorev._adim(int(a))
