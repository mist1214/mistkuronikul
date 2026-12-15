extends Node3D
# ミストクロニクル続編オープンワールド試作：地形・空・木・プレイヤー移動・カメラ
var player: CharacterBody3D
var cam: Camera3D
var yaw := 0.0
var pitch := -0.35
var touch_move := Vector2.ZERO
var touch_jump := false
var touch_dash := false
var joy_base: Control
var joy_knob: Control
var joy_id := -1
var cam_id := -1
# 戦闘・成長の基本
var hp := 100.0
var max_hp := 100.0
var level := 1
var exp := 0
var exp_next := 30
var gems := 0
var hurt_cd := 0.0
var attack_cd := 0.0
var hud: Label
var enemies: Array = []
var pickups: Array = []
# オープンワールド共通システム
var stamina := 100.0
var gliding := false
var day_t := 0.35
var sun: DirectionalLight3D
var psm: ProceduralSkyMaterial
var quest_state := 0  # 0:村人と話す 1:スライム5体 2:報告 3:完了
var quest_kills := 0
var quest_label: Label
var msg_label: Label
var npc_pos := Vector3(4, 0, -2)
var statue_pos := Vector3(-14, 0, -14)
var warp_pos := Vector3(120, 0, -120)
var warp_unlocked := false
var stars: Array = []
var star_count := 0
var minimap: Control
var mm_dots: Array = []
var pond_pos := Vector3(-70, 0, 60)
var cliff_pos := Vector3(60, 0, 40)
var chests: Array = []
var apples := 0
var meals := 0
var apple_nodes: Array = []
var camp_pos := Vector3(8, 0, 10)
# パーティ（3人切替・元素）
var party := [
	{"name": "ちびみすと", "element": "炎", "color": Color(0.95,0.95,0.97), "scarf": Color(0.85,0.1,0.15), "atk": 15.0},
	{"name": "青年みすと", "element": "水", "color": Color(0.75,0.85,1.0), "scarf": Color(0.15,0.4,0.9), "atk": 12.0},
	{"name": "あきちゃん", "element": "雷", "color": Color(1.0,0.85,0.92), "scarf": Color(0.95,0.45,0.75), "atk": 18.0},
	{"name": "かげじい", "element": "闇", "color": Color(0.2,0.2,0.3), "scarf": Color(0.4,0.2,0.6), "atk": 22.0},
	{"name": "ゼフォン", "element": "風", "color": Color(0.3,0.5,0.4), "scarf": Color(0.6,0.45,0.25), "atk": 16.0},
	{"name": "エルル", "element": "氷", "color": Color(0.85,0.92,1.0), "scarf": Color(0.5,0.8,1.0), "atk": 14.0},
	{"name": "きりか", "element": "光", "color": Color(1,1,1), "scarf": Color(0.95,0.5,0.6), "atk": 13.0}]
var active_party := [0, 1, 2]  # 編成スロット3人（partyの添字）
var slot_idx := 0
var party_idx := 0
var player_body: MeshInstance3D
var player_scarf: MeshInstance3D
var portal_pos := Vector3(-30, 0, -40)
var dungeon_origin := Vector3(0, -60, 0)
var in_dungeon := false
var boss_spawned := false
# 週討伐ボス：かげじい（闇落ち）
var boss_pos := Vector3(150, 0, 150)
var boss: CharacterBody3D
var boss_hp := 0.0
var boss_max_hp := 1200.0
var boss_active := false
var boss_atk_cd := 0.0
var boss_status := ""
var weekly_cleared_week := ""
var boss_label: Label
var visual: Node3D
var menu_panel: Panel
var menu_open := false
var selected_slot := 0

func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; return m

func box(parent: Node, pos: Vector3, size: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = size
	mi.mesh = b; mi.material_override = mat(c); mi.position = pos; parent.add_child(mi); return mi

func _ready() -> void:
	ThemeDB.fallback_font = load("res://font_jp.ttf")
	# 最大化・全画面対応（1280x720基準のまま画面いっぱいに拡大）
	get_window().content_scale_size = Vector2i(1280, 720)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	# 空と光
	var we := WorldEnvironment.new(); var env := Environment.new()
	var sky := Sky.new(); psm = ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.25,0.55,0.95); psm.sky_horizon_color = Color(0.75,0.88,1.0)
	psm.ground_bottom_color = Color(0.2,0.35,0.2); psm.ground_horizon_color = Color(0.75,0.88,1.0)
	sky.sky_material = psm; env.sky = sky; env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50,-30,0)
	sun.shadow_enabled = true; add_child(sun)
	# 地面（草原）
	var ground := StaticBody3D.new(); add_child(ground)
	box(ground, Vector3(0,-0.5,0), Vector3(400,1,400), Color(0.35,0.65,0.3))
	var gcol := CollisionShape3D.new(); var gs := BoxShape3D.new(); gs.size = Vector3(400,1,400)
	gcol.shape = gs; gcol.position = Vector3(0,-0.5,0); ground.add_child(gcol)
	# 丘と岩と木をランダム配置（シード固定）
	var rng := RandomNumberGenerator.new(); rng.seed = 1214
	for i in 12:
		var p := Vector3(rng.randf_range(-170,170), 0, rng.randf_range(-170,170))
		if p.length() < 25: continue
		var hill := MeshInstance3D.new(); var sm := SphereMesh.new()
		sm.radius = rng.randf_range(12,30); sm.height = sm.radius * 0.7
		hill.mesh = sm; hill.material_override = mat(Color(0.3,0.6,0.28))
		hill.position = Vector3(p.x, -sm.height*0.35, p.z); add_child(hill)
	for i in 160:
		var p := Vector3(rng.randf_range(-190,190), 0, rng.randf_range(-190,190))
		if p.length() < 8: continue
		var tree := Node3D.new(); tree.position = p; add_child(tree)
		var trunk := MeshInstance3D.new(); var cm := CylinderMesh.new()
		cm.top_radius = 0.25; cm.bottom_radius = 0.4; cm.height = 2.2
		trunk.mesh = cm; trunk.material_override = mat(Color(0.45,0.3,0.18)); trunk.position.y = 1.1; tree.add_child(trunk)
		var leaf := MeshInstance3D.new(); var lm := SphereMesh.new()
		lm.radius = rng.randf_range(1.4,2.4); lm.height = lm.radius * 2.0
		leaf.mesh = lm; leaf.material_override = mat(Color(0.15,0.5,0.2)); leaf.position.y = 3.4; tree.add_child(leaf)
	# 村の家（仮）
	for i in 6:
		var a := TAU * i / 6.0; var p := Vector3(cos(a)*18, 0, sin(a)*18)
		var house := Node3D.new(); house.position = p; house.rotation.y = -a; add_child(house)
		box(house, Vector3(0,1.5,0), Vector3(5,3,4), Color(0.95,0.9,0.8))
		var roof := box(house, Vector3(0,3.6,0), Vector3(5.6,0.4,4.6), Color(0.75,0.25,0.2))
		roof.rotation.z = 0.0
		box(house, Vector3(0,1.0,2.05), Vector3(1.1,2.0,0.1), Color(0.4,0.25,0.15))
	# 池（水泳エリア）
	var pond := MeshInstance3D.new(); var pdm := CylinderMesh.new()
	pdm.top_radius = 18; pdm.bottom_radius = 18; pdm.height = 0.4
	pond.mesh = pdm; pond.material_override = mat(Color(0.2,0.55,0.95,0.8))
	pond.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pond.position = Vector3(pond_pos.x, 0.25, pond_pos.z); add_child(pond)
	var pl := Label3D.new(); var pl := Label3D.new(); pl.text = "池"; pl.font_size = 96; pl.position = pond_pos + Vector3(0,4,0)
	pl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(pl)
	# 崖（クライミング用）
	var cliff := StaticBody3D.new(); cliff.position = cliff_pos; add_child(cliff)
	box(cliff, Vector3(0,7,0), Vector3(16,14,4), Color(0.55,0.5,0.48))
	var ccol := CollisionShape3D.new(); var csh := BoxShape3D.new(); csh.size = Vector3(16,14,4)
	ccol.shape = csh; ccol.position.y = 7; cliff.add_child(ccol)
	var cl := Label3D.new(); var cl := Label3D.new(); cl.text = "崖（壁に向かって前進で登れる）"; cl.font_size = 72
	cl.position = cliff_pos + Vector3(0,16,0); cl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(cl)
	# 宝箱8個
	var rng3 := RandomNumberGenerator.new(); rng3.seed = 4242
	for i in 8:
		var cp := Vector3(rng3.randf_range(-160,160), 0, rng3.randf_range(-160,160))
		if cp.length() < 20: cp += Vector3(40,0,40)
		var chest := Node3D.new(); chest.position = cp; add_child(chest)
		box(chest, Vector3(0,0.5,0), Vector3(1.4,1.0,1.0), Color(0.55,0.35,0.15))
		box(chest, Vector3(0,1.1,0), Vector3(1.5,0.35,1.1), Color(0.85,0.65,0.2))
		chests.append({"node": chest, "opened": false})
	# りんご（食材）15個
	for i in 15:
		var ap := MeshInstance3D.new(); var asm := SphereMesh.new(); asm.radius = 0.35; asm.height = 0.7
		ap.mesh = asm; ap.material_override = mat(Color(0.9,0.15,0.2))
		ap.position = Vector3(rng3.randf_range(-120,120), 0.7, rng3.randf_range(-120,120))
		add_child(ap); apple_nodes.append(ap)
	# 焚き火（料理ポイント）
	var camp := Node3D.new(); camp.position = camp_pos; add_child(camp)
	var fire := MeshInstance3D.new(); var fm := SphereMesh.new(); fm.radius = 0.7; fm.height = 1.4
	fire.mesh = fm; fire.material_override = mat(Color(1.0,0.55,0.15)); fire.position.y = 0.7; camp.add_child(fire)
	var fl := OmniLight3D.new(); fl.light_color = Color(1,0.6,0.3); fl.omni_range = 12; fl.position.y = 1.5; camp.add_child(fl)
	var clab := Label3D.new(); var clab := Label3D.new(); clab.text = "焚き火（料理）"; clab.font_size = 80; clab.position.y = 3.2
	clab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; camp.add_child(clab)
	# 秘境ポータル
	var portal := MeshInstance3D.new(); var pm2 := TorusMesh.new()
	pm2.inner_radius = 1.6; pm2.outer_radius = 2.2; portal.mesh = pm2
	portal.material_override = mat(Color(0.65,0.3,1.0)); portal.position = portal_pos + Vector3(0,2.4,0)
	add_child(portal)
	var pol := Label3D.new(); var pol := Label3D.new(); pol.text = "秘境（調べるで入る）"; pol.font_size = 80
	pol.position = portal_pos + Vector3(0,5.4,0); pol.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(pol)
	# 秘境内部（地下の部屋）
	var dg := StaticBody3D.new(); dg.position = dungeon_origin; add_child(dg)
	box(dg, Vector3(0,-0.5,0), Vector3(60,1,60), Color(0.25,0.22,0.35))
	box(dg, Vector3(0,5,-30), Vector3(60,12,2), Color(0.3,0.26,0.42))
	box(dg, Vector3(0,5,30), Vector3(60,12,2), Color(0.3,0.26,0.42))
	box(dg, Vector3(-30,5,0), Vector3(2,12,60), Color(0.3,0.26,0.42))
	box(dg, Vector3(30,5,0), Vector3(2,12,60), Color(0.3,0.26,0.42))
	var dcol := CollisionShape3D.new(); var dsh := BoxShape3D.new(); dsh.size = Vector3(60,1,60)
	dcol.shape = dsh; dcol.position.y = -0.5; dg.add_child(dcol)
	for wx in [-20.0, 0.0, 20.0]:
		var dl := OmniLight3D.new(); dl.light_color = Color(0.7,0.5,1.0); dl.omni_range = 26
		dl.position = dungeon_origin + Vector3(wx, 6, 0); add_child(dl)
	var exit_p := MeshInstance3D.new(); var epm := TorusMesh.new()
	epm.inner_radius = 1.6; epm.outer_radius = 2.2; exit_p.mesh = epm
	exit_p.material_override = mat(Color(0.3,0.9,1.0))
	exit_p.position = dungeon_origin + Vector3(0,2.4,24); add_child(exit_p)
	var exl := Label3D.new(); var exl := Label3D.new(); exl.text = "出口（調べるで戻る）"; exl.font_size = 80
	exl.position = dungeon_origin + Vector3(0,5.4,24); exl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(exl)
	# 週討伐アリーナ（かげじい・闇落ち）
	var arena := MeshInstance3D.new(); var adm := CylinderMesh.new()
	adm.top_radius = 26; adm.bottom_radius = 26; adm.height = 0.5
	arena.mesh = adm; arena.material_override = mat(Color(0.16,0.12,0.24))
	arena.position = Vector3(boss_pos.x, 0.25, boss_pos.z); add_child(arena)
	for i in 8:
		var a := TAU * i / 8.0
		var pillar := Node3D.new(); pillar.position = boss_pos + Vector3(cos(a)*24, 0, sin(a)*24); add_child(pillar)
		box(pillar, Vector3(0,4,0), Vector3(1.6,8,1.6), Color(0.3,0.25,0.45))
		var orb := MeshInstance3D.new(); var osm := SphereMesh.new(); osm.radius = 0.8; osm.height = 1.6
		orb.mesh = osm; orb.material_override = mat(Color(0.75,0.3,1.0)); orb.position.y = 8.8; pillar.add_child(orb)
	var bl := Label3D.new(); var bl := Label3D.new(); bl.text = "週討伐：かげじい（闇落ち）\n調べるで挑戦"; bl.font_size = 88
	bl.modulate = Color(1,0.6,0.9); bl.position = boss_pos + Vector3(0,7,-20)
	bl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(bl)
	# 村人NPC（クエスト受注）
	var npc := Node3D.new(); npc.position = npc_pos; add_child(npc)
	var nb := MeshInstance3D.new(); var ncap := CapsuleMesh.new(); ncap.radius = 0.45; ncap.height = 1.6
	nb.mesh = ncap; nb.material_override = mat(Color(0.3,0.5,0.9)); nb.position.y = 0.9; npc.add_child(nb)
	var mark := Label3D.new(); var mark := Label3D.new(); mark.text = "！"; mark.font_size = 160; mark.modulate = Color(1,0.85,0.2)
	mark.position.y = 2.6; mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED; npc.add_child(mark)
	# 神像（回復ポイント）
	var statue := Node3D.new(); statue.position = statue_pos; add_child(statue)
	box(statue, Vector3(0,0.5,0), Vector3(2.4,1,2.4), Color(0.75,0.78,0.85))
	var sb2 := MeshInstance3D.new(); var scap := CapsuleMesh.new(); scap.radius = 0.7; scap.height = 3.4
	sb2.mesh = scap; sb2.material_override = mat(Color(0.85,0.88,0.95)); sb2.position.y = 2.7; statue.add_child(sb2)
	var sl := Label3D.new(); var sl := Label3D.new(); sl.text = "神像"; sl.font_size = 96; sl.position.y = 5.2
	sl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; statue.add_child(sl)
	# ワープポイント（遠方・解放制）
	var warp := Node3D.new(); warp.position = warp_pos; add_child(warp)
	var wc := MeshInstance3D.new(); var wcm := CylinderMesh.new()
	wcm.top_radius = 0.4; wcm.bottom_radius = 0.9; wcm.height = 4.0
	wc.mesh = wcm; wc.material_override = mat(Color(0.9,0.25,0.25)); wc.position.y = 2.0; warp.add_child(wc)
	var wl := Label3D.new(); var wl := Label3D.new(); wl.text = "ワープポイント"; wl.font_size = 96; wl.position.y = 5.0
	wl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; warp.add_child(wl)
	# 収集アイテム「星のかけら」20個
	var rng2 := RandomNumberGenerator.new(); rng2.seed = 777
	for i in 20:
		var st := MeshInstance3D.new(); var stm := PrismMesh.new(); stm.size = Vector3(0.7,1.1,0.7)
		st.mesh = stm; st.material_override = mat(Color(1.0,0.85,0.25))
		st.position = Vector3(rng2.randf_range(-180,180), 1.2, rng2.randf_range(-180,180))
		add_child(st); stars.append(st)
	# プレイヤー（ちびみすと仮モデル：赤マフラー付きカプセル）
	player = CharacterBody3D.new(); player.position = Vector3(0,1.2,6); add_child(player)
	visual = Node3D.new(); player.add_child(visual)
	_build_visual(0)
	var pcol := CollisionShape3D.new(); var pcs := CapsuleShape3D.new(); pcs.radius = 0.45; pcs.height = 1.5
	pcol.shape = pcs; player.add_child(pcol)
	cam = Camera3D.new(); add_child(cam)
	var ui := CanvasLayer.new(); add_child(ui)
	var label := Label.new(); label.text = "ミストクロニクル オープンワールド試作\nWASD:移動 Shift:ダッシュ Space:ジャンプ マウス:カメラ（クリックで捕捉、Escで解除）"
	label.add_theme_font_size_override("font_size", 20); label.position = Vector2(16,12); ui.add_child(label)
	label.text = "ミストクロニクル オープンワールド試作\nWASD/左スティック/画面左スティック:移動 Shift/RT:ダッシュ Space/Aボタン:ジャンプ マウス/右スティック/画面右ドラッグ:カメラ"
	# スマホ用仮想スティック（左下）とボタン（右下）
	joy_base = _touch_circle(ui, Vector2(70, 470), 180, Color(1,1,1,0.18))
	joy_knob = _touch_circle(ui, Vector2(125, 525), 70, Color(1,1,1,0.45))
	_touch_button(ui, "ジャンプ", Vector2(756, 652), func(down): touch_jump = down)
	_touch_button(ui, "ダッシュ", Vector2(640, 652), func(down): touch_dash = down)
	_touch_button(ui, "攻撃", Vector2(756, 590), func(down): if down: attack())
	_touch_button(ui, "調べる", Vector2(640, 590), func(down): if down: interact())
	_touch_button(ui, "回復", Vector2(524, 652), func(down): if down: use_meal())
	_touch_button(ui, "交代", Vector2(524, 590), func(down): if down: switch_slot(1))
	_touch_button(ui, "メニュー", Vector2(16, 640), func(down): if down: toggle_menu())
	menu_panel = Panel.new(); menu_panel.position = Vector2(240, 60); menu_panel.size = Vector2(800, 600)
	menu_panel.visible = false; ui.add_child(menu_panel)
	var msb := StyleBoxFlat.new(); msb.bg_color = Color(0.08,0.1,0.22,0.97)
	msb.corner_radius_top_left = 16; msb.corner_radius_top_right = 16
	msb.corner_radius_bottom_left = 16; msb.corner_radius_bottom_right = 16
	menu_panel.add_theme_stylebox_override("panel", msb)
	quest_label = Label.new(); quest_label.position = Vector2(16, 110)
	quest_label.add_theme_font_size_override("font_size", 24); ui.add_child(quest_label)
	boss_label = Label.new(); boss_label.position = Vector2(340, 16)
	boss_label.add_theme_font_size_override("font_size", 30); ui.add_child(boss_label)
	msg_label = Label.new(); msg_label.position = Vector2(340, 600)
	msg_label.add_theme_font_size_override("font_size", 28); ui.add_child(msg_label)
	minimap = _touch_circle(ui, Vector2(1060, 16), 200, Color(0.05,0.1,0.15,0.65))
	hud = Label.new(); hud.position = Vector2(16, 70)
	hud.add_theme_font_size_override("font_size", 26); ui.add_child(hud)
	_spawn_enemies(12)
	_update_hud()
	_update_quest()
	load_game()

func _spawn_enemies(n: int) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = int(Time.get_ticks_msec() % 100000)
	for i in n:
		var e := CharacterBody3D.new()
		var a := rng.randf() * TAU; var d := rng.randf_range(25, 90)
		e.position = player.position + Vector3(cos(a)*d, 1.0, sin(a)*d)
		add_child(e)
		var body := MeshInstance3D.new(); var sm := SphereMesh.new()
		sm.radius = 0.8; sm.height = 1.3; body.mesh = sm
		body.material_override = mat(Color(0.3,0.85,0.45)); e.add_child(body)
		for sx in [-0.3, 0.3]:
			var eye := MeshInstance3D.new(); var em := SphereMesh.new()
			em.radius = 0.11; em.height = 0.22; eye.mesh = em
			eye.material_override = mat(Color(0.05,0.05,0.1))
			eye.position = Vector3(sx, 0.15, 0.72); e.add_child(eye)
		var col := CollisionShape3D.new(); var cs := SphereShape3D.new(); cs.radius = 0.8
		col.shape = cs; e.add_child(col)
		enemies.append({"node": e, "hp": 30.0, "home": e.position, "t": rng.randf()*10.0, "status": ""})

func attack() -> void:
	if attack_cd > 0: return
	attack_cd = 0.45
	# 斬撃エフェクト（白い弧の代わりに薄い箱を一瞬表示）
	var fx := box(self, player.position + Vector3(sin(player.rotation.y),0.8,cos(player.rotation.y))*1.6,
		Vector3(2.6,0.12,1.2), Color(1,1,1,0.85))
	fx.rotation.y = player.rotation.y
	fx.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	get_tree().create_timer(0.15).timeout.connect(fx.queue_free)
	for e in enemies.duplicate():
		var n: Node3D = e["node"]
		if n.position.distance_to(player.position) < 3.2:
			var elem: String = party[party_idx]["element"]
			var dmg: float = party[party_idx]["atk"]
			var st: String = e.get("status", "")
			if st != "" and st != elem:
				dmg *= 2.0
				show_msg("元素反応！%s＋%sで大ダメージ！" % [st, elem])
				e["status"] = ""
			else:
				e["status"] = elem
			e["hp"] -= dmg
			n.position += (n.position - player.position).normalized() * 1.2
			if e["hp"] <= 0:
				_drop_gem(n.position); n.queue_free(); enemies.erase(e)
				exp += 10
				save_game()
				if quest_state == 1:
					quest_kills += 1
					if quest_kills >= 5: quest_state = 2; show_msg("スライム討伐完了！村人に報告しよう")
					_update_quest()
				if exp >= exp_next:
					level += 1; exp -= exp_next; exp_next = int(exp_next * 1.5)
					max_hp += 20; hp = max_hp
				_update_hud()
	if boss_active and boss and boss.position.distance_to(player.position) < 6.5:
		var elem2: String = party[party_idx]["element"]
		var dmg2: float = party[party_idx]["atk"] * 2.0
		if boss_status != "" and boss_status != elem2:
			dmg2 *= 2.0; show_msg("元素反応！%s＋%sで大ダメージ！" % [boss_status, elem2]); boss_status = ""
		else: boss_status = elem2
		boss_hp -= dmg2; _update_boss_label()
		if boss_hp <= 0:
			boss_active = false; boss.queue_free(); boss = null; _update_boss_label()
			if weekly_cleared_week != week_key():
				weekly_cleared_week = week_key(); gems += 500; exp += 200
				show_msg("週討伐クリア！ジェム+500 経験値+200")
			else:
				gems += 50; show_msg("討伐成功！（今週の報酬は受取済み）ジェム+50")
			_update_hud(); save_game()
	if enemies.size() < 6: _spawn_enemies(6)

func _drop_gem(pos: Vector3) -> void:
	var g := MeshInstance3D.new(); var pm := PrismMesh.new(); pm.size = Vector3(0.5,0.8,0.5)
	g.mesh = pm; g.material_override = mat(Color(0.3,0.9,1.0))
	g.position = Vector3(pos.x, 0.8, pos.z); add_child(g); pickups.append(g)

func _update_hud() -> void:
	if hud: hud.text = "%s(%s) Lv.%d  HP %d/%d  EXP %d/%d  ジェム %d  スタミナ %d  りんご %d  回復 %d" % [party[party_idx]["name"], party[party_idx]["element"], level, int(hp), int(max_hp), exp, exp_next, gems, int(stamina), apples, meals]

func save_game() -> void:
	var data := {"hp": hp, "max_hp": max_hp, "level": level, "exp": exp, "exp_next": exp_next,
		"gems": gems, "apples": apples, "meals": meals, "quest_state": quest_state,
		"quest_kills": quest_kills, "star_count": star_count, "warp_unlocked": warp_unlocked,
		"party_idx": party_idx, "weekly_cleared_week": weekly_cleared_week, "active_party": active_party, "pos": [player.position.x, player.position.y, player.position.z]}
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(data))

func load_game() -> void:
	if not FileAccess.file_exists("user://save.json"): return
	var f := FileAccess.open("user://save.json", FileAccess.READ)
	if not f: return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY: return
	hp = data.get("hp", hp); max_hp = data.get("max_hp", max_hp); level = data.get("level", level)
	exp = data.get("exp", exp); exp_next = data.get("exp_next", exp_next); gems = data.get("gems", gems)
	apples = data.get("apples", apples); meals = data.get("meals", meals)
	quest_state = data.get("quest_state", quest_state); quest_kills = data.get("quest_kills", quest_kills)
	star_count = data.get("star_count", star_count); warp_unlocked = data.get("warp_unlocked", warp_unlocked)
	party_idx = data.get("party_idx", party_idx)
	weekly_cleared_week = data.get("weekly_cleared_week", weekly_cleared_week)
	var ap: Array = data.get("active_party", [0,1,2])
	if ap.size() == 3: active_party = [int(ap[0]), int(ap[1]), int(ap[2])]
	var pos: Array = data.get("pos", [0,1.2,6])
	if pos.size() == 3: player.position = Vector3(pos[0], max(pos[1], 1.2), pos[2])
	switch_party(party_idx); _update_hud(); _update_quest()
	show_msg("セーブデータを読み込んだ")

func _part(parent: Node, mesh: Mesh, c: Color, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat(c)
	mi.position = pos; mi.rotation = rot; mi.scale = scl; parent.add_child(mi); return mi

func _sphere(r: float) -> SphereMesh:
	var m := SphereMesh.new(); m.radius = r; m.height = r * 2; return m

func _cone(r: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new(); m.top_radius = 0.01; m.bottom_radius = r; m.height = h; return m

func _build_visual(idx: int) -> void:
	for ch in visual.get_children(): ch.queue_free()
	var skin := Color(1.0, 0.88, 0.76)
	if idx >= 3:
		_build_visual_extra(idx, skin)
		return
	if idx == 2:
		# あきちゃん：ローズブラウン波髪・ハムスター耳・紺白フリル＋青リボン
		_part(visual, _sphere(0.44), skin, Vector3(0, 0.6, 0))
		var hair_a := Color(0.62, 0.42, 0.36)
		_part(visual, _sphere(0.5), hair_a, Vector3(0, 0.74, -0.1), Vector3.ZERO, Vector3(1, 0.9, 1))
		for sx in [-1, 1]:
			# サイドの波髪
			_part(visual, _sphere(0.24), hair_a, Vector3(sx*0.46, 0.35, -0.05), Vector3.ZERO, Vector3(0.7, 1.5, 0.8))
			_part(visual, _sphere(0.2), hair_a, Vector3(sx*0.48, -0.05, -0.05), Vector3.ZERO, Vector3(0.7, 1.2, 0.8))
			# ハムスター耳
			_part(visual, _sphere(0.19), Color(0.66,0.46,0.38), Vector3(sx*0.32, 1.14, 0))
			_part(visual, _sphere(0.11), Color(1.0,0.62,0.72), Vector3(sx*0.32, 1.14, 0.12))
			# 青グラデ目＋ハイライト、頬
			_part(visual, _sphere(0.09), Color(0.16,0.42,0.95), Vector3(sx*0.17, 0.6, 0.4), Vector3.ZERO, Vector3(0.85,1.25,0.5))
			_part(visual, _sphere(0.032), Color(1,1,1), Vector3(sx*0.17-0.03, 0.66, 0.45))
			_part(visual, _sphere(0.09), Color(1.0,0.68,0.62), Vector3(sx*0.3, 0.44, 0.36), Vector3.ZERO, Vector3(1,0.55,0.4))
		_part(visual, _sphere(0.055), Color(0.75,0.3,0.35), Vector3(0, 0.42, 0.43), Vector3.ZERO, Vector3(1.3,0.7,0.5))
		# 紺ワンピース＋白エプロン＋青リボン
		var dress := CylinderMesh.new(); dress.top_radius = 0.3; dress.bottom_radius = 0.64; dress.height = 1.0
		_part(visual, dress, Color(0.14,0.2,0.45), Vector3(0, -0.18, 0))
		var apron := CylinderMesh.new(); apron.top_radius = 0.26; apron.bottom_radius = 0.5; apron.height = 0.8
		_part(visual, apron, Color(0.98,0.98,1.0), Vector3(0, -0.2, 0.24), Vector3.ZERO, Vector3(0.8,1,0.55))
		for sx in [-1, 1]:
			_part(visual, _cone(0.13, 0.3), Color(0.2,0.45,0.95), Vector3(sx*0.14, 0.22, 0.36), Vector3(0,0,sx*1.35))
			_part(visual, _sphere(0.13), skin, Vector3(sx*0.46, -0.05, 0))
			_part(visual, _sphere(0.15), Color(0.35,0.2,0.16), Vector3(sx*0.22, -0.82, 0.06), Vector3.ZERO, Vector3(1,0.6,1.4))
		_part(visual, _sphere(0.08), Color(0.2,0.45,0.95), Vector3(0, 0.22, 0.38))
		return
	# みすと（ちび／青年）：灰茶アッシュ跳ね髪・大きな青目・赤ヘッドホン・赤マフラー・白シャツ
	var tall := idx == 1
	var hy := 0.92 if tall else 0.6
	var hr := 0.33 if tall else 0.47
	var hair_c := Color(0.7, 0.64, 0.58)
	_part(visual, _sphere(hr), skin, Vector3(0, hy, 0), Vector3.ZERO, Vector3(0.96, 0.92, 0.95))
	# 髪本体＋前髪＋サイド＋跳ね毛束
	_part(visual, _sphere(hr*1.1), hair_c, Vector3(0, hy+hr*0.36, -hr*0.2), Vector3.ZERO, Vector3(1.05, 0.88, 1))
	for fx in [-0.62, -0.3, 0.05, 0.4, 0.68]:
		_part(visual, _cone(hr*0.3, hr*0.7), hair_c, Vector3(fx*hr, hy+hr*0.85, hr*0.68), Vector3(2.75, 0, fx*0.5))
	for sx in [-1, 1]:
		_part(visual, _cone(hr*0.4, hr*1.5), hair_c, Vector3(sx*hr*0.98, hy+hr*0.15, -hr*0.1), Vector3(0, 0, sx*2.9))
		_part(visual, _cone(hr*0.38, hr*1.3), hair_c, Vector3(sx*hr*0.95, hy+hr*0.95, -hr*0.25), Vector3(-0.5, 0, sx*-1.15))
	_part(visual, _cone(hr*0.4, hr*1.35), hair_c, Vector3(-hr*0.25, hy+hr*1.25, -hr*0.2), Vector3(-0.45, 0, 0.55))
	_part(visual, _cone(hr*0.38, hr*1.2), hair_c, Vector3(hr*0.45, hy+hr*1.2, -hr*0.3), Vector3(-0.6, 0, -0.7))
	# 大きな青目＋ハイライト＋頬＋開き口（歯は白い一枚）
	for sx in [-1, 1]:
		_part(visual, _sphere(hr*0.21), Color(0.14,0.42,0.96), Vector3(sx*hr*0.42, hy-hr*0.08, hr*0.86), Vector3.ZERO, Vector3(0.85,1.2,0.5))
		_part(visual, _sphere(hr*0.075), Color(1,1,1), Vector3(sx*hr*0.42-hr*0.05, hy+hr*0.02, hr*0.97))
		_part(visual, _sphere(hr*0.2), Color(1.0,0.66,0.6), Vector3(sx*hr*0.74, hy-hr*0.42, hr*0.72), Vector3.ZERO, Vector3(1,0.5,0.4))
	_part(visual, _sphere(hr*0.17), Color(0.72,0.26,0.3), Vector3(0, hy-hr*0.52, hr*0.84), Vector3.ZERO, Vector3(1.25,0.8,0.5))
	box(visual, Vector3(0, hy-hr*0.42, hr*0.92), Vector3(hr*0.34, hr*0.09, 0.03), Color(1,1,1))
	# ヘッドホン：頭上のバンド＋大きな赤イヤーカップ＋白い丸
	var band := TorusMesh.new(); band.inner_radius = hr*1.02; band.outer_radius = hr*1.18
	_part(visual, band, Color(0.16,0.16,0.2), Vector3(0, hy+hr*0.05, -hr*0.05), Vector3(PI/2, 0, 0))
	for sx in [-1, 1]:
		var cup := CylinderMesh.new(); cup.top_radius = hr*0.52; cup.bottom_radius = hr*0.52; cup.height = 0.17
		_part(visual, cup, Color(0.87,0.1,0.14), Vector3(sx*hr*1.06, hy-hr*0.05, 0), Vector3(0,0,PI/2))
		var ring := CylinderMesh.new(); ring.top_radius = hr*0.34; ring.bottom_radius = hr*0.34; ring.height = 0.19
		_part(visual, ring, Color(0.12,0.12,0.16), Vector3(sx*hr*1.06, hy-hr*0.05, 0), Vector3(0,0,PI/2))
		_part(visual, _sphere(hr*0.17), Color(1,1,1), Vector3(sx*hr*1.17, hy-hr*0.05, 0), Vector3.ZERO, Vector3(0.4,1.25,0.8))
	# 赤マフラー：首巻き＋前面の三角＋両側の長い垂れ
	var scarf_c := Color(0.87,0.1,0.14)
	var wrap := TorusMesh.new(); wrap.inner_radius = hr*0.66; wrap.outer_radius = hr*1.08
	_part(visual, wrap, scarf_c, Vector3(0, hy-hr*0.98, 0), Vector3(PI/2,0,0), Vector3(1,1,0.75))
	_part(visual, _cone(0.27, 0.48), scarf_c, Vector3(0, hy-hr*1.45, 0.32), Vector3(2.9,0,0), Vector3(1.3,1,0.4))
	for sx in [-1, 1]:
		var tail := box(visual, Vector3(sx*0.62, hy-hr*1.75, -0.12), Vector3(0.62,0.2,0.09), scarf_c)
		tail.rotation.z = sx*-0.38
	# 白シャツ長袖＋手
	var torso := CapsuleMesh.new(); torso.radius = 0.33 if tall else 0.4; torso.height = 0.9 if tall else 0.66
	_part(visual, torso, Color(0.98,0.98,0.99), Vector3(0, hy-hr-0.38, 0))
	for sx in [-1, 1]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.13; arm.bottom_radius = 0.11; arm.height = 0.62 if tall else 0.5
		_part(visual, arm, Color(0.98,0.98,0.99), Vector3(sx*0.46, hy-hr-0.42, 0), Vector3(0,0,sx*0.35))
		_part(visual, _sphere(0.13), skin, Vector3(sx*0.57, hy-hr-0.72, 0))
		# グレーズボン＋赤スニーカー（白いつま先）
		var leg := CylinderMesh.new(); leg.top_radius = 0.16; leg.bottom_radius = 0.14; leg.height = 0.6 if tall else 0.38
		_part(visual, leg, Color(0.44,0.46,0.51), Vector3(sx*0.19, -0.6 if tall else -0.66, 0))
		box(visual, Vector3(sx*0.19, -0.92, 0.08), Vector3(0.25,0.15,0.44), Color(0.87,0.12,0.15))
		box(visual, Vector3(sx*0.19, -0.94, 0.28), Vector3(0.25,0.11,0.1), Color(1,1,1))

func _build_visual_extra(idx: int, skin: Color) -> void:
	if idx == 6:
		# きりか：白い小型犬（四つ足・リボン）
		_part(visual, _sphere(0.42), Color(0.98,0.98,0.99), Vector3(0,-0.35,0), Vector3.ZERO, Vector3(0.85,0.75,1.35))
		_part(visual, _sphere(0.34), Color(0.98,0.98,0.99), Vector3(0,-0.05,0.55))
		_part(visual, _sphere(0.16), Color(0.98,0.95,0.92), Vector3(0,-0.18,0.88), Vector3.ZERO, Vector3(0.9,0.7,1))
		_part(visual, _sphere(0.06), Color(0.15,0.12,0.14), Vector3(0,-0.12,1.02))
		for sx in [-1, 1]:
			_part(visual, _cone(0.14, 0.34), Color(0.95,0.93,0.94), Vector3(sx*0.24, 0.32, 0.5), Vector3(0,0,sx*-0.35))
			_part(visual, _sphere(0.065), Color(0.2,0.35,0.8), Vector3(sx*0.15, 0.02, 0.85))
			_part(visual, _cone(0.1, 0.26), Color(0.95,0.45,0.6), Vector3(sx*0.16, 0.42, 0.55), Vector3(0,0,sx*1.3))
			for lz in [0.32, -0.42]:
				var leg := CylinderMesh.new(); leg.top_radius = 0.09; leg.bottom_radius = 0.08; leg.height = 0.42
				_part(visual, leg, Color(0.97,0.97,0.98), Vector3(sx*0.24, -0.78, lz))
		_part(visual, _cone(0.13, 0.55), Color(0.98,0.98,0.99), Vector3(0,-0.15,-0.68), Vector3(-0.9,0,0))
		return
	var hair_c: Color
	var coat_c: Color
	match idx:
		3: hair_c = Color(0.9,0.91,0.94); coat_c = Color(0.96,0.96,0.97)  # かげじい：銀髪・白衣
		4: hair_c = Color(0.88,0.14,0.12); coat_c = Color(0.13,0.12,0.16)  # ゼフォン：赤髪・黒ジャケット
		_: hair_c = Color(0.88,0.93,1.0); coat_c = Color(0.75,0.86,0.98)   # エルル：白髪・水色
	var hy := 0.9
	var hr := 0.34
	_part(visual, _sphere(hr), skin, Vector3(0, hy, 0), Vector3.ZERO, Vector3(0.95,0.95,0.95))
	_part(visual, _sphere(hr*1.1), hair_c, Vector3(0, hy+hr*0.38, -hr*0.2), Vector3.ZERO, Vector3(1.05,0.88,1))
	for fx in [-0.6, -0.25, 0.1, 0.45, 0.7]:
		_part(visual, _cone(hr*0.3, hr*0.75), hair_c, Vector3(fx*hr, hy+hr*0.82, hr*0.66), Vector3(2.75,0,fx*0.5))
	for sx in [-1, 1]:
		_part(visual, _cone(hr*0.38, hr*1.6 if idx == 5 else hr*1.25), hair_c, Vector3(sx*hr*0.98, hy, -hr*0.1), Vector3(0,0,sx*2.95))
		var eye_c := Color(0.85,0.12,0.16) if idx == 3 else (Color(0.16,0.45,0.95) if idx == 4 else Color(0.45,0.7,1.0))
		_part(visual, _sphere(hr*0.19), eye_c, Vector3(sx*hr*0.42, hy-hr*0.08, hr*0.87), Vector3.ZERO, Vector3(0.85,1.15,0.5))
		_part(visual, _sphere(hr*0.065), Color(1,1,1), Vector3(sx*hr*0.42-hr*0.05, hy+hr*0.02, hr*0.98))
	if idx == 3:
		# 赤い前髪のメッシュ＋紫のスカーフ
		_part(visual, _cone(0.11, 0.5), Color(0.9,0.15,0.2), Vector3(0.16, hy+0.22, 0.3), Vector3(2.8,0,-0.25))
		_part(visual, _sphere(0.09), Color(0.95,0.75,0.2), Vector3(0, hy-hr*1.25, 0.34))
		box(visual, Vector3(0, hy-hr-0.42, 0.3), Vector3(0.34,0.7,0.12), Color(0.12,0.12,0.16))
	# コート／上着＋脚＋靴
	var torso := CapsuleMesh.new(); torso.radius = 0.35; torso.height = 1.0
	_part(visual, torso, coat_c, Vector3(0, hy-hr-0.42, 0))
	var skirt := CylinderMesh.new(); skirt.top_radius = 0.34; skirt.bottom_radius = 0.52; skirt.height = 0.55
	_part(visual, skirt, coat_c, Vector3(0, -0.32, -0.05))
	for sx in [-1, 1]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.12; arm.bottom_radius = 0.1; arm.height = 0.62
		_part(visual, arm, coat_c, Vector3(sx*0.46, hy-hr-0.45, 0), Vector3(0,0,sx*0.3))
		_part(visual, _sphere(0.12), skin, Vector3(sx*0.56, hy-hr-0.78, 0))
		if idx == 4:
			# 双銃
			box(visual, Vector3(sx*0.58, hy-hr-0.85, 0.18), Vector3(0.09,0.14,0.42), Color(0.25,0.25,0.3))
			box(visual, Vector3(sx*0.58, hy-hr-0.78, 0.36), Vector3(0.07,0.07,0.14), Color(0.85,0.65,0.25))
		var leg := CylinderMesh.new(); leg.top_radius = 0.15; leg.bottom_radius = 0.13; leg.height = 0.55
		_part(visual, leg, Color(0.2,0.2,0.26) if idx != 5 else Color(0.9,0.93,0.98), Vector3(sx*0.19, -0.62, 0))
		box(visual, Vector3(sx*0.19, -0.92, 0.07), Vector3(0.24,0.15,0.42), Color(0.14,0.13,0.18))

func toggle_menu() -> void:
	menu_open = not menu_open
	menu_panel.visible = menu_open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if menu_open else Input.MOUSE_MODE_CAPTURED
	if menu_open: _refresh_menu()

func _refresh_menu() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "メニュー　編成（スロットを選んでキャラをタップ）"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var info := Label.new()
	info.text = "Lv.%d  HP %d/%d  EXP %d/%d  ジェム %d  星のかけら %d/20  週討伐 %s" % [level, int(hp), int(max_hp), exp, exp_next, gems, star_count, "クリア済み" if weekly_cleared_week == week_key() else "未クリア"]
	info.position = Vector2(24, 58); info.add_theme_font_size_override("font_size", 22)
	menu_panel.add_child(info)
	for i in 3:
		var b := Button.new()
		var c: Dictionary = party[active_party[i]]
		b.text = "%sスロット%d：%s（%s元素・攻撃%d）" % ["▶" if selected_slot == i else "　", i+1, c["name"], c["element"], int(c["atk"])]
		b.position = Vector2(24, 100 + i*58); b.size = Vector2(500, 50)
		b.add_theme_font_size_override("font_size", 23)
		var slot := i
		b.pressed.connect(func(): selected_slot = slot; _refresh_menu())
		menu_panel.add_child(b)
	var head := Label.new(); head.text = "キャラ一覧（タップで選択中スロットに入れる）"
	head.position = Vector2(24, 286); head.add_theme_font_size_override("font_size", 22)
	menu_panel.add_child(head)
	for i in party.size():
		var c2: Dictionary = party[i]
		var b2 := Button.new()
		b2.text = "%s（%s・攻%d）%s" % [c2["name"], c2["element"], int(c2["atk"]), "　編成中" if i in active_party else ""]
		b2.position = Vector2(24 + (i % 2) * 390, 326 + (i / 2) * 56); b2.size = Vector2(370, 48)
		b2.add_theme_font_size_override("font_size", 22)
		var ci := i
		b2.pressed.connect(func():
			var old: int = active_party[selected_slot]
			var other := active_party.find(ci)
			if other >= 0: active_party[other] = old
			active_party[selected_slot] = ci
			switch_party(active_party[slot_idx]); save_game(); _refresh_menu())
		menu_panel.add_child(b2)
	var title_b := Button.new(); title_b.text = "タイトルに戻る"
	title_b.position = Vector2(560, 520); title_b.size = Vector2(216, 56)
	title_b.add_theme_font_size_override("font_size", 22)
	title_b.pressed.connect(func():
		save_game()
		var t = load("res://title.tscn").instantiate()
		get_tree().root.add_child(t)
		queue_free())
	menu_panel.add_child(title_b)
	var close_b := Button.new(); close_b.text = "閉じる（M／Esc）"
	close_b.position = Vector2(560, 14); close_b.size = Vector2(216, 50)
	close_b.add_theme_font_size_override("font_size", 22)
	close_b.pressed.connect(toggle_menu)
	menu_panel.add_child(close_b)

func switch_slot(d: int) -> void:
	slot_idx = (slot_idx + d) % 3
	switch_party(active_party[slot_idx])

func switch_party(i: int) -> void:
	party_idx = i
	if i in active_party: slot_idx = active_party.find(i)
	var c: Dictionary = party[i]
	_build_visual(i)
	show_msg("%s（%s元素）に交代！" % [c["name"], c["element"]])
	_update_hud()

func use_meal() -> void:
	if meals > 0 and hp < max_hp:
		meals -= 1; hp = min(max_hp, hp + 40); _update_hud(); show_msg("焼きりんごを食べた HP+40")
	elif meals <= 0: show_msg("回復アイテムがない（焚き火で料理しよう）")

func week_key() -> String:
	var d := Time.get_date_dict_from_system()
	var ordinal: int = int(Time.get_unix_time_from_system() / 86400)
	return "%d-W%d" % [d["year"], ordinal / 7]

func start_boss() -> void:
	if boss_active: return
	boss_active = true; boss_hp = boss_max_hp; boss_status = ""
	boss = CharacterBody3D.new(); boss.position = boss_pos + Vector3(0, 3, 0); add_child(boss)
	var body := MeshInstance3D.new(); var cap := CapsuleMesh.new(); cap.radius = 2.2; cap.height = 7.0
	body.mesh = cap; body.material_override = mat(Color(0.12,0.1,0.2)); boss.add_child(body)
	# 銀髪と赤い前髪（かげじいの特徴を大きく）
	var hair := MeshInstance3D.new(); var hm := SphereMesh.new(); hm.radius = 2.0; hm.height = 3.2
	hair.mesh = hm; hair.material_override = mat(Color(0.85,0.87,0.92)); hair.position.y = 3.6; boss.add_child(hair)
	var streak := box(boss, Vector3(0.7,3.8,1.7), Vector3(0.7,2.6,0.4), Color(0.9,0.15,0.2))
	streak.rotation.x = 0.2
	for sx in [-0.8, 0.8]:
		var eye := MeshInstance3D.new(); var em := SphereMesh.new(); em.radius = 0.32; em.height = 0.64
		eye.mesh = em; eye.material_override = mat(Color(1,0.1,0.15))
		eye.position = Vector3(sx, 3.4, 1.95); boss.add_child(eye)
	var aura := OmniLight3D.new(); aura.light_color = Color(0.7,0.25,1.0); aura.omni_range = 30
	aura.position.y = 3; boss.add_child(aura)
	var col := CollisionShape3D.new(); var cs := CapsuleShape3D.new(); cs.radius = 2.2; cs.height = 7.0
	col.shape = cs; boss.add_child(col)
	player.position = boss_pos + Vector3(0, 1.2, -18)
	show_msg("かげじい（闇落ち）が現れた！")
	_update_boss_label()

func _update_boss_label() -> void:
	if boss_label:
		boss_label.text = "かげじい（闇落ち） HP %d/%d" % [int(max(boss_hp,0)), int(boss_max_hp)] if boss_active else ""

func show_msg(t: String) -> void:
	msg_label.text = t
	get_tree().create_timer(4.0).timeout.connect(func(): if msg_label.text == t: msg_label.text = "")

func interact() -> void:
	if not boss_active and player.position.distance_to(boss_pos + Vector3(0,1,-20)) < 8.0:
		if weekly_cleared_week == week_key():
			show_msg("今週の週討伐はクリア済み（報酬は来週また）練習として挑戦する")
		start_boss(); return
	if not in_dungeon and player.position.distance_to(portal_pos + Vector3(0,1,0)) < 4.5:
		in_dungeon = true
		player.position = dungeon_origin + Vector3(0, 1.2, 20)
		if not boss_spawned:
			boss_spawned = true
			_spawn_enemies(5)
			for e in enemies.slice(enemies.size()-5):
				e["node"].position = dungeon_origin + Vector3(randf_range(-15,15), 1, randf_range(-20,0))
				e["hp"] = 90.0
				e["node"].scale = Vector3(1.8,1.8,1.8)
		show_msg("秘境に入った！強敵スライムを倒そう")
		save_game(); return
	if in_dungeon and player.position.distance_to(dungeon_origin + Vector3(0,1,24)) < 4.5:
		in_dungeon = false; player.position = portal_pos + Vector3(0,1.2,4)
		show_msg("秘境から戻った"); save_game(); return
	for c in chests:
		if not c["opened"] and player.position.distance_to(c["node"].position + Vector3(0,1,0)) < 3.5:
			c["opened"] = true; gems += 50; exp += 20
			c["node"].rotation.x = -0.5; _update_hud()
			show_msg("宝箱を開けた！ジェム+50 経験値+20"); return
	if player.position.distance_to(camp_pos + Vector3(0,1,0)) < 4.0:
		if apples >= 2:
			apples -= 2; meals += 1; _update_hud()
			show_msg("焼きりんごを作った！（Rキー／回復ボタンでHP+40）")
		else: show_msg("料理にはりんごが2個必要（現在%d個）" % apples)
		return
	if player.position.distance_to(npc_pos + Vector3(0,1,0)) < 4.0:
		if quest_state == 0:
			quest_state = 1; quest_kills = 0
			show_msg("村人「スライムが増えて困ってるんだ。5体倒してくれないか？」")
		elif quest_state == 2:
			quest_state = 3; gems += 100; exp += 50
			show_msg("村人「ありがとう！お礼にジェム100個だ」")
			_update_hud()
		else: show_msg("村人「気をつけてな、冒険者」")
	elif player.position.distance_to(statue_pos + Vector3(0,1,0)) < 5.0:
		hp = max_hp; stamina = 100.0; _update_hud(); show_msg("神像の加護で全回復した")
	elif player.position.distance_to(warp_pos + Vector3(0,1,0)) < 5.0:
		if not warp_unlocked:
			warp_unlocked = true; exp += 30; _update_hud()
			show_msg("ワープポイントを解放した！（Eで村へ戻れる）")
		else:
			player.position = Vector3(0, 1.2, 6); show_msg("村へワープした")
	_update_quest()

func _update_quest() -> void:
	if not quest_label: return
	match quest_state:
		0: quest_label.text = "クエスト：村人と話そう（E／調べる）"
		1: quest_label.text = "クエスト：スライムを倒そう %d/5" % quest_kills
		2: quest_label.text = "クエスト：村人に報告しよう"
		3: quest_label.text = "クエスト完了！自由に探索しよう（星のかけら %d/20）" % star_count

func _touch_circle(parent: Node, pos: Vector2, size: float, c: Color) -> Control:
	var p := Panel.new(); p.position = pos; p.size = Vector2(size, size)
	var sb := StyleBoxFlat.new(); sb.bg_color = c; sb.corner_radius_top_left = int(size/2)
	sb.corner_radius_top_right = int(size/2); sb.corner_radius_bottom_left = int(size/2); sb.corner_radius_bottom_right = int(size/2)
	p.add_theme_stylebox_override("panel", sb); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(p); return p

func _touch_button(parent: Node, text: String, pos: Vector2, cb: Callable) -> void:
	var b := Button.new(); b.text = text; b.position = pos; b.size = Vector2(104, 54)
	b.add_theme_font_size_override("font_size", 20)
	b.button_down.connect(func(): cb.call(true)); b.button_up.connect(func(): cb.call(false))
	parent.add_child(b)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: attack()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and event.keycode == KEY_X: attack()
	if event is InputEventKey and event.pressed and event.keycode == KEY_E: interact()
	if event is InputEventKey and event.pressed and event.keycode == KEY_R: use_meal()
	if event is InputEventKey and event.pressed and event.keycode == KEY_1: switch_party(active_party[0])
	if event is InputEventKey and event.pressed and event.keycode == KEY_2: switch_party(active_party[1])
	if event is InputEventKey and event.pressed and event.keycode == KEY_3: switch_party(active_party[2])
	if event is InputEventKey and event.pressed and (event.keycode == KEY_M or event.keycode == KEY_ESCAPE): toggle_menu()
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_START: toggle_menu()
	if event is InputEventKey and event.pressed and event.keycode == KEY_F11:
		get_window().mode = Window.MODE_WINDOWED if get_window().mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if event is InputEventKey and event.pressed and event.keycode == KEY_F5: save_game(); show_msg("セーブした")
	if event is InputEventKey and event.pressed and event.keycode == KEY_Q: switch_slot(1)
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_LEFT_SHOULDER: switch_slot(1)
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B: interact()
	if event is InputEventJoypadButton and event.pressed and (event.button_index == JOY_BUTTON_X or event.button_index == JOY_BUTTON_Y): attack()
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventScreenTouch:
		var vp := get_viewport().get_visible_rect().size
		if event.pressed and event.position.x < vp.x * 0.45 and joy_id == -1:
			joy_id = event.index
			joy_base.position = event.position - Vector2(90, 90)
			joy_knob.position = event.position - Vector2(35, 35)
		elif event.pressed and event.position.x >= vp.x * 0.45 and cam_id == -1:
			cam_id = event.index
		if not event.pressed:
			if event.index == joy_id: joy_id = -1; touch_move = Vector2.ZERO
			if event.index == cam_id: cam_id = -1
	if event is InputEventScreenDrag:
		if event.index == joy_id:
			var center := joy_base.position + Vector2(90, 90)
			var d: Vector2 = event.position - center
			if d.length() > 70: d = d.normalized() * 70
			joy_knob.position = center + d - Vector2(35, 35)
			touch_move = d / 70.0
		elif event.index == cam_id:
			yaw -= event.relative.x * 0.006
			pitch = clamp(pitch - event.relative.y * 0.006, -1.2, 0.6)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.003
		pitch = clamp(pitch - event.relative.y * 0.003, -1.2, 0.6)

func _physics_process(delta: float) -> void:
	if menu_open: return
	_update_hud()
	if boss_active and boss:
		boss_atk_cd = max(0.0, boss_atk_cd - delta)
		var to_p2 := player.position - boss.position; to_p2.y = 0
		var spd := 5.5 if boss_hp > boss_max_hp * 0.5 else 7.5
		boss.velocity.x = to_p2.normalized().x * spd; boss.velocity.z = to_p2.normalized().z * spd
		boss.velocity.y = -20.0 if not boss.is_on_floor() else 0.0
		boss.move_and_slide()
		if to_p2.length() > 0.1: boss.rotation.y = atan2(to_p2.x, to_p2.z)
		if to_p2.length() < 7.0 and boss_atk_cd <= 0:
			boss_atk_cd = 2.2 if boss_hp > boss_max_hp * 0.5 else 1.5
			var fx2 := box(self, boss.position + Vector3(0,0.4,0), Vector3(13,0.5,13), Color(0.75,0.3,1.0,0.55))
			fx2.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			get_tree().create_timer(0.35).timeout.connect(fx2.queue_free)
			if to_p2.length() < 6.5:
				hp -= 22.0; _update_hud(); show_msg("かげじいの闇の衝撃波！")
				if hp <= 0:
					hp = max_hp; player.position = Vector3(0,1.2,6)
					boss_active = false; boss.queue_free(); boss = null; _update_boss_label()
					show_msg("倒れた…村に戻された（再挑戦できる）")
	# 昼夜サイクル（1周=約4分）
	day_t = fmod(day_t + delta / 240.0, 1.0)
	var sun_a := day_t * TAU
	sun.rotation_degrees = Vector3(-rad_to_deg(sin(sun_a)) * 0.9 - 10, -30, 0)
	var daylight: float = clamp(sin(sun_a) * 1.6 + 0.35, 0.06, 1.0)
	sun.light_energy = daylight
	psm.sky_top_color = Color(0.25,0.55,0.95).lerp(Color(0.02,0.04,0.14), 1.0 - daylight)
	psm.sky_horizon_color = Color(0.75,0.88,1.0).lerp(Color(0.1,0.12,0.28), 1.0 - daylight)
	for ap in apple_nodes.duplicate():
		if ap.position.distance_to(player.position) < 1.8:
			apples += 1; ap.queue_free(); apple_nodes.erase(ap)
			show_msg("りんごを入手（%d個）" % apples); _update_hud()
	# 星のかけら収集
	for st in stars.duplicate():
		st.rotation.y += delta * 2.0
		if st.position.distance_to(player.position) < 2.2:
			star_count += 1; gems += 20; st.queue_free(); stars.erase(st)
			show_msg("星のかけらを入手！（%d/20）ジェム+20" % star_count)
			_update_hud(); _update_quest()
	# ミニマップ更新（プレイヤー中心・北が上）
	if minimap:
		for d in mm_dots: d.queue_free()
		mm_dots.clear()
		var center := minimap.position + Vector2(100, 100)
		var add_dot = func(world_pos: Vector3, c: Color, sz: float):
			var rel := Vector2(world_pos.x - player.position.x, world_pos.z - player.position.z) * 0.9
			if rel.length() > 92: rel = rel.normalized() * 92
			var dot := Panel.new(); dot.size = Vector2(sz, sz); dot.position = center + rel - Vector2(sz/2, sz/2)
			var sb := StyleBoxFlat.new(); sb.bg_color = c
			sb.corner_radius_top_left = int(sz/2); sb.corner_radius_top_right = int(sz/2)
			sb.corner_radius_bottom_left = int(sz/2); sb.corner_radius_bottom_right = int(sz/2)
			dot.add_theme_stylebox_override("panel", sb); dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			minimap.get_parent().add_child(dot); mm_dots.append(dot)
		add_dot.call(npc_pos, Color(1,0.85,0.2), 12)
		add_dot.call(statue_pos, Color(0.5,0.9,1), 12)
		add_dot.call(boss_pos, Color(0.85,0.3,1), 14)
		add_dot.call(warp_pos, Color(1,0.3,0.3) if not warp_unlocked else Color(0.4,0.7,1), 12)
		for e in enemies: add_dot.call(e["node"].position, Color(0.4,1,0.5), 8)
		add_dot.call(player.position, Color(1,1,1), 14)
	hurt_cd = max(0.0, hurt_cd - delta); attack_cd = max(0.0, attack_cd - delta)
	for e in enemies:
		var n: CharacterBody3D = e["node"]; e["t"] += delta
		var to_p := player.position - n.position; to_p.y = 0
		var dir := Vector3.ZERO
		if to_p.length() < 22.0: dir = to_p.normalized()
		else: dir = Vector3(sin(e["t"]*0.7), 0, cos(e["t"]*0.5)).normalized() * 0.4
		n.velocity.x = dir.x * 3.2; n.velocity.z = dir.z * 3.2
		n.velocity.y = -20.0 if not n.is_on_floor() else 0.0
		n.move_and_slide()
		n.position.y = 0.75 + abs(sin(e["t"] * 6.0)) * 0.35
		if to_p.length() > 0.1: n.rotation.y = atan2(to_p.x, to_p.z)
		if to_p.length() < 1.6 and hurt_cd <= 0:
			hp -= 8.0; hurt_cd = 0.8; _update_hud()
			if hp <= 0:
				hp = max_hp; player.position = Vector3(0, 1.2, 6); _update_hud()
	for g in pickups.duplicate():
		g.rotation.y += delta * 3.0
		if g.position.distance_to(player.position) < 1.8:
			gems += 5; g.queue_free(); pickups.erase(g); _update_hud()
	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W): input_dir.y -= 1
	if Input.is_key_pressed(KEY_S): input_dir.y += 1
	if Input.is_key_pressed(KEY_A): input_dir.x -= 1
	if Input.is_key_pressed(KEY_D): input_dir.x += 1
	input_dir += touch_move
	# コントローラー（左スティック移動・右スティックカメラ）
	var pads := Input.get_connected_joypads()
	if pads.size() > 0:
		var pad: int = pads[0]
		var lx := Input.get_joy_axis(pad, JOY_AXIS_LEFT_X)
		var ly := Input.get_joy_axis(pad, JOY_AXIS_LEFT_Y)
		if abs(lx) > 0.18: input_dir.x += lx
		if abs(ly) > 0.18: input_dir.y += ly
		var rx := Input.get_joy_axis(pad, JOY_AXIS_RIGHT_X)
		var ry := Input.get_joy_axis(pad, JOY_AXIS_RIGHT_Y)
		if abs(rx) > 0.18: yaw -= rx * delta * 2.4
		if abs(ry) > 0.18: pitch = clamp(pitch - ry * delta * 1.8, -1.2, 0.6)
	input_dir = input_dir.limit_length(1.0)
	var dash := (Input.is_key_pressed(KEY_SHIFT) or touch_dash or (pads.size() > 0 and (Input.is_joy_button_pressed(pads[0], JOY_BUTTON_RIGHT_SHOULDER) or Input.get_joy_axis(pads[0], JOY_AXIS_TRIGGER_RIGHT) > 0.4))) and stamina > 1.0 and input_dir.length() > 0.1
	if dash: stamina = max(0.0, stamina - delta * 22.0)
	elif player.is_on_floor(): stamina = min(100.0, stamina + delta * 18.0)
	var speed := 14.0 if dash else 7.0
	var dir := (Basis(Vector3.UP, yaw) * Vector3(input_dir.x, 0, input_dir.y))
	if dir.length() > 0.01:
		dir = dir.normalized()
		player.rotation.y = atan2(dir.x, dir.z)
	var in_water: bool = Vector2(player.position.x-pond_pos.x, player.position.z-pond_pos.z).length() < 17.0 and player.position.y < 1.6
	var near_cliff: bool = abs(player.position.z - (cliff_pos.z - 2.6)) < 1.6 and abs(player.position.x - cliff_pos.x) < 8.5 and player.position.y < 14.5
	var climbing: bool = near_cliff and input_dir.y < -0.3 and stamina > 1.0
	if in_water:
		speed = 4.5
		stamina = max(0.0, stamina - delta * (10.0 if dash else 4.0))
		player.velocity.y = (1.0 - player.position.y) * 3.0
	player.velocity.x = dir.x * speed; player.velocity.z = dir.z * speed
	if climbing:
		player.velocity.y = 4.0; player.velocity.z = -1.0
		stamina = max(0.0, stamina - delta * 16.0)
	gliding = not climbing and not in_water and not player.is_on_floor() and player.velocity.y < 0 and stamina > 1.0 and (Input.is_key_pressed(KEY_SPACE) or touch_jump)
	if gliding:
		player.velocity.y = max(player.velocity.y - 6.0 * delta, -2.2)
		stamina = max(0.0, stamina - delta * 12.0)
	elif not player.is_on_floor() and not in_water and not climbing: player.velocity.y -= 30.0 * delta
	elif Input.is_key_pressed(KEY_SPACE) or touch_jump or (Input.get_connected_joypads().size() > 0 and Input.is_joy_button_pressed(Input.get_connected_joypads()[0], JOY_BUTTON_A)): player.velocity.y = 11.0
	player.move_and_slide()
	var target := player.position + Vector3(0, 2.2, 0)
	var offset := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch) * Vector3(0, 0, 9)
	cam.position = target + offset; cam.look_at(target)
