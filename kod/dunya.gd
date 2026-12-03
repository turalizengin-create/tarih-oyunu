extends Node3D
## Bozkır: arazi, gök, ışık, ot, oba, bengü taşı.

const OBA := Vector2(0, 0)
const TALIM := Vector2(70, -25)
const BENGU := Vector2(-150, -95)
const BALBAL := Vector2(-95, -55)

func _ready() -> void:
	_gok()
	_arazi()
	_ot()
	_kayalar()
	_oba()
	_bengu()

func _gurultu_dokusu(tohum: int, frekans: float) -> ImageTexture:
	var g := FastNoiseLite.new()
	g.seed = tohum
	g.frequency = frekans
	g.fractal_octaves = 4
	var img := g.get_seamless_image(256, 256)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _gok() -> void:
	var cevre := Environment.new()
	var sh := Shader.new()
	sh.code = """
shader_type sky;
uniform sampler2D bulut : repeat_enable, filter_linear;
uniform vec3 ust : source_color = vec3(0.16, 0.34, 0.6);
uniform vec3 ufuk : source_color = vec3(0.93, 0.74, 0.52);
uniform vec3 gunes_renk : source_color = vec3(1.0, 0.82, 0.55);
void sky() {
	float y = max(EYEDIR.y, 0.0);
	vec3 c = mix(ufuk, ust, pow(y, 0.42));
	float s = max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0);
	c += gunes_renk * (pow(s, 700.0) * 5.0 + pow(s, 10.0) * 0.4);
	if (EYEDIR.y > 0.015) {
		vec2 uv = EYEDIR.xz / (EYEDIR.y + 0.14) * 0.085 + vec2(TIME * 0.0035, TIME * 0.001);
		float n = texture(bulut, uv).r * 0.62 + texture(bulut, uv * 2.9 + 0.37).r * 0.38;
		float k = smoothstep(0.5, 0.74, n) * smoothstep(0.015, 0.16, EYEDIR.y);
		vec3 bc = mix(vec3(1.0, 0.95, 0.88), gunes_renk * 1.15, 0.2 + 0.55 * pow(s, 2.0));
		bc *= mix(0.78, 1.0, smoothstep(0.5, 0.9, n));
		c = mix(c, bc, k * 0.9);
	}
	if (EYEDIR.y < 0.0) {
		c = mix(ufuk, ufuk * 0.75, clamp(-EYEDIR.y * 5.0, 0.0, 1.0));
	}
	COLOR = c;
}
"""
	var gm := ShaderMaterial.new()
	gm.shader = sh
	gm.set_shader_parameter("bulut", _gurultu_dokusu(21, 0.012))
	var s := Sky.new()
	s.sky_material = gm
	cevre.background_mode = Environment.BG_SKY
	cevre.sky = s
	cevre.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	cevre.ambient_light_color = Color("9fb2cf")
	cevre.ambient_light_energy = 0.55
	cevre.fog_enabled = true
	cevre.fog_mode = Environment.FOG_MODE_DEPTH
	cevre.fog_light_color = Color("d9b995")
	cevre.fog_light_energy = 0.8
	cevre.fog_depth_begin = 70.0
	cevre.fog_depth_end = 700.0
	cevre.fog_depth_curve = 1.2
	cevre.fog_density = 0.82
	cevre.fog_sky_affect = 0.0
	cevre.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	cevre.adjustment_enabled = true
	cevre.adjustment_contrast = 1.08
	cevre.adjustment_saturation = 1.0
	cevre.glow_enabled = true
	cevre.glow_intensity = 0.3
	cevre.glow_bloom = 0.04
	var we := WorldEnvironment.new()
	we.environment = cevre
	add_child(we)
	var gunes := DirectionalLight3D.new()
	gunes.rotation = Vector3(deg_to_rad(-20.0), deg_to_rad(-125.0), 0)
	gunes.light_color = Color("ffcf94")
	gunes.light_energy = 1.1
	gunes.shadow_enabled = true
	gunes.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	gunes.directional_shadow_max_distance = 110.0
	gunes.shadow_bias = 0.06
	add_child(gunes)

func _arazi() -> void:
	var n := 160
	var boy := 960.0
	var adim := boy / n
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var renk_g := FastNoiseLite.new()
	renk_g.seed = 11
	renk_g.frequency = 0.012
	for iz in n + 1:
		for ix in n + 1:
			var x := -boy / 2 + ix * adim
			var z := -boy / 2 + iz * adim
			var h := Arazi.yukseklik(x, z)
			var k := renk_g.get_noise_2d(x, z) * 0.5 + 0.5
			var c := Color("5d6a37").lerp(Color("8a8650"), smoothstep(0.25, 0.75, k))
			c = c.lerp(Color("9c8c5a"), clamp(renk_g.get_noise_2d(x * 2.2 + 40.0, z * 2.2) * 0.9, 0.0, 0.45))
			var egim := 1.0 - Arazi.normal(x, z).y
			c = c.lerp(Color("7c6f5e"), clamp(egim * 4.5 - 0.1, 0.0, 1.0))
			c = c.lerp(Color("6e6a66"), smoothstep(26.0, 46.0, h))
			c = c.lerp(Color("eef1f5"), smoothstep(46.0, 66.0, h + k * 10.0))
			st.set_color(c)
			st.set_normal(Arazi.normal(x, z))
			st.add_vertex(Vector3(x, h, z))
	for iz in n:
		for ix in n:
			var a := iz * (n + 1) + ix
			var b := a + 1
			var c2 := a + n + 1
			var d := c2 + 1
			st.add_index(a); st.add_index(b); st.add_index(c2)
			st.add_index(b); st.add_index(d); st.add_index(c2)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
uniform sampler2D gurultu : repeat_enable, filter_linear_mipmap;
varying vec3 dp;
void vertex() { dp = VERTEX; }
void fragment() {
	float a = texture(gurultu, dp.xz * 0.011).r;
	float b = texture(gurultu, dp.xz * 0.09).r;
	float c = texture(gurultu, dp.xz * 0.6).r;
	vec3 r = COLOR.rgb * (0.6 + 0.34 * a + 0.2 * b + 0.14 * c);
	r = mix(r, r * vec3(1.06, 1.0, 0.88), smoothstep(0.45, 0.7, b));
	ALBEDO = r;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("gurultu", _gurultu_dokusu(8, 0.03))
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	add_child(mi)

func _ot_dokusu() -> ImageTexture:
	var b := 128
	var img := Image.create(b, b, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	for i in 26:
		var x0 := rng.randf_range(8.0, b - 8.0)
		var h := rng.randf_range(0.4, 1.0) * (b - 2)
		var egri := rng.randf_range(-22.0, 22.0)
		var w := rng.randf_range(1.6, 3.0)
		var ton := rng.randf_range(0.75, 1.0)
		for y in int(h):
			var t := float(y) / h
			var cx := x0 + egri * t * t
			var yar := w * (1.0 - t * 0.85) + 0.3
			for x in range(int(cx - yar), int(cx + yar) + 1):
				if x >= 0 and x < b:
					img.set_pixel(x, b - 1 - y, Color(ton, ton, ton, 1))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _ot() -> void:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, shadows_disabled, unshaded;
uniform sampler2D doku : filter_linear_mipmap;
uniform vec3 alt : source_color = vec3(0.4, 0.44, 0.2);
uniform vec3 ust : source_color = vec3(0.86, 0.76, 0.42);
varying float ton;
void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float r = sin(TIME * 1.6 + w.x * 0.11 + w.z * 0.08) + sin(TIME * 0.55 + w.x * 0.027 - w.z * 0.02) * 1.5;
	float k = 1.0 - UV.y;
	VERTEX.x += r * 0.07 * k * k;
	VERTEX.z += r * 0.04 * k * k;
	NORMAL = vec3(0.0, 1.0, 0.0);
	ton = fract(sin(dot(w.xz, vec2(12.9898, 78.233))) * 43758.5453);
}
void fragment() {
	vec4 t = texture(doku, UV);
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec3 c = mix(alt, ust, pow(1.0 - UV.y, 1.3));
	c = mix(c, c * vec3(0.85, 0.97, 0.75), ton * 0.5);
	ALBEDO = c * mix(0.9, 1.0, t.r);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("doku", _ot_dokusu())
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 3:
		var a := j * PI / 3.0 + 0.2
		var d := Vector3(cos(a), 0, sin(a)) * 0.62
		var v := [-d, d, d + Vector3(0, 0.62, 0), -d + Vector3(0, 0.62, 0)]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for i in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[i])
			st.add_vertex(v[i])
	var ag := st.commit()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = ag
	var adet := 26000
	mm.instance_count = adet
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var yogun := FastNoiseLite.new()
	yogun.seed = 3
	yogun.frequency = 0.02
	var i := 0
	var deneme := 0
	while i < adet and deneme < adet * 6:
		deneme += 1
		var r := pow(rng.randf(), 0.75) * 300.0
		var a := rng.randf() * TAU
		var x := cos(a) * r
		var z := sin(a) * r
		if yogun.get_noise_2d(x, z) < -0.1 and rng.randf() < 0.8:
			continue
		if Vector2(x, z).length() < 15.0:
			continue
		var olcek := rng.randf_range(0.7, 1.5)
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(olcek, olcek * rng.randf_range(0.8, 1.5), olcek)), Arazi.yere(x, z) - Vector3(0, 0.03, 0))
		mm.set_instance_transform(i, t)
		i += 1
	mm.visible_instance_count = i
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)

func _kayalar() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 70:
		var r := rng.randf_range(40.0, 330.0)
		var a := rng.randf() * TAU
		var p := Arazi.yere(cos(a) * r, sin(a) * r)
		var k := Gorsel.kure(self, 1.0, Color("8d8578").darkened(rng.randf() * 0.25), p)
		k.scale = Vector3(rng.randf_range(0.6, 2.6), rng.randf_range(0.4, 1.6), rng.randf_range(0.6, 2.4))
		k.rotation = Vector3(rng.randf(), rng.randf() * 6.0, rng.randf())

func _yurt(yer: Vector3, buyukluk := 1.0, kapi_yonu := 0.0) -> void:
	var y := Gorsel.dugum(self, yer)
	y.rotation.y = kapi_yonu
	y.scale = Vector3.ONE * buyukluk
	Gorsel.silindir(y, 3.0, 3.1, 1.9, Oyun.KREM, Vector3(0, 0.95, 0), 14)
	Gorsel.silindir(y, 3.05, 3.05, 0.28, Oyun.KIRMIZI, Vector3(0, 1.75, 0), 14)
	Gorsel.silindir(y, 3.13, 3.13, 0.1, Oyun.ALTIN, Vector3(0, 1.55, 0), 14)
	Gorsel.silindir(y, 0.55, 3.2, 1.5, Oyun.KREM.darkened(0.08), Vector3(0, 2.65, 0), 14)
	Gorsel.silindir(y, 0.6, 0.6, 0.16, Color("5a3d24"), Vector3(0, 3.42, 0), 10)
	Gorsel.kutu(y, Vector3(1.1, 1.6, 0.14), Oyun.KIRMIZI.darkened(0.2), Vector3(0, 0.8, 3.05))
	Gorsel.kutu(y, Vector3(1.3, 0.12, 0.2), Oyun.ALTIN, Vector3(0, 1.65, 3.05))

func _tug(yer: Vector3, renk: Color) -> void:
	var t := Gorsel.dugum(self, yer)
	Gorsel.silindir(t, 0.05, 0.07, 6.0, Color("4a3423"), Vector3(0, 3.0, 0), 6)
	Gorsel.kure(t, 0.16, Oyun.ALTIN, Vector3(0, 6.05, 0))
	Gorsel.silindir(t, 0.02, 0.2, 0.9, Color("1a1410"), Vector3(0, 5.5, 0), 8)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 renk : source_color;
void vertex() {
	float k = UV.x;
	VERTEX.z += sin(TIME * 4.0 + UV.x * 6.0) * 0.22 * k;
	VERTEX.y += sin(TIME * 2.5 + UV.x * 4.0) * 0.08 * k;
}
void fragment() { ALBEDO = renk; ROUGHNESS = 1.0; }
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("renk", renk)
	var q := PlaneMesh.new()
	q.size = Vector2(2.2, 1.1)
	q.subdivide_width = 10
	q.orientation = PlaneMesh.FACE_Z
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.position = Vector3(1.15, 4.6, 0)
	t.add_child(mi)

func _oba() -> void:
	var yerler := [[-9, -8, 1.15, 0.7], [9, -10, 1.0, -0.6], [-14, 6, 0.9, 1.6], [13, 5, 0.95, -1.7], [0, -17, 1.3, 0.0]]
	for y in yerler:
		_yurt(Arazi.yere(y[0], y[1]), y[2], y[3])
	_tug(Arazi.yere(-3.5, -9), Oyun.GOK)
	_tug(Arazi.yere(3.5, -9), Oyun.KIRMIZI)
	# ocak
	var ocak := Gorsel.dugum(self, Arazi.yere(0, 0))
	for i in 8:
		var a := i * TAU / 8.0
		Gorsel.kure(ocak, 0.28, Color("6f685e"), Vector3(cos(a) * 0.9, 0.12, sin(a) * 0.9))
	for i in 3:
		var o := Gorsel.kutu(ocak, Vector3(0.16, 0.16, 1.3), Color("3d2817"), Vector3(0, 0.25, 0))
		o.rotation = Vector3(0.35, i * 2.1, 0)
	var ates := CPUParticles3D.new()
	ates.amount = 26
	ates.lifetime = 0.9
	ates.direction = Vector3.UP
	ates.spread = 14.0
	ates.initial_velocity_min = 1.2
	ates.initial_velocity_max = 2.4
	ates.gravity = Vector3(0, 1.5, 0)
	ates.scale_amount_min = 0.3
	ates.scale_amount_max = 0.7
	var am := SphereMesh.new()
	am.radius = 0.3
	am.height = 0.6
	am.radial_segments = 6
	am.rings = 3
	var amat := StandardMaterial3D.new()
	amat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	amat.albedo_color = Color(1.0, 0.55, 0.15, 0.8)
	amat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	amat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	am.material = amat
	ates.mesh = am
	ates.position = Vector3(0, 0.35, 0)
	ocak.add_child(ates)
	var isik := OmniLight3D.new()
	isik.light_color = Color("ff9a3c")
	isik.light_energy = 2.0
	isik.omni_range = 12.0
	isik.position = Vector3(0, 1.2, 0)
	ocak.add_child(isik)
	# talim alanı çiti
	for i in 6:
		var p := Arazi.yere(TALIM.x - 12 + i * 4.8, TALIM.y + 16)
		Gorsel.kutu(self, Vector3(0.15, 1.1, 0.15), Color("5a3d24"), p + Vector3(0, 0.55, 0))

func _balbal(yer: Vector3, boy: float) -> void:
	var b := Gorsel.dugum(self, yer)
	var tas := Color("8b867c")
	Gorsel.kutu(b, Vector3(0.5, boy, 0.32), tas, Vector3(0, boy / 2, 0))
	Gorsel.kure(b, 0.27, tas.lightened(0.05), Vector3(0, boy + 0.12, 0))
	Gorsel.kutu(b, Vector3(0.34, 0.08, 0.05), tas.darkened(0.3), Vector3(0, boy * 0.55, -0.17))
	b.rotation.y = randf_range(-0.2, 0.2)
	b.rotation.z = randf_range(-0.05, 0.05)

func _bengu() -> void:
	var yer := Arazi.yere(BENGU.x, BENGU.y)
	var t := Gorsel.dugum(self, yer)
	var tas := Color("9a958a")
	# kaplumbağa kaide
	var k := Gorsel.kure(t, 1.0, tas.darkened(0.15), Vector3(0, 0.35, 0))
	k.scale = Vector3(1.5, 0.55, 2.0)
	Gorsel.kure(t, 0.35, tas.darkened(0.15), Vector3(0, 0.45, -2.1))
	Gorsel.kutu(t, Vector3(1.3, 3.6, 0.45), tas, Vector3(0, 2.5, 0))
	Gorsel.kutu(t, Vector3(1.1, 0.5, 0.42), tas.lightened(0.05), Vector3(0, 4.5, 0))
	# yazı satırları
	for i in 9:
		for yuz in [-1.0, 1.0]:
			Gorsel.kutu(t, Vector3(0.035, 2.9, 0.02), tas.darkened(0.45), Vector3(-0.5 + i * 0.125, 2.45, 0.235 * yuz))
	t.rotation.y = 0.5
	# balbal dizisi: taşa giden yol
	for i in 9:
		var f := float(i) / 8.0
		var p := BALBAL.lerp(BENGU + Vector2(8, 5), f)
		_balbal(Arazi.yere(p.x + sin(i * 2.3) * 1.2, p.y), 1.1 + fmod(i * 0.37, 0.6))
	# kurgan
	var kurgan := Gorsel.kure(self, 1.0, Color("7f8048"), Arazi.yere(BENGU.x - 22, BENGU.y + 10) + Vector3(0, -1.0, 0))
	kurgan.scale = Vector3(9, 4.2, 9)
