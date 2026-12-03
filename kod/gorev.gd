extends Node
## Görev akışı: talim → akın → bengü taşı → düello.

const Dunya := preload("res://kod/dunya.gd")

var adim := -1
var arayuz
var sahne: Node3D
var _isaret: MeshInstance3D
var _vurulan := 0
var _olen := 0
var _toplam_akinci := 4
var _dalga2 := false
var _kesifler: Array = []
var _ipucu_ani := 0.0

func basla() -> void:
	_isaret = Gorsel.silindir(sahne, 0.9, 0.9, 60.0, Color(Oyun.ALTIN, 0.28), Vector3.ZERO, 10)
	_isaret.material_override = _isaret.material_override.duplicate()
	_isaret.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_isaret.material_override.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_isaret.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_isaret.visible = false
	_kesifler = [
		{"yer": Dunya.BALBAL.lerp(Dunya.BENGU, 0.45), "r": 22.0, "kart": "balbal"},
	]
	Oyun.durum_degisti.connect(_durum)

func _durum() -> void:
	if Oyun.durum == Oyun.Durum.OYUN and adim == -1:
		_adim(0)

func _hedef(v2) -> void:
	if v2 == null:
		_isaret.visible = false
		arayuz.hedef_nokta = null
		return
	var p := Arazi.yere(v2.x, v2.y)
	_isaret.global_position = p + Vector3(0, 30, 0)
	_isaret.visible = true
	arayuz.hedef_nokta = p

func _adim(a: int) -> void:
	adim = a
	_ipucu_ani = Oyun.simdi()
	match a:
		0:
			arayuz.gorev_metni = "Talim alanına sür"
			_hedef(Dunya.TALIM + Vector2(0, 26))
			Oyun.soyle("Bilge Tonga", "Uyan, yiğit. Ötüken'in otu yeşil, lâkin ufuk tozlu. Atına bin, talim alanına var.", 6.0)
			get_tree().create_timer(7.0).timeout.connect(func(): Oyun.kart_ver("otuken"))
		1:
			arayuz.gorev_metni = "Hedefleri vur  0 / 3"
			_hedef(null)
			Oyun.soyle("Bilge Tonga", "Kirişi kulağına dek çek, nefesini tut, bırak. Üç hedefi de vur.", 5.5)
		2:
			arayuz.gorev_metni = "Akıncıları püskürt  0 / %d" % _toplam_akinci
			_hedef(null)
			Oyun.ses("boru")
			Oyun.soyle("Bilge Tonga", "Boru ötüyor! Kara Boy akıncıları obaya iniyor. Kılıcı kalkanı kolla, kalkınca kaç, sonra vur!", 6.5)
			_akinci_sal(2)
		3:
			arayuz.gorev_metni = "Bengü taşına var"
			_hedef(Dunya.BENGU + Vector2(4, 4))
			Oyun.soyle("Bilge Tonga", "Eline sağlık. Beyler toya çağrılacak. Sen batıya sür; bengü taşını gör, atalarının sözünü oku.", 7.0)
			get_tree().create_timer(8.0).timeout.connect(func(): Oyun.kart_ver("toy"))
		4:
			arayuz.gorev_metni = ""
			_hedef(null)
			Oyun.kart_ver("orhun")
			Oyun.soyle("", "\"Üstte mavi gök, altta yağız yer kılındıkta, ikisinin arasında insanoğlu kılınmış.\"", 7.0)
			get_tree().create_timer(8.0).timeout.connect(func(): Oyun.kart_ver("bilge_kagan"))
			get_tree().create_timer(17.0).timeout.connect(_duello)

func _akinci_sal(adet: int) -> void:
	var o: Vector3 = Oyun.oyuncu.global_position
	var aci := randf() * TAU
	for i in adet:
		var a := preload("res://kod/akinci.gd").new()
		sahne.add_child(a)
		var p := Vector2(o.x, o.z) + Vector2(cos(aci + i * 0.5), sin(aci + i * 0.5)) * 85.0
		p = p.limit_length(Arazi.YARICAP - 10.0)
		a.global_position = Arazi.yere(p.x, p.y)
		a.oldu.connect(_akinci_oldu)

func _akinci_oldu(_k) -> void:
	_olen += 1
	arayuz.gorev_metni = "Akıncıları püskürt  %d / %d" % [_olen, _toplam_akinci]
	if _olen >= 2 and not _dalga2:
		_dalga2 = true
		get_tree().create_timer(2.5).timeout.connect(func(): _akinci_sal(_toplam_akinci - 2))
	if _olen >= _toplam_akinci:
		get_tree().create_timer(2.0).timeout.connect(func(): _adim(3))

func hedef_vuruldu(_h) -> void:
	_vurulan += 1
	if adim <= 1:
		arayuz.gorev_metni = "Hedefleri vur  %d / 3" % _vurulan
		if _vurulan >= 3:
			get_tree().create_timer(1.5).timeout.connect(func(): _adim(2))

func _duello() -> void:
	Oyun.durum_yap(Oyun.Durum.DUELLO)
	var sorular: Array = Oyun.veri.get("sorular", [])
	arayuz.duello(sorular, func(dogru):
		Oyun.net = dogru
		Oyun.durum_yap(Oyun.Durum.BITIS)
		arayuz.bitis(dogru, sorular.size(), Oyun.kartlar.size()))

func _process(_d: float) -> void:
	if Oyun.durum != Oyun.Durum.OYUN or Oyun.oyuncu == null:
		return
	var p: Vector3 = Oyun.oyuncu.global_position
	var p2 := Vector2(p.x, p.z)
	for k in _kesifler:
		if not k.has("tamam") and p2.distance_to(k["yer"]) < k["r"]:
			k["tamam"] = true
			Oyun.kart_ver(k["kart"])
	match adim:
		0:
			if p2.distance_to(Dunya.TALIM + Vector2(0, 26)) < 14.0:
				_adim(1)
		1:
			if Oyun.simdi() - _ipucu_ani > 25.0:
				_ipucu_ani = Oyun.simdi()
				Oyun.soyle("", "Yay düğmesine basılı tut, nişan al, bırak.", 4.0)
		2:
			if Oyun.oyuncu.ok_sayisi == 0 and Oyun.simdi() - _ipucu_ani > 12.0:
				_ipucu_ani = Oyun.simdi()
				Oyun.soyle("", "Okun bitti. Yere saplanan okların yanından geçerek topla.", 4.0)
		3:
			if p2.distance_to(Dunya.BENGU) < 11.0:
				_adim(4)
