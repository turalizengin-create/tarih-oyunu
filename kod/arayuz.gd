extends CanvasLayer
## Sade arayüz: can, dayanıklılık, ok, görev satırı, pusula, altyazı, Defter kartı, düello.

var gorev_metni := ""
var hedef_nokta = null
var _cizim: Control
var _gorev: Label
var _altyazi: Label
var _diyalog: PanelContainer
var _diyalog_portre: TextureRect
var _diyalog_ad: Label
var _kart_tur: Label
var _kart_portre: TextureRect
var _altyazi_bitis := 0.0
var _kart: PanelContainer
var _kart_baslik: Label
var _kart_metin: Label
var _kart_bitis := 0.0
var _orta: Control
var _yazi: Font

func _ready() -> void:
	_yazi = ThemeDB.fallback_font
	_cizim = Control.new()
	_cizim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cizim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cizim.draw.connect(_ciz)
	add_child(_cizim)
	_gorev = _etiket(18, Oyun.KREM)
	_gorev.position = Vector2(28, 22)
	add_child(_gorev)
	_diyalog = PanelContainer.new()
	var ds := _kutu_stili(Color(0.07, 0.06, 0.05, 0.82))
	ds.set_content_margin_all(12)
	_diyalog.add_theme_stylebox_override("panel", ds)
	_diyalog.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_diyalog.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_diyalog.grow_vertical = Control.GROW_DIRECTION_END
	_diyalog.offset_top = 74
	_diyalog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_diyalog.modulate.a = 0.0
	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 16)
	_diyalog.add_child(dh)
	_diyalog_portre = TextureRect.new()
	_diyalog_portre.custom_minimum_size = Vector2(104, 104)
	_diyalog_portre.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_diyalog_portre.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dh.add_child(_diyalog_portre)
	var dv := VBoxContainer.new()
	dv.alignment = BoxContainer.ALIGNMENT_CENTER
	dh.add_child(dv)
	_diyalog_ad = _etiket(15, Oyun.ALTIN)
	dv.add_child(_diyalog_ad)
	_altyazi = _etiket(20, Color("f3ecdf"))
	_altyazi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_altyazi.custom_minimum_size = Vector2(620, 0)
	dv.add_child(_altyazi)
	add_child(_diyalog)
	_kart_kur()
	Oyun.altyazi.connect(_altyazi_goster)
	Oyun.kart_kazanildi.connect(_kart_goster)
	baslangic_ekrani()

func _etiket(boy: int, renk: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", boy)
	l.add_theme_color_override("font_color", renk)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 5)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _kutu_stili(renk := Color(0.09, 0.08, 0.07, 0.86)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = renk
	s.border_color = Oyun.ALTIN
	s.set_border_width_all(1)
	s.set_corner_radius_all(4)
	s.set_content_margin_all(18)
	return s

func _kart_kur() -> void:
	_kart = PanelContainer.new()
	_kart.add_theme_stylebox_override("panel", _kutu_stili())
	_kart.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_kart.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_kart.grow_vertical = Control.GROW_DIRECTION_BOTH
	_kart.offset_right = -28
	_kart.custom_minimum_size = Vector2(340, 0)
	_kart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_kart.add_child(v)
	_kart_tur = _etiket(13, Oyun.ALTIN)
	v.add_child(_kart_tur)
	_kart_portre = TextureRect.new()
	_kart_portre.custom_minimum_size = Vector2(304, 200)
	_kart_portre.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_kart_portre.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	v.add_child(_kart_portre)
	_kart_baslik = _etiket(24, Oyun.KREM)
	v.add_child(_kart_baslik)
	_kart_metin = _etiket(16, Color("d8d0c0"))
	_kart_metin.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_kart_metin.custom_minimum_size = Vector2(304, 0)
	v.add_child(_kart_metin)
	_kart.modulate.a = 0.0
	add_child(_kart)

func _altyazi_goster(kim: String, metin: String, sure: float) -> void:
	_altyazi.text = metin
	_diyalog_ad.text = kim.to_upper() if kim != "" else ""
	_diyalog_ad.visible = kim != ""
	var p := _portre(Oyun.veri.get("kisiler", {}).get(kim, ""))
	_diyalog_portre.texture = p
	_diyalog_portre.visible = p != null
	_altyazi.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if p != null else HORIZONTAL_ALIGNMENT_CENTER
	_diyalog.reset_size()
	_altyazi_bitis = Oyun.simdi() + sure
	create_tween().tween_property(_diyalog, "modulate:a", 1.0, 0.25)

func _portre(ad: String) -> Texture2D:
	if ad == "":
		return null
	var yol := "res://sanat/portre/%s.svg" % ad
	return load(yol) if ResourceLoader.exists(yol) else null

func _kart_goster(k: Dictionary) -> void:
	_kart_tur.text = "%s  ·  DEFTER'E EKLENDİ" % k.get("tur", "BİLGİ KARTI")
	var p := _portre(k.get("portre", ""))
	_kart_portre.texture = p
	_kart_portre.visible = p != null
	_kart.reset_size()
	_kart_baslik.text = k.get("baslik", "")
	_kart_metin.text = k.get("metin", "")
	_kart_bitis = Oyun.simdi() + 9.0
	create_tween().tween_property(_kart, "modulate:a", 1.0, 0.35)

func _process(_d: float) -> void:
	var t := Oyun.simdi()
	if _diyalog.modulate.a > 0.99 and t > _altyazi_bitis:
		create_tween().tween_property(_diyalog, "modulate:a", 0.0, 0.5)
	if _kart.modulate.a > 0.99 and t > _kart_bitis:
		create_tween().tween_property(_kart, "modulate:a", 0.0, 0.6)
	_gorev.text = gorev_metni
	_diyalog.visible = not Oyun.vitrin
	_kart.visible = not Oyun.vitrin
	_gorev.visible = Oyun.durum == Oyun.Durum.OYUN
	_cizim.queue_redraw()

func _cubuk(yer: Vector2, en: float, oran: float, renk: Color) -> void:
	_cizim.draw_rect(Rect2(yer, Vector2(en, 5)), Color(0, 0, 0, 0.45))
	_cizim.draw_rect(Rect2(yer, Vector2(en * clamp(oran, 0.0, 1.0), 5)), renk)

func _ciz() -> void:
	if Oyun.durum != Oyun.Durum.OYUN or Oyun.oyuncu == null:
		return
	var o = Oyun.oyuncu
	var b := _cizim.size
	_cubuk(Vector2(28, b.y - 44), 220, o.can / 100.0, Oyun.KIRMIZI.lightened(0.15))
	_cubuk(Vector2(28, b.y - 32), 220, o.dayaniklilik / 100.0, Oyun.ALTIN)
	if not Oyun.dokunmatik:
		var m := "%d" % o.ok_sayisi
		_cizim.draw_string(_yazi, Vector2(b.x - 92, b.y - 30), m, HORIZONTAL_ALIGNMENT_RIGHT, 60, 30, Oyun.KREM)
		_cizim.draw_string(_yazi, Vector2(b.x - 92, b.y - 60), "OK", HORIZONTAL_ALIGNMENT_RIGHT, 60, 12, Oyun.ALTIN)
	else:
		_cizim.draw_string(_yazi, Vector2(b.x - 210, 44), "OK  %d" % o.ok_sayisi, HORIZONTAL_ALIGNMENT_RIGHT, 180, 20, Oyun.KREM)
	# pusula
	var px := b.x / 2
	var en := 300.0
	_cizim.draw_line(Vector2(px - en / 2, 30), Vector2(px + en / 2, 30), Color(1, 1, 1, 0.35), 1.0)
	var yonler := {"K": 0.0, "B": PI / 2, "G": PI, "D": -PI / 2}
	for ad in yonler:
		var f := angle_difference(o.kam_yon, yonler[ad])
		if abs(f) < 1.2:
			var x: float = px - f / 1.2 * en / 2
			_cizim.draw_string(_yazi, Vector2(x - 20, 24), ad, HORIZONTAL_ALIGNMENT_CENTER, 40, 13, Color(1, 1, 1, 0.7))
			_cizim.draw_line(Vector2(x, 28), Vector2(x, 34), Color(1, 1, 1, 0.6), 1.0)
	if hedef_nokta is Vector3:
		var v: Vector3 = hedef_nokta - o.global_position
		var kerteriz := atan2(-v.x, -v.z)
		var f: float = clamp(angle_difference(o.kam_yon, kerteriz), -1.2, 1.2)
		var x: float = px - f / 1.2 * en / 2
		var pts := PackedVector2Array([Vector2(x, 23), Vector2(x + 7, 30), Vector2(x, 37), Vector2(x - 7, 30)])
		_cizim.draw_colored_polygon(pts, Oyun.ALTIN)
		_cizim.draw_string(_yazi, Vector2(x - 40, 54), "%d m" % int(v.length()), HORIZONTAL_ALIGNMENT_CENTER, 80, 12, Oyun.KREM)
	# nişangâh
	if o.nisanda:
		var c := b / 2
		var r: float = lerp(26.0, 7.0, o.cekis)
		_cizim.draw_arc(c, r, 0, TAU, 32, Color(1, 1, 1, 0.85), 1.5, true)
		_cizim.draw_circle(c, 1.8, Oyun.ALTIN)
		_cizim.draw_arc(c, 34.0, -PI / 2, -PI / 2 + TAU * o.odak, 32, Color(Oyun.ALTIN, 0.6), 1.5, true)
	if Oyun.simdi() - o._hasar_ani < 0.35:
		_cizim.draw_rect(Rect2(Vector2.ZERO, b), Color(0.6, 0.05, 0.02, 0.22))

# ---------- tam ekran paneller ----------

func _orta_temizle() -> void:
	if _orta and is_instance_valid(_orta):
		_orta.queue_free()
	_orta = null

func _orta_panel(karartma := 0.55) -> VBoxContainer:
	_orta_temizle()
	_orta = ColorRect.new()
	_orta.color = Color(0.05, 0.04, 0.03, karartma)
	_orta.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_orta)
	var m := CenterContainer.new()
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	_orta.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(620, 0)
	m.add_child(v)
	return v

func _dugme(metin: String) -> Button:
	var d := Button.new()
	d.text = metin
	d.add_theme_font_size_override("font_size", 20)
	d.add_theme_color_override("font_color", Oyun.KREM)
	d.add_theme_stylebox_override("normal", _kutu_stili(Color(0.12, 0.1, 0.08, 0.9)))
	d.add_theme_stylebox_override("hover", _kutu_stili(Color(0.25, 0.19, 0.1, 0.95)))
	d.add_theme_stylebox_override("pressed", _kutu_stili(Color(0.35, 0.25, 0.1, 0.95)))
	d.add_theme_stylebox_override("disabled", _kutu_stili(Color(0.1, 0.1, 0.1, 0.8)))
	d.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	d.alignment = HORIZONTAL_ALIGNMENT_LEFT
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return d

func baslangic_ekrani() -> void:
	var v := _orta_panel(0.35)
	var b := _etiket(64, Oyun.KREM)
	b.text = "ÖTÜKEN"
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var a := _etiket(18, Oyun.ALTIN)
	a.text = "Bozkırın Çağrısı  ·  Çağ 1 ön gösterim"
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var bos := Control.new()
	bos.custom_minimum_size = Vector2(0, 30)
	v.add_child(bos)
	var d := _dugme("Başla")
	d.alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.pressed.connect(func():
		_orta_temizle()
		Oyun.durum_yap(Oyun.Durum.OYUN)
		if not Oyun.dokunmatik:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED)
	v.add_child(d)
	var k := _etiket(14, Color(1, 1, 1, 0.75))
	k.text = "Klavye: WASD sür · Shift dörtnal · fare bak · sol tık bas-çek-bırak: ok\nTelefon: sol başparmak sür · sağda bak · yay düğmesi bas-sürükle-bırak"
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(k)

func duello(sorular: Array, bitince: Callable) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_soru_goster(sorular, 0, 0, bitince)

func _soru_goster(sorular: Array, i: int, dogru_sayisi: int, bitince: Callable) -> void:
	if i >= sorular.size():
		_orta_temizle()
		bitince.call(dogru_sayisi)
		return
	var s: Dictionary = sorular[i]
	var v := _orta_panel(0.7)
	var ust := _etiket(14, Oyun.ALTIN)
	ust.text = "DÜELLO  ·  %d / %d" % [i + 1, sorular.size()]
	v.add_child(ust)
	var soru := _etiket(24, Oyun.KREM)
	soru.text = s["soru"]
	soru.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	soru.custom_minimum_size = Vector2(620, 0)
	v.add_child(soru)
	var dugmeler: Array = []
	var sonuc := _etiket(16, Color("d8d0c0"))
	sonuc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sonuc.custom_minimum_size = Vector2(620, 0)
	for j in s["siklar"].size():
		var d := _dugme("%s)  %s" % ["ABCD"[j], s["siklar"][j]])
		dugmeler.append(d)
		v.add_child(d)
		d.pressed.connect(func():
			for x in dugmeler:
				x.disabled = true
			var dogru: int = int(s["dogru"])
			dugmeler[dogru].add_theme_stylebox_override("disabled", _kutu_stili(Color(0.16, 0.36, 0.18, 0.95)))
			var yeni := dogru_sayisi
			if j == dogru:
				yeni += 1
				sonuc.text = "Doğru. Net +1"
				Oyun.ses("dogru")
			else:
				dugmeler[j].add_theme_stylebox_override("disabled", _kutu_stili(Color(0.42, 0.13, 0.1, 0.95)))
				sonuc.text = "Çeldiriciye takıldın. Doğrusu: %s" % s["siklar"][dogru]
				Oyun.ses("yanlis")
			var devam := _dugme("Devam")
			devam.alignment = HORIZONTAL_ALIGNMENT_CENTER
			devam.pressed.connect(func(): _soru_goster(sorular, i + 1, yeni, bitince))
			v.add_child(devam))
	v.add_child(sonuc)

func bitis(dogru: int, toplam: int, kart_sayisi: int) -> void:
	var v := _orta_panel(0.75)
	var b := _etiket(40, Oyun.KREM)
	b.text = "Oba güvende"
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var a := _etiket(20, Oyun.ALTIN)
	a.text = "Net: %d / %d   ·   Defter: %d kart" % [dogru, toplam, kart_sayisi]
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var m := _etiket(16, Color("d8d0c0"))
	m.text = "Bu bir ön gösterimdir. Sırada: bozkurt yoldaşı, kılıç, üç boyun birleşmesi."
	m.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(m)
	var d := _dugme("Yeniden oyna")
	d.alignment = HORIZONTAL_ALIGNMENT_CENTER
	d.pressed.connect(func():
		Oyun.kartlar.clear()
		Oyun.dusmanlar.clear()
		Oyun.hedefler.clear()
		Oyun.saldiran = null
		Oyun.durum = Oyun.Durum.BASLANGIC
		get_tree().reload_current_scene())
	v.add_child(d)
