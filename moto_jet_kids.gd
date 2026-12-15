extends Spatial
# =====================================================================
#  MOTO JET KIDS 3D - Entregas do Futuro  -  Godot 3.6 / GLES2 (TV Box Mali-450)
#  Como usar: crie uma cena com um no Spatial vazio, anexe este script
#  e defina a cena como principal. Todo o resto e criado por codigo.
#  Controle: SO O GUIDAO -> esquerda/direita no controle remoto,
#  D-pad, joystick USB, teclado (setas ou A/D) ou dedo/mouse.
#  A moto acelera sozinha e inclina nas curvas.
#  Objetivo: passar nos tapetes verdes para entregar os presentes
#  nas casas, pular nas rampas e pegar as moedas no ar.
# =====================================================================

const TITLE := "MOTO JET KIDS"
const SUBTITLE := "Entregas do futuro: vire o guidão, entregue e pule nas rampas!"
const SAVE_PATH := "user://moto_jet_kids.cfg"
# identidade visual propria deste jogo (cores do menu, cantos dos botoes, faixa)
const UI_DARK := Color(0.09, 0.03, 0.2)
const UI_ACCENT := Color(0.1, 0.95, 1.0)
const UI_OUTLINE := Color(0.13, 0.02, 0.32)
const UI_RADIUS := 4
const UI_STRIPE := 1
const CARD_H := 148
const MODELS := [{"name": ""}]
const ROAD := true
const ROAD_HALF := 7.0
const ROAD_EDGE := 7.8
const EDGE := 7.0
const SCENERY_OFF := 15.0
const LEVEL_LEN := 1200.0
const BASE_SPEED := 22.0
const CURVE := 1.2
const CAM_BACK := 7.5
const CAM_UP := 3.4
const MUSIC_PITCH := 1.122
const BLOB_SIZE := Vector2(2.2, 4.6)
const WHEEL_RING := Color(0.3, 1.0, 1.0)
const TRAIL_COLOR := Color(0.3, 0.95, 1.0)
const TRAIL_POS := Vector3(0, 0.95, 2.0)
const GRAVITY := 20.0
const JUMP := 9.5

var vy := 0.0
var wobble := 0.0
var wheelie := 0.0
var safe_t := 0.0
var delivered := 0
var total_deliveries := 0


# moto futurista de entregas: carenagem em cunha, faixas neon, propulsores
func _build_vehicle(c: Color) -> void:
	var dark := Color(0.1, 0.1, 0.14)
	var metal := Color(0.8, 0.82, 0.9)
	var neon := Color(0.3, 1.0, 1.0)
	var suit := Color(0.96, 0.96, 1.0)
	# carenagem principal (perfil lateral: frente em -Z)
	_extrude([Vector2(-1.85, 0.72), Vector2(-1.6, 1.08), Vector2(-0.95, 1.46), Vector2(-0.25, 1.4), Vector2(0.2, 1.14), Vector2(1.15, 1.2),
			Vector2(1.8, 1.5), Vector2(1.9, 1.34), Vector2(1.3, 0.82), Vector2(0.6, 0.5), Vector2(-0.9, 0.44)], 0.52, 0.17, c)
	_extrude([Vector2(-1.0, 0.3), Vector2(-1.15, 0.6), Vector2(0.95, 0.62), Vector2(1.05, 0.34)], 0.42, 0.12, dark)
	_extrude([Vector2(-1.5, 0.95), Vector2(-0.95, 1.3), Vector2(-0.2, 1.26), Vector2(0.15, 1.02), Vector2(-0.8, 0.9)], 0.56, 0.1, c.lightened(0.35))
	# faixas e luzes neon
	_box(Vector3(0.56, 0.07, 1.7), Vector3(0, 0.72, 0.1), neon)
	_box(Vector3(0.44, 0.09, 0.12), Vector3(0, 0.86, -1.78), Color(0.85, 1.0, 1.0))
	_box(Vector3(0.3, 0.07, 0.3), Vector3(0, 1.0, -1.66), neon, Vector3(-55, 0, 0))
	_box(Vector3(0.5, 0.1, 0.1), Vector3(0, 1.42, 1.86), Color(1.0, 0.2, 0.5))
	# para-brisa
	_extrude([Vector2(-1.3, 1.22), Vector2(-0.82, 1.8), Vector2(-0.72, 1.74), Vector2(-0.95, 1.36)], 0.4, 0.1, Color(0.4, 0.9, 1.0))
	# bracos das rodas e propulsores
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.07, 0.12, 0.95), Vector3(sx * 0.2, 0.62, -1.0), metal, Vector3(-18, 0, 0))
		_box(Vector3(0.07, 0.14, 0.9), Vector3(sx * 0.2, 0.6, 1.0), metal, Vector3(10, 0, 0))
		_cyl(0.13, 0.16, 0.7, Vector3(sx * 0.3, 0.95, 1.5), metal, Vector3(90, 0, 0), 10)
		_cyl(0.1, 0.1, 0.72, Vector3(sx * 0.3, 0.95, 1.52), neon, Vector3(90, 0, 0), 8)
		_box(Vector3(0.05, 0.3, 0.8), Vector3(sx * 0.3, 1.02, 0.3), neon, Vector3(8, 0, 0))
		_cyl(0.02, 0.02, 0.3, Vector3(sx * 0.42, 1.55, -0.95), dark, Vector3(0, 0, sx * -30), 4)
		_cyl(0.1, 0.1, 0.04, Vector3(sx * 0.52, 1.7, -0.95), metal, Vector3(90, 0, 0), 10)
	# piloto inclinado para a frente
	_extrude([Vector2(-0.55, 1.5), Vector2(-0.6, 1.85), Vector2(-0.2, 2.02), Vector2(0.45, 1.75), Vector2(0.55, 1.2), Vector2(0.1, 1.2)], 0.56, 0.15, suit)
	_box(Vector3(0.58, 0.1, 0.5), Vector3(0, 1.72, 0.05), c, Vector3(-22, 0, 0))
	_ball(0.35, Vector3(0, 2.14, -0.62), suit, 12, 7)
	_box(Vector3(0.54, 0.16, 0.2), Vector3(0, 2.14, -0.88), neon)
	_box(Vector3(0.1, 0.34, 0.6), Vector3(0, 2.38, -0.55), c)
	for sx in [-1.0, 1.0]:
		_box(Vector3(0.15, 0.15, 0.8), Vector3(sx * 0.36, 1.62, -0.75), suit, Vector3(25, 0, 0))
		_ball(0.1, Vector3(sx * 0.4, 1.48, -1.08), dark)
		_box(Vector3(0.2, 0.22, 0.75), Vector3(sx * 0.33, 1.05, 0.25), dark, Vector3(-35, 0, 0))
		_box(Vector3(0.2, 0.5, 0.22), Vector3(sx * 0.33, 0.7, 0.05), dark)
		_box(Vector3(0.22, 0.1, 0.36), Vector3(sx * 0.33, 0.45, -0.02), neon)
	# aletas, entradas de ar, paralamas e antena
	for sx in [-1.0, 1.0]:
		_extrude([Vector2(-0.4, 0.95), Vector2(0.5, 1.25), Vector2(0.9, 1.2), Vector2(0.3, 0.88)], 0.06, 0.02, c.darkened(0.2), Vector3(sx * 0.36, 0, 0))
		_box(Vector3(0.06, 0.18, 0.5), Vector3(sx * 0.285, 1.08, -0.9), dark, Vector3(25, 0, 0))
		_extrude([Vector2(1.15, 1.22), Vector2(1.9, 1.7), Vector2(2.05, 1.62), Vector2(1.5, 1.18)], 0.05, 0.015, c.lightened(0.35), Vector3(sx * 0.42, 0, 0))
		_ball(0.07, Vector3(sx * 0.31, 0.72, -0.72), neon)
		_ball(0.07, Vector3(sx * 0.31, 0.72, 0.92), neon)
	_extrude([Vector2(-1.95, 0.86), Vector2(-1.7, 1.12), Vector2(-1.1, 1.14), Vector2(-0.85, 0.92), Vector2(-1.1, 1.04), Vector2(-1.7, 1.02)], 0.3, 0.08, c.lightened(0.35))
	_cyl(0.015, 0.015, 0.9, Vector3(0.2, 2.5, 1.55), metal, Vector3(-12, 0, 0), 4)
	_ball(0.07, Vector3(0.2, 2.96, 1.65), Color(1.0, 0.2, 0.5))
	# capsula de entregas
	_extrude([Vector2(0.72, 1.3), Vector2(0.7, 1.95), Vector2(0.9, 2.12), Vector2(1.5, 2.12), Vector2(1.72, 1.95), Vector2(1.7, 1.42)], 0.86, 0.16, Color(1.0, 0.85, 0.2))
	_box(Vector3(0.9, 0.1, 0.96), Vector3(0, 1.72, 1.2), neon)
	_cyl(0.2, 0.2, 0.05, Vector3(0, 2.14, 1.2), Color(1.0, 0.3, 0.45), Vector3(), 5)


func _wheel_defs() -> Array:
	return [[Vector3(0, 0.54, -1.32), 0.54, 0.3], [Vector3(0, 0.54, 1.32), 0.54, 0.34]]


func _vehicle_extras() -> void:
	pass


func _center(c0: float, c1: float, _ground: Color) -> void:
	_road(c0, c1)


func _start_vars() -> void:
	vy = 0.0
	wobble = 0.0
	wheelie = 1.0   # larga empinando
	safe_t = 0.0
	delivered = 0


func _gen_level() -> void:
	total_deliveries = 0
	var d := 60.0
	var n := 0
	while d < LEVEL_LEN - 70.0:
		var side := -1.0 if randf() < 0.5 else 1.0
		match n % 4:
			0, 2:
				_delivery(d + 14.0, side)
				for i in 4:
					_coin(d + i * 3.0, side * 4.4 * (i / 3.0))
			1:
				var l := side * 3.5 * float(randi() % 2)
				_obj("ramp", d + 4.0, l, 0.0, 1.3)
				for i in 6:
					var t: float = 0.12 + i * 0.13
					_coin(d + 6.0 + BASE_SPEED * t, l, 1.0 + JUMP * t - 0.5 * GRAVITY * t * t)
			3:
				if randf() < 0.5:
					_obj("hole", d + 10.0, side * 3.5, 0.0, 1.0)
					for i in 5:
						_coin(d + i * 3.0, -side * 3.5)
				else:
					for i in 9:
						_coin(d + i * 2.6, sin(i * 0.75) * 4.2)
		n += 1
		d += 30.0


func _delivery(d: float, side: float) -> void:
	total_deliveries += 1
	var hl := side * (ROAD_HALF + 8.0)
	# a porta (lado -Z da casa) fica virada para a rua
	_item("house", d, hl, _yaw(d) + (-PI * 0.5 if side < 0.0 else PI * 0.5))
	var o := _obj("deliver", d, side * 4.6, 0.0, 1.5, umat)
	o["house"] = _pos(d, hl)


func m_deliver() -> void:
	_box(Vector3(4.2, 0.06, 5.0), Vector3(0, 0.04, 0), Color(0.2, 0.9, 0.35))
	_box(Vector3(3.4, 0.07, 4.2), Vector3(0, 0.05, 0), Color(0.75, 1.0, 0.75))
	_cyl(0.6, 0.0, 1.0, Vector3(0, 2.9, 0), Color(0.2, 0.9, 0.35), Vector3(), 4)
	_xf = _local(Vector3(0, 4.2, 0), Vector3(0, 30, 0))
	m_gift()


func m_gift() -> void:
	_box(Vector3(0.9, 0.9, 0.9), Vector3(), Color(0.95, 0.25, 0.35))
	_box(Vector3(0.95, 0.95, 0.2), Vector3(), Color(1.0, 0.9, 0.2))
	_box(Vector3(0.2, 0.95, 0.95), Vector3(), Color(1.0, 0.9, 0.2))


func m_ramp() -> void:
	_box(Vector3(3.4, 0.25, 4.2), Vector3(0, 0.62, 0), Color(1.0, 0.6, 0.1), Vector3(17, 0, 0))
	_box(Vector3(0.5, 0.27, 4.2), Vector3(0, 0.63, 0), Color.white, Vector3(17, 0, 0))
	_box(Vector3(3.4, 1.2, 0.2), Vector3(0, 0.6, -1.95), Color(0.85, 0.45, 0.05))


func m_hole() -> void:
	_cyl(1.4, 1.4, 0.05, Vector3(0, 0.03, 0), Color(0.3, 0.2, 0.12), Vector3(), 10)
	_cyl(0.9, 0.9, 0.06, Vector3(0, 0.04, 0), Color(0.12, 0.08, 0.05), Vector3(), 8)
	for a in [0.5, 2.4, 4.3]:
		_box(Vector3(0.4, 0.3, 0.4), Vector3(cos(a) * 1.5, 0.15, sin(a) * 1.5), Color(0.5, 0.48, 0.45), Vector3(0, a * 40.0, 0))


func _hit(o: Dictionary) -> void:
	match o.t:
		"deliver":
			o.on = false
			o.show = false
			delivered += 1
			run_coins += 5
			_play_snd("good")
			_say("Entregue! +5")
			wheelie = 0.8
			var gift := MeshInstance.new()
			gift.mesh = _mesh_of("gift")
			gift.material_override = umat
			gift.translation = player.translation + Vector3(0, 1.6, 0)
			world.add_child(gift)
			var target: Vector3 = o.house
			var tw := gift.create_tween()
			tw.tween_property(gift, "translation", target + Vector3(0, 8.0, 0), 0.35)
			tw.tween_property(gift, "translation", target + Vector3(0, 7.0, 0), 0.25)
			tw.tween_interval(3.0)
			tw.tween_callback(gift, "queue_free")
		"ramp":
			if py <= 0.05:
				vy = JUMP
				_play_snd("turbo")
				_say("Uhuu!")
		"hole":
			if safe_t <= 0.0 and py < 0.5:
				o.on = false
				speed *= 0.5
				wobble = 1.0
				squash = 1.0
				shake = 0.4
				safe_t = 1.0
				_play_snd("bump")
				_say("Ops!")


func _menu_tick(_dt: float) -> void:
	pass


func _play(dt: float) -> void:
	safe_t -= dt
	speed = move_toward(speed, BASE_SPEED + theme_i * 1.2, dt * 9.0)
	pd += speed * dt
	lat = clamp(lat + steer * 11.0 * dt, -ROAD_HALF + 0.8, ROAD_HALF - 0.8)
	if py > 0.0 or vy > 0.0:
		vy -= GRAVITY * dt
		py += vy * dt
		if py <= 0.0:
			py = 0.0
			vy = 0.0
			shake = 0.15
			squash = 1.0
	wobble = move_toward(wobble, 0.0, dt * 1.2)
	wheelie = move_toward(wheelie, 0.0, dt * 0.9)
	var air: float = clamp(vy * 0.04, -0.3, 0.35) if py > 0.0 else 0.0
	model.rotation = Vector3(air + wheelie * 0.4, -steer * 0.25, -steer * 0.55 + sin(t_all * 22.0) * wobble * 0.25)
	if py <= 0.0:
		model.translation.y += wheelie * 0.3


func _win_tick(dt: float) -> void:
	vy -= GRAVITY * dt
	py = max(0.0, py + vy * dt)
	if py <= 0.0:
		vy = 0.0
	# empina para comemorar
	model.rotation = Vector3(0.35 if win_t < 1.5 else 0.0, 0.0, 0.0)


func _hud_text() -> String:
	return "Entregas: %d/%d" % [delivered, total_deliveries]


func _finish_stars() -> int:
	var f := float(delivered) / max(1.0, total_deliveries)
	return 3 if f >= 0.85 else (2 if f >= 0.5 else 1)


func _finish_text() -> String:
	return "Você entregou %d de %d presentes!" % [delivered, total_deliveries]

# =====================================================================
#  BASE COMUM (igual nos 3 jogos): controle, cenarios, HUD, sons, save
#  Feito para Godot 3.6 + GLES2 em TV Box fraca (Mali-450):
#   - sem sombras, luz por vertice, 1 material para quase tudo
#   - cenario fundido em blocos de 100 m (poucas draw calls)
#   - neblina + camera com alcance curto, render em 1280x720
#   - sombras e degrades "assados" na cor dos vertices (custo zero)
#   - qualidade adaptativa: se o FPS cair, reduz a distancia de visao
# =====================================================================

enum { MENU, PLAY, WIN, SPLASH }

const MARCA := "LAZER & SPORT"   # nome que aparece na abertura e no menu
# Para usar o seu logotipo de verdade, coloque um arquivo logo.png na pasta do projeto.

# ---- maquina de ficha ----
const MODO_FICHA := true           # true = so joga com credito (maquina); false = jogo livre (uso em casa)
const TEMPO_ESCOLHA := 10.0        # segundos para escolher; depois o jogo confirma sozinho
const TECLAS_FICHA := [KEY_5, KEY_C, KEY_KP_5, KEY_F1]   # teclas que o moedeiro/noteiro aciona
const JOY_FICHA := [JOY_SELECT]    # botao de joystick que tambem conta credito
const CENARIO_CAPRICHADO := true   # true = cenario com formas arredondadas; false = mais leve
const TELA := Vector2(1280, 720)
const NITIDEZ_TOTAL := true        # true = desenha na resolucao real da TV (sem pixelado); false = 720p esticado (mais leve)
const SUAVIZAR_FXAA := false       # anti-serrilhado FXAA (bordas lisas); custa um pouco de desempenho: teste na TV box
const SUAVIZAR := false            # anti-serrilhado MSAA 4x: teste na TV box; se a imagem falhar, deixe false
const MUSICA := true
const CEU_SIMPLES := false         # true = ceu de cor unica (ainda mais leve)
const VER_LONGE := 250.0           # alcance da camera / fim da neblina
const BLOCO := 100.0
const DEG := PI / 180.0

const COLORS := [Color("e53935"), Color("1e88e5"), Color("fdd835"), Color("43a047"), Color("8e24aa"), Color("ff7043")]
const COLOR_PRICES := [0, 40, 80, 140, 220, 320]

const THEMES := [
	{"name": "Praia", "btn": Color("26a6d1"), "sky": Color(0.2, 0.55, 0.95), "hor": Color(0.75, 0.9, 1.0),
		"ground": Color(0.96, 0.86, 0.6), "water": true, "small": ["palm", "umbrella", "ball", "palm"], "big": ["lighthouse"], "gate": "rainbow"},
	{"name": "Egito", "btn": Color("e0a030"), "sky": Color(0.3, 0.6, 0.95), "hor": Color(1.0, 0.9, 0.7),
		"ground": Color(0.93, 0.77, 0.45), "water": false, "small": ["palm", "obelisk", "rock", "cactus"], "big": ["pyramid"], "gate": "pylon"},
	{"name": "Roma", "btn": Color("c0504d"), "sky": Color(0.3, 0.55, 0.9), "hor": Color(0.85, 0.92, 1.0),
		"ground": Color(0.5, 0.75, 0.35), "water": false, "small": ["cypress", "column", "cypress", "bush"], "big": ["coliseum"], "gate": "arch"},
	{"name": "Castelo", "btn": Color("6a7fb8"), "sky": Color(0.35, 0.55, 0.9), "hor": Color(0.8, 0.9, 0.95),
		"ground": Color(0.36, 0.66, 0.3), "water": false, "small": ["pine", "pine", "rock", "bush"], "big": ["castle"], "gate": "cgate"},
	{"name": "Japão", "btn": Color("e86a9a"), "sky": Color(0.45, 0.6, 0.95), "hor": Color(1.0, 0.87, 0.92),
		"ground": Color(0.55, 0.78, 0.45), "water": false, "small": ["cherry", "cherry", "lantern", "bush"], "big": ["pagoda"], "gate": "torii"},
]


# Logotipo desenhado por codigo (ou a imagem res://logo.png, se existir)
class Logo extends Control:
	var tex: Texture
	func _disc(c: Vector2, r: float, col: Color) -> void:
		var pts := PoolVector2Array()
		for k in 64:
			var a: float = k * TAU / 64.0
			pts.append(c + Vector2(cos(a), sin(a)) * r)
		draw_colored_polygon(pts, col, PoolVector2Array(), null, null, true)
	func _draw() -> void:
		if tex:      # logotipo oficial sobre um cartao branco, sem deformar
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color.white
			sb.set_corner_radius_all(int(rect_size.y * 0.14))
			sb.shadow_size = 6
			sb.shadow_color = Color(0, 0, 0, 0.3)
			sb.anti_aliasing_size = 2
			draw_style_box(sb, Rect2(Vector2(), rect_size))
			var pad := rect_size.y * 0.07
			var box := rect_size - Vector2(pad, pad) * 2.0
			var ts := tex.get_size()
			var k: float = min(box.x / ts.x, box.y / ts.y)
			draw_texture_rect(tex, Rect2((rect_size - ts * k) * 0.5, ts * k), false)
			return
		var c := rect_size * 0.5
		var r: float = min(rect_size.x, rect_size.y) * 0.5
		_disc(c, r, Color("ff8a00"))
		_disc(c, r * 0.87, Color.white)
		_disc(c, r * 0.79, Color("1565c0"))
		_disc(c + Vector2(0, -r * 0.2), r * 0.52, Color("1e7be0"))
		draw_arc(c, r * 0.63, -2.75, -0.4, 40, Color("7fd3ff"), r * 0.08, true)
		draw_arc(c, r * 0.63, 0.4, 2.75, 40, Color("ff8a00"), r * 0.08, true)
		var pts := PoolVector2Array()
		for k in 10:
			var a: float = -PI / 2.0 + k * PI / 5.0
			pts.append(c + Vector2(cos(a), sin(a)) * (r * 0.5 if k % 2 == 0 else r * 0.22))
		draw_colored_polygon(pts, Color("ffd21f"), PoolVector2Array(), null, null, true)


class CoinIcon extends Control:
	func _draw() -> void:
		var c := rect_size * 0.5
		var r: float = min(rect_size.x, rect_size.y) * 0.5
		for d in [[1.0, Color(0.85, 0.55, 0.05)], [0.84, Color(1.0, 0.8, 0.1)], [0.55, Color(1.0, 0.92, 0.45)]]:
			var pts := PoolVector2Array()
			for k in 40:
				var a: float = k * TAU / 40.0
				pts.append(c + Vector2(cos(a), sin(a)) * r * d[0])
			draw_colored_polygon(pts, d[1], PoolVector2Array(), null, null, true)


# Icone de cada cenario nos cartoes do menu (ou cadeado, se bloqueado)
class ThemeIcon extends Control:
	var kind := 0
	var locked := false
	var has_img := false
	func _tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
		draw_colored_polygon(PoolVector2Array([a, b, c]), col)
	func _draw() -> void:
		var w := rect_size.x
		var h := rect_size.y
		var white := Color(1, 1, 1, 0.95)
		if has_img:
			if locked:
				draw_rect(Rect2(0, 0, w, h), Color(0.1, 0.1, 0.18, 0.72))
			else:
				return
		if locked:
			draw_arc(Vector2(w * 0.5, h * 0.42), h * 0.2, PI, TAU, 16, white, 7.0)
			draw_rect(Rect2(w * 0.5 - h * 0.3, h * 0.42, h * 0.6, h * 0.48), white)
			draw_circle(Vector2(w * 0.5, h * 0.64), h * 0.07, Color(0.35, 0.35, 0.4))
			return
		match kind:
			0:
				draw_circle(Vector2(w * 0.74, h * 0.28), h * 0.2, Color("ffe14d"))
				draw_rect(Rect2(0, h * 0.8, w, h * 0.2), Color("ffe9a8"))
				draw_line(Vector2(w * 0.3, h * 0.85), Vector2(w * 0.38, h * 0.3), Color("8d5a2b"), 6.0)
				for a in [-2.7, -2.0, -1.1, -0.4]:
					draw_line(Vector2(w * 0.38, h * 0.3), Vector2(w * 0.38, h * 0.3) + Vector2(cos(a), sin(a) * 0.6 + 0.3) * h * 0.38, Color("2fb344"), 6.0)
			1:
				draw_circle(Vector2(w * 0.22, h * 0.25), h * 0.15, Color("ffe14d"))
				_tri(Vector2(w * 0.1, h * 0.95), Vector2(w * 0.5, h * 0.15), Vector2(w * 0.9, h * 0.95), Color("ffd98a"))
				_tri(Vector2(w * 0.5, h * 0.15), Vector2(w * 0.9, h * 0.95), Vector2(w * 0.62, h * 0.95), Color("d9a94e"))
			2:
				_tri(Vector2(w * 0.1, h * 0.34), Vector2(w * 0.5, h * 0.05), Vector2(w * 0.9, h * 0.34), white)
				for k in 4:
					draw_rect(Rect2(w * (0.17 + k * 0.19), h * 0.4, w * 0.1, h * 0.45), white)
				draw_rect(Rect2(w * 0.1, h * 0.86, w * 0.8, h * 0.1), white)
			3:
				for x in [0.16, 0.66]:
					draw_rect(Rect2(w * x, h * 0.35, w * 0.18, h * 0.6), white)
					_tri(Vector2(w * (x - 0.03), h * 0.36), Vector2(w * (x + 0.09), h * 0.05), Vector2(w * (x + 0.21), h * 0.36), Color("ff5a5f"))
				draw_rect(Rect2(w * 0.34, h * 0.55, w * 0.32, h * 0.4), Color(0.88, 0.9, 0.96))
				draw_rect(Rect2(w * 0.44, h * 0.7, w * 0.12, h * 0.25), Color("7a4a22"))
			4:
				var red := Color("ff4438")
				draw_rect(Rect2(w * 0.24, h * 0.3, w * 0.09, h * 0.65), red)
				draw_rect(Rect2(w * 0.67, h * 0.3, w * 0.09, h * 0.65), red)
				draw_rect(Rect2(w * 0.1, h * 0.14, w * 0.8, h * 0.11), red)
				draw_rect(Rect2(w * 0.18, h * 0.38, w * 0.64, h * 0.08), red)
				draw_circle(Vector2(w * 0.5, h * 0.7), h * 0.13, Color("ffb7d0"))


# Faixa decorativa do menu: cada jogo tem a sua (0 = quadriculada, 1 = neon, 2 = nuvens)
class Stripe extends Control:
	var kind := 0
	var col := Color.white
	var flip := false
	func _draw() -> void:
		var w := rect_size.x
		var h := rect_size.y
		match kind:
			0:
				var q := h * 0.5
				for i in int(w / q) + 1:
					for r in 2:
						draw_rect(Rect2(i * q, r * q, q, q), Color.white if (i + r) % 2 == 0 else Color(0.06, 0.06, 0.08))
			1:
				draw_rect(Rect2(0, -h, w, h * 3.0), Color(col.r, col.g, col.b, 0.18))
				draw_rect(Rect2(0, -h * 0.4, w, h * 1.8), Color(col.r, col.g, col.b, 0.35))
				draw_rect(Rect2(0, 0, w, h), col)
				draw_rect(Rect2(0, h * 0.35, w, h * 0.3), Color.white)
			2:
				var r2 := h * 1.5
				var n := int(w / (r2 * 1.5)) + 2
				for i in n:
					var rr: float = r2 * (1.0 if i % 2 == 0 else 0.72)
					draw_circle(Vector2(i * r2 * 1.5, 0.0 if flip else h), rr, Color.white)


# Fileira de 3 estrelas
class Stars extends Control:
	var n := 0
	func _draw() -> void:
		var r := rect_size.y * 0.5
		for i in 3:
			var c: Vector2 = Vector2(rect_size.x * 0.5 + (i - 1) * r * 2.2, r)
			var pts := PoolVector2Array()
			for k in 10:
				var a: float = -PI / 2.0 + k * PI / 5.0
				pts.append(c + Vector2(cos(a), sin(a)) * (r if k % 2 == 0 else r * 0.45))
			draw_colored_polygon(pts, Color(1.0, 0.82, 0.1) if i < n else Color(1, 1, 1, 0.22), PoolVector2Array(), null, null, true)


var state := MENU
var theme_i := 0
var steer := 0.0
var touch_steer := 0.0
var touching := false
var pd := 0.0        # distancia percorrida na pista
var lat := 0.0       # posicao lateral
var py := 0.0        # altura
var speed := 0.0
var run_coins := 0
var bank := 0
var stars_by_theme := [0, 0, 0, 0, 0]
var owned := [true, false, false, false, false, false]
var color_i := 0
var model_i := 0     # modelo do veiculo escolhido
var owned_m := [true]
var _bm := 0         # modelo que esta sendo construido
var pick_btns := []
var credits := 0
var sel_step := 0    # 0 = esperando credito, 1 = escolhendo o veiculo, 2 = escolhendo o cenario
var sel_t := 0.0
var theme_focus := 0
var hint_lbl: Label
var cred_lbl: Label
var menu_btn: Button
var t_all := 0.0
var win_t := 0.0
var shake := 0.0
var objs := []       # objetos do jogo (moedas, obstaculos...)
var items := []      # enfeites fixos do cenario
var _meshes := {}
var _snd := {}
var _fonts := {}
var _font_data: DynamicFontData
var _st: SurfaceTool
var _xf := Transform()
var _hq_min := 0.08   # caixas menores que isto ficam simples (retas)
var _hq := 0         # capricho da malha: 0 = cenario (leve), 1 = rivais e objetos, 2 = veiculo do jogador
var shadow_col := Color(0, 0, 0)
var _sway := 0.0     # quanto a peca balanca com o vento (shader)
var _wat := 0.0      # 1 = agua (brilho animado no shader)
var smat: ShaderMaterial    # cenario: vento + agua + textura de detalhe
var gmat: ShaderMaterial    # veiculos e moedas: brilho de pintura (reflexo + contorno de luz)
var blob_mat: SpatialMaterial
var glow_mat: SpatialMaterial
var star_mat: SpatialMaterial
var tex_title: Texture
var tex_cover: Texture
var tex_thumbs := []
var title_node: Control
var sparkle: CPUParticles
var trail: CPUParticles
var wheels := []     # rodas do jogador (giram de verdade)
var squash := 0.0    # efeito "amassa e estica" em batidas e pousos
var hill_col := Color(0, 0, 0)
var count_t := 0.0
var count_n := 0
var quality := 2      # 2 = longe, 1 = medio, 0 = perto (ajusta sozinho pelo FPS)
var fps_t := 0.0
var fps_n := 0

var world: Spatial
var player: Spatial
var model: MeshInstance
var blob: MeshInstance
var cam: Camera
var env: Environment
var sky: ProceduralSky
var confetti: CPUParticles
var vmat: SpatialMaterial   # cor por vertice + luz por vertice
var umat: SpatialMaterial   # cor por vertice sem luz (brilhante)

var ui: CanvasLayer
var hud: Control
var menu: Control
var result: Control
var coin_lbl: Label
var info_lbl: Label
var msg_lbl: Label
var bank_lbl: Label
var res_title: Label
var res_coins: Label
var res_stars: Stars
var next_btn: Button
var bar: ProgressBar
var msg_tw: SceneTreeTween
var theme_btns := []
var theme_icons := []
var theme_names := []
var splash: Control
var splash_tw: SceneTreeTween
var logo_tex: Texture
var hud_p1: Panel
var hud_p2: Panel
var theme_stars := []
var color_btns := []


func _ready() -> void:
	randomize()
	get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D if NITIDEZ_TOTAL else SceneTree.STRETCH_MODE_VIEWPORT, SceneTree.STRETCH_ASPECT_EXPAND, TELA)
	if SUAVIZAR:
		get_viewport().msaa = Viewport.MSAA_4X
	if SUAVIZAR_FXAA:
		get_viewport().fxaa = true
	get_tree().set_quit_on_go_back(false)
	_load()
	_find_font()
	_make_sounds()
	if MUSICA:
		_make_music()
	_make_env()
	_make_ui()
	_set_quality(quality)
	_go_menu()
	_show_splash()


func _notification(what: int) -> void:
	if what == MainLoop.NOTIFICATION_WM_GO_BACK_REQUEST:
		_back()


func _back() -> void:
	if state == MENU or state == SPLASH:
		get_tree().quit()
	else:
		_go_menu()


# ---------------------------------------------------------------- save
func _load() -> void:
	owned_m = []
	for i in MODELS.size():
		owned_m.append(i == 0)
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	bank = int(cf.get_value("s", "bank", 0))
	quality = int(cf.get_value("s", "quality", 2))
	color_i = int(clamp(int(cf.get_value("s", "color", 0)), 0, COLORS.size() - 1))
	var st: Array = cf.get_value("s", "stars", [])
	for i in int(min(st.size(), stars_by_theme.size())):
		stars_by_theme[i] = int(st[i])
	var ow: Array = cf.get_value("s", "owned", [])
	for i in int(min(ow.size(), owned.size())):
		owned[i] = bool(ow[i])
	owned[0] = true
	var om: Array = cf.get_value("s", "owned_m", [])
	for i in int(min(om.size(), owned_m.size())):
		owned_m[i] = bool(om[i])
	owned_m[0] = true
	model_i = int(clamp(int(cf.get_value("s", "model", 0)), 0, MODELS.size() - 1))
	credits = int(max(0, int(cf.get_value("s", "credits", 0))))


func _save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("s", "bank", bank)
	cf.set_value("s", "quality", quality)
	cf.set_value("s", "color", color_i)
	cf.set_value("s", "stars", stars_by_theme)
	cf.set_value("s", "owned", owned)
	cf.set_value("s", "model", model_i)
	cf.set_value("s", "credits", credits)
	cf.set_value("s", "owned_m", owned_m)
	cf.save(SAVE_PATH)


# ---------------------------------------------------------------- sons
func _tone(freqs: Array, dur: float, vol: float) -> AudioStreamSample:
	var rate := 16000
	var n := int(dur * rate)
	var seg := int(max(1, n / freqs.size()))
	var data := PoolByteArray()
	data.resize(n * 2)
	for i in n:
		var f: float = freqs[int(min(i / seg, freqs.size() - 1))]
		var fade: float = 1.0 - float(i % seg) / seg
		var v := int(sin(TAU * f * i / rate) * fade * vol * 32000.0)
		if v < 0:
			v += 65536
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamSample.new()
	wav.format = AudioStreamSample.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _make_sounds() -> void:
	var defs := {
		"coin": [[988.0, 1319.0], 0.16, 0.35], "bump": [[170.0, 110.0], 0.28, 0.6],
		"turbo": [[440.0, 660.0, 880.0], 0.3, 0.4], "good": [[784.0, 988.0, 1175.0], 0.27, 0.4],
		"win": [[523.0, 659.0, 784.0, 1047.0, 1047.0], 0.9, 0.45], "click": [[660.0], 0.08, 0.35],
		"no": [[220.0, 196.0], 0.2, 0.4],
	}
	for k in defs:
		var p := AudioStreamPlayer.new()
		var d: Array = defs[k]
		p.stream = _tone(d[0], d[1], d[2])
		add_child(p)
		_snd[k] = p


# musiquinha alegre em loop, gerada por codigo (sem arquivo de audio)
func _make_music() -> void:
	var rate := 11025
	var lead := [0, 4, 7, 12, 9, 7, 4, 7, 5, 9, 12, 14, 12, 9, 7, 4, 0, 4, 7, 12, 14, 16, 14, 12, 9, 12, 9, 7, 5, 7, 4, 2]
	var bass := [0, 0, 5, 5, 0, 0, 5, 7]
	var step := int(rate * 0.19)
	var n := step * lead.size()
	var data := PoolByteArray()
	data.resize(n * 2)
	var base: float = 261.63 * MUSIC_PITCH
	var p1 := 0.0
	var p2 := 0.0
	for i in n:
		var k: int = i / step
		var f1: float = base * pow(2.0, lead[k] / 12.0)
		var f2: float = base * 0.5 * pow(2.0, bass[k / 4] / 12.0)
		p1 += TAU * f1 / rate
		p2 += TAU * f2 / rate
		var e := 1.0 - float(i % step) / step
		var s := (sin(p1) + 0.35 * sin(p1 * 2.0)) * e * 0.28 + sin(p2) * (0.5 + 0.5 * e) * 0.22
		var v := int(s * 32000.0)
		if v < 0:
			v += 65536
		data[i * 2] = v & 0xFF
		data[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamSample.new()
	wav.format = AudioStreamSample.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	wav.loop_mode = AudioStreamSample.LOOP_FORWARD
	wav.loop_end = n
	var p := AudioStreamPlayer.new()
	p.stream = wav
	p.volume_db = -9.0
	add_child(p)
	p.play()


func _play_snd(k: String, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = _snd[k]
	p.pitch_scale = pitch
	p.play()


# ------------------------------------------------------------ ambiente
func _make_env() -> void:
	env = Environment.new()
	if CEU_SIMPLES:
		env.background_mode = Environment.BG_COLOR
	else:
		sky = ProceduralSky.new()
		sky.texture_size = ProceduralSky.TEXTURE_SIZE_256
		sky.sun_latitude = 38.0
		sky.sun_longitude = 150.0
		sky.sun_angle_min = 0.1      # o sol do ceu procedural fica pixelado:
		sky.sun_angle_max = 0.2      # desligado aqui e desenhado nitido mais abaixo
		sky.sun_energy = 0.0
		sky.sun_color = Color(1.0, 0.97, 0.85)
		env.background_mode = Environment.BG_SKY
		env.background_sky = sky
	env.ambient_light_color = Color(0.55, 0.57, 0.64)
	env.ambient_light_sky_contribution = 0.0
	env.fog_enabled = true
	env.fog_depth_begin = 70.0
	env.fog_depth_end = VER_LONGE
	env.fog_sun_amount = 0.0
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight.new()
	sun.rotation_degrees = Vector3(-50, -35, 0)
	sun.light_energy = 0.62
	sun.light_color = Color(1.0, 0.97, 0.9)
	add_child(sun)
	cam = Camera.new()
	cam.fov = 62.0
	# sol nitido: um quadro com textura de 256 px sempre no fundo do ceu,
	# atras dos morros (profundidade maxima) e sem sofrer com a neblina
	var ss := Shader.new()
	ss.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, skip_vertex_transform;
uniform sampler2D tex;
uniform vec3 dir;
void vertex() {
	vec3 c = normalize((INV_CAMERA_MATRIX * vec4(dir, 0.0)).xyz) * 10.0;
	VERTEX = c + vec3(VERTEX.xy * 3.5, 0.0);
	vec4 p = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	POSITION = vec4(p.xy, p.w * 0.9999, p.w);
}
void fragment() {
	vec4 t = texture(tex, UV);
	ALBEDO = t.rgb;
	ALPHA = t.a;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = ss
	sm.set_shader_param("tex", _file_tex("res://sol.png", Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER, "sun", 96))
	sm.set_shader_param("dir", Vector3(0.62, 0.4, -1.0).normalized())
	var sun_q := MeshInstance.new()
	sun_q.mesh = QuadMesh.new()
	sun_q.material_override = sm
	sun_q.extra_cull_margin = 16000.0
	sun_q.translation = Vector3(0, 0, -10)
	sun_q.visible = not CEU_SIMPLES
	cam.add_child(sun_q)
	cam.near = 1.0
	cam.far = VER_LONGE + 10.0
	add_child(cam)
	cam.current = true

	vmat = SpatialMaterial.new()
	vmat.vertex_color_use_as_albedo = true
	vmat.flags_vertex_lighting = true
	vmat.roughness = 1.0
	vmat.metallic_specular = 0.0
	# material do cenario: luz por vertice + vento e brilho da agua calculados
	# na GPU + uma textura de detalhe pequena (128 px) que da "grao" ao chao
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode vertex_lighting, specular_disabled;
uniform sampler2D detail;
varying vec2 wuv;
void vertex() {
	float w = UV.x;
	wuv = VERTEX.xz * 0.085 + vec2(VERTEX.y * 0.1);
	VERTEX.x += sin(TIME * 1.9 + VERTEX.z * 0.31 + VERTEX.y * 0.4) * w;
	VERTEX.z += cos(TIME * 1.4 + VERTEX.x * 0.23) * w * 0.5;
	if (UV.y > 0.5) {
		COLOR.rgb += vec3(0.08) * sin(TIME * 2.2 + VERTEX.z * 0.35 + VERTEX.x * 0.12);
	}
}
void fragment() {
	ALBEDO = COLOR.rgb * (0.78 + 0.44 * texture(detail, wuv).r);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	smat = ShaderMaterial.new()
	smat.shader = sh
	smat.set_shader_param("detail", _file_tex("res://tex_detalhe.png", Texture.FLAG_MIPMAPS | Texture.FLAG_REPEAT | Texture.FLAG_FILTER, "detail", 128))
	# pintura brilhante dos veiculos: reflexo do sol e contorno de luz, tudo
	# calculado por vertice (barato) e somado como brilho
	var gs := Shader.new()
	gs.code = """shader_type spatial;
render_mode vertex_lighting, specular_disabled;
uniform sampler2D reflexo;
varying vec2 muv;
varying float shine;
void vertex() {
	vec3 n = normalize((MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
	vec3 r = reflect(v, n);
	float m = 2.0 * sqrt(r.x * r.x + r.y * r.y + (r.z + 1.0) * (r.z + 1.0)) + 0.0001;
	muv = vec2(r.x / m + 0.5, 0.5 - r.y / m);
	shine = 0.3 + 0.7 * smoothstep(0.12, 0.5, max(COLOR.r, max(COLOR.g, COLOR.b)));
}
void fragment() {
	ALBEDO = COLOR.rgb;
	EMISSION = texture(reflexo, muv).rgb * shine;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
"""
	gmat = ShaderMaterial.new()
	gmat.shader = gs
	gmat.set_shader_param("reflexo", _file_tex("res://tex_reflexo.png", Texture.FLAG_FILTER, "matcap", 48))
	var sprite_flags := Texture.FLAG_MIPMAPS | Texture.FLAG_FILTER
	glow_mat = _sprite_mat(_make_tex(32, "glow", sprite_flags))
	star_mat = _sprite_mat(_make_tex(64, "star", sprite_flags))
	blob_mat = SpatialMaterial.new()
	blob_mat.flags_unshaded = true
	blob_mat.flags_transparent = true
	blob_mat.albedo_texture = _make_tex(64, "blob", sprite_flags)
	umat = SpatialMaterial.new()
	umat.vertex_color_use_as_albedo = true
	umat.flags_unshaded = true

	sparkle = _particles(12, 0.5, 0.75, Color(1.0, 0.95, 0.4), star_mat)
	sparkle.one_shot = true
	sparkle.explosiveness = 1.0
	sparkle.spread = 180.0
	sparkle.initial_velocity = 7.0
	sparkle.gravity = Vector3(0, -14, 0)
	add_child(sparkle)

	confetti = CPUParticles.new()
	var cm := CubeMesh.new()
	cm.size = Vector3(0.16, 0.16, 0.03)
	cm.material = umat
	confetti.mesh = cm
	confetti.amount = 60
	confetti.lifetime = 3.0
	confetti.emission_shape = CPUParticles.EMISSION_SHAPE_BOX
	confetti.emission_box_extents = Vector3(6, 0.3, 2)
	confetti.direction = Vector3.DOWN
	confetti.spread = 25.0
	confetti.initial_velocity = 2.0
	confetti.gravity = Vector3(0, -3, 0)
	confetti.color = Color(1.0, 0.3, 0.3)
	confetti.hue_variation = 1.0
	confetti.hue_variation_random = 1.0
	confetti.translation = Vector3(0, 4, -7)
	confetti.emitting = false
	cam.add_child(confetti)


# ---- texturas pequenas geradas por codigo (nao dependem de arquivo) ----
func _make_tex(size: int, kind: String, flags: int) -> ImageTexture:
	var img := Image.new()
	img.create(size, size, true, Image.FORMAT_RGBA8)
	img.lock()
	var grid := []
	for k in 256:
		grid.append(randf())
	var h := size * 0.5
	for y in size:
		for x in size:
			var c := Color(1, 1, 1, 1)
			if kind == "detail":      # granulado suave e repetivel para chao e pista
				var fx: float = x * 16.0 / size
				var fy: float = y * 16.0 / size
				var x0 := int(fx) % 16
				var y0 := int(fy) % 16
				var x1 := (x0 + 1) % 16
				var y1 := (y0 + 1) % 16
				var tx: float = fx - int(fx)
				var ty: float = fy - int(fy)
				var a: float = lerp(grid[y0 * 16 + x0], grid[y0 * 16 + x1], tx)
				var b: float = lerp(grid[y1 * 16 + x0], grid[y1 * 16 + x1], tx)
				var v: float = lerp(a, b, ty) * 0.75 + randf() * 0.25
				c = Color(v, v, v, 1)
			else:
				var dx: float = (x + 0.5 - h) / h
				var dy: float = (y + 0.5 - h) / h
				var d := sqrt(dx * dx + dy * dy)
				if kind == "matcap":  # reflexo da pintura: ceu, horizonte, chao e brilho do sol
					var nz := sqrt(max(0.0, 1.0 - d * d))
					var rv := Vector3(2.0 * nz * dx, -2.0 * nz * dy, 2.0 * nz * nz - 1.0)
					var env := Color(0.42, 0.36, 0.3).linear_interpolate(Color(0.06, 0.05, 0.05), clamp(-rv.y * 3.0, 0.0, 1.0))
					if rv.y > 0.0:
						env = Color(0.95, 0.97, 1.0).linear_interpolate(Color(0.2, 0.42, 0.9), pow(rv.y, 0.55))
					var sd: float = max(0.0, rv.dot(Vector3(0.35, 0.62, 0.7).normalized()))
					var hl: float = pow(sd, 70.0) * 2.2 + pow(sd, 7.0) * 0.22
					var fr: float = (0.2 + 0.8 * pow(1.0 - nz, 1.6)) * 0.62
					c = Color(min(1.0, (env.r + hl) * fr), min(1.0, (env.g + hl * 0.97) * fr), min(1.0, (env.b + hl * 0.85) * fr), 1.0)
				elif kind == "sun":     # sol de desenho: disco nitido, brilho em volta e raios
					var ang2 := atan2(dy, dx)
					var core: float = clamp((0.4 - d) * size * 0.5, 0.0, 1.0)
					var ray: float = 0.5 + 0.5 * cos(ang2 * 12.0)
					var halo: float = clamp(1.0 - (d - 0.36) / (0.42 + 0.2 * ray), 0.0, 1.0)
					halo = halo * halo * (0.45 + 0.25 * ray)
					var warm := Color(1.0, 0.9, 0.45).linear_interpolate(Color(1.0, 0.99, 0.86), clamp(1.0 - d / 0.4, 0.0, 1.0))
					c = Color(1.0, 0.93, 0.6).linear_interpolate(warm, core)
					c.a = max(core, halo * clamp((1.0 - d) * 6.0, 0.0, 1.0))
				elif kind == "blob":    # sombra redonda e macia
					c = Color(0, 0, 0, clamp(1.0 - d, 0.0, 1.0) * 0.55)
				elif kind == "glow":  # bolinha de luz
					var g: float = clamp(1.0 - d, 0.0, 1.0)
					c = Color(1, 1, 1, g * g)
				else:                 # estrela de 5 pontas
					var ang := atan2(dx, -dy)
					var seg: float = abs(fmod(abs(ang), TAU / 5.0) - PI / 5.0) / (PI / 5.0)
					var rad: float = lerp(0.95, 0.42, 1.0 - seg)
					c = Color(1, 1, 1, clamp((rad - d) * size * 0.35, 0.0, 1.0))
			img.set_pixel(x, y, c)
	img.unlock()
	img.generate_mipmaps()
	var tex := ImageTexture.new()
	tex.create_from_image(img, flags)
	return tex


# textura de um arquivo PNG da pasta do projeto; se nao existir, gera uma mais simples por codigo
func _file_tex(path: String, flags: int, kind: String, size: int) -> Texture:
	if ResourceLoader.exists(path):
		var src = load(path)
		if src is Texture:
			var img: Image = src.get_data()
			if img and not img.is_compressed():
				if flags & Texture.FLAG_MIPMAPS:
					img.generate_mipmaps()
				var tex := ImageTexture.new()
				tex.create_from_image(img, flags)
				return tex
	return _make_tex(size, kind, flags)


func _sprite_mat(tex: Texture) -> SpatialMaterial:
	var m := SpatialMaterial.new()
	m.flags_unshaded = true
	m.flags_transparent = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex
	m.params_billboard_mode = SpatialMaterial.BILLBOARD_ENABLED
	return m


func _opt_tex(path: String) -> Texture:
	if ResourceLoader.exists(path):
		return load(path) as Texture
	return null


func _particles(amount: int, life: float, size: float, col: Color, mat: Material = null) -> CPUParticles:
	var p := CPUParticles.new()
	var m := QuadMesh.new()
	m.size = Vector2(size, size)
	m.material = mat if mat else glow_mat
	p.mesh = m
	p.amount = amount
	p.lifetime = life
	p.color = col
	var cv := Curve.new()
	cv.add_point(Vector2(0, 1))
	cv.add_point(Vector2(1, 0))
	p.scale_amount_curve = cv
	p.emitting = false
	return p


# ------------------------------------ construtor de malhas (low-poly)
# Tudo e desenhado no mesmo SurfaceTool e vira UM mesh so (1 draw call).
func _begin() -> void:
	_sway = 0.0
	_wat = 0.0
	_st = SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_xf = Transform()
	_hq = 0
	_hq_min = 0.08


# fecha a malha juntando vertices repetidos (menos trabalho para a GPU)
func _done() -> Mesh:
	_st.index()
	return _st.commit()


func _commit(parent: Node, mat: Material) -> MeshInstance:
	var mi := MeshInstance.new()
	mi.mesh = _done()
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color) -> void:
	_tri_s(a, b, c, n, n, n, col, col, col)


# triangulo com normal e cor por vertice (sombreamento suave e degrade)
func _tri_s(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	if (b - a).cross(c - a).dot(na + nb + nc) > 0.0:
		var t := b
		b = c
		c = t
		var tn := nb
		nb = nc
		nc = tn
		var tc := cb
		cb = cc
		cc = tc
	var uv := Vector2(_sway, _wat)
	_st.add_color(ca)
	_st.add_normal(na)
	_st.add_uv(uv)
	_st.add_vertex(a)
	_st.add_color(cb)
	_st.add_normal(nb)
	_st.add_uv(uv)
	_st.add_vertex(b)
	_st.add_color(cc)
	_st.add_normal(nc)
	_st.add_uv(uv)
	_st.add_vertex(c)


func _local(pos: Vector3, rot: Vector3) -> Transform:
	return _xf * Transform(Basis(rot * DEG), pos)


func _box(s: Vector3, pos: Vector3, col: Color, rot := Vector3()) -> void:
	var t := _local(pos, rot)
	var h := s * 0.5
	var lo := col.darkened(0.2) if s.y > 0.5 else col   # base mais escura = volume
	var mn: float = min(s.x, min(s.y, s.z))
	if _hq > 0 and mn >= _hq_min:      # pecas principais: cantos arredondados
		_rbox(t, h, col, lo, min(0.05, mn * 0.3))
		return
	for ax in 3:
		for sg in [-1.0, 1.0]:
			var n := Vector3()
			n[ax] = sg
			var u := Vector3()
			u[(ax + 1) % 3] = 1.0
			var v := Vector3()
			v[(ax + 2) % 3] = 1.0
			var q := [(n - u - v) * h, (n + u - v) * h, (n + u + v) * h, (n - u + v) * h]
			var cs := []
			for k in 4:
				var lp: Vector3 = q[k]
				cs.append(col if lp.y > 0.0 else lo)
				q[k] = t.xform(lp)
			var wn: Vector3 = t.basis.xform(n)
			_tri_s(q[0], q[1], q[2], wn, wn, wn, cs[0], cs[1], cs[2])
			_tri_s(q[0], q[2], q[3], wn, wn, wn, cs[0], cs[2], cs[3])


# caixa de cantos arredondados (so nas pecas principais)
func _rbox(t: Transform, h: Vector3, col: Color, lo: Color, b: float) -> void:
	var E := [Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)]
	for ax in 3:
		var a1: int = (ax + 1) % 3
		var a2: int = (ax + 2) % 3
		for sg in [-1.0, 1.0]:
			var n: Vector3 = E[ax] * sg
			var wn: Vector3 = t.basis.xform(n)
			var q := []
			var cs := []
			for k in [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]:
				var lp: Vector3 = n * h[ax] + E[a1] * (k[0] * (h[a1] - b)) + E[a2] * (k[1] * (h[a2] - b))
				cs.append(col if lp.y > 0.0 else lo)
				q.append(t.xform(lp))
			_tri_s(q[0], q[1], q[2], wn, wn, wn, cs[0], cs[1], cs[2])
			_tri_s(q[0], q[2], q[3], wn, wn, wn, cs[0], cs[2], cs[3])
		for s1 in [-1.0, 1.0]:      # arestas paralelas ao eixo ax
			for s2 in [-1.0, 1.0]:
				var n1: Vector3 = E[a1] * s1
				var n2: Vector3 = E[a2] * s2
				var p1: Vector3 = n1 * h[a1] + n2 * (h[a2] - b)
				var p2: Vector3 = n1 * (h[a1] - b) + n2 * h[a2]
				var e: Vector3 = E[ax] * (h[ax] - b)
				var w1: Vector3 = t.basis.xform(n1)
				var w2: Vector3 = t.basis.xform(n2)
				var c1: Color = col if p1.y > 0.0 else lo
				var c2: Color = col if p2.y > 0.0 else lo
				var ca: Color = c1 if ax != 1 else lo
				var cb: Color = c2 if ax != 1 else lo
				var cc: Color = c1 if ax != 1 else col
				var cd: Color = c2 if ax != 1 else col
				_tri_s(t.xform(p1 - e), t.xform(p1 + e), t.xform(p2 + e), w1, w1, w2, ca, cc, cd)
				_tri_s(t.xform(p1 - e), t.xform(p2 + e), t.xform(p2 - e), w1, w2, w2, ca, cd, cb)
	for sx in [-1.0, 1.0]:          # cantos
		for sy in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				var cc2: Color = col if sy > 0.0 else lo
				_tri_s(t.xform(Vector3(sx * h.x, sy * (h.y - b), sz * (h.z - b))), t.xform(Vector3(sx * (h.x - b), sy * h.y, sz * (h.z - b))),
						t.xform(Vector3(sx * (h.x - b), sy * (h.y - b), sz * h.z)),
						t.basis.xform(Vector3(sx, 0, 0)), t.basis.xform(Vector3(0, sy, 0)), t.basis.xform(Vector3(0, 0, sz)), cc2, cc2, cc2)


func _cyl(rt: float, rb: float, h: float, pos: Vector3, col: Color, rot := Vector3(), seg := 6) -> void:
	if _hq == 2 and seg >= 6:
		seg = int(min(seg * 2, 28))
	elif _hq == 1 and seg >= 8:
		seg = int(min(seg + seg / 2, 20))
	var t := _local(pos, rot)
	var top: Vector3 = t.xform(Vector3(0, h * 0.5, 0))
	var bot: Vector3 = t.xform(Vector3(0, -h * 0.5, 0))
	var up: Vector3 = t.basis.xform(Vector3.UP)
	var lo := col.darkened(0.22) if h > 0.5 else col
	var smooth := seg >= 6
	var slope := (rb - rt) / h
	for i in seg:
		var a0: float = i * TAU / seg
		var a1: float = (i + 1) * TAU / seg
		var am := (a0 + a1) * 0.5
		var n0: Vector3 = t.basis.xform(Vector3(cos(a0 if smooth else am), slope, sin(a0 if smooth else am)).normalized())
		var n1: Vector3 = t.basis.xform(Vector3(cos(a1 if smooth else am), slope, sin(a1 if smooth else am)).normalized())
		var b0: Vector3 = t.xform(Vector3(cos(a0) * rb, -h * 0.5, sin(a0) * rb))
		var b1: Vector3 = t.xform(Vector3(cos(a1) * rb, -h * 0.5, sin(a1) * rb))
		var t0: Vector3 = t.xform(Vector3(cos(a0) * rt, h * 0.5, sin(a0) * rt))
		var t1: Vector3 = t.xform(Vector3(cos(a1) * rt, h * 0.5, sin(a1) * rt))
		if rb > 0.0:
			_tri_s(b0, b1, t0, n0, n1, n0, lo, lo, col)
			_tri(bot, b0, b1, -up, lo)
		if rt > 0.0:
			_tri_s(b1, t1, t0, n1, n1, n0, lo, col, col)
			_tri(top, t0, t1, up, col)


func _ball(r: float, pos: Vector3, col: Color, seg := 8, rings := 5) -> void:
	if _hq == 2:
		seg = int(min(seg * 2, 24))
		rings = int(min(rings * 2, 14))
	elif _hq == 1:
		seg += 4
		rings += 2
	var t := _local(pos, Vector3())
	var lo := col.darkened(0.28)
	for j in rings:
		var v0: float = -PI * 0.5 + j * PI / rings
		var v1: float = -PI * 0.5 + (j + 1) * PI / rings
		var c0 := lo.linear_interpolate(col, clamp(sin(v0) * 0.8 + 0.6, 0.0, 1.0))
		var c1 := lo.linear_interpolate(col, clamp(sin(v1) * 0.8 + 0.6, 0.0, 1.0))
		for i in seg:
			var a0: float = i * TAU / seg
			var a1: float = (i + 1) * TAU / seg
			var d00 := Vector3(cos(a0) * cos(v0), sin(v0), sin(a0) * cos(v0))
			var d10 := Vector3(cos(a1) * cos(v0), sin(v0), sin(a1) * cos(v0))
			var d01 := Vector3(cos(a0) * cos(v1), sin(v1), sin(a0) * cos(v1))
			var d11 := Vector3(cos(a1) * cos(v1), sin(v1), sin(a1) * cos(v1))
			var p00: Vector3 = t.xform(d00 * r)
			var p10: Vector3 = t.xform(d10 * r)
			var p01: Vector3 = t.xform(d01 * r)
			var p11: Vector3 = t.xform(d11 * r)
			var n00: Vector3 = t.basis.xform(d00)
			var n10: Vector3 = t.basis.xform(d10)
			var n01: Vector3 = t.basis.xform(d01)
			var n11: Vector3 = t.basis.xform(d11)
			if j > 0:
				_tri_s(p00, p10, p11, n00, n10, n11, c0, c0, c1)
			if j < rings - 1:
				_tri_s(p00, p11, p01, n00, n11, n01, c0, c1, c1)


# bola achatada/esticada (capotas, narizes, corpos arredondados)
func _ell(rad: Vector3, pos: Vector3, col: Color, seg := 10, rings := 6, rot := Vector3()) -> void:
	var keep := _xf
	_xf = _local(pos, rot) * Transform(Basis().scaled(rad), Vector3())
	_ball(1.0, Vector3(), col, seg, rings)
	_xf = keep


# sombra "assada" no chao: um disco mais escuro, sem transparencia (custo zero)
func _shadow(r: float, off := Vector3()) -> void:
	var c: Vector3 = _xf.xform(off)
	c = Vector3(c.x + r * 0.35, 0.05, c.z + r * 0.25)
	for i in 8:
		var a0: float = i * TAU / 8.0
		var a1: float = (i + 1) * TAU / 8.0
		_tri(c, c + Vector3(cos(a0), 0, sin(a0) * 0.8) * r, c + Vector3(cos(a1), 0, sin(a1) * 0.8) * r, Vector3.UP, shadow_col)


# solido arredondado: um perfil lateral (z, y) esticado na largura, com as
# bordas chanfradas e normais suaves. Da o visual de "brinquedo" moderno.
func _extrude(prof: Array, w: float, bev: float, col: Color, pos := Vector3(), rot := Vector3()) -> void:
	var t := _local(pos, rot)
	if _hq > 0 and bev >= 0.08 and prof.size() >= 4:      # pecas principais: perfil com curvas suaves
		for _it in _hq:
			var sm := []
			var m: int = prof.size()
			for i in m:
				var pa: Vector2 = prof[i]
				var pb: Vector2 = prof[(i + 1) % m]
				sm.append(pa.linear_interpolate(pb, 0.22))
				sm.append(pa.linear_interpolate(pb, 0.78))
			prof = sm
	var n := prof.size()
	var cen := Vector2()
	var ymin := 1e9
	var ymax := -1e9
	for p in prof:
		cen += p
		ymin = min(ymin, p.y)
		ymax = max(ymax, p.y)
	cen /= n
	var en := []
	for i in n:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[(i + 1) % n]
		var e: Vector2 = (b - a).normalized()
		var nn := Vector2(e.y, -e.x)
		if nn.dot((a + b) * 0.5 - cen) < 0.0:
			nn = -nn
		en.append(nn)
	var vn := []
	var vc := []
	var lo := col.darkened(0.25)
	for i in n:
		var s: Vector2 = en[i] + en[(i + n - 1) % n]
		vn.append(s.normalized())
		var p: Vector2 = prof[i]
		vc.append(lo.linear_interpolate(col, clamp((p.y - ymin) / max(0.01, ymax - ymin) * 1.6, 0.0, 1.0)))
	var hw := w * 0.5
	for i in n:
		var j: int = (i + 1) % n
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[j]
		var na: Vector2 = vn[i]
		var nb: Vector2 = vn[j]
		var ca: Color = vc[i]
		var cb: Color = vc[j]
		var NA: Vector3 = t.basis.xform(Vector3(0, na.y, na.x))
		var NB: Vector3 = t.basis.xform(Vector3(0, nb.y, nb.x))
		var A0: Vector3 = t.xform(Vector3(-hw + bev, a.y, a.x))
		var A1: Vector3 = t.xform(Vector3(hw - bev, a.y, a.x))
		var B0: Vector3 = t.xform(Vector3(-hw + bev, b.y, b.x))
		var B1: Vector3 = t.xform(Vector3(hw - bev, b.y, b.x))
		_tri_s(A0, A1, B1, NA, NA, NB, ca, ca, cb)
		_tri_s(A0, B1, B0, NA, NB, NB, ca, cb, cb)
		var ai: Vector2 = a - na * bev
		var bi: Vector2 = b - nb * bev
		for sx in [-1.0, 1.0]:
			var X: Vector3 = t.basis.xform(Vector3(sx, 0, 0))
			var A: Vector3 = A1 if sx > 0.0 else A0
			var B: Vector3 = B1 if sx > 0.0 else B0
			var AC: Vector3 = t.xform(Vector3(sx * hw, ai.y, ai.x))
			var BC: Vector3 = t.xform(Vector3(sx * hw, bi.y, bi.x))
			var C: Vector3 = t.xform(Vector3(sx * hw, cen.y, cen.x))
			_tri_s(A, B, BC, NA, NB, X, ca, cb, cb)
			_tri_s(A, BC, AC, NA, X, X, ca, cb, ca)
			_tri_s(C, AC, BC, X, X, X, ca.linear_interpolate(cb, 0.5), ca, cb)


func _torus(R: float, r: float, pos: Vector3, col: Color, col2: Color) -> void:
	var t := _local(pos, Vector3())
	var seg := 40
	var tube := 10
	for i in seg:
		var c: Color = col if (i / 2) % 2 == 0 else col2
		for j in tube:
			var q := []
			var ns := []
			for k in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var u: float = (i + k[0]) * TAU / seg
				var v: float = (j + k[1]) * TAU / tube
				var nn: Vector3 = Vector3(cos(v) * cos(u), cos(v) * sin(u), sin(v))
				ns.append(t.basis.xform(nn))
				q.append(t.xform(Vector3(cos(u) * R, sin(u) * R, 0) + nn * r))
			_tri_s(q[0], q[1], q[2], ns[0], ns[1], ns[2], c, c, c)
			_tri_s(q[0], q[2], q[3], ns[0], ns[2], ns[3], c, c, c)


func _mesh_of(key: String) -> Mesh:
	if not _meshes.has(key):
		_begin()
		_hq = 1
		call("m_" + key)
		_meshes[key] = _done()
	return _meshes[key]


# --------------------------------------------------------------- pista
func _cx(d: float) -> float:
	return (sin(d * 0.011) * 22.0 + sin(d * 0.027 + 1.3) * 7.0) * CURVE


func _pos(d: float, l: float, y := 0.0) -> Vector3:
	return Vector3(_cx(d) + l, y, -d)


func _yaw(d: float) -> float:
	return atan2(-(_cx(d + 1.0) - _cx(d - 1.0)), 2.0)


# Faixa que acompanha a pista, entre as laterais l0 e l1, de d0 ate d1
func _strip(l0: float, l1: float, y: float, cols: Array, d0: float, d1: float, step := 4.0, skip_odd := false) -> void:
	var d := d0
	while d < d1 - 0.01:
		var i := int(round((d + 400.0) / step))
		if not (skip_odd and i % 2 == 1):
			var c: Color = cols[i % cols.size()]
			var a := _pos(d, l0, y)
			var b := _pos(d, l1, y)
			var e := _pos(d + step, l0, y)
			var f := _pos(d + step, l1, y)
			_tri(a, b, e, Vector3.UP, c)
			_tri(b, f, e, Vector3.UP, c)
		d += step


func _item(name: String, d: float, l: float, yaw: float) -> void:
	items.append({"name": name, "d": d, "lat": l, "yaw": yaw})


func _obj(t: String, d: float, l: float, y: float, r: float, mat: Material = null) -> Dictionary:
	var n := MeshInstance.new()
	n.mesh = _mesh_of(t)
	n.material_override = mat if mat else vmat
	n.translation = _pos(d, l, y)
	n.rotation.y = _yaw(d)
	n.visible = false
	world.add_child(n)
	var o := {"n": n, "t": t, "d": d, "lat": l, "y": y, "r": r, "on": true, "show": true}
	objs.append(o)
	return o


func _coin(d: float, l: float, y := 1.0) -> void:
	_obj("coin", d, l, y, 0.9, gmat)


func m_coin() -> void:
	_cyl(0.62, 0.62, 0.1, Vector3(), Color(0.95, 0.68, 0.05), Vector3(90, 0, 0), 16)
	_cyl(0.52, 0.52, 0.16, Vector3(), Color(1.0, 0.82, 0.12), Vector3(90, 0, 0), 16)
	_cyl(0.3, 0.3, 0.2, Vector3(), Color(1.0, 0.94, 0.5), Vector3(90, 0, 0), 5)


func _build_world(i: int) -> void:
	if world:
		world.queue_free()
	world = Spatial.new()
	add_child(world)
	objs.clear()
	items.clear()
	var th: Dictionary = THEMES[i]
	var hor: Color = th.hor
	var ground: Color = th.ground
	shadow_col = ground.darkened(0.3)
	hill_col = ground.darkened(0.12)
	if CEU_SIMPLES:
		env.background_color = hor
	else:
		sky.sky_top_color = th.sky
		sky.sky_horizon_color = hor
		sky.ground_horizon_color = hor
		sky.ground_bottom_color = ground
	env.fog_color = hor

	# enfeites pequenos dos dois lados
	var small: Array = th.small
	var big: Array = th.big
	var d := -40.0
	while d < LEVEL_LEN + 180.0:
		for side in [-1.0, 1.0]:
			var reach := 12.0 if (th.water and side < 0.0) else 24.0
			_item(small[randi() % small.size()], d + randf() * 8.0, side * (EDGE + SCENERY_OFF + randf() * reach), randf() * TAU)
		d += 14.0
	# monumentos grandes, colinas e nuvens ao fundo
	d = 70.0
	var side2 := 1.0
	while d < LEVEL_LEN + 200.0:
		if th.water and side2 < 0.0:
			_item("boat", d, -(EDGE + 45.0 + randf() * 40.0), randf() * TAU)
		else:
			_item(big[randi() % big.size()], d, side2 * (EDGE + 45.0 + randf() * 20.0), randf() * TAU)
		side2 = -side2
		d += 150.0
	d = 0.0
	while d < LEVEL_LEN + 250.0:
		_item("hill", d + randf() * 30.0, 105.0 + randf() * 50.0, randf() * TAU)
		if not th.water:
			_item("hill", d + randf() * 30.0, -105.0 - randf() * 50.0, randf() * TAU)
		_item("puff", d, rand_range(-110.0, 110.0), randf() * TAU)
		d += 65.0
	# bandeirolas e baloes na beira da pista (balancam com o vento)
	d = 12.0
	var n_dec := 0
	while d < LEVEL_LEN + 60.0:
		var sd := -1.0 if n_dec % 2 == 0 else 1.0
		_item("balloons" if n_dec % 4 == 3 else "flag", d, sd * (ROAD_EDGE + 1.7), _yaw(d))
		n_dec += 1
		d += 22.0
	# portais por cima da pista
	if th.gate != "":
		d = 180.0
		while d < LEVEL_LEN - 60.0:
			_item(th.gate, d, 0.0, _yaw(d))
			d += 260.0
	if ROAD:
		_item("finish", LEVEL_LEN, 0.0, _yaw(LEVEL_LEN))
	_gen_level()

	# funde tudo em blocos de 100 m (cada bloco = 1 draw call)
	var g1 := [ground, ground.darkened(0.045)]
	var g2 := [ground.darkened(0.045), ground]
	var w1 := [Color(0.1, 0.55, 0.85), Color(0.13, 0.6, 0.9)]
	var c0 := -100.0
	while c0 < LEVEL_LEN + 300.0:
		var c1 := c0 + BLOCO
		_begin()
		_hq = 1 if CENARIO_CAPRICHADO else 0
		_hq_min = 0.4
		var shore := -EDGE - 22.0
		# faixas distantes: mais baixas e sobrepostas, para nao aparecer emenda
		_wat = 1.0 if th.water else 0.0
		_strip(-420.0, -150.0, -0.2, w1 if th.water else g1, c0, c1, 20.0)
		_wat = 0.0
		_strip(150.0, 420.0, -0.2, g1, c0, c1, 20.0)
		if th.water:
			_wat = 1.0
			_strip(-156.0, shore, 0.0, w1, c0, c1, 5.0)
			_wat = 0.0
			_strip(shore, shore + 2.0, 0.0, [Color(0.92, 0.98, 1.0), Color(0.7, 0.9, 0.97)], c0, c1, 5.0)
			_strip(shore + 2.0, -ROAD_EDGE, 0.0, g1, c0, c1, 5.0)
		else:
			_strip(-156.0, -60.0, 0.0, g2, c0, c1, 5.0)
			_strip(-60.0, -ROAD_EDGE, 0.0, g1, c0, c1, 5.0)
		_strip(ROAD_EDGE, 60.0, 0.0, g1, c0, c1, 5.0)
		_strip(60.0, 156.0, 0.0, g2, c0, c1, 5.0)
		_center(c0, c1, ground)
		for it in items:
			if it.d >= c0 and it.d < c1:
				_xf = Transform(Basis(Vector3(0, it.yaw, 0)), _pos(it.d, it.lat))
				_sway = 0.0
				call("p_" + it.name)
		_sway = 0.0
		_commit(world, smat)
		c0 = c1


func _road(c0: float, c1: float) -> void:
	var kerb := [Color(0.9, 0.15, 0.15), Color.white]
	var asf := [Color(0.27, 0.27, 0.33), Color(0.277, 0.277, 0.337)]
	var dash := [Color(0.92, 0.92, 0.95), asf[1]]
	_strip(-ROAD_EDGE, -ROAD_EDGE + 0.8, 0.0, kerb, c0, c1, 5.0)
	_strip(-ROAD_EDGE + 0.8, -2.3, 0.0, asf, c0, c1, 5.0)
	_strip(-2.3, -2.1, 0.0, dash, c0, c1, 5.0)
	_strip(-2.1, 2.1, 0.0, asf, c0, c1, 5.0)
	_strip(2.1, 2.3, 0.0, dash, c0, c1, 5.0)
	_strip(2.3, ROAD_EDGE - 0.8, 0.0, asf, c0, c1, 5.0)
	_strip(ROAD_EDGE - 0.8, ROAD_EDGE, 0.0, kerb, c0, c1, 5.0)


func p_flag() -> void:
	var c: Color = [Color("ff3b3b"), Color("ffd21f"), Color("29c46a"), Color("2e9bff"), Color("ff7ad9"), Color("ff8a00")][randi() % 6]
	_cyl(0.07, 0.09, 4.4, Vector3(0, 2.2, 0), Color.white, Vector3(), 6)
	_ball(0.16, Vector3(0, 4.5, 0), Color(1.0, 0.85, 0.2))
	_sway = 0.22
	_extrude([Vector2(0.0, 4.3), Vector2(0.0, 3.3), Vector2(1.5, 3.8)], 0.06, 0.01, c, Vector3(0.05, 0, 0))
	_sway = 0.0


func p_balloons() -> void:
	_box(Vector3(0.6, 0.5, 0.6), Vector3(0, 0.25, 0), Color(0.95, 0.3, 0.4))
	_box(Vector3(0.64, 0.12, 0.64), Vector3(0, 0.3, 0), Color(1.0, 0.9, 0.3))
	var cols := [Color("ff3b3b"), Color("ffd21f"), Color("2e9bff"), Color("29c46a"), Color("ff7ad9")]
	for k in 3:
		var ox: float = (k - 1) * 0.55
		var h: float = 3.4 + (k % 2) * 0.7
		_sway = 0.1
		_box(Vector3(0.04, h - 0.9, 0.04), Vector3(ox * 0.5, 0.5 + (h - 0.9) * 0.5, 0), Color.white, Vector3(0, 0, -ox * 12.0))
		_sway = 0.2
		var c: Color = cols[randi() % cols.size()]
		_ball(0.55, Vector3(ox, h, 0), c, 10, 6)
		_cyl(0.0, 0.14, 0.2, Vector3(ox, h - 0.62, 0), c.darkened(0.2), Vector3(), 5)
	_sway = 0.0


# arco inflavel arco-iris por cima da pista
func p_rainbow() -> void:
	var w := ROAD_EDGE + 1.6
	var n := 16
	for k in n:
		var a: float = (k + 0.5) * PI / n
		var c := Color.from_hsv(float(k) / n, 0.8, 1.0)
		_cyl(0.75, 0.75, w * PI / n * 1.12, Vector3(cos(a) * w, sin(a) * w * 0.8 + 0.6, 0), c, Vector3(0, 0, a / DEG), 8)
	for sx in [-1.0, 1.0]:
		_cyl(1.0, 1.2, 1.2, Vector3(sx * w, 0.6, 0), Color(1.0, 0.85, 0.2), Vector3(), 8)
		_sway = 0.2
		_ball(0.6, Vector3(sx * (w + 1.4), 5.0, 0), Color("ff3b3b"), 10, 6)
		_ball(0.6, Vector3(sx * (w + 2.2), 4.2, 0.3), Color("2e9bff"), 10, 6)
		_sway = 0.0


func p_pylon() -> void:
	var stone := Color(0.93, 0.78, 0.5)
	var w := ROAD_EDGE + 2.2
	for sx in [-1.0, 1.0]:
		_cyl(1.6, 2.4, 10.0, Vector3(sx * w, 5.0, 0), stone, Vector3(0, 45, 0), 4)
		_cyl(2.0, 1.6, 0.8, Vector3(sx * w, 10.4, 0), Color(1.0, 0.82, 0.2), Vector3(0, 45, 0), 4)
		for k in 3:
			_box(Vector3(2.9 - k * 0.25, 0.35, 0.3), Vector3(sx * w, 2.5 + k * 2.4, 1.55 - k * 0.2), [Color("2e9bff"), Color("ff5a3b"), Color("29c46a")][k])
	_box(Vector3(w * 2.0, 1.6, 2.0), Vector3(0, 8.2, 0), stone.darkened(0.06))
	_box(Vector3(w * 2.0 + 0.6, 0.4, 2.4), Vector3(0, 9.2, 0), Color(1.0, 0.82, 0.2))
	_cyl(1.3, 1.3, 0.3, Vector3(0, 8.2, 1.1), Color(1.0, 0.75, 0.1), Vector3(90, 0, 0), 14)
	_cyl(0.8, 0.8, 0.34, Vector3(0, 8.2, 1.1), Color(1.0, 0.45, 0.15), Vector3(90, 0, 0), 14)


func p_cgate() -> void:
	var stone := Color(0.74, 0.74, 0.8)
	var w := ROAD_EDGE + 2.0
	for sx in [-1.0, 1.0]:
		_cyl(1.7, 1.9, 9.0, Vector3(sx * w, 4.5, 0), stone, Vector3(), 10)
		_cyl(2.1, 1.7, 0.7, Vector3(sx * w, 9.3, 0), stone.lightened(0.1), Vector3(), 10)
		_cyl(0.0, 2.2, 3.6, Vector3(sx * w, 11.4, 0), Color(0.85, 0.2, 0.25), Vector3(), 10)
		_cyl(0.05, 0.05, 1.6, Vector3(sx * w, 13.9, 0), Color.white, Vector3(), 4)
		_sway = 0.2
		_extrude([Vector2(0.0, 14.6), Vector2(0.0, 13.8), Vector2(1.3, 14.2)], 0.06, 0.01, Color(1.0, 0.85, 0.1), Vector3(sx * w, 0, 0))
		_sway = 0.0
	_box(Vector3(w * 2.0, 2.2, 1.6), Vector3(0, 8.3, 0), stone)
	for k in 7:
		_box(Vector3(1.1, 0.9, 1.6), Vector3((k - 3) * 2.3, 9.8, 0), stone.lightened(0.08))
	for k in 4:
		_sway = 0.1
		_extrude([Vector2(-0.8, 7.2), Vector2(0.8, 7.2), Vector2(0.8, 5.4), Vector2(0.0, 4.6), Vector2(-0.8, 5.4)], 0.08, 0.02,
				Color("ff3b3b") if k % 2 == 0 else Color("2e9bff"), Vector3((k - 1.5) * 3.4, 0, 0.9), Vector3(0, 90, 0))
	_sway = 0.0


func p_hill() -> void:
	var r := 35.0 + randf() * 25.0
	var h := 16.0 + randf() * 22.0
	_cyl(r * 0.3, r, h, Vector3(0, h * 0.5 - 1.0, 0), hill_col, Vector3(), 7)
	_cyl(0.0, r * 0.3, h * 0.22, Vector3(0, h * 1.11 - 1.0, 0), hill_col.lightened(0.12), Vector3(), 7)


func p_puff() -> void:
	var y := 34.0 + randf() * 14.0
	_ball(5.0, Vector3(0, y, 0), Color.white)
	_ball(3.6, Vector3(4.5, y - 0.8, 1.0), Color.white)
	_ball(3.2, Vector3(-4.2, y - 1.0, -0.6), Color(0.95, 0.97, 1.0))


# ---------------------------------------------------- objetos de cenario
func p_finish() -> void:
	for sx in [-1.0, 1.0]:
		_cyl(0.4, 0.4, 7.0, Vector3(sx * (ROAD_EDGE + 0.5), 3.5, 0), Color(0.9, 0.2, 0.2))
	for k in 16:
		for r in 2:
			_box(Vector3(1.05, 0.8, 0.3), Vector3(-7.9 + k * 1.05, 6.0 + r * 0.8, 0), Color.white if (k + r) % 2 == 0 else Color(0.1, 0.1, 0.1))


func p_palm() -> void:
	_shadow(1.9, Vector3(1.0, 0, 0))
	var trunk := Color(0.6, 0.42, 0.24)
	# tronco curvo em 4 gomos
	var x := 0.0
	for k in 4:
		var lean: float = 4.0 + k * 5.0
		_cyl(0.3 - k * 0.04, 0.36 - k * 0.04, 1.4, Vector3(x, 0.65 + k * 1.3, 0), trunk if k % 2 == 0 else trunk.darkened(0.12), Vector3(0, 0, -lean), 7)
		x += sin(lean * DEG) * 1.35
	var top := Vector3(x, 5.25, 0)
	for i in 7:
		var a: float = i * TAU / 7.0
		var dir: Vector3 = Vector3(cos(a), 0, -sin(a))
		var g: Color = Color(0.18, 0.68, 0.28) if i % 2 == 0 else Color(0.25, 0.76, 0.3)
		_sway = 0.14
		_box(Vector3(1.7, 0.1, 0.75), top + dir * 0.8 + Vector3(0, 0.1, 0), g, Vector3(0, a / DEG, -12))
		_box(Vector3(1.5, 0.09, 0.55), top + dir * 2.15 + Vector3(0, -0.4, 0), g.darkened(0.08), Vector3(0, a / DEG, -38))
	_sway = 0.0
	_ball(0.28, top + Vector3(0.3, -0.3, 0.2), Color(0.45, 0.28, 0.12))
	_ball(0.26, top + Vector3(-0.25, -0.35, -0.2), Color(0.4, 0.25, 0.1))


func p_umbrella() -> void:
	_shadow(2.1)
	var c: Color = [Color(0.95, 0.25, 0.3), Color(1.0, 0.75, 0.1), Color(0.2, 0.6, 0.95)][randi() % 3]
	_cyl(0.06, 0.06, 2.6, Vector3(0, 1.3, 0), Color.white, Vector3(), 4)
	_sway = 0.05
	_cyl(0.0, 2.0, 0.8, Vector3(0, 2.8, 0), c, Vector3(), 10)
	_sway = 0.0
	_box(Vector3(1.0, 0.08, 2.2), Vector3(1.4, 0.05, 0), c.lightened(0.4))


func p_ball() -> void:
	_ball(0.6, Vector3(0, 0.6, 0), Color(1.0, 0.4, 0.5))
	_cyl(1.2, 1.5, 0.9, Vector3(2.5, 0.45, 1.0), Color(0.9, 0.78, 0.5), Vector3(), 8)
	_cyl(0.0, 0.5, 0.8, Vector3(2.5, 1.3, 1.0), Color(0.9, 0.78, 0.5), Vector3(), 8)


func p_lighthouse() -> void:
	_shadow(4.0)
	for i in 5:
		_cyl(2.6 - i * 0.3, 2.9 - i * 0.3, 4.0, Vector3(0, 2.0 + i * 4.0, 0), Color.white if i % 2 == 0 else Color(0.9, 0.2, 0.2), Vector3(), 8)
	_cyl(1.6, 1.6, 2.0, Vector3(0, 21.0, 0), Color(1.0, 0.95, 0.5), Vector3(), 8)
	_cyl(0.0, 2.2, 2.0, Vector3(0, 23.0, 0), Color(0.9, 0.2, 0.2), Vector3(), 8)


func p_boat() -> void:
	_box(Vector3(2.4, 1.2, 7.0), Vector3(0, 0.5, 0), Color(0.95, 0.95, 0.95))
	_cyl(0.1, 0.1, 8.0, Vector3(0, 5.0, 0), Color(0.5, 0.35, 0.2), Vector3(), 4)
	_sway = 0.12
	_box(Vector3(0.08, 5.5, 3.5), Vector3(0, 5.2, 1.9), [Color(1.0, 0.4, 0.3), Color(1.0, 0.85, 0.2), Color.white][randi() % 3], Vector3(8, 0, 0))


func p_pyramid() -> void:
	var s := 22.0 + randf() * 14.0
	_cyl(0.0, s, s * 1.15, Vector3(0, s * 0.57, 0), Color(0.9, 0.72, 0.38), Vector3(), 4)
	_cyl(0.0, s * 0.45, s * 0.52, Vector3(s * 1.1, s * 0.26, s * 0.6), Color(0.86, 0.68, 0.36), Vector3(), 4)


func p_obelisk() -> void:
	_shadow(1.1)
	_cyl(0.45, 0.75, 7.0, Vector3(0, 3.5, 0), Color(0.85, 0.7, 0.45), Vector3(), 4)
	_cyl(0.0, 0.45, 0.9, Vector3(0, 7.45, 0), Color(1.0, 0.85, 0.3), Vector3(), 4)


func p_rock() -> void:
	_shadow(1.6)
	_ball(1.2, Vector3(0, 0.5, 0), Color(0.6, 0.58, 0.55))
	_ball(0.7, Vector3(1.3, 0.3, 0.4), Color(0.52, 0.5, 0.48))


func p_cactus() -> void:
	_shadow(0.9)
	var c := Color(0.25, 0.6, 0.3)
	_cyl(0.3, 0.4, 3.4, Vector3(0, 1.7, 0), c)
	_cyl(0.25, 0.25, 1.2, Vector3(0.75, 1.8, 0), c, Vector3(0, 0, 90), 5)
	_cyl(0.2, 0.25, 1.2, Vector3(1.2, 2.4, 0), c, Vector3(), 5)


func p_cypress() -> void:
	_shadow(1.3)
	_cyl(0.2, 0.2, 1.0, Vector3(0, 0.5, 0), Color(0.45, 0.3, 0.18), Vector3(), 4)
	_cyl(0.0, 1.1, 7.0, Vector3(0, 4.3, 0), Color(0.12, 0.42, 0.2))


func p_column() -> void:
	_shadow(1.0)
	var c := Color(0.95, 0.93, 0.88)
	_box(Vector3(1.5, 0.4, 1.5), Vector3(0, 0.2, 0), c)
	var h := 3.0 + randf() * 3.5
	_cyl(0.5, 0.55, h, Vector3(0, 0.4 + h * 0.5, 0), c, Vector3(), 8)
	if h > 5.0:
		_box(Vector3(1.5, 0.4, 1.5), Vector3(0, 0.6 + h, 0), c)


func p_coliseum() -> void:
	_shadow(24.0)
	var c := Color(0.9, 0.84, 0.72)
	for tier in 3:
		var y: float = tier * 6.0
		for i in 16:
			var a: float = i * TAU / 16.0
			if tier == 2 and i > 10:
				continue
			_cyl(0.9, 0.9, 5.0, Vector3(cos(a) * 20.0, y + 2.5, sin(a) * 20.0), c, Vector3(), 5)
		_cyl(21.0, 21.0, 1.0, Vector3(0, y + 5.5, 0), c.darkened(0.08), Vector3(), 16)
	_cyl(18.0, 18.0, 17.0, Vector3(0, 8.5, 0), Color(0.45, 0.4, 0.35), Vector3(), 16)


func p_arch() -> void:
	var c := Color(0.93, 0.9, 0.82)
	var w := ROAD_EDGE + 1.2
	for sx in [-1.0, 1.0]:
		_box(Vector3(2.0, 8.0, 2.4), Vector3(sx * w, 4.0, 0), c)
		_cyl(0.35, 0.35, 6.0, Vector3(sx * (w - 0.6), 3.0, 1.4), c.lightened(0.3))
	_box(Vector3(w * 2.0 + 3.0, 2.6, 2.6), Vector3(0, 9.3, 0), c)
	_box(Vector3(w * 2.0 + 4.0, 0.5, 3.0), Vector3(0, 10.8, 0), c.darkened(0.12))


func p_pine() -> void:
	_shadow(2.0)
	_cyl(0.28, 0.36, 1.6, Vector3(0, 0.8, 0), Color(0.45, 0.3, 0.18), Vector3(), 6)
	for i in 4:
		_sway = 0.03 + i * 0.03
		_cyl(0.0, 2.1 - i * 0.45, 2.2, Vector3(0, 2.2 + i * 1.25, 0), Color(0.1, 0.42 + i * 0.05, 0.2 + i * 0.02), Vector3(), 9)


func p_bush() -> void:
	_shadow(1.3)
	var g := Color(0.2, 0.6, 0.25)
	_ball(0.95, Vector3(0, 0.6, 0), g)
	_ball(0.7, Vector3(0.9, 0.45, 0.2), g.lightened(0.12))
	_ball(0.6, Vector3(-0.8, 0.4, -0.2), g.darkened(0.1))
	var f: Color = [Color(1.0, 0.4, 0.5), Color(1.0, 0.9, 0.3), Color.white, Color(0.75, 0.5, 1.0)][randi() % 4]
	for k in 5:
		var a: float = k * 1.3
		_cyl(0.16, 0.16, 0.08, Vector3(cos(a) * 0.6, 1.25 - (k % 2) * 0.25, sin(a) * 0.6), f, Vector3(40 * cos(a), 0, 40 * sin(a)), 6)


func p_castle() -> void:
	_shadow(15.0)
	var stone := Color(0.72, 0.72, 0.76)
	for i in 4:
		var x := 9.0 if i % 2 == 0 else -9.0
		var z := 9.0 if i < 2 else -9.0
		_cyl(2.6, 2.6, 14.0, Vector3(x, 7.0, z), stone, Vector3(), 8)
		_cyl(0.0, 3.3, 5.0, Vector3(x, 16.5, z), Color(0.85, 0.2, 0.25), Vector3(), 8)
		_sway = 0.2
		_box(Vector3(1.4, 0.8, 0.05), Vector3(x + 0.7, 19.8, z), Color(1.0, 0.85, 0.1))
		_sway = 0.0
	for k in 6:   # ameias em cima das muralhas
		for s in [-1.0, 1.0]:
			_box(Vector3(1.5, 1.2, 1.5), Vector3(-6.25 + k * 2.5, 9.6, s * 9.0), stone.lightened(0.08))
			_box(Vector3(1.5, 1.2, 1.5), Vector3(s * 9.0, 9.6, -6.25 + k * 2.5), stone.lightened(0.08))
	for k in 4:
		_box(Vector3(0.9, 1.6, 0.2), Vector3(-2.2 + k * 1.45, 13.0, 4.05), Color(0.25, 0.3, 0.45))
	_box(Vector3(18.0, 9.0, 1.5), Vector3(0, 4.5, 9.0), stone)
	_box(Vector3(18.0, 9.0, 1.5), Vector3(0, 4.5, -9.0), stone)
	_box(Vector3(1.5, 9.0, 18.0), Vector3(9.0, 4.5, 0), stone)
	_box(Vector3(1.5, 9.0, 18.0), Vector3(-9.0, 4.5, 0), stone)
	_box(Vector3(8.0, 18.0, 8.0), Vector3(0, 9.0, 0), stone.lightened(0.1))
	_cyl(0.0, 6.5, 6.0, Vector3(0, 21.0, 0), Color(0.3, 0.4, 0.8), Vector3(0, 45, 0), 4)
	_box(Vector3(3.0, 4.5, 0.3), Vector3(0, 2.25, 9.8), Color(0.4, 0.25, 0.12))


func p_cherry() -> void:
	_shadow(2.3)
	_cyl(0.25, 0.4, 2.6, Vector3(0, 1.3, 0), Color(0.35, 0.22, 0.18), Vector3(), 5)
	var pink := Color(1.0, 0.7, 0.82)
	_sway = 0.1
	_ball(1.7, Vector3(0, 3.7, 0), pink)
	_ball(1.2, Vector3(1.3, 3.2, 0.4), pink.lightened(0.2))
	_ball(1.1, Vector3(-1.1, 3.3, -0.6), pink.darkened(0.08))


func p_lantern() -> void:
	_shadow(0.8)
	var c := Color(0.6, 0.6, 0.62)
	_cyl(0.2, 0.3, 1.6, Vector3(0, 0.8, 0), c)
	_box(Vector3(0.8, 0.7, 0.8), Vector3(0, 1.95, 0), Color(1.0, 0.9, 0.5))
	_cyl(0.0, 0.9, 0.6, Vector3(0, 2.6, 0), c, Vector3(0, 45, 0), 4)


func p_pagoda() -> void:
	_shadow(8.0)
	for i in 5:
		var s: float = 10.0 - i * 1.6
		_box(Vector3(s, 3.2, s), Vector3(0, 1.6 + i * 4.4, 0), Color(0.95, 0.92, 0.85))
		_cyl(s * 0.5, s * 0.98, 1.2, Vector3(0, 3.8 + i * 4.4, 0), Color(0.75, 0.15, 0.15), Vector3(0, 45, 0), 4)
	_cyl(0.05, 0.3, 4.0, Vector3(0, 24.0, 0), Color(1.0, 0.85, 0.2), Vector3(), 4)


func p_torii() -> void:
	var red := Color(0.9, 0.18, 0.15)
	var w := ROAD_EDGE + 1.0
	for sx in [-1.0, 1.0]:
		_cyl(0.45, 0.5, 8.5, Vector3(sx * w, 4.25, 0), red, Vector3(), 8)
		_box(Vector3(1.4, 0.6, 1.4), Vector3(sx * w, 0.3, 0), Color(0.15, 0.15, 0.15))
	_box(Vector3(w * 2.0 + 1.0, 0.6, 0.6), Vector3(0, 7.0, 0), red)
	_box(Vector3(w * 2.0 + 4.5, 0.8, 1.0), Vector3(0, 8.8, 0), red)
	_box(Vector3(w * 2.0 + 5.5, 0.35, 1.3), Vector3(0, 9.35, 0), Color(0.15, 0.15, 0.15))


func p_house() -> void:
	_shadow(4.8)
	var c: Color = [Color(1.0, 0.85, 0.6), Color(0.7, 0.85, 1.0), Color(1.0, 0.75, 0.8), Color(0.8, 0.95, 0.75)][randi() % 4]
	var roof: Color = [Color(0.85, 0.3, 0.25), Color(0.3, 0.45, 0.75), Color(0.55, 0.35, 0.25)][randi() % 3]
	_box(Vector3(6.0, 4.0, 6.0), Vector3(0, 2.0, 0), c)
	_box(Vector3(6.4, 0.3, 6.4), Vector3(0, 0.15, 0), c.darkened(0.25))
	# telhado de duas aguas (perfil triangular esticado)
	_extrude([Vector2(-3.6, 4.0), Vector2(0.0, 6.6), Vector2(3.6, 4.0), Vector2(3.6, 3.8), Vector2(-3.6, 3.8)], 6.8, 0.15, roof, Vector3(), Vector3(0, 90, 0))
	_box(Vector3(0.9, 1.8, 0.9), Vector3(1.6, 5.8, 1.2), Color(0.75, 0.4, 0.3))
	_box(Vector3(1.5, 2.6, 0.2), Vector3(0, 1.3, -3.0), Color.white)
	_box(Vector3(1.2, 2.3, 0.25), Vector3(0, 1.15, -3.02), Color(0.5, 0.3, 0.15))
	_ball(0.1, Vector3(0.4, 1.2, -3.2), Color(1.0, 0.85, 0.2))
	for sx in [-1.9, 1.9]:
		_box(Vector3(1.5, 1.5, 0.2), Vector3(sx, 2.5, -3.0), Color.white)
		_box(Vector3(1.15, 1.15, 0.25), Vector3(sx, 2.5, -3.02), Color(0.55, 0.82, 1.0))
		_box(Vector3(1.6, 0.25, 0.5), Vector3(sx, 1.65, -3.15), Color(0.9, 0.35, 0.4))
	_box(Vector3(2.0, 0.25, 1.2), Vector3(0, 0.12, -3.5), Color(0.7, 0.7, 0.72))


# ------------------------------------------------------------------ UI
func _find_font() -> void:
	for fp in ["res://fonte.ttf", "res://fonte.otf"]:
		if ResourceLoader.exists(fp):
			_font_data = load(fp)
			return
	var f := File.new()
	for p in ["/system/fonts/Roboto-Bold.ttf", "/system/fonts/Roboto-Regular.ttf", "/system/fonts/DroidSans-Bold.ttf",
			"/system/fonts/DroidSans.ttf", "/system/fonts/NotoSans-Regular.ttf",
			"/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", "C:/Windows/Fonts/arialbd.ttf",
			"/System/Library/Fonts/Supplemental/Arial Bold.ttf"]:
		if f.file_exists(p):
			_font_data = DynamicFontData.new()
			_font_data.font_path = p
			return


func _font(size: int) -> Font:
	if _font_data == null:
		return null
	if not _fonts.has(size):
		var f := DynamicFont.new()
		f.font_data = _font_data
		f.size = size
		f.outline_size = int(max(2, size / 12))
		f.outline_color = UI_OUTLINE
		f.use_filter = true
		_fonts[size] = f
	return _fonts[size]


func _label(p: Node, txt: String, fs: int, col := Color.white) -> Label:
	var l := Label.new()
	l.text = txt
	if _font(fs):
		l.add_font_override("font", _font(fs))
	l.add_color_override("font_color", col)
	l.align = Label.ALIGN_CENTER
	p.add_child(l)
	return l


func _button(p: Node, txt: String, fs: int, col: Color, method: String, binds := []) -> Button:
	var b := Button.new()
	b.text = txt
	if _font(fs):
		b.add_font_override("font", _font(fs))
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		if st == "pressed":
			sb.bg_color = col.darkened(0.2)
		elif st == "disabled":
			sb.bg_color = Color(0.45, 0.45, 0.5)
		sb.set_corner_radius_all(UI_RADIUS)
		for m in 4:
			sb.set_default_margin(m, 12)
		sb.border_width_bottom = 6
		sb.border_color = sb.bg_color.darkened(0.35)
		sb.shadow_size = 6
		sb.shadow_color = Color(0, 0, 0, 0.3)
		sb.anti_aliasing_size = 2
		if st == "focus":   # destaque bem visivel para controle remoto
			sb.draw_center = false
			sb.set_border_width_all(7)
			sb.border_color = Color.white
			sb.set_expand_margin_all(5)
		b.add_stylebox_override(st, sb)
	b.connect("pressed", self, method, binds)
	p.add_child(b)
	var gloss := _panel(b, Color(1, 1, 1, 0.16), int(max(2, UI_RADIUS - 4)))   # brilho no topo do botao
	gloss.anchor_right = 1.0
	gloss.anchor_bottom = 0.45
	gloss.margin_left = 6
	gloss.margin_top = 5
	gloss.margin_right = -6
	return b


func _panel(p: Node, col: Color, radius: int) -> Panel:
	var pn := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	pn.add_stylebox_override("panel", sb)
	pn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(pn)
	return pn


func _full(p: Node, c: Control) -> Control:
	p.add_child(c)
	c.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	return c


func _row(p: Node) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGN_CENTER
	hb.add_constant_override("separation", 14)
	p.add_child(hb)
	return hb


func _make_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var navy: Color = UI_DARK
	var gold := Color(1.0, 0.85, 0.15)
	# imagens opcionais: se o arquivo nao existir, o jogo desenha tudo por codigo
	logo_tex = _opt_tex("res://logo.png")
	tex_title = _opt_tex("res://titulo.png")
	tex_cover = _opt_tex("res://capa.png")
	for i in THEMES.size():
		tex_thumbs.append(_opt_tex("res://cena_%d.png" % i))

	# ---------- HUD do jogo ----------
	hud = _full(ui, Control.new())
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_p1 = _panel(hud, Color(navy.r, navy.g, navy.b, 0.5), 34)
	hud_p2 = _panel(hud, Color(navy.r, navy.g, navy.b, 0.5), 34)
	var exit_btn := _button(hud, "X", 30, Color(0.9, 0.3, 0.3), "_go_menu")
	exit_btn.focus_mode = Control.FOCUS_NONE
	exit_btn.rect_position = Vector2(16, 16)
	exit_btn.rect_size = Vector2(64, 64)
	exit_btn.visible = not MODO_FICHA
	var ci := CoinIcon.new()
	ci.rect_position = Vector2(104, 24)
	ci.rect_size = Vector2(48, 48)
	hud.add_child(ci)
	coin_lbl = _label(hud, "0", 44, gold)
	coin_lbl.rect_position = Vector2(162, 20)
	info_lbl = _label(hud, "", 40)
	msg_lbl = _label(hud, "", 96, Color(1.0, 0.95, 0.3))
	bar = ProgressBar.new()
	bar.percent_visible = false
	bar.max_value = 1.0
	bar.step = 0.001
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.3, 0.85, 0.35)
	fill.set_corner_radius_all(12)
	bar.add_stylebox_override("fg", fill)
	var back := StyleBoxFlat.new()
	back.bg_color = Color(navy.r, navy.g, navy.b, 0.5)
	back.set_corner_radius_all(12)
	bar.add_stylebox_override("bg", back)
	hud.add_child(bar)

	# ---------- menu: titulo em cima, veiculo no meio, cartoes embaixo ----------
	menu = _full(ui, Control.new())
	menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top := ColorRect.new()
	top.color = Color(navy.r, navy.g, navy.b, 0.55)
	menu.add_child(top)
	top.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
	top.margin_bottom = 150
	var tv := VBoxContainer.new()
	tv.add_constant_override("separation", 0)
	menu.add_child(tv)
	tv.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
	tv.margin_top = 6
	if tex_title:
		var ti := TextureRect.new()
		ti.texture = tex_title
		ti.expand = true
		ti.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ti.rect_min_size = Vector2(0, 104)
		ti.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(ti)
		title_node = ti
	else:
		title_node = _label(tv, TITLE, 76, gold)
	_label(tv, SUBTITLE, 26)
	var lg := Logo.new()
	lg.tex = logo_tex
	if logo_tex:
		lg.rect_position = Vector2(18, 14)
		lg.rect_size = Vector2(174, 120)
	else:
		lg.rect_position = Vector2(22, 18)
		lg.rect_size = Vector2(64, 64)
		var br := _label(menu, MARCA, 20)
		br.rect_position = Vector2(14, 86)
	menu.add_child(lg)
	var st1 := Stripe.new()
	st1.kind = UI_STRIPE
	st1.col = UI_ACCENT
	st1.flip = true
	st1.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(st1)
	st1.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
	st1.margin_top = 150
	st1.margin_bottom = 162 if UI_STRIPE != 1 else 156
	var bot := ColorRect.new()
	bot.color = Color(navy.r, navy.g, navy.b, 0.7)
	menu.add_child(bot)
	bot.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
	bot.margin_top = -334
	var st2 := Stripe.new()
	st2.kind = UI_STRIPE
	st2.col = UI_ACCENT
	st2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(st2)
	st2.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
	st2.margin_top = -346 if UI_STRIPE != 1 else -340
	st2.margin_bottom = -334
	var cc := CenterContainer.new()
	menu.add_child(cc)
	cc.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
	cc.margin_top = -334
	var vb := VBoxContainer.new()
	vb.add_constant_override("separation", 8 if MODELS.size() > 1 else 10)
	cc.add_child(vb)
	hint_lbl = _label(vb, "", 34, Color(1.0, 0.95, 0.4))
	var pr := _row(vb)
	var np: int = MODELS.size() if MODELS.size() > 1 else COLORS.size()
	for i in np:
		var pb: Button
		if MODELS.size() > 1:
			pb = _button(pr, MODELS[i].name, 22, MODELS[i].col.darkened(0.12), "_pick_press", [i])
			pb.rect_min_size = Vector2(178, 52)
		else:
			pb = _button(pr, "", 22, COLORS[i], "_pick_press", [i])
			pb.rect_min_size = Vector2(120, 52)
		pb.connect("focus_entered", self, "_pick", [i])
		pick_btns.append(pb)
	cred_lbl = _label(menu, "", 30, gold)
	var hb := _row(vb)
	for i in THEMES.size():
		var col := VBoxContainer.new()
		hb.add_child(col)
		var th: Dictionary = THEMES[i]
		var b := _button(col, "", 30, th.btn, "_try_start", [i])
		b.connect("focus_entered", self, "_theme_focus", [i])
		b.rect_min_size = Vector2(204, CARD_H)
		var ic := ThemeIcon.new()
		ic.kind = i
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if tex_thumbs[i]:      # miniatura de verdade do cenario
			var th_img := TextureRect.new()
			th_img.texture = tex_thumbs[i]
			th_img.expand = true
			th_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			th_img.mouse_filter = Control.MOUSE_FILTER_IGNORE
			th_img.rect_position = Vector2(8, 8)
			th_img.rect_size = Vector2(188, CARD_H - 52)
			b.add_child(th_img)
			ic.has_img = true
			ic.rect_position = Vector2(8, 8)
			ic.rect_size = Vector2(188, CARD_H - 52)
		else:
			ic.rect_position = Vector2(52, 14)
			ic.rect_size = Vector2(100, 80)
		b.add_child(ic)
		var nl := _label(b, th.name, 28)
		nl.rect_position = Vector2(0, CARD_H - 44)
		nl.rect_size = Vector2(204, 38)
		var s := Stars.new()
		s.rect_min_size = Vector2(120, 32)
		col.add_child(s)
		theme_btns.append(b)
		theme_icons.append(ic)
		theme_names.append(nl)
		theme_stars.append(s)
	# ---------- tela de resultado ----------
	result = _full(ui, Control.new())
	var dim: ColorRect = _full(result, ColorRect.new())
	dim.color = Color(navy.r, navy.g, navy.b, 0.45)
	var rc: CenterContainer = _full(result, CenterContainer.new())
	var card := PanelContainer.new()
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(navy.r, navy.g, navy.b, 0.85)
	csb.set_corner_radius_all(36)
	csb.set_border_width_all(6)
	csb.border_color = UI_ACCENT
	for m in 4:
		csb.set_default_margin(m, 34)
	card.add_stylebox_override("panel", csb)
	rc.add_child(card)
	var rv := VBoxContainer.new()
	rv.add_constant_override("separation", 14)
	card.add_child(rv)
	res_title = _label(rv, "", 56, Color(1.0, 0.9, 0.3))
	res_stars = Stars.new()
	res_stars.rect_min_size = Vector2(420, 120)
	rv.add_child(res_stars)
	res_coins = _label(rv, "", 44, gold)
	var rb := _row(rv)
	menu_btn = _button(rb, "Continuar" if MODO_FICHA else "Menu", 36, Color(0.35, 0.55, 0.95), "_go_menu")
	menu_btn.rect_min_size = Vector2(260, 96)
	var again_btn := _button(rb, "De novo", 36, Color(1.0, 0.6, 0.15), "_again")
	again_btn.rect_min_size = Vector2(220, 96)
	next_btn = _button(rb, "Próxima", 36, Color(0.3, 0.8, 0.35), "_next")
	next_btn.rect_min_size = Vector2(220, 96)
	again_btn.visible = not MODO_FICHA
	next_btn.visible = not MODO_FICHA

	# ---------- abertura com a marca ----------
	splash = _full(ui, Control.new())
	var sbg: ColorRect = _full(splash, ColorRect.new())
	sbg.color = UI_DARK
	if tex_cover:
		var cov := TextureRect.new()
		cov.texture = tex_cover
		cov.expand = true
		cov.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_full(splash, cov)
		var veil: ColorRect = _full(splash, ColorRect.new())
		veil.color = Color(UI_DARK.r, UI_DARK.g, UI_DARK.b, 0.6)
	var sc: CenterContainer = _full(splash, CenterContainer.new())
	var sv := VBoxContainer.new()
	sv.add_constant_override("separation", 8)
	sc.add_child(sv)
	var big := Logo.new()
	big.tex = logo_tex
	big.rect_min_size = Vector2(450, 310) if logo_tex else Vector2(230, 230)
	big.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	sv.add_child(big)
	if logo_tex == null:
		_label(sv, MARCA, 64)
	_label(sv, "apresenta", 28, Color(0.75, 0.88, 1.0))
	if tex_title:
		var st := TextureRect.new()
		st.texture = tex_title
		st.expand = true
		st.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st.rect_min_size = Vector2(900, 150)
		sv.add_child(st)
	else:
		_label(sv, TITLE, 60, gold)
	splash.visible = false


func _show_splash() -> void:
	state = SPLASH
	menu.visible = false
	splash.visible = true
	splash.modulate.a = 1.0
	splash_tw = create_tween()
	splash_tw.tween_interval(2.6)
	splash_tw.tween_property(splash, "modulate:a", 0.0, 0.5)
	splash_tw.tween_callback(self, "_end_splash")


func _end_splash() -> void:
	if state != SPLASH:
		return
	if splash_tw and splash_tw.is_valid():
		splash_tw.kill()
	splash.visible = false
	state = MENU
	menu.visible = true
	_goto_step(1 if (not MODO_FICHA or credits > 0) else 0)


func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	title_node.rect_pivot_offset = title_node.rect_size * 0.5
	title_node.rect_scale = Vector2.ONE * (1.0 + 0.035 * sin(t_all * 3.0))
	title_node.rect_rotation = sin(t_all * 1.5) * 1.2
	coin_lbl.rect_size = coin_lbl.get_minimum_size()
	hud_p1.rect_position = Vector2(92, 14)
	hud_p1.rect_size = Vector2(coin_lbl.rect_size.x + 96.0, 68)
	cred_lbl.rect_size = cred_lbl.get_minimum_size()
	cred_lbl.rect_position = Vector2(vs.x - cred_lbl.rect_size.x - 24.0, 14.0)
	info_lbl.rect_size = info_lbl.get_minimum_size()
	info_lbl.rect_position = Vector2(vs.x - info_lbl.rect_size.x - 40.0, 22.0)
	hud_p2.rect_position = info_lbl.rect_position - Vector2(24, 8)
	hud_p2.rect_size = Vector2(info_lbl.rect_size.x + 48.0, 68)
	bar.rect_position = Vector2(vs.x * 0.34, 34.0)
	bar.rect_size = Vector2(vs.x * 0.32, 28.0)
	msg_lbl.rect_size = msg_lbl.get_minimum_size()
	msg_lbl.rect_position = Vector2((vs.x - msg_lbl.rect_size.x) * 0.5, vs.y * 0.2)


func _say(txt: String) -> void:
	msg_lbl.text = txt
	msg_lbl.modulate.a = 1.0
	if msg_tw and msg_tw.is_valid():
		msg_tw.kill()
	msg_tw = create_tween()
	msg_tw.tween_interval(0.8)
	msg_tw.tween_property(msg_lbl, "modulate:a", 0.0, 0.4)


func _refresh_menu() -> void:
	for i in THEMES.size():
		theme_stars[i].n = stars_by_theme[i]
		theme_stars[i].update()
	cred_lbl.text = "CRÉDITOS: %d" % credits
	cred_lbl.visible = MODO_FICHA
	var cur: int = model_i if MODELS.size() > 1 else color_i
	for i in pick_btns.size():
		pick_btns[i].modulate = Color.white if i == cur else Color(0.6, 0.6, 0.68)


# etapa do menu: 0 = pede credito, 1 = escolhe o veiculo, 2 = escolhe o cenario
func _goto_step(st: int) -> void:
	sel_step = st
	sel_t = TEMPO_ESCOLHA
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	for b in pick_btns:
		b.focus_mode = Control.FOCUS_ALL if st == 1 else Control.FOCUS_NONE
	for b in theme_btns:
		b.focus_mode = Control.FOCUS_ALL if st == 2 else Control.FOCUS_NONE
	_refresh_menu()
	if state != MENU or (splash != null and splash.visible):
		return
	if st == 1:
		pick_btns[model_i if MODELS.size() > 1 else color_i].grab_focus()
	elif st == 2:
		theme_btns[theme_focus].grab_focus()


func _menu_flow(dt: float) -> void:
	var txt := "INSIRA O CRÉDITO"
	if sel_step == 1:
		txt = "ESCOLHA O SEU CARRO" if MODELS.size() > 1 else "ESCOLHA A COR"
	elif sel_step == 2:
		txt = "ESCOLHA O CENÁRIO"
	hint_lbl.modulate.a = 1.0
	if sel_step == 0:
		hint_lbl.modulate.a = 0.35 + 0.65 * abs(sin(t_all * 3.0))
	elif MODO_FICHA:
		sel_t -= dt
		txt += "   %d" % int(ceil(max(0.0, sel_t)))
		if sel_t <= 0.0:      # o tempo acabou: confirma sozinho
			if sel_step == 1:
				_play_snd("good")
				_goto_step(2)
			else:
				_try_start(theme_focus)
			return
	hint_lbl.text = txt
	if sel_step > 0 and menu.get_focus_owner() == null:
		_goto_step(sel_step)


# o foco passou para outro veiculo/cor: ja mostra na tela
func _pick(i: int) -> void:
	if MODELS.size() > 1:
		if i == model_i:
			return
		model_i = i
	else:
		if i == color_i:
			return
		color_i = i
	sel_t = TEMPO_ESCOLHA
	_play_snd("click")
	_respawn_player()
	_refresh_menu()


func _pick_press(i: int) -> void:
	if sel_step == 0:
		_play_snd("no")
		return
	_pick(i)
	_play_snd("good")
	_goto_step(2)


func _theme_focus(i: int) -> void:
	if i != theme_focus:
		theme_focus = i
		sel_t = TEMPO_ESCOLHA
		_play_snd("click")


func _try_start(i: int) -> void:
	if MODO_FICHA:
		if credits <= 0:
			_play_snd("no")
			return
		credits -= 1
	theme_focus = i
	_save()
	_start(i)


func _add_credit() -> void:
	credits += 1
	_play_snd("good")
	_save()
	if state == MENU and sel_step == 0:
		_goto_step(1)
	_refresh_menu()


# ---------------------------------------------------------------- fluxo
func _set_quality(q: int) -> void:
	quality = int(clamp(q, 0, 2))
	var far: float = [140.0, 190.0, VER_LONGE][quality]
	env.fog_depth_begin = far * 0.3
	env.fog_depth_end = far
	cam.far = far + 10.0


func _hide_obj(o: Dictionary) -> void:
	o.show = false


func _wheel_geo(r: float, w: float, c: Color, pos := Vector3()) -> void:
	var dark := Color(0.09, 0.09, 0.11)
	var metal := Color(0.82, 0.83, 0.88)
	var ax := Vector3(0, 0, 90)
	# pneu com ombros arredondados e sulcos
	_cyl(r, r, w * 0.6, pos, dark, ax, 20)
	_cyl(r, r * 0.87, w * 0.2, pos + Vector3(w * 0.4, 0, 0), dark, ax, 20)
	_cyl(r * 0.87, r, w * 0.2, pos - Vector3(w * 0.4, 0, 0), dark, ax, 20)
	if _hq == 2:
		for k in 14:
			var a: float = k * TAU / 14.0
			_box(Vector3(w * 0.66, 0.04, r * 0.15), pos + Vector3(0, cos(a), sin(a)) * (r - 0.008), Color(0.16, 0.16, 0.19), Vector3(a / DEG, 0, 0))
	for sx in [-1.0, 1.0]:
		var o := Vector3(sx * w * 0.5, 0, 0)
		var out_r := 0.5 if sx > 0.0 else 0.72     # raio menor sempre do lado de fora
		var in_r := 0.72 if sx > 0.0 else 0.5
		_cyl(r * 0.8, r * 0.8, 0.03, pos + o, Color(0.2, 0.2, 0.24), ax, 20)                      # lateral do pneu
		_cyl(r * 0.74, r * 0.74, 0.05, pos + o, WHEEL_RING, ax, 20)                                # aro
		_cyl(r * in_r, r * out_r, 0.07, pos + o + Vector3(sx * 0.045, 0, 0), c, ax, 16)             # calota abaulada
		for k in 5:      # raios em relevo
			var a2: float = k * TAU / 5.0
			_box(Vector3(0.05, r * 0.46, r * 0.13), pos + o + Vector3(sx * 0.07, cos(a2) * r * 0.4, sin(a2) * r * 0.4), metal, Vector3(a2 / DEG, 0, 0))
			if _hq == 2:
				_ball(r * 0.05, pos + o + Vector3(sx * 0.09, cos(a2 + 0.63) * r * 0.3, sin(a2 + 0.63) * r * 0.3), dark, 6, 4)   # parafusos
		_cyl(r * 0.2, r * 0.2, 0.06, pos + o + Vector3(sx * 0.09, 0, 0), metal, ax, 10)
		_ball(r * 0.11, pos + o + Vector3(sx * 0.12, 0, 0), c, 8, 5)


# baked = true: rodas fundidas no mesmo mesh (rivais); false: so a carroceria
func _vehicle_mesh(c: Color, baked := true, mi := -1) -> Mesh:
	_bm = mi if mi >= 0 else model_i
	var key := "veh%d" % _bm + c.to_html() + str(baked)
	if not _meshes.has(key):
		_begin()
		_hq = 1 if baked else 2
		_build_vehicle(c)
		if baked:
			for wd in _wheel_defs():
				_wheel_geo(wd[1], wd[2], c, wd[0])
		_meshes[key] = _done()
	return _meshes[key]


func _veh_color() -> Color:
	var md: Dictionary = MODELS[model_i]
	return md.col if md.has("col") else COLORS[color_i]


func _respawn_player() -> void:
	if player:
		player.queue_free()
	player = Spatial.new()
	add_child(player)
	model = MeshInstance.new()
	model.mesh = _vehicle_mesh(_veh_color(), false)
	model.material_override = gmat
	player.add_child(model)
	wheels.clear()
	_bm = model_i
	for wd in _wheel_defs():
		var key: String = "wh%.2f/%.2f" % [wd[1], wd[2]] + _veh_color().to_html()
		if not _meshes.has(key):
			_begin()
			_hq = 2
			_wheel_geo(wd[1], wd[2], _veh_color())
			_meshes[key] = _done()
		var wn := MeshInstance.new()
		wn.mesh = _meshes[key]
		wn.material_override = gmat
		wn.translation = wd[0]
		model.add_child(wn)
		wheels.append([wn, wd[1]])
	blob = MeshInstance.new()
	var qm := QuadMesh.new()
	qm.size = BLOB_SIZE
	blob.mesh = qm
	blob.material_override = blob_mat
	blob.rotation_degrees.x = -90.0
	player.add_child(blob)
	trail = _particles(16, 0.45, 0.85, TRAIL_COLOR)
	trail.local_coords = false
	trail.direction = Vector3(0, 0.4, 1)
	trail.spread = 25.0
	trail.initial_velocity = 3.0
	trail.gravity = Vector3(0, 1.5, 0)
	trail.hue_variation = 0.05
	trail.hue_variation_random = 1.0
	trail.translation = TRAIL_POS
	player.add_child(trail)
	_vehicle_extras()


func _reset_run(i: int, start_d: float) -> void:
	theme_i = i
	_build_world(i)
	_respawn_player()
	pd = start_d
	lat = 0.0
	py = 0.0
	speed = 0.0
	run_coins = 0
	shake = 0.0
	squash = 0.0
	steer = 0.0
	touching = false
	confetti.emitting = false
	_start_vars()
	cam.translation = _pos(pd - CAM_BACK, 0.0, py + CAM_UP)


func _go_menu() -> void:
	state = MENU
	_reset_run(theme_i, 40.0)
	menu.visible = true
	hud.visible = false
	result.visible = false
	_refresh_menu()
	_goto_step(1 if (not MODO_FICHA or credits > 0) else 0)


func _start(i: int) -> void:
	_play_snd("click")
	_reset_run(i, 0.0)
	state = PLAY
	menu.visible = false
	result.visible = false
	hud.visible = true
	var fo := menu.get_focus_owner()
	if fo:
		fo.release_focus()
	count_t = 3.0
	count_n = 4
	fps_t = 0.0
	fps_n = 0


func _again() -> void:
	_start(theme_i)


func _next() -> void:
	_start((theme_i + 1) % THEMES.size())


func _finish() -> void:
	state = WIN
	win_t = 0.0
	var st := _finish_stars()
	stars_by_theme[theme_i] = int(max(stars_by_theme[theme_i], st))
	bank += run_coins
	_save()
	_play_snd("win")
	confetti.emitting = true
	res_title.text = _finish_text()
	res_stars.n = st
	res_stars.update()
	res_coins.text = "+%d moedas!" % run_coins


# -------------------------------------------------------------- controle
func _input(e: InputEvent) -> void:
	# credito: tecla ou botao ligado ao moedeiro / noteiro
	if MODO_FICHA and e.is_pressed() and not e.is_echo():
		if (e is InputEventKey and e.scancode in TECLAS_FICHA) or (e is InputEventJoypadButton and e.button_index in JOY_FICHA):
			_add_credit()
			get_tree().set_input_as_handled()


func _unhandled_input(e: InputEvent) -> void:
	if state == SPLASH:
		if e.is_pressed():
			_end_splash()
		return
	if e is InputEventMouseButton and e.button_index == BUTTON_LEFT:
		touching = e.pressed
		_steer_from(e.position.x)
	elif e is InputEventMouseMotion and touching:
		_steer_from(e.position.x)
	elif e.is_action_pressed("ui_cancel"):
		_back()


func _steer_from(x: float) -> void:
	var w := get_viewport().get_visible_rect().size.x
	touch_steer = clamp((x - w * 0.5) / (w * 0.22), -1.0, 1.0)


func _read_steer() -> float:
	# controle remoto / teclado / D-pad
	var k := Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
	if Input.is_key_pressed(KEY_A):
		k -= 1.0
	if Input.is_key_pressed(KEY_D):
		k += 1.0
	# volante USB ou analogico do joystick
	for j in Input.get_connected_joypads():
		var ax: float = Input.get_joy_axis(j, JOY_AXIS_0)
		if abs(ax) > 0.12 and abs(ax) > abs(k):
			k = ax
	if k == 0.0 and touching:
		k = touch_steer
	return clamp(k, -1.0, 1.0)


func _process(dt: float) -> void:
	dt = min(dt, 0.05)
	t_all += dt
	steer = lerp(steer, _read_steer(), min(1.0, dt * 9.0))
	_layout()

	match state:
		MENU, SPLASH:
			steer = 0.0
			player.translation = _pos(pd, 0.0, py)
			player.rotation.y = _yaw(pd)
			blob.translation.y = 0.06 - py
			var a := t_all * 0.4
			cam.translation = player.translation + Vector3(sin(a) * 8.0, 2.6, cos(a) * 8.0)
			cam.look_at(player.translation + Vector3(0, 0.1, 0), Vector3.UP)
			_menu_tick(dt)
			if state == MENU:
				_menu_flow(dt)
		PLAY:
			if count_t > 0.0:      # contagem 3, 2, 1...
				count_t -= dt
				var n := int(ceil(count_t))
				if n != count_n:
					count_n = n
					_say(str(n) if n > 0 else "VAI!")
					_play_snd("click" if n > 0 else "turbo")
				_menu_tick(dt)
			else:
				trail.emitting = true
				_play(dt)
				_collide()
				# qualidade adaptativa: se o FPS cair, enxerga menos longe
				fps_t += dt
				fps_n += 1
				if fps_t > 4.0:
					if fps_n / fps_t < 24.0 and quality > 0:
						_set_quality(quality - 1)
					fps_t = 0.0
					fps_n = 0
			_place(dt)
			coin_lbl.text = str(run_coins)
			info_lbl.text = _hud_text()
			bar.value = pd / LEVEL_LEN
			if pd >= LEVEL_LEN:
				_finish()
		WIN:
			win_t += dt
			speed = move_toward(speed, 7.0, dt * 9.0)
			pd += speed * dt
			_win_tick(dt)
			_place(dt)
			if win_t > 1.8 and not result.visible:
				result.visible = true
				hud.visible = false
				(menu_btn if MODO_FICHA else next_btn).grab_focus()
			if MODO_FICHA and win_t > 10.0:      # volta sozinho para o menu
				_go_menu()

	# so mostra (e gira) o que esta perto: menos draw calls
	var show_far: float = [95.0, 115.0, 135.0][quality]
	for o in objs:
		var dd: float = o.d - pd
		var vis: bool = o.show and dd > -12.0 and dd < show_far
		var n: MeshInstance = o.n
		if n.visible != vis:
			n.visible = vis
		if vis and o.t == "coin":
			n.rotation.y += dt * 4.0


func _place(dt: float) -> void:
	player.translation = _pos(pd, lat, py)
	player.rotation.y = _yaw(pd)
	blob.translation.y = 0.06 - py
	shake = move_toward(shake, 0.0, dt * 2.5)
	# vida no veiculo: rodas girando, quique na pista, amassa-e-estica
	for w in wheels:
		w[0].rotation.x -= speed * dt / w[1]
	squash = move_toward(squash, 0.0, dt * 4.0)
	model.scale = Vector3(1.0 + squash * 0.16, 1.0 - squash * 0.24, 1.0 + squash * 0.16)
	if ROAD:
		model.translation.y = abs(sin(t_all * 16.0)) * 0.035 * clamp(speed / BASE_SPEED, 0.0, 1.0) if py <= 0.0 else 0.0
	var want := _pos(pd - CAM_BACK, lat * 0.7, py + CAM_UP)
	cam.translation = cam.translation.linear_interpolate(want, min(1.0, dt * 8.0))
	cam.translation += Vector3(randf() - 0.5, randf() - 0.5, 0.0) * shake
	cam.look_at(_pos(pd + 14.0, lat * 0.8, py + 0.4), Vector3.UP)
	cam.rotate_object_local(Vector3(0, 0, 1), -steer * 0.05)   # a camera inclina junto na curva
	cam.fov = lerp(cam.fov, clamp(62.0 + (speed - BASE_SPEED) * 0.9, 55.0, 80.0), min(1.0, dt * 3.0))


func _collide() -> void:
	for o in objs:
		if not o.on:
			continue
		var dd: float = o.d - pd
		if dd > 6.0 or dd < -6.0:
			continue
		var r: float = o.r
		if abs(dd) < r + 1.2 and abs(o.lat - lat) < r + 0.9 and abs(o.y - py) < r + 1.3:
			if o.t == "coin":
				o.on = false
				var n: MeshInstance = o.n
				var tw := n.create_tween()
				tw.tween_property(n, "translation:y", n.translation.y + 2.2, 0.22)
				tw.parallel().tween_property(n, "scale", Vector3(0.2, 0.2, 0.2), 0.22)
				tw.tween_callback(self, "_hide_obj", [o])
				sparkle.translation = n.translation
				sparkle.restart()
				run_coins += 1
				_play_snd("coin", 1.0 + (run_coins % 8) * 0.05)
			else:
				_hit(o)
