extends Node3D

# Ver32: ガチャカットインはミスクロ本家カードイラストの顔寄せクロップを斜め帯に差し込む（画像はmain.gd内base64でパッチでも届く）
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
var env_ref: Environment  # Ver50: 夜の明るさ・ライティング調整用
var moon: DirectionalLight3D  # Ver50: 月明かり（夜でも視認できる明るさ）
var player_lantern: OmniLight3D  # Ver50: 足元を照らす星明かり
var dungeon_signs: Array = []  # Ver50: 星骸洞の案内看板
var pier_lantern_mat: StandardMaterial3D  # Ver51: 池の桟橋ランタン
var pier_planks := 0  # Ver51: 検証用カウント
var combo_rank_cache := ""  # Ver51: コンボランク表示
# Ver52: 桟橋の釣り・池の鯉
var fish_count := 0
var fish_state := 0  # 0:待機 1:糸を垂らしている 2:ヒット中
var fish_timer := 0.0
var bobber: Node3D
var bite_label: Label3D
var koi_fish: Array = []
# Ver53: 釣り図鑑・池のトンボと葦・足元の土煙／水しぶき
var fish_species := {"medaka": 0, "koi": 0, "funa": 0}
var dragonflies: Array = []
var reed_clusters: Array = []
var step_puffs: Array = []
var step_puff_t := 0.0
var bobber_ripple: MeshInstance3D
var bobber_ripple_mat: StandardMaterial3D
# Ver54: 風（向き・強さがゆっくり変わる。滑空と釣りに影響し、流れと風鈴で見える）
var wind_t := 0.0
var wind_angle := 0.8
var wind_strength := 0.5
var wind_streaks: Array = []
var wind_chimes: Array = []
var wind_label: Label
var turn_lean := 0.0
# Ver55: 村の洗濯物（風ではためく）・猫なで（1日1回）・骨格の二次運動
var laundry_items: Array = []
var cat_legs: Array = []
var cat_head_node: MeshInstance3D
var cat_pet_day := ""
var hip_sway := 0.0
var stall_awnings: Array = []  # Ver56: 広場の屋台の幌（風で揺れる）
var stall_positions: Array = []  # Ver56: 屋台3基の位置
var stall_taste_day := ""  # Ver56: 屋台の試食（1日1回）
var slope_pitch_s := 0.0  # Ver57: 斜面に合わせた体の前後傾き（骨格・重心）
var lookout_pos := Vector3(-104, 0, -148)  # Ver59: 風見の丘（地形で一番高い丘の展望スポット）
var lookout_found := false  # Ver59: 風見の丘の発見（セーブキー lookout_found）
var lookout_flag: Node3D  # Ver59: 展望台の旗（風ではためく）
var hill_tufts := 0  # Ver59: 丘の草むら（検証用カウント）
var trail_stones: Array = []  # Ver61: 風見の丘へ導く星屑の小径（光が順に流れる）
var dash_lean_s := 0.0  # Ver61: 走行の重心前傾（骨格・重心の二次運動）
var quest_state := 0  # 0:村人と話す 1:スライム5体 2:報告 3:完了
var quest_kills := 0
var quest_label: Label
var msg_label: Label
var npc_pos := Vector3(4, 0, -2)
# Ver40: 広場を歩き回る村人たち＋猫（村の生活感。1日1回だけ贈り物）
var villagers: Array = []
var villager_gift_day := ""
var plaza_cat: Node3D
var cat_tail: MeshInstance3D
var cat_t := 0.0
var hitstop_t := 0.0
var statue_pos := Vector3(-14, 0, -14)
var warp_pos := Vector3(120, 0, -120)
var warp_unlocked := false
var stars: Array = []
var star_count := 0
# Ver23: 収集物の取得済みID（配置はシード固定で決定的なので生成順indexがID。再起動で復活させない）
var STAR_TOTAL := 20
var CHEST_TOTAL := 8
var APPLE_TOTAL := 15
var collected_stars: Array = []
var collected_chests: Array = []
var collected_apples: Array = []
var minimap: Control
var mm_dots: Array = []
var pond_pos := Vector3(-70, 0, 60)
var cliff_pos := Vector3(60, 0, 40)
var chests: Array = []
var apples := 0
var meals := 0
var apple_nodes: Array = []
var camp_pos := Vector3(8, 0, 10)
# パーティ（3人切替・星質）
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
var visual_body: Node3D  # Ver65: 身長・等身プロファイルを掛ける内側ノード
var build_root: Node3D  # Ver65: モデル構築先（本体はvisual_body、プレビューはroot）
var menu_panel: Panel
var touch_buttons := {}
var touch_defaults := {}
var drag_mode := false
var drag_banner: Panel
var menu_open := false
var pad_nav_t := 0.0  # Ver89: コントローラーUI操作
var pad_nav_dir := Vector2i.ZERO
var pad_style_t := 0.0
var pad_last_text := ""
var pad_last_pos := Vector2.ZERO
var pad_prev_owner: Control
var selected_slot := 0
# 育成：キャラLv/武器Lvは20おき上限＋覚醒素材、星骸遺物5部位（核/環/塵/渦/コロナ）、星脈3種
var CAPS := [20, 40, 60, 80, 100]
var growth: Array = []
var mats := {"book": 10, "ore": 10, "shard": 3, "talent": 5}
var menu_tab := 0
var growth_sel := 0
# ガチャ：武器ガチャ／衣装ガチャ（キャラは全員使用可、衣装で性能変化）
var WEAPONS := [
	{"id":"w_r0","name":"旅立ちの小剣","rare":"R","atk":6.0},
	{"id":"w_ur1","name":"虹霓の剣","rare":"UR","atk":48.0},{"id":"w_ur2","name":"霧切りの双銃","rare":"UR","atk":46.0},
	{"id":"w_ssr1","name":"星屑の杖","rare":"SSR","atk":36.0},{"id":"w_ssr2","name":"雷鳴の槍","rare":"SSR","atk":35.0},
	{"id":"w_ssr3","name":"深海の弓","rare":"SSR","atk":34.0},
	{"id":"w_sr1","name":"騎士の剣","rare":"SR","atk":26.0},{"id":"w_sr2","name":"狩人の弓","rare":"SR","atk":24.0},
	{"id":"w_sr3","name":"魔導の書","rare":"SR","atk":25.0},{"id":"w_sr4","name":"疾風の短剣","rare":"SR","atk":23.0},
	{"id":"w_r1","name":"旅人の剣","rare":"R","atk":16.0},{"id":"w_r2","name":"木の杖","rare":"R","atk":14.0},
	{"id":"w_r3","name":"訓練用槍","rare":"R","atk":15.0},
	{"id":"w_ur3","name":"星図編纂の剣","rare":"UR","atk":48.0,"unlock":10},
	{"id":"w_ssr4","name":"観測者の杖","rare":"SSR","atk":38.0,"unlock":6},
	{"id":"w_ur4","name":"法則編纂の杖","rare":"UR","atk":48.0,"unlock":14}]
var COSTUMES := [
	{"id":"c_chibi_ur","char":0,"name":"ちびみすと・虹の勇者","rare":"UR","bonus":0.35,"scarf":Color(1,0.75,0.2)},
	{"id":"c_aki_ur","char":2,"name":"あきちゃん・星空ドレス","rare":"UR","bonus":0.35,"scarf":Color(0.4,0.6,1)},
	{"id":"c_young_ssr","char":1,"name":"青年みすと・深海の騎士","rare":"SSR","bonus":0.25,"scarf":Color(0.1,0.3,0.8)},
	{"id":"c_kage_ssr","char":3,"name":"かげじい・月影の研究者","rare":"SSR","bonus":0.25,"scarf":Color(0.6,0.3,0.9)},
	{"id":"c_zefon_ssr","char":4,"name":"ゼフォン・荒野のガンマン","rare":"SSR","bonus":0.25,"scarf":Color(0.8,0.4,0.15)},
	{"id":"c_eruru_ssr","char":5,"name":"エルル・氷結の幻術師","rare":"SSR","bonus":0.25,"scarf":Color(0.6,0.9,1)},
	{"id":"c_kirika_ssr","char":6,"name":"きりか・聖獣の加護","rare":"SSR","bonus":0.25,"scarf":Color(1,0.85,0.4)},
	{"id":"c_chibi_sr","char":0,"name":"ちびみすと・冒険者","rare":"SR","bonus":0.15,"scarf":Color(0.2,0.7,0.3)},
	{"id":"c_aki_sr","char":2,"name":"あきちゃん・カフェ店員","rare":"SR","bonus":0.15,"scarf":Color(1,0.6,0.75)},
	{"id":"c_young_sr","char":1,"name":"青年みすと・学生服","rare":"SR","bonus":0.15,"scarf":Color(0.25,0.35,0.6)},
	{"id":"c_kage_sr","char":3,"name":"かげじい・白衣の助手","rare":"SR","bonus":0.15,"scarf":Color(0.85,0.85,0.9)},
	{"id":"c_zefon_r","char":4,"name":"ゼフォン・旅装","rare":"R","bonus":0.08,"scarf":Color(0.5,0.4,0.3)},
	{"id":"c_eruru_r","char":5,"name":"エルル・雪のマント","rare":"R","bonus":0.08,"scarf":Color(0.9,0.95,1)},
	{"id":"c_kirika_r","char":6,"name":"きりか・花のリボン","rare":"R","bonus":0.08,"scarf":Color(1,0.5,0.65)},
	{"id":"c_young_ur","char":1,"name":"青年みすと・星図の旅人","rare":"UR","bonus":0.35,"scarf":Color(0.35,0.75,1),"unlock":10},
	{"id":"c_kage_ur","char":3,"name":"かげじい・観測記録者","rare":"UR","bonus":0.35,"scarf":Color(0.75,0.45,1),"unlock":10},
	{"id":"c_eruru_ur","char":5,"name":"エルル・法則の詠み手","rare":"UR","bonus":0.35,"scarf":Color(0.45,0.85,1),"unlock":14},
	{"id":"c_zefon_ur","char":4,"name":"ゼフォン・理を撃つ者","rare":"UR","bonus":0.35,"scarf":Color(1,0.55,0.2),"unlock":14}]
var owned_weapons := {"w_r0": 7}  # Ver46: 全員の初期武器は一番弱い旅立ちの小剣（1人1本で7本）
var owned_costumes := {}
var equip_weapon := ["w_r0","w_r0","w_r0","w_r0","w_r0","w_r0","w_r0"]
var equip_costume := ["","","","","","",""]
var gacha_result := "まだ引いていない"
var gacha_kind := 0  # 0:武器 1:衣装
var gacha_anim_layer: CanvasLayer
var gacha_anim_tween: Tween
# Ver26: キャラカットイン（人数で熱さ変化）／演出SE（生成音）
var se_cache := {}
var CUTIN_LINES := ["星の門は、開いた！", "霧の向こうへ、一緒に行こう", "わたしの星が、きらめくよ！", "観測完了。面白くなってきた", "双銃の出番だ、任せな！", "氷の星屑が、舞い降りる", "わん！　星の匂いがする！"]
var WEAPON_CHAR := {"w_ur1": 0, "w_ur2": 4, "w_ssr1": 5, "w_ssr2": 1, "w_ssr3": 2, "w_ur3": 1, "w_ssr4": 3, "w_ur4": 5}

# Ver32: 本家カード絵の顔寄せクロップ（ちび/青年/あきちゃん/かげじい/ゼフォン/エルル/きりか）
var CUTIN_IMG_B64 := [
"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"]
# Ver35: カットインセリフのVOICEVOXボイス（劇場版PVと同じ振り分け。mp3をbase64埋め込みでパッチでも届く）
# ちびみすと=春日部つむぎ／青年みすと=玄野武宏／あきちゃん=九州そら／かげじい=麒ヶ島宗麟／ゼフォン=青山龍星／エルル=白上虎太郎／きりか=櫻歌ミコ
const CUTIN_VOICE_B64 := ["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FhYVImRZusVFvoFRUWb8VFVMQU1FMy4xMDBVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVX/82LE9iJxHVT0w9I4VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV",
"SUQzBAAAAAAAI1RTU0UAAAAPAAADTGF2ZjYyLjEyLjEwMgAAAAAAAAAAAAAA//NwwAAAAAAAAAAAAEluZm8AAAAPAAAAWwAAOG0ABQgLDhETFhkcHiEhJCcqLC8yNTg6PT1AQ0VIS05QU1ZZWVxeYWRnaWxvcnV1d3p9gIOFiIuOkJCTlpmbnqGkp6msrK+ytLe6vcDCxcjIy83Q09bZ297h5OTm6ezv8vT3+v3/AAAAAExhdmM2Mi4yOAAAAAAAAAAAAAAAACQEDAAAAAAAADhtkKRzqAAAAAAAAAAAAAAAAAD/82DEABzLlfzgGEclECBw5ogAM/6IgAiaAAgvQAJOE4RCqIiQLGMbmNg2AuvDQq59gs+JxE0r+lfCF0+v9NC336fX3ERERETTd/6fETr6O+iIiIBvxECCEd3c4iEX13//0Tffrue79c+mhJT3fc3P/9xBBxf9PDw8fYyAjLIJ46oRGQG7hGJuke3YbL0cyVNtmrGTpMBLg865M+7/82LEGxxjjhgAQEbphqwmcRdG0MQ8hVso9CRDWBHBmSWmVoKnZDyhaGqtFOuikim+aTy7vM5GpuUZjb2qU+NMyWuhJ1yOx0UzIyMj87dstlyP57FPfl8SS9mk13JL2uQJu/6aASDbxaPYt4UV7TBjEJzRjMtFtVhYbTsvwjf5OVwc3Iu+UU6rFhJM9EyrQPECpMj557F3M17m7FXT//NixDkb+44lanhGWQpBzp8LykpHX5Z3JFYs0Io1pn6n83I+/92RF21P0U1ZjpfTP8yqp6HX6Klj8NGybPls8Sx0T3mCMwCKLHrSU6jvNkdnNYbHtEdAhnlZPNuz99yM9gnkVWp1OHw8Prmtg4JQ6HqoqmCAAIb1dubEamKKsySEQIp8wM6LXb/5ULM7/qc/Cq7tOtxoxbr6GMaGTf/zYsRZG5H2KDJIxjm3j7UKe+qo/G+qKfVBwXlp/q4idKVVPgELLpbonwnqGu6da+z5x85kfwu5+Wfn80UucyQ86kLmdI340Vx8/I22r5XwZGRj9pt0zNyIzSQIkx9cJh1hGhy5nEO0LsmuF/zp1e/GKV05nT61+/UkMa/efEzVrfdbQWh46d3vX9VtRdURy0Wy2W3a5am06mVCr/P/82DEehqR/iwLRhgBA197OQ6k2Nz9Jn4ThQbx25VshJ1Gj/jR0mUlcvX2rRJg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"]
const CUTIN_VOICE_LEN := [1.89, 2.30, 3.20, 2.46, 2.13, 2.37, 2.10]
var cutin_voice_cache := {}
func _play_cutin_voice(idx: int) -> void:
	if not cutin_voice_cache.has(idx):
		var stream := AudioStreamMP3.new()
		stream.data = Marshalls.base64_to_raw(CUTIN_VOICE_B64[idx])
		cutin_voice_cache[idx] = stream
	var player := AudioStreamPlayer.new()
	player.stream = cutin_voice_cache[idx]
	player.volume_db = -2.0
	add_child(player); player.play()
	player.finished.connect(player.queue_free)
var cutin_tex_cache := {}
func _cutin_texture(idx: int) -> Texture2D:
	if cutin_tex_cache.has(idx): return cutin_tex_cache[idx]
	var img := Image.new()
	var err := img.load_jpg_from_buffer(Marshalls.base64_to_raw(CUTIN_IMG_B64[idx]))
	var tex: Texture2D = null
	if err == OK: tex = ImageTexture.create_from_image(img)
	cutin_tex_cache[idx] = tex
	return tex
# Ver18: メインストーリー第1章／サブクエスト（無限生成）／スキル
var story_state := 0  # 0-4:v1.0 5:クリア 6-9:v1.1 10:クリア 11-13:v1.2 14:v1.2クリア 15-17:v1.3進行 18:v1.3クリア 19-20:v1.4進行 21:v1.4クリア 22-25:v1.5進行 26:v1.5クリア
var scar_sites: Array = []  # Ver63: v1.4「大地の傷」調査済み地点（0崖 1池 2風見の丘）
var scar_markers: Array = []  # Ver63: 調査地点の光る結晶マーカー
var fest_sites: Array = []  # Ver82: v1.5「村の祭りと来訪者」祭りの手伝い済み地点（0果物 1魚 2花）
var fest_markers: Array = []  # Ver82: 祭りの提灯マーカー
var frag_kills := 0  # Ver82: v1.5 金属片に集まったスライム討伐数
var frag_root: Node3D  # Ver82: 空から落ちた金属片（軌道遺跡の破片）
var frag_pos := Vector3(-48, 0, 52)  # Ver82: 金属片の落下地点（池の東）
var shadow_kills := 0  # Ver49: v1.3「闇落ちの影」影スライム討伐数
var reaction_count := 0  # Ver31: v1.2「星質の理」星質反応カウンタ
var story_dungeon_kills := 0
var dungeon_kills := 0
var pioneer_rank := 1  # 開拓ランク（世界ランク相当）。育成上限解放と連動
var guardian_kills := 0
var ruins_pos := Vector3(-95, 0, -80)
var ruins_crystal: MeshInstance3D
var ruins_ring: MeshInstance3D
var circuit_rings: Array = []  # Ver31: 星詠みの碑の演算回路リング
var shake_t := 0.0
var subquest := {}
var total_kills := 0
var skill_cd := 0.0
var anim_t := 0.0
var clouds: Array = []
var portal_node: MeshInstance3D
var fire_node: MeshInstance3D
var lamp_lights: Array = []
var story_label: Label
var sub_label: Label
# Ver20: コンボ／討伐マイルストーン／風車・蝶・蛍／HPバー／攻撃モーション
var combo := 0
var combo_t := 0.0
var best_combo := 0
var milestone_idx := 0
var combo_label: Label
var hp_bar: ColorRect
var st_bar: ColorRect
var sk_bar: ColorRect
var windmill_blades: Node3D
var butterflies: Array = []
var fireflies: CPUParticles3D
var swing_t := 0.0
var mm_t := 0.0
# Ver21: 星核エネルギー（周回用。最大300＝6分で1回復・30時間で満タン）／回復薬／週替わりイベント
var ENERGY_MAX := 300
var star_energy := 300
var star_potions := 0
var star_potion_granted := false
var star_energy_ts := 0
var event_label: Label
var event_week := ""
var event_kills := 0
var event_claimed := 0
# Ver47: デイリー討伐（1日15体でジェム150＋星核薬1。日付が変わると自動リセット）
var daily_day := ""
var daily_kills := 0
var daily_done := false
# Ver48: 実績（冒険の記録に報酬。受取済みはセーブに持ち二重受取なし）／星見の観測塔／着地カメラ
var ach_claimed: Array = []
var ACH_DEFS := [
	{"id": "kills50", "name": "討伐50体", "kind": "kills", "need": 50, "gems": 200},
	{"id": "kills200", "name": "討伐200体", "kind": "kills", "need": 200, "gems": 500},
	{"id": "kills500", "name": "討伐500体", "kind": "kills", "need": 500, "gems": 1200},
	{"id": "combo20", "name": "最高コンボ20", "kind": "combo", "need": 20, "gems": 300},
	{"id": "combo50", "name": "最高コンボ50", "kind": "combo", "need": 50, "gems": 800},
	{"id": "chest8", "name": "宝箱を全部開ける", "kind": "chest", "need": 8, "gems": 600},
	{"id": "star20", "name": "星のかけら20個", "kind": "star", "need": 20, "gems": 600},
	{"id": "level10", "name": "レベル10到達", "kind": "level", "need": 10, "gems": 400},
	{"id": "rank3", "name": "開拓ランク3到達", "kind": "rank", "need": 3, "gems": 500},
	{"id": "play60", "name": "冒険時間1時間", "kind": "play", "need": 3600, "gems": 300},
	{"id": "fish10", "name": "魚を10匹釣る", "kind": "fish", "need": 10, "gems": 400},
	{"id": "fish30", "name": "魚を30匹釣る", "kind": "fish", "need": 30, "gems": 900},
	{"id": "fishdex", "name": "釣り図鑑を完成させる", "kind": "fish_species", "need": 3, "gems": 600},
	{"id": "lookout", "name": "風見の丘を見つける", "kind": "lookout", "need": 1, "gems": 400},
	{"id": "rank5", "name": "開拓ランク5到達", "kind": "rank", "need": 5, "gems": 800}]
var tower_pos := Vector3(78, 0, -58)
var tower_beam: Node3D
var tower_beam_mat: StandardMaterial3D
var tower_lamp_mat: StandardMaterial3D
var shadow_wisps: Array = []  # Ver49: 観測塔を巡る闇の影（v1.3以降）
var wisp_t := 0.0
var cam_land_dip := 0.0
# Ver47: 星の妖精ルミ（相棒）／光る花畑／空を回る鳥
var fairy: Node3D
var fairy_core: MeshInstance3D
var fairy_wing_l: MeshInstance3D
var fairy_wing_r: MeshInstance3D
var fairy_mat: StandardMaterial3D
var fairy_pos := Vector3(1.5, 2.6, 10)
var glow_flowers: Array = []
var sky_birds: Array = []
var dungeon_run_kills := 0
# Ver22: 動きの滑らかさ（補間・イージング）／屋台とバナー／着地・砂煙演出
var cam_yaw := 0.0
var cam_pitch_s := -0.35
var cam_pos_s := Vector3.ZERO
var cam_init := false
var walk_phase := 0.0
var coyote_t := 0.0
var jump_buf_t := 0.0
var was_on_floor := true
var fall_speed := 0.0
var land_squash := 0.0
var knock_vel := Vector3.ZERO
var face_yaw := 0.0  # Ver31: 攻撃の自動向き直りを補間する目標角
var face_t := 0.0
var disp_hp := 1.0
var disp_st := 1.0
var disp_sk := 1.0
var msg_t := 0.0
var combo_pop := 0.0
var dust_t := 0.0
var banners: Array = []
# Ver24: 入力平滑・ダッシュFOV・被弾フラッシュ・水面/登攀/滑空の体の動き・石灯籠
var smooth_input := Vector2.ZERO
var fov_target := 75.0
var hurt_flash: ColorRect
var hurt_flash_a := 0.0
var prev_yaw := 0.0
var lantern_orbs: Array = []
var ELEM_COLORS := {"炎": Color(1,0.45,0.2), "水": Color(0.3,0.6,1), "雷": Color(1,0.9,0.3),
	"闇": Color(0.65,0.35,1), "風": Color(0.4,0.95,0.6), "氷": Color(0.6,0.9,1), "光": Color(1,0.95,0.6)}
# Ver27: 手足の振り・カメラ注視点平滑・コンボ残りバー・ボスHPバー・夜空の星・噴水と桜吹雪
var limb_parts := {}
var cam_target_s := Vector3.ZERO
var cam_target_init := false
var combo_bar: ColorRect
var boss_bar: ColorRect
var boss_bar_bg: ColorRect
var disp_boss := 1.0
var prev_skill_cd := 0.0
var star_mat: StandardMaterial3D
var boss_shards: Array = []
var lunge_vel := Vector3.ZERO
var cam_dist_s := 9.0
var target_marker: MeshInstance3D
var pond_ripples: Array = []
var birds: Array = []
var touch_ui_shown := false
# Ver33: 目的ビーコン・3段攻撃・浮遊島/虹・スライム瞬き
var objective_beacon: MeshInstance3D
var objective_gem: MeshInstance3D
var objective_pos := Vector3.ZERO
var objective_valid := false
var swing_step := 0
var swing_chain_t := 0.0
var float_islands: Array = []
var rainbow_mats: Array = []
var hud_nodes: Array = []  # Ver36: メニュー表示中は隠すHUD要素
var menu_tween: Tween
var lanterns: Array = []  # Ver36: 広場の提灯飾り
var shooting_stars: Array = []  # Ver36: 夜の流れ星
var blob_shadow: MeshInstance3D  # Ver36: 接地感のための柔らかい影
var switch_pop := 0.0  # Ver36: キャラ交代のポップ演出
var help_label: Label  # Ver37: 操作案内（しばらくすると薄くなり画面を占有しない）
var help_t := 0.0
var pennants: Array = []  # Ver37: 広場の三角旗（風で揺れる）
var hud_text_cache := ""  # Ver37: HUD文字列は変化した時だけ更新（毎フレーム生成を避ける）
var combo_text_cache := "init"
var menu_dim: ColorRect  # Ver38: メニュー背後の暗幕（3Dラベルの透け・被りを防ぐ）
var msg_bg: Panel  # Ver38: メッセージの下地ピル
var plaza_stars: Array = []  # Ver38: 広場を回る星飾り
var cam_roll_s := 0.0  # Ver38: カメラの傾き（バンキング）を滑らかに
var chimney_smoke: Array = []  # Ver39: 家の煙突の煙（ゆっくり立ち上る）
var window_mats: Array = []  # Ver39: 家の窓（夜に明るく光る）
var fountain_jets: Array = []  # Ver39: 噴水の水しぶきの粒
var lean_s := 0.0  # Ver39: 移動・旋回時の体の傾きを滑らかに
var explore_claimed := 0  # Ver39: 探索度報酬の受取段階（25/50/75/100%）
var boss_warned := false  # Ver39: ボス衝撃波の予告リングを出したか
var msg_pop := 0.0  # Ver39: メッセージ表示のポップ演出
var mm_arrow: Label  # Ver39: ミニマップの向き表示
var prompt_bg: Panel  # Ver41: 調べられる相手の案内（E／調べる）
var prompt_label: Label
var prompt_text_cache := ""
var prompt_a := 0.0
var ghost_t := 0.0  # Ver41: ダッシュ・滑空の残像
var balloon: Node3D  # Ver41: 空を漂う気球
var balloon_t := 0.0
var lily_pads: Array = []  # Ver41: 池の睡蓮
var play_seconds := 0.0  # Ver41: 冒険時間（セーブ互換: 新キー・旧セーブは0から）
# Ver42: 町は安全地帯（敵のスポーン・追跡侵入を禁止。境界で滑って引き返す）
var town_centers: Array = [Vector3.ZERO, Vector3(112, 0, 58)]  # 村／星見の里
var TOWN_SAFE_R := 34.0
var safe_ring_mats: Array = []
var second_town_pos := Vector3(112, 0, 58)
var mm_features: Array = []  # Ver42: ミニマップ地形図のパーツ
var mm_dungeon_lab: Label
var mm_north_lab: Label  # Ver43: ミニマップ表示オプション用
var mp_typing := false  # Ver42: 入力中はマルチ画面を再描画しない（フォーカスを奪わない）
var user_name := "冒険者"  # Ver42: ユーザー情報（名前・アイコンは保存される）
var user_icon_tex: Texture2D
var icon_dialog: FileDialog
var web_icon_cb: Variant
var bgm_vol_idx := 1  # 0:小 1:中 2:大
var se_vol_idx := 1  # Ver43: オプション（SE音量 0:小 1:中 2:大）
var cam_sens_idx := 1  # Ver43: カメラ感度 0:遅い 1:標準 2:速い
var quality_idx := 1  # Ver43: 画質 0:軽量（影なし） 1:標準（影あり）
var opt_minimap := true  # Ver43: ミニマップ表示
var opt_help := true  # Ver43: 操作案内表示
var opt_relic_confirm := true  # Ver85: 雫・遺物強化の使用確認（設定でオン/オフ）
var opt_pad_swap := -1  # Ver91: A/B入れ替え（-1=自動判定 0=そのまま(Xbox配置) 1=入れ替え(Nintendo配置)）
var opt_keybinds := {}  # Ver92: キーコンフィグ action->[パッドボタン, キーコード]（無い項目は初期値）
var kb_wait_action := ""  # Ver92: 入力待ち中のアクション
var kb_msg := ""  # Ver92: キーコンフィグ画面の案内文
var equip_show_weapon := [true, true, true, true, true, true, true]  # Ver88: 武器の見た目表示（キャラごと。性能はそのまま）
var equip_show_costume := [true, true, true, true, true, true, true]  # Ver88: 衣装の見た目表示（キャラごと）
var tips_cat := 0  # Ver88: Tipsカテゴリ（0=全て）
var tips_query := ""  # Ver88: Tips検索語
var card_sel := 0  # Ver88: キャラカードで表示中のキャラ
var voice_vol_idx := 1  # Ver45: ボイス音量 0:小 1:中 2:大
var speaker_label: Label  # Ver45: 会話の話者名チップ
var msg_type_tween: Tween  # Ver45: セリフのタイプライター表示
var story_voice_data := {}  # Ver45: フルボイス（story_voice.json／パッチ資産）
var story_voice_cache := {}
var voice_player: AudioStreamPlayer
var cam_zoom := 0.0  # Ver43: ホイールでカメラ距離調整
var quest_focus_event := false
# Ver42: マルチプレイ（最大6人・部屋コード・ホストの世界。クライアントはmain.gd内蔵でパッチでも届く）
const MP_URL := "wss://kirihare-multiplayer.mist12141208-ec9.workers.dev/ws"
var mp_peer: WebSocketPeer
var mp_state := "idle"  # idle / connecting / open
var mp_you := -1
var mp_host := false
var mp_room := ""
var mp_members := {}
var mp_ghosts := {}
var mp_status := "未接続（部屋を作るか、コードを入れて入室）"
var mp_log := ""
var mp_want_host := false
var mp_retries := 0
var mp_pos_t := 0.0
var mp_last_pos := Vector3(9999, 9999, 9999)  # Ver88: 前回送った位置（停止中は送らない）
var mp_last_ry := 9999.0
var mp_last_anim := ""
var mp_code_input := ""
var mp_chat_input := ""
var mp_expected_close := false  # Ver42: 自分で出た時は「接続が切れた」で上書きしない
# Ver44: メールボックス（配布物はここで受け取る。受取済みはセーブに持ち二重受取を防ぐ）
var mail_claimed: Array = []
var MAIL_DEFS := [
	{"id": "gift_20261219_gems3000", "title": "30連分ジェム配布", "gems": 3000,
	 "body": "いつも遊んでくれてありがとう！\nガチャ30連分のジェム3000個をプレゼントします。\n武器・衣装のUR確定10連（各1回限り・無料）もガチャ画面に置きました。"}]
var ur10_weapon_used := false  # Ver44: 武器UR確定10連（1回限り）
var ur10_costume_used := false  # Ver44: 衣装UR確定10連（1回限り）
# Ver44: サーバーセーブ／アカウント（Cloudflare無料枠。サーバーが正、端末はキャッシュ）
const ACCT_URL := "https://kirihare-multiplayer.mist12141208-ec9.workers.dev"
var acct_name := ""
var acct_token := ""
var server_rev := -1
var sync_http: HTTPRequest
var acct_http: HTTPRequest
var sync_busy := false
var sync_dirty := false
var sync_t := 0.0
var sync_status := "未ログイン（端末セーブのみ）"
var acct_status := ""
var acct_input_name := ""
var acct_input_pass := ""
# Ver46: 装備全般画面・フィールドボス・星骸洞の種類・設定サーバー管理
var equip_sel := 0  # 装備画面で選んでいるキャラ
var equip_char_open := false  # Ver77: キャラ切り替えは開閉式（開いた時だけ一覧表示）
var equip_scroll_y := 0  # Ver84: 装備一覧のスクロール位置（選び直しで先頭へ戻らない）
var equip_list_tab := 0  # 0:武器 1:衣装 2:星骸遺物
var char_mats: Array = [0, 0, 0, 0, 0, 0, 0]  # キャラ別覚醒素材（フィールドボスが落とす）
var field_boss_respawn := {}  # キャラ添字(文字列) -> 復活するunix時刻
var field_boss_check_t := 0.0
var dungeon_type := 0  # 0:核の洞 1:渦の洞 2:塵の洞（報酬の遺物部位が変わる）
var preview_root: Node3D  # 装備画面のキャラモデル表示（回転する）
var user_icon_b64 := ""  # Ver46: アイコンもアカウントに紐付けてサーバー保存（128px JPEG）
var FIELD_BOSS_POS := [Vector3(-120, 0, -40), Vector3(-60, 0, -130), Vector3(70, 0, -90), Vector3(140, 0, -40), Vector3(-140, 0, 90), Vector3(40, 0, 140), Vector3(90, 0, 150)]
var FIELD_BOSS_NAMES := ["炎核の巨スライム", "深海の巨スライム", "雷雲の巨スライム", "月影の巨スライム", "荒野の巨スライム", "氷結の巨スライム", "聖光の巨スライム"]
var DUNGEON_DEFS := [
	{"name": "星骸洞・核の洞", "slots": [0, 1], "hp": 90.0, "col": Color(0.65, 0.3, 1.0)},
	{"name": "星骸洞・渦の洞", "slots": [3, 4], "hp": 130.0, "col": Color(0.25, 0.75, 1.0)},
	{"name": "星骸洞・塵の洞", "slots": [2], "hp": 110.0, "col": Color(1.0, 0.7, 0.3)}]
var portal_positions: Array = []  # 3種のポータル位置（_readyで構築）

# Ver76: 星骸遺物・厳選システム（メイン1＋サブ4／Lv1〜5／メイン装備上限／2・4セット／雫改造／分解循環）
# 数値は2026-12-21ユーザー採用案。ランダムはメイン種類・サブ4種・Lvアップで伸びるサブの3点のみ（数値は固定）
var RELIC_SLOTS := ["核", "環", "塵", "渦", "コロナ"]
var RELIC_STAT_KEYS := ["hp", "atk", "def", "crit", "critdmg", "react", "elemdmg", "skill", "charge", "attach"]
var RELIC_STATS := {
	"hp": ["HP％", 20.0, 5.0, 4], "atk": ["攻撃％", 20.0, 5.0, 3], "def": ["防御％", 25.0, 6.0, 4],
	"crit": ["会心率", 12.0, 3.0, 2], "critdmg": ["会心ダメージ", 24.0, 6.0, 2],
	"react": ["星質効率", 30.0, 8.0, 2], "elemdmg": ["星質ダメージ％", 20.0, 5.0, 3],
	"skill": ["スキル威力％", 25.0, 6.0, 3], "charge": ["星核充填効率", 25.0, 6.0, 2],
	"attach": ["星質付着効率", 30.0, 8.0, 3]}
var RELIC_SERIES := [
	["星骸の残響", Color(0.72, 0.45, 1.0), "2:攻撃％+15", "4:星質反応ごとに攻撃％+10（最大3重・10秒）"],
	["生命の星核", Color(0.40, 0.95, 0.55), "2:HP％+20", "4:最大HPの3％を攻撃力に加算"],
	["不屈の星殻", Color(1.0, 0.72, 0.30), "2:防御％+25", "4:防御％合計の半分だけ星質ダメージ％アップ"],
	["星質の渦", Color(0.30, 0.75, 1.0), "2:星質効率+30", "4:反応ダメージ+25％＋反応で星核エネルギー+1"]]
var relics: Array = []  # {id,series,slot,lv,main,subs:[[key,回数]×4],owner(-1=未装備),lock}
var relic_next_id := 1
var relic_dust := 0  # 星骸粉（分解で入手・強化に使う）
var relic_shizuku := 0  # 星核再編の雫（メイン改造アイテム）
var shizuku_granted := 0  # 章クリア配布の付与済み章数（二重配布防止）
var relic_sel_id := -1
var relic_filter_slot := -1  # -1:全部位
var relic_filter_series := -1  # -1:全シリーズ
var relic_sort_mode := 0  # Ver79: 0:シリーズ順(既定) 1:部位順 2:メインステ順 3:レベル順 4:スコア順
var relic_detail_open := false  # Ver79: 選択中遺物の大きい詳細ウインドウ
var relic_shizuku_mode := 0  # 0:通常 1:新メイン選択 2:重複サブの選び直し
var relic_pending_main := ""
var relic_confirm_kind := ""  # Ver85: 使用確認待ち ""/upgrade/shizuku
var relic_confirm_main := ""
var relic_confirm_sub := ""
var echo_stacks := 0  # 星骸の残響4セットの攻撃％スタック
var echo_t := 0.0
var icon_cache := {}

func _relic_by_id(rid: int) -> Dictionary:
	for r in relics:
		if int(r["id"]) == rid: return r
	return {}

func _relic_make(series: int, slot: int, lv := 1, avoid_mains: Array = []) -> Dictionary:
	var pool: Array = []
	for k in RELIC_STAT_KEYS:
		if not avoid_mains.has(k): pool.append(k)
	if pool.is_empty(): pool = RELIC_STAT_KEYS.duplicate()
	var main_key: String = pool[randi() % pool.size()]
	var sub_pool: Array = []
	for k in RELIC_STAT_KEYS:
		if k != main_key: sub_pool.append(k)
	sub_pool.shuffle()
	var subs: Array = []
	for i in 4: subs.append([sub_pool[i], 1])
	for i in maxi(lv - 1, 0):
		var si := randi() % 4
		subs[si][1] = int(subs[si][1]) + 1
	var r := {"id": relic_next_id, "series": clampi(series, 0, 3), "slot": clampi(slot, 0, 4),
		"lv": clampi(lv, 1, 5), "main": main_key, "subs": subs, "owner": -1, "lock": false}
	relic_next_id += 1
	relics.append(r)
	return r

func _relic_value(r: Dictionary, key: String) -> float:
	var v := 0.0
	if str(r["main"]) == key: v += float(RELIC_STATS[key][1])
	for s in r["subs"]:
		if str(s[0]) == key: v += float(RELIC_STATS[key][2]) * int(s[1])
	return v

func _relic_set_counts(i: int) -> Array:
	var counts := [0, 0, 0, 0]
	for r in relics:
		if int(r["owner"]) == i: counts[int(r["series"])] += 1
	return counts

func _relic_stats(i: int) -> Dictionary:
	var st := {}
	for k in RELIC_STAT_KEYS: st[k] = 0.0
	for r in relics:
		if int(r["owner"]) != i: continue
		for k in RELIC_STAT_KEYS: st[k] = float(st[k]) + _relic_value(r, k)
	var counts := _relic_set_counts(i)
	if counts[0] >= 2: st["atk"] = float(st["atk"]) + 15.0
	if counts[1] >= 2: st["hp"] = float(st["hp"]) + 20.0
	if counts[2] >= 2: st["def"] = float(st["def"]) + 25.0
	if counts[3] >= 2: st["react"] = float(st["react"]) + 30.0
	if counts[2] >= 4: st["elemdmg"] = float(st["elemdmg"]) + float(st["def"]) * 0.5
	return st

func _relic_main_count(i: int, key: String, exclude_slot := -1) -> int:
	var n := 0
	for r in relics:
		if int(r["owner"]) == i and str(r["main"]) == key and int(r["slot"]) != exclude_slot: n += 1
	return n

func _relic_equip(i: int, rid: int) -> String:
	var r := _relic_by_id(rid)
	if r.is_empty(): return "遺物が見つからない"
	if int(r["owner"]) == i: return ""
	var key := str(r["main"])
	var cap := int(RELIC_STATS[key][3])
	if _relic_main_count(i, key, int(r["slot"])) >= cap:
		return "メイン「%s」は全身で%d個まで（現在%d個）。同じメインの遺物を外してから装備してね" % [RELIC_STATS[key][0], cap, _relic_main_count(i, key, int(r["slot"]))]
	for o in relics:
		if int(o["owner"]) == i and int(o["slot"]) == int(r["slot"]): o["owner"] = -1
	r["owner"] = i
	return ""

# Ver88: 遺物スコア（全キャラ共通1式。メインは数えず、サブの伸び回数×重み×10。
# 会心系・攻撃％・付着効率以外は半分以下。理論値上限は部位約92・合計約460）
func _relic_score(r: Dictionary) -> float:
	var w := {"hp": 0.4, "atk": 1.0, "def": 0.4, "crit": 1.2, "critdmg": 1.2, "react": 0.5,
		"elemdmg": 0.5, "skill": 0.5, "charge": 0.4, "attach": 1.0}
	var sc := 0.0
	for sub in r["subs"]: sc += float(int(sub[1])) * float(w[str(sub[0])]) * 10.0
	return sc

func _relic_rank(sc: float) -> String:  # Ver88: 部位ランク（そこそこ頑張ってもAに届かない基準）
	return "S" if sc >= 85.0 else ("A" if sc >= 78.0 else ("B" if sc >= 68.0 else "C"))

func _relic_total_score(i: int) -> float:  # Ver88: 装備中5部位の合計
	var t := 0.0
	for r in relics:
		if int(r["owner"]) == i: t += _relic_score(r)
	return t

func _relic_total_rank(t: float) -> String:  # Ver88: トータルランク
	return "S" if t >= 425.0 else ("A" if t >= 390.0 else ("B" if t >= 340.0 else "C"))

func _relic_subs_text(r: Dictionary) -> String:
	var parts: Array = []
	for s in r["subs"]:
		parts.append("%s+%.0f" % [RELIC_STATS[str(s[0])][0], float(RELIC_STATS[str(s[0])][2]) * int(s[1])])
	return "／".join(parts)

var RELIC_SHORT := {"hp": "HP", "atk": "攻撃", "def": "防御", "crit": "会心率", "critdmg": "会心ダメ",
	"react": "星質効率", "elemdmg": "星質ダメ", "skill": "スキル", "charge": "充填", "attach": "付着"}
func _relic_text(r: Dictionary) -> String:
	var own = "未装備" if int(r["owner"]) < 0 else party[int(r["owner"])]["name"] + "装備"
	var subs: Array = []
	for sub in r["subs"]:
		subs.append("%s+%.0f" % [RELIC_SHORT[str(sub[0])], float(RELIC_STATS[str(sub[0])][2]) * int(sub[1])])
	return "%s・%s Lv%d %s+%.0f｜%s｜%s%s" % [RELIC_SERIES[int(r["series"])][0], RELIC_SLOTS[int(r["slot"])],
		int(r["lv"]), RELIC_SHORT[str(r["main"])], float(RELIC_STATS[str(r["main"])][1]),
		"／".join(subs), own, " [ロック]" if bool(r["lock"]) else ""]

# Ver79: 詳細は左端揃えの構造表記（名称／セット効果／メインステ／サブステ）
func _relic_detail_text(r: Dictionary) -> String:
	var ser: Array = RELIC_SERIES[int(r["series"])]
	var lines: Array = []
	lines.append("遺物の名称")
	lines.append("%s・%s Lv%d%s" % [ser[0], RELIC_SLOTS[int(r["slot"])], int(r["lv"]), "（ロック中）" if bool(r["lock"]) else ""])
	lines.append("セット効果")
	lines.append("2セット：%s" % str(ser[2]).substr(2))
	lines.append("4セット：%s" % str(ser[3]).substr(2))
	lines.append("メインステ")
	lines.append("%s+%.0f（装備上限%d個）" % [RELIC_STATS[str(r["main"])][0], float(RELIC_STATS[str(r["main"])][1]), int(RELIC_STATS[str(r["main"])][3])])
	lines.append("サブステ")
	for i in r["subs"].size():
		var sub: Array = r["subs"][i]
		lines.append("%d. %s+%.0f" % [i + 1, RELIC_STATS[str(sub[0])][0], float(RELIC_STATS[str(sub[0])][2]) * int(sub[1])])
	lines.append("装備状態：%s" % ("未装備" if int(r["owner"]) < 0 else party[int(r["owner"])]["name"] + "が装備中"))
	return "\n".join(lines)

# Ver83: 詳細は見出し＋本文のセクションで返す（見出しを大きく色付き帯で強調するため）
func _relic_detail_sections(r: Dictionary) -> Array:
	var ser: Array = RELIC_SERIES[int(r["series"])]
	var sub_lines: Array = []
	for i in r["subs"].size():
		var sub: Array = r["subs"][i]
		sub_lines.append("%d. %s+%.0f" % [i + 1, RELIC_STATS[str(sub[0])][0], float(RELIC_STATS[str(sub[0])][2]) * int(sub[1])])
	return [
		["遺物の名称", ["%s・%s Lv%d%s" % [ser[0], RELIC_SLOTS[int(r["slot"])], int(r["lv"]), "（ロック中）" if bool(r["lock"]) else ""]]],
		["セット効果", ["2セット：%s" % str(ser[2]).substr(2), "4セット：%s" % str(ser[3]).substr(2)]],
		["メインステ", ["%s+%.0f（装備上限%d個）" % [RELIC_STATS[str(r["main"])][0], float(RELIC_STATS[str(r["main"])][1]), int(RELIC_STATS[str(r["main"])][3])]]],
		["サブステ", sub_lines],
		["装備状態", ["未装備" if int(r["owner"]) < 0 else party[int(r["owner"])]["name"] + "が装備中", "スコア %.1f（ランク %s）" % [_relic_score(r), _relic_rank(_relic_score(r))]]]]

# Ver79: 所持遺物の並び替え（既定はシリーズ順で色がまとまる）
func _relic_sort_shown(shown: Array) -> void:
	shown.sort_custom(func(a, b):
		if relic_sort_mode == 1:
			if int(a["slot"]) != int(b["slot"]): return int(a["slot"]) < int(b["slot"])
			if int(a["series"]) != int(b["series"]): return int(a["series"]) < int(b["series"])
		elif relic_sort_mode == 2:
			var ma := RELIC_STAT_KEYS.find(str(a["main"])); var mb := RELIC_STAT_KEYS.find(str(b["main"]))
			if ma != mb: return ma < mb
			if int(a["series"]) != int(b["series"]): return int(a["series"]) < int(b["series"])
			if int(a["slot"]) != int(b["slot"]): return int(a["slot"]) < int(b["slot"])
		elif relic_sort_mode == 3:
			if int(a["lv"]) != int(b["lv"]): return int(a["lv"]) > int(b["lv"])
		elif relic_sort_mode == 4:
			return _relic_score(a) > _relic_score(b)
		else:
			if int(a["series"]) != int(b["series"]): return int(a["series"]) < int(b["series"])
			if int(a["slot"]) != int(b["slot"]): return int(a["slot"]) < int(b["slot"])
		if int(a["lv"]) != int(b["lv"]): return int(a["lv"]) > int(b["lv"])
		return _relic_score(a) > _relic_score(b))

func _relic_upgrade_cost(lv: int) -> int:
	return [0, 2, 3, 4, 6, 0][clampi(lv, 0, 5)]

func _relic_drop(count: int, fav_series: Array, fav_slots: Array) -> Array:
	var got: Array = []
	for n in count:
		var series := randi() % 4
		if not fav_series.is_empty() and randf() < 0.7: series = int(fav_series[randi() % fav_series.size()])
		var slot := randi() % 5
		if not fav_slots.is_empty() and randf() < 0.6: slot = int(fav_slots[randi() % fav_slots.size()])
		var r := _relic_make(series, slot, 1)
		got.append("%s・%s（メイン%s）" % [RELIC_SERIES[series][0], RELIC_SLOTS[slot], RELIC_STATS[str(r["main"])][0]])
	return got

func _relic_on_reaction() -> void:
	# 星骸の残響4セット: 反応で攻撃％スタック／星質の渦4セット: 星核エネルギー小回復
	var counts := _relic_set_counts(party_idx)
	if counts[0] >= 4:
		echo_stacks = mini(echo_stacks + 1, 3); echo_t = 10.0
	if counts[3] >= 4:
		star_energy = clampi(star_energy + 1, 0, ENERGY_MAX)

func _relic_reaction_mult() -> float:
	var st := _relic_stats(party_idx)
	var m := 2.0 * (1.0 + float(st["react"]) / 100.0)
	if _relic_set_counts(party_idx)[3] >= 4: m *= 1.25
	return m

func eff_max_hp() -> float:
	return max_hp * (1.0 + float(_relic_stats(party_idx)["hp"]) / 100.0)

func _check_shizuku_grant(announce := false) -> void:
	var cleared := 0
	for th in [5, 10, 14, 18, 21, 26]:  # Ver82: v1.5クリアでも雫1個
		if story_state >= th: cleared += 1
	if cleared > shizuku_granted:
		var diff := cleared - shizuku_granted
		shizuku_granted = cleared
		relic_shizuku += diff
		if announce:
			show_msg("星核再編の雫を%d個入手！（章クリア報酬・装備画面の遺物タブでメイン改造に使える）" % diff)
			_play_se(1568.0, 0.5, 0.16)
			if player: _burst(player.position + Vector3(0, 2, 0), Color(0.55, 0.9, 1.0), 70)

func _ensure_starter_relics() -> void:
	if not relics.is_empty(): return
	for i in party.size():
		var avoid: Array = []
		for slot in 5:
			var r := _relic_make((i + slot) % 4, slot, 1, avoid)
			r["owner"] = i
			if _relic_main_count(i, str(r["main"])) >= int(RELIC_STATS[str(r["main"])][3]):
				avoid.append(str(r["main"]))
	relic_dust = maxi(relic_dust, 10)

func _load_relics(data: Dictionary) -> bool:
	# 旧セーブ（強化Lvのみ）からの移行はtrueを返し、呼び出し側で即保存して固定する
	relic_dust = int(data.get("relic_dust", 0))
	relic_shizuku = int(data.get("relic_shizuku", 0))
	shizuku_granted = int(data.get("shizuku_granted", 0))
	if data.has("relics"):
		relics = []
		var used := {}
		var max_id := 0
		for raw in data["relics"]:
			if typeof(raw) != TYPE_DICTIONARY: continue
			var main_key := str(raw.get("main", "atk"))
			if not RELIC_STATS.has(main_key): main_key = "atk"
			var subs: Array = []
			var seen := {main_key: true}
			for s in raw.get("subs", []):
				if typeof(s) != TYPE_ARRAY or s.size() < 2: continue
				var sk := str(s[0])
				if not RELIC_STATS.has(sk) or seen.has(sk): continue
				seen[sk] = true
				subs.append([sk, clampi(int(s[1]), 1, 5)])
			for k in RELIC_STAT_KEYS:
				if subs.size() >= 4: break
				if not seen.has(k): seen[k] = true; subs.append([k, 1])
			var owner := clampi(int(raw.get("owner", -1)), -1, 6)
			var slot := clampi(int(raw.get("slot", 0)), 0, 4)
			if owner >= 0:
				var uk := "%d_%d" % [owner, slot]
				if used.has(uk): owner = -1
				else: used[uk] = true
			var rid := int(raw.get("id", max_id + 1))
			max_id = maxi(max_id, rid)
			relics.append({"id": rid, "series": clampi(int(raw.get("series", 0)), 0, 3), "slot": slot,
				"lv": clampi(int(raw.get("lv", 1)), 1, 5), "main": main_key, "subs": subs,
				"owner": owner, "lock": bool(raw.get("lock", false))})
		relic_next_id = maxi(int(data.get("relic_next_id", max_id + 1)), max_id + 1)
		_check_shizuku_grant(false)
		return false
	# 移行: 旧・部位強化Lvを遺物個体へ変換（LvはLv/5で圧縮、余りは星骸粉で補償）
	relics = []
	var dust_gain := 10
	for i in party.size():
		var avoid: Array = []
		for slot in 5:
			var old_lv := int(growth[i]["arti"][slot]) if growth.size() > i else 0
			var lv := clampi(1 + old_lv / 5, 1, 5)
			dust_gain += old_lv * 2
			var r := _relic_make((i + slot) % 4, slot, lv, avoid)
			r["owner"] = i
			if _relic_main_count(i, str(r["main"])) >= int(RELIC_STATS[str(r["main"])][3]):
				avoid.append(str(r["main"]))
	relic_dust += dust_gain
	_check_shizuku_grant(false)
	return true

# Ver76: アイテム簡易イラスト（main.gd内生成＝パッチ配信でも届く。シリーズ色×部位の形で見分けられる）
func _img_circle(img: Image, cx: float, cy: float, rad: float, c: Color) -> void:
	for y in range(int(cy - rad), int(cy + rad) + 1):
		for x in range(int(cx - rad), int(cx + rad) + 1):
			if x < 0 or y < 0 or x >= 96 or y >= 96: continue
			if Vector2(x - cx, y - cy).length() <= rad: img.set_pixel(x, y, c)

func _img_ring(img: Image, cx: float, cy: float, rad: float, wdt: float, c: Color) -> void:
	for y in range(int(cy - rad - wdt), int(cy + rad + wdt) + 1):
		for x in range(int(cx - rad - wdt), int(cx + rad + wdt) + 1):
			if x < 0 or y < 0 or x >= 96 or y >= 96: continue
			if absf(Vector2(x - cx, y - cy).length() - rad) <= wdt: img.set_pixel(x, y, c)

func _img_line(img: Image, a: Vector2, b: Vector2, wdt: float, c: Color) -> void:
	var steps := int(a.distance_to(b)) + 1
	for i in steps + 1:
		var p := a.lerp(b, float(i) / maxf(steps, 1.0))
		_img_circle(img, p.x, p.y, wdt, c)

func _img_rect(img: Image, x0: int, y0: int, x1: int, y1: int, c: Color) -> void:
	for y in range(maxi(y0, 0), mini(y1, 95) + 1):
		for x in range(maxi(x0, 0), mini(x1, 95) + 1):
			img.set_pixel(x, y, c)

func _img_diamond(img: Image, cx: float, cy: float, rad: float, c: Color) -> void:
	for y in range(int(cy - rad), int(cy + rad) + 1):
		for x in range(int(cx - rad), int(cx + rad) + 1):
			if x < 0 or y < 0 or x >= 96 or y >= 96: continue
			if absf(x - cx) + absf(y - cy) <= rad: img.set_pixel(x, y, c)

func _icon_tex(kind: String, col: Color, sub := 0) -> Texture2D:
	var key := kind + "_" + str(sub) + "_" + col.to_html()
	if icon_cache.has(key): return icon_cache[key]
	var img := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.10, 0.12, 0.26, 1.0))
	_img_rect(img, 0, 0, 95, 5, col); _img_rect(img, 0, 90, 95, 95, col)
	_img_rect(img, 0, 0, 5, 95, col); _img_rect(img, 90, 0, 95, 95, col)
	for i in 14:  # 星屑の背景
		_img_circle(img, 12.0 + float((i * 37) % 72), 12.0 + float((i * 53) % 72), 1.6, Color(1, 1, 1, 0.55))
	var lite := col.lightened(0.45)
	match kind:
		"relic":
			if sub == 0:  # 核
				_img_ring(img, 48, 48, 26, 4, col); _img_circle(img, 48, 48, 17, lite); _img_circle(img, 42, 42, 6, Color.WHITE)
			elif sub == 1:  # 環
				_img_ring(img, 48, 48, 25, 8, col); _img_circle(img, 48, 23, 7, lite); _img_circle(img, 48, 48, 5, Color.WHITE)
			elif sub == 2:  # 塵
				for p in [Vector2(34, 58), Vector2(50, 40), Vector2(64, 60), Vector2(44, 68), Vector2(62, 34)]:
					_img_diamond(img, p.x, p.y, 11, col); _img_diamond(img, p.x - 3, p.y - 3, 4, Color.WHITE)
			elif sub == 3:  # 渦
				for i in 46:
					var t := float(i) / 45.0
					var ang := t * TAU * 2.2
					var rr := 5.0 + t * 27.0
					_img_circle(img, 48 + cos(ang) * rr, 48 + sin(ang) * rr, 4.5 - t * 1.5, lite if i % 3 == 0 else col)
			else:  # コロナ
				for i in 12:
					var ang2 := TAU * float(i) / 12.0
					_img_line(img, Vector2(48, 48) + Vector2(cos(ang2), sin(ang2)) * 17.0,
						Vector2(48, 48) + Vector2(cos(ang2), sin(ang2)) * 33.0, 3.2, col)
				_img_circle(img, 48, 48, 16, lite); _img_circle(img, 43, 43, 5, Color.WHITE)
		"sword":
			_img_line(img, Vector2(28, 68), Vector2(68, 28), 6, Color(0.85, 0.90, 1.0))
			_img_line(img, Vector2(68, 28), Vector2(76, 20), 3, Color.WHITE)
			_img_line(img, Vector2(24, 58), Vector2(38, 72), 5, col)
			_img_line(img, Vector2(28, 68), Vector2(20, 76), 5, Color(0.45, 0.30, 0.18))
		"gun":
			_img_rect(img, 22, 36, 72, 48, Color(0.35, 0.38, 0.48)); _img_rect(img, 62, 32, 76, 42, col)
			_img_line(img, Vector2(34, 48), Vector2(28, 72), 7, Color(0.45, 0.30, 0.18))
			_img_circle(img, 48, 42, 5, lite)
		"staff":
			_img_line(img, Vector2(38, 78), Vector2(58, 34), 5, Color(0.50, 0.36, 0.22))
			_img_diamond(img, 62, 26, 15, col); _img_diamond(img, 57, 21, 5, Color.WHITE)
		"spear":
			_img_line(img, Vector2(26, 74), Vector2(62, 38), 5, Color(0.50, 0.36, 0.22))
			_img_diamond(img, 70, 28, 14, Color(0.85, 0.90, 1.0)); _img_circle(img, 58, 42, 5, col)
		"bow":
			for i in 33:
				var t2 := float(i) / 32.0
				var ang3 := lerpf(-1.25, 1.25, t2)
				_img_circle(img, 34 + cos(ang3) * 34.0, 48 + sin(ang3) * 34.0, 4.0, Color(0.55, 0.38, 0.22))
			_img_line(img, Vector2(45, 15), Vector2(45, 81), 1.8, Color.WHITE)
			_img_line(img, Vector2(24, 48), Vector2(72, 48), 3.5, col)
		"book":
			_img_rect(img, 26, 22, 70, 74, col); _img_rect(img, 32, 28, 64, 68, Color(0.96, 0.93, 0.84))
			_img_diamond(img, 48, 44, 9, col); _img_rect(img, 36, 58, 60, 62, col)
		"dagger":
			_img_line(img, Vector2(34, 62), Vector2(66, 30), 5, Color(0.85, 0.90, 1.0))
			_img_line(img, Vector2(28, 54), Vector2(42, 68), 5, col)
			_img_line(img, Vector2(34, 62), Vector2(26, 72), 5, Color(0.45, 0.30, 0.18))
		"costume":
			_img_rect(img, 34, 34, 62, 76, col)
			_img_line(img, Vector2(34, 38), Vector2(20, 56), 8, col); _img_line(img, Vector2(62, 38), Vector2(76, 56), 8, col)
			_img_rect(img, 34, 28, 62, 38, lite); _img_diamond(img, 48, 54, 8, Color.WHITE)
		"gem":
			_img_diamond(img, 48, 48, 27, col); _img_diamond(img, 40, 40, 9, Color.WHITE)
		"energy":
			_img_circle(img, 48, 48, 24, col); _img_ring(img, 48, 48, 31, 3.5, lite); _img_circle(img, 40, 40, 7, Color.WHITE)
		"potion":
			_img_circle(img, 48, 58, 21, col); _img_rect(img, 42, 24, 54, 42, Color(0.75, 0.85, 0.95))
			_img_rect(img, 40, 18, 56, 26, Color(0.55, 0.38, 0.22)); _img_circle(img, 41, 52, 6, Color.WHITE)
		"page":
			_img_rect(img, 28, 18, 68, 78, Color(0.96, 0.93, 0.84)); _img_rect(img, 28, 18, 36, 78, col)
			for i in 4: _img_rect(img, 42, 32 + i * 11, 62, 36 + i * 11, Color(0.45, 0.50, 0.65))
		"ore":
			_img_circle(img, 40, 58, 20, Color(0.42, 0.45, 0.55)); _img_circle(img, 60, 46, 16, Color(0.52, 0.55, 0.65))
			_img_diamond(img, 52, 40, 10, col); _img_diamond(img, 36, 62, 7, lite)
		"shard":
			_img_diamond(img, 48, 46, 26, col); _img_line(img, Vector2(48, 22), Vector2(48, 72), 3, Color.WHITE)
			_img_line(img, Vector2(28, 46), Vector2(68, 46), 3, lite)
		"talent":
			_img_rect(img, 24, 26, 72, 72, col); _img_rect(img, 30, 32, 66, 66, Color(0.14, 0.16, 0.34))
			_img_circle(img, 48, 49, 10, lite); _img_ring(img, 48, 49, 15, 2.5, Color.WHITE)
		"apple":
			_img_circle(img, 48, 56, 23, Color(0.92, 0.25, 0.28)); _img_line(img, Vector2(48, 36), Vector2(52, 24), 4, Color(0.45, 0.30, 0.18))
			_img_circle(img, 62, 28, 8, Color(0.35, 0.85, 0.40)); _img_circle(img, 39, 48, 6, Color(1, 1, 1, 0.8))
		"meal":
			_img_circle(img, 48, 54, 22, Color(0.85, 0.45, 0.20)); _img_circle(img, 48, 54, 14, Color(0.95, 0.62, 0.28))
			_img_line(img, Vector2(48, 34), Vector2(54, 22), 4, Color(0.45, 0.30, 0.18))
		"dust":
			for p in [Vector2(32, 64), Vector2(48, 52), Vector2(64, 64), Vector2(40, 72), Vector2(58, 74), Vector2(48, 36)]:
				_img_circle(img, p.x, p.y, 7, col)
			_img_diamond(img, 48, 30, 8, Color.WHITE)
		"shizuku":
			for i in 25:
				var t3 := float(i) / 24.0
				_img_circle(img, 48, 24.0 + t3 * 34.0, 3.0 + t3 * 15.0, col)
			_img_circle(img, 41, 58, 6, Color.WHITE); _img_diamond(img, 66, 30, 7, lite)
		_:
			_img_diamond(img, 48, 48, 24, col)
	var tex := ImageTexture.create_from_image(img)
	icon_cache[key] = tex
	return tex

func _weapon_icon(w: Dictionary) -> Texture2D:
	var nm := str(w["name"])
	var kind := "sword"
	if "双銃" in nm: kind = "gun"
	elif "杖" in nm: kind = "staff"
	elif "槍" in nm: kind = "spear"
	elif "弓" in nm: kind = "bow"
	elif "書" in nm: kind = "book"
	elif "短剣" in nm: kind = "dagger"
	var col: Color = {"UR": Color(1.0, 0.62, 0.25), "SSR": Color(0.85, 0.45, 1.0),
		"SR": Color(0.40, 0.70, 1.0), "R": Color(0.55, 0.85, 0.60)}.get(str(w["rare"]), Color.WHITE)
	return _icon_tex(kind, col)


func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	# Ver63: トゥーン第二段階。色を少しだけ鮮やかにし、暗い色は僅かに持ち上げて
	# 影の段階でも色が死なないイラスト調にする（全キャラ・全オブジェクト共通）
	var graded := Color.from_hsv(c.h, clampf(c.s * 1.17, 0.0, 1.0), clampf(c.v * 0.94 + 0.02, 0.0, 1.0), c.a)  # Ver68: 白い髪・衣装の白飛びを抑える
	m.albedo_color = graded
	# Ver62: ポリゴン感低減の第一段階。明暗を段階化するトゥーン陰影にして
	# キャラ・敵・建物・自然物のイラスト感を上げる（描画負荷はほぼ増えない。
	# 透明・発光・無陰影の上書きは従来通り各所で効く）
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_TOON
	m.roughness = 0.92
	return m

# Ver62: アウトライン（輪郭線）。裏面を法線方向へ少し膨らませて描く定番方式で、
# 共有マテリアル2種だけを使う。キャラ・敵・他プレイヤーの主要パーツにだけ付け、
# 全オブジェクトには付けない（古いiPhoneでも軽い範囲を守る）
var _outline_mats := {}
func _outline_material(amount: float, base: Color) -> StandardMaterial3D:
	# Ver63: 線の色はパーツ色を濃くした色に紫紺を混ぜた「色付きの線」にする
	# （一律の黒線よりイラストの線画に近づく。色は粗く丸めて共有マテリアル数を抑える）
	var dark_amt: float = 0.74 if base.v > 0.82 else (0.64 if base.v > 0.62 else 0.56)  # Ver68: 明るい色ほど線を濃くして背景に溶けないようにする
	var line: Color = base.darkened(dark_amt).lerp(Color(0.13, 0.10, 0.20), 0.42 if base.v > 0.82 else 0.38)
	var key := "%s|%.2f|%.1f,%.1f,%.1f" % [str(amount), amount, line.r, line.g, line.b]
	if _outline_mats.has(key): return _outline_mats[key]
	var om := StandardMaterial3D.new()
	om.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	om.albedo_color = line
	om.cull_mode = BaseMaterial3D.CULL_FRONT
	om.grow = true; om.grow_amount = amount  # Godot 4.8ではプロパティ名は grow（grow_enabledではない）
	_outline_mats[key] = om
	return om

func _add_outline(mi: MeshInstance3D, amount := 0.016) -> void:
	if not mi.mesh: return
	var m := mi.material_override as StandardMaterial3D
	if not m or m.next_pass: return
	if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or m.albedo_color.a < 0.99: return
	var sz: Vector3 = mi.mesh.get_aabb().size * mi.scale.abs()
	var part_max := maxf(sz.x, maxf(sz.y, sz.z))
	if part_max < 0.22:
		# Ver63: 目・頬・ハイライト等の小さい顔パーツは無陰影の平たい色にして
		# 顔が陰で沈まないイラスト調にする（線は潰れるので付けない）
		if not m.emission_enabled: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		return
	# 輪郭の内側にほんのり光の縁（リム）を足して立体感を残す
	m.rim_enabled = true; m.rim = 0.38; m.rim_tint = 0.70  # Ver63: リムを少し強く
	# Ver63: 線の太さはパーツの大きさに合わせる（大きい胴は太く、小さい耳・手は細く）
	var width: float = clampf(0.010 + part_max * 0.0095, 0.012, 0.026) * (amount / 0.016)  # Ver68: 線を僅かに太く
	m.next_pass = _outline_material(snappedf(width, 0.002), m.albedo_color)

func _outline_tree(root_node: Node, amount := 0.016) -> void:
	for ch in root_node.get_children():
		if ch is MeshInstance3D: _add_outline(ch, amount)
		_outline_tree(ch, amount)

func box(parent: Node, pos: Vector3, size: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = size
	mi.mesh = b; mi.material_override = mat(c); mi.position = pos; parent.add_child(mi); return mi

# Ver35: BGM（フリー素材CC0。フィールド=壮大なオーケストラ／町=港町風。エリア判定でフェード切替、控えめ音量）
# フィールド: "A Legend Will Rise (Orchestral)" by CodeManu (OpenGameArt, CC0)
# 町: "Town Theme RPG" by cynicmusic (OpenGameArt, CC0)
var bgm_field: AudioStreamPlayer
var bgm_town: AudioStreamPlayer
var bgm_in_town := true
var bgm_check_t := 0.0
var BGM_VOL := -9.0  # Ver42: 設定画面で変更できる
var bgm_fade_tween: Tween  # Ver43: フェード競合で無音化しないよう管理
# Ver45: パッチ資産パック。main.gdパッチだけでは届かなかったBGM・フォント・フルボイス音声を、
# 追加ファイル（base64）を分割ダウンロードして user://patch_* へ保存し、次回以降そちらを優先する。
# 失敗しても内蔵資産で遊べ、次回起動で再試行する。検証（最小サイズ）を通らないものは保存しない。
const ASSET_PACK_VER := 88  # Ver88: キャラカード絵7枚を追加
const FONT_PARTS := 4  # Ver81: 全文字フォントは大きいのでbase64を4分割して届ける
const ASSET_BASE := "https://raw.githubusercontent.com/mist1214/mistkuronikul/main/openworld/assets/"
var asset_queue: Array = []
var asset_http: HTTPRequest
var asset_current := ""
var asset_part := 0
var asset_b64_buf := ""
func _asset_min_size(nm: String) -> int:
	return {"bgm_field.mp3": 100000, "bgm_town.mp3": 100000, "font_jp.ttf": 100000, "story_voice.json": 100000, "grass_ground.jpg": 20000, "face_patches.json": 100000}.get(nm, 1000)
func _ensure_patch_assets() -> void:
	var cur := 0
	if FileAccess.file_exists("user://asset_pack_version.txt"):
		cur = int(FileAccess.get_file_as_string("user://asset_pack_version.txt"))
	if cur >= ASSET_PACK_VER: return
	# Ver53: 取得済みの端末は新規分だけ取得する（フォント更新が届かない問題を修正）
	if cur >= 81: asset_queue = ["card_0.jpg", "card_1.jpg", "card_2.jpg", "card_3.jpg", "card_4.jpg", "card_5.jpg", "card_6.jpg"]  # Ver88: 取得済み端末はカード絵だけ
	elif cur >= 50: asset_queue = ["font_jp.ttf", "face_patches.json", "card_0.jpg", "card_1.jpg", "card_2.jpg", "card_3.jpg", "card_4.jpg", "card_5.jpg", "card_6.jpg"]
	elif cur >= 45: asset_queue = ["grass_ground.jpg", "font_jp.ttf", "face_patches.json", "card_0.jpg", "card_1.jpg", "card_2.jpg", "card_3.jpg", "card_4.jpg", "card_5.jpg", "card_6.jpg"]  # Ver91: 45〜49の端末にもカード絵を届ける
	else: asset_queue = ["bgm_field.mp3", "bgm_town.mp3", "font_jp.ttf", "story_voice.json", "grass_ground.jpg", "face_patches.json", "card_0.jpg", "card_1.jpg", "card_2.jpg", "card_3.jpg", "card_4.jpg", "card_5.jpg", "card_6.jpg"]
	asset_http = HTTPRequest.new(); asset_http.timeout = 30.0; add_child(asset_http)
	asset_http.request_completed.connect(_on_asset_done)
	_next_asset()
func _next_asset() -> void:
	if asset_queue.is_empty():
		var f := FileAccess.open("user://asset_pack_version.txt", FileAccess.WRITE)
		if f: f.store_string(str(ASSET_PACK_VER)); f.close()
		return
	asset_current = str(asset_queue.pop_front())
	asset_part = 1 if asset_current == "font_jp.ttf" else 0
	asset_b64_buf = ""
	var suffix := ".b64.part1" if asset_part > 0 else ".b64"
	var err := asset_http.request(ASSET_BASE + asset_current + suffix + "?t=" + str(int(Time.get_unix_time_from_system())))
	if err != OK: asset_queue.clear()  # 通信不可なら今回は諦め、次回起動で再試行
func _on_asset_done(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		asset_queue.clear(); return
	if asset_current == "font_jp.ttf" and asset_part >= 1 and asset_part < FONT_PARTS:
		asset_b64_buf += body.get_string_from_utf8().strip_edges()
		asset_part += 1
		var err2 := asset_http.request(ASSET_BASE + asset_current + ".b64.part" + str(asset_part) + "?t=" + str(int(Time.get_unix_time_from_system())))
		if err2 != OK: asset_queue.clear()
		return
	var b64txt := body.get_string_from_utf8().strip_edges()
	if asset_current == "font_jp.ttf" and asset_part >= FONT_PARTS: b64txt = asset_b64_buf + b64txt
	asset_part = 0; asset_b64_buf = ""
	var raw := Marshalls.base64_to_raw(b64txt)
	if raw.size() < _asset_min_size(asset_current):
		asset_queue.clear(); return  # 壊れた資産は保存せず、次回再試行
	var tmp := "user://patch_" + asset_current + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if not f: asset_queue.clear(); return
	f.store_buffer(raw); f.close()
	DirAccess.rename_absolute(tmp, "user://patch_" + asset_current)
	if asset_current.begins_with("bgm_") and (not bgm_field or not bgm_field.stream or not bgm_town or not bgm_town.stream):
		if bgm_field: bgm_field.queue_free(); bgm_field = null
		if bgm_town: bgm_town.queue_free(); bgm_town = null
		_start_bgm(); _apply_bgm_volume()  # パッチBGMが届いたら無音状態から復帰
	if asset_current == "story_voice.json": story_voice_data.clear(); story_voice_cache.clear()
	if asset_current == "face_patches.json":  # Ver67: パッチが届いたら今のキャラへ即反映
		face_patch_cache.clear(); face_patch_bundle.clear()
		if player and build_root: _build_visual(party_idx); _add_weapon_visual(party_idx)
	_next_asset()
func _load_patch_font() -> Font:
	if FileAccess.file_exists("user://patch_font_jp.ttf"):
		var ff := FontFile.new()
		ff.data = FileAccess.get_file_as_bytes("user://patch_font_jp.ttf")
		if ff.data.size() >= 100000: return ff
	return load("res://font_jp.ttf")
func _start_bgm() -> void:
	if bgm_town and bgm_field and bgm_town.stream and bgm_field.stream: return  # Ver43: 二重起動しない
	for spec in [["bgm_field.mp3", false], ["bgm_town.mp3", true]]:
		var p := AudioStreamPlayer.new()
		var stream: AudioStreamMP3 = null
		if FileAccess.file_exists("user://patch_" + spec[0]):
			stream = AudioStreamMP3.new()
			stream.data = FileAccess.get_file_as_bytes("user://patch_" + spec[0])
			if stream.data.size() < 100000: stream = null
		if not stream: stream = load("res://" + spec[0])
		if stream:
			stream.loop = true
		p.stream = stream
		p.process_mode = Node.PROCESS_MODE_ALWAYS  # Ver43: 一時停止系でも止まらない
		p.volume_db = BGM_VOL if spec[1] else -60.0
		add_child(p); p.play()
		# Ver43: ループが効かず曲が終わっても自動で再開する（BGM消失対策）
		p.finished.connect(func(): if is_instance_valid(p) and p.stream: p.play())
		if spec[1]: bgm_town = p
		else: bgm_field = p
func _apply_bgm_volume() -> void:
	BGM_VOL = [-16.0, -9.0, -4.0][clampi(bgm_vol_idx, 0, 2)]
	if bgm_fade_tween and bgm_fade_tween.is_valid(): bgm_fade_tween.kill()  # Ver43: 古いフェードが音量を上書きしない
	if bgm_town: bgm_town.volume_db = BGM_VOL if bgm_in_town else -60.0
	if bgm_field: bgm_field.volume_db = -60.0 if bgm_in_town else BGM_VOL

func _on_joy_connection_changed(device: int, connected: bool) -> void:  # Ver60
	if connected:
		show_msg("コントローラー接続：" + Input.get_joy_name(device) + "（左スティック移動・右スティックカメラ・Aジャンプ/決定・" + ("Y攻撃・Xスキル" if _pad_swapped() else "X攻撃・Yスキル") + "・B調べる/戻る・STARTメニュー。メニューは十字キー/左スティックで選びA決定・B戻る・LB/RBタブ切替。A/Bが逆なら設定の「コントローラーA/B」で入れ替え、割り当ては設定の「キーコンフィグ」で自由に変更可）")
	else:
		show_msg("コントローラーが切断されました")

func _show_pad_guide() -> void:  # Ver60: 起動時に接続済みの場合の案内
	var pads := Input.get_connected_joypads()
	if pads.size() > 0:
		show_msg("コントローラー接続中：" + Input.get_joy_name(pads[0]) + "（Aジャンプ/決定・" + ("Y攻撃・Xスキル" if _pad_swapped() else "X攻撃・Yスキル") + "・B調べる/戻る・STARTメニュー。メニューは十字キー/左スティックで選びA決定・B戻る）")

func _apply_quality() -> void:  # Ver43: 画質オプション（軽量=影なしで古い端末でも軽く）
	if sun: sun.shadow_enabled = quality_idx == 1
	if env_ref: env_ref.glow_enabled = quality_idx == 1  # Ver50: 軽量ではグローも切る

func _update_bgm(delta: float) -> void:
	if not bgm_town or not player: return
	bgm_check_t -= delta
	if bgm_check_t > 0.0: return
	bgm_check_t = 0.5
	# Ver43: BGM消失の見張り（止まっていたら再開。音量は現在エリアに合わせ直す）
	for bp in [bgm_town, bgm_field]:
		if bp and bp.stream and not bp.playing: bp.play()
	var d := 9999.0  # Ver42: 村と星見の里の両方で町BGM
	for tc4 in town_centers: d = minf(d, Vector2(player.position.x - tc4.x, player.position.z - tc4.z).length())
	var in_town := d < 30.0 if bgm_in_town else d < 24.0  # ヒステリシス付き町判定（中心から24m以内で町、30m超でフィールド）
	if in_town == bgm_in_town: return
	bgm_in_town = in_town
	if bgm_fade_tween and bgm_fade_tween.is_valid(): bgm_fade_tween.kill()
	bgm_fade_tween = create_tween(); bgm_fade_tween.set_parallel(true)
	bgm_fade_tween.tween_property(bgm_town, "volume_db", BGM_VOL if in_town else -60.0, 2.0)
	if bgm_field: bgm_fade_tween.tween_property(bgm_field, "volume_db", -60.0 if in_town else BGM_VOL, 2.0)

# Ver57: 地形の起伏（第一段階）。緩やかな丘と窪地を付け、村・星見の里・池・施設・道の周りは
# 平らに保つ（施設配置・移動・セーブ互換を壊さない）。高さはこの関数が正で、描画メッシュと
# 当たり判定と配置物の高さは全てここに合わせる
func _terrain_h(x: float, z: float) -> float:
	var h := 2.2 * sin(x * 0.021 + 1.3) * cos(z * 0.017 - 0.6)
	h += 1.4 * sin(x * 0.045 - 0.4) * sin(z * 0.038 + 1.1)
	h += 0.6 * sin((x + z) * 0.07)
	h = h * 0.85 + 0.7
	var f := 1.0
	# 施設・町の周りは平坦化（内側は完全に平ら、外側へ滑らかに起伏へ移る）
	for zone in [[0.0, 0.0, 34.0, 58.0], [112.0, 58.0, 32.0, 54.0], [pond_pos.x, pond_pos.z, 26.0, 44.0],
			[portal_pos.x, portal_pos.z, 24.0, 42.0], [ruins_pos.x, ruins_pos.z, 20.0, 38.0],
			[tower_pos.x, tower_pos.z, 16.0, 34.0], [boss_pos.x, boss_pos.z, 34.0, 54.0],
			[cliff_pos.x, cliff_pos.z, 20.0, 38.0], [warp_pos.x, warp_pos.z, 14.0, 30.0],
			[36.0, -30.0, 12.0, 28.0]]:
		var zd := Vector2(x - zone[0], z - zone[1]).length()
		f *= smoothstep(zone[2], zone[3], zd)
	# 道（十字＋星見の里への斜め道）の上も平らに保つ
	if absf(z) < 118.0: f *= smoothstep(4.0, 15.0, absf(z))
	if absf(x) < 118.0: f *= smoothstep(4.0, 15.0, absf(x))
	var seg_a := Vector2.ZERO
	var seg_b := Vector2(second_town_pos.x, second_town_pos.z)
	var seg_t: float = clampf((Vector2(x, z) - seg_a).dot(seg_b - seg_a) / seg_b.length_squared(), 0.0, 1.0)
	f *= smoothstep(4.0, 15.0, (Vector2(x, z) - (seg_a + (seg_b - seg_a) * seg_t)).length())
	# 世界の縁では起伏を収める（遠景の山脈とぶつからない）
	f *= smoothstep(200.0, 178.0, maxf(absf(x), absf(z)))
	return h * f

func _ready() -> void:
	_pad_neutralize_ui_actions()  # Ver91
	ThemeDB.fallback_font = _load_patch_font()  # Ver45: パッチで届いたフォントを優先
	_start_bgm()
	Input.joy_connection_changed.connect(_on_joy_connection_changed)  # Ver60: Bluetoothコントローラーの接続表示
	if Input.get_connected_joypads().size() > 0: call_deferred("_show_pad_guide")
	_ensure_patch_assets()  # Ver45: BGM・フォント・ボイスの追加資産を裏で取得
	for i in party.size():
		growth.append({"lv": 1, "cap": 0, "wlv": 1, "wcap": 0, "talent": [1,1,1],
			"arti": [0,0,0,0,0]})  # 星骸遺物5部位の強化Lv（0=未装備扱い・初期配布で1）
	# 最大化・全画面対応（1280x720基準のまま画面いっぱいに拡大）
	get_window().content_scale_size = Vector2i(1280, 720)
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	get_window().content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	# 空と光
	var we := WorldEnvironment.new(); var env := Environment.new()
	var sky := Sky.new(); psm = ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.25,0.55,0.95); psm.sky_horizon_color = Color(0.62,0.80,0.98)
	psm.ground_bottom_color = Color(0.2,0.35,0.2); psm.ground_horizon_color = Color(0.75,0.88,1.0)
	sky.sky_material = psm; env.sky = sky; env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.fog_enabled = true; env.fog_light_color = Color(0.75,0.85,0.95)
	env.fog_density = 0.0012
	# Ver50: ライティング改善（色調・グロー。軽量画質ではグローOFF）
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_brightness = 0.90; env.adjustment_contrast = 1.05; env.adjustment_saturation = 1.15  # Ver89: 昼の白飛びをさらに抑える（夜の下限は光源側で維持）
	env.glow_enabled = true; env.glow_intensity = 0.35; env.glow_strength = 0.75; env.glow_bloom = 0.08
	env_ref = env
	we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50,-30,0)
	sun.shadow_enabled = true; sun.shadow_blur = 1.6
	sun.directional_shadow_max_distance = 110.0  # Ver60: 影カメラ範囲を絞ってモバイルでも影の精度を保つ
	sun.directional_shadow_fade_start = 0.85  # Ver60: 影の端をフェードさせて境界の黒い帯を出さない
	sun.shadow_reverse_cull_face = true  # Ver60: 影描画では裏面を使い、自己影の黒い斑点を抑える
	add_child(sun)
	# Ver50: 月明かり（影なしの青い光。夜が暗すぎないよう下限を作る）
	moon = DirectionalLight3D.new(); moon.rotation_degrees = Vector3(-42, 145, 0)
	moon.light_color = Color(0.62, 0.74, 1.0); moon.light_energy = 0.0
	moon.shadow_enabled = false; add_child(moon)
	# Ver50: プレイヤーの足元を照らす星明かり（夜だけ強くなる）
	player_lantern = OmniLight3D.new(); player_lantern.light_color = Color(1.0, 0.88, 0.66)
	player_lantern.omni_range = 10.0; player_lantern.light_energy = 0.0
	player_lantern.shadow_enabled = false; add_child(player_lantern)
	# 地面（草原）。Ver57: 平らな箱から起伏のある地形メッシュへ（4m間隔・101x101頂点で軽量）
	var ground := StaticBody3D.new(); add_child(ground)
	var gmesh := MeshInstance3D.new(); ground.add_child(gmesh)
	var tverts := PackedVector3Array(); var tnorms := PackedVector3Array()
	var tuvs := PackedVector2Array(); var tidx := PackedInt32Array()
	var tseg := 100
	for gz in tseg + 1:
		for gx in tseg + 1:
			var wx := -200.0 + gx * 4.0; var wz := -200.0 + gz * 4.0
			tverts.append(Vector3(wx, _terrain_h(wx, wz), wz))
			var dhx := (_terrain_h(wx + 2.0, wz) - _terrain_h(wx - 2.0, wz)) / 4.0
			var dhz := (_terrain_h(wx, wz + 2.0) - _terrain_h(wx, wz - 2.0)) / 4.0
			tnorms.append(Vector3(-dhx, 1.0, -dhz).normalized())
			tuvs.append(Vector2(gx / float(tseg), gz / float(tseg)))
	for gz2 in tseg:
		for gx2 in tseg:
			var a0 := gz2 * (tseg + 1) + gx2; var b0 := a0 + 1; var c0 := a0 + tseg + 1; var d0 := c0 + 1
			tidx.append_array([a0, c0, b0, b0, c0, d0])
	var tarrays := []; tarrays.resize(Mesh.ARRAY_MAX)
	tarrays[Mesh.ARRAY_VERTEX] = tverts; tarrays[Mesh.ARRAY_NORMAL] = tnorms
	tarrays[Mesh.ARRAY_TEX_UV] = tuvs; tarrays[Mesh.ARRAY_INDEX] = tidx
	var tmesh := ArrayMesh.new(); tmesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tarrays)
	gmesh.mesh = tmesh
	gmesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # Ver60: 地形が自分自身へ影を落として黒い穴状になる不具合対策（両面描画メッシュの自己影）
	var gimg := Image.create(256,256,false,Image.FORMAT_RGB8)
	var grng := RandomNumberGenerator.new(); grng.seed = 777
	for gy in 256:
		for gx in 256:
			var n := sin(gx*0.11)*cos(gy*0.13)*0.5+sin((gx+gy)*0.045)*0.5
			var c := Color(0.22,0.50,0.20).lerp(Color(0.34,0.62,0.26), 0.5+n*0.5)
			if grng.randf() < 0.02: c = c.lightened(0.25)
			gimg.set_pixel(gx,gy,c)
	var gmat := StandardMaterial3D.new(); gmat.albedo_texture = ImageTexture.create_from_image(gimg)
	gmat.uv1_scale = Vector3(60,60,60); gmesh.material_override = gmat
	# Ver50: CC0草地テクスチャ（Poly Haven "grass_ground"）。パッチ資産で届いた分を優先し、
	# 無ければ同梱版、それも無ければ従来の生成テクスチャで遊べる
	var grass_tex: Texture2D = null
	if FileAccess.file_exists("user://patch_grass_ground.jpg"):
		var gimg2 := Image.new()
		if gimg2.load_jpg_from_buffer(FileAccess.get_file_as_bytes("user://patch_grass_ground.jpg")) == OK:
			grass_tex = ImageTexture.create_from_image(gimg2)
	if not grass_tex and ResourceLoader.exists("res://grass_ground.jpg"):
		grass_tex = load("res://grass_ground.jpg")
	if grass_tex:
		gmat.albedo_texture = grass_tex
		gmat.albedo_color = Color(0.6, 0.92, 0.56)
		gmat.uv1_scale = Vector3(90, 90, 90)
		gmat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	gmat.roughness = 0.95
	gmat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON  # Ver62: 地形の陰影も段階化して絵の具感を出す
	gmat.specular_mode = BaseMaterial3D.SPECULAR_TOON
	gmat.cull_mode = BaseMaterial3D.CULL_DISABLED  # Ver57: 斜面を横・下から見ても地面が透けない
	# Ver57: 当たり判定も同じ高さのハイトマップ（見た目と足元がずれない）
	var gcol := CollisionShape3D.new(); var gs := HeightMapShape3D.new()
	gs.map_width = tseg + 1; gs.map_depth = tseg + 1
	var hdata := PackedFloat32Array()
	for gz3 in tseg + 1:
		for gx3 in tseg + 1:
			hdata.append(_terrain_h(-200.0 + gx3 * 4.0, -200.0 + gz3 * 4.0))
	gs.map_data = hdata; gcol.shape = gs; gcol.scale = Vector3(4, 1, 4); ground.add_child(gcol)
	# 丘と岩と木をランダム配置（シード固定）
	var rng := RandomNumberGenerator.new(); rng.seed = 1214
	for i in 12:
		var p := Vector3(rng.randf_range(-170,170), 0, rng.randf_range(-170,170))
		if p.length() < 25: continue
		var hill := MeshInstance3D.new(); var sm := SphereMesh.new()
		sm.radius = rng.randf_range(12,30); sm.height = sm.radius * 0.7
		hill.mesh = sm; hill.material_override = mat(Color(0.3,0.6,0.28))
		hill.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # Ver60: 地下に埋まった球の部分が巨大な楕円影を落とさない
		hill.position = Vector3(p.x, _terrain_h(p.x, p.z) - sm.height*0.35, p.z); add_child(hill)
	for i in 130:
		var p := Vector3(rng.randf_range(-190,190), 0, rng.randf_range(-190,190))
		if p.length() < 8: continue
		var tree := Node3D.new(); tree.position = Vector3(p.x, _terrain_h(p.x, p.z), p.z); add_child(tree)
		var trunk := MeshInstance3D.new(); var cm := CylinderMesh.new()
		cm.top_radius = 0.25; cm.bottom_radius = 0.4; cm.height = 2.2; cm.radial_segments = 10
		trunk.mesh = cm; trunk.material_override = mat(Color(0.45,0.3,0.18)); trunk.position.y = 1.1; tree.add_child(trunk)
		var greens := [Color(0.13,0.48,0.20), Color(0.20,0.58,0.24), Color(0.10,0.42,0.26)]
		for k in 3:
			var leaf := MeshInstance3D.new(); var lm := SphereMesh.new()
			lm.radius = rng.randf_range(1.1,1.9); lm.height = lm.radius * 1.7
			lm.radial_segments = 14; lm.rings = 8  # Ver50: 葉の造形を細かく
			leaf.mesh = lm; leaf.material_override = mat(greens[k % 3])
			leaf.position = Vector3(rng.randf_range(-0.8,0.8), 3.1 + k*0.75, rng.randf_range(-0.8,0.8))
			tree.add_child(leaf)
			if p.length() < 65.0: _add_outline(leaf, 0.028)  # Ver66: 村に近い木の葉だけ輪郭線（遠景は付けず軽く）
		if i % 2 == 0:  # Ver50: 枝（幹から斜めに伸びる。木のシルエットが単調にならない）
			for bx in [-1, 1]:
				var branch := MeshInstance3D.new(); var brm := CylinderMesh.new()
				brm.top_radius = 0.06; brm.bottom_radius = 0.13; brm.height = 1.5; brm.radial_segments = 8
				branch.mesh = brm; branch.material_override = mat(Color(0.45, 0.3, 0.18))
				branch.position = Vector3(bx * 0.55, 2.35, 0); branch.rotation.z = bx * 0.85
				tree.add_child(branch)
		if i % 3 == 0:
			for k in 4:
				var fruit := MeshInstance3D.new(); var frm := SphereMesh.new(); frm.radius = 0.16; frm.height = 0.32
				fruit.mesh = frm; fruit.material_override = mat(Color(0.92,0.25,0.2))
				var fa := rng.randf() * TAU
				fruit.position = Vector3(cos(fa)*1.35, rng.randf_range(2.7,4.0), sin(fa)*1.35); tree.add_child(fruit)
	# 村の家（仮）
	for i in 6:
		var a := TAU * i / 6.0; var p := Vector3(cos(a)*18, 0, sin(a)*18)
		var house := Node3D.new(); house.position = p; house.rotation.y = -a; add_child(house)
		var wall := box(house, Vector3(0,1.5,0), Vector3(5,3,4), Color(0.95,0.9,0.8))
		var roof := MeshInstance3D.new(); var pm := PrismMesh.new()
		pm.size = Vector3(5.8,1.8,4.8); roof.mesh = pm
		roof.material_override = mat(Color(0.72,0.26,0.20)); roof.position.y = 3.9; house.add_child(roof)
		_add_outline(wall, 0.035); _add_outline(roof, 0.035)  # Ver66: 家の壁と屋根にも輪郭線（小物には付けず軽く）
		box(house, Vector3(0,1.0,2.05), Vector3(1.1,2.0,0.1), Color(0.4,0.25,0.15))
		for wx in [-1.6, 1.6]:
			var win := box(house, Vector3(wx,1.7,2.05), Vector3(0.8,0.8,0.1), Color(1.0,0.85,0.45))
			win.material_override.emission_enabled = true; win.material_override.emission = Color(1.0,0.8,0.4)
			window_mats.append(win.material_override)  # Ver39: 夜に窓明かりが強くなる
			box(house, Vector3(wx,1.7,2.12), Vector3(0.07,0.8,0.04), Color(0.45,0.3,0.18))  # Ver39: 窓の格子
			box(house, Vector3(wx,1.7,2.12), Vector3(0.8,0.07,0.04), Color(0.45,0.3,0.18))
		box(house, Vector3(1.8,4.6,0), Vector3(0.6,1.4,0.6), Color(0.55,0.5,0.48))
		box(house, Vector3(0,0.18,0), Vector3(5.4,0.36,4.4), Color(0.62,0.58,0.54))
		box(house, Vector3(0,4.82,0), Vector3(5.9,0.22,0.5), Color(0.55,0.18,0.14))
		# Ver50: 屋根の瓦筋と壁の腰板（建物の造形密度）
		for rz in [-1.55, -0.8, 0.8, 1.55]:
			var ridge := box(house, Vector3(0, 4.32 - abs(rz) * 0.36, rz), Vector3(5.85, 0.09, 0.16), Color(0.6, 0.2, 0.15))
			ridge.rotation.x = (0.36 if rz > 0 else -0.36)
		box(house, Vector3(0, 0.62, 2.03), Vector3(5.05, 0.16, 0.08), Color(0.78, 0.68, 0.52))
		box(house, Vector3(0, 2.78, 2.03), Vector3(5.05, 0.14, 0.08), Color(0.78, 0.68, 0.52))
		var knob := MeshInstance3D.new(); var ksm := SphereMesh.new(); ksm.radius = 0.09; ksm.height = 0.18
		knob.mesh = ksm; knob.material_override = mat(Color(0.95,0.8,0.3)); knob.position = Vector3(0.38,1.0,2.16); house.add_child(knob)
		# Ver52: 窓の花箱と雨戸（家の正面の造形密度）
		for wx2 in [-1.6, 1.6]:
			box(house, Vector3(wx2, 1.18, 2.18), Vector3(1.05, 0.22, 0.3), Color(0.5, 0.34, 0.2))
			for fi in 3:
				var fl := MeshInstance3D.new(); var flm := SphereMesh.new()
				flm.radius = 0.15; flm.height = 0.3; flm.radial_segments = 8; flm.rings = 5
				fl.mesh = flm
				fl.material_override = mat([Color(0.95,0.45,0.6), Color(0.98,0.8,0.35), Color(0.75,0.55,0.95)][fi])
				fl.position = Vector3(wx2 - 0.32 + fi * 0.32, 1.38, 2.2); house.add_child(fl)
			for sx2 in [-0.62, 0.62]:
				box(house, Vector3(wx2 + sx2, 1.7, 2.08), Vector3(0.34, 0.95, 0.06), Color(0.35, 0.55, 0.45))
		# Ver39: ドアのリースと玄関の段差、煙突の煙
		var wreath := MeshInstance3D.new(); var wrm := TorusMesh.new()
		wrm.inner_radius = 0.2; wrm.outer_radius = 0.3; wreath.mesh = wrm
		wreath.material_override = mat(Color(0.16,0.45,0.22)); wreath.position = Vector3(0,1.45,2.14); house.add_child(wreath)
		for bi in 6:
			var berry := MeshInstance3D.new(); var bem := SphereMesh.new(); bem.radius = 0.055; bem.height = 0.11
			berry.mesh = bem; berry.material_override = mat(Color(0.9,0.2,0.25))
			berry.position = Vector3(cos(TAU*bi/6.0)*0.25, 1.45+sin(TAU*bi/6.0)*0.25, 2.2); house.add_child(berry)
		box(house, Vector3(0,0.09,2.45), Vector3(1.5,0.18,0.8), Color(0.62,0.58,0.54))
		for si2 in 4:
			var puff := MeshInstance3D.new(); var pum := SphereMesh.new(); pum.radius = 0.3; pum.height = 0.6
			pum.radial_segments = 8; pum.rings = 5; puff.mesh = pum
			var pmat := mat(Color(0.82,0.85,0.9,0.55)); pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			puff.material_override = pmat; puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			puff.position = Vector3(1.8,5.6,0); house.add_child(puff)
			chimney_smoke.append({"node": puff, "mat": pmat, "phase": float(si2)/4.0 + float(i)*0.17, "rot": -a})  # Ver55: 風向きを家の向きへ変換するため回転を保持
		for wx in [-1.6, 1.6]:
			box(house, Vector3(wx,1.7,2.02), Vector3(1.0,1.0,0.06), Color(0.45,0.3,0.18))
			box(house, Vector3(wx,1.12,2.18), Vector3(1.0,0.22,0.3), Color(0.5,0.32,0.18))
			for fx in [-0.3, 0.0, 0.3]:
				var fl2 := MeshInstance3D.new(); var fsm := SphereMesh.new(); fsm.radius = 0.13; fsm.height = 0.26
				fl2.mesh = fsm; fl2.material_override = mat(Color(1,0.5,0.65)); fl2.position = Vector3(wx+fx,1.32,2.2); house.add_child(fl2)
	# 道（村から各方向へ）
	for dir in [Vector3(1,0,0), Vector3(-1,0,0), Vector3(0,0,1), Vector3(0,0,-1)]:
		var road := box(self, dir*55 + Vector3(0,0.03,0), Vector3(110,0.06,3.2) if dir.x != 0 else Vector3(3.2,0.06,110), Color(0.62,0.53,0.38))
		road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 村の広場と噴水（村の中心の目印）
	var plaza := MeshInstance3D.new(); var plm := CylinderMesh.new()
	plm.top_radius = 11.5; plm.bottom_radius = 11.5; plm.height = 0.12
	plaza.mesh = plm; plaza.material_override = mat(Color(0.7,0.64,0.54)); plaza.position.y = 0.06; plaza.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(plaza)
	_add_outline(plaza, 0.08)  # Ver74: 広場の盤にも輪郭線（家・木・屋台・風車・観測塔・噴水・輪と絵柄を揃える）
	var plaza_ring := MeshInstance3D.new(); var prm := TorusMesh.new()
	prm.inner_radius = 8.6; prm.outer_radius = 9.3; plaza_ring.mesh = prm
	plaza_ring.material_override = mat(Color(0.65,0.45,0.3)); plaza_ring.position.y = 0.14; add_child(plaza_ring)
	_add_outline(plaza_ring, 0.06)  # Ver73: 広場の輪にも輪郭線（家・木・屋台・風車・観測塔・噴水と絵柄を揃える）
	var basin := MeshInstance3D.new(); var bam := CylinderMesh.new()
	bam.top_radius = 2.0; bam.bottom_radius = 2.3; bam.height = 0.9
	basin.mesh = bam; basin.material_override = mat(Color(0.72,0.74,0.8)); basin.position.y = 0.45; add_child(basin)
	_add_outline(basin, 0.045)  # Ver72: 噴水の水盤にも輪郭線（家・木・屋台・風車・観測塔と絵柄を揃える）
	var fwater := MeshInstance3D.new(); var fwm := CylinderMesh.new()
	fwm.top_radius = 1.75; fwm.bottom_radius = 1.75; fwm.height = 0.18
	fwater.mesh = fwm; fwater.material_override = mat(Color(0.35,0.75,1.0,0.85))
	fwater.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fwater.position.y = 0.92; add_child(fwater)
	var fpillar := box(self, Vector3(0,1.5,0), Vector3(0.55,1.4,0.55), Color(0.72,0.74,0.8))
	_add_outline(fpillar, 0.035)  # Ver75: 噴水の中央柱にも輪郭線（家・木・屋台・風車・観測塔・噴水まわりと絵柄を揃える）
	var ftop := MeshInstance3D.new(); var ftm := SphereMesh.new(); ftm.radius = 0.55; ftm.height = 1.1
	ftop.mesh = ftm; ftop.material_override = mat(Color(0.5,0.85,1.0,0.9))
	ftop.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ftop.position.y = 2.45; add_child(ftop)
	# Ver39: 噴水の水しぶき（放物線を描いて落ちる粒）
	for ji in 16:
		var jet := MeshInstance3D.new(); var jem := SphereMesh.new(); jem.radius = 0.09; jem.height = 0.18
		jem.radial_segments = 6; jem.rings = 4; jet.mesh = jem
		var jmat := mat(Color(0.55,0.85,1.0,0.85)); jmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		jet.material_override = jmat; jet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(jet); fountain_jets.append({"node": jet, "angle": TAU*ji/16.0, "phase": float(ji % 4)/4.0})
	# 街灯（広場4基に光源、道沿いは発光のみで軽量に）
	for i in 12:
		var la := TAU * i / 12.0
		var lp := Vector3(cos(la), 0, sin(la)) * (10.2 if i % 3 == 0 else 26.0)
		var lamp := Node3D.new(); lamp.position = lp; add_child(lamp)
		var pole := MeshInstance3D.new(); var pom := CylinderMesh.new()
		pom.top_radius = 0.09; pom.bottom_radius = 0.13; pom.height = 3.4
		pole.mesh = pom; pole.material_override = mat(Color(0.25,0.22,0.28)); pole.position.y = 1.7; lamp.add_child(pole)
		_add_outline(pole, 0.03)  # Ver78: 街灯ポールにも輪郭線（広場まわりと絵柄を揃える。発光球には付けない）
		var bulb := MeshInstance3D.new(); var bum := SphereMesh.new(); bum.radius = 0.34; bum.height = 0.68
		bulb.mesh = bum
		var bmat := mat(Color(1.0,0.85,0.5)); bmat.emission_enabled = true
		bmat.emission = Color(1.0,0.8,0.45); bmat.emission_energy_multiplier = 1.6
		bulb.material_override = bmat; bulb.position.y = 3.6; lamp.add_child(bulb)
		var lamp_cap := box(lamp, Vector3(0,4.05,0), Vector3(0.85,0.14,0.85), Color(0.3,0.25,0.35))
		_add_outline(lamp_cap, 0.025)  # Ver83: 街灯の屋根板にも輪郭線（ポール・広場まわりと絵柄を揃える。発光球には付けない）
		if i % 3 == 0:
			var ll := OmniLight3D.new(); ll.light_color = Color(1,0.82,0.55)
			ll.omni_range = 15; ll.light_energy = 0.0; ll.position.y = 3.6; lamp.add_child(ll)
			lamp_lights.append(ll)
	# 道沿いの柵
	for dir in [Vector3(1,0,0), Vector3(-1,0,0), Vector3(0,0,1), Vector3(0,0,-1)]:
		var side := Vector3(dir.z, 0, dir.x)
		for sgn in [-1, 1]:
			var rail_c: Vector3 = dir * 32.0 + side * sgn * 2.6
			var rail86 := box(self, rail_c + Vector3(0,0.85,0), Vector3(36,0.14,0.14) if dir.x != 0 else Vector3(0.14,0.14,36), Color(0.55,0.4,0.25))
			_add_outline(rail86, 0.03)  # Ver86: 道沿いの柵の横木にも輪郭線（広場まわりと絵柄を揃える）
			for k in 9:
				var post86 := box(self, dir * (15.0 + k * 4.25) + side * sgn * 2.6 + Vector3(0,0.5,0), Vector3(0.22,1.0,0.22), Color(0.48,0.34,0.2))
				_add_outline(post86, 0.025)  # Ver86: 柵の柱にも輪郭線
	# 行き先看板
	var sign_data := [[Vector3(12.5,0,-3), "崖・週討伐 →"], [Vector3(-12.5,0,3), "← 池・観測遺跡"], [Vector3(-3,0,-12.5), "星骸洞 ↑"], [Vector3(5.5,0,12.5), "焚き火 ↓"]]
	for sd in sign_data:
		var sign := Node3D.new(); sign.position = sd[0]; add_child(sign)
		var sign_pole := box(sign, Vector3(0,1.0,0), Vector3(0.24,2.0,0.24), Color(0.45,0.32,0.18))
		var sign_board := box(sign, Vector3(0,1.9,0), Vector3(2.6,0.8,0.14), Color(0.72,0.55,0.34))
		_add_outline(sign_pole, 0.025); _add_outline(sign_board, 0.03)  # Ver85: 行き先看板にも輪郭線（広場まわりと絵柄を揃える）
		var stl := Label3D.new(); stl.text = sd[1]; stl.font_size = 72; stl.pixel_size = 0.0045
		stl.modulate = Color(0.25,0.16,0.08); stl.position = Vector3(0,1.9,0.12); sign.add_child(stl)
	# 桜の木（村の周り）
	for i in 8:
		var sa := TAU * i / 8.0 + 0.39
		var sakura := Node3D.new(); sakura.position = Vector3(cos(sa), 0, sin(sa)) * 24.0; add_child(sakura)
		var strunk := MeshInstance3D.new(); var stm2 := CylinderMesh.new()
		stm2.top_radius = 0.22; stm2.bottom_radius = 0.42; stm2.height = 2.8
		strunk.mesh = stm2; strunk.material_override = mat(Color(0.4,0.28,0.2)); strunk.position.y = 1.4; sakura.add_child(strunk)
		_add_outline(strunk, 0.035)  # Ver87: 桜の幹にも輪郭線（広場まわりと絵柄を揃える。花房には付けず軽く）
		for k in 4:
			var bl := MeshInstance3D.new(); var blm := SphereMesh.new()
			blm.radius = rng.randf_range(1.3,1.9); blm.height = blm.radius * 1.5
			blm.radial_segments = 10; blm.rings = 6
			bl.mesh = blm; bl.material_override = mat(Color(0.96,0.55,0.70) if k % 2 == 0 else Color(0.98,0.68,0.78))  # Ver51: 昼でも桜色が残る濃さ
			bl.position = Vector3(rng.randf_range(-1.0,1.0), 3.6 + k*0.6, rng.randf_range(-1.0,1.0)); sakura.add_child(bl)
	# 草むら（MultiMesh）
	var gmm := MultiMesh.new(); gmm.transform_format = MultiMesh.TRANSFORM_3D; gmm.use_colors = true
	var gmesh2 := CylinderMesh.new(); gmesh2.top_radius = 0.02; gmesh2.bottom_radius = 0.2; gmesh2.height = 0.75
	gmesh2.radial_segments = 5; gmm.mesh = gmesh2; gmm.instance_count = 900
	var gcols := [Color(0.18,0.52,0.2), Color(0.26,0.62,0.24), Color(0.14,0.45,0.28)]
	for i in 900:
		var gp := Vector3(rng.randf_range(-185,185), 0.36, rng.randf_range(-185,185))
		gp.y = _terrain_h(gp.x, gp.z) + 0.36
		var gs2 := rng.randf_range(0.8,1.7)
		gmm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf()*TAU).scaled(Vector3.ONE*gs2), gp))
		gmm.set_instance_color(i, gcols[i % 3])
	var gmmi := MultiMeshInstance3D.new(); gmmi.multimesh = gmm
	gmmi.material_override = mat(Color(1,1,1))
	gmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(gmmi)
	# 遠景の山脈（雪冠つき）
	for i in 11:
		var ma := TAU * i / 11.0 + 0.2
		var mp := Vector3(cos(ma), 0, sin(ma)) * rng.randf_range(178,196)
		var mh := rng.randf_range(30,52); var mr := rng.randf_range(24,40)
		var mount := MeshInstance3D.new(); var mm3 := CylinderMesh.new()
		mm3.top_radius = 0.5; mm3.bottom_radius = mr; mm3.height = mh; mm3.radial_segments = 8
		mount.mesh = mm3; mount.material_override = mat(Color(0.42,0.5,0.66))
		mount.position = Vector3(mp.x, mh*0.5 - 1, mp.z); mount.rotation.y = rng.randf()*TAU
		mount.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mount)
		var snow := MeshInstance3D.new(); var snm := CylinderMesh.new()
		snm.top_radius = 0.4; snm.bottom_radius = mr*0.34; snm.height = mh*0.34; snm.radial_segments = 8
		snow.mesh = snm; snow.material_override = mat(Color(0.96,0.98,1.0))
		snow.position = Vector3(mp.x, mh*0.83 - 1, mp.z); snow.rotation.y = mount.rotation.y
		snow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(snow)
	# 花畑（MultiMeshで軽量に）
	var fmm := MultiMesh.new(); fmm.transform_format = MultiMesh.TRANSFORM_3D
	fmm.use_colors = true
	var fmesh := SphereMesh.new(); fmesh.radius = 0.16; fmesh.height = 0.32
	fmesh.radial_segments = 6; fmesh.rings = 4; fmm.mesh = fmesh
	fmm.instance_count = 400
	var fcols := [Color(1,0.45,0.6), Color(1,0.9,0.4), Color(0.7,0.6,1), Color(1,1,1)]
	for i in 400:
		var fp := Vector3(rng.randf_range(-150,150), 0.22, rng.randf_range(-150,150))
		fp.y = _terrain_h(fp.x, fp.z) + 0.22
		fmm.set_instance_transform(i, Transform3D(Basis(), fp))
		fmm.set_instance_color(i, fcols[i % 4])
	var fmmi := MultiMeshInstance3D.new(); fmmi.multimesh = fmm
	fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(fmmi)
	# 岩
	for i in 40:
		var rp := Vector3(rng.randf_range(-180,180), 0, rng.randf_range(-180,180))
		if rp.length() < 12: continue
		var rock := MeshInstance3D.new(); var rm := SphereMesh.new()
		rm.radius = rng.randf_range(0.6,1.8); rm.height = rm.radius * rng.randf_range(0.9,1.4)
		rm.radial_segments = 7; rm.rings = 5
		rock.mesh = rm; rock.material_override = mat(Color(0.52,0.52,0.55))
		rock.position = Vector3(rp.x, _terrain_h(rp.x, rp.z) + rm.height*0.25, rp.z); rock.rotation.y = rng.randf()*TAU; add_child(rock)
	# 雲
	for i in 14:
		var cloud := Node3D.new()
		cloud.position = Vector3(rng.randf_range(-220,220), rng.randf_range(42,62), rng.randf_range(-220,220))
		add_child(cloud); clouds.append(cloud)
		for k in 4:
			var cm2 := MeshInstance3D.new(); var csm := SphereMesh.new()
			csm.radius = rng.randf_range(4,8); csm.height = csm.radius * 0.55
			csm.radial_segments = 10; csm.rings = 6
			cm2.mesh = csm; cm2.material_override = mat(Color(1,1,1,0.82))
			cm2.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			cm2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			cm2.position = Vector3(k*5.0-7.5, rng.randf_range(-1,1), rng.randf_range(-2,2)); cloud.add_child(cm2)
	# 池（水泳エリア）
	var pond := MeshInstance3D.new(); var pdm := CylinderMesh.new()
	pdm.top_radius = 18; pdm.bottom_radius = 18; pdm.height = 0.4
	pond.mesh = pdm; pond.material_override = mat(Color(0.2,0.55,0.95,0.8))
	pond.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pond.position = Vector3(pond_pos.x, 0.25, pond_pos.z); pond.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(pond)
	var sand := MeshInstance3D.new(); var sam := CylinderMesh.new()
	sam.top_radius = 20.5; sam.bottom_radius = 20.5; sam.height = 0.22
	sand.mesh = sam; sand.material_override = mat(Color(0.85,0.76,0.55))
	sand.position = Vector3(pond_pos.x, 0.1, pond_pos.z); sand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sand)
	for i in 10:
		var la2 := TAU * i / 10.0
		var lily := MeshInstance3D.new(); var lim := CylinderMesh.new()
		lim.top_radius = rng.randf_range(0.7,1.2); lim.bottom_radius = lim.top_radius; lim.height = 0.1
		lily.mesh = lim; lily.material_override = mat(Color(0.2,0.6,0.3))
		lily.position = pond_pos + Vector3(cos(la2)*rng.randf_range(4,13), 0.52, sin(la2)*rng.randf_range(4,13)); add_child(lily)
	for i in 16:
		var ra := TAU * i / 16.0
		var reed := MeshInstance3D.new(); var rem := CylinderMesh.new()
		rem.top_radius = 0.03; rem.bottom_radius = 0.14; rem.height = rng.randf_range(1.4,2.2)
		reed.mesh = rem; reed.material_override = mat(Color(0.3,0.62,0.32))
		reed.position = pond_pos + Vector3(cos(ra)*18.6, 0.9, sin(ra)*18.6); add_child(reed)
	var pl := Label3D.new(); pl.text = "池"; pl.font_size = 96; pl.position = pond_pos + Vector3(0,4,0)
	pl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(pl)
	# 崖（クライミング用）
	var cliff := StaticBody3D.new(); cliff.position = cliff_pos; add_child(cliff)
	box(cliff, Vector3(0,7,0), Vector3(16,14,4), Color(0.55,0.5,0.48))
	var ccol := CollisionShape3D.new(); var csh := BoxShape3D.new(); csh.size = Vector3(16,14,4)
	ccol.shape = csh; ccol.position.y = 7; cliff.add_child(ccol)
	for k in 4:
		box(cliff, Vector3(0, 2.0 + k*3.4, -2.05), Vector3(16.2, 0.7, 0.3), Color(0.48,0.44,0.42) if k % 2 == 0 else Color(0.62,0.57,0.52))
	box(cliff, Vector3(0,14.25,0), Vector3(16.4,0.5,4.4), Color(0.32,0.62,0.28))
	for px in [-6.0, 5.0]:
		var pine := Node3D.new(); pine.position = Vector3(px, 14.5, 0); cliff.add_child(pine)
		var ptr := MeshInstance3D.new(); var ptm := CylinderMesh.new()
		ptm.top_radius = 0.18; ptm.bottom_radius = 0.3; ptm.height = 1.6
		ptr.mesh = ptm; ptr.material_override = mat(Color(0.45,0.3,0.18)); ptr.position.y = 0.8; pine.add_child(ptr)
		for k in 3:
			var pc := MeshInstance3D.new(); var pcm := CylinderMesh.new()
			pcm.top_radius = 0.05; pcm.bottom_radius = 1.5 - k*0.4; pcm.height = 1.6
			pc.mesh = pcm; pc.material_override = mat(Color(0.12,0.45,0.24)); pc.position.y = 2.0 + k*1.0; pine.add_child(pc)
	var cl := Label3D.new(); cl.text = "崖（壁に向かって前進で登れる）"; cl.font_size = 72
	cl.position = cliff_pos + Vector3(0,16,0); cl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(cl)
	# 宝箱8個
	var rng3 := RandomNumberGenerator.new(); rng3.seed = 4242
	for i in 8:
		var cp := Vector3(rng3.randf_range(-160,160), 0, rng3.randf_range(-160,160))
		if cp.length() < 20: cp += Vector3(40,0,40)
		var chest := Node3D.new(); chest.position = Vector3(cp.x, _terrain_h(cp.x, cp.z), cp.z); add_child(chest)
		box(chest, Vector3(0,0.5,0), Vector3(1.4,1.0,1.0), Color(0.55,0.35,0.15))
		box(chest, Vector3(0,1.1,0), Vector3(1.5,0.35,1.1), Color(0.85,0.65,0.2))
		box(chest, Vector3(0,0.55,0.52), Vector3(0.28,1.15,0.08), Color(0.9,0.72,0.25))
		box(chest, Vector3(0,0.55,-0.52), Vector3(0.28,1.15,0.08), Color(0.9,0.72,0.25))
		var lock := MeshInstance3D.new(); var lom := SphereMesh.new(); lom.radius = 0.17; lom.height = 0.34
		lock.mesh = lom; lock.material_override = mat(Color(0.95,0.8,0.3)); lock.position = Vector3(0,0.85,0.58); chest.add_child(lock)
		chests.append({"node": chest, "opened": false, "id": i})
	# りんご（食材）15個
	for i in 15:
		var ap := MeshInstance3D.new(); var asm := SphereMesh.new(); asm.radius = 0.35; asm.height = 0.7
		ap.mesh = asm; ap.material_override = mat(Color(0.9,0.15,0.2))
		ap.position = Vector3(rng3.randf_range(-120,120), 0.7, rng3.randf_range(-120,120))
		ap.position.y = _terrain_h(ap.position.x, ap.position.z) + 0.7
		ap.set_meta("cid", i); add_child(ap); apple_nodes.append(ap)
	# 焚き火（料理ポイント）
	var camp := Node3D.new(); camp.position = camp_pos; add_child(camp)
	var fire := MeshInstance3D.new(); var fm := SphereMesh.new(); fm.radius = 0.7; fm.height = 1.4
	fire.mesh = fm; fire.material_override = mat(Color(1.0,0.55,0.15)); fire.position.y = 0.7; camp.add_child(fire); fire_node = fire
	for i in 7:
		var ca := TAU * i / 7.0
		var stone := MeshInstance3D.new(); var stn := SphereMesh.new(); stn.radius = 0.3; stn.height = 0.5
		stone.mesh = stn; stone.material_override = mat(Color(0.5,0.5,0.54))
		stone.position = Vector3(cos(ca)*1.25, 0.22, sin(ca)*1.25); camp.add_child(stone)
	for i in 3:
		var log2 := MeshInstance3D.new(); var lgm := CylinderMesh.new()
		lgm.top_radius = 0.13; lgm.bottom_radius = 0.13; lgm.height = 1.5
		log2.mesh = lgm; log2.material_override = mat(Color(0.42,0.27,0.15))
		log2.position.y = 0.28; log2.rotation = Vector3(PI/2, 0, TAU*i/3.0); camp.add_child(log2)
	var fl := OmniLight3D.new(); fl.light_color = Color(1,0.6,0.3); fl.omni_range = 12; fl.position.y = 1.5; camp.add_child(fl)
	var clab := Label3D.new(); clab.text = "焚き火（料理）"; clab.font_size = 80; clab.position.y = 3.2
	clab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; camp.add_child(clab)
	# 星骸洞ポータル3種（Ver46: 核／渦／塵。報酬の遺物部位が変わり、部位の入手先が偏らない）
	portal_positions = [portal_pos, portal_pos + Vector3(-13, 0, -4), portal_pos + Vector3(13, 0, -4)]
	for pi in 3:
		var pdef: Dictionary = DUNGEON_DEFS[pi]
		var portal := MeshInstance3D.new(); var pm2 := TorusMesh.new()
		pm2.inner_radius = 1.6; pm2.outer_radius = 2.2; portal.mesh = pm2
		portal.material_override = mat(pdef["col"]); portal.position = portal_positions[pi] + Vector3(0, 2.4, 0)
		if pi == 0: portal_node = portal
		add_child(portal)
		var pol := Label3D.new(); pol.text = "%s（調べるで入る）" % pdef["name"]; pol.font_size = 72
		pol.position = portal_positions[pi] + Vector3(0, 5.4, 0); pol.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(pol)
		var slot_names := ["核", "環", "塵", "渦", "コロナ"]
		var slot_txt: Array = []
		for sl in pdef["slots"]: slot_txt.append(slot_names[sl])
		var pol2 := Label3D.new(); pol2.text = "報酬：星骸遺物 %s" % "・".join(slot_txt); pol2.font_size = 56
		pol2.position = portal_positions[pi] + Vector3(0, 4.2, 0); pol2.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(pol2)
		# Ver50: 秘境の案内看板（報酬の受け取り方を入る前に分かる形に）
		_build_dungeon_sign(portal_positions[pi] + Vector3(3.6, 0, 2.6))
	# 星骸洞内部（地下の部屋）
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
	var exl := Label3D.new(); exl.text = "出口（調べるで戻る）"; exl.font_size = 80
	exl.position = dungeon_origin + Vector3(0,5.4,24); exl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(exl)
	_build_dungeon_sign(dungeon_origin + Vector3(4.2, 0, 21.5))  # Ver50: 洞の中にも案内看板
	# 週討伐アリーナ（かげじい・闇落ち）
	var arena := MeshInstance3D.new(); var adm := CylinderMesh.new()
	adm.top_radius = 26; adm.bottom_radius = 26; adm.height = 0.5
	arena.mesh = adm; arena.material_override = mat(Color(0.16,0.12,0.24))
	arena.position = Vector3(boss_pos.x, 0.25, boss_pos.z); arena.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(arena)
	for i in 8:
		var a := TAU * i / 8.0
		var pillar := Node3D.new(); pillar.position = boss_pos + Vector3(cos(a)*24, 0, sin(a)*24); add_child(pillar)
		box(pillar, Vector3(0,4,0), Vector3(1.6,8,1.6), Color(0.3,0.25,0.45))
		var orb := MeshInstance3D.new(); var osm := SphereMesh.new(); osm.radius = 0.8; osm.height = 1.6
		orb.mesh = osm; orb.material_override = mat(Color(0.75,0.3,1.0)); orb.position.y = 8.8; pillar.add_child(orb)
	var bl := Label3D.new(); bl.text = "週討伐：かげじい（闇落ち）\n調べるで挑戦"; bl.font_size = 88
	bl.modulate = Color(1,0.6,0.9); bl.position = boss_pos + Vector3(0,7,-20)
	bl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(bl)
	# 村人NPC（クエスト受注）
	var npc := Node3D.new(); npc.position = npc_pos; add_child(npc)
	var nb := MeshInstance3D.new(); var ncap := CapsuleMesh.new(); ncap.radius = 0.45; ncap.height = 1.6
	nb.mesh = ncap; nb.material_override = mat(Color(0.3,0.5,0.9)); nb.position.y = 0.9; npc.add_child(nb)
	var nhead := MeshInstance3D.new(); var nhm := SphereMesh.new(); nhm.radius = 0.42; nhm.height = 0.84
	nhead.mesh = nhm; nhead.material_override = mat(Color(1.0,0.88,0.76)); nhead.position.y = 2.0; npc.add_child(nhead)
	var hat := MeshInstance3D.new(); var ham := CylinderMesh.new()
	ham.top_radius = 0.06; ham.bottom_radius = 0.62; ham.height = 0.55
	hat.mesh = ham; hat.material_override = mat(Color(0.85,0.72,0.4)); hat.position.y = 2.48; npc.add_child(hat)
	for sx in [-1, 1]:
		var narm := MeshInstance3D.new(); var nam := CylinderMesh.new()
		nam.top_radius = 0.12; nam.bottom_radius = 0.1; nam.height = 0.7
		narm.mesh = nam; narm.material_override = mat(Color(0.3,0.5,0.9))
		narm.position = Vector3(sx*0.55, 1.15, 0); narm.rotation.z = sx*0.45; npc.add_child(narm)
		var neye := MeshInstance3D.new(); var nem := SphereMesh.new(); nem.radius = 0.06; nem.height = 0.12
		neye.mesh = nem; neye.material_override = mat(Color(0.1,0.1,0.14)); neye.position = Vector3(sx*0.16, 2.05, 0.38); npc.add_child(neye)
	box(npc, Vector3(0,0.75,0), Vector3(0.95,0.22,0.95), Color(0.45,0.3,0.16))
	var mark := Label3D.new(); mark.text = "！"; mark.font_size = 160; mark.modulate = Color(1,0.85,0.2)
	mark.position.y = 3.3; mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED; npc.add_child(mark)
	# Ver40: 歩き回る村人4人（色・帽子・持ち物が違う。巡回路を歩き、時々立ち止まる）
	var vdefs := [
		{"name": "ハナ", "col": Color(0.92, 0.45, 0.55), "hat": Color(0.98, 0.85, 0.5), "line": "今日の花、きれいに咲いたよ", "route": [Vector3(-11, 0, 7), Vector3(-7, 0, -11), Vector3(9, 0, -12), Vector3(13, 0, 5)]},
		{"name": "トマ", "col": Color(0.35, 0.7, 0.45), "hat": Color(0.55, 0.4, 0.25), "line": "りんごの木、今年も実がいいんだ", "route": [Vector3(14, 0, 9), Vector3(6, 0, 15), Vector3(-9, 0, 13), Vector3(-13, 0, 2)]},
		{"name": "ルル", "col": Color(0.6, 0.5, 0.95), "hat": Color(0.95, 0.95, 0.98), "line": "星のかけら、夜になると光るの", "route": [Vector3(-15, 0, -6), Vector3(-4, 0, -16), Vector3(11, 0, -15), Vector3(15, 0, -4)]},
		{"name": "ジン", "col": Color(0.9, 0.6, 0.3), "hat": Color(0.4, 0.3, 0.2), "line": "風車の音が聞こえると安心するな", "route": [Vector3(12, 0, 13), Vector3(15, 0, -8), Vector3(-12, 0, -13), Vector3(-15, 0, 9)]}]
	for vi in vdefs.size():
		var vd: Dictionary = vdefs[vi]
		var vn := Node3D.new(); vn.position = vd["route"][vi % 4]; add_child(vn)
		var vbody := MeshInstance3D.new(); var vcap := CapsuleMesh.new(); vcap.radius = 0.42; vcap.height = 1.5
		vbody.mesh = vcap; vbody.material_override = mat(vd["col"]); vbody.position.y = 0.85; vn.add_child(vbody)
		var vhead := MeshInstance3D.new(); var vhm := SphereMesh.new(); vhm.radius = 0.4; vhm.height = 0.8
		vhead.mesh = vhm; vhead.material_override = mat(Color(1.0, 0.88, 0.76)); vhead.position.y = 1.92; vn.add_child(vhead)
		var vhat := MeshInstance3D.new(); var vham := CylinderMesh.new()
		vham.top_radius = 0.05; vham.bottom_radius = 0.58; vham.height = 0.5
		vhat.mesh = vham; vhat.material_override = mat(vd["hat"]); vhat.position.y = 2.38; vn.add_child(vhat)
		var varms: Array = []
		for sx3 in [-1, 1]:
			var varm := MeshInstance3D.new(); var vam := CylinderMesh.new()
			vam.top_radius = 0.11; vam.bottom_radius = 0.09; vam.height = 0.68
			varm.mesh = vam; varm.material_override = mat(vd["col"])
			varm.position = Vector3(sx3 * 0.52, 1.1, 0); varm.rotation.z = sx3 * 0.4; vn.add_child(varm); varms.append(varm)
			var veye := MeshInstance3D.new(); var vem := SphereMesh.new(); vem.radius = 0.055; vem.height = 0.11
			veye.mesh = vem; veye.material_override = mat(Color(0.1, 0.1, 0.14)); veye.position = Vector3(sx3 * 0.15, 1.97, 0.36); vn.add_child(veye)
		box(vn, Vector3(0, 0.68, 0), Vector3(0.9, 0.2, 0.9), Color(0.5, 0.38, 0.24))  # 帯
		box(vn, Vector3(0.55, 0.62, 0.25), Vector3(0.42, 0.34, 0.42), Color(0.75, 0.58, 0.35))  # かご
		var vlab := Label3D.new(); vlab.text = vd["name"]; vlab.font_size = 72; vlab.pixel_size = 0.005
		vlab.modulate = Color(1, 1, 1); vlab.outline_size = 12; vlab.outline_modulate = Color(0.15, 0.12, 0.2)
		vlab.position.y = 2.95; vlab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; vn.add_child(vlab)
		villagers.append({"node": vn, "arms": varms, "route": vd["route"], "wp": (vi + 1) % 4,
			"pause": 0.0, "phase": vi * 1.7, "speed": 1.5 + vi * 0.18, "vel": Vector3.ZERO,
			"name": vd["name"], "line": vd["line"]})
	# Ver40: 広場の猫（噴水の周りをのんびり歩き、しっぽを揺らす）
	plaza_cat = Node3D.new(); plaza_cat.position = Vector3(10, 0, 6); add_child(plaza_cat)
	var cat_body := MeshInstance3D.new(); var cbm := CapsuleMesh.new(); cbm.radius = 0.26; cbm.height = 0.95
	cat_body.mesh = cbm; cat_body.material_override = mat(Color(0.98, 0.75, 0.45))
	cat_body.rotation.x = PI / 2; cat_body.position.y = 0.42; plaza_cat.add_child(cat_body)
	var cat_head := MeshInstance3D.new(); var chm2 := SphereMesh.new(); chm2.radius = 0.27; chm2.height = 0.54
	cat_head.mesh = chm2; cat_head.material_override = mat(Color(0.98, 0.78, 0.5)); cat_head.position = Vector3(0, 0.58, 0.52); plaza_cat.add_child(cat_head); cat_head_node = cat_head  # Ver55: 歩行で頭も上下する
	for sx4 in [-1, 1]:
		var ear := MeshInstance3D.new(); var eam := CylinderMesh.new()
		eam.top_radius = 0.01; eam.bottom_radius = 0.11; eam.height = 0.26
		ear.mesh = eam; ear.material_override = mat(Color(0.95, 0.65, 0.38)); ear.position = Vector3(sx4 * 0.16, 0.88, 0.5); plaza_cat.add_child(ear)
		var ceye := MeshInstance3D.new(); var cem := SphereMesh.new(); cem.radius = 0.04; cem.height = 0.08
		ceye.mesh = cem; ceye.material_override = mat(Color(0.1, 0.1, 0.14)); ceye.position = Vector3(sx4 * 0.11, 0.62, 0.76); plaza_cat.add_child(ceye)
		for lz in [-0.32, 0.32]:
			var leg := MeshInstance3D.new(); var lgm := CylinderMesh.new()
			lgm.top_radius = 0.07; lgm.bottom_radius = 0.06; lgm.height = 0.42
			leg.mesh = lgm; leg.material_override = mat(Color(0.95, 0.7, 0.42)); leg.position = Vector3(sx4 * 0.16, 0.21, lz); plaza_cat.add_child(leg); cat_legs.append(leg)  # Ver55: 猫の脚アニメ用
	cat_tail = MeshInstance3D.new(); var ctm := CylinderMesh.new()
	ctm.top_radius = 0.05; ctm.bottom_radius = 0.08; ctm.height = 0.75
	cat_tail.mesh = ctm; cat_tail.material_override = mat(Color(0.95, 0.68, 0.4))
	cat_tail.position = Vector3(0, 0.62, -0.55); cat_tail.rotation.x = -0.7; plaza_cat.add_child(cat_tail)
	box(plaza_cat, Vector3(0, 0.52, 0.42), Vector3(0.4, 0.12, 0.18), Color(0.85, 0.2, 0.25))  # 赤い首輪
	# 星詠みの碑（回復ポイント）
	var statue := Node3D.new(); statue.position = statue_pos; add_child(statue)
	box(statue, Vector3(0,0.5,0), Vector3(2.4,1,2.4), Color(0.75,0.78,0.85))
	var sb2 := MeshInstance3D.new(); var scap := CapsuleMesh.new(); scap.radius = 0.7; scap.height = 3.4
	sb2.mesh = scap; sb2.material_override = mat(Color(0.85,0.88,0.95)); sb2.position.y = 2.7; statue.add_child(sb2)
	var shead := MeshInstance3D.new(); var shm := SphereMesh.new(); shm.radius = 0.52; shm.height = 1.04
	shead.mesh = shm; shead.material_override = mat(Color(0.88,0.9,0.96)); shead.position.y = 4.55; statue.add_child(shead)
	var halo := MeshInstance3D.new(); var hlm := TorusMesh.new(); hlm.inner_radius = 0.62; hlm.outer_radius = 0.78
	halo.mesh = hlm
	var hmat := mat(Color(1.0,0.85,0.35)); hmat.emission_enabled = true; hmat.emission = Color(1.0,0.8,0.3)
	halo.material_override = hmat; halo.rotation.x = PI/2 - 0.35; halo.position.y = 5.35; statue.add_child(halo)
	for sx in [-1, 1]:
		var wing := box(statue, Vector3(sx*1.15, 3.6, -0.45), Vector3(1.5,2.2,0.18), Color(0.82,0.86,0.94))
		wing.rotation.z = sx*-0.55
	var srobe := MeshInstance3D.new(); var srm := CylinderMesh.new()
	srm.top_radius = 0.62; srm.bottom_radius = 1.25; srm.height = 2.2
	srobe.mesh = srm; srobe.material_override = mat(Color(0.8,0.84,0.92)); srobe.position.y = 1.9; statue.add_child(srobe)
	# Ver31: 演算回路リング（v1.2。ゆっくり逆回転し、法則干渉の伏線を見せる）
	for ci3 in 3:
		var cring := MeshInstance3D.new(); var crm := TorusMesh.new()
		crm.inner_radius = 2.1 + ci3 * 0.55; crm.outer_radius = 2.28 + ci3 * 0.55
		cring.mesh = crm
		var crmat := mat(Color(0.45, 0.8, 1.0, 0.75)); crmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		crmat.emission_enabled = true; crmat.emission = Color(0.4, 0.75, 1.0)
		cring.material_override = crmat; cring.position.y = 0.35 + ci3 * 0.22
		cring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		statue.add_child(cring); circuit_rings.append(cring)
		for ni3 in 6:
			var na := TAU * ni3 / 6.0 + ci3 * 0.5
			var node3 := MeshInstance3D.new(); var nsm := SphereMesh.new(); nsm.radius = 0.14; nsm.height = 0.28
			node3.mesh = nsm; node3.material_override = crmat
			node3.position = Vector3(cos(na) * (2.19 + ci3 * 0.55), 0, sin(na) * (2.19 + ci3 * 0.55))
			cring.add_child(node3)
	var sl := Label3D.new(); sl.text = "星詠みの碑"; sl.font_size = 96; sl.position.y = 6.3
	sl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; statue.add_child(sl)
	# 星門（遠方・解放制）
	var warp := Node3D.new(); warp.position = warp_pos; add_child(warp)
	var wc := MeshInstance3D.new(); var wcm := CylinderMesh.new()
	wcm.top_radius = 0.4; wcm.bottom_radius = 0.9; wcm.height = 4.0
	wc.mesh = wcm; wc.material_override = mat(Color(0.9,0.25,0.25)); wc.position.y = 2.0; warp.add_child(wc)
	var wl := Label3D.new(); wl.text = "星門"; wl.font_size = 96; wl.position.y = 5.0
	wl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; warp.add_child(wl)
	# 収集アイテム「星のかけら」20個
	var rng2 := RandomNumberGenerator.new(); rng2.seed = 777
	for i in 20:
		var st := MeshInstance3D.new(); var stm := PrismMesh.new(); stm.size = Vector3(0.7,1.1,0.7)
		st.mesh = stm; st.material_override = mat(Color(1.0,0.85,0.25))
		st.position = Vector3(rng2.randf_range(-180,180), 1.2, rng2.randf_range(-180,180))
		st.position.y = _terrain_h(st.position.x, st.position.z) + 1.2
		st.set_meta("cid", i); add_child(st); stars.append(st)
	# 観測遺跡（v1.1）：石柱サークル＋浮遊結晶＋回転リング＋光柱
	var ruins := Node3D.new(); ruins.position = ruins_pos; add_child(ruins)
	var rbase := MeshInstance3D.new(); var rbm := CylinderMesh.new()
	rbm.top_radius = 13; rbm.bottom_radius = 14; rbm.height = 0.5
	rbase.mesh = rbm; rbase.material_override = mat(Color(0.55,0.56,0.62)); rbase.position.y = 0.25; rbase.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ruins.add_child(rbase)
	for i in 8:
		var ra3 := TAU * i / 8.0
		var pil := Node3D.new(); pil.position = Vector3(cos(ra3)*10.5, 0, sin(ra3)*10.5); pil.rotation.y = -ra3; ruins.add_child(pil)
		var ph := 5.5 + (2.5 if i % 2 == 0 else 0.0)
		box(pil, Vector3(0, ph*0.5, 0), Vector3(1.4, ph, 1.4), Color(0.62,0.63,0.7))
		box(pil, Vector3(0, ph+0.3, 0), Vector3(1.9, 0.6, 1.9), Color(0.5,0.52,0.6))
		var rune := box(pil, Vector3(0, ph*0.62, 0.74), Vector3(0.5, 1.6, 0.08), Color(0.4,0.85,1.0))
		rune.material_override.emission_enabled = true; rune.material_override.emission = Color(0.3,0.75,1.0)
	ruins_crystal = MeshInstance3D.new(); var rcm := PrismMesh.new(); rcm.size = Vector3(1.6, 3.2, 1.6)
	ruins_crystal.mesh = rcm
	var rcmat := mat(Color(0.45,0.85,1.0)); rcmat.emission_enabled = true; rcmat.emission = Color(0.35,0.8,1.0)
	rcmat.emission_energy_multiplier = 1.8; ruins_crystal.material_override = rcmat
	ruins_crystal.position.y = 4.2; ruins.add_child(ruins_crystal)
	ruins_ring = MeshInstance3D.new(); var rrm := TorusMesh.new(); rrm.inner_radius = 3.4; rrm.outer_radius = 3.8
	ruins_ring.mesh = rrm
	var rrmat := mat(Color(1.0,0.85,0.4)); rrmat.emission_enabled = true; rrmat.emission = Color(1.0,0.8,0.35)
	ruins_ring.material_override = rrmat; ruins_ring.rotation.x = PI/2 - 0.4; ruins_ring.position.y = 4.2; ruins.add_child(ruins_ring)
	var beam := MeshInstance3D.new(); var bem := CylinderMesh.new()
	bem.top_radius = 0.55; bem.bottom_radius = 1.1; bem.height = 60
	beam.mesh = bem; var bmat2 := mat(Color(0.55,0.9,1.0,0.28)); bmat2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat2.emission_enabled = true; bmat2.emission = Color(0.5,0.85,1.0)
	beam.material_override = bmat2; beam.position.y = 34; beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ruins.add_child(beam)
	var rl := OmniLight3D.new(); rl.light_color = Color(0.55,0.85,1.0); rl.omni_range = 26; rl.position.y = 5; ruins.add_child(rl)
	var rlab := Label3D.new(); rlab.text = "観測遺跡"; rlab.font_size = 96; rlab.position.y = 9.5
	rlab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; ruins.add_child(rlab)
	# 風車（村の北東の目印・羽根が回る）
	var wm := Node3D.new(); wm.position = Vector3(36, 0, -30); wm.rotation.y = -0.6; add_child(wm)
	var wm_tower := MeshInstance3D.new(); var wtm := CylinderMesh.new()
	wtm.top_radius = 1.6; wtm.bottom_radius = 2.6; wtm.height = 11; wm_tower.mesh = wtm
	wm_tower.material_override = mat(Color(0.93, 0.88, 0.78)); wm_tower.position.y = 5.5; wm.add_child(wm_tower)
	var wm_roof := MeshInstance3D.new(); var wrm := CylinderMesh.new()
	wrm.top_radius = 0.05; wrm.bottom_radius = 2.2; wrm.height = 2.6; wm_roof.mesh = wrm
	wm_roof.material_override = mat(Color(0.55, 0.3, 0.2)); wm_roof.position.y = 12.2; wm.add_child(wm_roof)
	box(wm, Vector3(0, 1.4, 2.35), Vector3(1.2, 2.8, 0.15), Color(0.42, 0.28, 0.16))
	for wy in [4.5, 7.5]:
		var ww := box(wm, Vector3(0, wy, 1.95), Vector3(0.9, 1.1, 0.12), Color(1.0, 0.85, 0.45))
		ww.material_override.emission_enabled = true; ww.material_override.emission = Color(1.0, 0.8, 0.4)
	windmill_blades = Node3D.new(); windmill_blades.position = Vector3(0, 10.2, 2.1); wm.add_child(windmill_blades)
	for bi in 4:
		var blade := Node3D.new(); blade.rotation.z = TAU * bi / 4.0; windmill_blades.add_child(blade)
		box(blade, Vector3(0, 2.6, 0), Vector3(0.22, 5.4, 0.12), Color(0.5, 0.38, 0.24))
		box(blade, Vector3(0.85, 3.6, 0.05), Vector3(1.5, 3.4, 0.06), Color(0.97, 0.95, 0.9))
	var wm_hub := MeshInstance3D.new(); wm_hub.mesh = _sphere(0.45)
	wm_hub.material_override = mat(Color(0.72, 0.26, 0.2)); windmill_blades.add_child(wm_hub)
	_outline_tree(wm, 0.05)  # Ver69: 風車の塔・屋根・羽根にも輪郭線（家・木・屋台と絵柄を揃える）
	# 花畑（MultiMesh・村の南西〜池方面に色とりどり）
	var flmm := MultiMesh.new(); flmm.transform_format = MultiMesh.TRANSFORM_3D; flmm.use_colors = true
	var flmesh := SphereMesh.new(); flmesh.radius = 0.16; flmesh.height = 0.3
	flmesh.radial_segments = 8; flmesh.rings = 5; flmm.mesh = flmesh; flmm.instance_count = 420
	var flcols := [Color(1, 0.45, 0.6), Color(1, 0.85, 0.3), Color(0.75, 0.55, 1), Color(1, 1, 1), Color(1, 0.55, 0.3)]
	for i in 420:
		var fa2 := rng.randf() * TAU; var fd := rng.randf_range(2, 26)
		var fp := Vector3(-38 + cos(fa2) * fd, 0.42, 34 + sin(fa2) * fd * 0.8)
		fp.y = _terrain_h(fp.x, fp.z) + 0.42
		flmm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.8, 1.6)), fp))
		flmm.set_instance_color(i, flcols[i % 5])
	var flmmi := MultiMeshInstance3D.new(); flmmi.multimesh = flmm
	var flmmat := mat(Color(1, 1, 1)); flmmat.emission_enabled = true; flmmat.emission = Color(0.35, 0.3, 0.3)
	flmmi.material_override = flmmat
	flmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(flmmi)
	# 蝶（花畑と広場の周りを舞う）
	var bf_cols := [Color(1, 0.6, 0.8), Color(0.5, 0.8, 1), Color(1, 0.85, 0.35), Color(0.8, 0.6, 1)]
	for i in 14:
		var bf := Node3D.new()
		var bc: Color = bf_cols[i % 4]
		for sx3 in [-1, 1]:
			var wing2 := box(bf, Vector3(sx3 * 0.22, 0, 0), Vector3(0.42, 0.03, 0.3), bc)
			wing2.name = "w%d" % sx3
		box(bf, Vector3(0, 0, 0), Vector3(0.08, 0.08, 0.36), Color(0.2, 0.16, 0.24))
		var home := Vector3(-38, 1.4, 34) if i < 9 else Vector3(0, 1.6, 0)
		bf.position = home + Vector3(rng.randf_range(-8, 8), rng.randf_range(0, 1.5), rng.randf_range(-8, 8))
		add_child(bf)
		butterflies.append({"node": bf, "home": home, "t": rng.randf() * 20.0})
	# 蛍（夜だけ光る・池と花畑の周り）
	fireflies = CPUParticles3D.new(); fireflies.amount = 70; fireflies.lifetime = 5.0
	fireflies.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fireflies.emission_box_extents = Vector3(45, 2.0, 35)
	fireflies.direction = Vector3(0, 1, 0); fireflies.spread = 180.0
	fireflies.initial_velocity_min = 0.25; fireflies.initial_velocity_max = 0.7
	fireflies.gravity = Vector3.ZERO
	fireflies.scale_amount_min = 0.05; fireflies.scale_amount_max = 0.1
	fireflies.color = Color(0.85, 1.0, 0.45)
	fireflies.position = Vector3(-50, 1.6, 45); fireflies.emitting = false; add_child(fireflies)
	# 屋台2軒（広場の賑わい・縞模様の屋根と品物）とバナー旗（風で揺れる）
	for si in 2:
		var stall := Node3D.new()
		stall.position = Vector3(-11.0 + si * 22.0, 0, 6.0); stall.rotation.y = 0.5 - si * 1.0; add_child(stall)
		box(stall, Vector3(0, 0.55, 0), Vector3(3.6, 1.1, 1.6), Color(0.55, 0.38, 0.24))
		box(stall, Vector3(0, 1.15, 0), Vector3(3.8, 0.12, 1.8), Color(0.72, 0.52, 0.34))
		for px in [-1.7, 1.7]:
			for pz in [-0.75, 0.75]:
				box(stall, Vector3(px, 1.9, pz), Vector3(0.16, 2.6, 0.16), Color(0.45, 0.32, 0.2))
		var roof_cols := [Color(0.9, 0.35, 0.4), Color(0.35, 0.65, 0.95)]
		for ri in 6:
			var stripe := box(stall, Vector3(-1.85 + ri * 0.74, 3.25, 0), Vector3(0.74, 0.1, 2.5), roof_cols[si] if ri % 2 == 0 else Color(0.98, 0.96, 0.9))
			stripe.rotation.z = 0.16
		var goods_cols := [Color(0.95, 0.5, 0.3), Color(0.5, 0.85, 0.4), Color(0.95, 0.8, 0.3), Color(0.7, 0.5, 0.95)]
		for gi in 8:
			var good := MeshInstance3D.new(); good.mesh = _sphere(0.24)
			good.material_override = mat(goods_cols[gi % 4])
			good.position = Vector3(-1.4 + (gi % 4) * 0.9, 1.45, -0.35 + (gi / 4) * 0.7); stall.add_child(good)
		box(stall, Vector3(2.3, 0.4, 0.6), Vector3(0.8, 0.8, 0.8), Color(0.62, 0.46, 0.3))
		var barrel := MeshInstance3D.new(); var bcm := CylinderMesh.new()
		bcm.top_radius = 0.42; bcm.bottom_radius = 0.42; bcm.height = 1.0; barrel.mesh = bcm
		barrel.material_override = mat(Color(0.5, 0.36, 0.22)); barrel.position = Vector3(-2.4, 0.5, 0.5); stall.add_child(barrel)
	var banner_cols := [Color(0.9, 0.35, 0.4), Color(0.35, 0.65, 0.95), Color(0.95, 0.8, 0.3), Color(0.55, 0.85, 0.5)]
	for bi2 in 8:
		var ba := TAU * bi2 / 8.0
		var pole := Node3D.new(); pole.position = Vector3(cos(ba) * 13.5, 0, sin(ba) * 13.5); add_child(pole)
		box(pole, Vector3(0, 2.6, 0), Vector3(0.18, 5.2, 0.18), Color(0.45, 0.32, 0.2))
		var flag := box(pole, Vector3(0.62, 4.65, 0), Vector3(1.25, 0.7, 0.06), banner_cols[bi2 % 4])
		var orb := MeshInstance3D.new(); orb.mesh = _sphere(0.22)
		orb.material_override = mat(Color(1.0, 0.85, 0.4)); orb.material_override.emission_enabled = true
		orb.material_override.emission = Color(1.0, 0.8, 0.35); orb.position = Vector3(0, 5.35, 0); pole.add_child(orb)
		banners.append({"flag": flag, "t": rng.randf() * 10.0})
	# 石灯籠6基（広場の道しるべ・夜に光る）と花プランター4基
	for li in 6:
		var la := TAU * li / 6.0 + 0.26
		var lan := Node3D.new(); lan.position = Vector3(cos(la) * 17.5, 0, sin(la) * 17.5); add_child(lan)
		box(lan, Vector3(0, 0.25, 0), Vector3(0.9, 0.5, 0.9), Color(0.55, 0.57, 0.6))
		box(lan, Vector3(0, 1.0, 0), Vector3(0.34, 1.1, 0.34), Color(0.62, 0.64, 0.67))
		box(lan, Vector3(0, 1.72, 0), Vector3(0.78, 0.5, 0.78), Color(0.58, 0.6, 0.63))
		var lorb := MeshInstance3D.new(); lorb.mesh = _sphere(0.24)
		lorb.material_override = mat(Color(1.0, 0.82, 0.45)); lorb.material_override.emission_enabled = true
		lorb.material_override.emission = Color(1.0, 0.75, 0.35); lorb.position = Vector3(0, 1.72, 0); lan.add_child(lorb)
		lantern_orbs.append(lorb)
		var lroof := MeshInstance3D.new(); var lrm := CylinderMesh.new()
		lrm.top_radius = 0.05; lrm.bottom_radius = 0.85; lrm.height = 0.55; lroof.mesh = lrm
		lroof.material_override = mat(Color(0.42, 0.45, 0.5)); lroof.position = Vector3(0, 2.25, 0); lan.add_child(lroof)
	for fi2 in 4:
		var fa := TAU * fi2 / 4.0 + 0.78
		var planter := Node3D.new(); planter.position = Vector3(cos(fa) * 10.5, 0, sin(fa) * 10.5); add_child(planter)
		box(planter, Vector3(0, 0.3, 0), Vector3(2.2, 0.6, 0.9), Color(0.6, 0.42, 0.28))
		box(planter, Vector3(0, 0.65, 0), Vector3(2.05, 0.14, 0.75), Color(0.32, 0.22, 0.14))
		var v24_flower_cols := [Color(1.0, 0.5, 0.65), Color(1.0, 0.85, 0.35), Color(0.75, 0.6, 1.0), Color(1.0, 1.0, 1.0)]
		for fj in 6:
			var fl2 := MeshInstance3D.new(); fl2.mesh = _sphere(0.17)
			fl2.material_override = mat(v24_flower_cols[(fi2 + fj) % 4])
			fl2.position = Vector3(-0.85 + fj * 0.34, 0.92, 0.18 if fj % 2 == 0 else -0.18); planter.add_child(fl2)
			box(planter, Vector3(-0.85 + fj * 0.34, 0.78, 0.18 if fj % 2 == 0 else -0.18), Vector3(0.05, 0.28, 0.05), Color(0.25, 0.6, 0.3))
	# Ver27: 広場のベンチ4基と南入口の花のアーチ（村の入口の目印）
	for bni in 4:
		var ba2 := TAU * bni / 4.0 + 0.4
		var bench := Node3D.new(); bench.position = Vector3(cos(ba2) * 7.2, 0, sin(ba2) * 7.2)
		bench.rotation.y = -ba2 + PI / 2.0; add_child(bench)
		box(bench, Vector3(0, 0.48, 0), Vector3(2.0, 0.14, 0.55), Color(0.62, 0.46, 0.3))
		box(bench, Vector3(0, 0.92, -0.3), Vector3(2.0, 0.12, 0.1), Color(0.62, 0.46, 0.3))
		for bx in [-0.85, 0.85]:
			box(bench, Vector3(bx, 0.24, 0), Vector3(0.14, 0.48, 0.5), Color(0.4, 0.3, 0.2))
			box(bench, Vector3(bx, 0.7, -0.3), Vector3(0.12, 0.6, 0.1), Color(0.4, 0.3, 0.2))
	var arch := Node3D.new(); arch.position = Vector3(0, 0, 21.5); add_child(arch)
	for ax in [-2.6, 2.6]:
		box(arch, Vector3(ax, 2.2, 0), Vector3(0.42, 4.4, 0.42), Color(0.55, 0.4, 0.26))
		for vi in 5:
			var vine := MeshInstance3D.new(); vine.mesh = _sphere(0.3)
			vine.material_override = mat(Color(0.35, 0.72, 0.38))
			vine.position = Vector3(ax + sin(vi * 2.1) * 0.32, 0.7 + vi * 0.85, cos(vi * 2.1) * 0.32); arch.add_child(vine)
	box(arch, Vector3(0, 4.55, 0), Vector3(6.2, 0.4, 0.5), Color(0.6, 0.44, 0.28))
	var arch_cols := [Color(1.0, 0.55, 0.7), Color(1.0, 0.85, 0.4), Color(0.75, 0.6, 1.0), Color(1.0, 1.0, 1.0)]
	for afi in 14:
		var afl := MeshInstance3D.new(); afl.mesh = _sphere(0.24)
		afl.material_override = mat(arch_cols[afi % 4])
		afl.position = Vector3(-2.9 + afi * 0.45, 4.85 + sin(afi * 1.3) * 0.14, 0.3 if afi % 2 == 0 else -0.3); arch.add_child(afl)
	# Ver27: 噴水の水しぶき（常時・軽量）と桜吹雪
	var fountain_pt := CPUParticles3D.new(); fountain_pt.amount = 90; fountain_pt.lifetime = 1.15
	fountain_pt.direction = Vector3(0, 1, 0); fountain_pt.spread = 24.0
	fountain_pt.initial_velocity_min = 4.2; fountain_pt.initial_velocity_max = 5.6
	fountain_pt.gravity = Vector3(0, -9.5, 0); fountain_pt.scale_amount_min = 0.05; fountain_pt.scale_amount_max = 0.11
	fountain_pt.color = Color(0.65, 0.88, 1.0, 0.85); fountain_pt.position = Vector3(0, 2.1, 0)
	add_child(fountain_pt); fountain_pt.emitting = true
	var petal_pt := CPUParticles3D.new(); petal_pt.amount = 70; petal_pt.lifetime = 6.0
	petal_pt.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; petal_pt.emission_box_extents = Vector3(26, 1, 26)
	petal_pt.direction = Vector3(0.35, -1, 0.15); petal_pt.spread = 35.0
	petal_pt.initial_velocity_min = 0.7; petal_pt.initial_velocity_max = 1.4
	petal_pt.gravity = Vector3(0, -0.55, 0); petal_pt.scale_amount_min = 0.06; petal_pt.scale_amount_max = 0.12
	petal_pt.color = Color(1.0, 0.75, 0.85, 0.9); petal_pt.position = Vector3(0, 7.5, 0)
	add_child(petal_pt); petal_pt.emitting = true
	# Ver27: 夜空の星（MultiMesh 220個・昼は消えて夜に光る）
	var star_mm := MultiMesh.new(); star_mm.transform_format = MultiMesh.TRANSFORM_3D
	var star_mesh := SphereMesh.new(); star_mesh.radius = 0.55; star_mesh.height = 1.1; star_mesh.radial_segments = 6; star_mesh.rings = 3
	star_mm.mesh = star_mesh; star_mm.instance_count = 220
	for sti in 220:
		var sth := rng.randf() * TAU; var stp := rng.randf_range(0.18, 1.35)
		var stpos := Vector3(cos(sth) * cos(stp), sin(stp), sin(sth) * cos(stp)) * 330.0
		star_mm.set_instance_transform(sti, Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.6, 1.7)), stpos))
	var star_mmi := MultiMeshInstance3D.new(); star_mmi.multimesh = star_mm
	star_mat = mat(Color(1, 1, 1, 0.0)); star_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	star_mat.emission_enabled = true; star_mat.emission = Color(1.0, 0.97, 0.88)
	star_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	star_mmi.material_override = star_mat; star_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(star_mmi)
	# Ver29: 池の波紋（広がって消える輪3つ・軽量）
	for ri2 in 3:
		var rip := MeshInstance3D.new(); var rim := TorusMesh.new()
		rim.inner_radius = 0.92; rim.outer_radius = 1.0; rip.mesh = rim
		var rimat := mat(Color(0.75, 0.94, 1.0, 0.55)); rimat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rimat.emission_enabled = true; rimat.emission = Color(0.5, 0.85, 1.0)
		rip.material_override = rimat; rip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rip.position = pond_pos + Vector3(-6.0 + ri2 * 6.0, 0.56, -4.0 + ri2 * 3.5)
		add_child(rip); pond_ripples.append({"node": rip, "mat": rimat, "t": ri2 * 0.37})
	# Ver29: 広場の方位盤（噴水周りの金色の十字と星印）
	for ci2 in 4:
		var ca2 := TAU * ci2 / 4.0
		var spoke := box(self, Vector3(cos(ca2) * 5.2, 0.16, sin(ca2) * 5.2), Vector3(4.6, 0.05, 0.42), Color(0.85, 0.68, 0.32))
		spoke.rotation.y = -ca2; spoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var tip := MeshInstance3D.new(); tip.mesh = _sphere(0.34)
		tip.material_override = mat(Color(0.95, 0.8, 0.35)); tip.scale = Vector3(1, 0.35, 1)
		tip.position = Vector3(cos(ca2) * 7.8, 0.2, sin(ca2) * 7.8); add_child(tip)
	# Ver29: 空を旋回する鳥7羽（羽ばたき付き・軽量）
	for bi3 in 7:
		var bird := Node3D.new(); add_child(bird)
		for sx4 in [-1, 1]:
			var bw := box(bird, Vector3(sx4 * 0.55, 0, 0), Vector3(1.15, 0.06, 0.42), Color(0.32, 0.42, 0.62))
			bw.name = "bw%d" % sx4
		box(bird, Vector3(0, 0, 0), Vector3(0.34, 0.2, 0.85), Color(0.92, 0.94, 0.98))
		birds.append({"node": bird, "r": 42.0 + bi3 * 7.0, "h": 30.0 + bi3 * 2.4, "t": bi3 * 0.9})
	# Ver33: 池の上に虹（半透明の弧7色・昼に濃く夜に薄く）
	var rainbow_cols := [Color(1,0.35,0.35), Color(1,0.6,0.25), Color(1,0.9,0.3), Color(0.4,0.9,0.45), Color(0.35,0.65,1), Color(0.45,0.4,0.95), Color(0.75,0.45,0.95)]
	for rbi in rainbow_cols.size():
		var arc := MeshInstance3D.new(); var atm := TorusMesh.new()
		atm.inner_radius = 26.0 - rbi * 0.85; atm.outer_radius = 26.8 - rbi * 0.85
		atm.rings = 40; atm.ring_segments = 6; arc.mesh = atm
		var arc_c: Color = rainbow_cols[rbi]; arc_c.a = 0.34
		var arc_mat := mat(arc_c); arc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		arc_mat.emission_enabled = true; arc_mat.emission = rainbow_cols[rbi]
		arc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		arc.material_override = arc_mat; arc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arc.position = pond_pos + Vector3(0, -2.0, -14); arc.rotation_degrees = Vector3(90, 28, 0)  # Ver33: 虹は縦に立てる
		add_child(arc); rainbow_mats.append(arc_mat)
	# Ver33: 浮遊する星の島3つ（ゆっくり上下・回転する結晶付き、文明スケールの伏線）
	for fii in 3:
		var isl := Node3D.new()
		var isl_base: Vector3 = [Vector3(-120, 34, -40), Vector3(95, 42, -95), Vector3(30, 50, 130)][fii]
		isl.position = isl_base; add_child(isl)
		var rock := MeshInstance3D.new(); var rkm := CylinderMesh.new()
		rkm.top_radius = 7.0 - fii; rkm.bottom_radius = 0.6; rkm.height = 7.0; rock.mesh = rkm
		rock.material_override = mat(Color(0.52, 0.48, 0.46)); rock.position.y = -3.5; isl.add_child(rock)
		var top := MeshInstance3D.new(); var tpm := CylinderMesh.new()
		tpm.top_radius = 7.2 - fii; tpm.bottom_radius = 7.0 - fii; tpm.height = 0.7; top.mesh = tpm
		top.material_override = mat(Color(0.34, 0.66, 0.32)); isl.add_child(top)
		for cri2 in 3:
			var cry := MeshInstance3D.new(); var crm := CylinderMesh.new()
			crm.top_radius = 0.02; crm.bottom_radius = 0.55; crm.height = 3.2 + cri2 * 0.7; cry.mesh = crm
			var cry_mat := mat(Color(0.55, 0.85, 1.0)); cry_mat.emission_enabled = true
			cry_mat.emission = Color(0.4, 0.75, 1.0); cry.material_override = cry_mat
			var cra := TAU * cri2 / 3.0 + fii
			cry.position = Vector3(cos(cra) * 3.4, 1.9, sin(cra) * 3.4); cry.rotation.z = cos(cra) * 0.28
			isl.add_child(cry)
		var isl_light := OmniLight3D.new(); isl_light.light_color = Color(0.55, 0.8, 1.0)
		isl_light.omni_range = 26; isl_light.position.y = 3; isl.add_child(isl_light)
		float_islands.append({"node": isl, "base": isl_base, "phase": fii * 2.1})
	# Ver33: ストーリー目的ビーコン（金色の光柱＋浮遊する菱形。目的地が遠くからでも分かる）
	objective_beacon = MeshInstance3D.new(); var obm := CylinderMesh.new()
	obm.top_radius = 0.8; obm.bottom_radius = 1.6; obm.height = 46.0; objective_beacon.mesh = obm
	var ob_mat := mat(Color(1.0, 0.85, 0.35, 0.48)); ob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ob_mat.emission_enabled = true; ob_mat.emission = Color(1.0, 0.8, 0.3)
	ob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	objective_beacon.material_override = ob_mat
	objective_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	objective_beacon.visible = false; add_child(objective_beacon)
	objective_gem = MeshInstance3D.new(); var ogm := PrismMesh.new(); ogm.size = Vector3(0.9, 1.5, 0.9)
	objective_gem.mesh = ogm
	var og_mat := mat(Color(1.0, 0.88, 0.4)); og_mat.emission_enabled = true; og_mat.emission = Color(1.0, 0.82, 0.3)
	objective_gem.material_override = og_mat; objective_gem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	objective_gem.visible = false; add_child(objective_gem)
	# Ver36: 広場を囲む提灯飾り（星祭りの雰囲気。共有マテリアルで軽量、ゆっくり揺れる）
	var lantern_cols := [Color(1.0,0.72,0.35), Color(1.0,0.55,0.65), Color(0.55,0.85,1.0), Color(1.0,0.9,0.5)]
	var lantern_mats: Array = []
	for lc in lantern_cols:
		var lm2 := mat(lc); lm2.emission_enabled = true; lm2.emission = lc; lm2.emission_energy_multiplier = 0.9
		lantern_mats.append(lm2)
	for seg in 8:
		var a0 := TAU * seg / 8.0; var a1 := TAU * (seg + 1) / 8.0
		var p0 := Vector3(cos(a0), 0, sin(a0)) * 10.6; var p1 := Vector3(cos(a1), 0, sin(a1)) * 10.6
		for k in 7:
			var t01 := (k + 1) / 8.0
			var lp2: Vector3 = p0.lerp(p1, t01)
			lp2.y = 4.35 - sin(t01 * PI) * 0.75
			var lant := MeshInstance3D.new(); var lsm := SphereMesh.new()
			lsm.radius = 0.21; lsm.height = 0.42; lsm.radial_segments = 8; lsm.rings = 5
			lant.mesh = lsm; lant.material_override = lantern_mats[(seg + k) % 4]
			lant.scale = Vector3(1.0, 1.25, 1.0); lant.position = lp2
			lant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(lant)
			lanterns.append({"node": lant, "base": lp2, "phase": seg * 0.9 + k * 0.55})
	# Ver37: 広場の三角旗ガーランド（星祭りの賑わい。旗は風で揺れる）
	var pennant_cols := [Color(0.95,0.4,0.45), Color(0.4,0.7,1.0), Color(1.0,0.85,0.35), Color(0.55,0.9,0.55), Color(0.8,0.6,1.0)]
	var pennant_mats: Array = []
	for pc2 in pennant_cols: pennant_mats.append(mat(pc2))
	for seg2 in 8:
		var pa0 := TAU * seg2 / 8.0 + 0.39; var pa1 := TAU * (seg2 + 1) / 8.0 + 0.39
		var pp0 := Vector3(cos(pa0), 0, sin(pa0)) * 13.5; var pp1 := Vector3(cos(pa1), 0, sin(pa1)) * 13.5
		for k2 in 6:
			var pt01 := (k2 + 1) / 7.0
			var ppos: Vector3 = pp0.lerp(pp1, pt01)
			ppos.y = 5.15 - sin(pt01 * PI) * 0.85
			var pen := MeshInstance3D.new(); var penm := PrismMesh.new()
			penm.size = Vector3(0.62, 0.78, 0.05); pen.mesh = penm
			pen.material_override = pennant_mats[(seg2 + k2) % 5]
			pen.position = ppos; pen.rotation = Vector3(PI, -atan2(pp1.x - pp0.x, pp1.z - pp0.z) + PI / 2.0, 0)
			pen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(pen)
			pennants.append({"node": pen, "phase": seg2 * 1.3 + k2 * 0.7, "base_z": 0.0})
	# Ver37: 道の石畳（MultiMeshで軽量。道が単色帯でなく石の並びに見える）
	var slab_mm := MultiMesh.new(); slab_mm.transform_format = MultiMesh.TRANSFORM_3D; slab_mm.use_colors = true
	var slab_mesh := CylinderMesh.new(); slab_mesh.top_radius = 0.85; slab_mesh.bottom_radius = 0.95; slab_mesh.height = 0.09
	slab_mesh.radial_segments = 7; slab_mm.mesh = slab_mesh; slab_mm.instance_count = 160
	var slab_cols := [Color(0.68,0.62,0.52), Color(0.6,0.55,0.47), Color(0.74,0.68,0.57)]
	var slab_i := 0
	for dir2 in [Vector3(1,0,0), Vector3(-1,0,0), Vector3(0,0,1), Vector3(0,0,-1)]:
		var side2 := Vector3(dir2.z, 0, dir2.x)
		for k3 in 20:
			for sgn2 in [-1, 1]:
				var spos: Vector3 = dir2 * (13.0 + k3 * 4.6) + side2 * sgn2 * 0.85
				spos.y = 0.07
				var ssc := 0.85 + fmod(k3 * 0.37 + (0.2 if sgn2 > 0 else 0.0), 0.4)
				slab_mm.set_instance_transform(slab_i, Transform3D(Basis(Vector3.UP, k3 * 0.7 + sgn2).scaled(Vector3(ssc, 1.0, ssc)), spos))
				slab_mm.set_instance_color(slab_i, slab_cols[slab_i % 3]); slab_i += 1
	var slab_mmi := MultiMeshInstance3D.new(); slab_mmi.multimesh = slab_mm
	slab_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(slab_mmi)
	# Ver38: 広場の星飾り（金色の星が輪を描いて浮遊し、星祭りの中心が分かる）
	var star_orn_mat := mat(Color(1.0, 0.82, 0.3)); star_orn_mat.emission_enabled = true; star_orn_mat.emission = Color(1.0, 0.75, 0.25); star_orn_mat.emission_energy_multiplier = 1.2
	for psi in 8:
		var porn := MeshInstance3D.new(); var pom2 := PrismMesh.new(); pom2.size = Vector3(0.72, 1.1, 0.22); porn.mesh = pom2
		porn.material_override = star_orn_mat; porn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add_outline(porn, 0.03)  # Ver90: 広場の星飾りにも輪郭線（広場まわりと絵柄を揃える）
		add_child(porn); plaza_stars.append({"node": porn, "phase": psi * TAU / 8.0})
	# Ver36: 夜空の流れ星（昼は消え、夜に周期的に流れる）
	for si in 3:
		var sstar := MeshInstance3D.new(); var ssm := BoxMesh.new(); ssm.size = Vector3(7.0, 0.14, 0.14)
		sstar.mesh = ssm
		var ssmat := mat(Color(1,1,1,0.0)); ssmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ssmat.emission_enabled = true; ssmat.emission = Color(0.9,0.95,1.0); ssmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sstar.material_override = ssmat; sstar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(sstar)
		shooting_stars.append({"node": sstar, "mat": ssmat, "phase": si * 2.7, "seed": si * 37.0})
	# Ver41: 空を漂う気球（遠くからでも見える目印・ゆっくり周回して上下する）
	balloon = Node3D.new(); add_child(balloon)
	for bi in 8:
		var bseg := MeshInstance3D.new(); var bsm := SphereMesh.new()
		bsm.radius = 6.0; bsm.height = 12.0; bsm.radial_segments = 24; bsm.rings = 12
		bseg.mesh = bsm
		bseg.material_override = mat(Color(0.92, 0.3, 0.32) if bi % 2 == 0 else Color(0.97, 0.95, 0.9))
		bseg.scale = Vector3(0.42, 1.05, 1.0)
		var bang := TAU * bi / 8.0
		bseg.position = Vector3(cos(bang) * 3.4, 0, sin(bang) * 3.4)
		bseg.rotation.y = -bang
		balloon.add_child(bseg)
	var bband := MeshInstance3D.new(); var bbm := TorusMesh.new()
	bbm.inner_radius = 5.2; bbm.outer_radius = 5.9; bband.mesh = bbm
	bband.material_override = mat(Color(0.95, 0.78, 0.3)); bband.position.y = -1.2; balloon.add_child(bband)
	box(balloon, Vector3(0, -8.6, 0), Vector3(2.2, 1.6, 2.2), Color(0.55, 0.38, 0.2))
	for bx in [-1.0, 1.0]:
		for bz in [-1.0, 1.0]:
			var rope := box(balloon, Vector3(bx * 1.6, -6.4, bz * 1.6), Vector3(0.12, 3.6, 0.12), Color(0.4, 0.3, 0.2))
			rope.rotation.z = bx * 0.22; rope.rotation.x = -bz * 0.22
	balloon.position = Vector3(85, 46, -40)
	# Ver41: 池の睡蓮（葉が浮かんで揺れ、蓮の花が咲く）
	var rng_lily := RandomNumberGenerator.new(); rng_lily.seed = 20261219
	for li in 9:
		var la := rng_lily.randf() * TAU; var ld := rng_lily.randf_range(3.0, 13.5)
		var pad := MeshInstance3D.new(); var ldm := CylinderMesh.new()
		ldm.top_radius = rng_lily.randf_range(0.7, 1.15); ldm.bottom_radius = ldm.top_radius * 0.85; ldm.height = 0.12
		pad.mesh = ldm; pad.material_override = mat(Color(0.24, 0.62, 0.34))
		pad.position = pond_pos + Vector3(cos(la) * ld, 0.32, sin(la) * ld)
		pad.rotation.y = rng_lily.randf() * TAU
		add_child(pad)
		var lotus: MeshInstance3D = null
		if li % 3 == 0:
			lotus = MeshInstance3D.new(); var ltm := SphereMesh.new()
			ltm.radius = 0.34; ltm.height = 0.62; lotus.mesh = ltm
			lotus.material_override = mat(Color(1.0, 0.62, 0.78))
			lotus.position = pad.position + Vector3(0.25, 0.34, 0.1)
			lotus.scale = Vector3(1.0, 1.15, 1.0)
			add_child(lotus)
		lily_pads.append({"node": pad, "lotus": lotus, "phase": rng_lily.randf() * TAU, "base_y": 0.32})
	# Ver42: 2つ目の町「星見の里」（今の町のコピー配置。施設はストーリー進行で解放する前提で準備中）
	var stown := Node3D.new(); stown.position = second_town_pos; add_child(stown)
	var splaza := MeshInstance3D.new(); var spm := CylinderMesh.new()
	spm.top_radius = 11.5; spm.bottom_radius = 11.5; spm.height = 0.12
	splaza.mesh = spm; splaza.material_override = mat(Color(0.70, 0.66, 0.58)); splaza.position.y = 0.06; stown.add_child(splaza)
	var sbasin := MeshInstance3D.new(); var sbm := CylinderMesh.new()
	sbm.top_radius = 2.0; sbm.bottom_radius = 2.3; sbm.height = 0.9
	sbasin.mesh = sbm; sbasin.material_override = mat(Color(0.72, 0.74, 0.8)); sbasin.position.y = 0.45; stown.add_child(sbasin)
	var swater := MeshInstance3D.new(); var swm := CylinderMesh.new()
	swm.top_radius = 1.75; swm.bottom_radius = 1.75; swm.height = 0.18
	swater.mesh = swm; swater.material_override = mat(Color(0.35, 0.75, 1.0, 0.85))
	swater.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; swater.position.y = 0.92; stown.add_child(swater)
	box(stown, Vector3(0, 1.5, 0), Vector3(0.55, 1.4, 0.55), Color(0.72, 0.74, 0.8))
	for hi2 in 6:
		var ha2 := TAU * hi2 / 6.0 + 0.35
		var house2 := Node3D.new(); house2.position = Vector3(cos(ha2) * 18, 0, sin(ha2) * 18); house2.rotation.y = -ha2; stown.add_child(house2)
		var wall2 := box(house2, Vector3(0, 1.5, 0), Vector3(5, 3, 4), Color(0.94, 0.90, 0.84))
		var roof2 := MeshInstance3D.new(); var pm3 := PrismMesh.new(); pm3.size = Vector3(5.8, 1.8, 4.8); roof2.mesh = pm3
		roof2.material_override = mat(Color(0.25, 0.38, 0.62)); roof2.position.y = 3.9; house2.add_child(roof2)
		_add_outline(wall2, 0.035); _add_outline(roof2, 0.035)  # Ver66: 星見の里の家にも輪郭線
		box(house2, Vector3(0, 1.0, 2.05), Vector3(1.1, 2.0, 0.1), Color(0.4, 0.25, 0.15))
		for wx2 in [-1.6, 1.6]:
			var win2 := box(house2, Vector3(wx2, 1.7, 2.05), Vector3(0.8, 0.8, 0.1), Color(1.0, 0.85, 0.45))
			win2.material_override.emission_enabled = true; win2.material_override.emission = Color(1.0, 0.8, 0.4)
			window_mats.append(win2.material_override)
		box(house2, Vector3(0, 0.18, 0), Vector3(5.4, 0.36, 4.4), Color(0.62, 0.58, 0.54))
	for li2 in 8:
		var la3 := TAU * li2 / 8.0
		var lamp2 := Node3D.new(); lamp2.position = Vector3(cos(la3) * 10.2, 0, sin(la3) * 10.2); stown.add_child(lamp2)
		var pole2 := MeshInstance3D.new(); var pom2 := CylinderMesh.new()
		pom2.top_radius = 0.09; pom2.bottom_radius = 0.13; pom2.height = 3.4
		pole2.mesh = pom2; pole2.material_override = mat(Color(0.25, 0.22, 0.28)); pole2.position.y = 1.7; lamp2.add_child(pole2)
		var bulb2 := MeshInstance3D.new(); var bum2 := SphereMesh.new(); bum2.radius = 0.34; bum2.height = 0.68
		bulb2.mesh = bum2
		var lbmat2 := mat(Color(0.75, 0.88, 1.0)); lbmat2.emission_enabled = true; lbmat2.emission = Color(0.6, 0.8, 1.0); lbmat2.emission_energy_multiplier = 1.6
		bulb2.material_override = lbmat2; bulb2.position.y = 3.6; lamp2.add_child(bulb2)
		if li2 % 2 == 0:
			var ll2 := OmniLight3D.new(); ll2.light_color = Color(0.75, 0.88, 1.0); ll2.omni_range = 15; ll2.light_energy = 0.0; ll2.position.y = 3.6; lamp2.add_child(ll2)
			lamp_lights.append(ll2)
	var sroad := box(self, second_town_pos * 0.5 + Vector3(0, 0.03, 0), Vector3(128, 0.06, 3.2), Color(0.62, 0.53, 0.38))
	sroad.rotation.y = -atan2(second_town_pos.z, second_town_pos.x)
	sroad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sign2 := Node3D.new(); sign2.position = second_town_pos + Vector3(-13, 0, -7); add_child(sign2)
	box(sign2, Vector3(0, 1.1, 0), Vector3(0.22, 2.2, 0.22), Color(0.45, 0.32, 0.2))
	box(sign2, Vector3(0, 2.15, 0), Vector3(3.4, 1.0, 0.16), Color(0.55, 0.4, 0.25))
	var sign_lab := Label3D.new(); sign_lab.text = "星見の里\n（施設は準備中）"; sign_lab.font_size = 72; sign_lab.pixel_size = 0.0042
	sign_lab.modulate = Color(0.25, 0.16, 0.08); sign_lab.outline_size = 0
	sign_lab.position = Vector3(0, 2.15, 0.12); sign_lab.billboard = BaseMaterial3D.BILLBOARD_DISABLED; sign_lab.double_sided = false; sign2.add_child(sign_lab)  # Ver89: 板面固定
	# Ver42: 安全地帯の境界リング（金色・ゆっくり脈動。敵はここから中へ入らない）
	for tc2 in town_centers:
		var safring := MeshInstance3D.new(); var safm := TorusMesh.new()
		safm.inner_radius = TOWN_SAFE_R - 0.35; safm.outer_radius = TOWN_SAFE_R + 0.35
		safring.mesh = safm
		var safmat := mat(Color(1.0, 0.85, 0.4, 0.30)); safmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		safmat.emission_enabled = true; safmat.emission = Color(1.0, 0.8, 0.35)
		safring.material_override = safmat; safring.position = tc2 + Vector3(0, 0.18, 0)
		safring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(safring)
		safe_ring_mats.append(safmat)
	# プレイヤー（ちびみすと仮モデル：赤マフラー付きカプセル）
	player = CharacterBody3D.new(); player.position = Vector3(0,1.2,10); add_child(player)
	visual = Node3D.new(); player.add_child(visual)
	visual_body = Node3D.new(); visual.add_child(visual_body); build_root = visual_body
	_build_visual(0); _add_weapon_visual(0)
	var pcol := CollisionShape3D.new(); var pcs := CapsuleShape3D.new(); pcs.radius = 0.45; pcs.height = 1.5
	pcol.shape = pcs; player.add_child(pcol)
	cam = Camera3D.new(); add_child(cam)
	# Ver36: 柔らかい接地影（ジャンプ中は小さく薄くなり、着地点が分かる）
	blob_shadow = MeshInstance3D.new(); var bsm2 := CylinderMesh.new()
	bsm2.top_radius = 0.62; bsm2.bottom_radius = 0.62; bsm2.height = 0.03; bsm2.radial_segments = 20
	blob_shadow.mesh = bsm2
	var bsmat := mat(Color(0.05,0.1,0.08,0.34)); bsmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	blob_shadow.material_override = bsmat; blob_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(blob_shadow)
	# Ver29: 最寄りの敵を示す金色マーカー（攻撃の狙いが分かる）
	target_marker = MeshInstance3D.new(); var tmm := TorusMesh.new()
	tmm.inner_radius = 0.92; tmm.outer_radius = 1.05; target_marker.mesh = tmm
	var tmmat := mat(Color(1.0, 0.82, 0.3, 0.9)); tmmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tmmat.emission_enabled = true; tmmat.emission = Color(1.0, 0.75, 0.25)
	target_marker.material_override = tmmat; target_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	target_marker.visible = false; add_child(target_marker)
	var ui := CanvasLayer.new(); add_child(ui)
	# Ver29: 左上HUDの半透明下地（明るい空・草でも文字が読める）
	var hud_bg := Panel.new(); hud_bg.position = Vector2(8, 8); hud_bg.size = Vector2(672, 188)  # Ver42: バーは中央下へ移し左上は情報だけに
	hud_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hsb := StyleBoxFlat.new(); hsb.bg_color = Color(0.04, 0.08, 0.14, 0.42)
	hsb.corner_radius_top_left = 14; hsb.corner_radius_top_right = 14
	hsb.corner_radius_bottom_left = 14; hsb.corner_radius_bottom_right = 14
	hud_bg.add_theme_stylebox_override("panel", hsb); ui.add_child(hud_bg)
	var label := Label.new(); label.text = "ミストクロニクル オープンワールド試作\nWASD:移動 Shift:ダッシュ Space:ジャンプ マウス:カメラ（クリックで捕捉、Escで解除）"
	label.add_theme_font_size_override("font_size", 18); label.position = Vector2(16,10); ui.add_child(label); help_label = label
	label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	label.add_theme_constant_override("shadow_offset_x", 2); label.add_theme_constant_override("shadow_offset_y", 2)
	label.text = "WASD:移動 Shift:ダッシュ Space:ジャンプ F:スキル E:調べる Q:交代 M:メニュー"  # Ver37: タイトル行を外し1行に
	# スマホ用仮想スティック（左下）とボタン（右下）
	# Ver50: 左下はミニマップの場所。スティック初期位置はその右へ
	joy_base = _touch_circle(ui, Vector2(232, 452), 180, Color(1,1,1,0.18))
	joy_knob = _touch_circle(ui, Vector2(287, 507), 70, Color(1,1,1,0.45))
	# 右側にコントローラー風の十字配置（下端バーと被らない高さ）
	_touch_button(ui, "調べる", Vector2(1068, 300), func(down): if down: interact())
	_touch_button(ui, "スキル", Vector2(1172, 300), func(down): if down: skill())
	_touch_button(ui, "交代", Vector2(964, 380), func(down): if down: switch_slot(1))
	_touch_button(ui, "攻撃", Vector2(1172, 380), func(down): if down: attack())
	_touch_button(ui, "ジャンプ", Vector2(1068, 460), func(down): touch_jump = down)
	_touch_button(ui, "ダッシュ", Vector2(964, 545), func(down): touch_dash = down)
	_touch_button(ui, "回復", Vector2(1172, 545), func(down): if down: use_meal())
	_touch_button(ui, "メニュー", Vector2(1168, 16), func(down): if down: toggle_menu())  # Ver50: 左下ミニマップと被らない右上へ
	drag_banner = Panel.new(); drag_banner.position = Vector2(340, 16); drag_banner.size = Vector2(600, 64)
	drag_banner.visible = false; ui.add_child(drag_banner)
	var db_label := Label.new(); db_label.text = "配置モード：ボタンとスティックをドラッグで移動"  # Ver92
	db_label.position = Vector2(16, 18); db_label.add_theme_font_size_override("font_size", 22)
	drag_banner.add_child(db_label)
	var db_done := Button.new(); db_done.text = "完了"; db_done.position = Vector2(400, 8); db_done.size = Vector2(84, 48)
	db_done.add_theme_font_size_override("font_size", 22)
	db_done.pressed.connect(func(): _set_drag_mode(false))
	drag_banner.add_child(db_done)
	var db_reset := Button.new(); db_reset.text = "リセット"; db_reset.position = Vector2(492, 8); db_reset.size = Vector2(100, 48)
	db_reset.add_theme_font_size_override("font_size", 20)
	db_reset.pressed.connect(func():
		for k in touch_buttons: touch_buttons[k].position = touch_defaults[k]
		joy_base.position = Vector2(232, 452); joy_knob.position = Vector2(287, 507)  # Ver92
		_save_touch_layout())
	drag_banner.add_child(db_reset)
	_load_touch_layout()
	joy_base.gui_input.connect(func(event):  # Ver92: スティックもドラッグ配置
		if not drag_mode: return
		if (event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT) or event is InputEventScreenDrag:
			joy_base.position = (joy_base.position + event.relative).clamp(Vector2.ZERO, Vector2(1280,720) - joy_base.size)
			joy_knob.position = joy_base.position + Vector2(55, 55))
	# Ver29: タッチUIはタッチ端末（または最初のタッチ）でのみ表示し、PC画面をすっきりさせる
	touch_ui_shown = DisplayServer.is_touchscreen_available()
	joy_base.visible = touch_ui_shown; joy_knob.visible = touch_ui_shown
	for tk in touch_buttons: touch_buttons[tk].visible = touch_ui_shown
	menu_dim = ColorRect.new(); menu_dim.position = Vector2.ZERO; menu_dim.size = Vector2(1280, 720)
	menu_dim.color = Color(0.02, 0.03, 0.10, 0.0); menu_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_dim.visible = false; ui.add_child(menu_dim)  # Ver38: 背後の3Dラベル透けを暗幕で抑える
	menu_panel = Panel.new(); menu_panel.position = Vector2(240, 60); menu_panel.size = Vector2(800, 600)
	menu_panel.visible = false; ui.add_child(menu_panel)
	var msb := StyleBoxFlat.new(); msb.bg_color = Color(0.07,0.09,0.24,0.98)
	msb.border_color = Color(0.85,0.70,0.35); msb.set_border_width_all(3)
	msb.corner_radius_top_left = 16; msb.corner_radius_top_right = 16
	msb.corner_radius_bottom_left = 16; msb.corner_radius_bottom_right = 16
	menu_panel.add_theme_stylebox_override("panel", msb)
	quest_label = Label.new(); quest_label.position = Vector2(16, 64)
	quest_label.add_theme_font_size_override("font_size", 24); ui.add_child(quest_label)
	quest_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	quest_label.add_theme_constant_override("shadow_offset_x", 2); quest_label.add_theme_constant_override("shadow_offset_y", 2)
	boss_label = Label.new(); boss_label.position = Vector2(340, 16)
	boss_label.add_theme_font_size_override("font_size", 30); ui.add_child(boss_label)
	msg_bg = Panel.new(); msg_bg.position = Vector2(240, 594); msg_bg.size = Vector2(800, 52)
	msg_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; msg_bg.modulate.a = 0.0
	var msg_sb := StyleBoxFlat.new(); msg_sb.bg_color = Color(0.04, 0.07, 0.16, 0.72)
	msg_sb.border_color = Color(0.85, 0.70, 0.35, 0.85); msg_sb.set_border_width_all(2); msg_sb.set_corner_radius_all(26)
	msg_bg.add_theme_stylebox_override("panel", msg_sb); ui.add_child(msg_bg)  # Ver38: 明るい背景でも読める下地
	msg_label = Label.new(); msg_label.position = Vector2(240, 600); msg_label.size = Vector2(800, 40)  # Ver50: 左下ミニマップと被らない
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	msg_label.add_theme_constant_override("shadow_offset_x", 2); msg_label.add_theme_constant_override("shadow_offset_y", 2)
	msg_label.add_theme_font_size_override("font_size", 28); ui.add_child(msg_label)
	speaker_label = Label.new(); speaker_label.position = Vector2(252, 566); speaker_label.size = Vector2(320, 32)
	speaker_label.add_theme_font_size_override("font_size", 22)
	speaker_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	speaker_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.9))
	speaker_label.add_theme_constant_override("shadow_offset_x", 2); speaker_label.add_theme_constant_override("shadow_offset_y", 2)
	speaker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE; speaker_label.modulate.a = 0.0
	ui.add_child(speaker_label)  # Ver45: 誰のセリフか一目で分かる話者チップ
	# Ver41: 調べられる相手が近くにいる時だけ出す案内（メッセージ帯の上・被らない位置）
	prompt_bg = Panel.new(); prompt_bg.position = Vector2(440, 540); prompt_bg.size = Vector2(400, 44)
	prompt_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; prompt_bg.modulate.a = 0.0
	var pr_sb := StyleBoxFlat.new(); pr_sb.bg_color = Color(0.05, 0.09, 0.18, 0.78)
	pr_sb.border_color = Color(1.0, 0.85, 0.4, 0.9); pr_sb.set_border_width_all(2); pr_sb.set_corner_radius_all(22)
	prompt_bg.add_theme_stylebox_override("panel", pr_sb); ui.add_child(prompt_bg)
	prompt_label = Label.new(); prompt_label.position = Vector2(440, 546); prompt_label.size = Vector2(400, 36)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 24)
	prompt_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.65))
	prompt_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	prompt_label.add_theme_constant_override("shadow_offset_x", 2); prompt_label.add_theme_constant_override("shadow_offset_y", 2)
	prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE; prompt_label.modulate.a = 0.0
	ui.add_child(prompt_label)
	# Ver42: ミニマップは地形図（角丸の四角・道と水辺と町が見える。ドットはこの上に乗る）
	# Ver50: 配置は左下（ユーザー指定）。中央下バー・メッセージ帯とは被らない
	minimap = Panel.new(); minimap.position = Vector2(16, 504); minimap.size = Vector2(200, 200)
	minimap.clip_contents = true; minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mm_sb := StyleBoxFlat.new(); mm_sb.bg_color = Color(0.30, 0.55, 0.28, 0.88)
	mm_sb.border_color = Color(1.0, 0.85, 0.4, 0.9); mm_sb.set_border_width_all(3); mm_sb.set_corner_radius_all(18)
	minimap.add_theme_stylebox_override("panel", mm_sb); ui.add_child(minimap)
	_build_minimap_terrain()
	mm_dungeon_lab = Label.new(); mm_dungeon_lab.text = "星骸洞の中"
	mm_dungeon_lab.position = Vector2(30, 86); mm_dungeon_lab.size = Vector2(140, 28)
	mm_dungeon_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mm_dungeon_lab.add_theme_font_size_override("font_size", 20)
	mm_dungeon_lab.add_theme_color_override("font_color", Color(0.9, 0.85, 1.0))
	mm_dungeon_lab.mouse_filter = Control.MOUSE_FILTER_IGNORE; mm_dungeon_lab.visible = false
	minimap.add_child(mm_dungeon_lab)
	mm_arrow = Label.new(); mm_arrow.text = ">"; mm_arrow.position = Vector2(106, 588)  # Ver39: 向き表示（Ver50: 左下ミニマップ中央）
	mm_arrow.add_theme_font_size_override("font_size", 34)
	mm_arrow.add_theme_color_override("font_color", Color(1.0,0.82,0.3))
	mm_arrow.add_theme_color_override("font_shadow_color", Color(0,0,0,0.9))
	mm_arrow.add_theme_constant_override("shadow_offset_x", 2); mm_arrow.add_theme_constant_override("shadow_offset_y", 2)
	mm_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE; mm_arrow.pivot_offset = Vector2(10, 19); ui.add_child(mm_arrow)
	var north_lab := Label.new(); north_lab.text = "北"; north_lab.position = Vector2(104, 506); mm_north_lab = north_lab  # Ver50: 左下ミニマップ上部
	north_lab.add_theme_font_size_override("font_size", 20)
	north_lab.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	north_lab.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(north_lab)
	hud = Label.new(); hud.position = Vector2(16, 38)
	hud.add_theme_font_size_override("font_size", 21); ui.add_child(hud)
	hud.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	hud.add_theme_constant_override("shadow_offset_x", 2); hud.add_theme_constant_override("shadow_offset_y", 2)
	story_label = Label.new(); story_label.position = Vector2(16, 96)
	story_label.add_theme_font_size_override("font_size", 23)
	story_label.add_theme_color_override("font_color", Color(1.0,0.88,0.45))
	story_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	story_label.add_theme_constant_override("shadow_offset_x", 2); story_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(story_label)
	sub_label = Label.new(); sub_label.position = Vector2(16, 128)
	sub_label.add_theme_font_size_override("font_size", 21)
	sub_label.add_theme_color_override("font_color", Color(0.75,0.95,1.0))
	sub_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	sub_label.add_theme_constant_override("shadow_offset_x", 2); sub_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(sub_label)
	event_label = Label.new(); event_label.position = Vector2(16, 158)
	event_label.add_theme_font_size_override("font_size", 20)
	event_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.95))
	event_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	event_label.add_theme_constant_override("shadow_offset_x", 2); event_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(event_label)
	# Ver42: HP／スタミナ／スキルバーは画面中央下（メッセージ帯の下・タッチボタンと被らない）
	var bar_defs := [[652, Color(0.25, 0.85, 0.4), "HP"], [668, Color(0.35, 0.75, 1.0), "スタミナ"], [684, Color(1.0, 0.8, 0.3), "スキル"]]
	var made_bars: Array = []
	var made_bar_bgs: Array = []
	for bd in bar_defs:
		var blab := Label.new(); blab.text = bd[2]; blab.position = Vector2(392, bd[0] - 4); blab.size = Vector2(74, 20)
		blab.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; blab.add_theme_font_size_override("font_size", 15)
		blab.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		blab.add_theme_constant_override("shadow_offset_x", 1); blab.add_theme_constant_override("shadow_offset_y", 1)
		blab.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(blab); made_bar_bgs.append(blab)
		var bg := ColorRect.new(); bg.position = Vector2(470, bd[0]); bg.size = Vector2(344, 12)
		bg.color = Color(0, 0, 0, 0.55); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(bg); made_bar_bgs.append(bg)
		var fg := ColorRect.new(); fg.position = Vector2(472, bd[0] + 2); fg.size = Vector2(340, 8)
		fg.color = bd[1]; fg.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(fg)
		made_bars.append(fg)
	hp_bar = made_bars[0]; st_bar = made_bars[1]; sk_bar = made_bars[2]
	combo_label = Label.new(); combo_label.position = Vector2(930, 240); combo_label.size = Vector2(320, 60)
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	combo_label.add_theme_font_size_override("font_size", 40)
	combo_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	combo_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	combo_label.add_theme_constant_override("shadow_offset_x", 2); combo_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(combo_label)
	combo_bar = ColorRect.new(); combo_bar.position = Vector2(1030, 302); combo_bar.size = Vector2(220, 7)
	combo_bar.color = Color(1.0, 0.85, 0.3, 0.9); combo_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	combo_bar.visible = false; ui.add_child(combo_bar)
	boss_bar_bg = ColorRect.new(); boss_bar_bg.position = Vector2(340, 58); boss_bar_bg.size = Vector2(600, 16)
	boss_bar_bg.color = Color(0, 0, 0, 0.55); boss_bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_bar_bg.visible = false; ui.add_child(boss_bar_bg)
	boss_bar = ColorRect.new(); boss_bar.position = Vector2(343, 61); boss_bar.size = Vector2(594, 10)
	boss_bar.color = Color(0.8, 0.3, 1.0); boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_bar.visible = false; ui.add_child(boss_bar)
	hurt_flash = ColorRect.new(); hurt_flash.position = Vector2.ZERO; hurt_flash.size = Vector2(1280, 720)
	hurt_flash.color = Color(0.9, 0.15, 0.15, 0.0); hurt_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hurt_flash)
	# Ver36: メニュー表示中はHUD・ミニマップ・タッチUIを隠して画面被りをなくす
	hud_nodes = [hud_bg, label, hud, quest_label, story_label, sub_label, event_label, minimap, mm_arrow, north_lab, combo_label, combo_bar, boss_label, boss_bar_bg, boss_bar, joy_base, joy_knob, msg_bg, msg_label, speaker_label, hurt_flash, prompt_bg, prompt_label]  # Ver38: メッセージ・警告もメニュー中は隠す
	for mb2 in made_bars: hud_nodes.append(mb2)
	for mbb2 in made_bar_bgs: hud_nodes.append(mbb2)
	for tk2 in touch_buttons: hud_nodes.append(touch_buttons[tk2])
	icon_dialog = FileDialog.new()  # Ver42: ユーザーアイコンの画像選択
	icon_dialog.access = FileDialog.ACCESS_FILESYSTEM
	icon_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	icon_dialog.filters = PackedStringArray(["*.png, *.jpg, *.jpeg ; 画像ファイル"])
	icon_dialog.title = "ユーザーアイコン画像を選ぶ"
	icon_dialog.file_selected.connect(_on_icon_file_selected)
	ui.add_child(icon_dialog)
	_load_user_icon()
	_spawn_enemies(12)
	_update_hud()
	_update_quest()
	load_game()
	_spawn_field_bosses() # Ver46
	_init_server_sync()  # Ver44: セッションがあればサーバー同期を開始
	_ensure_star_potion_grant()
	if _unclaimed_mail_count() > 0:
		show_msg("メールが届いています！メニューの「メール」から受け取ってね（未受取%d件）" % _unclaimed_mail_count())
	if subquest.is_empty() or not _subquest_feasible(): _new_subquest()
	_check_story()
	_update_story_label()
	_update_sub_label()
	_update_event_label()
	_build_v47_life()  # Ver47: 星の妖精ルミ・光る花畑・空の鳥
	_build_v48_tower()  # Ver48: 星見の観測塔
	_build_v51_pond()  # Ver51: 池の桟橋と飛び石
	_build_v52_pond_life()  # Ver52: 池の鯉と釣りの浮き
	_build_v53_pond_life()  # Ver53: トンボ・葦・岸石・浮きの波紋
	_build_v54_wind()  # Ver54: 風の流れ・風鈴・風向き表示
	_build_v55_village()  # Ver55: 洗濯物（風ではためく）
	_build_v56_market()  # Ver56: 広場の屋台（幌が風で揺れる・試食）
	_build_v59_lookout()  # Ver59: 風見の丘の展望台・丘の草むら
	_build_v61_trail()  # Ver61: 風見の丘へ導く星屑の小径
	_build_v63_scars()  # Ver63: v1.4「大地の傷」調査マーカー
	_build_v82_festival()  # Ver82: v1.5 祭りの提灯＋空の金属片

# Ver51: コンボランク（積み重ねが見える形に。数値ボーナスは従来通り）
func _combo_rank(c: int) -> String:
	if c >= 100: return "Sランク"
	if c >= 50: return "Aランク"
	if c >= 25: return "Bランク"
	if c >= 10: return "Cランク"
	return ""

func _combo_rank_color(rk: String) -> Color:
	match rk:
		"Sランク": return Color(1.0, 0.45, 0.85)
		"Aランク": return Color(1.0, 0.62, 0.25)
		"Bランク": return Color(0.55, 0.85, 1.0)
		"Cランク": return Color(0.65, 1.0, 0.65)
		_: return Color(1.0, 0.85, 0.3)

# Ver51: 池の桟橋（東岸から水面へ）＋飛び石＋ランタン。軽量な造形のみ
func _build_v51_pond() -> void:
	var pier := Node3D.new(); add_child(pier)
	var wood := Color(0.55, 0.40, 0.26); var wood2 := Color(0.64, 0.48, 0.31)
	for i in 8:
		var px: float = pond_pos.x + 17.5 - i * 1.85
		box(pier, Vector3(px, 0.78, pond_pos.z), Vector3(1.8, 0.16, 2.5), wood if i % 2 == 0 else wood2)
		pier_planks += 1
		for side in [-1.0, 1.0]:
			box(pier, Vector3(px, 0.35, pond_pos.z + side * 1.05), Vector3(0.22, 0.9, 0.22), Color(0.42, 0.31, 0.20))
	# 桟橋の先のランタン（夜に脈動して目印になる）
	var end_x: float = pond_pos.x + 17.5 - 7 * 1.85
	box(pier, Vector3(end_x, 1.55, pond_pos.z + 1.0), Vector3(0.16, 1.6, 0.16), Color(0.35, 0.26, 0.18))
	var lamp := MeshInstance3D.new(); var lm := SphereMesh.new()
	lm.radius = 0.30; lm.height = 0.60; lm.radial_segments = 12; lm.rings = 8
	pier_lantern_mat = mat(Color(1.0, 0.82, 0.45))
	pier_lantern_mat.emission_enabled = true; pier_lantern_mat.emission = Color(1.0, 0.72, 0.32)
	pier_lantern_mat.emission_energy_multiplier = 0.7
	lamp.mesh = lm; lamp.material_override = pier_lantern_mat
	lamp.position = Vector3(end_x, 2.55, pond_pos.z + 1.0)
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pier.add_child(lamp)
	box(pier, Vector3(end_x, 2.95, pond_pos.z + 1.0), Vector3(0.85, 0.12, 0.85), Color(0.45, 0.30, 0.22))
	# 飛び石（桟橋の先から弧を描く）
	for i in 5:
		var st := MeshInstance3D.new(); var sm := SphereMesh.new()
		sm.radius = 0.85 - i * 0.07; sm.height = sm.radius * 0.55
		sm.radial_segments = 10; sm.rings = 5
		st.mesh = sm; st.material_override = mat(Color(0.55, 0.56, 0.58) if i % 2 == 0 else Color(0.48, 0.50, 0.54))
		st.position = Vector3(end_x - 2.2 - i * 2.1, 0.42, pond_pos.z + sin(i * 0.9) * 2.4)
		pier.add_child(st)

func _update_v51(delta: float) -> void:
	if pier_lantern_mat:
		var dl: float = clamp(sin(day_t * TAU) * 1.6 + 0.35, 0.06, 1.0)
		pier_lantern_mat.emission_energy_multiplier = 0.45 + (1.0 - dl) * 1.9 + sin(anim_t * 2.8) * 0.16 * (1.0 - dl)

# Ver52: 桟橋の先端（釣りポイント）
func _pier_end_pos() -> Vector3:
	return Vector3(pond_pos.x + 17.5 - 7 * 1.85, 0.9, pond_pos.z)

# Ver52: 池の鯉（水面下をゆっくり回遊し、尾を振る）と釣りの浮き・ヒット表示
func _build_v52_pond_life() -> void:
	var koi_cols := [Color(0.95,0.45,0.15), Color(0.97,0.95,0.9), Color(0.9,0.25,0.2), Color(0.98,0.75,0.25), Color(0.95,0.6,0.7)]
	for i in 5:
		var koi := Node3D.new(); add_child(koi)
		var body := MeshInstance3D.new(); var bm := SphereMesh.new()
		bm.radius = 0.42; bm.height = 0.84; bm.radial_segments = 10; bm.rings = 6
		body.mesh = bm; body.material_override = mat(koi_cols[i])
		body.scale = Vector3(0.55, 0.4, 1.5); body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		koi.add_child(body)
		var tail := MeshInstance3D.new(); var tm := PrismMesh.new()
		tm.size = Vector3(0.5, 0.08, 0.55); tail.mesh = tm
		tail.material_override = mat(koi_cols[i].lightened(0.25))
		tail.position = Vector3(0, 0, -0.85); tail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		koi.add_child(tail)
		# Ver53: 鯉の背びれ・胸びれ・斑点（造形密度）
		var dorsal := MeshInstance3D.new(); var dpm := PrismMesh.new()
		dpm.size = Vector3(0.08, 0.30, 0.62); dorsal.mesh = dpm
		dorsal.material_override = mat(koi_cols[i].darkened(0.18))
		dorsal.position = Vector3(0, 0.20, -0.08); dorsal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		koi.add_child(dorsal)
		for fside in [-1.0, 1.0]:
			var fin := MeshInstance3D.new(); var fpm := PrismMesh.new()
			fpm.size = Vector3(0.34, 0.05, 0.30); fin.mesh = fpm
			fin.material_override = mat(koi_cols[i].lightened(0.3))
			fin.position = Vector3(fside * 0.30, -0.04, 0.34); fin.rotation.y = fside * 0.6
			fin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; koi.add_child(fin)
		for spi in 2:
			var spot := MeshInstance3D.new(); var spm := SphereMesh.new()
			spm.radius = 0.13; spm.height = 0.26; spm.radial_segments = 8; spm.rings = 5
			spot.mesh = spm; spot.material_override = mat(Color(0.98, 0.97, 0.94) if i != 1 else Color(0.9, 0.3, 0.25))
			spot.scale = Vector3(0.8, 0.35, 1.3)
			spot.position = Vector3(0.10 if spi == 0 else -0.11, 0.15, 0.28 - spi * 0.5)
			spot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; koi.add_child(spot)
		koi_fish.append({"node": koi, "tail": tail, "r": 5.0 + i * 2.3, "phase": i * 1.37, "speed": 0.10 + i * 0.012})
	bobber = Node3D.new(); bobber.visible = false; add_child(bobber)
	var btop := MeshInstance3D.new(); var btm := SphereMesh.new()
	btm.radius = 0.16; btm.height = 0.32; btm.radial_segments = 10; btm.rings = 6
	btop.mesh = btm; btop.material_override = mat(Color(0.92,0.22,0.2)); bobber.add_child(btop)
	var bbot := MeshInstance3D.new(); bbot.mesh = btm
	bbot.material_override = mat(Color(0.97,0.97,0.95)); bbot.position.y = -0.09; bbot.scale = Vector3(0.92,0.7,0.92)
	bobber.add_child(bbot)
	bite_label = Label3D.new(); bite_label.text = "！"
	bite_label.font_size = 220; bite_label.modulate = Color(1.0, 0.75, 0.2)
	bite_label.outline_size = 24; bite_label.outline_modulate = Color(0.25, 0.12, 0.0)
	bite_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED; bite_label.visible = false
	add_child(bite_label)

func _update_v52(delta: float) -> void:
	for kf in koi_fish:
		var ang: float = anim_t * float(kf["speed"]) + float(kf["phase"])
		var rr: float = float(kf["r"]) + sin(anim_t * 0.23 + float(kf["phase"])) * 1.4
		var kn: Node3D = kf["node"]
		var kpos := pond_pos + Vector3(cos(ang) * rr, 0.36 + sin(anim_t * 1.3 + float(kf["phase"])) * 0.05, sin(ang) * rr)
		var kdir := kpos - kn.position; kdir.y = 0
		kn.position = kpos
		if kdir.length() > 0.001: kn.rotation.y = lerp_angle(kn.rotation.y, atan2(kdir.x, kdir.z), clamp(delta * 3.0, 0.0, 1.0))
		(kf["tail"] as Node3D).rotation.y = sin(anim_t * 6.0 + float(kf["phase"]) * 3.0) * 0.55
	if fish_state == 0: return
	var bpos := _pier_end_pos() + Vector3(-2.6, -0.32, 0.9)
	if player.position.distance_to(_pier_end_pos()) > 6.0:
		fish_state = 0; bobber.visible = false; bite_label.visible = false
		show_msg("桟橋から離れたので釣りをやめた"); return
	fish_timer -= delta
	if fish_state == 1:
		bobber.position = bpos + Vector3(0, sin(anim_t * 2.4) * 0.05, 0)
		if fish_timer <= 0.0:
			fish_state = 2; fish_timer = 0.9 + wind_strength * 0.35  # Ver54: 風の日はアタリの猶予が少し広い
			bite_label.position = bpos + Vector3(0, 1.1, 0); bite_label.visible = true
			_burst(bpos + Vector3(0, 0.15, 0), Color(0.75, 0.9, 1.0), 12)
			_play_se(1175.0, 0.18, 0.12)
	elif fish_state == 2:
		bobber.position = bpos + Vector3(0, -0.16 + sin(anim_t * 26.0) * 0.05, 0)
		bite_label.position.y = bpos.y + 1.1 + abs(sin(anim_t * 9.0)) * 0.22
		if fish_timer <= 0.0:
			fish_state = 0; bobber.visible = false; bite_label.visible = false
			show_msg("逃げられた…もう一度Eで糸を垂らそう")

# Ver52: 桟橋での釣り（Eで糸を垂らす→「！」の間にEで釣り上げ）
func _fishing_interact() -> bool:
	if fish_state == 2:
		fish_state = 0; bobber.visible = false; bite_label.visible = false
		fish_count += 1
		var roll := randf()
		var fname := "星屑メダカ"; var fgems := 30; var fkey := "medaka"
		if roll < 0.08: fname = "黄金フナ"; fgems = 200; fkey = "funa"
		elif roll < 0.35: fname = "虹色コイ"; fgems = 80; fkey = "koi"; mats["shard"] += 1
		gems += fgems
		var is_new_species: bool = int(fish_species.get(fkey, 0)) == 0  # Ver53: 釣り図鑑
		fish_species[fkey] = int(fish_species.get(fkey, 0)) + 1
		_burst(_pier_end_pos() + Vector3(-2.6, 0.4, 0.9), Color(0.6, 0.85, 1.0), 26)
		_play_se(1568.0, 0.3, 0.13)
		show_msg("%sを釣った！（通算%d匹）ジェム+%d%s%s" % [fname, fish_count, fgems, " 虹の欠片+1" if fname == "虹色コイ" else "", " 図鑑に新記録！" if is_new_species else ""])
		_update_hud(); save_game(); return true
	if fish_state == 1:
		fish_state = 0; bobber.visible = false
		show_msg("糸を上げた"); return true
	if player.position.distance_to(_pier_end_pos()) < 3.6:
		fish_state = 1; fish_timer = randf_range(2.0, 5.0); bobber.visible = true
		bobber.position = _pier_end_pos() + Vector3(-2.6, -0.32, 0.9)
		show_msg("糸を垂らした…「！」が出たらEで釣り上げよう")
		_play_se(880.0, 0.15, 0.08); return true
	return false

# Ver53: 釣り図鑑の集計と表示
func _fish_species_count() -> int:
	var n := 0
	for fk in fish_species:
		if int(fish_species[fk]) > 0: n += 1
	return n

func _fish_log_text() -> String:
	return "釣り図鑑（%d/3種・全%d匹）\n星屑メダカ%d／虹色コイ%d／黄金フナ%d" % [_fish_species_count(), fish_count, int(fish_species.get("medaka", 0)), int(fish_species.get("koi", 0)), int(fish_species.get("funa", 0))]

# Ver53: 池のトンボ・葦の群生・岸石・浮きの波紋（軽量な造形のみ）
func _build_v53_pond_life() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5353
	# 葦の群生（穂つき・風で揺れる。桟橋のある東側は空ける）
	for i in 18:
		var a := TAU * float(i) / 18.0 + rng.randf_range(-0.08, 0.08)
		if absf(wrapf(a, -PI, PI)) < 0.22: continue
		var cluster := Node3D.new()
		cluster.position = pond_pos + Vector3(cos(a) * rng.randf_range(18.7, 19.5), 0, sin(a) * rng.randf_range(18.7, 19.5))
		add_child(cluster)
		for k in 3:
			var h := rng.randf_range(1.5, 2.3)
			var stem := MeshInstance3D.new(); var sm := CylinderMesh.new()
			sm.top_radius = 0.025; sm.bottom_radius = 0.055; sm.height = h; sm.radial_segments = 6
			stem.mesh = sm; stem.material_override = mat(Color(0.28, 0.58, 0.30) if k % 2 == 0 else Color(0.36, 0.66, 0.34))
			stem.position = Vector3(rng.randf_range(-0.35, 0.35), h * 0.5, rng.randf_range(-0.35, 0.35))
			stem.rotation.z = rng.randf_range(-0.09, 0.09)
			stem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cluster.add_child(stem)
			if k == 1:  # 茶色い穂
				var tip := MeshInstance3D.new(); var tm := CylinderMesh.new()
				tm.top_radius = 0.075; tm.bottom_radius = 0.09; tm.height = 0.52; tm.radial_segments = 8
				tip.mesh = tm; tip.material_override = mat(Color(0.45, 0.30, 0.18))
				tip.position = stem.position + Vector3(0, h * 0.5 + 0.18, 0)
				tip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cluster.add_child(tip)
			var leaf := box(cluster, stem.position + Vector3(0.22, -h * 0.18, 0), Vector3(0.07, h * 0.72, 0.02), Color(0.32, 0.62, 0.32))
			leaf.rotation.z = 0.38; leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		reed_clusters.append({"node": cluster, "phase": rng.randf() * TAU})
	# 岸石（池の縁を一周。桟橋側は空ける）
	for i in 22:
		var a2 := TAU * float(i) / 22.0 + rng.randf_range(-0.06, 0.06)
		if absf(wrapf(a2, -PI, PI)) < 0.20: continue
		var stone := MeshInstance3D.new(); var stm := SphereMesh.new()
		stm.radius = rng.randf_range(0.35, 0.75); stm.height = stm.radius * rng.randf_range(0.7, 1.0)
		stm.radial_segments = 8; stm.rings = 5; stone.mesh = stm
		stone.material_override = mat(Color(0.55, 0.56, 0.58) if i % 2 == 0 else Color(0.48, 0.50, 0.54))
		stone.position = pond_pos + Vector3(cos(a2) * 19.3, 0.18, sin(a2) * 19.3)
		stone.rotation.y = rng.randf() * TAU; add_child(stone)
	# トンボ4匹（池の上をホバリングしながら移動先を変える）
	var df_cols := [Color(0.15, 0.75, 0.85), Color(0.9, 0.3, 0.3), Color(0.35, 0.5, 0.95), Color(0.95, 0.7, 0.2)]
	for i in 4:
		var df := Node3D.new(); add_child(df)
		var body := MeshInstance3D.new(); var bm := CylinderMesh.new()
		bm.top_radius = 0.045; bm.bottom_radius = 0.085; bm.height = 0.95; bm.radial_segments = 8
		body.mesh = bm
		var bmat := mat(df_cols[i]); bmat.metallic = 0.45; bmat.roughness = 0.35
		body.material_override = bmat; body.rotation.x = PI * 0.5
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; df.add_child(body)
		var head := MeshInstance3D.new(); var hm := SphereMesh.new()
		hm.radius = 0.13; hm.height = 0.26; hm.radial_segments = 10; hm.rings = 6
		head.mesh = hm; head.material_override = mat(df_cols[i].darkened(0.25))
		head.position = Vector3(0, 0.03, 0.52); head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		df.add_child(head)
		var wing_mat := mat(Color(0.9, 0.97, 1.0, 0.42)); wing_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		for wside in [-1.0, 1.0]:
			for wz in [0.16, -0.10]:
				var wing := box(df, Vector3(wside * 0.48, 0.07, wz), Vector3(0.88, 0.015, 0.20), Color(0.9, 0.97, 1.0, 0.42))
				wing.material_override = wing_mat
				wing.name = "wl" if wside < 0 else "wr"
				wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang := rng.randf() * TAU
		df.position = pond_pos + Vector3(cos(ang) * 9.0, 2.2 + i * 0.35, sin(ang) * 9.0)
		dragonflies.append({"node": df, "target": df.position, "t": rng.randf_range(0.5, 2.5), "phase": rng.randf() * TAU})
	# 釣りの浮きの波紋（糸を垂らしている間だけ広がる）
	bobber_ripple = MeshInstance3D.new(); var rm := TorusMesh.new()
	rm.inner_radius = 0.44; rm.outer_radius = 0.52; bobber_ripple.mesh = rm
	bobber_ripple_mat = mat(Color(0.82, 0.96, 1.0, 0.0)); bobber_ripple_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bobber_ripple_mat.emission_enabled = true; bobber_ripple_mat.emission = Color(0.5, 0.85, 1.0)
	bobber_ripple.material_override = bobber_ripple_mat
	bobber_ripple.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bobber_ripple.visible = false; add_child(bobber_ripple)

func _update_v53(delta: float) -> void:
	# トンボ: 移動先へ補間で寄り、着いたら少し止まって次の場所へ（瞬間移動しない）
	for df in dragonflies:
		var dn: Node3D = df["node"]
		df["t"] = float(df["t"]) - delta
		if float(df["t"]) <= 0.0:
			df["t"] = randf_range(2.0, 4.5)
			var a := randf() * TAU; var r := randf_range(3.0, 14.0)
			df["target"] = pond_pos + Vector3(cos(a) * r, randf_range(1.6, 3.6), sin(a) * r)
		var tgt: Vector3 = df["target"]
		var before := dn.position
		dn.position = dn.position.lerp(tgt, clamp(delta * 1.7, 0.0, 1.0))
		dn.position.y += sin(anim_t * 7.0 + float(df["phase"])) * 0.0035
		var mv := dn.position - before; mv.y = 0
		if mv.length() > 0.0006:
			dn.rotation.y = lerp_angle(dn.rotation.y, atan2(mv.x, mv.z), clamp(delta * 5.0, 0.0, 1.0))
		var flap := sin(anim_t * 42.0 + float(df["phase"])) * 0.55
		for wch in dn.get_children():
			if wch.name == "wl": wch.rotation.z = flap
			elif wch.name == "wr": wch.rotation.z = -flap
	# 葦の揺れ（池の近くにいる時だけ更新して軽量に）
	if player and player.position.distance_to(pond_pos) < 80.0:
		for rc in reed_clusters:
			var rn: Node3D = rc["node"]; var ph: float = float(rc["phase"])
			rn.rotation.z = sin(anim_t * 1.6 + ph) * 0.045
			rn.rotation.x = cos(anim_t * 1.25 + ph) * 0.03
	# 浮きの波紋（ヒット中は速く大きく）
	if bobber_ripple:
		bobber_ripple.visible = fish_state > 0 and bobber != null and bobber.visible
		if bobber_ripple.visible:
			var cyc := fmod(anim_t * (1.5 if fish_state == 2 else 0.8), 1.0)
			var sc := 0.7 + cyc * (2.6 if fish_state == 2 else 1.7)
			bobber_ripple.position = Vector3(bobber.position.x, 0.57, bobber.position.z)
			bobber_ripple.scale = Vector3(sc, 1.0, sc)
			bobber_ripple_mat.albedo_color.a = 0.6 * (1.0 - cyc)
	# 足元の土煙／水しぶき（走行・ダッシュ・泳ぎの手応え。プール再利用で軽量）
	step_puff_t -= delta
	if player and not menu_open:
		var hs := Vector2(player.velocity.x, player.velocity.z).length()
		var in_pond: bool = Vector2(player.position.x - pond_pos.x, player.position.z - pond_pos.z).length() < 17.0 and player.position.y < 1.6
		if hs > 4.2 and (player.is_on_floor() or in_pond) and step_puff_t <= 0.0:
			step_puff_t = 0.16
			var puff: MeshInstance3D = null
			for sp in step_puffs:
				if float(sp["life"]) <= 0.0: puff = sp["node"]; sp["life"] = 0.55; sp["mat"] = puff.material_override; break
			if puff == null and step_puffs.size() < 20:
				puff = MeshInstance3D.new(); var pm := SphereMesh.new()
				pm.radius = 0.24; pm.height = 0.48; pm.radial_segments = 8; pm.rings = 5
				puff.mesh = pm
				var pmat := mat(Color(0.85, 0.80, 0.68, 0.0)); pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				puff.material_override = pmat
				puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(puff)
				step_puffs.append({"node": puff, "mat": pmat, "life": 0.55})
			if puff:
				puff.visible = true
				puff.position = player.position + Vector3(randf_range(-0.25, 0.25), 0.55 if in_pond else 0.18, randf_range(-0.25, 0.25))
				puff.scale = Vector3.ONE
				(puff.material_override as StandardMaterial3D).albedo_color = Color(0.65, 0.88, 1.0, 0.5) if in_pond else Color(0.85, 0.80, 0.68, 0.38)
	for sp in step_puffs:
		if float(sp["life"]) <= 0.0: continue
		sp["life"] = float(sp["life"]) - delta
		var pn: Node3D = sp["node"]
		if float(sp["life"]) <= 0.0:
			pn.visible = false; continue
		var k := 1.0 - float(sp["life"]) / 0.55
		pn.position.y += delta * 0.7
		var ps := 1.0 + k * 1.6
		pn.scale = Vector3(ps, ps * 0.7, ps)
		(sp["mat"] as StandardMaterial3D).albedo_color.a = 0.42 * (1.0 - k)

# Ver47: 相棒の星の妖精ルミ＋光る花畑＋空を回る鳥（フィールドの生命感。軽量な造形のみ）
# Ver54: 風の流れ（細い半透明の筋がプレイヤー周辺を流れる）・風鈴・風向き表示
func _build_v54_wind() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5454
	for i in 26:
		var streak := MeshInstance3D.new(); var bm := BoxMesh.new()
		bm.size = Vector3(0.05, 0.05, rng.randf_range(1.4, 2.6)); streak.mesh = bm
		var sm := mat(Color(1.0, 1.0, 1.0, 0.30)); sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sm.emission_enabled = true; sm.emission = Color(0.9, 0.97, 1.0); sm.emission_energy_multiplier = 0.6
		streak.material_override = sm; streak.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		streak.position = Vector3(rng.randf_range(-28, 28), rng.randf_range(0.6, 5.5), rng.randf_range(-28, 28))
		add_child(streak)
		wind_streaks.append({"node": streak, "mat": sm, "phase": rng.randf() * TAU})
	# 風鈴3基（広場・桟橋・観測塔の麓）。風で揺れ、強い風のとき近くで小さく鳴る
	for cp in [Vector3(7.5, 0, 7.5), Vector3(pond_pos.x + 16.0, 0, pond_pos.z + 2.2), Vector3(tower_pos.x - 6.0, 0, tower_pos.z + 6.0)]:
		var post := Node3D.new(); post.position = cp; add_child(post)
		box(post, Vector3(0, 1.5, 0), Vector3(0.18, 3.0, 0.18), Color(0.45, 0.32, 0.20))
		box(post, Vector3(0.45, 2.95, 0), Vector3(1.1, 0.14, 0.14), Color(0.45, 0.32, 0.20))
		var chime := Node3D.new(); chime.position = Vector3(0.85, 2.9, 0); post.add_child(chime)
		var dome := MeshInstance3D.new(); var dm := SphereMesh.new(); dm.radius = 0.34; dm.height = 0.42
		dome.mesh = dm; dome.material_override = mat(Color(0.65, 0.88, 1.0, 0.75))
		dome.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chime.add_child(dome)
		for k in 5:
			var tube := MeshInstance3D.new(); var tm := CylinderMesh.new()
			tm.top_radius = 0.045; tm.bottom_radius = 0.045; tm.height = 0.55; tm.radial_segments = 8
			tube.mesh = tm; tube.material_override = mat(Color(0.85, 0.80, 0.55))
			var ta := TAU * k / 5.0
			tube.position = Vector3(cos(ta) * 0.20, -0.48, sin(ta) * 0.20); chime.add_child(tube)
		box(chime, Vector3(0, -1.05, 0), Vector3(0.30, 0.62, 0.03), Color(0.98, 0.85, 0.55))
		wind_chimes.append({"node": chime, "pos": cp + Vector3(0.85, 2.4, 0), "phase": rng.randf() * TAU, "ring_t": rng.randf_range(2.0, 6.0)})
	# 風向き表示（ミニマップの上。既存HUDとは被らない位置）
	var layer := CanvasLayer.new(); layer.layer = 5; add_child(layer)
	wind_label = Label.new(); wind_label.position = Vector2(16, 466); wind_label.size = Vector2(200, 32)
	wind_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wind_label.add_theme_font_size_override("font_size", 20)
	wind_label.add_theme_color_override("font_color", Color(0.85, 0.95, 1.0))
	wind_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	wind_label.add_theme_constant_override("shadow_offset_x", 2); wind_label.add_theme_constant_override("shadow_offset_y", 2)
	wind_label.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(wind_label)

func _wind_dir_text() -> String:
	var names := ["北", "北東", "東", "南東", "南", "南西", "西", "北西"]
	var idx := int(round(wrapf(wind_angle, 0.0, TAU) / (TAU / 8.0))) % 8
	var bars: String = "・" if wind_strength < 0.35 else ("・・" if wind_strength < 0.7 else "・・・")
	return "風 " + names[idx] + "へ " + bars

func _update_v54_wind(delta: float) -> void:
	wind_t += delta
	# 向きと強さは急に変わらず、ゆっくり移り変わる
	var target_angle := 0.8 + sin(wind_t * 0.021) * 1.9 + sin(wind_t * 0.0073) * 1.2
	wind_angle = lerp_angle(wind_angle, target_angle, clamp(delta * 0.25, 0.0, 1.0))
	var target_strength := clampf(0.52 + sin(wind_t * 0.045) * 0.34 + sin(wind_t * 0.013) * 0.18, 0.08, 1.0)
	wind_strength = lerpf(wind_strength, target_strength, clamp(delta * 0.4, 0.0, 1.0))
	var wdir := Vector3(sin(wind_angle), 0, cos(wind_angle))
	var speed := 3.0 + wind_strength * 9.0
	for ws in wind_streaks:
		var node: MeshInstance3D = ws["node"]
		node.position += wdir * speed * delta
		node.position.y += sin(wind_t * 2.0 + float(ws["phase"])) * delta * 0.35
		node.rotation.y = wind_angle
		ws["mat"].albedo_color.a = 0.10 + wind_strength * 0.26
		# プレイヤーから離れたら風上側へ回り込む（常に周囲で流れて見える）
		if player and node.position.distance_to(player.position) > 34.0:
			var side := Vector3(wdir.z, 0, -wdir.x) * randf_range(-26.0, 26.0)
			node.position = player.position - wdir * 30.0 + side + Vector3(0, randf_range(0.6, 5.5), 0)
	for wc in wind_chimes:
		var chime: Node3D = wc["node"]
		var sway := (0.06 + wind_strength * 0.30)
		chime.rotation.x = sin(wind_t * (1.6 + wind_strength) + float(wc["phase"])) * sway
		chime.rotation.z = cos(wind_t * (1.3 + wind_strength * 0.8) + float(wc["phase"]) * 1.7) * sway
		wc["ring_t"] = float(wc["ring_t"]) - delta
		if float(wc["ring_t"]) <= 0.0:
			wc["ring_t"] = randf_range(2.5, 7.0) / max(wind_strength, 0.15)
			if player and not menu_open and wind_strength > 0.45 and player.position.distance_to(wc["pos"]) < 14.0:
				_play_se([2093.0, 2349.0, 2637.0][randi() % 3], 0.5, 0.045)
	if wind_label:
		wind_label.visible = not menu_open and opt_minimap
		wind_label.text = _wind_dir_text()


# Ver55: 村の洗濯物（物干し竿＋布。風の強さではためきが変わる）
func _build_v55_village() -> void:
	var spots := [[Vector3(-13.5, 0, 10.5), 0.5], [Vector3(13.5, 0, -10.5), -0.4], [Vector3(-10.5, 0, -13.5), 1.15]]
	var cloth_cols := [Color(0.98, 0.98, 1.0), Color(0.55, 0.8, 1.0), Color(1.0, 0.75, 0.8), Color(1.0, 0.92, 0.6), Color(0.7, 0.95, 0.75)]
	for si in spots.size():
		var base := Node3D.new(); base.position = spots[si][0]; base.rotation.y = float(spots[si][1]); add_child(base)
		for px in [-2.2, 2.2]:
			box(base, Vector3(px, 1.15, 0), Vector3(0.14, 2.3, 0.14), Color(0.5, 0.38, 0.24))
			box(base, Vector3(px, 2.32, 0), Vector3(0.7, 0.1, 0.1), Color(0.5, 0.38, 0.24))
		box(base, Vector3(0, 2.3, 0), Vector3(4.6, 0.05, 0.05), Color(0.85, 0.82, 0.75))
		for ci in 5:
			var pivot := Node3D.new(); pivot.position = Vector3(-1.8 + ci * 0.9, 2.3, 0); base.add_child(pivot)
			var cloth_h := 0.85 + float((ci + si) % 3) * 0.22
			var cloth := box(pivot, Vector3(0, -cloth_h * 0.5, 0), Vector3(0.72, cloth_h, 0.04), cloth_cols[(ci + si * 2) % cloth_cols.size()])
			cloth.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			box(pivot, Vector3(0, -cloth_h + 0.07, 0.03), Vector3(0.72, 0.12, 0.02), cloth_cols[(ci + si * 2 + 2) % cloth_cols.size()])
			laundry_items.append({"node": pivot, "phase": float(si * 5 + ci) * 0.9})

func _update_v55(delta: float) -> void:
	# 洗濯物のはためきは風の強さに連動し、急に切り替わらない周期運動
	var flap := 0.10 + wind_strength * 0.5
	for li in laundry_items:
		var pivot: Node3D = li["node"]
		var ph := float(li["phase"])
		pivot.rotation.x = sin(wind_t * (2.2 + wind_strength * 2.6) + ph) * flap + wind_strength * 0.35
		pivot.rotation.z = sin(wind_t * 1.7 + ph * 1.6) * flap * 0.35

# Ver56: 広場の屋台3基（果物・魚・花）。縞模様の幌が風で揺れ、試食が1日1回できる
func _build_v56_market() -> void:
	var defs := [
		{"pos": Vector3(12.5, 0, 8.5), "name": "果物の屋台", "col": Color(0.92, 0.35, 0.30), "goods": [Color(0.92, 0.25, 0.2), Color(1.0, 0.62, 0.2), Color(0.98, 0.85, 0.3)]},
		{"pos": Vector3(-12.5, 0, -8.5), "name": "魚の屋台", "col": Color(0.25, 0.55, 0.92), "goods": [Color(0.55, 0.8, 1.0), Color(0.75, 0.9, 1.0), Color(0.4, 0.65, 0.95)]},
		{"pos": Vector3(8.5, 0, -12.5), "name": "花の屋台", "col": Color(0.65, 0.45, 0.92), "goods": [Color(1.0, 0.55, 0.75), Color(0.98, 0.8, 0.35), Color(0.85, 0.65, 1.0)]}]
	for si in defs.size():
		var d: Dictionary = defs[si]
		var pos: Vector3 = d["pos"]
		stall_positions.append(pos)
		var stall := Node3D.new(); stall.position = pos
		var to_center := -pos; to_center.y = 0
		stall.rotation.y = atan2(to_center.x, to_center.z)  # 正面（+z）を広場の中心へ
		add_child(stall)
		box(stall, Vector3(0, 0.55, 0.35), Vector3(3.2, 1.1, 1.3), Color(0.62, 0.45, 0.28))  # 台
		box(stall, Vector3(0, 1.14, 0.35), Vector3(3.4, 0.1, 1.5), Color(0.78, 0.60, 0.38))  # 天板
		for px in [-1.55, 1.55]:
			for pz in [-0.45, 1.05]:
				box(stall, Vector3(px, 1.45, pz), Vector3(0.14, 2.9, 0.14), Color(0.5, 0.38, 0.24))  # 支柱
		# 縞模様の幌（前縁を軸に風ではためく）
		var awning := Node3D.new(); awning.position = Vector3(0, 2.95, 1.15); stall.add_child(awning)
		for k in 6:
			var stripe_col: Color = d["col"] if k % 2 == 0 else Color(0.98, 0.97, 0.94)
			var stripe := box(awning, Vector3(-1.5 + k * 0.6, 0, -0.85), Vector3(0.6, 0.06, 1.9), stripe_col)
			stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		box(awning, Vector3(0, -0.16, 0.08), Vector3(3.6, 0.34, 0.05), d["col"])  # 前垂れ
		stall_awnings.append({"node": awning, "phase": float(si) * 2.1})
		# 品物（色とりどりの山）と木箱・提灯
		for gi in 9:
			var good := MeshInstance3D.new(); var gm := SphereMesh.new()
			gm.radius = 0.17; gm.height = 0.34; gm.radial_segments = 10; gm.rings = 6
			good.mesh = gm; good.material_override = mat(d["goods"][gi % 3])
			good.position = Vector3(-1.2 + (gi % 3) * 1.2 + (0.14 if gi >= 6 else 0.0), 1.36 + (0.26 if gi >= 6 else 0.0), 0.35)
			good.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stall.add_child(good)
		box(stall, Vector3(-2.05, 0.32, 0.75), Vector3(0.65, 0.65, 0.65), Color(0.7, 0.53, 0.33))
		box(stall, Vector3(2.05, 0.32, 0.75), Vector3(0.65, 0.65, 0.65), Color(0.64, 0.48, 0.30))
		var lantern := MeshInstance3D.new(); var lam := SphereMesh.new()
		lam.radius = 0.24; lam.height = 0.56; lam.radial_segments = 12; lam.rings = 8
		lantern.mesh = lam
		var lmat := mat(Color(1.0, 0.72, 0.35)); lmat.emission_enabled = true
		lmat.emission = Color(1.0, 0.62, 0.25); lmat.emission_energy_multiplier = 1.3
		lantern.material_override = lmat; lantern.position = Vector3(1.55, 2.45, 1.15)
		lantern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stall.add_child(lantern)
		var slab := Label3D.new(); slab.text = d["name"]; slab.font_size = 64; slab.pixel_size = 0.005
		slab.modulate = Color(1, 1, 1); slab.outline_size = 12; slab.outline_modulate = Color(0.2, 0.14, 0.1)
		slab.position = Vector3(0, 3.55, 0.3); slab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; stall.add_child(slab)
		_outline_tree(stall, 0.030)  # Ver68: 屋台の台・幌・木箱にも輪郭線（家・木と絵柄を揃える）

func _near_stall_idx() -> int:
	for si in stall_positions.size():
		if player.position.distance_to(stall_positions[si] + Vector3(0, 1, 0)) < 3.8: return si
	return -1

func _update_v56(delta: float) -> void:
	# 幌のはためきは風の強さに連動（洗濯物と同じ風を共有し、急に切り替わらない）
	for aw in stall_awnings:
		var node: Node3D = aw["node"]
		var ph := float(aw["phase"])
		var target_x := -0.30 + sin(wind_t * (2.0 + wind_strength * 2.4) + ph) * (0.03 + wind_strength * 0.13)
		node.rotation.x = lerpf(node.rotation.x, target_x, clamp(delta * 8.0, 0.0, 1.0))
		node.rotation.z = sin(wind_t * 1.5 + ph * 1.7) * (0.012 + wind_strength * 0.045)

# Ver59: 風見の丘（地形の起伏 第二段階）。一番高い丘に展望スポットを置き、
# 丘の斜面には草むらと岩を地形の高さに沿って散らす（施設・道の平坦部は避ける）
func _build_v59_lookout() -> void:
	var base_y := _terrain_h(lookout_pos.x, lookout_pos.z)
	var deck := Node3D.new(); deck.position = Vector3(lookout_pos.x, base_y, lookout_pos.z); deck.rotation.y = 0.785  # ベンチの正面（+z）を村のある南東へ向ける
	add_child(deck)
	# 石畳の円形テラス（地形に沿う高さ。当たり判定は地形のままなので歩いて登れる）
	for i in 12:
		var ang := TAU * i / 12.0
		var sx2 := cos(ang) * 2.6; var sz2 := sin(ang) * 2.6
		var slab := box(deck, Vector3(sx2, _terrain_h(lookout_pos.x + sx2, lookout_pos.z + sz2) - base_y + 0.06, sz2), Vector3(1.5, 0.14, 1.5), Color(0.52, 0.5, 0.47) if i % 2 == 0 else Color(0.44, 0.42, 0.4))
		_slab_no_shadow(slab)
	box(deck, Vector3(0, 0.07, 0), Vector3(3.4, 0.14, 3.4), Color(0.5, 0.48, 0.45))
	# ベンチ・看板・旗竿（旗は風ではためく）
	box(deck, Vector3(0, 0.45, 1.4), Vector3(2.2, 0.12, 0.55), Color(0.6, 0.44, 0.28))
	box(deck, Vector3(0, 0.85, 1.68), Vector3(2.2, 0.5, 0.1), Color(0.55, 0.4, 0.26))
	for bx in [-0.9, 0.9]: box(deck, Vector3(bx, 0.2, 1.4), Vector3(0.14, 0.4, 0.5), Color(0.45, 0.33, 0.22))
	box(deck, Vector3(-2.2, 0.8, -1.6), Vector3(0.14, 1.6, 0.14), Color(0.5, 0.38, 0.24))
	box(deck, Vector3(-2.2, 1.45, -1.6), Vector3(1.7, 0.55, 0.08), Color(0.66, 0.5, 0.32))
	var slab2 := Label3D.new(); slab2.text = "風見の丘"; slab2.font_size = 72; slab2.pixel_size = 0.005
	slab2.modulate = Color(1, 1, 1); slab2.outline_size = 12; slab2.outline_modulate = Color(0.2, 0.14, 0.1)
	slab2.position = Vector3(-2.2, 2.05, -1.6); slab2.billboard = BaseMaterial3D.BILLBOARD_ENABLED; deck.add_child(slab2)
	box(deck, Vector3(2.3, 1.7, -1.8), Vector3(0.1, 3.6, 0.1), Color(0.55, 0.42, 0.28))
	lookout_flag = Node3D.new(); lookout_flag.position = Vector3(2.3, 3.25, -1.8); deck.add_child(lookout_flag)
	for k in 3:
		var fst := box(lookout_flag, Vector3(0.42 + k * 0.4, -0.05 * k, 0), Vector3(0.42, 0.62 - k * 0.1, 0.04), Color(0.9, 0.3, 0.32) if k % 2 == 0 else Color(0.98, 0.96, 0.92))
		_slab_no_shadow(fst)
	for lx in [-2.8, 2.8]:
		box(deck, Vector3(lx, 0.55, 1.9), Vector3(0.12, 1.1, 0.12), Color(0.4, 0.32, 0.24))
		var lamp := MeshInstance3D.new(); var lm := SphereMesh.new()
		lm.radius = 0.2; lm.height = 0.46; lm.radial_segments = 10; lm.rings = 6; lamp.mesh = lm
		var lmat := mat(Color(1.0, 0.74, 0.38)); lmat.emission_enabled = true
		lmat.emission = Color(1.0, 0.62, 0.25); lmat.emission_energy_multiplier = 1.2
		lamp.material_override = lmat; lamp.position = Vector3(lx, 1.25, 1.9)
		_slab_no_shadow(lamp); deck.add_child(lamp)
	# 丘の斜面の草むらと岩（高い所だけ。決定的な配置で毎回同じ景色、影なしで軽量）
	var rng59 := RandomNumberGenerator.new(); rng59.seed = 59059
	for i in 900:
		var gx := rng59.randf_range(-185.0, 185.0); var gz := rng59.randf_range(-185.0, 185.0)
		var gh := _terrain_h(gx, gz)
		if gh < 1.7: continue
		if Vector2(gx - lookout_pos.x, gz - lookout_pos.z).length() < 5.0: continue
		var tuft := MeshInstance3D.new(); var tm := CylinderMesh.new()
		tm.top_radius = 0.02; tm.bottom_radius = 0.3; tm.height = rng59.randf_range(0.5, 0.95); tm.radial_segments = 6
		tuft.mesh = tm; tuft.material_override = mat(Color(0.32, 0.62, 0.3) if i % 3 else Color(0.45, 0.72, 0.34))
		tuft.position = Vector3(gx, gh + tm.height * 0.42, gz); tuft.rotation.z = rng59.randf_range(-0.14, 0.14)
		_slab_no_shadow(tuft); add_child(tuft); hill_tufts += 1
		if i % 17 == 0:
			var rock := MeshInstance3D.new(); var rm := SphereMesh.new()
			rm.radius = rng59.randf_range(0.4, 0.8); rm.height = rm.radius * 1.3; rm.radial_segments = 8; rm.rings = 5
			rock.mesh = rm; rock.material_override = mat(Color(0.55, 0.56, 0.6))
			rock.position = Vector3(gx + 1.2, _terrain_h(gx + 1.2, gz + 0.8) + rm.radius * 0.3, gz + 0.8)
			add_child(rock)

func _slab_no_shadow(n: MeshInstance3D) -> void:
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _update_v59(delta: float) -> void:
	# 旗は風向きへ滑らかに向き、風の強さではためく（洗濯物・屋台幌と同じ風を共有）
	if lookout_flag:
		lookout_flag.rotation.y = lerp_angle(lookout_flag.rotation.y, -wind_angle, clamp(delta * 3.0, 0.0, 1.0))
		lookout_flag.rotation.z = sin(wind_t * (2.4 + wind_strength * 3.0)) * (0.04 + wind_strength * 0.16)
		lookout_flag.rotation.x = sin(wind_t * 1.9 + 1.2) * (0.02 + wind_strength * 0.08)
	# 風見の丘の発見（初回だけ。実績「風見の丘を見つける」にもつながる）
	if not lookout_found and not in_dungeon and player:
		var d := Vector2(player.position.x - lookout_pos.x, player.position.z - lookout_pos.z).length()
		if d < 6.0:
			lookout_found = true
			show_msg("風見の丘を見つけた！見晴らしがいい。実績の報酬を受け取れるよ")
			_play_se(1318.0, 0.35, 0.14); save_game()

# Ver63: ストーリーv1.4「大地の傷」。崖・池・風見の丘の3地点に、
# 人工的に整えられた地形の痕跡を示す光る結晶マーカーを置く（調査中だけ表示）
func _scar_site_pos(i: int) -> Vector3:
	return [cliff_pos + Vector3(-4, 0, 6), pond_pos + Vector3(14, 0, 10), lookout_pos + Vector3(3, 0, 3)][i]

func _build_v63_scars() -> void:
	for i in 3:
		var pos := _scar_site_pos(i)
		var root := Node3D.new()
		root.position = Vector3(pos.x, _terrain_h(pos.x, pos.z), pos.z)
		add_child(root)
		var cry := MeshInstance3D.new(); var cm := PrismMesh.new(); cm.size = Vector3(0.7, 2.2, 0.7)
		cry.mesh = cm; cry.position = Vector3(0, 1.5, 0); cry.rotation.y = 0.6
		cry.material_override = mat(Color(0.45, 0.9, 1.0))
		cry.material_override.emission_enabled = true; cry.material_override.emission = Color(0.35, 0.8, 1.0)
		cry.material_override.emission_energy_multiplier = 1.4
		cry.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(cry)
		var ring := MeshInstance3D.new(); var rm := TorusMesh.new(); rm.inner_radius = 1.5; rm.outer_radius = 1.8
		ring.mesh = rm; ring.position = Vector3(0, 0.25, 0); ring.scale = Vector3(1, 0.35, 1)
		ring.material_override = mat(Color(0.6, 0.95, 1.0))
		ring.material_override.emission_enabled = true; ring.material_override.emission = Color(0.4, 0.85, 1.0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(ring)
		var lab := Label3D.new(); lab.text = "大地の傷？"; lab.font_size = 64; lab.pixel_size = 0.006
		lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lab.position = Vector3(0, 3.4, 0)
		lab.modulate = Color(0.75, 0.95, 1.0); lab.outline_size = 12; lab.outline_modulate = Color(0.08, 0.16, 0.24)
		root.add_child(lab)
		root.visible = false
		scar_markers.append({"root": root, "cry": cry, "ring": ring})

var scar_t := 0.0
func _update_v63(delta: float) -> void:
	scar_t += delta
	for i in scar_markers.size():
		var mk: Dictionary = scar_markers[i]
		var show_mk: bool = story_state == 19 and not scar_sites.has(i)
		mk["root"].visible = show_mk
		if show_mk:
			var pulse := 1.0 + sin(scar_t * 2.6 + i * 1.7) * 0.10  # 補間・周期運動で急に切り替わらない
			mk["cry"].scale = Vector3(pulse, 1.0 + sin(scar_t * 2.6 + i * 1.7) * 0.06, pulse)
			mk["cry"].rotation.y += delta * 0.9
			mk["ring"].rotation.y -= delta * 0.6

# Ver82: ストーリーv1.5「村の祭りと来訪者」。祭りの提灯3基（手伝い中だけ光る）と、
# 空から落ちた金属片＝軌道遺跡の破片（v1.5開始後に出現、輪郭線付きで絵柄を揃える）
func _fest_site_pos(i: int) -> Vector3:
	return [Vector3(10, 0, 6.5), Vector3(-10, 0, -6.5), Vector3(6.5, 0, -10)][i]

func _build_v82_festival() -> void:
	var cols := [Color(1.0, 0.55, 0.30), Color(0.35, 0.65, 1.0), Color(1.0, 0.55, 0.80)]
	var names := ["祭りの手伝い：果物", "祭りの手伝い：魚", "祭りの手伝い：花"]
	for i in 3:
		var pos := _fest_site_pos(i)
		var root := Node3D.new()
		root.position = Vector3(pos.x, _terrain_h(pos.x, pos.z), pos.z)
		add_child(root)
		var pole := box(root, Vector3(0, 1.5, 0), Vector3(0.14, 3.0, 0.14), Color(0.42, 0.30, 0.20))
		_add_outline(pole, 0.03)
		var arm90 := box(root, Vector3(0.45, 2.92, 0), Vector3(1.05, 0.12, 0.12), Color(0.42, 0.30, 0.20))
		_add_outline(arm90, 0.025)  # Ver90: 祭り提灯の腕木にも輪郭線（柱・広場まわりと絵柄を揃える）
		var lant := MeshInstance3D.new(); var lm := SphereMesh.new()
		lm.radius = 0.42; lm.height = 0.95; lm.radial_segments = 14; lm.rings = 8
		lant.mesh = lm
		var lmat := mat(cols[i]); lmat.emission_enabled = true
		lmat.emission = cols[i]; lmat.emission_energy_multiplier = 1.15
		lant.material_override = lmat; lant.position = Vector3(0.85, 2.35, 0)
		lant.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(lant)
		var lab := Label3D.new(); lab.text = names[i]; lab.font_size = 64; lab.pixel_size = 0.006
		lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lab.position = Vector3(0, 3.8, 0)
		lab.modulate = Color(1.0, 0.92, 0.75); lab.outline_size = 12; lab.outline_modulate = Color(0.25, 0.14, 0.08)
		root.add_child(lab)
		root.visible = false
		fest_markers.append({"root": root, "lant": lant, "phase": float(i) * 2.1})
	# 空の金属片：斜めに突き刺さった板＋発光する亀裂＋周囲の破片
	frag_root = Node3D.new()
	frag_root.position = Vector3(frag_pos.x, _terrain_h(frag_pos.x, frag_pos.z), frag_pos.z)
	add_child(frag_root)
	var plate := box(frag_root, Vector3(0, 1.35, 0), Vector3(2.6, 3.1, 0.28), Color(0.62, 0.68, 0.78))
	plate.rotation = Vector3(-0.38, 0.5, 0.22)
	_add_outline(plate, 0.05)
	var plate2 := box(frag_root, Vector3(1.15, 0.75, 0.7), Vector3(1.5, 1.9, 0.22), Color(0.52, 0.58, 0.70))
	plate2.rotation = Vector3(0.30, -0.4, -0.35)
	_add_outline(plate2, 0.045)
	for k in 4:
		var crack := box(frag_root, Vector3(-0.8 + k * 0.55, 1.0 + k * 0.42, 0.55 - k * 0.12), Vector3(0.09, 0.85, 0.09), Color(0.45, 0.9, 1.0))
		crack.rotation.z = 0.5 - k * 0.28
		crack.material_override.emission_enabled = true
		crack.material_override.emission = Color(0.35, 0.8, 1.0)
		crack.material_override.emission_energy_multiplier = 1.6
		crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var flab := Label3D.new(); flab.text = "空の金属片"; flab.font_size = 64; flab.pixel_size = 0.006
	flab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; flab.position = Vector3(0, 4.1, 0)
	flab.modulate = Color(0.80, 0.94, 1.0); flab.outline_size = 12; flab.outline_modulate = Color(0.08, 0.16, 0.24)
	frag_root.add_child(flab)
	frag_root.visible = false

var fest_t := 0.0
func _update_v82(delta: float) -> void:
	fest_t += delta
	for i in fest_markers.size():
		var mk: Dictionary = fest_markers[i]
		var show_mk: bool = story_state == 22 and not fest_sites.has(i)
		mk["root"].visible = show_mk
		if show_mk:
			# 提灯は補間・周期運動でゆっくり揺れる（急な切り替わりなし）
			mk["lant"].rotation.z = sin(fest_t * 1.6 + float(mk["phase"])) * 0.10
			mk["lant"].position.y = 2.35 + sin(fest_t * 1.6 + float(mk["phase"]) - 0.7) * 0.05
	if frag_root:
		frag_root.visible = story_state >= 23
		if frag_root.visible:
			var pulse := 1.0 + sin(fest_t * 2.2) * 0.02
			frag_root.scale = Vector3(pulse, pulse, pulse)

# Ver61: 星屑の小径。村の北西から風見の丘まで、光る石が順に脈打って道を教える
# （展望台は遠く、行き方が分からなかった弱点への対応。影なし・地形追随で軽量）
func _build_v61_trail() -> void:
	var from := Vector3(-20, 0, -24)
	var to := lookout_pos + Vector3(4, 0, 6)
	for i in 17:
		var t := float(i) / 16.0
		var px := lerpf(from.x, to.x, t) + sin(t * 9.0) * 3.0
		var pz := lerpf(from.z, to.z, t) + cos(t * 7.0) * 2.0
		var stone := MeshInstance3D.new(); var sm := CylinderMesh.new()
		sm.top_radius = 1.05; sm.bottom_radius = 1.25; sm.height = 0.22; sm.radial_segments = 9
		stone.mesh = sm
		var smat := mat(Color(0.55, 0.58, 0.66))
		smat.emission_enabled = true; smat.emission = Color(0.45, 0.75, 1.0); smat.emission_energy_multiplier = 0.35
		stone.material_override = smat
		stone.position = Vector3(px, _terrain_h(px, pz) + 0.1, pz)
		stone.rotation.y = t * 5.0
		_slab_no_shadow(stone); add_child(stone)
		trail_stones.append({"mat": smat, "idx": i, "pos": stone.position})
		# 小さな星屑の結晶を石の脇に
		var cry := MeshInstance3D.new(); var cm := CylinderMesh.new()
		cm.top_radius = 0.02; cm.bottom_radius = 0.16; cm.height = 0.55; cm.radial_segments = 6
		cry.mesh = cm
		var cmat := mat(Color(0.65, 0.85, 1.0)); cmat.emission_enabled = true
		cmat.emission = Color(0.4, 0.7, 1.0); cmat.emission_energy_multiplier = 0.9
		cry.material_override = cmat
		cry.position = Vector3(px + 1.0, _terrain_h(px + 1.0, pz + 0.6) + 0.28, pz + 0.6)
		cry.rotation.z = 0.18
		_slab_no_shadow(cry); add_child(cry)

func _update_v61(delta: float) -> void:
	# 光の波が村から風見の丘へ流れる（進む向きが目で分かる）。夜は少し強く光る
	var night_boost: float = 1.0
	if psm: night_boost = 1.0 + clampf(1.0 - psm.sky_top_color.v * 2.0, 0.0, 0.8)
	for st in trail_stones:
		var wave: float = 0.5 + 0.5 * sin(wind_t * 2.2 - float(st["idx"]) * 0.85)
		st["mat"].emission_energy_multiplier = (0.35 + wave * wave * 1.1) * night_boost


func _build_v47_life() -> void:
	fairy = Node3D.new(); fairy.position = fairy_pos; add_child(fairy)
	fairy_mat = mat(Color(1.0, 0.9, 0.45))
	fairy_mat.emission_enabled = true; fairy_mat.emission = Color(1.0, 0.85, 0.35)
	fairy_mat.emission_energy_multiplier = 1.6
	fairy_core = MeshInstance3D.new(); var fm := SphereMesh.new()
	fm.radius = 0.23; fm.height = 0.48; fm.radial_segments = 12; fm.rings = 8
	fairy_core.mesh = fm; fairy_core.material_override = fairy_mat
	fairy_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fairy.add_child(fairy_core)
	for side in [-1.0, 1.0]:
		var wing := MeshInstance3D.new(); var wm := SphereMesh.new()
		wm.radius = 0.16; wm.height = 0.32; wm.radial_segments = 10; wm.rings = 6
		wing.mesh = wm
		var wmat := mat(Color(0.75, 0.9, 1.0, 0.55))
		wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wmat.emission_enabled = true; wmat.emission = Color(0.6, 0.8, 1.0)
		wing.material_override = wmat
		wing.scale = Vector3(1.5, 0.55, 0.18)
		wing.position = Vector3(side * 0.22, 0.08, -0.05)
		wing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fairy.add_child(wing)
		if side < 0.0: fairy_wing_l = wing
		else: fairy_wing_r = wing
	var flabel := Label3D.new(); flabel.text = "ルミ"; flabel.font_size = 42
	flabel.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	flabel.modulate = Color(1.0, 0.95, 0.7); flabel.outline_size = 10
	flabel.position = Vector3(0, 0.42, 0); fairy.add_child(flabel)
	# 光る花畑（シード固定。村・星見の里・池の周りに群生し、風で揺れる）
	var frng := RandomNumberGenerator.new(); frng.seed = 47047
	var centers := [Vector3(0, 0, 14), Vector3(112, 0, 72), Vector3(-38, 0, 30), Vector3(46, 0, -34), Vector3(-70, 0, -52)]
	var petal_cols := [Color(1.0, 0.55, 0.75), Color(0.65, 0.8, 1.0), Color(1.0, 0.9, 0.45), Color(0.85, 0.65, 1.0)]
	for ci in centers.size():
		for i in 16:
			var fp: Vector3 = centers[ci] + Vector3(frng.randf_range(-9, 9), 0, frng.randf_range(-9, 9))
			if fp.length() < 6.0: continue
			var fl := Node3D.new(); fl.position = fp; add_child(fl)
			box(fl, Vector3(0, 0.22, 0), Vector3(0.05, 0.44, 0.05), Color(0.2, 0.5, 0.22))
			var head := MeshInstance3D.new(); var hm := SphereMesh.new()
			hm.radius = 0.14; hm.height = 0.2; hm.radial_segments = 10; hm.rings = 6
			head.mesh = hm
			var hmat := mat(petal_cols[(ci + i) % petal_cols.size()])
			hmat.emission_enabled = true; hmat.emission = petal_cols[(ci + i) % petal_cols.size()]
			hmat.emission_energy_multiplier = 0.55
			head.material_override = hmat; head.position.y = 0.5
			head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			fl.add_child(head)
			glow_flowers.append({"node": fl, "phase": frng.randf() * TAU})
	# 空を回る鳥（昼の空に生命感。羽ばたきは翼の回転で表現）
	for i in 6:
		var bird := Node3D.new(); add_child(bird)
		var bcol := Color(0.25, 0.3, 0.45) if i % 2 == 0 else Color(0.95, 0.95, 0.98)
		box(bird, Vector3.ZERO, Vector3(0.22, 0.18, 0.55), bcol)
		var wl := box(bird, Vector3(-0.5, 0.05, 0), Vector3(0.95, 0.05, 0.34), bcol)
		var wr := box(bird, Vector3(0.5, 0.05, 0), Vector3(0.95, 0.05, 0.34), bcol)
		sky_birds.append({"node": bird, "wl": wl, "wr": wr,
			"center": Vector3(frng.randf_range(-70, 70), frng.randf_range(26, 40), frng.randf_range(-70, 70)),
			"r": frng.randf_range(18, 42), "spd": frng.randf_range(0.05, 0.1) * (1.0 if i % 2 == 0 else -1.0),
			"phase": frng.randf() * TAU})

# Ver47: ルミ・花・鳥の毎フレーム更新（補間とsin波で滑らかに）
func _update_v47_life(delta: float) -> void:
	if fairy and is_instance_valid(fairy) and player:
		var back := Basis(Vector3.UP, player.rotation.y) * Vector3(0.95, 0, 0.75)
		var target := player.position + back + Vector3(0, 2.3 + sin(anim_t * 2.6) * 0.16, 0)
		# 離れすぎたら近くへ寄せ直し、通常は遅れてついてくる（瞬間移動しない）
		if fairy_pos.distance_to(target) > 26.0: fairy_pos = target
		fairy_pos = fairy_pos.lerp(target, clamp(delta * 4.6, 0.0, 1.0))
		fairy.position = fairy_pos
		fairy.rotation.y = lerp_angle(fairy.rotation.y, player.rotation.y, clamp(delta * 5.0, 0.0, 1.0))
		var flap := sin(anim_t * 26.0) * 0.65
		if fairy_wing_l: fairy_wing_l.rotation.z = 0.35 + flap
		if fairy_wing_r: fairy_wing_r.rotation.z = -0.35 - flap
		var pulse := 1.0 + sin(anim_t * 4.4) * 0.12
		fairy_core.scale = Vector3(pulse, pulse, pulse)
		var ec: Color = ELEM_COLORS.get(party[party_idx]["element"], Color(1.0, 0.85, 0.35))
		fairy_mat.emission = fairy_mat.emission.lerp(ec, clamp(delta * 3.0, 0.0, 1.0))
	for gf in glow_flowers:
		var fn: Node3D = gf["node"]
		if fn.position.distance_to(player.position) > 70.0: continue
		fn.rotation.z = sin(anim_t * 1.9 + float(gf["phase"])) * 0.09
		fn.rotation.x = cos(anim_t * 1.5 + float(gf["phase"])) * 0.06
	for bd in sky_birds:
		var bn: Node3D = bd["node"]
		var ang: float = float(bd["phase"]) + anim_t * float(bd["spd"]) * TAU * 0.16
		var c: Vector3 = bd["center"]; var r: float = float(bd["r"])
		bn.position = c + Vector3(cos(ang) * r, sin(anim_t * 0.7 + float(bd["phase"])) * 1.6, sin(ang) * r)
		bn.rotation.y = -ang + (0.0 if float(bd["spd"]) > 0.0 else PI)
		var bf := sin(anim_t * 9.0 + float(bd["phase"]) * 3.0) * 0.55
		(bd["wl"] as Node3D).rotation.z = bf
		(bd["wr"] as Node3D).rotation.z = -bf


# Ver48: 星見の観測塔（北東の目印。夜は回る光の帯で遠くからでも分かる。軽量な造形のみ）
func _build_v48_tower() -> void:
	var tower := Node3D.new(); tower.position = tower_pos; add_child(tower)
	var stone := Color(0.82, 0.78, 0.70); var stone_d := Color(0.62, 0.58, 0.52)
	var base := MeshInstance3D.new(); var bm := CylinderMesh.new()
	bm.top_radius = 3.4; bm.bottom_radius = 3.9; bm.height = 1.0; bm.radial_segments = 18
	base.mesh = bm; base.material_override = mat(stone_d); base.position.y = 0.5; tower.add_child(base)
	var shaft := MeshInstance3D.new(); var shm := CylinderMesh.new()
	shm.top_radius = 2.0; shm.bottom_radius = 2.7; shm.height = 11.0; shm.radial_segments = 18
	shaft.mesh = shm; shaft.material_override = mat(stone); shaft.position.y = 6.5; tower.add_child(shaft)
	for ring_y in [3.2, 6.4, 9.6]:
		var ring := MeshInstance3D.new(); var rm := TorusMesh.new()
		var rr: float = lerpf(2.62, 2.08, (ring_y - 1.0) / 11.0)
		rm.inner_radius = rr - 0.14; rm.outer_radius = rr + 0.14; ring.mesh = rm
		ring.material_override = mat(Color(0.35, 0.45, 0.75)); ring.position.y = ring_y; tower.add_child(ring)
	var balcony := MeshInstance3D.new(); var bam := CylinderMesh.new()
	bam.top_radius = 3.5; bam.bottom_radius = 3.1; bam.height = 0.55; bam.radial_segments = 18
	balcony.mesh = bam; balcony.material_override = mat(stone_d); balcony.position.y = 12.25; tower.add_child(balcony)
	for pi in 10:
		var pa := TAU * pi / 10.0
		box(tower, Vector3(cos(pa) * 3.3, 12.95, sin(pa) * 3.3), Vector3(0.14, 0.9, 0.14), Color(0.45, 0.38, 0.30))
	var dome := MeshInstance3D.new(); var dm := SphereMesh.new()
	dm.radius = 2.55; dm.height = 5.1; dm.radial_segments = 18; dm.rings = 10
	dome.mesh = dm; dome.material_override = mat(Color(0.22, 0.38, 0.78))
	dome.position.y = 13.1; dome.scale = Vector3(1.0, 0.78, 1.0); tower.add_child(dome)
	var scope := MeshInstance3D.new(); var scm := CylinderMesh.new()
	scm.top_radius = 0.34; scm.bottom_radius = 0.46; scm.height = 3.6; scm.radial_segments = 12
	scope.mesh = scm; scope.material_override = mat(Color(0.85, 0.70, 0.30))
	scope.position = Vector3(1.7, 14.3, 0); scope.rotation.z = -1.05; tower.add_child(scope)
	box(tower, Vector3(0, 1.15, 2.72), Vector3(1.1, 2.3, 0.18), Color(0.40, 0.26, 0.16))
	tower_lamp_mat = mat(Color(1.0, 0.88, 0.45))
	tower_lamp_mat.emission_enabled = true; tower_lamp_mat.emission = Color(1.0, 0.82, 0.35)
	for wi in 6:
		var wa := TAU * wi / 6.0 + 0.4
		var wy := 4.2 + float(wi % 3) * 2.9
		var wr: float = lerpf(2.62, 2.08, (wy - 1.0) / 11.0) + 0.04
		var win := box(tower, Vector3(cos(wa) * wr, wy, sin(wa) * wr), Vector3(0.52, 0.78, 0.1), Color(1, 1, 1))
		win.material_override = tower_lamp_mat; win.rotation.y = -wa + PI * 0.5
	var lamp := MeshInstance3D.new(); var lm := SphereMesh.new()
	lm.radius = 0.42; lm.height = 0.84; lm.radial_segments = 12; lm.rings = 8
	lamp.mesh = lm; lamp.material_override = tower_lamp_mat; lamp.position.y = 15.35
	lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tower.add_child(lamp)
	var lab := Label3D.new(); lab.text = "星見の観測塔"; lab.font_size = 64; lab.pixel_size = 0.013
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lab.modulate = Color(0.85, 0.92, 1.0)
	lab.outline_size = 12; lab.position = Vector3(0, 17.2, 0); tower.add_child(lab)
	_outline_tree(tower, 0.05)  # Ver71: 観測塔にも輪郭線（家・木・屋台・風車と絵柄を揃える。発光窓・ランプは透明でないため線が付くが小さい）
	# 夜に回る光の帯（半透明・影なし。昼はほぼ消える）
	tower_beam = Node3D.new(); tower_beam.position = Vector3(0, 15.35, 0); tower.add_child(tower_beam)
	tower_beam_mat = mat(Color(1.0, 0.90, 0.55, 0.0))
	tower_beam_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tower_beam_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for side in [1.0, -1.0]:
		var beam := MeshInstance3D.new(); var bem := CylinderMesh.new()
		bem.top_radius = 0.18; bem.bottom_radius = 2.4; bem.height = 20.0; bem.radial_segments = 12
		beam.mesh = bem; beam.material_override = tower_beam_mat
		beam.position = Vector3(side * 10.0, 0, 0); beam.rotation.z = side * PI * 0.5
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tower_beam.add_child(beam)
	_build_v49_wisps(tower)

# Ver49: 闇の影（観測塔の周りを滑らかに巡る。v1.3開始前は薄く、開始後は濃くなる）
func _build_v49_wisps(parent: Node3D) -> void:
	for wi in 6:
		var w := MeshInstance3D.new(); var wm := SphereMesh.new()
		wm.radius = 0.42; wm.height = 0.84; wm.radial_segments = 10; wm.rings = 6
		w.mesh = wm
		var wmat := mat(Color(0.16, 0.08, 0.30, 0.55)); wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wmat.emission_enabled = true; wmat.emission = Color(0.45, 0.15, 0.85)
		w.material_override = wmat; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(w); shadow_wisps.append(w)

func _update_v48_tower(delta: float) -> void:
	if not tower_beam or not is_instance_valid(tower_beam): return
	tower_beam.rotation.y += delta * 0.45
	var daylight: float = clamp(sin(day_t * TAU) * 1.6 + 0.35, 0.06, 1.0)
	var night: float = clamp((0.55 - daylight) * 2.2, 0.0, 1.0)
	# 明るさは補間で滑らかに（昼夜の境目で急に点いたり消えたりしない）
	tower_beam_mat.albedo_color.a = lerpf(tower_beam_mat.albedo_color.a, night * 0.20, clamp(delta * 2.5, 0.0, 1.0))
	if tower_lamp_mat: tower_lamp_mat.emission_energy_multiplier = 0.35 + night * 1.9
	# Ver49: 闇の影は補間で巡回し、v1.3進行中は濃く・速く（急な切り替わりなし）
	wisp_t += delta * (1.5 if story_state >= 15 and story_state < 18 else 0.8)
	var wisp_a: float = 0.75 if story_state >= 15 else 0.30
	for wi in shadow_wisps.size():
		var w: MeshInstance3D = shadow_wisps[wi]
		var wa := wisp_t * 0.55 + TAU * wi / 6.0
		var wr2 := 5.2 + sin(wisp_t * 0.9 + wi * 1.7) * 0.7
		w.position = Vector3(cos(wa) * wr2, 6.5 + sin(wisp_t * 1.3 + wi * 2.1) * 2.2, sin(wa) * wr2)
		var wm2: StandardMaterial3D = w.material_override
		wm2.albedo_color.a = lerpf(wm2.albedo_color.a, wisp_a, clamp(delta * 1.5, 0.0, 1.0))

# Ver50: 星骸洞の案内看板（木の板＋支柱＋読みやすい文字。報酬条件を明示）
func _build_dungeon_sign(pos: Vector3) -> void:
	var sign := Node3D.new(); sign.position = pos; add_child(sign)
	for px in [-1.15, 1.15]:
		box(sign, Vector3(px, 0.85, 0), Vector3(0.18, 1.7, 0.18), Color(0.42, 0.29, 0.16))
	box(sign, Vector3(0, 2.05, 0), Vector3(3.3, 1.65, 0.14), Color(0.62, 0.45, 0.27))
	box(sign, Vector3(0, 2.05, 0.09), Vector3(3.05, 1.42, 0.05), Color(0.96, 0.9, 0.76))
	box(sign, Vector3(0, 2.98, 0), Vector3(3.5, 0.16, 0.34), Color(0.5, 0.34, 0.2))
	var lab := Label3D.new()
	lab.text = "星骸洞の案内\n敵を倒したら、外に出たら\n報酬がもらえます\n（星核エネルギー30消費）"
	lab.font_size = 64; lab.pixel_size = 0.0038  # Ver89: 板(3.05m幅)に収まる大きさ。近づいた時だけ読める
	lab.modulate = Color(0.24, 0.16, 0.08); lab.outline_size = 0
	lab.position = Vector3(0, 2.05, 0.16)
	lab.billboard = BaseMaterial3D.BILLBOARD_DISABLED  # Ver89: カメラ追従をやめ看板の面に固定
	lab.double_sided = false
	sign.add_child(lab)
	dungeon_signs.append(sign)

func _near_portal_idx() -> int:
	for pi in portal_positions.size():
		if player.position.distance_to(portal_positions[pi] + Vector3(0, 1, 0)) < 4.5: return pi
	return -1

# Ver46: フィールドボス（キャラごとの覚醒素材を落とす。倒すと10分後に復活・挑戦回数制限なし）
func _spawn_field_bosses() -> void:
	var now := int(Time.get_unix_time_from_system())
	for i in 7:
		var alive := false
		for e in enemies:
			if int(e.get("field_boss", -1)) == i: alive = true
		if alive: continue
		if int(field_boss_respawn.get(str(i), 0)) > now: continue
		_spawn_enemies(1)
		var e: Dictionary = enemies[enemies.size() - 1]
		var ecol: Color = ELEM_COLORS.get(party[i]["element"], Color(1, 1, 1))
		e["node"].position = FIELD_BOSS_POS[i] + Vector3(0, _terrain_h(FIELD_BOSS_POS[i].x, FIELD_BOSS_POS[i].z) + 1.35, 0)
		e["home"] = e["node"].position
		e["hp"] = 700.0 + pioneer_rank * 250.0
		e["field_boss"] = i; e["base_y"] = 1.35; e["golden"] = false
		e["node"].scale = Vector3(2.7, 2.7, 2.7); e["base_sx"] = 2.7
		if e.has("label"):
			e["label"].text = "%s HP %d" % [FIELD_BOSS_NAMES[i], int(e["hp"])]
			e["label"].modulate = ecol
		var crown := MeshInstance3D.new(); var crm := CylinderMesh.new()
		crm.top_radius = 0.42; crm.bottom_radius = 0.3; crm.height = 0.4; crown.mesh = crm
		var crmat := mat(Color(1.0, 0.82, 0.25)); crmat.emission_enabled = true; crmat.emission = Color(1.0, 0.75, 0.2)
		crown.material_override = crmat; crown.position.y = 1.05; e["node"].add_child(crown)
		var halo := MeshInstance3D.new(); var ham := TorusMesh.new()
		ham.inner_radius = 0.85; ham.outer_radius = 0.98; halo.mesh = ham
		var hamat := mat(ecol); hamat.emission_enabled = true; hamat.emission = ecol
		halo.material_override = hamat; halo.position.y = -0.55; e["node"].add_child(halo)

func _spawn_enemies(n: int) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = int(Time.get_ticks_msec() % 100000)
	for i in n:
		var e := CharacterBody3D.new()
		var a := rng.randf() * TAU; var d := rng.randf_range(25, 90)
		e.position = player.position + Vector3(cos(a)*d, 1.0, sin(a)*d)
		# Ver42: 町（安全地帯）の中には敵を出さない。境界の外へ押し出す
		for tc3 in town_centers:
			var rel3 := Vector2(e.position.x - tc3.x, e.position.z - tc3.z)
			if rel3.length() < TOWN_SAFE_R + 4.0:
				var push_dir: Vector2 = rel3.normalized() if rel3.length() > 0.1 else Vector2(cos(a), sin(a))
				e.position.x = tc3.x + push_dir.x * (TOWN_SAFE_R + 5.0)
				e.position.z = tc3.z + push_dir.y * (TOWN_SAFE_R + 5.0)
		add_child(e)
		var body := MeshInstance3D.new(); var sm := SphereMesh.new()
		sm.radius = 0.8; sm.height = 1.3; sm.radial_segments = 18; sm.rings = 12; body.mesh = sm
		var slime_cols := [Color(0.3,0.85,0.45), Color(0.35,0.7,1.0), Color(1.0,0.55,0.7), Color(1.0,0.72,0.3)]
		var golden := randf() < 0.05
		var kind := randi() % slime_cols.size()
		var scol: Color = Color(1.0, 0.82, 0.2) if golden else slime_cols[kind]
		var smat := mat(scol); smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		smat.albedo_color.a = 0.92; body.material_override = smat; e.add_child(body)
		var sprout := MeshInstance3D.new(); var spm := CylinderMesh.new()
		spm.top_radius = 0.02; spm.bottom_radius = 0.16; spm.height = 0.5
		sprout.mesh = spm; sprout.material_override = mat(Color(0.2,0.65,0.28))
		sprout.position.y = 0.85; sprout.rotation.z = 0.35; e.add_child(sprout)
		for sx2 in [-0.48, 0.48]:
			var cheek := MeshInstance3D.new(); var chm := SphereMesh.new()
			chm.radius = 0.14; chm.height = 0.28; cheek.mesh = chm
			cheek.material_override = mat(Color(1.0,0.65,0.65))
			cheek.position = Vector3(sx2, -0.05, 0.62); cheek.scale = Vector3(1, 0.6, 0.5); e.add_child(cheek)
		var hp_lab := Label3D.new(); hp_lab.text = "HP 30"; hp_lab.font_size = 72
		hp_lab.pixel_size = 0.005; hp_lab.modulate = Color(1,1,1)
		hp_lab.outline_size = 12; hp_lab.outline_modulate = Color(0.1,0.2,0.12)
		hp_lab.position.y = 1.45; hp_lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; e.add_child(hp_lab)
		var alert_lab := Label3D.new(); alert_lab.text = "！"; alert_lab.font_size = 150  # Ver38: 追跡・予備動作の合図
		alert_lab.pixel_size = 0.006; alert_lab.modulate = Color(1.0, 0.35, 0.25)
		alert_lab.outline_size = 14; alert_lab.outline_modulate = Color(0.25, 0.05, 0.05)
		alert_lab.position.y = 2.15; alert_lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; alert_lab.visible = false; e.add_child(alert_lab)
		var kind_hp: float = [30.0, 26.0, 30.0, 55.0][kind]
		var kind_names := ["緑スライム", "青スライム", "桃スライム", "橙スライム"]
		hp_lab.text = "%s HP %d" % [kind_names[kind], int(kind_hp)]
		# Ver27: 色ごとの小物（青=水滴・桃=リボン・橙=大きな葉）
		if not golden and kind == 1:
			var drop2 := MeshInstance3D.new(); var dpm := CylinderMesh.new()
			dpm.top_radius = 0.01; dpm.bottom_radius = 0.2; dpm.height = 0.55; drop2.mesh = dpm
			drop2.material_override = mat(Color(0.45, 0.8, 1.0)); drop2.position = Vector3(0.35, 0.95, 0); e.add_child(drop2)
		elif not golden and kind == 2:
			for rx in [-1, 1]:
				var rib := MeshInstance3D.new(); var rbm := CylinderMesh.new()
				rbm.top_radius = 0.02; rbm.bottom_radius = 0.17; rbm.height = 0.4; rib.mesh = rbm
				rib.material_override = mat(Color(0.95, 0.35, 0.6))
				rib.position = Vector3(0.42 + rx * 0.16, 0.92, 0.1); rib.rotation.z = rx * 1.25; e.add_child(rib)
		elif not golden and kind == 3:
			var leaf := MeshInstance3D.new(); leaf.mesh = _sphere(0.34)
			leaf.material_override = mat(Color(0.3, 0.72, 0.32))
			leaf.position = Vector3(0, 0.98, -0.1); leaf.scale = Vector3(1.3, 0.35, 0.8); leaf.rotation.z = 0.4; e.add_child(leaf)
		if golden:
			hp_lab.text = "黄金スライム HP 90"; hp_lab.modulate = Color(1, 0.88, 0.35)
			for ci in 5:
				var spike := MeshInstance3D.new(); var spm2 := CylinderMesh.new()
				spm2.top_radius = 0.01; spm2.bottom_radius = 0.11; spm2.height = 0.42; spike.mesh = spm2
				spike.material_override = mat(Color(1.0, 0.8, 0.15))
				var ca := TAU * ci / 5.0
				spike.position = Vector3(cos(ca) * 0.34, 0.78, sin(ca) * 0.34); e.add_child(spike)
			var band := MeshInstance3D.new(); var bdm := TorusMesh.new()
			bdm.inner_radius = 0.3; bdm.outer_radius = 0.42; band.mesh = bdm
			band.material_override = mat(Color(1.0, 0.8, 0.15)); band.position.y = 0.62; e.add_child(band)
		e.scale = Vector3.ONE * rng.randf_range(0.9, 1.25)
		var eye_nodes: Array = []
		for sx in [-0.3, 0.3]:
			var eye := MeshInstance3D.new(); var em := SphereMesh.new()
			em.radius = 0.11; em.height = 0.22; eye.mesh = em
			eye.material_override = mat(Color(0.05,0.05,0.1))
			eye.position = Vector3(sx, 0.15, 0.72); e.add_child(eye); eye_nodes.append(eye)
		# Ver50: スライムの造形密度（内側の核・底の縁・目のハイライト・双葉）
		var core := MeshInstance3D.new(); var com := SphereMesh.new()
		com.radius = 0.42; com.height = 0.8; com.radial_segments = 14; com.rings = 10; core.mesh = com
		var comat := mat(scol.lightened(0.35)); comat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		comat.albedo_color.a = 0.55; comat.emission_enabled = true; comat.emission = scol
		comat.emission_energy_multiplier = 0.35
		core.material_override = comat; core.position.y = -0.08; e.add_child(core)
		var rim := MeshInstance3D.new(); var rim_m := TorusMesh.new()
		rim_m.inner_radius = 0.62; rim_m.outer_radius = 0.8; rim.mesh = rim_m
		rim.material_override = mat(scol.darkened(0.18)); rim.position.y = -0.52
		rim.scale = Vector3(1, 0.45, 1); e.add_child(rim)
		for ex in [-0.34, 0.26]:
			var ehl := MeshInstance3D.new(); var ehm := SphereMesh.new()
			ehm.radius = 0.035; ehm.height = 0.07; ehl.mesh = ehm
			ehl.material_override = mat(Color(1, 1, 1)); ehl.position = Vector3(ex, 0.21, 0.81); e.add_child(ehl)
		for lx in [-1, 1]:
			var sleaf := MeshInstance3D.new(); sleaf.mesh = _sphere(0.15)
			sleaf.material_override = mat(Color(0.25, 0.72, 0.3))
			sleaf.position = Vector3(lx * 0.16, 1.02, 0); sleaf.scale = Vector3(1.25, 0.35, 0.7)
			sleaf.rotation.z = lx * 0.55; e.add_child(sleaf)
		var hl := MeshInstance3D.new(); var hm := SphereMesh.new()
		hm.radius = 0.22; hm.height = 0.44; hl.mesh = hm
		hl.material_override = mat(Color(1,1,1,0.75)); hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hl.position = Vector3(-0.3, 0.42, 0.55); e.add_child(hl)
		var mouth := MeshInstance3D.new(); var mm2 := SphereMesh.new()
		mm2.radius = 0.13; mm2.height = 0.16; mouth.mesh = mm2
		mouth.material_override = mat(Color(0.1,0.35,0.18)); mouth.position = Vector3(0,-0.18,0.74); e.add_child(mouth)
		var col := CollisionShape3D.new(); var cs := SphereShape3D.new(); cs.radius = 0.8
		col.shape = cs; e.add_child(col)
		_outline_tree(e, 0.02)  # Ver62: スライム本体・芽・小物に輪郭線（核・ハイライトは透明のため対象外）
		enemies.append({"node": e, "hp": 90.0 if golden else kind_hp, "home": e.position, "t": rng.randf()*10.0, "status": "",
			"label": hp_lab, "alert": alert_lab, "dungeon": false, "base_y": 0.75, "golden": golden, "kind": kind, "eyes": eye_nodes, "sprout": sprout})
		# Ver33: 出現はぽよんと膨らんで（瞬間出現のカクつき解消）
		var target_scale: Vector3 = e.scale
		e.scale = target_scale * 0.15
		var spawn_tw := create_tween()
		spawn_tw.tween_property(e, "scale", target_scale, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func attack() -> void:
	if attack_cd > 0: return
	attack_cd = 0.45
	swing_t = 0.28
	# Ver33: 3段攻撃チェーン（1秒以内に繋ぐと進み、3段目は威力1.6倍・大きな弧）
	swing_step = (swing_step + 1) % 3 if swing_chain_t > 0.0 else 0
	_mp_send_event("attack")  # Ver42: マルチ相手にも攻撃を見せる
	swing_chain_t = 1.0
	var swing_mult := 1.6 if swing_step == 2 else 1.0
	# Ver29: 近くの敵へ自動で向き直り、踏み込みで間合いを詰める
	var nearest: Node3D = null; var nearest_d := 5.0
	for ae in enemies:
		if bool(ae.get("dungeon", false)) != in_dungeon: continue
		var ad: float = ae["node"].position.distance_to(player.position)
		if ad < nearest_d: nearest_d = ad; nearest = ae["node"]
	if nearest:
		var to_n := nearest.position - player.position; to_n.y = 0
		if to_n.length() > 0.1:
			face_yaw = atan2(to_n.x, to_n.z); face_t = 0.28  # Ver31: 瞬間回転でなく滑らかに向き直る
			lunge_vel = to_n.normalized() * clamp(nearest_d - 1.4, 0.0, 3.4)
	_play_se(520.0 + swing_step * 130.0, 0.14, 0.10)
	# 斬撃エフェクト（星質色の弧・二段重ねで軌跡らしく）
	var ecol2: Color = ELEM_COLORS.get(party[party_idx]["element"], Color(1,1,1))
	for fi in 2:
		var fx := box(self, player.position + Vector3(sin(player.rotation.y),0.8,cos(player.rotation.y))*(1.6 - fi*0.45),
			Vector3(2.6 - fi*0.5,0.12,1.2), Color(ecol2.r, ecol2.g, ecol2.b, 0.85 - fi*0.35))
		fx.rotation.y = player.rotation.y + (0.5 - fi*0.45) * (1.0 if swing_step != 1 else -1.0)
		if swing_step == 2: fx.scale = Vector3(1.45, 1.5, 1.3)
		fx.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fx.material_override.emission_enabled = true; fx.material_override.emission = ecol2
		var ftw := create_tween(); ftw.set_parallel(true)
		# Ver41: 弧が振り抜く方向へ回転しながら消える（軌跡の動き）
		ftw.tween_property(fx, "rotation:y", fx.rotation.y + (1.15 - fi * 0.3) * (1.0 if swing_step != 1 else -1.0), 0.2 + fi * 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ftw.tween_property(fx.material_override, "albedo_color:a", 0.0, 0.2 + fi * 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ftw.tween_property(fx, "scale", Vector3(1.25, 0.6, 1.1), 0.2 + fi * 0.06)
		ftw.chain().tween_callback(fx.queue_free)
	for e in enemies.duplicate():
		var n: Node3D = e["node"]
		if bool(e.get("dungeon", false)) != in_dungeon: continue
		if n.position.distance_to(player.position) < 3.2:
			_damage_enemy(e, char_atk(party_idx) * swing_mult, party[party_idx]["element"])
	if boss_active and boss and boss.position.distance_to(player.position) < 6.5:
		var elem2: String = party[party_idx]["element"]
		var dmg2: float = char_atk(party_idx) * 2.0 * swing_mult * (1.0 + float(_relic_stats(party_idx)["elemdmg"]) / 100.0)
		if boss_status != "" and boss_status != elem2:
			dmg2 *= _relic_reaction_mult(); _relic_on_reaction(); reaction_count += 1; _check_story(); show_msg("星質反応！%s＋%sで大ダメージ！" % [boss_status, elem2]); boss_status = ""
		else: boss_status = elem2
		boss_hp -= dmg2; _dmg_number(boss.position, dmg2, Color(1,1,1)); _update_boss_label()
		if boss_hp <= 0: _boss_defeated()
	if enemies.size() < 6: _spawn_enemies(6)

func _dmg_number(pos: Vector3, dmg: float, c: Color, big := false) -> void:
	var lab := Label3D.new(); lab.text = str(int(dmg)) + ("!" if big else "")
	lab.font_size = 150 if big else 105; lab.pixel_size = 0.007
	lab.modulate = c; lab.outline_size = 16; lab.outline_modulate = Color(0.12,0.1,0.18)
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lab.position = pos + Vector3(randf_range(-0.5,0.5), 1.3, 0); add_child(lab)
	lab.scale = Vector3.ONE * 0.7
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(lab, "position:y", lab.position.y + 1.7, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lab, "scale", Vector3.ONE * (1.25 if big else 1.0), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(lab, "modulate:a", 0.0, 0.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(lab.queue_free)

func _damage_enemy(e: Dictionary, base_dmg: float, elem: String) -> void:
	var n: Node3D = e["node"]
	var dmg := base_dmg
	var st: String = e.get("status", "")
	var reacted := false
	var rst := _relic_stats(party_idx)  # Ver76: 遺物ステータス基盤
	dmg *= 1.0 + float(rst["elemdmg"]) / 100.0  # 星質ダメージ％
	if st != "" and st != elem:
		dmg *= _relic_reaction_mult(); reacted = true; shake_t = max(shake_t, 0.18)  # 星質効率（反応倍率2×(1+効率)・渦4セット+25％）
		_relic_on_reaction()
		var rring := MeshInstance3D.new(); var rrm2 := TorusMesh.new()
		rrm2.inner_radius = 0.85; rrm2.outer_radius = 1.0; rring.mesh = rrm2
		var rrmat2 := mat(Color(1.0, 0.85, 0.3)); rrmat2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rrmat2.emission_enabled = true; rrmat2.emission = Color(1.0, 0.8, 0.3)
		rring.material_override = rrmat2; rring.position = n.position + Vector3(0, 0.7, 0); add_child(rring)
		var rtw := create_tween(); rtw.set_parallel(true)
		rtw.tween_property(rring, "scale", Vector3(3.2, 3.2, 3.2), 0.35)
		rtw.tween_property(rrmat2, "albedo_color:a", 0.0, 0.35)
		rtw.chain().tween_callback(rring.queue_free)
		reaction_count += 1; _check_story()
		show_msg("星質反応！%s＋%sで大ダメージ！" % [st, elem])
		e["status"] = ""
	else:
		e["status"] = elem
	combo += 1; combo_t = 3.5; best_combo = max(best_combo, combo); combo_pop = 1.0
	var crit_rate := 0.05 + float(rst["crit"]) / 100.0 + _costume_effect_value(party_idx, "crit")  # Ver76: 基礎会心率5％＋遺物＋衣装
	if randf() < crit_rate:
		dmg *= 1.5 + float(rst["critdmg"]) / 100.0; shake_t = max(shake_t, 0.16)  # 基礎会心ダメージ50％＋遺物
		_dmg_number(n.position + Vector3(0, 1.6, 0), dmg, Color(1.0, 0.55, 0.3), true)
		show_msg("会心の一撃！")
	if reacted: hitstop_t = max(hitstop_t, 0.045)  # Ver40: 反応時は一瞬だけ時が止まる手応え
	# Ver36: コンボ節目報酬（10/25/50/100でジェム＋小さな回復、達成感を数値でも返す）
	if combo in [10, 25, 50, 100]:
		gems += combo * 2; hp = min(eff_max_hp(), hp + 6.0)
		show_msg("%dコンボ達成！ジェム+%d HP+6" % [combo, combo * 2])
		_play_se(1046.0 + combo * 4.0, 0.3, 0.14); _burst(n.position + Vector3(0, 1.2, 0), Color(1.0, 0.85, 0.35), 30)
	shake_t = max(shake_t, 0.07)  # Ver29: 当てた手応えの小さな揺れ
	dmg *= 1.0 + min(combo, 20) * 0.03
	e["hp"] -= dmg
	# Ver76: 星質付着効率（基礎100％＋遺物。超過分は2回目付着の確率とダメージ倍率の両方にかかり、200％超は確率100％打ち止めで倍率に上乗せ）
	if not reacted and float(rst["attach"]) > 0.0 and randf() < minf(float(rst["attach"]), 100.0) / 100.0:
		var extra := dmg * float(rst["attach"]) / 100.0
		e["hp"] -= extra
		_dmg_number(n.position + Vector3(0, 0.9, 0), extra, ELEM_COLORS.get(elem, Color(1,1,1)))
		show_msg("星質が2回付着した！追加ダメージ")
	_dmg_number(n.position, dmg, Color(1,0.85,0.3) if reacted else Color(1,1,1), reacted)
	if e.has("label") and is_instance_valid(e["label"]):
		# Ver37: 付着中の星質を表示し、別の星質で反応できることが分かるように
		var st_now: String = e.get("status", "")
		var fb_idx := int(e.get("field_boss", -1)) # Ver46: フィールドボスは名前を残す
		var name_pre: String = (str(FIELD_BOSS_NAMES[fb_idx]) + " ") if fb_idx >= 0 else ""
		e["label"].text = name_pre + (("HP %d　%s付着中" % [int(max(e["hp"], 0)), st_now]) if st_now != "" else "HP %d" % int(max(e["hp"], 0)))
		e["label"].modulate = ELEM_COLORS.get(st_now, Color(1,1,1)) if st_now != "" else Color(1,1,1)
	var pt := CPUParticles3D.new(); pt.amount = 16; pt.one_shot = true; pt.explosiveness = 0.9
	pt.lifetime = 0.45; pt.direction = Vector3(0,1,0); pt.spread = 55.0
	pt.initial_velocity_min = 3.0; pt.initial_velocity_max = 6.0; pt.gravity = Vector3(0,-9,0)
	pt.scale_amount_min = 0.05; pt.scale_amount_max = 0.12
	pt.color = ELEM_COLORS.get(elem, Color(1,0.9,0.4)); pt.position = n.position + Vector3(0,0.6,0)
	add_child(pt); pt.emitting = true
	get_tree().create_timer(0.8).timeout.connect(pt.queue_free)
	# Ver37: 被弾ポップ（横に膨らんで戻る。縦は跳ね・予備動作が毎フレーム決めるので触らない）
	var base_sx: float = float(e.get("base_sx", n.scale.x)); e["base_sx"] = base_sx
	n.scale.x = base_sx * 1.28; n.scale.z = base_sx * 1.28
	var kb := n.position - player.position; kb.y = 0
	if kb.length() > 0.1: e["kb_vel"] = kb.normalized() * (1.2 if int(e.get("field_boss", -1)) >= 0 else 7.0) # Ver46: ボスは吹き飛ばない
	if e["hp"] <= 0:
		hitstop_t = max(hitstop_t, 0.03)  # Ver40: 討伐の瞬間も僅かに止まる
		_drop_gem(n.position); _burst(n.position + Vector3(0, 0.8, 0), ELEM_COLORS.get(elem, Color(1,0.9,0.4)), 22)  # Ver36: 討伐時の星質色バースト
		if int(e.get("kind", -1)) == 2 and randf() < 0.6: _drop_gem(n.position + Vector3(0.9, 0, 0.4))
		n.queue_free(); enemies.erase(e)
		total_kills += 1
		if quest_state == 1:  # Ver91: 村人クエストの討伐カウント（探索で進行停止を確認し修正）
			quest_kills += 1
			if quest_kills >= 5:
				quest_state = 2; show_msg("村人クエスト達成！村人に報告しよう")
		if bool(e.get("golden", false)):
			gems += 80; mats["shard"] += 1
			_burst(n.position + Vector3(0, 1, 0), Color(1.0, 0.85, 0.3), 60); shake_t = 0.35
			show_msg("黄金スライム討伐！ジェム+80 虹の欠片+1")
		var milestones := [10, 25, 50, 100, 200, 400, 800, 1600]
		while milestone_idx < milestones.size() and total_kills >= milestones[milestone_idx]:
			var reward: int = milestones[milestone_idx] * 3
			gems += reward
			show_msg("討伐%d体達成！ジェム+%d" % [milestones[milestone_idx], reward])
			milestone_idx += 1
		_sub_progress("slime")
		_event_progress()
		if bool(e.get("dungeon", false)):
			dungeon_kills += 1; dungeon_run_kills += 1
			if story_state == 12: story_dungeon_kills += 1
			_check_story()
		if bool(e.get("guardian", false)):
			guardian_kills += 1; _check_story()
		if bool(e.get("shadow", false)):  # Ver49: v1.3影スライム
			shadow_kills += 1; _check_story()
		if bool(e.get("frag", false)):  # Ver82: v1.5 金属片のスライム
			frag_kills += 1; _check_story()
		var fb_kill := int(e.get("field_boss", -1)) # Ver46: キャラ別覚醒素材ドロップ＋10分後復活
		if fb_kill >= 0:
			char_mats[fb_kill] += 1
			field_boss_respawn[str(fb_kill)] = int(Time.get_unix_time_from_system()) + 600
			gems += 150; mats["shard"] += 1
			_burst(n.position + Vector3(0, 1.6, 0), ELEM_COLORS.get(party[fb_kill]["element"], Color(1, 1, 1)), 70)
			shake_t = max(shake_t, 0.4); _play_se(784.0, 0.6, 0.22); _play_se(1175.0, 0.7, 0.2)
			var fb_relic := _relic_drop(1, [fb_kill % 4], [])  # Ver76: フィールドボスは遺物1個も落とす
			show_msg("%s討伐！%sの星核+1 ジェム+150 虹の欠片+1 星骸遺物「%s」（10分後に復活）" % [FIELD_BOSS_NAMES[fb_kill], party[fb_kill]["name"], fb_relic[0]])
		var drop := randf()
		if drop < 0.35: mats["book"] += 1; show_msg("星図の頁を入手！")
		elif drop < 0.6: mats["ore"] += 1; show_msg("星核鉱を入手！")
		elif drop < 0.7: mats["talent"] += 1; show_msg("星脈の書を入手！")
		elif drop < 0.75: mats["shard"] += 1; show_msg("虹の欠片（覚醒素材）を入手！")
		_gain_exp(10)  # Ver41: レベルアップ判定・演出は共通入口へ
		_update_hud(); _update_story_label(); save_game()
	if enemies.size() < 6: _spawn_enemies(6)

func skill() -> void:
	if skill_cd > 0:
		show_msg("スキルはあと%d秒" % int(ceil(skill_cd))); return
	skill_cd = 8.0 * (1.0 - _costume_effect_value(party_idx, "cd")) / (1.0 + float(_relic_stats(party_idx)["charge"]) / 100.0)  # Ver76: 星核充填効率で再使用が速くなる
	_mp_send_event("skill")  # Ver42
	fov_target = 84.0
	_play_se(740.0, 0.35, 0.16); _play_se(1108.0, 0.3, 0.10)
	var elem: String = party[party_idx]["element"]
	var ecol: Color = ELEM_COLORS.get(elem, Color(1,1,1))
	var dmg: float = char_atk(party_idx) * (2.2 + 0.25 * (growth[party_idx]["talent"][1] - 1)) * (1.0 + _costume_effect_value(party_idx, "skill")) * (1.0 + float(_relic_stats(party_idx)["skill"]) / 100.0)  # Ver76: スキル威力％
	show_msg("%sの%s星質スキル！" % [party[party_idx]["name"], elem])
	var ring := MeshInstance3D.new(); var rm := TorusMesh.new()
	rm.inner_radius = 0.92; rm.outer_radius = 1.0; ring.mesh = rm
	var rmat := mat(ecol); rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = rmat
	ring.position = player.position + Vector3(0, 0.5, 0); add_child(ring)
	var tw := create_tween(); tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector3(7.5, 7.5, 7.5), 0.45)
	tw.tween_property(rmat, "albedo_color:a", 0.0, 0.45)
	tw.chain().tween_callback(ring.queue_free)
	var ring2 := MeshInstance3D.new(); var rm2 := TorusMesh.new()
	rm2.inner_radius = 0.94; rm2.outer_radius = 1.0; ring2.mesh = rm2
	var rmat2 := mat(Color(1, 1, 1)); rmat2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring2.material_override = rmat2; ring2.position = player.position + Vector3(0, 0.9, 0); add_child(ring2)
	var tw2 := create_tween(); tw2.set_parallel(true)
	tw2.tween_property(ring2, "scale", Vector3(5.5, 5.5, 5.5), 0.6).set_delay(0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw2.tween_property(rmat2, "albedo_color:a", 0.0, 0.6).set_delay(0.12)
	tw2.chain().tween_callback(ring2.queue_free)
	var pt := CPUParticles3D.new(); pt.amount = 60; pt.one_shot = true; pt.explosiveness = 0.9
	pt.lifetime = 0.7; pt.direction = Vector3(0,1,0); pt.spread = 70.0
	pt.initial_velocity_min = 5.0; pt.initial_velocity_max = 10.0; pt.gravity = Vector3(0,-6,0)
	pt.scale_amount_min = 0.07; pt.scale_amount_max = 0.16; pt.color = ecol
	pt.position = player.position + Vector3(0,0.8,0); add_child(pt); pt.emitting = true
	get_tree().create_timer(1.2).timeout.connect(pt.queue_free)
	for e in enemies.duplicate():
		if bool(e.get("dungeon", false)) != in_dungeon: continue
		if e["node"].position.distance_to(player.position) < 7.5:
			_damage_enemy(e, dmg, elem)
	if boss_active and boss and boss.position.distance_to(player.position) < 10.0:
		boss_hp -= dmg * 1.5; _dmg_number(boss.position, dmg * 1.5, ecol, true); _update_boss_label()
		if boss_hp <= 0: _boss_defeated()
	_update_hud()

func _boss_defeated() -> void:
	boss_active = false; boss.queue_free(); boss = null; _update_boss_label()
	if weekly_cleared_week != week_key():
		weekly_cleared_week = week_key(); gems += 500; _gain_exp(200)
		var wk_relics := _relic_drop(2, [], [])  # Ver76: 週討伐ボスは遺物2個
		show_msg("週討伐クリア！ジェム+500 経験値+200 星骸遺物「%s」「%s」" % [wk_relics[0], wk_relics[1]])
	else:
		gems += 50; show_msg("討伐成功！（今週の報酬は受取済み）ジェム+50")
	_update_hud(); save_game()

func _drop_gem(pos: Vector3) -> void:
	var g := MeshInstance3D.new(); var pm := PrismMesh.new(); pm.size = Vector3(0.5,0.8,0.5)
	g.mesh = pm; g.material_override = mat(Color(0.3,0.9,1.0))
	g.position = Vector3(pos.x, (dungeon_origin.y + 0.8 if pos.y < -10.0 else _terrain_h(pos.x, pos.z) + 0.8), pos.z); g.scale = Vector3.ONE * 0.2; add_child(g); pickups.append(g)
	var gtw := create_tween(); gtw.tween_property(g, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# Ver48: 実績（既存の記録から判定。受取はクエスト画面でまとめて、二重受取なし）
func _ach_value(kind: String) -> int:
	match kind:
		"kills": return total_kills
		"combo": return best_combo
		"chest": return collected_chests.size()
		"star": return collected_stars.size()
		"level": return level
		"rank": return pioneer_rank
		"play": return int(play_seconds)
		"fish": return fish_count
		"fish_species": return _fish_species_count()
		"lookout": return 1 if lookout_found else 0
	return 0

func _ach_claimable() -> Array:
	var out: Array = []
	for d in ACH_DEFS:
		if not ach_claimed.has(d["id"]) and _ach_value(d["kind"]) >= int(d["need"]): out.append(d)
	return out

func _ach_summary_text() -> String:
	var claimable := _ach_claimable()
	var lines: Array = ["実績　受取済み %d/%d　受取可能 %d件" % [ach_claimed.size(), ACH_DEFS.size(), claimable.size()]]
	var shown := 0
	for d in ACH_DEFS:
		if ach_claimed.has(d["id"]) or shown >= 2: continue
		var cur := _ach_value(d["kind"]); var need := int(d["need"])
		if d["kind"] == "play":
			lines.append("・%s（%d/%d分）ジェム%d" % [d["name"], cur / 60, need / 60, int(d["gems"])])
		else:
			lines.append("・%s（%d/%d）ジェム%d%s" % [d["name"], mini(cur, need), need, int(d["gems"]), "　達成！" if cur >= need else ""])
		shown += 1
	if shown == 0: lines.append("・実績は全部受け取り済み")
	return "\n".join(lines)

func _claim_achievements() -> void:
	var claimable := _ach_claimable()
	if claimable.is_empty(): return
	var total := 0
	for d in claimable:
		ach_claimed.append(d["id"]); total += int(d["gems"])
	gems += total
	_play_se(1568.0, 0.35, 0.14)
	show_msg("実績報酬を受け取った！ジェム+%d" % total)
	save_game(); _update_hud(); _refresh_quest_event()

# Ver39: 探索度報酬（25/50/75/100%でジェム・素材・星核薬。既存セーブでも到達分は遡及付与）
func _explore_pct() -> int:
	return int(round(100.0 * float(collected_stars.size() + collected_chests.size() + collected_apples.size()) / 43.0))

func _check_explore_rewards() -> void:
	var goals := [25, 50, 75, 100]
	var gem_rewards := [150, 300, 500, 1000]
	var pct := _explore_pct()
	while explore_claimed < goals.size() and pct >= goals[explore_claimed]:
		gems += gem_rewards[explore_claimed]
		mats["book"] += 2; mats["ore"] += 2; mats["shard"] += 1; star_potions += 1
		show_msg("探索度%d%%達成！ジェム+%d 素材＋虹の欠片＋星核薬" % [goals[explore_claimed], gem_rewards[explore_claimed]])
		_play_se(1318.0, 0.35, 0.14)
		explore_claimed += 1
		_update_hud()

# Ver41: 経験値の入口を一本化（宝箱・クエスト・ストーリー報酬でもレベルアップ判定が走る）
func _gain_exp(amount: int) -> void:
	exp += amount
	var leveled := false
	while exp >= exp_next:
		level += 1; exp -= exp_next; exp_next = int(exp_next * 1.5); max_hp += 20; leveled = true
	if leveled:
		hp = eff_max_hp()
		show_msg("レベルアップ！Lv.%dになった（全回復）" % level)
		_play_se(784.0, 0.4, 0.16); _play_se(1174.0, 0.45, 0.12)
		_burst(player.position + Vector3(0, 1.0, 0), Color(1.0, 0.9, 0.4), 46)
		var pillar2 := MeshInstance3D.new(); var plm2 := CylinderMesh.new()
		plm2.top_radius = 0.9; plm2.bottom_radius = 1.4; plm2.height = 14; pillar2.mesh = plm2
		var plmat := mat(Color(1.0, 0.9, 0.45, 0.35)); plmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		plmat.emission_enabled = true; plmat.emission = Color(1.0, 0.85, 0.4)
		pillar2.material_override = plmat; pillar2.position = player.position + Vector3(0, 7, 0)
		pillar2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(pillar2)
		var ptw := create_tween(); ptw.set_parallel(true)
		ptw.tween_property(plmat, "albedo_color:a", 0.0, 1.1)
		ptw.tween_property(pillar2, "scale", Vector3(1.8, 1.0, 1.8), 1.1)
		ptw.chain().tween_callback(pillar2.queue_free)
	_update_hud()

func _update_hud() -> void:
	# Ver37: 毎フレーム呼ばれるので、文字列が変わった時だけ代入する
	var rk := _combo_rank(combo)  # Ver51: ランク表示（C/B/A/S）
	var ct: String = ("%d コンボ！ %s" % [combo, rk]) if combo >= 3 else ""
	if combo_label and ct != combo_text_cache:
		combo_text_cache = ct; combo_label.text = ct
		combo_label.add_theme_color_override("font_color", _combo_rank_color(rk))
	if rk != combo_rank_cache:
		if combo_rank_cache != "" and rk != "" and combo >= 10:
			show_msg("コンボランク %s に到達！" % rk); _play_se(1318.0, 0.35, 0.14)
		combo_rank_cache = rk
	var ht: String = "%s（%s星質） Lv.%d 開拓%d" % [party[party_idx]["name"], party[party_idx]["element"], level, pioneer_rank]
	if hud and ht != hud_text_cache: hud_text_cache = ht; hud.text = ht

func save_game() -> void:
	_check_shizuku_grant(true)  # Ver76: 章クリア直後のセーブで雫を配布
	var data := {"hp": hp, "max_hp": max_hp, "level": level, "exp": exp, "exp_next": exp_next,
		"gems": gems, "apples": apples, "meals": meals, "quest_state": quest_state,
		"story_state": story_state, "dungeon_kills": dungeon_kills, "reaction_count": reaction_count, "story_dungeon_kills": story_dungeon_kills, "shadow_kills": shadow_kills, "pioneer_rank": pioneer_rank, "guardian_kills": guardian_kills, "subquest": subquest, "total_kills": total_kills,
		"quest_kills": quest_kills, "star_count": star_count, "collected_stars": collected_stars, "collected_chests": collected_chests, "collected_apples": collected_apples, "best_combo": best_combo, "milestone_idx": milestone_idx, "warp_unlocked": warp_unlocked,
		"star_energy": star_energy, "star_potions": star_potions, "star_potion_granted": star_potion_granted, "star_energy_ts": star_energy_ts if star_energy_ts > 0 else int(Time.get_unix_time_from_system()),
		"explore_claimed": explore_claimed, "villager_gift_day": villager_gift_day, "play_seconds": play_seconds, "user_name": user_name, "bgm_vol_idx": bgm_vol_idx, "se_vol_idx": se_vol_idx, "cam_sens_idx": cam_sens_idx, "quality_idx": quality_idx, "opt_minimap": opt_minimap, "opt_help": opt_help, "opt_relic_confirm": opt_relic_confirm, "opt_pad_swap": opt_pad_swap, "opt_keybinds": opt_keybinds, "equip_show_weapon": equip_show_weapon, "equip_show_costume": equip_show_costume, "voice_vol_idx": voice_vol_idx, "event_week": event_week, "event_kills": event_kills, "event_claimed": event_claimed, "daily_day": daily_day, "daily_kills": daily_kills, "daily_done": daily_done,
		"mail_claimed": mail_claimed, "ach_claimed": ach_claimed, "fish_count": fish_count, "fish_species": fish_species, "cat_pet_day": cat_pet_day, "stall_taste_day": stall_taste_day, "lookout_found": lookout_found, "scar_sites": scar_sites, "fest_sites": fest_sites, "frag_kills": frag_kills, "char_mats": char_mats, "field_boss_respawn": field_boss_respawn, "touch_layout": _touch_layout_dict(), "user_icon_b64": user_icon_b64, "ur10_weapon_used": ur10_weapon_used, "ur10_costume_used": ur10_costume_used, "_server_rev": server_rev, "_server_account": acct_name, "party_idx": party_idx, "growth": growth, "mats": mats, "owned_weapons": owned_weapons, "owned_costumes": owned_costumes, "equip_weapon": equip_weapon, "equip_costume": equip_costume, "relics": relics, "relic_next_id": relic_next_id, "relic_dust": relic_dust, "relic_shizuku": relic_shizuku, "shizuku_granted": shizuku_granted, "weekly_cleared_week": weekly_cleared_week, "active_party": active_party, "pos": [player.position.x, player.position.y, player.position.z]}
	# Ver91: 一時ファイルへ書いてから置き換え、直前セーブをバックアップに残す（破損・途中終了で全消失しない）
	var f := FileAccess.open("user://save_tmp.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data)); f.close()
		if FileAccess.file_exists("user://save.json"):
			DirAccess.copy_absolute("user://save.json", "user://save_backup.json")
		DirAccess.rename_absolute("user://save_tmp.json", "user://save.json")
	if acct_token != "": sync_dirty = true; sync_t = 2.0  # Ver44: 少し待ってまとめてサーバーへ

func load_game() -> void:
	if not FileAccess.file_exists("user://save.json"):
		_ensure_starter_relics()  # Ver76: 新規開始時は全員に初期遺物5部位
		return
	var f := FileAccess.open("user://save.json", FileAccess.READ)
	if not f: return
	var data: Variant = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		# Ver91: 破損セーブは隔離して残し、バックアップがあればそちらを読む（黙って上書きしない）
		DirAccess.copy_absolute("user://save.json", "user://save_corrupt.json")
		var bf := FileAccess.open("user://save_backup.json", FileAccess.READ)
		if bf: data = JSON.parse_string(bf.get_as_text())
		if typeof(data) != TYPE_DICTIONARY:
			_ensure_starter_relics(); return
	hp = data.get("hp", hp); max_hp = data.get("max_hp", max_hp); level = data.get("level", level)
	exp = data.get("exp", exp); exp_next = data.get("exp_next", exp_next); gems = data.get("gems", gems)
	apples = data.get("apples", apples); meals = data.get("meals", meals)
	quest_state = data.get("quest_state", quest_state); quest_kills = data.get("quest_kills", quest_kills)
	star_count = data.get("star_count", star_count); warp_unlocked = data.get("warp_unlocked", warp_unlocked)
	party_idx = data.get("party_idx", party_idx)
	var gr: Array = data.get("growth", [])
	if gr.size() == party.size():
		for i in gr.size():
			growth[i] = {"lv": int(gr[i]["lv"]), "cap": int(gr[i]["cap"]), "wlv": int(gr[i]["wlv"]),
				"wcap": int(gr[i]["wcap"]), "talent": [int(gr[i]["talent"][0]), int(gr[i]["talent"][1]), int(gr[i]["talent"][2])],
				"arti": [int(gr[i]["arti"][0]), int(gr[i]["arti"][1]), int(gr[i]["arti"][2]), int(gr[i]["arti"][3]), int(gr[i]["arti"][4])]}
	var relic_migrated := _load_relics(data)  # Ver76: 遺物個体化（旧セーブは部位Lvから変換）
	owned_weapons = data.get("owned_weapons", {})
	owned_costumes = data.get("owned_costumes", {})
	var ew: Array = data.get("equip_weapon", [])
	var ec: Array = data.get("equip_costume", [])
	if ew.size() == 7: equip_weapon = ew
	if ec.size() == 7: equip_costume = ec
	# Ver46: 初期武器マイグレーション（既存セーブにも最弱の旅立ちの小剣を7本配り、空き枠だけ埋める）
	if int(owned_weapons.get("w_r0", 0)) < 7: owned_weapons["w_r0"] = 7
	for i in 7:
		if str(equip_weapon[i]) == "": equip_weapon[i] = "w_r0"
	var cm: Array = data.get("char_mats", [])
	if cm.size() == 7:
		for i in 7: char_mats[i] = int(cm[i])
	var fbr: Dictionary = data.get("field_boss_respawn", {})
	field_boss_respawn = fbr
	user_icon_b64 = str(data.get("user_icon_b64", ""))
	if user_icon_b64 != "":
		var icon_raw := Marshalls.base64_to_raw(user_icon_b64)
		var icon_img := Image.new()
		if icon_img.load_jpg_from_buffer(icon_raw) == OK:
			icon_img.save_png("user://user_icon.png"); user_icon_tex = ImageTexture.create_from_image(icon_img)
	var tl: Dictionary = data.get("touch_layout", {})
	if not tl.is_empty():
		for k in tl:
			if touch_buttons.has(k) and tl[k] is Array and tl[k].size() == 2:
				touch_buttons[k].position = Vector2(float(tl[k][0]), float(tl[k][1]))
			elif k == "_joy" and joy_base and tl[k] is Array and tl[k].size() == 2:  # Ver92
				joy_base.position = Vector2(float(tl[k][0]), float(tl[k][1])); joy_knob.position = joy_base.position + Vector2(55, 55)
		# Ver50: サーバー保存の配置でも左下ミニマップとの被りを解消する
		if touch_buttons.has("メニュー") and touch_buttons["メニュー"].position.x < 216 and touch_buttons["メニュー"].position.y > 440:
			touch_buttons["メニュー"].position = Vector2(1168, 16)
	var mt: Dictionary = data.get("mats", {})
	for k in mats: if mt.has(k): mats[k] = int(mt[k])
	weekly_cleared_week = data.get("weekly_cleared_week", weekly_cleared_week)
	story_state = int(data.get("story_state", 0))
	_check_shizuku_grant(false)  # Ver76: 章クリア済み分の雫を遡及配布（付与済み章数で二重防止）
	dungeon_kills = int(data.get("dungeon_kills", 0))
	pioneer_rank = int(data.get("pioneer_rank", 6 if story_state >= 26 else (5 if story_state >= 21 else (4 if story_state >= 18 else (3 if story_state >= 14 else (2 if story_state >= 10 else 1))))))
	shadow_kills = int(data.get("shadow_kills", 0))
	guardian_kills = int(data.get("guardian_kills", 0))
	reaction_count = int(data.get("reaction_count", 0))
	story_dungeon_kills = int(data.get("story_dungeon_kills", 0))
	total_kills = int(data.get("total_kills", 0))
	star_energy = clampi(int(data.get("star_energy", ENERGY_MAX)), 0, ENERGY_MAX)
	star_potions = int(data.get("star_potions", 0))
	star_potion_granted = bool(data.get("star_potion_granted", false))
	star_energy_ts = int(data.get("star_energy_ts", 0))
	if star_energy_ts <= 0: star_energy_ts = int(Time.get_unix_time_from_system())
	_apply_star_energy_recovery(int(Time.get_unix_time_from_system()))
	event_week = str(data.get("event_week", ""))
	event_kills = int(data.get("event_kills", 0))
	event_claimed = int(data.get("event_claimed", 0))
	daily_day = str(data.get("daily_day", ""))
	daily_kills = int(data.get("daily_kills", 0))
	daily_done = bool(data.get("daily_done", false))
	explore_claimed = clampi(int(data.get("explore_claimed", 0)), 0, 4)  # Ver39: 旧セーブは0から遡及判定
	villager_gift_day = str(data.get("villager_gift_day", ""))  # Ver40: 旧セーブは未受取
	play_seconds = float(data.get("play_seconds", 0.0))  # Ver41: 旧セーブは0から
	user_name = str(data.get("user_name", "冒険者"))  # Ver42: 旧セーブは既定名
	bgm_vol_idx = clampi(int(data.get("bgm_vol_idx", 1)), 0, 2)
	se_vol_idx = clampi(int(data.get("se_vol_idx", 1)), 0, 2)  # Ver43: 旧セーブは標準
	cam_sens_idx = clampi(int(data.get("cam_sens_idx", 1)), 0, 2)
	quality_idx = clampi(int(data.get("quality_idx", 1)), 0, 1)
	opt_minimap = bool(data.get("opt_minimap", true)); opt_help = bool(data.get("opt_help", true))
	opt_relic_confirm = bool(data.get("opt_relic_confirm", true))  # Ver85: 旧セーブは確認オン
	opt_pad_swap = int(data.get("opt_pad_swap", -1))  # Ver91: 旧セーブは自動判定
	var okb = data.get("opt_keybinds", {})  # Ver92: 旧セーブは全て初期値
	opt_keybinds = okb if okb is Dictionary else {}
	var esw: Array = data.get("equip_show_weapon", [])  # Ver88: 旧セーブは全員表示
	var esc: Array = data.get("equip_show_costume", [])
	for i in 7:
		equip_show_weapon[i] = bool(esw[i]) if i < esw.size() else true
		equip_show_costume[i] = bool(esc[i]) if i < esc.size() else true
	voice_vol_idx = clampi(int(data.get("voice_vol_idx", 1)), 0, 2)  # Ver45: 旧セーブは中
	mail_claimed = data.get("mail_claimed", [])  # Ver44: 旧セーブは未受取（配布メールが届く）
	ach_claimed = data.get("ach_claimed", [])  # Ver48: 旧セーブは未受取（達成済み分はクエスト画面で受け取れる）
	fish_count = int(data.get("fish_count", 0))  # Ver52: 旧セーブは0匹から
	var fsp: Dictionary = data.get("fish_species", {})  # Ver53: 旧セーブは図鑑0から
	for fk in fish_species: fish_species[fk] = maxi(0, int(fsp.get(fk, 0)))
	cat_pet_day = str(data.get("cat_pet_day", ""))  # Ver55: 旧セーブは未なで
	stall_taste_day = str(data.get("stall_taste_day", ""))  # Ver56: 旧セーブは未試食
	lookout_found = bool(data.get("lookout_found", false))  # Ver59: 旧セーブは未発見
	scar_sites = data.get("scar_sites", [])  # Ver63: 旧セーブは未調査
	fest_sites = data.get("fest_sites", [])  # Ver82: 旧セーブは祭り未手伝い
	frag_kills = int(data.get("frag_kills", 0))  # Ver82: 旧セーブは0体
	ur10_weapon_used = bool(data.get("ur10_weapon_used", false))
	ur10_costume_used = bool(data.get("ur10_costume_used", false))
	server_rev = int(data.get("_server_rev", -1))
	_apply_bgm_volume(); _apply_quality()
	best_combo = int(data.get("best_combo", 0))
	milestone_idx = int(data.get("milestone_idx", 0))
	var migrated := _load_collected_collectibles(data)
	if _sanitize_weapon_equips(): migrated = true # Ver26: 武器1人1本へ移行調整
	var sq: Dictionary = data.get("subquest", {})
	if sq.has("type") and sq.has("need"):
		subquest = {"type": str(sq["type"]), "need": int(sq["need"]),
			"have": int(sq.get("have", 0)), "reward": int(sq.get("reward", 100))}
	var ap: Array = data.get("active_party", [0,1,2])
	if ap.size() == 3: active_party = [int(ap[0]), int(ap[1]), int(ap[2])]
	var pos: Array = data.get("pos", [0,1.2,6])
	if pos.size() == 3: player.position = Vector3(pos[0], max(pos[1], 1.2), pos[2])
	switch_party(party_idx); _update_hud(); _update_quest()
	_check_explore_rewards()
	show_msg("セーブデータを読み込んだ")
	if migrated or relic_migrated: save_game()  # 旧セーブ移行の結果を即保存して固定する

func _sanitize_collected(raw: Variant, total: int) -> Array:
	var out: Array = []
	if typeof(raw) == TYPE_ARRAY:
		for v in raw:
			var id := int(v)
			if id >= 0 and id < total and not out.has(id): out.append(id)
	out.sort()
	return out

# 取得済みIDを読み込み生成済みノードへ反映する。旧セーブ（キーなし）を移行したらtrueを返す
func _load_collected_collectibles(data: Dictionary) -> bool:
	var migrated := false
	if data.has("collected_stars"):
		collected_stars = _sanitize_collected(data["collected_stars"], STAR_TOTAL)
	else:
		# 旧セーブ移行: 先頭star_count個を取得済みとみなす。残りと合わせて最大20個で頭打ちになり無限増殖が止まる。
		# star_count自体は変えないのでストーリーゲート（3個/8個）は壊れない。20超でも全20個取得済み扱いで壊れない。
		migrated = true
		collected_stars = []
		for i in mini(maxi(star_count, 0), STAR_TOTAL): collected_stars.append(i)
	if data.has("collected_chests"):
		collected_chests = _sanitize_collected(data["collected_chests"], CHEST_TOTAL)
	else:
		# 旧セーブには宝箱/りんごの記録がない。未取得のものを奪わないよう全て未取得として一度だけ復活させ、
		# 以後は取得時にIDが保存されるので無限復活は止まる。
		migrated = true
		collected_chests = []
	if data.has("collected_apples"):
		collected_apples = _sanitize_collected(data["collected_apples"], APPLE_TOTAL)
	else:
		migrated = true
		collected_apples = []
	_apply_collected_collectibles()
	return migrated

func _apply_collected_collectibles() -> void:
	for st in stars.duplicate():
		if collected_stars.has(int(st.get_meta("cid", -1))):
			st.queue_free(); stars.erase(st)
	for ap in apple_nodes.duplicate():
		if collected_apples.has(int(ap.get_meta("cid", -1))):
			ap.queue_free(); apple_nodes.erase(ap)
	for c in chests:
		if collected_chests.has(int(c.get("id", -1))):
			c["opened"] = true; c["node"].rotation.x = -0.5

func _mark_collected(list: Array, id: int) -> void:
	if id >= 0 and not list.has(id): list.append(id); list.sort()

func _remaining_collectibles(kind: String) -> int:
	match kind:
		"star": return stars.size()
		"apple": return apple_nodes.size()
		"chest":
			var n := 0
			for c in chests: if not c["opened"]: n += 1
			return n
	return 999999  # slime等、無限に湧く種別

func _subquest_feasible() -> bool:
	if subquest.is_empty(): return false
	var remain_need := int(subquest.get("need", 0)) - int(subquest.get("have", 0))
	if remain_need <= 0: return true
	return _remaining_collectibles(str(subquest.get("type", ""))) >= remain_need

# 星核エネルギーの時間回復（6分で1・最大300＝30時間で満タン）。加算した分だけtsを進めるので
# ロード直後に_physics_processで再加算される二重加算にならず、端数（6分未満）は次回に持ち越す。
# 満タン超過分もtsを進めて捨てる（溜め込み防止）。load_gameと_physics_processの両方から呼ぶ。
func _apply_star_energy_recovery(now_ts: int) -> int:
	if star_energy_ts <= 0 or now_ts <= star_energy_ts: return 0
	var gained: int = (now_ts - star_energy_ts) / 360
	if gained <= 0: return 0
	star_energy = clampi(star_energy + gained, 0, ENERGY_MAX)
	star_energy_ts += gained * 360
	return gained

func _part(parent: Node, mesh: Mesh, c: Color, pos: Vector3, rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat(c)
	mi.position = pos; mi.rotation = rot; mi.scale = scl; parent.add_child(mi); return mi

# Ver70: 旧球体目残存バグ修正（2026-12-21 10:53指定・最優先）。
# 旧目・旧口・旧頬・ハイライト・歯・眼鏡は生成時点でメタタグを付け、
# 目・口パッチ適用時に色照合なしで確実に非表示にする（mat()の色補正を
# 変えても二度と壊れない。色照合は肌色統一のためだけに残す）
func _tag_old_face(mi: MeshInstance3D) -> MeshInstance3D:
	mi.set_meta("old_face70", true)
	return mi

func _sphere(r: float) -> SphereMesh:
	var m := SphereMesh.new(); m.radius = r; m.height = r * 2; return m

func _cone(r: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new(); m.top_radius = 0.01; m.bottom_radius = r; m.height = h; return m

# Ver65: キャラ7人の身長・等身プロファイル（横, 縦, 奥行き）。
# ちびみすとは小さく頭でっかちの可愛さを保ち、大人組は長身・細身で大人に見える等身へ。
# 足元（ローカルy=-1.0）を固定して伸縮するので接地・当たり判定は全員共通のまま壊れない。
const CHAR_BODY := [Vector3(0.84, 0.80, 0.84), Vector3(0.95, 1.10, 0.95), Vector3(0.90, 0.94, 0.90), Vector3(0.96, 1.13, 0.96), Vector3(0.97, 1.08, 0.97), Vector3(0.90, 1.04, 0.90), Vector3(0.86, 0.82, 0.86)]
func _char_body(idx: int) -> Vector3:
	return CHAR_BODY[clampi(idx, 0, CHAR_BODY.size() - 1)]
func _apply_body_profile(root: Node3D, idx: int) -> void:
	var b := _char_body(idx)
	root.scale = b
	if not root.has_meta("body_base_y"): root.set_meta("body_base_y", root.position.y)
	root.position.y = float(root.get_meta("body_base_y")) + b.y - 1.0  # 足元y=-1.0を固定（小さい子は沈まず、大きい人は浮かない）
	for k in limb_parts:
		if str(k).begins_with("arm"):
			limb_parts[k].set_meta("base_y", limb_parts[k].position.y)

# Ver67: 目・口の部分投影パッチv4を本体反映（2026-12-21 10:02指定）。
# 顔ポリゴンは肌色統一、パッチは顔曲面に密着、かげじいの眼鏡横棒は外す。
# 画像は内蔵 face_patches/ と、パッチ資産 face_patches.json（base64束）の両経路。
# どちらも無い旧端末では従来のポリゴン目・口のまま遊べる（壊れない）
const FACE_KEYS := ["chibi", "young", "aki", "kage", "zefon", "eruru", "kirika"]
const FACE_EYE_POS := [Vector3(0, 0.562, 0), Vector3(0, 0.894, 0), Vector3(0, 0.60, 0), Vector3(0, 0.873, 0), Vector3(0, 0.873, 0), Vector3(0, 0.873, 0), Vector3(0, 0.05, 0)]
const FACE_EYE_W := [0.64, 0.44, 0.58, 0.50, 0.46, 0.46, 0.44]  # Ver70: かげじいの目パッチを大きく
const FACE_MOUTH_POS := [Vector3(0, 0.355, 0), Vector3(0, 0.748, 0), Vector3(0, 0.42, 0), Vector3(0, 0.73, 0), Vector3(0, 0.73, 0), Vector3(0, 0.73, 0), Vector3(0, -0.20, 0)]
const FACE_MOUTH_W := [0.26, 0.21, 0.24, 0.22, 0.17, 0.14, 0.27]  # Ver70: かげじいの口パッチも大きく
const FACE_HEAD_C := [Vector3(0, 0.6, 0), Vector3(0, 0.92, 0), Vector3(0, 0.6, 0), Vector3(0, 0.9, 0), Vector3(0, 0.9, 0), Vector3(0, 0.9, 0), Vector3(0, -0.05, 0.55)]
const FACE_HEAD_R := [Vector3(0.451, 0.432, 0.447), Vector3(0.317, 0.304, 0.314), Vector3(0.44, 0.44, 0.44), Vector3(0.323, 0.323, 0.323), Vector3(0.323, 0.323, 0.323), Vector3(0.323, 0.323, 0.323), Vector3(0.34, 0.34, 0.34)]
const FACE_SKIN := [Color(0.992, 0.839, 0.780), Color(0.976, 0.843, 0.737), Color(0.953, 0.843, 0.816), Color(0.933, 0.796, 0.729), Color(0.949, 0.800, 0.765), Color(0.965, 0.863, 0.804), Color(0.980, 0.973, 0.965)]
var face_patch_cache := {}
var face_patch_bundle := {}
func _face_texture(idx: int, kind: String) -> Texture2D:
	var key: String = FACE_KEYS[idx] + "_" + kind
	if face_patch_cache.has(key): return face_patch_cache[key]
	var tex: Texture2D = null
	if face_patch_bundle.is_empty() and FileAccess.file_exists("user://patch_face_patches.json"):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string("user://patch_face_patches.json"))
		if parsed is Dictionary: face_patch_bundle = parsed
	if face_patch_bundle.has(key):
		var img := Image.new()
		if img.load_png_from_buffer(Marshalls.base64_to_raw(str(face_patch_bundle[key]))) == OK:
			tex = ImageTexture.create_from_image(img)
	if not tex and ResourceLoader.exists("res://face_patches/" + key + ".png"):
		tex = load("res://face_patches/" + key + ".png")
	face_patch_cache[key] = tex
	return tex
func _face_graded(c: Color) -> Color:
	return Color.from_hsv(c.h, clampf(c.s * 1.17, 0.0, 1.0), clampf(c.v * 0.94 + 0.02, 0.0, 1.0), c.a)  # Ver70: mat()の色補正と同期（肌色統一用。旧顔の非表示はメタタグ方式）
func _skinify_face(idx: int) -> void:
	var skin: Color = FACE_SKIN[idx]
	var face_cols := [Color(1.0,0.88,0.76), Color(1.0,0.9,0.8), Color(1.0,0.66,0.6), Color(1.0,0.68,0.62), Color(1.0,0.7,0.64), Color(0.14,0.42,0.96), Color(0.16,0.42,0.95), Color(0.16,0.45,0.95), Color(0.85,0.12,0.16), Color(0.45,0.7,1.0), Color(0.72,0.26,0.3), Color(0.75,0.3,0.35), Color(0.72,0.3,0.32), Color(0.2,0.35,0.8), Color(1.0,0.7,0.68), Color(0.98,0.95,0.92)]
	for ch in build_root.get_children():
		if ch.has_meta("old_face70"):
			ch.visible = false; continue  # Ver70: 旧目・旧口はメタタグで確実に消す（色照合に依存しない）
		if ch.has_meta("lid64") or ch.has_meta("eye64") or ch.has_meta("iris66"):
			ch.visible = false; continue  # パッチと二重になる旧まつげ・瞳は隠す
		if not (ch is MeshInstance3D): continue
		var mi := ch as MeshInstance3D
		if mi.material_override == null: continue
		if idx == 3 and mi.mesh is TorusMesh and mi.position.y > 0.7:
			mi.visible = false; continue  # かげじいの眼鏡レンズ輪を外す
		if idx == 3 and mi.mesh is BoxMesh and absf(mi.position.x) < 0.01 and absf(mi.position.y - 0.873) < 0.01 and mi.position.z > 0.25:
			mi.visible = false; continue  # 眼鏡の横棒（ブリッジ）を外す
		if mi.mesh is BoxMesh and absf(mi.position.x) < 0.2 and mi.position.y > 0.15 and mi.position.y < 0.85 and mi.position.z > 0.2:
			var bc: Color = mi.material_override.albedo_color
			if bc.r > 0.95 and bc.g > 0.95 and bc.b > 0.95:
				mi.visible = false; continue  # 口パッチを突き抜ける白い歯ボックス
		var c: Color = mi.material_override.albedo_color
		var pos: Vector3 = mi.position
		var is_face := false
		if idx == 6 and pos.y > -0.42 and pos.z > 0.3 and absf(pos.x) < 0.42 and c.r > 0.9 and c.g > 0.88:
			is_face = true
		if mi.mesh is SphereMesh and ((idx == 6 and pos.y > -0.42 and pos.z > 0.3 and absf(pos.x) < 0.42) or (pos.y > 0.15 and pos.y < 1.02 and absf(pos.x) < 0.5 and pos.z > -0.05)):
			for fc in face_cols:
				var g := _face_graded(fc)
				if absf(c.r - g.r) + absf(c.g - g.g) + absf(c.b - g.b) < 0.09:
					is_face = true; break
			if c.r > 0.97 and c.g > 0.97 and c.b > 0.97 and pos.z > 0.28 and absf(pos.x) < 0.4:
				is_face = true
		if absf(pos.x) > 0.45 and c.r > 0.95 and c.g > 0.8 and c.g < 0.95 and c.b > 0.65 and c.b < 0.9:
			is_face = true  # 手も肌色に揃える
		if not is_face: continue
		if mi.mesh is SphereMesh and (mi.mesh as SphereMesh).radius < 0.3 and absf(pos.x) < 0.5:
			if idx == 6 and pos.z > 0.7 and pos.y < 0.2 and (mi.mesh as SphereMesh).radius < 0.14:
				mi.visible = false; continue
			elif idx != 6 and pos.y > 0.15 and pos.z > 0.2:
				mi.visible = false; continue  # 旧目・口・頬・鼻の小球
		var m := StandardMaterial3D.new()
		m.albedo_color = skin
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mi.material_override = m
func _face_patch_mesh(tex: Texture2D, pos: Vector3, w: float, c: Vector3, r: Vector3) -> MeshInstance3D:
	# 細分化グリッドを楕円体表面+0.008に沿わせた曲面パッチ（浮きなし）。
	# 頂点は中心相対にして、まばたきで縦に潰せるようにする
	var h := w * float(tex.get_height()) / float(tex.get_width())
	var nx := 28; var ny := 14
	var verts := PackedVector3Array(); var uvs := PackedVector2Array(); var idxs := PackedInt32Array()
	for j in ny + 1:
		for i in nx + 1:
			var fx := float(i) / nx; var fy := float(j) / ny
			var x := pos.x + (fx - 0.5) * w
			var y := pos.y + (0.5 - fy) * h
			var q := 1.0 - pow((x - c.x) / r.x, 2.0) - pow((y - c.y) / r.y, 2.0)
			var z := c.z + r.z * sqrt(maxf(q, 0.0)) + 0.008
			verts.append(Vector3(x - pos.x, y - pos.y, z))
			uvs.append(Vector2(fx, fy))
	for j in ny:
		for i in nx:
			var a := j * (nx + 1) + i; var b := a + 1; var d := a + nx + 1; var e := d + 1
			idxs.append_array([a, d, b, b, d, e])
	var arrays := []; arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts; arrays[Mesh.ARRAY_TEX_UV] = uvs; arrays[Mesh.ARRAY_INDEX] = idxs
	var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new(); mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(pos.x, pos.y, 0)
	build_root.add_child(mi)
	return mi
func _apply_face_patches(idx: int) -> void:
	var eyes := _face_texture(idx, "eyes")
	var mouth := _face_texture(idx, "mouth")
	if not eyes or not mouth: return  # 資産未着の旧端末は従来の顔のまま
	_skinify_face(idx)
	var eye_mi := _face_patch_mesh(eyes, FACE_EYE_POS[idx], FACE_EYE_W[idx], FACE_HEAD_C[idx], FACE_HEAD_R[idx])
	eye_mi.set_meta("face67", "eyes")
	limb_parts["face_eyes"] = eye_mi
	var mouth_mi: MeshInstance3D
	if idx == 6:
		mouth_mi = _face_patch_mesh(mouth, FACE_MOUTH_POS[idx], FACE_MOUTH_W[idx], Vector3(0, -0.18, 0.88), Vector3(0.144, 0.112, 0.16))
	else:
		mouth_mi = _face_patch_mesh(mouth, FACE_MOUTH_POS[idx], FACE_MOUTH_W[idx], FACE_HEAD_C[idx], FACE_HEAD_R[idx])
	mouth_mi.set_meta("face67", "mouth")
	limb_parts["face_mouth"] = mouth_mi

func _build_visual(idx: int) -> void:
	limb_parts.clear()
	for ch in build_root.get_children(): ch.queue_free()
	var skin := Color(1.0, 0.88, 0.76)
	if idx >= 3:
		_build_visual_extra(idx, skin)
		return
	if idx == 2:
		# あきちゃん：ローズブラウン波髪・ハムスター耳・紺白フリル＋青リボン
		_part(build_root, _sphere(0.44), skin, Vector3(0, 0.6, 0))
		var hair_a := Color(0.62, 0.42, 0.36)
		_part(build_root, _sphere(0.5), hair_a, Vector3(0, 0.74, -0.1), Vector3.ZERO, Vector3(1, 0.9, 1))
		for sx in [-1, 1]:
			# サイドの波髪
			_part(build_root, _sphere(0.24), hair_a, Vector3(sx*0.46, 0.35, -0.05), Vector3.ZERO, Vector3(0.7, 1.5, 0.8))
			_part(build_root, _sphere(0.2), hair_a, Vector3(sx*0.48, -0.05, -0.05), Vector3.ZERO, Vector3(0.7, 1.2, 0.8))
			# ハムスター耳
			limb_parts["ear%d" % sx] = _part(build_root, _sphere(0.19), Color(0.66,0.46,0.38), Vector3(sx*0.32, 1.14, 0))  # Ver38: 耳も揺れる
			_part(build_root, _sphere(0.11), Color(1.0,0.62,0.72), Vector3(sx*0.32, 1.14, 0.12))
			# 青グラデ目＋ハイライト、頬
			_tag_old_face(_part(build_root, _sphere(0.09), Color(0.16,0.42,0.95), Vector3(sx*0.17, 0.6, 0.4), Vector3.ZERO, Vector3(0.85,1.25,0.5)))
			_tag_old_face(_part(build_root, _sphere(0.032), Color(1,1,1), Vector3(sx*0.17-0.03, 0.66, 0.45)))
			_tag_old_face(_part(build_root, _sphere(0.09), Color(1.0,0.68,0.62), Vector3(sx*0.3, 0.44, 0.36), Vector3.ZERO, Vector3(1,0.55,0.4)))
		_tag_old_face(_part(build_root, _sphere(0.055), Color(0.75,0.3,0.35), Vector3(0, 0.42, 0.43), Vector3.ZERO, Vector3(1.3,0.7,0.5)))
		# Ver69: あきちゃんの頬袋パーツは除去（2026-12-21 10:22指定。目・口パッチ後の顔で
		# 頬の出っ張りが目立つため）。抱えたひまわりの種だけ残す
		_part(build_root, _sphere(0.13), Color(0.45,0.3,0.18), Vector3(0, -0.02, 0.46), Vector3.ZERO, Vector3(0.75,1.25,0.55))
		_part(build_root, _sphere(0.07), Color(0.98,0.92,0.8), Vector3(0, -0.02, 0.53), Vector3.ZERO, Vector3(0.6,1.15,0.4))
		# 紺ワンピース＋白エプロン＋青リボン
		var dress := CylinderMesh.new(); dress.top_radius = 0.3; dress.bottom_radius = 0.64; dress.height = 1.0
		_part(build_root, dress, Color(0.14,0.2,0.45), Vector3(0, -0.18, 0))
		var apron := CylinderMesh.new(); apron.top_radius = 0.26; apron.bottom_radius = 0.5; apron.height = 0.8
		_part(build_root, apron, Color(0.98,0.98,1.0), Vector3(0, -0.2, 0.24), Vector3.ZERO, Vector3(0.8,1,0.55))
		for sx in [-1, 1]:
			_part(build_root, _cone(0.13, 0.3), Color(0.2,0.45,0.95), Vector3(sx*0.14, 0.22, 0.36), Vector3(0,0,sx*1.35))
			var aarm := CylinderMesh.new(); aarm.top_radius = 0.1; aarm.bottom_radius = 0.09; aarm.height = 0.48
			limb_parts["arm%d" % sx] = _part(build_root, aarm, Color(0.98,0.98,1.0), Vector3(sx*0.44, 0.02, 0), Vector3(0,0,sx*0.3))
			_part(build_root, _sphere(0.13), skin, Vector3(sx*0.52, -0.2, 0))
			limb_parts["leg%d" % sx] = _part(build_root, _sphere(0.15), Color(0.35,0.2,0.16), Vector3(sx*0.22, -0.82, 0.06), Vector3.ZERO, Vector3(1,0.6,1.4))
		_part(build_root, _sphere(0.08), Color(0.2,0.45,0.95), Vector3(0, 0.22, 0.38))
		for sx in [-1, 1]:  # Ver39: 背中の大きな青リボン（後ろ姿でもあきちゃんと分かる）
			_part(build_root, _cone(0.2, 0.55), Color(0.2,0.45,0.95), Vector3(sx*0.3, 0.28, -0.42), Vector3(0.35, 0, sx*1.25))
		_part(build_root, _cone(0.07, 0.42), hair_a, Vector3(0.08, 1.32, 0), Vector3(-0.3, 0, -0.55))
		var frill := TorusMesh.new(); frill.inner_radius = 0.52; frill.outer_radius = 0.68
		_part(build_root, frill, Color(0.98,0.98,1.0), Vector3(0, -0.66, 0), Vector3.ZERO, Vector3(1,0.55,1))
		for sx in [-1, 1]:
			var brow := box(build_root, Vector3(sx*0.17, 0.78, 0.42), Vector3(0.16,0.035,0.03), Color(0.45,0.3,0.26))
			brow.rotation.z = sx*-0.18
			_part(build_root, _cone(0.11, 0.26), Color(0.95,0.45,0.7), Vector3(sx*0.44, 1.02, 0.18), Vector3(0,0,sx*1.25))
			var sock := CylinderMesh.new(); sock.top_radius = 0.11; sock.bottom_radius = 0.1; sock.height = 0.3
			_part(build_root, sock, Color(0.98,0.98,1.0), Vector3(sx*0.22, -0.72, 0.02))
		return
	# みすと（ちび／青年）：灰茶アッシュ跳ね髪・大きな青目・赤ヘッドホン・赤マフラー・白シャツ
	var tall := idx == 1
	var hy := 0.92 if tall else 0.6
	var hr := 0.33 if tall else 0.47
	var hair_c := Color(0.7, 0.64, 0.58)
	_part(build_root, _sphere(hr), skin, Vector3(0, hy, 0), Vector3.ZERO, Vector3(0.96, 0.92, 0.95))
	# 髪本体＋前髪＋サイド＋跳ね毛束
	_part(build_root, _sphere(hr*1.1), hair_c, Vector3(0, hy+hr*0.36, -hr*0.2), Vector3.ZERO, Vector3(1.05, 0.88, 1))
	for fx in [-0.62, -0.3, 0.05, 0.4, 0.68]:
		_part(build_root, _cone(hr*0.3, hr*0.7), hair_c, Vector3(fx*hr, hy+hr*0.85, hr*0.68), Vector3(2.75, 0, fx*0.5))
	for sx in [-1, 1]:
		_part(build_root, _cone(hr*0.4, hr*1.5), hair_c, Vector3(sx*hr*0.98, hy+hr*0.15, -hr*0.1), Vector3(0, 0, sx*2.9))
		_part(build_root, _cone(hr*0.38, hr*1.3), hair_c, Vector3(sx*hr*0.95, hy+hr*0.95, -hr*0.25), Vector3(-0.5, 0, sx*-1.15))
	_part(build_root, _cone(hr*0.4, hr*1.35), hair_c, Vector3(-hr*0.25, hy+hr*1.25, -hr*0.2), Vector3(-0.45, 0, 0.55))
	_part(build_root, _cone(hr*0.38, hr*1.2), hair_c, Vector3(hr*0.45, hy+hr*1.2, -hr*0.3), Vector3(-0.6, 0, -0.7))
	for bx in [-0.55, 0.0, 0.55]:  # Ver38: 後ろ髪の跳ね（後ろ姿が丸いドームに見えないように）
		_part(build_root, _cone(hr*0.36, hr*1.25), hair_c, Vector3(bx*hr, hy+hr*0.55, -hr*0.85), Vector3(-1.15, 0, bx*0.7))
	# 大きな青目＋ハイライト＋頬＋開き口（歯は白い一枚）
	for sx in [-1, 1]:
		_tag_old_face(_part(build_root, _sphere(hr*0.21), Color(0.14,0.42,0.96), Vector3(sx*hr*0.42, hy-hr*0.08, hr*0.86), Vector3.ZERO, Vector3(0.85,1.2,0.5)))
		_tag_old_face(_part(build_root, _sphere(hr*0.075), Color(1,1,1), Vector3(sx*hr*0.42-hr*0.05, hy+hr*0.02, hr*0.97)))
		_tag_old_face(_part(build_root, _sphere(hr*0.2), Color(1.0,0.66,0.6), Vector3(sx*hr*0.74, hy-hr*0.42, hr*0.72), Vector3.ZERO, Vector3(1,0.5,0.4)))
	_tag_old_face(_part(build_root, _sphere(hr*0.17), Color(0.72,0.26,0.3), Vector3(0, hy-hr*0.52, hr*0.84), Vector3.ZERO, Vector3(1.25,0.8,0.5)))
	_tag_old_face(box(build_root, Vector3(0, hy-hr*0.42, hr*0.92), Vector3(hr*0.34, hr*0.09, 0.03), Color(1,1,1)))  # 旧歯ボックス
	# ヘッドホン：頭上のバンド＋大きな赤イヤーカップ＋白い丸
	var band := TorusMesh.new(); band.inner_radius = hr*1.02; band.outer_radius = hr*1.18
	_part(build_root, band, Color(0.16,0.16,0.2), Vector3(0, hy+hr*0.05, -hr*0.05), Vector3(PI/2, 0, 0))
	for sx in [-1, 1]:
		var cup := CylinderMesh.new(); cup.top_radius = hr*0.52; cup.bottom_radius = hr*0.52; cup.height = 0.17
		_part(build_root, cup, Color(0.87,0.1,0.14), Vector3(sx*hr*1.06, hy-hr*0.05, 0), Vector3(0,0,PI/2))
		var ring := CylinderMesh.new(); ring.top_radius = hr*0.34; ring.bottom_radius = hr*0.34; ring.height = 0.19
		_part(build_root, ring, Color(0.12,0.12,0.16), Vector3(sx*hr*1.06, hy-hr*0.05, 0), Vector3(0,0,PI/2))
		_part(build_root, _sphere(hr*0.17), Color(1,1,1), Vector3(sx*hr*1.17, hy-hr*0.05, 0), Vector3.ZERO, Vector3(0.4,1.25,0.8))
		# Ver29: ヘッドホン外側の白いHマーク
		for hz in [-0.09, 0.09]: box(build_root, Vector3(sx*(hr*1.06+0.1), hy-hr*0.05, hz), Vector3(0.04, hr*0.42, 0.055), Color(1,1,1))
		box(build_root, Vector3(sx*(hr*1.06+0.1), hy-hr*0.05, 0), Vector3(0.04, 0.055, 0.22), Color(1,1,1))
	# 赤マフラー：首巻き＋前面の三角＋両側の長い垂れ
	var scarf_c := Color(0.87,0.1,0.14)
	var wrap := TorusMesh.new(); wrap.inner_radius = hr*0.66; wrap.outer_radius = hr*1.08
	_part(build_root, wrap, scarf_c, Vector3(0, hy-hr*0.98, 0), Vector3.ZERO, Vector3(1,0.75,1))
	_part(build_root, _cone(0.27, 0.48), scarf_c, Vector3(0, hy-hr*1.45, 0.32), Vector3(2.9,0,0), Vector3(1.3,1,0.4))
	for sx in [-1, 1]:
		var tail := box(build_root, Vector3(sx*0.62, hy-hr*1.75, -0.12), Vector3(0.62,0.2,0.09), scarf_c)
		tail.rotation.z = sx*-0.38; limb_parts["scarf%d" % sx] = tail
	# 白シャツ長袖＋手
	var torso := CapsuleMesh.new(); torso.radius = 0.33 if tall else 0.4; torso.height = 0.9 if tall else 0.66
	_part(build_root, torso, Color(0.98,0.98,0.99), Vector3(0, hy-hr-0.38, 0))
	for sx in [-1, 1]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.13; arm.bottom_radius = 0.11; arm.height = 0.62 if tall else 0.5
		limb_parts["arm%d" % sx] = _part(build_root, arm, Color(0.98,0.98,0.99), Vector3(sx*0.46, hy-hr-0.42, 0), Vector3(0,0,sx*0.35))
		_part(build_root, _sphere(0.13), skin, Vector3(sx*0.57, hy-hr-0.72, 0))
		# グレーズボン＋赤スニーカー（白いつま先）
		var leg := CylinderMesh.new(); leg.top_radius = 0.16; leg.bottom_radius = 0.14; leg.height = 0.6 if tall else 0.38
		limb_parts["leg%d" % sx] = _part(build_root, leg, Color(0.44,0.46,0.51), Vector3(sx*0.19, -0.6 if tall else -0.66, 0))
		box(build_root, Vector3(sx*0.19, -0.92, 0.08), Vector3(0.25,0.15,0.44), Color(0.87,0.12,0.15))
		box(build_root, Vector3(sx*0.19, -0.94, 0.28), Vector3(0.25,0.11,0.1), Color(1,1,1))
	for sx in [-1, 1]:
		var brow2 := box(build_root, Vector3(sx*hr*0.42, hy+hr*0.28, hr*0.88), Vector3(hr*0.34,0.035,0.03), Color(0.45,0.38,0.32))
		brow2.rotation.z = sx*-0.15
		for fx in [-0.18, 0.0, 0.18]:
			box(build_root, Vector3(sx*0.86, hy-hr*1.92+fx*0.4, -0.12), Vector3(0.2,0.07,0.08), scarf_c)
	box(build_root, Vector3(0, -0.42 if tall else -0.5, 0), Vector3(0.62,0.14,0.56), Color(0.3,0.22,0.16))
	box(build_root, Vector3(0, -0.42 if tall else -0.5, 0.3), Vector3(0.18,0.12,0.05), Color(0.95,0.8,0.3))
	# Ver39: 星型ワッペン付きリュック（後ろ姿の目印）
	box(build_root, Vector3(0, hy-hr-0.45, -0.42), Vector3(0.52,0.62,0.24), Color(0.16,0.24,0.52))
	box(build_root, Vector3(0, hy-hr-0.22, -0.56), Vector3(0.56,0.2,0.06), Color(0.87,0.12,0.16))
	var patch := MeshInstance3D.new(); var pam := PrismMesh.new(); pam.size = Vector3(0.26,0.34,0.06)
	patch.mesh = pam; patch.material_override = mat(Color(1.0,0.82,0.3))
	patch.position = Vector3(0, hy-hr-0.52, -0.57); build_root.add_child(patch)

func _build_visual_extra(idx: int, skin: Color) -> void:
	if idx == 6:
		# きりか：白い小型犬（四つ足・リボン）
		_part(build_root, _sphere(0.42), Color(0.98,0.98,0.99), Vector3(0,-0.35,0), Vector3.ZERO, Vector3(0.85,0.75,1.35))
		_part(build_root, _sphere(0.34), Color(0.98,0.98,0.99), Vector3(0,-0.05,0.55))
		_part(build_root, _sphere(0.16), Color(0.98,0.95,0.92), Vector3(0,-0.18,0.88), Vector3.ZERO, Vector3(0.9,0.7,1))
		_tag_old_face(_part(build_root, _sphere(0.06), Color(0.15,0.12,0.14), Vector3(0,-0.12,1.02)))  # 旧鼻（口パッチ中心切り抜きと二重にしない）
		for sx in [-1, 1]:
			_part(build_root, _cone(0.14, 0.34), Color(0.95,0.93,0.94), Vector3(sx*0.24, 0.32, 0.5), Vector3(0,0,sx*-0.35))
			_tag_old_face(_part(build_root, _sphere(0.065), Color(0.2,0.35,0.8), Vector3(sx*0.15, 0.02, 0.85)))
			_part(build_root, _cone(0.1, 0.26), Color(0.95,0.45,0.6), Vector3(sx*0.16, 0.42, 0.55), Vector3(0,0,sx*1.3))
			for lz in [0.32, -0.42]:
				var leg := CylinderMesh.new(); leg.top_radius = 0.09; leg.bottom_radius = 0.08; leg.height = 0.42
				limb_parts["leg%d_%d" % [sx, 1 if lz > 0 else -1]] = _part(build_root, leg, Color(0.97,0.97,0.98), Vector3(sx*0.24, -0.78, lz))
		limb_parts["tail"] = _part(build_root, _cone(0.13, 0.55), Color(0.98,0.98,0.99), Vector3(0,-0.15,-0.68), Vector3(-0.9,0,0))
		_part(build_root, _sphere(0.15), Color(0.98,0.98,0.99), Vector3(0,0.08,-0.86))
		# Ver29: 前足の肉球
		for sx in [-1, 1]: _part(build_root, _sphere(0.09), Color(1.0,0.62,0.68), Vector3(sx*0.24, -0.96, 0.42), Vector3.ZERO, Vector3(1,0.45,1))
		_part(build_root, _sphere(0.2), Color(0.85,0.62,0.45), Vector3(0.12,-0.18,-0.42), Vector3.ZERO, Vector3(1,0.75,0.55))  # Ver39: 背中の茶色い斑点
		var collar := TorusMesh.new(); collar.inner_radius = 0.26; collar.outer_radius = 0.36
		_part(build_root, collar, Color(0.87,0.15,0.2), Vector3(0,-0.28,0.42), Vector3(0.5,0,0))
		_part(build_root, _sphere(0.1), Color(0.95,0.8,0.3), Vector3(0,-0.48,0.62))
		for sx in [-1, 1]:
			_tag_old_face(_part(build_root, _sphere(0.09), Color(1.0,0.7,0.68), Vector3(sx*0.27, -0.12, 0.78), Vector3.ZERO, Vector3(1,0.6,0.5)))
		return
	var hair_c: Color
	var coat_c: Color
	match idx:
		3: hair_c = Color(0.9,0.91,0.94); coat_c = Color(0.96,0.96,0.97)  # かげじい：銀髪・白衣
		4: hair_c = Color(0.88,0.14,0.12); coat_c = Color(0.13,0.12,0.16)  # ゼフォン：赤髪・黒ジャケット
		_: hair_c = Color(0.88,0.93,1.0); coat_c = Color(0.75,0.86,0.98)   # エルル：白髪・水色
	var hy := 0.9
	var hr := 0.34
	_part(build_root, _sphere(hr), skin, Vector3(0, hy, 0), Vector3.ZERO, Vector3(0.95,0.95,0.95))
	_part(build_root, _sphere(hr*1.1), hair_c, Vector3(0, hy+hr*0.38, -hr*0.2), Vector3.ZERO, Vector3(1.05,0.88,1))
	for fx in [-0.6, -0.25, 0.1, 0.45, 0.7]:
		_part(build_root, _cone(hr*0.3, hr*0.75), hair_c, Vector3(fx*hr, hy+hr*0.82, hr*0.66), Vector3(2.75,0,fx*0.5))
	for sx in [-1, 1]:
		_part(build_root, _cone(hr*0.38, hr*1.6 if idx == 5 else hr*1.25), hair_c, Vector3(sx*hr*0.98, hy, -hr*0.1), Vector3(0,0,sx*2.95))
		var eye_c := Color(0.85,0.12,0.16) if idx == 3 else (Color(0.16,0.45,0.95) if idx == 4 else Color(0.45,0.7,1.0))
		_tag_old_face(_part(build_root, _sphere(hr*0.19), eye_c, Vector3(sx*hr*0.42, hy-hr*0.08, hr*0.87), Vector3.ZERO, Vector3(0.85,1.15,0.5)))
		_tag_old_face(_part(build_root, _sphere(hr*0.065), Color(1,1,1), Vector3(sx*hr*0.42-hr*0.05, hy+hr*0.02, hr*0.98)))
	if idx == 3:
		# 赤い前髪のメッシュ＋金ペンダント＋眼鏡＋白衣の裾
		_part(build_root, _cone(0.11, 0.5), Color(0.9,0.15,0.2), Vector3(0.16, hy+0.22, 0.3), Vector3(2.8,0,-0.25))
		_part(build_root, _cone(0.09, 0.42), Color(0.9,0.15,0.2), Vector3(-0.2, hy+0.18, 0.28), Vector3(2.8,0,0.3))
		_part(build_root, _sphere(0.09), Color(0.95,0.75,0.2), Vector3(0, hy-hr*1.25, 0.34))
		box(build_root, Vector3(0, hy-hr-0.42, 0.3), Vector3(0.34,0.7,0.12), Color(0.12,0.12,0.16))
		for sx in [-1, 1]:
			var lens := TorusMesh.new(); lens.inner_radius = 0.11; lens.outer_radius = 0.14
			_tag_old_face(_part(build_root, lens, Color(0.2,0.2,0.26), Vector3(sx*hr*0.42, hy-hr*0.08, hr*0.95)))  # 眼鏡レンズ輪
			var tail2 := box(build_root, Vector3(sx*0.24, -0.55, -0.38), Vector3(0.4,0.85,0.1), coat_c)
			tail2.rotation.x = 0.22
		_tag_old_face(box(build_root, Vector3(0, hy-hr*0.08, hr*0.95), Vector3(0.16,0.04,0.04), Color(0.2,0.2,0.26)))  # 眼鏡の横棒
	if idx == 4:
		# Zシャツの金エンブレム＋ベルト＋ホルスター
		box(build_root, Vector3(0, hy-hr-0.22, 0.36), Vector3(0.34,0.09,0.05), Color(0.95,0.75,0.25))
		var zdiag := box(build_root, Vector3(0, hy-hr-0.42, 0.36), Vector3(0.42,0.09,0.05), Color(0.95,0.75,0.25))
		zdiag.rotation.z = 0.85
		box(build_root, Vector3(0, hy-hr-0.62, 0.36), Vector3(0.34,0.09,0.05), Color(0.95,0.75,0.25))
		box(build_root, Vector3(0, -0.42, 0), Vector3(0.66,0.15,0.58), Color(0.42,0.28,0.16))
		for sx in [-1, 1]:
			box(build_root, Vector3(sx*0.42, -0.62, 0.05), Vector3(0.2,0.42,0.26), Color(0.5,0.34,0.2))
	if idx == 5:
		# 氷の結晶髪飾り＋水色マフラー＋杖
		_part(build_root, _cone(0.12, 0.42), Color(0.55,0.88,1.0), Vector3(0.34, hy+0.32, 0.14), Vector3(0,0,-0.4))
		_part(build_root, _cone(0.09, 0.32), Color(0.75,0.94,1.0), Vector3(0.46, hy+0.2, 0.1), Vector3(0,0,-0.9))
		var esc := TorusMesh.new(); esc.inner_radius = 0.24; esc.outer_radius = 0.4
		_part(build_root, esc, Color(0.55,0.82,1.0), Vector3(0, hy-hr*1.05, 0), Vector3.ZERO, Vector3(1,0.7,1))
		var staff := CylinderMesh.new(); staff.top_radius = 0.04; staff.bottom_radius = 0.04; staff.height = 1.7
		_part(build_root, staff, Color(0.55,0.42,0.3), Vector3(0.62, -0.15, 0.1), Vector3(0.12,0,0.1))
		_part(build_root, _sphere(0.16), Color(0.6,0.9,1.0), Vector3(0.7, 0.72, 0.2))
	# Ver29: かげじい／ゼフォン／エルルにも口と頬（表情の底上げ）
	_tag_old_face(_part(build_root, _sphere(0.07), Color(0.72,0.3,0.32), Vector3(0, hy-hr*0.5, hr*0.88), Vector3.ZERO, Vector3(1.25,0.75,0.5)))
	for sx in [-1, 1]: _tag_old_face(_part(build_root, _sphere(0.075), Color(1.0,0.7,0.64), Vector3(sx*hr*0.72, hy-hr*0.42, hr*0.74), Vector3.ZERO, Vector3(1,0.55,0.4)))
	for sx in [-1, 1]:
		var brow3 := box(build_root, Vector3(sx*hr*0.42, hy+hr*0.26, hr*0.9), Vector3(hr*0.32,0.035,0.03), hair_c.darkened(0.35))
		brow3.rotation.z = sx*-0.12
	# コート／上着＋脚＋靴
	var torso := CapsuleMesh.new(); torso.radius = 0.35; torso.height = 1.0
	_part(build_root, torso, coat_c, Vector3(0, hy-hr-0.42, 0))
	var skirt := CylinderMesh.new(); skirt.top_radius = 0.34; skirt.bottom_radius = 0.52; skirt.height = 0.55
	_part(build_root, skirt, coat_c, Vector3(0, -0.32, -0.05))
	# Ver39: 背中のマント（キャラ色。後ろ姿でも誰か分かる）
	var cape_c: Color = Color(0.85,0.88,0.94) if idx == 3 else (Color(0.35,0.1,0.14) if idx == 4 else Color(0.45,0.75,1.0))
	var cape := box(build_root, Vector3(0, -0.28, -0.44), Vector3(0.62,1.05,0.09), cape_c)
	cape.rotation.x = 0.14
	for sx in [-1, 1]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.12; arm.bottom_radius = 0.1; arm.height = 0.62
		limb_parts["arm%d" % sx] = _part(build_root, arm, coat_c, Vector3(sx*0.46, hy-hr-0.45, 0), Vector3(0,0,sx*0.3))
		_part(build_root, _sphere(0.12), skin, Vector3(sx*0.56, hy-hr-0.78, 0))
		if idx == 4:
			# 双銃
			box(build_root, Vector3(sx*0.58, hy-hr-0.85, 0.18), Vector3(0.09,0.14,0.42), Color(0.25,0.25,0.3))
			box(build_root, Vector3(sx*0.58, hy-hr-0.78, 0.36), Vector3(0.07,0.07,0.14), Color(0.85,0.65,0.25))
		var leg := CylinderMesh.new(); leg.top_radius = 0.15; leg.bottom_radius = 0.13; leg.height = 0.55
		limb_parts["leg%d" % sx] = _part(build_root, leg, Color(0.2,0.2,0.26) if idx != 5 else Color(0.9,0.93,0.98), Vector3(sx*0.19, -0.62, 0))
		box(build_root, Vector3(sx*0.19, -0.92, 0.07), Vector3(0.24,0.15,0.42), Color(0.14,0.13,0.18))

func _burst(pos: Vector3, c: Color, amount: int) -> void:
	var pt := CPUParticles3D.new(); pt.amount = amount; pt.one_shot = true; pt.explosiveness = 0.9
	pt.lifetime = 1.0; pt.direction = Vector3(0,1,0); pt.spread = 65.0
	pt.initial_velocity_min = 5.0; pt.initial_velocity_max = 11.0; pt.gravity = Vector3(0,-5,0)
	pt.scale_amount_min = 0.07; pt.scale_amount_max = 0.17; pt.color = c; pt.position = pos
	add_child(pt); pt.emitting = true
	get_tree().create_timer(1.6).timeout.connect(pt.queue_free)

# Ver50: 骨格アニメーションの下地。腕・脚に肘／膝の関節（子ノード）を足し、
# 歩行・攻撃・泳ぎ・登攀で二段の曲がりが出るようにする（外部モデル差し替えなしで
# 既存キャラの見た目とパッチ配信を維持する方式）
func _add_joint_detail(idx: int) -> void:
	if idx == 6: return  # きりか（四つ足）は対象外
	for sx in [-1, 1]:
		var arm_key := "arm%d" % sx
		if limb_parts.has(arm_key):
			var arm_node: MeshInstance3D = limb_parts[arm_key]
			var elbow := MeshInstance3D.new(); var em2 := CylinderMesh.new()
			em2.top_radius = 0.085; em2.bottom_radius = 0.075; em2.height = 0.34; em2.radial_segments = 10
			elbow.mesh = em2
			var acol: Color = arm_node.material_override.albedo_color if arm_node.material_override else Color(0.98, 0.98, 0.99)
			elbow.material_override = mat(acol.darkened(0.06))
			elbow.position = Vector3(0, -0.3, 0); arm_node.add_child(elbow)
			var hand := MeshInstance3D.new(); hand.mesh = _sphere(0.095)
			hand.material_override = mat(Color(1.0, 0.88, 0.76)); hand.position = Vector3(0, -0.2, 0)
			elbow.add_child(hand)
			limb_parts["elbow%d" % sx] = elbow
			limb_parts["hand%d" % sx] = hand  # Ver60: 手首の二次運動用
		var leg_key := "leg%d" % sx
		if limb_parts.has(leg_key):
			var leg_node: MeshInstance3D = limb_parts[leg_key]
			var knee := MeshInstance3D.new(); var km := CylinderMesh.new()
			km.top_radius = 0.115; km.bottom_radius = 0.1; km.height = 0.3; km.radial_segments = 10
			knee.mesh = km
			var lcol: Color = leg_node.material_override.albedo_color if leg_node.material_override else Color(0.44, 0.46, 0.51)
			knee.material_override = mat(lcol.darkened(0.08))
			knee.position = Vector3(0, -0.26, 0); leg_node.add_child(knee)
			limb_parts["knee%d" % sx] = knee
			# Ver59: 足首（靴）。歩行の蹴り出し・滑空のつま先伸ばしで骨格の二次運動を足す
			var foot := MeshInstance3D.new(); var fm := BoxMesh.new()
			fm.size = Vector3(0.17, 0.09, 0.32); foot.mesh = fm
			foot.material_override = mat(Color(0.72, 0.22, 0.2))
			foot.position = Vector3(0, -0.17, 0.07); knee.add_child(foot)
			limb_parts["foot%d" % sx] = foot

func _add_weapon_visual(idx: int) -> void:
	_add_joint_detail(idx)  # Ver50: 肘・膝の関節
	# 装備武器の見た目（レアリティで発光色・大きさが変わる）＋UR衣装オーラ
	var rare := ""
	if equip_show_weapon[idx]:  # Ver88: 見た目オフなら武器を出さない（性能はそのまま）
		for w in WEAPONS:
			if w["id"] == equip_weapon[idx]: rare = w["rare"]
	if rare != "":
		var cols := {"UR": Color(1.0,0.8,0.3), "SSR": Color(0.75,0.45,1.0), "SR": Color(0.4,0.8,1.0), "R": Color(0.8,0.85,0.9)}
		var wc: Color = cols.get(rare, Color(1,1,1))
		var blen := 1.15 if rare == "UR" else (0.95 if rare == "SSR" else 0.8)
		var blade := box(build_root, Vector3(0.72, -0.15, 0.35), Vector3(0.09, blen, 0.2), wc)
		blade.rotation.z = -0.5
		blade.material_override.emission_enabled = true; blade.material_override.emission = wc
		blade.material_override.emission_energy_multiplier = 1.6 if rare == "UR" else 0.9
		var guard := box(build_root, Vector3(0.58, -0.62, 0.35), Vector3(0.34, 0.08, 0.26), Color(0.95,0.8,0.3))
		guard.rotation.z = -0.5
		box(build_root, Vector3(0.52, -0.78, 0.35), Vector3(0.1, 0.34, 0.12), Color(0.3,0.2,0.14)).rotation.z = -0.5
		if rare == "UR":
			var orb2 := _part(build_root, _sphere(0.13), wc, Vector3(-0.75, 0.45, 0))
			limb_parts["ur_orb"] = orb2
			orb2.material_override.emission_enabled = true; orb2.material_override.emission = wc
	# Ver46: 装備中衣装の見た目（色・小物・装飾がモデルに反映される。レアリティで発光と大きさが変わる）
	var eq_c := _equipped_costume(idx) if equip_show_costume[idx] else {}  # Ver88: 見た目オフなら衣装を出さない
	if not eq_c.is_empty():
		var cc: Color = eq_c["scarf"]
		var trim := 1.15 if eq_c["rare"] == "UR" else (1.05 if eq_c["rare"] == "SSR" else 0.95)
		var cape2 := box(build_root, Vector3(0, -0.25, -0.52), Vector3(0.78 * trim, 1.15, 0.08), cc.darkened(0.15))
		cape2.rotation.x = 0.16
		for sx in [-1, 1]:
			var pad := _part(build_root, _sphere(0.2 * trim), cc, Vector3(sx * 0.48, 0.12, 0), Vector3.ZERO, Vector3(1, 0.75, 1))
			if eq_c["rare"] in ["SSR", "UR"]:
				pad.material_override.emission_enabled = true; pad.material_override.emission = cc
				pad.material_override.emission_energy_multiplier = 0.7
		var chest := box(build_root, Vector3(0, -0.12, 0.44), Vector3(0.44, 0.4, 0.1), cc)
		chest.rotation.x = -0.12
		_part(build_root, _cone(0.16 * trim, 0.42), cc.lightened(0.2), Vector3(0.3, 1.18, 0), Vector3(0, 0, -0.5))
		var belt2 := TorusMesh.new(); belt2.inner_radius = 0.36; belt2.outer_radius = 0.46
		_part(build_root, belt2, cc.darkened(0.25), Vector3(0, -0.52, 0), Vector3.ZERO, Vector3(1, 0.6, 1))
	for c in COSTUMES:
		if equip_show_costume[idx] and c["id"] == equip_costume[idx] and c["rare"] == "UR":  # Ver88: 衣装見た目オフならオーラも消す
			var aura := TorusMesh.new(); aura.inner_radius = 0.72; aura.outer_radius = 0.82
			var am := _part(build_root, aura, c["scarf"], Vector3(0, -0.88, 0))
			limb_parts["ur_aura"] = am
			am.material_override.emission_enabled = true; am.material_override.emission = c["scarf"]

	# Ver36: 星質ジェム（胸元で脈動し、キャラの星質が一目で分かる）
	var ecol3: Color = ELEM_COLORS.get(party[idx]["element"], Color(1,1,1))
	var gem_mesh := PrismMesh.new(); gem_mesh.size = Vector3(0.2, 0.3, 0.12)
	var gem_node := _part(build_root, gem_mesh, ecol3, Vector3(0, -0.02, 0.52))
	gem_node.material_override.emission_enabled = true; gem_node.material_override.emission = ecol3
	gem_node.material_override.emission_energy_multiplier = 1.3
	limb_parts["elem_gem"] = gem_node
	# Ver63: 髪（きりかは背中）のハイライト帯を7人全員に同じ方式で足す。
	# 半透明の平たい楕円を頭の上前に重ね、光の当たる面をイラストらしく見せる
	var hl_pos: Vector3 = [Vector3(-0.10, 1.06, 0.20), Vector3(-0.07, 1.28, 0.13), Vector3(-0.10, 1.08, 0.20), Vector3(-0.07, 1.28, 0.13), Vector3(-0.07, 1.28, 0.13), Vector3(-0.07, 1.28, 0.13), Vector3(-0.08, 0.10, -0.30)][idx]
	var hl_col: Color = [Color(0.92, 0.90, 0.86, 0.50), Color(0.92, 0.90, 0.86, 0.50), Color(0.95, 0.72, 0.62, 0.50), Color(1.0, 1.0, 1.0, 0.55), Color(1.0, 0.55, 0.42, 0.50), Color(1.0, 1.0, 1.0, 0.55), Color(1.0, 0.96, 0.88, 0.45)][idx]
	var hl_scl: Vector3 = [Vector3(1.15, 0.38, 0.8), Vector3(0.85, 0.32, 0.65), Vector3(1.1, 0.38, 0.8), Vector3(0.85, 0.32, 0.65), Vector3(0.85, 0.32, 0.65), Vector3(0.85, 0.32, 0.65), Vector3(1.0, 0.4, 1.2)][idx]
	var hl := _part(build_root, _sphere(0.30), hl_col, hl_pos, Vector3(-0.35, 0, 0.25), hl_scl)
	hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hl.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	limb_parts["hair_hl"] = hl
	# Ver64: トゥーン第三段階（二段影＋まつげ＋折り目）を7人全員に同じ構成で足す。
	# 半透明の平たい楕円・細い線だけなので描画負荷はほぼ増えない。影は紫寄りの
	# 寒色にして、イラストの二段影らしくする（きりかは背中・首元・脇腹で対応）
	var shade_c := Color(0.30, 0.26, 0.52, 0.34)
	var hair_shade_pos: Vector3 = [Vector3(0.16, 0.86, 0.10), Vector3(0.11, 1.10, 0.07), Vector3(0.16, 0.88, 0.10), Vector3(0.11, 1.10, 0.07), Vector3(0.11, 1.10, 0.07), Vector3(0.11, 1.10, 0.07), Vector3(0.14, -0.16, -0.42)][idx]
	var chin_pos: Vector3 = [Vector3(0, 0.16, 0.24), Vector3(0, 0.60, 0.17), Vector3(0, 0.18, 0.24), Vector3(0, 0.58, 0.17), Vector3(0, 0.58, 0.17), Vector3(0, 0.58, 0.17), Vector3(0, -0.34, 0.62)][idx]
	var torso_shade_pos: Vector3 = [Vector3(0.20, -0.28, 0.26), Vector3(0.17, -0.18, 0.22), Vector3(0.20, -0.30, 0.30), Vector3(0.18, -0.20, 0.24), Vector3(0.18, -0.20, 0.24), Vector3(0.18, -0.20, 0.24), Vector3(0.20, -0.42, -0.05)][idx]
	for cel_spec in [[hair_shade_pos, Vector3(1.0, 0.42, 0.75)], [chin_pos, Vector3(1.15, 0.34, 0.6)], [torso_shade_pos, Vector3(0.62, 1.15, 0.5)]]:
		var cel := _part(build_root, _sphere(0.30), shade_c, cel_spec[0], Vector3(0, 0, -0.35), cel_spec[1])
		cel.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cel.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cel.set_meta("cel64", true)
	# まつげライン（目の上の太い線）＋目のサブハイライト。まつげはまばたきで伸びる
	var eye_pos: Vector3 = [Vector3(0.197, 0.562, 0.42), Vector3(0.139, 0.894, 0.30), Vector3(0.17, 0.60, 0.42), Vector3(0.143, 0.873, 0.31), Vector3(0.143, 0.873, 0.31), Vector3(0.143, 0.873, 0.31), Vector3(0.15, 0.02, 0.87)][idx]
	var eye_w: float = [0.17, 0.12, 0.16, 0.12, 0.12, 0.12, 0.11][idx]
	for sx in [-1, 1]:
		var lid := box(build_root, Vector3(sx * eye_pos.x, eye_pos.y + eye_w * 0.62, eye_pos.z), Vector3(eye_w, 0.032, 0.03), Color(0.16, 0.12, 0.20))
		lid.rotation.z = sx * -0.16
		lid.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lid.set_meta("lid64", true); lid.set_meta("lid_y", lid.position.y); lid.set_meta("old_face70", true)
		limb_parts["lid%d" % sx] = lid
		var sub := _part(build_root, _sphere(0.022), Color(1, 1, 1), Vector3(sx * eye_pos.x + 0.035, eye_pos.y - eye_w * 0.42, eye_pos.z + 0.02))
		sub.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sub.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sub.set_meta("eye64", true); sub.set_meta("old_face70", true)
	# 服の折り目ライン3本（前面。きりかは脇腹の毛の流れ）
	var fold_z: float = [0.38, 0.32, 0.40, 0.34, 0.34, 0.34, 0.30][idx]
	var fold_y: float = [-0.30, -0.20, -0.34, -0.24, -0.24, -0.24, -0.38][idx]
	for fi in 3:
		var fold := box(build_root, Vector3(-0.16 + fi * 0.16, fold_y, fold_z), Vector3(0.028, 0.34, 0.02), Color(0.22, 0.20, 0.38, 0.45))
		fold.rotation.z = (fi - 1) * 0.18
		fold.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fold.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fold.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fold.set_meta("fold64", true)
	# Ver66: トゥーン第四段階（髪の毛束ライン＋瞳の詳細＋裾のアクセント帯）を
	# 7人全員に同じ構成で足す。細い線と小さい面だけなので描画負荷はほぼ増えない
	var strand_c: Color = [Color(0.42,0.36,0.30,0.55), Color(0.42,0.36,0.30,0.55), Color(0.38,0.24,0.20,0.55), Color(0.55,0.56,0.62,0.55), Color(0.45,0.08,0.08,0.55), Color(0.52,0.62,0.78,0.55), Color(0.62,0.58,0.55,0.50)][idx]
	var strand_zoff: float = -0.16 if idx == 6 else 0.14  # きりかは背中の毛の流れ
	for fi in 3:
		var strand := box(build_root, hl_pos + Vector3(-0.17 + fi * 0.17, -0.04, strand_zoff), Vector3(0.03, 0.30, 0.02), strand_c)
		strand.rotation = Vector3(-0.30, 0, (fi - 1) * 0.38)
		strand.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		strand.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		strand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		strand.set_meta("strand66", true); strand.set_meta("base_rz", strand.rotation.z)
		limb_parts["strand%d" % fi] = strand
	# 瞳の詳細: 濃い瞳孔＋下側の明るい虹彩面でアニメの目らしくする
	var iris_light: Color = [Color(0.55,0.78,1.0,0.9), Color(0.55,0.78,1.0,0.9), Color(0.55,0.78,1.0,0.9), Color(1.0,0.55,0.55,0.9), Color(0.55,0.78,1.0,0.9), Color(0.75,0.90,1.0,0.9), Color(0.55,0.75,1.0,0.9)][idx]
	for sx in [-1, 1]:
		var lower := _part(build_root, _sphere(eye_w * 0.30), iris_light, Vector3(sx * eye_pos.x, eye_pos.y - eye_w * 0.40, eye_pos.z + 0.028), Vector3.ZERO, Vector3(0.9, 0.55, 0.35))
		lower.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		lower.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lower.set_meta("iris66", true); lower.set_meta("old_face70", true)
		var pupil := _part(build_root, _sphere(eye_w * 0.20), Color(0.08,0.08,0.16), Vector3(sx * eye_pos.x, eye_pos.y + eye_w * 0.05, eye_pos.z + 0.038), Vector3.ZERO, Vector3(0.8, 1.15, 0.4))
		pupil.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		pupil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pupil.set_meta("iris66", true); pupil.set_meta("base_x", pupil.position.x); pupil.set_meta("old_face70", true)
		limb_parts["pupil%d" % sx] = pupil
	# 裾のアクセント帯（キャラ色の細い輪。きりかは胴の帯）
	var hem_y: float = [-0.50, -0.16, -0.58, -0.28, -0.28, -0.28, -0.30][idx]
	var hem_r: float = [0.42, 0.35, 0.60, 0.37, 0.37, 0.37, 0.38][idx]
	var accent_c: Color = [Color(0.87,0.10,0.14), Color(0.87,0.10,0.14), Color(0.20,0.45,0.95), Color(0.95,0.75,0.20), Color(0.95,0.75,0.25), Color(0.55,0.82,1.0), Color(0.87,0.15,0.20)][idx]
	var hem := TorusMesh.new(); hem.inner_radius = hem_r - 0.035; hem.outer_radius = hem_r + 0.035
	var hem_node := _part(build_root, hem, accent_c, Vector3(0, hem_y, 0), Vector3.ZERO, Vector3(0.9, 0.55, 1.35) if idx == 6 else Vector3(1, 0.55, 1))
	hem_node.set_meta("hem66", true)
	# Ver68: トゥーン第五段階（頬の赤み＋髪の二段目の影＋服の脇影＋肩の光）を
	# 7人全員に同じ構成で足す。目・口パッチv4はそのまま上に重ねるので顔は壊れない
	for sx in [-1, 1]:
		var blush_pos := Vector3(sx * eye_pos.x * 1.58, eye_pos.y - (0.17 if idx != 6 else 0.13), eye_pos.z - 0.058)  # Ver69: 頬に密着させ出っ張らせない
		var blush := _part(build_root, _sphere(0.072), Color(1.0, 0.52, 0.58, 0.36), blush_pos, Vector3.ZERO, Vector3(1.35, 0.55, 0.16))  # Ver69: 平たい頬の赤み（球の膨らみを半減）
		blush.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		blush.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		blush.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		blush.set_meta("blush68", true); blush.set_meta("base_scl", blush.scale)
		limb_parts["blush%d" % sx] = blush
	var cel68_specs := [
		[hl_pos + Vector3(0.19, -0.20, -0.03 if idx != 6 else -0.10), Vector3(0.95, 0.36, 0.72), Color(0.30, 0.26, 0.52, 0.30)],
		[torso_shade_pos + Vector3(-0.36, -0.04, -0.02), Vector3(0.42, 1.05, 0.45), Color(0.30, 0.26, 0.52, 0.28)],
		[Vector3(-0.25, -0.30 if idx == 6 else 0.02, fold_z - 0.02), Vector3(0.55, 0.34, 0.35), Color(1.0, 1.0, 1.0, 0.30)]]
	for ci in cel68_specs.size():
		var cel68 := _part(build_root, _sphere(0.28), cel68_specs[ci][2], cel68_specs[ci][0], Vector3(0, 0, -0.30), cel68_specs[ci][1])
		cel68.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		cel68.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		cel68.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cel68.set_meta("cel68", true)
		if ci == 0: limb_parts["cel68_hair"] = cel68
	# Ver69: トゥーン第六段階（髪の側面リム帯＋裾下の影帯）を7人全員に同じ構成で足す。
	# 細い半透明の面だけなので描画負荷はほぼ増えない（きりかは背中・胴で対応）
	var rim69_pos := hl_pos + Vector3(-0.30, -0.16, 0.02 if idx != 6 else -0.12)
	var rim69 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.42), rim69_pos, Vector3(0, 0, 0.55), Vector3(0.34, 1.05, 0.55))
	rim69.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rim69.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim69.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rim69.set_meta("cel69", true); rim69.set_meta("base_rz", rim69.rotation.z)
	limb_parts["cel69_rim"] = rim69
	var hem_shade := _part(build_root, _sphere(0.30), Color(0.30, 0.26, 0.52, 0.30), Vector3(0.10, hem_y - 0.14, fold_z - 0.06), Vector3(0, 0, -0.12), Vector3(1.05, 0.30, 0.45))
	hem_shade.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hem_shade.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hem_shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hem_shade.set_meta("cel69", true)
	# Ver71: トゥーン第七段階（前髪の下の額影＋首影＋襟アクセント帯）を7人全員に同じ構成で足す。
	# 目・口パッチv4はこの後に重なるため顔は壊れない（きりかは頭頂・首元・首輪で対応）
	var fore71 := _part(build_root, _sphere(0.26), Color(0.34, 0.28, 0.54, 0.24), Vector3(0, eye_pos.y + eye_w * 1.65, eye_pos.z - (0.14 if idx == 6 else 0.05)), Vector3(0, 0, -0.06), Vector3(1.30, 0.34, 0.38))
	fore71.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fore71.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fore71.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fore71.set_meta("cel71", true); fore71.set_meta("base_rz", fore71.rotation.z)
	limb_parts["cel71_fore"] = fore71
	var neck71_y: float = eye_pos.y - (0.30 if idx == 6 else 0.54)
	var neck71 := _part(build_root, _sphere(0.24), Color(0.34, 0.28, 0.54, 0.30), Vector3(0.04, neck71_y, fold_z - 0.12), Vector3(0, 0, -0.10), Vector3(0.95, 0.32, 0.42))
	neck71.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	neck71.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	neck71.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	neck71.set_meta("cel71", true); neck71.set_meta("base_scl", neck71.scale)
	limb_parts["cel71_neck"] = neck71
	var collar71 := TorusMesh.new(); collar71.inner_radius = 0.27; collar71.outer_radius = 0.35
	var collar71_node := _part(build_root, collar71, accent_c, Vector3(0, neck71_y - 0.10, 0.02), Vector3.ZERO, Vector3(1, 0.55, 1))
	collar71_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	collar71_node.set_meta("cel71", true)
	# Ver72: トゥーン第八段階（胸の光面＋腰の影帯＋裾のリム光）を7人全員に同じ構成で足す。
	# 胴前面が平たかったので光と影で立体感を出す（きりかは胸・胴・裾で対応）
	var chest72 := _part(build_root, _sphere(0.26), Color(1.0, 1.0, 1.0, 0.26), Vector3(-0.16, fold_y + 0.22, fold_z - 0.04), Vector3(0, 0, 0.28), Vector3(0.62, 0.95, 0.38))
	chest72.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chest72.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chest72.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chest72.set_meta("cel72", true); chest72.set_meta("base_rz", chest72.rotation.z)
	limb_parts["cel72_chest"] = chest72
	var waist72 := _part(build_root, _sphere(0.28), Color(0.30, 0.26, 0.52, 0.30), Vector3(0.06, hem_y + 0.10, fold_z - 0.08), Vector3(0, 0, -0.08), Vector3(1.10, 0.30, 0.45))
	waist72.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	waist72.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	waist72.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	waist72.set_meta("cel72", true); waist72.set_meta("base_scl", waist72.scale)
	limb_parts["cel72_waist"] = waist72
	var hemrim72 := TorusMesh.new(); hemrim72.inner_radius = hem_r - 0.02; hemrim72.outer_radius = hem_r + 0.045
	var hemrim72_node := _part(build_root, hemrim72, Color(1.0, 0.98, 0.94, 0.45), Vector3(0, hem_y - 0.055, 0), Vector3.ZERO, Vector3(0.9, 0.4, 1.35) if idx == 6 else Vector3(1, 0.4, 1))
	hemrim72_node.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hemrim72_node.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hemrim72_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hemrim72_node.set_meta("cel72", true)
	# Ver73: トゥーン第九段階（肩の影帯＋袖口アクセント＋髪裾の光帯）を7人全員に同じ構成で足す。
	# 肩まわりと髪の裾が平たかったので影と光で締める（きりかは肩・前脚・背中で対応）
	var shoulder73 := _part(build_root, _sphere(0.27), Color(0.30, 0.26, 0.52, 0.28), Vector3(0.24, fold_y + 0.34, fold_z - 0.10), Vector3(0, 0, -0.42), Vector3(0.72, 0.42, 0.42))
	shoulder73.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shoulder73.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shoulder73.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shoulder73.set_meta("cel73", true); shoulder73.set_meta("base_rz", shoulder73.rotation.z)
	limb_parts["cel73_shoulder"] = shoulder73
	var cuff73 := TorusMesh.new(); cuff73.inner_radius = 0.13; cuff73.outer_radius = 0.20
	var cuff73_node := _part(build_root, cuff73, accent_c, Vector3(-0.42, fold_y - 0.02, fold_z - 0.16), Vector3(0.3, 0, 0.5), Vector3(1, 0.55, 1))
	cuff73_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cuff73_node.set_meta("cel73", true)
	var hairhem73 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.34), hl_pos + Vector3(0.08, -0.38, -0.06 if idx != 6 else -0.14), Vector3(0, 0, 0.16), Vector3(1.18, 0.30, 0.50))
	hairhem73.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hairhem73.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hairhem73.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hairhem73.set_meta("cel73", true); hairhem73.set_meta("base_scl", hairhem73.scale)
	limb_parts["cel73_hairhem"] = hairhem73
	# Ver74: トゥーン第十段階（頭頂の光面＋反対側の袖口＋足首アクセント帯）を7人全員に同じ構成で足す。
	# 頭頂と足元が平たく、袖口も片側だけだったので光と色で締める（きりかは背中・前脚・後脚で対応）
	var crown74 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.36), hl_pos + Vector3(0.02, 0.20, 0.0 if idx != 6 else -0.08), Vector3(0, 0, -0.18), Vector3(1.08, 0.28, 0.50))
	crown74.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	crown74.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	crown74.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crown74.set_meta("cel74", true); crown74.set_meta("base_rz", crown74.rotation.z)
	limb_parts["cel74_crown"] = crown74
	var cuff74 := TorusMesh.new(); cuff74.inner_radius = 0.13; cuff74.outer_radius = 0.20
	var cuff74_node := _part(build_root, cuff74, accent_c, Vector3(0.42, fold_y - 0.02, fold_z - 0.16), Vector3(0.3, 0, -0.5), Vector3(1, 0.55, 1))
	cuff74_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cuff74_node.set_meta("cel74", true)
	var ankle74 := TorusMesh.new(); ankle74.inner_radius = 0.15; ankle74.outer_radius = 0.22
	var ankle74_node := _part(build_root, ankle74, accent_c, Vector3(0.18, hem_y - 0.36, fold_z - 0.20), Vector3.ZERO, Vector3(1, 0.5, 1))
	ankle74_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ankle74_node.set_meta("cel74", true); ankle74_node.set_meta("base_scl", ankle74_node.scale)
	limb_parts["cel74_ankle"] = ankle74_node
	# Ver75: トゥーン第十一段階（反対側の肩影＋腰アクセント帯＋反対側の足首帯）を7人全員に同じ構成で足す。
	# 肩影・足首帯が片側だけだったので左右を揃え、腰にも色の締まりを入れる（きりかは肩・胴・後脚で対応）
	var shoulder75 := _part(build_root, _sphere(0.27), Color(0.30, 0.26, 0.52, 0.28), Vector3(-0.24, fold_y + 0.34, fold_z - 0.10), Vector3(0, 0, 0.42), Vector3(0.72, 0.42, 0.42))
	shoulder75.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shoulder75.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shoulder75.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shoulder75.set_meta("cel75", true); shoulder75.set_meta("base_rz", shoulder75.rotation.z)
	limb_parts["cel75_shoulder"] = shoulder75
	var belt75 := TorusMesh.new(); belt75.inner_radius = hem_r - 0.10; belt75.outer_radius = hem_r - 0.01
	var belt75_node := _part(build_root, belt75, accent_c, Vector3(0, hem_y + 0.16, 0), Vector3.ZERO, Vector3(0.9, 0.45, 1.35) if idx == 6 else Vector3(1, 0.45, 1))
	belt75_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	belt75_node.set_meta("cel75", true); belt75_node.set_meta("base_scl", belt75_node.scale)
	limb_parts["cel75_belt"] = belt75_node
	var ankle75 := TorusMesh.new(); ankle75.inner_radius = 0.15; ankle75.outer_radius = 0.22
	var ankle75_node := _part(build_root, ankle75, accent_c, Vector3(-0.18, hem_y - 0.36, fold_z - 0.20), Vector3.ZERO, Vector3(1, 0.5, 1))
	ankle75_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ankle75_node.set_meta("cel75", true)
	# Ver78: トゥーン第十二段階（反対側の髪リム帯＋反対側の脇影＋反対側の胸光面）を7人全員に同じ構成で足す。
	# 髪リム・脇影・胸光が片側だけだったので左右を揃える（きりかは背中・脇腹・胸で対応）
	var rim78 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.42), hl_pos + Vector3(0.30, -0.16, 0.02 if idx != 6 else -0.12), Vector3(0, 0, -0.55), Vector3(0.34, 1.05, 0.55))
	rim78.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rim78.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rim78.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rim78.set_meta("cel78", true); rim78.set_meta("base_rz", rim78.rotation.z)
	limb_parts["cel78_rim"] = rim78
	var side78 := _part(build_root, _sphere(0.28), Color(0.30, 0.26, 0.52, 0.28), torso_shade_pos + Vector3(0.36, -0.04, -0.02), Vector3(0, 0, 0.30), Vector3(0.42, 1.05, 0.45))
	side78.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	side78.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	side78.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	side78.set_meta("cel78", true); side78.set_meta("base_scl", side78.scale)
	limb_parts["cel78_side"] = side78
	var chest78 := _part(build_root, _sphere(0.26), Color(1.0, 1.0, 1.0, 0.26), Vector3(0.16, fold_y + 0.22, fold_z - 0.04), Vector3(0, 0, -0.28), Vector3(0.62, 0.95, 0.38))
	chest78.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chest78.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chest78.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chest78.set_meta("cel78", true)
# Ver82: トゥーン第十三段階（靴の光帯×2＋首元の光帯）を7人全員に同じ構成で足す。
	# 足元と首元が平たかったので光で締める（きりかは後脚・首輪まわりで対応）
	var shoe82 := TorusMesh.new(); shoe82.inner_radius = 0.14; shoe82.outer_radius = 0.21
	var shoe82_node := _part(build_root, shoe82, Color(1.0, 0.98, 0.94, 0.40), Vector3(0.18, hem_y - 0.50, fold_z - 0.20), Vector3.ZERO, Vector3(1, 0.45, 1))
	shoe82_node.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shoe82_node.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shoe82_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shoe82_node.set_meta("cel82", true); shoe82_node.set_meta("base_scl", shoe82_node.scale)
	limb_parts["cel82_shoe"] = shoe82_node
	var shoe82b := TorusMesh.new(); shoe82b.inner_radius = 0.14; shoe82b.outer_radius = 0.21
	var shoe82b_node := _part(build_root, shoe82b, Color(1.0, 0.98, 0.94, 0.40), Vector3(-0.18, hem_y - 0.50, fold_z - 0.20), Vector3.ZERO, Vector3(1, 0.45, 1))
	shoe82b_node.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shoe82b_node.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shoe82b_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shoe82b_node.set_meta("cel82", true)
	var collar82 := TorusMesh.new(); collar82.inner_radius = 0.20; collar82.outer_radius = 0.28
	var collar82_node := _part(build_root, collar82, Color(1.0, 0.98, 0.94, 0.34), Vector3(0, fold_y + 0.50, fold_z - 0.08), Vector3(0.35, 0, 0), Vector3(1, 0.5, 1))
	collar82_node.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	collar82_node.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	collar82_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	collar82_node.set_meta("cel82", true); collar82_node.set_meta("base_rz", collar82_node.rotation.z)
	limb_parts["cel82_collar"] = collar82_node
	# Ver83: トゥーン第十四段階（前髪の光帯＋両腕の光帯）を7人全員に同じ構成で足す。
	# 前髪と腕が平たかったので光で立体感を出す（きりかは頭頂前面・前脚で対応）
	var bang83_off := Vector3(0.08, -0.04, 0.16) if idx != 6 else Vector3(0.0, 0.22, 0.62)
	var bang83 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.36), hl_pos + bang83_off, Vector3(0, 0, -0.14), Vector3(1.05, 0.26, 0.42))
	bang83.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bang83.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bang83.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bang83.set_meta("cel83", true); bang83.set_meta("base_rz", bang83.rotation.z)
	limb_parts["cel83_bang"] = bang83
	for sx83 in [-1, 1]:
		var arm83 := _part(build_root, _sphere(0.24), Color(1.0, 0.98, 0.94, 0.32), Vector3(sx83 * 0.40, fold_y + 0.16, fold_z - 0.14), Vector3(0, 0, -sx83 * 0.40), Vector3(0.35, 0.80, 0.40))
		arm83.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		arm83.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		arm83.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm83.set_meta("cel83", true)
		if sx83 > 0:
			arm83.set_meta("base_scl", arm83.scale)
			limb_parts["cel83_arm"] = arm83
	# Ver84: トゥーン第十五段階（反対側の横髪光帯＋裾の光帯＋反対側の手首帯）を7人全員に同じ構成で足す。
	# 横髪・裾・手首が片側／平たかったので光で締める（きりかは耳後ろ・胴下・前脚で対応）
	var sidehair84_off := Vector3(-0.30, -0.10, 0.04) if idx != 6 else Vector3(-0.24, 0.16, 0.52)
	var sidehair84 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.34), hl_pos + sidehair84_off, Vector3(0, 0, 0.52), Vector3(0.34, 1.0, 0.52))
	sidehair84.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sidehair84.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sidehair84.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sidehair84.set_meta("cel84", true); sidehair84.set_meta("base_rz", sidehair84.rotation.z)
	limb_parts["cel84_sidehair"] = sidehair84
	var hem84 := TorusMesh.new(); hem84.inner_radius = hem_r - 0.08; hem84.outer_radius = hem_r + 0.01
	var hem84_node := _part(build_root, hem84, Color(1.0, 0.98, 0.94, 0.30), Vector3(0, hem_y - 0.04, 0), Vector3.ZERO, Vector3(0.9, 0.42, 1.35) if idx == 6 else Vector3(1, 0.42, 1))
	hem84_node.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hem84_node.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hem84_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hem84_node.set_meta("cel84", true); hem84_node.set_meta("base_scl", hem84_node.scale)
	limb_parts["cel84_hem"] = hem84_node
	var wrist84 := TorusMesh.new(); wrist84.inner_radius = 0.12; wrist84.outer_radius = 0.19
	var wrist84_node := _part(build_root, wrist84, accent_c, Vector3(-0.44, fold_y - 0.10, fold_z - 0.14), Vector3(0.3, 0, 0.5), Vector3(1, 0.55, 1))
	wrist84_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wrist84_node.set_meta("cel84", true)
	# Ver85: トゥーン第十六段階（後ろ髪の光帯＋両膝の光帯）を7人全員に同じ構成で足す。
	# 後頭部と脚が平たかったので光で立体感を出す（きりかは頭後ろ・後脚で対応）
	var backhair85_off := Vector3(0.0, 0.10, -0.30) if idx != 6 else Vector3(0.0, 0.26, 0.30)
	var backhair85 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.32), hl_pos + backhair85_off, Vector3(0, 0, 0.10), Vector3(1.0, 0.55, 0.45))
	backhair85.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	backhair85.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	backhair85.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backhair85.set_meta("cel85", true); backhair85.set_meta("base_rz", backhair85.rotation.z)
	limb_parts["cel85_backhair"] = backhair85
	for sx85 in [-1, 1]:
		var knee85 := _part(build_root, _sphere(0.20), Color(1.0, 0.98, 0.94, 0.30), Vector3(sx85 * 0.17, hem_y - 0.30, fold_z - 0.10), Vector3.ZERO, Vector3(0.75, 0.55, 0.45))
		knee85.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		knee85.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		knee85.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		knee85.set_meta("cel85", true)
		if sx85 > 0:
			knee85.set_meta("base_scl", knee85.scale)
			limb_parts["cel85_knee"] = knee85
	# Ver86: トゥーン第十七段階（両肩先の光帯＋胸元の光帯）を7人全員に同じ構成で足す。
	# 肩先と胸元が平たかったので光で立体感を出す（きりかは前脚付け根・胸で対応）
	for sx86 in [-1, 1]:
		var shoulder86 := _part(build_root, _sphere(0.22), Color(1.0, 0.98, 0.94, 0.32), Vector3(sx86 * 0.42, fold_y + 0.34, fold_z - 0.12), Vector3(0, 0, -sx86 * 0.35), Vector3(0.85, 0.42, 0.50))
		shoulder86.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shoulder86.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		shoulder86.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		shoulder86.set_meta("cel86", true)
		if sx86 > 0:
			shoulder86.set_meta("base_rz", shoulder86.rotation.z)
			limb_parts["cel86_shoulder"] = shoulder86
	var chest86 := TorusMesh.new(); chest86.inner_radius = 0.16; chest86.outer_radius = 0.23
	var chest86_node := _part(build_root, chest86, Color(1.0, 0.98, 0.94, 0.30), Vector3(0, fold_y + 0.30, fold_z - 0.16), Vector3(0.45, 0, 0), Vector3(1, 0.55, 1))
	chest86_node.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chest86_node.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	chest86_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chest86_node.set_meta("cel86", true); chest86_node.set_meta("base_scl", chest86_node.scale)
	limb_parts["cel86_chest"] = chest86_node
	# Ver87: トゥーン第十八段階（両肘の光帯＋背中の光帯）を7人全員に同じ構成で足す。
	# 肘と背中が平たかったので光で立体感を出す（きりかは前脚中ほど・背中で対応）
	for sx87 in [-1, 1]:
		var elbow87 := _part(build_root, _sphere(0.20), Color(1.0, 0.98, 0.94, 0.32), Vector3(sx87 * 0.46, fold_y - 0.04, fold_z - 0.16), Vector3(0, 0, -sx87 * 0.30), Vector3(0.38, 0.62, 0.42))
		elbow87.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		elbow87.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		elbow87.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elbow87.set_meta("cel87", true)
		if sx87 > 0:
			elbow87.set_meta("base_rz", elbow87.rotation.z)
			limb_parts["cel87_elbow"] = elbow87
	var back87 := _part(build_root, _sphere(0.26), Color(1.0, 0.98, 0.94, 0.30), Vector3(0, fold_y + 0.10, -0.26), Vector3(0, 0, 0.06), Vector3(1.05, 0.38, 0.42))
	back87.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	back87.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	back87.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	back87.set_meta("cel87", true); back87.set_meta("base_scl", back87.scale)
	limb_parts["cel87_back"] = back87
	# Ver88: トゥーン第十九段階（両手首上の光帯＋腰の光帯）を7人全員に同じ構成で足す。
	# 手首と腰が平たかったので光で立体感を出す（きりかは前脚上・腰で対応）
	for sx88 in [-1, 1]:
		var wrist88 := _part(build_root, _sphere(0.19), Color(1.0, 0.98, 0.94, 0.32), Vector3(sx88 * 0.47, fold_y - 0.20, fold_z - 0.14), Vector3(0, 0, -sx88 * 0.35), Vector3(0.36, 0.58, 0.40))
		wrist88.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wrist88.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		wrist88.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wrist88.set_meta("cel88", true)
		if sx88 > 0:
			wrist88.set_meta("base_rz", wrist88.rotation.z)
			limb_parts["cel88_wrist"] = wrist88
	var waist88 := _part(build_root, _sphere(0.25), Color(1.0, 0.98, 0.94, 0.30), Vector3(0, fold_y - 0.34, fold_z - 0.12), Vector3(0, 0, -0.05), Vector3(1.10, 0.34, 0.44))
	waist88.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	waist88.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	waist88.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	waist88.set_meta("cel88", true); waist88.set_meta("base_scl", waist88.scale)
	limb_parts["cel88_waist"] = waist88
	# Ver90: トゥーン第二十段階（両ふくらはぎの光帯＋腹部の光帯）を7人全員に同じ構成で足す。
	# ふくらはぎと腹部が平たかったので光で立体感を出す（きりかは後脚・腹で対応）
	for sx90 in [-1, 1]:
		var calf90 := _part(build_root, _sphere(0.19), Color(1.0, 0.98, 0.94, 0.30), Vector3(sx90 * 0.17, hem_y - 0.42, fold_z - 0.16), Vector3(0, 0, -sx90 * 0.18), Vector3(0.62, 0.78, 0.42))
		calf90.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		calf90.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		calf90.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		calf90.set_meta("cel90", true)
		if sx90 > 0:
			calf90.set_meta("base_rz", calf90.rotation.z)
			limb_parts["cel90_calf"] = calf90
	var belly90 := _part(build_root, _sphere(0.24), Color(1.0, 0.98, 0.94, 0.28), Vector3(0, fold_y - 0.20, fold_z - 0.18), Vector3(0, 0, 0.04), Vector3(0.95, 0.52, 0.42))
	belly90.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	belly90.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	belly90.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	belly90.set_meta("cel90", true); belly90.set_meta("base_scl", belly90.scale)
	limb_parts["cel90_belly"] = belly90
	_apply_face_patches(idx)  # Ver67: 目・口パッチv4（メニュー・編成・プレビューも同じ経路）
	_outline_tree(build_root)  # Ver62: キャラの主要パーツに輪郭線＋リム光（Ver63: 色付き線・太さ可変）
	_apply_body_profile(build_root, idx)  # Ver65: 身長・等身を反映（武器・衣装も一緒に伸縮）

# Ver42: 安全地帯判定（町の中では敵を出さず、追跡も入れない）
func _in_safe_town(pos: Vector3, margin := 0.0) -> bool:
	if in_dungeon: return false
	for tc in town_centers:
		if Vector2(pos.x - tc.x, pos.z - tc.z).length() < TOWN_SAFE_R + margin: return true
	return false

# Ver42: 敵・ボスの移動方向を安全地帯の境界で滑らせる（中へは入らず、内側にいたら外へ出る）
func _safe_steer(pos: Vector3, dir: Vector3) -> Vector3:
	if in_dungeon: return dir
	var out := dir
	for tc in town_centers:
		var rel := Vector3(pos.x - tc.x, 0, pos.z - tc.z)
		var d := rel.length()
		if d < 0.01: continue
		var nrm := rel / d
		if d < TOWN_SAFE_R - 0.5:
			out = nrm  # 万一中に入っていたら外へ引き返す
		elif d < TOWN_SAFE_R + 3.0 and out.dot(nrm) < 0.0:
			out = out - nrm * out.dot(nrm)  # 境界に沿って滑る（侵入しない）
			if out.length() > 0.01: out = out.normalized()
	return out

# Ver42: ミニマップ地形図（道・水辺・町・施設が分かる形。プレイヤー中心で流れる）
func _mm_feature(pos: Vector3, size_m: Vector2, c: Color, round := false, rot := 0.0, text := "") -> void:
	var node: Control
	if text != "":
		var lab := Label.new(); lab.text = text
		lab.add_theme_font_size_override("font_size", 13)
		lab.add_theme_color_override("font_color", c)
		lab.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
		lab.add_theme_constant_override("shadow_offset_x", 1); lab.add_theme_constant_override("shadow_offset_y", 1)
		node = lab
	else:
		var pan := Panel.new()
		var sb := StyleBoxFlat.new(); sb.bg_color = c
		if round: sb.set_corner_radius_all(999)
		else: sb.set_corner_radius_all(2)
		pan.add_theme_stylebox_override("panel", sb)
		node = pan
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.add_child(node)
	mm_features.append({"node": node, "pos": pos, "size_m": size_m, "rot": rot, "text": text})

func _build_minimap_terrain() -> void:
	# 森・丘の緑の塊（地形の雰囲気。町と池は避ける）
	var mrng := RandomNumberGenerator.new(); mrng.seed = 424242
	for i in 46:
		var fp := Vector3(mrng.randf_range(-185, 185), 0, mrng.randf_range(-185, 185))
		if _in_safe_town(fp, 6.0): continue
		if Vector2(fp.x - pond_pos.x, fp.z - pond_pos.z).length() < 26.0: continue
		var fs := mrng.randf_range(9.0, 20.0)
		_mm_feature(fp, Vector2(fs, fs * 0.8), Color(0.16, 0.42, 0.20, 0.75), true)
	# Ver57: 起伏の陰影（高い所は明るく・窪地は暗く。地形図でも丘が読める）
	for hx in range(-180, 181, 30):
		for hz in range(-180, 181, 30):
			var th := _terrain_h(float(hx), float(hz))
			if th > 1.1: _mm_feature(Vector3(hx, 0, hz), Vector2(34, 34), Color(0.55, 0.78, 0.38, 0.45), true)
			elif th < -0.7: _mm_feature(Vector3(hx, 0, hz), Vector2(34, 34), Color(0.10, 0.30, 0.16, 0.45), true)
	# 道（村から四方＋星見の里への斜め道）
	_mm_feature(Vector3.ZERO, Vector2(230, 3.4), Color(0.72, 0.62, 0.44))
	_mm_feature(Vector3.ZERO, Vector2(3.4, 230), Color(0.72, 0.62, 0.44))
	_mm_feature(second_town_pos * 0.5, Vector2(128, 3.4), Color(0.72, 0.62, 0.44), false, atan2(second_town_pos.z, second_town_pos.x))
	# 池（砂浜＋水面）
	_mm_feature(pond_pos, Vector2(42, 42), Color(0.85, 0.76, 0.55), true)
	_mm_feature(pond_pos, Vector2(37, 37), Color(0.25, 0.60, 0.95), true)
	# 崖・遺跡・星骸洞・星門・週討伐アリーナ・焚き火・星詠みの碑
	_mm_feature(cliff_pos, Vector2(17, 6), Color(0.55, 0.50, 0.46))
	_mm_feature(ruins_pos, Vector2(16, 16), Color(0.45, 0.55, 0.75), true)
	_mm_feature(portal_pos, Vector2(9, 9), Color(0.62, 0.35, 0.95), true)
	_mm_feature(warp_pos, Vector2(9, 9), Color(0.95, 0.45, 0.40), true)
	_mm_feature(boss_pos, Vector2(52, 52), Color(0.30, 0.20, 0.42), true)
	_mm_feature(camp_pos, Vector2(6, 6), Color(0.95, 0.55, 0.20), true)
	_mm_feature(statue_pos, Vector2(7, 7), Color(0.55, 0.85, 1.0), true)
	# 町（安全地帯の円＋広場＋家）
	for tc in town_centers:
		_mm_feature(tc, Vector2(TOWN_SAFE_R * 2.0, TOWN_SAFE_R * 2.0), Color(0.95, 0.85, 0.45, 0.16), true)
		_mm_feature(tc, Vector2(24, 24), Color(0.78, 0.72, 0.60), true)
		for hi in 6:
			var ha := TAU * hi / 6.0
			_mm_feature(tc + Vector3(cos(ha) * 18.0, 0, sin(ha) * 18.0), Vector2(6, 5), Color(0.85, 0.42, 0.32), false, ha)
	# 地名
	_mm_feature(Vector3(0, 0, 13), Vector2(30, 8), Color(1, 0.95, 0.75), false, 0.0, "村")
	_mm_feature(second_town_pos + Vector3(0, 0, 13), Vector2(44, 8), Color(1, 0.95, 0.75), false, 0.0, "星見の里")
	_mm_feature(pond_pos + Vector3(0, 0, 20), Vector2(20, 8), Color(0.85, 0.95, 1), false, 0.0, "池")
	_mm_feature(portal_pos + Vector3(0, 0, 8), Vector2(40, 8), Color(0.9, 0.8, 1), false, 0.0, "星骸洞")
	_mm_feature(ruins_pos + Vector3(0, 0, 11), Vector2(52, 8), Color(0.85, 0.92, 1), false, 0.0, "観測遺跡")
	_mm_feature(tower_pos, Vector2(8, 8), Color(0.45, 0.65, 1.0), true)  # Ver48: 星見の観測塔
	_mm_feature(tower_pos + Vector3(0, 0, 9), Vector2(40, 8), Color(0.85, 0.92, 1), false, 0.0, "観測塔")

func _update_minimap_terrain() -> void:
	var label_cands: Array = []  # Ver52: 地名は近い順に最大3件・重なるものは隠す
	for f in mm_features:
		var node: Control = f["node"]
		var rel := Vector2(f["pos"].x - player.position.x, f["pos"].z - player.position.z) * 0.9
		var sz: Vector2 = f["size_m"] * 0.9
		if f["text"] != "": sz = Vector2(56, 16)
		node.size = sz
		node.pivot_offset = sz * 0.5
		node.rotation = float(f["rot"])
		node.position = Vector2(100, 100) + rel - sz * 0.5
		if f["text"] != "":
			node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			# Ver51: 地名がミニマップの端で見切れないよう枠内へ寄せる
			node.position.x = clampf(node.position.x, 2.0, 198.0 - sz.x)
			node.position.y = clampf(node.position.y, 2.0, 198.0 - sz.y)
		if f["text"] != "":
			node.visible = false
			if rel.length() < 140.0: label_cands.append([rel.length(), node, Rect2(node.position, sz)])
		else:
			node.visible = not menu_open and not in_dungeon and rel.length() < 190.0
	label_cands.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var shown_rects: Array = []
	for lc in label_cands:
		if shown_rects.size() >= 3: break
		var lrect: Rect2 = lc[2]
		var overlaps := false
		for sr in shown_rects:
			if lrect.grow(2.0).intersects(sr): overlaps = true; break
		if overlaps: continue
		(lc[1] as Control).visible = not menu_open and not in_dungeon
		shown_rects.append(lrect)
	if mm_dungeon_lab: mm_dungeon_lab.visible = in_dungeon and not menu_open

# Ver42: ユーザーアイコン（画像を選んで設定・保存。Web版はブラウザのファイル選択を使う）
func _load_user_icon() -> void:
	user_icon_tex = null
	if FileAccess.file_exists("user://user_icon.png"):
		var img := Image.load_from_file("user://user_icon.png")
		if img and not img.is_empty(): user_icon_tex = ImageTexture.create_from_image(img)
	if not user_icon_tex: user_icon_tex = _cutin_texture(0)

func _set_user_icon_from_image(img: Image) -> void:
	if not img or img.is_empty(): return
	var side := mini(img.get_width(), img.get_height())
	if side <= 0: return
	var cropped := img.get_region(Rect2i((img.get_width() - side) / 2, (img.get_height() - side) / 2, side, side))
	cropped.resize(256, 256, Image.INTERPOLATE_LANCZOS)
	cropped.save_png("user://user_icon.png")
	user_icon_tex = ImageTexture.create_from_image(cropped)
	var small := cropped.duplicate() as Image
	small.resize(128, 128, Image.INTERPOLATE_LANCZOS)
	if small.get_format() != Image.FORMAT_RGB8: small.convert(Image.FORMAT_RGB8)
	var jpg := small.save_jpg_to_buffer(0.82)
	var b64 := Marshalls.raw_to_base64(jpg)
	user_icon_b64 = b64 if b64.length() < 60000 else ""  # Ver46: サーバーセーブ容量（200KB）を超えない範囲だけ
	save_game()
	show_msg("ユーザーアイコンを変更した")
	if menu_open: _refresh_menu()

func _pick_user_icon() -> void:
	if OS.has_feature("web"):
		var js: Variant = Engine.get_singleton("JavaScriptBridge")
		if js:
			web_icon_cb = js.create_callback(_on_web_icon_picked)
			var win: Variant = js.get_interface("window")
			win.godotIconCallback = web_icon_cb
			js.eval("var i=document.createElement('input');i.type='file';i.accept='image/png,image/jpeg';i.onchange=function(){var f=i.files[0];if(!f)return;var r=new FileReader();r.onload=function(){window.godotIconCallback(r.result);};r.readAsDataURL(f);};i.click();")
			return
	if icon_dialog: icon_dialog.popup_centered(Vector2i(900, 560))

func _on_web_icon_picked(args: Array) -> void:
	if args.is_empty(): return
	var data_url := str(args[0])
	var comma := data_url.find(",")
	if comma < 0: return
	var raw := Marshalls.base64_to_raw(data_url.substr(comma + 1))
	var img := Image.new()
	if img.load_png_from_buffer(raw) != OK and img.load_jpg_from_buffer(raw) != OK: return
	_set_user_icon_from_image(img)

func _on_icon_file_selected(path: String) -> void:
	var img := Image.load_from_file(path)
	if img: _set_user_icon_from_image(img)

# Ver42: マルチプレイ（部屋コード方式・最大6人・ホストの世界に集まる。位置/向き/攻撃/チャット同期）
func _mp_log_add(t: String) -> void:
	mp_log = (mp_log + "\n" + t).strip_edges()
	var lines := mp_log.split("\n")
	while lines.size() > 6: lines.remove_at(0)
	mp_log = "\n".join(lines)

func _mp_refresh_page() -> void:
	if menu_open and menu_tab == 6 and not mp_typing: _refresh_menu()

func _mp_connect(room: String, want_host: bool) -> void:
	_mp_clear_ghosts()
	mp_want_host = want_host
	mp_peer = WebSocketPeer.new()
	var err := mp_peer.connect_to_url(MP_URL + "?room=" + room)
	if err != OK:
		mp_state = "idle"; mp_status = "接続に失敗した（通信エラー）"; _mp_refresh_page(); return
	mp_state = "connecting"; mp_expected_close = false
	mp_status = "接続中…"
	_mp_refresh_page()

func _mp_create() -> void:
	mp_retries = 0
	_mp_connect("new", true)

func _mp_join(code: String) -> void:
	var c := code.strip_edges().to_upper()
	if c.length() != 6:
		mp_status = "部屋コードは6文字だよ"; _mp_refresh_page(); return
	mp_retries = 0
	_mp_connect(c, false)

func _mp_leave(msg := "部屋を出た") -> void:
	mp_expected_close = true
	if mp_peer and mp_state != "idle": mp_peer.close()
	mp_state = "idle"; mp_you = -1; mp_host = false; mp_room = ""; mp_members.clear()
	_mp_clear_ghosts()
	mp_status = msg
	_mp_refresh_page()

func _mp_send(obj: Dictionary) -> void:
	if mp_state == "open" and mp_peer: mp_peer.send_text(JSON.stringify(obj))

func _mp_send_event(kind: String) -> void:
	if mp_state == "open": _mp_send({"t": "event", "kind": kind, "data": {"char": party_idx}})

func _mp_clear_ghosts() -> void:
	for gid in mp_ghosts:
		if is_instance_valid(mp_ghosts[gid]["node"]): mp_ghosts[gid]["node"].queue_free()
	mp_ghosts.clear()

func _mp_spawn_ghost(id: int, mname: String, char_idx: int) -> void:
	if id == mp_you or mp_ghosts.has(id): return
	var ci := clampi(char_idx, 0, party.size() - 1)
	var g := Node3D.new(); g.position = player.position + Vector3(2, 0, 2); add_child(g)
	# Ver67: 身長差はモデル構築側（_apply_body_profile）で付くため外側では拡縮しない（二重拡縮防止）
	# Ver67: 他プレイヤーも本モデル（目・口パッチ込み）で表示する
	var body := Node3D.new(); body.position.y = 1.0; g.add_child(body)
	var saved_root2 := build_root; var saved_limbs2 := limb_parts
	build_root = body; limb_parts = {}
	_build_visual(ci); _add_weapon_visual(ci)
	build_root = saved_root2; limb_parts = saved_limbs2
	var scarf := body
	var ring := MeshInstance3D.new(); var rgm := TorusMesh.new(); rgm.inner_radius = 0.55; rgm.outer_radius = 0.68
	ring.mesh = rgm
	var rgmat := mat(Color(0.45, 0.85, 1.0, 0.8)); rgmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = rgmat; ring.position.y = 0.12; g.add_child(ring)
	var lab := Label3D.new(); lab.text = mname; lab.font_size = 72; lab.pixel_size = 0.005
	lab.modulate = Color(0.85, 0.95, 1.0); lab.outline_size = 12; lab.outline_modulate = Color(0.05, 0.1, 0.2)
	lab.position.y = 1.55 + 0.95 * _char_body(ci).y  # Ver67: 名前表示は頭上に保つ
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; g.add_child(lab)  # Ver67: コメントに食われていたbillboard設定を修正
	mp_ghosts[id] = {"node": g, "target": g.position, "rot": 0.0, "anim": "idle", "name": mname, "char": ci, "body": body, "scarf": scarf, "phase": randf() * TAU}

func _mp_poll(delta: float) -> void:
	# 他プレイヤーの補間移動（10Hz受信でも滑らかに）
	for gid in mp_ghosts:
		var gh: Dictionary = mp_ghosts[gid]
		var gn: Node3D = gh["node"]
		if not is_instance_valid(gn): continue
		gn.position = gn.position.lerp(gh["target"], clamp(delta * 10.0, 0.0, 1.0))
		gn.rotation.y = lerp_angle(gn.rotation.y, float(gh["rot"]), clamp(delta * 10.0, 0.0, 1.0))
		var moving: bool = str(gh["anim"]) in ["walk", "dash", "glide"]
		gn.position.y = gh["target"].y + (abs(sin(Time.get_ticks_msec() * 0.008 + float(gh["phase"]))) * 0.12 if moving else 0.0)
	if mp_state == "idle" or not mp_peer: return
	mp_peer.poll()
	var st := mp_peer.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN:
		if mp_state == "connecting":
			mp_state = "open"
			_mp_send({"t": "hello", "name": user_name.left(16), "char": str(party_idx)})
		mp_pos_t += delta
		if mp_pos_t >= 0.2 and player:  # Ver88: 10Hz→5Hz（無料枠を長く使う。受信側補間は維持）
			mp_pos_t = 0.0
			var hs := Vector2(player.velocity.x, player.velocity.z).length()
			var anim := "glide" if gliding else ("dash" if hs > 9.0 else ("walk" if hs > 0.6 else "idle"))
			# Ver88: 停止中（idleで位置・向きがほぼ変わらない）は送信を止める。止まった瞬間の1回だけ送る
			var moved88: bool = player.position.distance_to(mp_last_pos) > 0.05 or absf(angle_difference(player.rotation.y, mp_last_ry)) > 0.05 or anim != mp_last_anim
			if moved88:
				mp_last_pos = player.position; mp_last_ry = player.rotation.y; mp_last_anim = anim
				_mp_send({"t": "pos", "x": player.position.x, "y": player.position.y, "z": player.position.z, "ry": player.rotation.y, "anim": anim})
		while mp_peer.get_available_packet_count() > 0:
			_mp_handle(mp_peer.get_packet().get_string_from_utf8())
	elif st == WebSocketPeer.STATE_CLOSED:
		var was := mp_state
		var expected := mp_expected_close; mp_expected_close = false
		mp_state = "idle"; mp_you = -1; mp_host = false; mp_room = ""; mp_members.clear(); _mp_clear_ghosts()
		if was != "idle" and not expected:
			mp_status = "接続が切れた（もう一度入室してね）"
			_mp_refresh_page()

func _mp_handle(text: String) -> void:
	var msg: Variant = JSON.parse_string(text)
	if typeof(msg) != TYPE_DICTIONARY: return
	match str(msg.get("t", "")):
		"welcome":
			mp_you = int(msg.get("you", -1)); mp_host = bool(msg.get("host", false)); mp_room = str(msg.get("room", ""))
			# 部屋コード衝突でゲストになってしまったら作り直す（最大3回）
			if mp_want_host and not mp_host and mp_retries < 3:
				mp_retries += 1
				if mp_peer: mp_peer.close()
				mp_state = "idle"
				_mp_connect("new", true)
				return
			mp_members.clear(); _mp_clear_ghosts()
			for m in msg.get("members", []):
				var mid := int(m.get("id", -1))
				mp_members[mid] = m
				_mp_spawn_ghost(mid, str(m.get("name", "冒険者")), int(str(m.get("char", "0"))))
			mp_status = "部屋 %s に入った（%s・%d/6人）コードを友達に教えてね" % [mp_room, "ホスト" if mp_host else "ゲスト", mp_members.size()]
			_mp_log_add("部屋 %s に入室" % mp_room)
			show_msg("マルチ：部屋 %s（%s）" % [mp_room, "ホスト" if mp_host else "ゲスト"])
			_mp_refresh_page()
		"join":
			var m2: Dictionary = msg.get("member", {})
			var mid2 := int(m2.get("id", -1))
			mp_members[mid2] = m2
			_mp_spawn_ghost(mid2, str(m2.get("name", "冒険者")), int(str(m2.get("char", "0"))))
			_mp_log_add("%s が入室した" % str(m2.get("name", "冒険者")))
			show_msg("マルチ：%s が入室した" % str(m2.get("name", "冒険者")))
			mp_status = "部屋 %s（%s・%d/6人）" % [mp_room, "ホスト" if mp_host else "ゲスト", mp_members.size()]
			_mp_refresh_page()
		"leave":
			var lid := int(msg.get("id", -1))
			var lname := str(mp_members.get(lid, {}).get("name", "冒険者"))
			mp_members.erase(lid)
			if mp_ghosts.has(lid):
				if is_instance_valid(mp_ghosts[lid]["node"]): mp_ghosts[lid]["node"].queue_free()
				mp_ghosts.erase(lid)
			_mp_log_add("%s が退室した" % lname)
			mp_status = "部屋 %s（%s・%d/6人）" % [mp_room, "ホスト" if mp_host else "ゲスト", mp_members.size()]
			_mp_refresh_page()
		"pos":
			var pid := int(msg.get("id", -1))
			if mp_ghosts.has(pid):
				mp_ghosts[pid]["target"] = Vector3(float(msg.get("x", 0)), float(msg.get("y", 0)), float(msg.get("z", 0)))
				mp_ghosts[pid]["rot"] = float(msg.get("ry", 0))
				mp_ghosts[pid]["anim"] = str(msg.get("anim", "idle"))
		"event":
			var eid := int(msg.get("id", -1))
			var kind := str(msg.get("kind", ""))
			var data: Dictionary = msg.get("data", {})
			if mp_ghosts.has(eid):
				var gh2: Dictionary = mp_ghosts[eid]
				if kind == "char":
					var ci2 := clampi(int(data.get("char", 0)), 0, party.size() - 1)
					gh2["char"] = ci2
					gh2["body"].material_override = mat(party[ci2]["color"])
					gh2["scarf"].material_override = mat(party[ci2]["scarf"])
					_burst(gh2["node"].position + Vector3(0, 1.0, 0), ELEM_COLORS.get(party[ci2]["element"], Color(1, 1, 1)), 20)
				elif kind in ["attack", "skill"]:
					var ci3 := int(gh2.get("char", 0))
					_burst(gh2["node"].position + Vector3(0, 1.0, 0), ELEM_COLORS.get(party[ci3]["element"], Color(1, 1, 1)), 26 if kind == "skill" else 14)
		"chat":
			var cid := int(msg.get("id", -1))
			var cname := str(mp_members.get(cid, {}).get("name", "冒険者"))
			_mp_log_add("%s：%s" % [cname, str(msg.get("text", ""))])
			show_msg("%s：%s" % [cname, str(msg.get("text", ""))])
			_mp_refresh_page()
		"host_left":
			_mp_log_add("ホストが退室したので部屋は終了")
			_mp_leave("ホストが退室したので部屋は終了した")
		"error":
			if str(msg.get("code", "")) == "room_full":
				_mp_leave("部屋が満員だよ（最大6人）")

# Ver43: カーソル表示状態の保証。メニュー／配置モード中は必ず表示、通常時はキャプチャ。
# ホイール等の操作で状態がずれても、毎フレームここで正しい状態へ戻す。
func _sync_mouse_mode() -> void:
	var want := Input.MOUSE_MODE_VISIBLE if (menu_open or drag_mode) else Input.MOUSE_MODE_CAPTURED
	if Input.mouse_mode != want: Input.mouse_mode = want


# Ver91: A/B配置の判定。GodotのJOY_BUTTON_A/BはXbox配置（下=A・右=B）基準のため、
# Nintendo配置（右=A・下=B）では物理AがJOY_BUTTON_Bになり「Aが戻る」になってしまう。
# 自動判定（機種名）＋設定での手動切替で、どちらの配置でもA決定・B戻るにする

# Ver91: 標準ui_accept/ui_cancelのjoypad割り当て（Xbox配置固定）を外し、決定/戻るは配置判定した自前処理に一本化する
# （入れ替え時に「戻る」ボタンでボタンが押されてしまう二重動作を防ぐ。キーボードのEnter/Escは残す）
func _pad_neutralize_ui_actions() -> void:
	for act in ["ui_accept", "ui_cancel"]:
		if not InputMap.has_action(act): continue
		for ev in InputMap.action_get_events(act):
			if ev is InputEventJoypadButton: InputMap.action_erase_event(act, ev)
func _pad_swapped() -> bool:
	if opt_pad_swap == 1: return true
	if opt_pad_swap == 0: return false
	var pads := Input.get_connected_joypads()
	if pads.is_empty(): return false
	var n := Input.get_joy_name(pads[0]).to_lower()
	return n.contains("nintendo") or n.contains("switch") or n.contains("joy-con") or n.contains("joycon")
func _pad_decide_btn() -> int:
	return JOY_BUTTON_B if _pad_swapped() else JOY_BUTTON_A
func _pad_back_btn() -> int:
	return JOY_BUTTON_A if _pad_swapped() else JOY_BUTTON_B

# Ver92: キーコンフィグ。各アクションにパッドボタンとキーボードキーを割り当てられる。
# 初期値の決定/戻る/ジャンプ/調べるはA/B入れ替え設定（Ver91）に追従し、
# ユーザーが割り当て直した項目はそのボタンで固定される。
# 重複割り当ては、同じ場面（メニュー/フィールド）で競合する相手と入れ替える。
func _kb_defs() -> Array:
	return [
		["decide", "決定", "menu", "decide", KEY_ENTER],
		["back", "戻る", "menu", "back", KEY_ESCAPE],
		["tab_prev", "タブ前へ", "menu", JOY_BUTTON_LEFT_SHOULDER, 0],
		["tab_next", "タブ次へ", "menu", JOY_BUTTON_RIGHT_SHOULDER, 0],
		["menu", "メニュー開閉", "both", JOY_BUTTON_START, KEY_M],
		["jump", "ジャンプ/滑空", "field", "decide", KEY_SPACE],
		["attack", "攻撃", "field", JOY_BUTTON_X, KEY_X],
		["skill", "スキル", "field", JOY_BUTTON_Y, KEY_F],
		["interact", "調べる", "field", "back", KEY_E],
		["switch", "キャラ交代", "field", JOY_BUTTON_LEFT_SHOULDER, KEY_Q],
		["dash", "ダッシュ", "field", JOY_BUTTON_RIGHT_SHOULDER, KEY_SHIFT],
		["heal", "回復", "field", JOY_BUTTON_DPAD_UP, KEY_R],
		["save", "セーブ", "field", -1, KEY_F5],
		["fullscreen", "全画面", "both", -1, KEY_F11],
	]
func _kb_def(id: String) -> Array:
	for d in _kb_defs():
		if d[0] == id: return d
	return []
func _kb_default_pad(d: Array) -> int:
	if d[3] is String: return _pad_decide_btn() if d[3] == "decide" else _pad_back_btn()
	return int(d[3])
func _kb_pad(id: String) -> int:
	var v = opt_keybinds.get(id, null)
	if v is Array and v.size() >= 1: return int(v[0])
	return _kb_default_pad(_kb_def(id))
func _kb_key(id: String) -> int:
	var v = opt_keybinds.get(id, null)
	if v is Array and v.size() >= 2: return int(v[1])
	return int(_kb_def(id)[4])
func _kb_pad_name(btn: int) -> String:
	if btn < 0: return "なし"
	var names := ["A（下）", "B（右）", "X（左）", "Y（上）", "BACK", "GUIDE", "START", "L3", "R3", "LB", "RB", "十字上", "十字下", "十字左", "十字右", "共有", "パドル1", "パドル2", "パドル3", "パドル4", "タッチパッド"]
	return names[btn] if btn < names.size() else "ボタン%d" % btn
func _kb_key_name(key: int) -> String:
	return "なし" if key == 0 else OS.get_keycode_string(key)
func _kb_groups_overlap(a: String, b: String) -> bool:
	return a == "both" or b == "both" or a == b
func _kb_assign(id: String, pad_btn: int, key_code: int) -> void:
	# pad_btn>=0 ならパッド、key_code>0 ならキーの割り当て。競合相手とは入れ替える
	var d := _kb_def(id)
	var old_pad := _kb_pad(id); var old_key := _kb_key(id)
	var swapped_with := ""
	for od in _kb_defs():
		if od[0] == id: continue
		if not _kb_groups_overlap(str(d[2]), str(od[2])): continue
		if pad_btn >= 0 and _kb_pad(str(od[0])) == pad_btn:
			opt_keybinds[od[0]] = [old_pad, _kb_key(str(od[0]))]; swapped_with = str(od[1]); break
		if key_code > 0 and _kb_key(str(od[0])) == key_code:
			opt_keybinds[od[0]] = [_kb_pad(str(od[0])), old_key]; swapped_with = str(od[1]); break
	if pad_btn >= 0: opt_keybinds[id] = [pad_btn, old_key]
	else: opt_keybinds[id] = [old_pad, key_code]
	kb_msg = "%s を %s にした" % [d[1], _kb_pad_name(pad_btn) if pad_btn >= 0 else _kb_key_name(key_code)]
	if swapped_with != "": kb_msg += "（%s と入れ替え）" % swapped_with
	save_game()
func _kb_start_wait(id: String) -> void:
	kb_wait_action = id
	kb_msg = "「%s」：割り当てたいボタンかキーを押して（Esc / BACKでキャンセル）" % _kb_def(id)[1]
	_refresh_menu()
# Ver92: 入力待ち中はGUIより先に捕捉する（決定キー等がボタン操作に化けないように）
func _input(event: InputEvent) -> void:
	if kb_wait_action == "": return
	if event is InputEventJoypadButton and event.pressed:
		get_viewport().set_input_as_handled()
		if event.button_index == JOY_BUTTON_BACK:
			kb_msg = "キャンセルした"
		else:
			_kb_assign(kb_wait_action, event.button_index, 0)
		kb_wait_action = ""; _refresh_menu()
	elif event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		if event.keycode == KEY_ESCAPE:
			kb_msg = "キャンセルした"
		else:
			_kb_assign(kb_wait_action, -1, event.keycode)
		kb_wait_action = ""; _refresh_menu()
	elif event is InputEventMouseButton and event.pressed:
		kb_wait_action = ""; kb_msg = "キャンセルした"; _refresh_menu()

# Ver92: キーコンフィグ画面（設定の子画面、menu_tab=13）
func _refresh_keyconfig() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "キーコンフィグ"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "設定へ"
	back_b.position = Vector2(560, 14); back_b.size = Vector2(216, 50)
	back_b.add_theme_font_size_override("font_size", 22)
	back_b.pressed.connect(func(): kb_wait_action = ""; menu_tab = 7; _refresh_menu())
	menu_panel.add_child(back_b)
	var note := Label.new()
	note.text = "項目を選んでボタンかキーを押してね。重複は入れ替え。決定/戻るの初期値はA/B設定に追従。"
	note.position = Vector2(24, 62); note.size = Vector2(752, 28); note.clip_text = true
	note.add_theme_font_size_override("font_size", 16)
	note.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	menu_panel.add_child(note)
	var defs := _kb_defs()
	for i in defs.size():
		var d: Array = defs[i]
		var col := i / 7; var row := i % 7
		var x := 24 + col * 392; var y := 100 + row * 56
		var lab := Label.new(); lab.text = str(d[1])
		lab.position = Vector2(x, y + 8); lab.size = Vector2(118, 36); lab.clip_text = true
		lab.add_theme_font_size_override("font_size", 18)
		menu_panel.add_child(lab)
		var waiting: bool = kb_wait_action == str(d[0])
		var pb := Button.new()
		pb.text = "押してください…" if waiting else _kb_pad_name(_kb_pad(str(d[0])))
		pb.position = Vector2(x + 122, y); pb.size = Vector2(128, 46); pb.clip_text = true
		pb.add_theme_font_size_override("font_size", 17)
		var aid: String = str(d[0])
		pb.pressed.connect(func(): _kb_start_wait(aid))
		menu_panel.add_child(pb)
		var kb := Button.new()
		kb.text = "押してください…" if waiting else _kb_key_name(_kb_key(str(d[0])))
		kb.position = Vector2(x + 256, y); kb.size = Vector2(112, 46); kb.clip_text = true
		kb.add_theme_font_size_override("font_size", 17)
		kb.pressed.connect(func(): _kb_start_wait(aid))
		menu_panel.add_child(kb)
	var msg := Label.new(); msg.text = kb_msg
	msg.position = Vector2(24, 500); msg.size = Vector2(752, 30); msg.clip_text = true
	msg.add_theme_font_size_override("font_size", 19)
	msg.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	menu_panel.add_child(msg)
	var reset_b := Button.new(); reset_b.text = "デフォルトに戻す"
	reset_b.position = Vector2(24, 534); reset_b.size = Vector2(240, 52)
	reset_b.add_theme_font_size_override("font_size", 20)
	reset_b.pressed.connect(func(): opt_keybinds = {}; kb_wait_action = ""; kb_msg = "デフォルトに戻した"; save_game(); _refresh_menu())
	menu_panel.add_child(reset_b)
	var drag_b := Button.new(); drag_b.text = "タッチボタン配置変更"
	drag_b.position = Vector2(280, 534); drag_b.size = Vector2(280, 52)
	drag_b.add_theme_font_size_override("font_size", 20)
	drag_b.pressed.connect(func(): kb_wait_action = ""; toggle_menu(); _set_drag_mode(true))
	menu_panel.add_child(drag_b)
	_style_menu_cards()

# Ver89: コントローラーでフィールド以外も全て操作できるようにする
# 十字キー（標準ui_*）＋左スティックでフォーカス移動、A決定、B戻る、LB/RBタブ切替、右スティックでスクロール
func _pad_collect(root: Node, out: Array) -> void:
	for ch in root.get_children():
		if ch is Control:
			var c: Control = ch
			if c.is_visible_in_tree() and not c.is_queued_for_deletion() and c.focus_mode != Control.FOCUS_NONE:
				if c is Button and not (c as Button).disabled: out.append(c)
				elif c is LineEdit and (c as LineEdit).editable: out.append(c)
		_pad_collect(ch, out)

func _pad_focus_style(c: Control) -> void:
	var cur: StyleBox = c.get_theme_stylebox("focus")
	if cur is StyleBoxFlat and (cur as StyleBoxFlat).border_color == Color(1.0, 0.82, 0.20) and (cur as StyleBoxFlat).border_width_left >= 4: return
	var sb := StyleBoxFlat.new()
	sb.draw_center = false
	sb.border_color = Color(1.0, 0.82, 0.20)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(12)
	sb.expand_margin_left = 3; sb.expand_margin_right = 3
	sb.expand_margin_top = 3; sb.expand_margin_bottom = 3
	c.add_theme_stylebox_override("focus", sb)

func _pad_scroll_follow(c: Control) -> void:
	var n: Node = c.get_parent()
	while n:
		if n is ScrollContainer:
			(n as ScrollContainer).ensure_control_visible(c)
			return
		n = n.get_parent()

func _pad_ensure_focus() -> void:
	if not menu_open or not is_instance_valid(menu_panel): return
	var items: Array = []
	_pad_collect(menu_panel, items)
	if items.is_empty(): return
	for c in items: _pad_focus_style(c)
	var owner := get_viewport().gui_get_focus_owner()
	if relic_confirm_kind != "" and owner and not (owner.has_meta("relic_confirm_yes85") or owner.has_meta("relic_confirm_no85")):
		owner = null  # Ver89: 確認ダイアログ表示中はフォーカスをダイアログ内へ移す
	if owner and is_instance_valid(owner) and not owner.is_queued_for_deletion() and owner.is_visible_in_tree() and menu_panel.is_ancestor_of(owner):
		if owner is Button: pad_last_text = (owner as Button).text
		pad_last_pos = owner.global_position
		if owner != pad_prev_owner:
			pad_prev_owner = owner
			_pad_scroll_follow(owner)
		return
	# フォーカスが無い／画面再構築で消えた場合は復元する（確認ダイアログは安全側の「やめる」）
	var target: Control = null
	if relic_confirm_kind != "":
		for c in items:
			if c.has_meta("relic_confirm_no85"): target = c; break
	if not target and pad_last_text != "":
		var best_d := 1e9
		for c in items:
			if c is Button and (c as Button).text == pad_last_text:
				var d: float = c.global_position.distance_to(pad_last_pos)
				if d < best_d: best_d = d; target = c
	if not target:
		var cands: Array = []
		for c in items:
			if c is Button and (c as Button).text.strip_edges() != "": cands.append(c)
		if cands.is_empty(): cands = items
		cands.sort_custom(func(a, b): return a.global_position.y < b.global_position.y - 4.0 or (absf(a.global_position.y - b.global_position.y) <= 4.0 and a.global_position.x < b.global_position.x))
		target = cands[0]
	if target:
		target.grab_focus()
		pad_prev_owner = target
		if target is Button: pad_last_text = (target as Button).text
		pad_last_pos = target.global_position
		_pad_scroll_follow(target)

func _pad_move(dir: Vector2i) -> void:
	var owner := get_viewport().gui_get_focus_owner()
	if not owner or not is_instance_valid(owner) or not menu_panel.is_ancestor_of(owner):
		_pad_ensure_focus(); return
	var items: Array = []
	_pad_collect(menu_panel, items)
	var oc: Vector2 = owner.global_position + owner.size * 0.5
	var best: Control = null
	var best_score := 1e18
	for c in items:
		if c == owner: continue
		var cc: Vector2 = c.global_position + c.size * 0.5
		var d: Vector2 = cc - oc
		var primary: float = d.x * dir.x + d.y * dir.y
		if primary < 8.0: continue
		var perp: float = absf(d.y) if dir.x != 0 else absf(d.x)
		var score: float = primary + perp * 2.5
		if score < best_score: best_score = score; best = c
	if best:
		best.grab_focus()
		pad_prev_owner = best
		if best is Button: pad_last_text = (best as Button).text
		pad_last_pos = best.global_position
		_pad_scroll_follow(best)
		_play_se(660.0, 0.05, 0.07)

func _pad_poll(delta: float) -> void:
	if not menu_open: return
	if kb_wait_action != "": return  # Ver92: 入力待ち中はフォーカスを動かさない
	pad_style_t -= delta
	if pad_style_t <= 0.0:
		pad_style_t = 0.2
		_pad_ensure_focus()
	var pads := Input.get_connected_joypads()
	if pads.is_empty(): return
	var pad: int = pads[0]
	var ax := Input.get_joy_axis(pad, JOY_AXIS_LEFT_X)
	var ay := Input.get_joy_axis(pad, JOY_AXIS_LEFT_Y)
	var dir := Vector2i.ZERO
	if absf(ax) > 0.55 or absf(ay) > 0.55:
		dir = Vector2i(signi(int(ax * 10.0)), 0) if absf(ax) >= absf(ay) else Vector2i(0, signi(int(ay * 10.0)))
	if dir == Vector2i.ZERO:
		pad_nav_dir = Vector2i.ZERO; pad_nav_t = 0.0
	elif dir != pad_nav_dir:
		pad_nav_dir = dir; pad_nav_t = 0.38
		_pad_move(dir)
	else:
		pad_nav_t -= delta
		if pad_nav_t <= 0.0:
			pad_nav_t = 0.14
			_pad_move(dir)
	# 右スティックで一覧スクロール（フォーカスのあるスクロール、無ければ画面内の最初）
	var ry := Input.get_joy_axis(pad, JOY_AXIS_RIGHT_Y)
	if absf(ry) > 0.25:
		var sc: ScrollContainer = null
		var owner := get_viewport().gui_get_focus_owner()
		var n: Node = owner.get_parent() if owner else null
		while n and not sc:
			if n is ScrollContainer: sc = n
			n = n.get_parent()
		if not sc:
			var stack: Array = [menu_panel]
			while not stack.is_empty() and not sc:
				var cur: Node = stack.pop_back()
				if cur is ScrollContainer and (cur as Control).is_visible_in_tree(): sc = cur
				for ch in cur.get_children(): stack.append(ch)
		if sc: sc.scroll_vertical += int(ry * delta * 720.0)

func _pad_back() -> void:
	if relic_confirm_kind != "":
		var items: Array = []
		_pad_collect(menu_panel, items)
		for c in items:
			if c.has_meta("relic_confirm_no85"):
				(c as Button).pressed.emit(); return
	var owner := get_viewport().gui_get_focus_owner()
	if owner is LineEdit:
		owner.release_focus()
		pad_last_text = ""
		_pad_ensure_focus()
		return
	if menu_tab == 13:  # Ver92: キーコンフィグからは設定へ戻る
		kb_wait_action = ""; menu_tab = 7; _refresh_menu()
	elif menu_tab != 0:
		menu_tab = 0; _refresh_menu()
	else:
		toggle_menu()

func _pad_cycle_tab(step: int) -> void:
	var order := [0, 4, 1, 3, 2, 5, 6, 8, 7, 10, 11, 12, 9]
	var idx := order.find(menu_tab)
	if idx < 0: idx = order.find(7) if menu_tab == 13 else 0  # Ver92
	menu_tab = order[(idx + step + order.size()) % order.size()]
	quest_focus_event = false
	pad_last_text = ""
	_refresh_menu()
	_pad_ensure_focus()

func toggle_menu() -> void:
	menu_open = not menu_open
	if menu_open: menu_tab = 0  # Ver42: メニューはカードグリッドから開く
	if menu_tween and menu_tween.is_valid(): menu_tween.kill()
	# Ver36: メニュー中はHUD等を隠し、閉じる時もフェードアウトで滑らかに
	for hn in hud_nodes:
		if not is_instance_valid(hn): continue
		var show_hn: bool = (not menu_open) and (touch_ui_shown or not (hn in touch_buttons.values() or hn == joy_base or hn == joy_knob))
		# Ver39: 条件付き表示のHUDは、メニューを閉じても条件を満たす時だけ戻す
		if hn == boss_bar or hn == boss_bar_bg: show_hn = show_hn and boss_active
		elif hn == combo_bar: show_hn = show_hn and combo >= 3 and combo_t > 0.0
		elif hn == msg_bg or hn == msg_label or hn == speaker_label: show_hn = show_hn and msg_t > 0.0
		elif hn == minimap or hn == mm_arrow or hn == mm_north_lab: show_hn = show_hn and opt_minimap  # Ver43
		hn.visible = show_hn
	for d2 in mm_dots:
		if is_instance_valid(d2): d2.visible = not menu_open and opt_minimap
	for mf in mm_features:
		if is_instance_valid(mf["node"]): mf["node"].visible = not menu_open and opt_minimap
	if menu_dim:
		menu_dim.visible = true
		var dim_tw := create_tween()
		dim_tw.tween_property(menu_dim, "color:a", 0.55 if menu_open else 0.0, 0.18)
		if not menu_open: dim_tw.tween_callback(func(): if not menu_open: menu_dim.visible = false)
	if menu_open:
		menu_panel.visible = true; menu_panel.move_to_front()
		menu_panel.modulate.a = 0.0; menu_panel.position.y = 84.0
		menu_tween = create_tween(); menu_tween.set_parallel(true)
		menu_tween.tween_property(menu_panel, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		menu_tween.tween_property(menu_panel, "position:y", 60.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		menu_tween = create_tween(); menu_tween.set_parallel(true)
		menu_tween.tween_property(menu_panel, "modulate:a", 0.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		menu_tween.tween_property(menu_panel, "position:y", 84.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		menu_tween.chain().tween_callback(func(): if not menu_open: menu_panel.visible = false)
	_sync_mouse_mode()
	if menu_open:
		_refresh_menu()
		pad_last_text = ""
		call_deferred("_pad_ensure_focus")  # Ver89

# Ver46: 無限凸（ミスクロの看板。重ねるほど伸び続けるが、6凸目以降は逓減して序盤バランスを守る）
func _weapon_eff_atk(w: Dictionary) -> float:
	var n: int = max(int(owned_weapons.get(w["id"], 1)) - 1, 0)
	return w["atk"] * (1.0 + 0.1 * min(n, 5) + 0.05 * max(n - 5, 0))

func _costume_eff_bonus(c: Dictionary) -> float:
	var n: int = max(int(owned_costumes.get(c["id"], 1)) - 1, 0)
	return c["bonus"] + 0.03 * min(n, 5) + 0.015 * max(n - 5, 0)

# Ver46: 衣装の使い分け効果（単なる上位互換にせず、キャラごとに得意分野が違う）
# 戻り値 [種類, 値, 表示文]。値はレアリティで決まる
func _costume_effect(c: Dictionary) -> Array:
	var kinds := ["crit", "skill", "speed", "guard", "crit", "cd", "heal"]
	var labels := {"crit": "会心率", "skill": "スキル威力", "speed": "移動速度", "guard": "被ダメージ軽減", "cd": "スキル再使用短縮", "heal": "回復量"}
	var vals := {"UR": 0.25, "SSR": 0.18, "SR": 0.12, "R": 0.07}
	var kind: String = kinds[int(c["char"]) % 7]
	var v: float = vals.get(c["rare"], 0.07)
	return [kind, v, "%s+%d%%" % [labels[kind], int(round(v * 100.0))]]

func _equipped_costume(i: int) -> Dictionary:
	for c in COSTUMES:
		if c["id"] == equip_costume[i]: return c
	return {}

func _costume_effect_value(i: int, kind: String) -> float:
	var c := _equipped_costume(i)
	if c.is_empty(): return 0.0
	var eff := _costume_effect(c)
	return float(eff[1]) if eff[0] == kind else 0.0

# Ver26: 武器は1人1本。所持数を超えた同時装備（旧セーブの全員共有）を外す。変更があればtrue
func _sanitize_weapon_equips() -> bool:
	var order: Array = [party_idx]
	for i in active_party:
		if not order.has(i): order.append(i)
	for i in 7:
		if not order.has(i): order.append(i)
	var used := {}
	var changed := false
	for i in order:
		var wid: String = equip_weapon[i]
		if wid == "": continue
		var have := int(owned_weapons.get(wid, 0))
		if int(used.get(wid, 0)) < have:
			used[wid] = int(used.get(wid, 0)) + 1
		else:
			equip_weapon[i] = ""; changed = true
	return changed

# Ver26: 生成音SE（外部ファイルなし。サイン波＋倍音の減衰音をキャッシュ）
func _play_se(freq: float, dur: float, vol := 0.22) -> void:
	var key := "%d_%d" % [int(freq), int(dur * 1000.0)]
	if not se_cache.has(key):
		var rate := 22050
		var n := int(rate * dur)
		var data := PackedByteArray(); data.resize(n * 2)
		for i in n:
			var t := float(i) / rate
			var env := minf(t / 0.012, 1.0) * exp(-3.2 * t / dur)
			var v := (sin(TAU * freq * t) * 0.8 + sin(TAU * freq * 2.0 * t) * 0.25) * env
			data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000.0))
		var stream := AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = rate; stream.stereo = false; stream.data = data
		se_cache[key] = stream
	var player := AudioStreamPlayer.new()
	player.stream = se_cache[key]
	player.volume_db = linear_to_db(maxf(vol * [0.35, 1.0, 1.6][clampi(se_vol_idx, 0, 2)], 0.001))  # Ver43: SE音量オプション
	add_child(player); player.play()
	player.finished.connect(player.queue_free)

func char_atk(i: int) -> float:
	var g: Dictionary = growth[i]
	var arti_atk := 0.0  # Ver76: 旧・部位強化Lvの攻撃加算は遺物個体のステータスへ移行（artiは互換保存のみ）
	var wbase := 5.0
	for w in WEAPONS:
		if w["id"] == equip_weapon[i]: wbase = _weapon_eff_atk(w)
	var cbonus := 0.0
	for c in COSTUMES:
		if c["id"] == equip_costume[i]: cbonus = _costume_eff_bonus(c)
	var rst := _relic_stats(i)
	var atk_pct := float(rst["atk"]) + (10.0 * echo_stacks if i == party_idx else 0.0)  # 残響4セットのスタック
	var life_atk := 0.0
	if _relic_set_counts(i)[1] >= 4: life_atk = max_hp * (1.0 + float(rst["hp"]) / 100.0) * 0.03  # 生命の星核4セット
	return (party[i]["atk"] * (1.0 + (g["lv"] - 1) * 0.06) + wbase + g["wlv"] * 1.2 + arti_atk) * (1.0 + (g["talent"][0] - 1) * 0.08) * (1.0 + cbonus) * (1.0 + atk_pct / 100.0) + life_atk

# Ver84: スクロール／グリッド内のカードにもメニューカードと同じ見た目を付ける
func _style_card_button(b: Button, sel: bool, accent: Color) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.16, 0.20, 0.42, 0.98) if state == "hover" else (Color(0.24, 0.22, 0.45, 0.98) if sel else Color(0.11, 0.14, 0.32, 0.98))
		sb.border_color = accent
		sb.set_border_width_all(3 if sel else 2)
		sb.set_corner_radius_all(12)
		sb.content_margin_left = 8; sb.content_margin_right = 8
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_color_override("font_color", Color(1, 0.95, 0.85) if sel else Color(0.92, 0.96, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))

# Ver35: メニュー項目は全てメニューカードでまとめる（見慣れたレイアウト＋カードの色・枠で差別化。公式素材不使用）
func _style_menu_cards() -> void:
	for ch in menu_panel.get_children():
		if not (ch is Button): continue
		var b: Button = ch
		var sel: bool = b.text.begins_with("▶") or "編成中" in b.text or "装備中" in b.text or (b.has_meta("selected") and bool(b.get_meta("selected")))
		var accent: Color = b.get_meta("accent") if b.has_meta("accent") else (Color(1.0, 0.82, 0.35) if sel else Color(0.45, 0.65, 1.0))  # Ver42: カードごとの色で差別化
		for state in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0.16, 0.20, 0.42, 0.98) if state == "hover" else (Color(0.24, 0.22, 0.45, 0.98) if sel else Color(0.11, 0.14, 0.32, 0.98))
			sb.border_color = accent
			sb.set_border_width_all(3 if sel else 2)
			sb.set_corner_radius_all(12)
			sb.content_margin_left = 6 if b.has_meta("accent") else 14; sb.content_margin_right = 6 if b.has_meta("accent") else 14
			b.add_theme_stylebox_override(state, sb)
		b.add_theme_color_override("font_color", Color(1, 0.95, 0.85) if sel else Color(0.92, 0.96, 1.0))
		b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
		# Ver39: カードに触れると僅かに浮き上がる（押しやすさの手応え）
		if not b.has_meta("hover_pop"):
			b.set_meta("hover_pop", true)
			b.pivot_offset = b.size * 0.5
			b.mouse_entered.connect(func(): if is_instance_valid(b): create_tween().tween_property(b, "scale", Vector2(1.025, 1.025), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT))
			b.mouse_exited.connect(func(): if is_instance_valid(b): create_tween().tween_property(b, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT))

func _refresh_menu() -> void:
	# Ver84: 装備画面だけ全画面まで拡大し、他画面は従来サイズに戻す
	if menu_tab in [10, 11, 12]:  # Ver88: 装備・Tips・キャラカードは全画面
		if menu_tween and menu_tween.is_valid(): menu_tween.kill()
		menu_panel.modulate.a = 1.0
		menu_panel.position = Vector2(6, 6); menu_panel.size = Vector2(1268, 708)
	else:
		menu_panel.position = Vector2(240, 60); menu_panel.size = Vector2(800, 600)
	if menu_tab == 1: _refresh_growth(); return
	if menu_tab == 2: _refresh_gacha(); return
	if menu_tab == 3: _refresh_items(); return
	if menu_tab == 4: _refresh_party(); return
	if menu_tab == 5: _refresh_quest_event(); return
	if menu_tab == 6: _refresh_multi(); return
	if menu_tab == 7: _refresh_settings(); return
	if menu_tab == 8: _refresh_mailbox(); return
	if menu_tab == 9: _refresh_account(); return
	if menu_tab == 10: _refresh_equip(); return
	if menu_tab == 11: _refresh_tips(); return  # Ver88
	if menu_tab == 12: _refresh_charcard(); return  # Ver88
	if menu_tab == 13: _refresh_keyconfig(); return  # Ver92
	_refresh_menu_home()

# Ver42: メニュー画面（上にユーザー情報、下に全項目のカードグリッド。1段目は編成/キャラ/所持品/ガチャ/イベント/マルチ）
func _refresh_menu_home() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	# ユーザー情報（アイコン・名前・ランク）
	var icon_b := Button.new(); icon_b.position = Vector2(24, 14); icon_b.size = Vector2(76, 76)
	icon_b.icon = user_icon_tex; icon_b.expand_icon = true
	icon_b.tooltip_text = "アイコン画像を変更"
	icon_b.pressed.connect(_pick_user_icon)
	menu_panel.add_child(icon_b)
	var icon_lab := Label.new(); icon_lab.text = "アイコン変更"; icon_lab.position = Vector2(18, 92); icon_lab.size = Vector2(88, 18)
	icon_lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; icon_lab.add_theme_font_size_override("font_size", 13)
	icon_lab.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0)); menu_panel.add_child(icon_lab)
	var name_e := LineEdit.new(); name_e.text = user_name; name_e.max_length = 16
	name_e.position = Vector2(116, 16); name_e.size = Vector2(240, 42)
	name_e.add_theme_font_size_override("font_size", 26)
	name_e.placeholder_text = "ユーザー名"
	var save_name := func():
		var nn := name_e.text.strip_edges()
		if nn != "" and nn != user_name:
			user_name = nn; save_game(); show_msg("ユーザー名を「%s」にした" % user_name)
	name_e.text_submitted.connect(func(_t): save_name.call())
	name_e.focus_exited.connect(save_name)
	menu_panel.add_child(name_e)
	var rank_l := Label.new()
	rank_l.text = "開拓ランク %d　Lv.%d　%s（%s星質）" % [pioneer_rank, level, party[party_idx]["name"], party[party_idx]["element"]]
	rank_l.position = Vector2(116, 64); rank_l.add_theme_font_size_override("font_size", 20)
	rank_l.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45)); menu_panel.add_child(rank_l)
	var stat_l := Label.new()
	stat_l.text = "ジェム %d\n星核 %d/%d　探索 %d%%" % [gems, star_energy, ENERGY_MAX, _explore_pct()]
	stat_l.position = Vector2(560, 18); stat_l.size = Vector2(216, 64)
	stat_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; stat_l.add_theme_font_size_override("font_size", 20)
	menu_panel.add_child(stat_l)
	# カードグリッド 7列×2段（全項目をカードに収納・空きマスなし。Ver44でメール／アカウント追加）
	var mail_sub: String = "未受取%d" % _unclaimed_mail_count() if _unclaimed_mail_count() > 0 else "受取箱"
	var cards := [
		["編成", "3人", 4, Color(0.45, 0.75, 1.0)], ["キャラ", "育成", 1, Color(0.55, 0.95, 0.65)],
		["所持品", "一覧", 3, Color(1.0, 0.80, 0.40)], ["ガチャ", "装備", 2, Color(1.0, 0.55, 0.85)],
		["イベント", "星祭り", 5, Color(1.0, 0.62, 0.40)], ["マルチ", "最大6人", 6, Color(0.45, 0.90, 0.95)],
		["メール", mail_sub, 8, Color(1.0, 0.45, 0.45)],
		["クエスト", "物語", 15, Color(0.75, 0.80, 1.0)], ["設定", "名前", 7, Color(0.80, 0.85, 0.90)],
		["配置", "ボタン", 20, Color(0.65, 0.90, 0.75)], ["装備", "武器・遺物", 10, Color(0.95, 0.75, 0.95)],
		["アカウント", acct_name.substr(0, 5) if acct_name != "" else "ログイン", 9, Color(0.55, 0.85, 1.0)],
		["タイトル", "戻る", 22, Color(0.90, 0.70, 0.55)], ["閉じる", "M／Esc", 23, Color(1.0, 0.85, 0.45)]]
	var card_btns: Array = []
	for ci in cards.size():
		var card: Array = cards[ci]
		var b := Button.new()
		b.text = "%s\n%s" % [card[0], card[1]]
		b.position = Vector2(18 + (ci % 7) * 110, 122 + (ci / 7) * 150); b.size = Vector2(102, 142)  # Ver88: 下段入口の分を詰める
		b.add_theme_font_size_override("font_size", 17)
		b.clip_text = true
		b.set_meta("accent", card[3])
		var act := int(card[2])
		b.pressed.connect(func():
			if act <= 10: quest_focus_event = act == 5; menu_tab = act; _refresh_menu()
			elif act == 15: quest_focus_event = false; menu_tab = 5; _refresh_menu()
			elif act == 20: toggle_menu(); _set_drag_mode(true)
			elif act == 21: _pick_user_icon()
			elif act == 22:
				save_game()
				var t = load("res://title.tscn").instantiate()
				get_tree().root.add_child(t); queue_free()
			elif act == 23: toggle_menu())
		menu_panel.add_child(b); card_btns.append(b)
	# 下段の情報帯（今の目標と記録）
	var info2 := Label.new()
	info2.text = "%s\n%s\n冒険時間 %d:%02d　討伐 %d体　最高コンボ %d" % [_story_text(), _event_text(), int(play_seconds) / 3600, int(play_seconds) / 60 % 60, total_kills, best_combo]
	info2.position = Vector2(26, 428); info2.size = Vector2(748, 84); info2.clip_text = true
	info2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info2.add_theme_font_size_override("font_size", 19)
	info2.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	menu_panel.add_child(info2)
	for ei in 2:  # Ver88: 遊び方・Tips／キャラカードへの入口
		var eb88 := Button.new()
		eb88.text = "遊び方・Tips" if ei == 0 else "キャラカード"
		eb88.position = Vector2(18 + ei * 388, 518); eb88.size = Vector2(380, 62)
		eb88.add_theme_font_size_override("font_size", 24)
		eb88.set_meta("accent", Color(0.55, 0.95, 0.80) if ei == 0 else Color(1.0, 0.82, 0.35))
		eb88.set_meta("home_entry88", ei)
		var etab := 11 if ei == 0 else 12
		eb88.pressed.connect(func(): card_sel = party_idx; menu_tab = etab; _refresh_menu())
		menu_panel.add_child(eb88); card_btns.append(eb88)
	_style_menu_cards()
	# カードが順に浮き上がる（開いた瞬間の手応え・滑らかに）
	for bi in card_btns.size():
		var bb: Button = card_btns[bi]
		bb.modulate.a = 0.0; bb.scale = Vector2(0.92, 0.92)
		var ctw := create_tween(); ctw.set_parallel(true)
		ctw.tween_property(bb, "modulate:a", 1.0, 0.22).set_delay(bi * 0.03)
		ctw.tween_property(bb, "scale", Vector2.ONE, 0.26).set_delay(bi * 0.03).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _menu_back_button() -> void:
	var back_b := Button.new(); back_b.text = "メニューへ"
	back_b.position = Vector2(560, 14); back_b.size = Vector2(216, 50)
	back_b.add_theme_font_size_override("font_size", 22)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)

func _refresh_party() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "編成"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	_menu_back_button()
	var rec := Label.new()  # Ver41: 冒険の記録（タイトル行の空きに置き、カードと被らない）
	rec.text = "冒険時間 %d:%02d　討伐 %d体" % [int(play_seconds) / 3600, int(play_seconds) / 60 % 60, total_kills]
	rec.position = Vector2(300, 20); rec.add_theme_font_size_override("font_size", 20)
	rec.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	menu_panel.add_child(rec)
	var info := Label.new()
	var explore_pct := _explore_pct()  # Ver38: 探索度（星20+宝箱8+りんご15）
	var next_goal: String = "報酬全受取" if explore_claimed >= 4 else "次%d%%" % [25, 50, 75, 100][explore_claimed]
	info.text = "Lv.%d HP %d/%d ジェム %d 星 %d/20 探索%d%%\n星核 %d/%d 薬%d個 週討伐 %s %s" % [level, int(hp), int(eff_max_hp()), gems, star_count, explore_pct, star_energy, ENERGY_MAX, star_potions, "クリア済み" if weekly_cleared_week == week_key() else "未クリア", next_goal]
	info.position = Vector2(24, 56); info.size = Vector2(752, 60); info.clip_text = true
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_theme_font_size_override("font_size", 21)
	menu_panel.add_child(info)
	for i in 3:
		var b := Button.new()
		var c: Dictionary = party[active_party[i]]
		b.text = "%sスロット%d：%s（%s星質・攻撃%d）" % ["▶" if selected_slot == i else "　", i+1, c["name"], c["element"], int(c["atk"])]
		b.position = Vector2(24, 122 + i*54); b.size = Vector2(500, 48)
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
		b2.position = Vector2(24 + (i % 2) * 390, 318 + (i / 2) * 50); b2.size = Vector2(370, 44)
		b2.add_theme_font_size_override("font_size", 22)
		var ci := i
		b2.pressed.connect(func():
			var old: int = active_party[selected_slot]
			var other := active_party.find(ci)
			if other >= 0: active_party[other] = old
			active_party[selected_slot] = ci
			switch_party(active_party[slot_idx]); save_game(); _refresh_menu())
		menu_panel.add_child(b2)
	_style_menu_cards()

# Ver42: クエスト／イベント画面
func _refresh_quest_event() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "イベント" if quest_focus_event else "クエスト"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	_menu_back_button()
	var body := Label.new()
	var goals := [10, 25, 50]
	var nxt: String = "全報酬受取済み" if event_claimed >= goals.size() else "次は%d体でジェム%d＋素材＋星核薬" % [goals[event_claimed], [100, 200, 400][event_claimed]]
	body.text = "メインストーリー\n%s\n\nクエスト\n%s\n%s\n\n今週のイベント「星祭り討伐」\n討伐 %d体（%s）\n報酬：ジェム・育成素材・星核薬\n\n週討伐「かげじい（闇落ち）」：%s\n探索度 %d%%（報酬受取 %d/4段階）" % [
		_story_text(), quest_label.text if quest_label else "", _sub_text(), event_kills, nxt,
		"今週クリア済み" if weekly_cleared_week == week_key() else "未クリア（南東のアリーナで挑戦）",
		_explore_pct(), explore_claimed]
	body.position = Vector2(24, 84); body.size = Vector2(752, 364); body.clip_text = true
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_font_size_override("font_size", 19)  # Ver48: 実績欄と被らないよう本文を圧縮（週討伐・探索度の行まで収める）
	body.add_theme_constant_override("line_spacing", 1)
	body.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	menu_panel.add_child(body)
	# Ver48: 実績（次の目標と受取ボタン。画面下部に収め、本文と被らない）
	var ach_lab := Label.new(); ach_lab.text = _ach_summary_text()
	ach_lab.position = Vector2(24, 452); ach_lab.size = Vector2(752, 80); ach_lab.clip_text = true
	ach_lab.add_theme_font_size_override("font_size", 19)
	ach_lab.add_theme_color_override("font_color", Color(1.0, 0.92, 0.70))
	menu_panel.add_child(ach_lab)
	var ach_n := _ach_claimable().size()
	var ach_b := Button.new()
	ach_b.text = "実績報酬を受け取る（%d件）" % ach_n if ach_n > 0 else "実績報酬（受取可能なし）"
	ach_b.position = Vector2(24, 536); ach_b.size = Vector2(420, 48)
	ach_b.add_theme_font_size_override("font_size", 22); ach_b.disabled = ach_n == 0
	ach_b.pressed.connect(_claim_achievements)
	menu_panel.add_child(ach_b)
	# Ver53: 釣り図鑑（実績ボタンの右側・被らない位置）
	var fish_lab := Label.new(); fish_lab.text = _fish_log_text()
	fish_lab.position = Vector2(460, 524); fish_lab.size = Vector2(316, 62); fish_lab.clip_text = true
	fish_lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fish_lab.add_theme_font_size_override("font_size", 17)
	fish_lab.add_theme_color_override("font_color", Color(0.65, 0.92, 1.0))
	menu_panel.add_child(fish_lab)
	_style_menu_cards()

# Ver42: マルチプレイ画面（部屋作成／コード入室／チャット）
func _refresh_multi() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "マルチプレイ（最大6人・協力）"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	_menu_back_button()
	var st := Label.new(); st.text = mp_status
	st.position = Vector2(24, 70); st.size = Vector2(752, 64); st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.add_theme_font_size_override("font_size", 21)
	st.add_theme_color_override("font_color", Color(0.65, 0.95, 1.0))
	menu_panel.add_child(st)
	var create_b := Button.new(); create_b.text = "部屋を作る（ホスト）"
	create_b.position = Vector2(24, 142); create_b.size = Vector2(300, 56)
	create_b.add_theme_font_size_override("font_size", 22)
	create_b.disabled = mp_state != "idle"
	create_b.pressed.connect(_mp_create)
	menu_panel.add_child(create_b)
	var code_e := LineEdit.new(); code_e.text = mp_code_input; code_e.max_length = 6
	code_e.placeholder_text = "部屋コード6文字"
	code_e.position = Vector2(344, 142); code_e.size = Vector2(220, 56)
	code_e.add_theme_font_size_override("font_size", 24)
	code_e.text_changed.connect(func(t): mp_code_input = t.to_upper())
	code_e.focus_entered.connect(func(): mp_typing = true)
	code_e.focus_exited.connect(func(): mp_typing = false)
	menu_panel.add_child(code_e)
	var join_b := Button.new(); join_b.text = "入室する"
	join_b.position = Vector2(578, 142); join_b.size = Vector2(198, 56)
	join_b.add_theme_font_size_override("font_size", 22)
	join_b.disabled = mp_state != "idle"
	join_b.pressed.connect(func(): _mp_join(mp_code_input))
	menu_panel.add_child(join_b)
	var leave_b := Button.new(); leave_b.text = "部屋を出る"
	leave_b.position = Vector2(24, 212); leave_b.size = Vector2(300, 52)
	leave_b.add_theme_font_size_override("font_size", 22)
	leave_b.disabled = mp_state == "idle"
	leave_b.pressed.connect(func(): _mp_leave())
	menu_panel.add_child(leave_b)
	var mem := Label.new()
	if mp_members.is_empty():
		mem.text = "メンバー：まだいない"
	else:
		var names: Array = []
		for mid in mp_members:
			var m: Dictionary = mp_members[mid]
			names.append("%s%s%s" % [str(m.get("name", "冒険者")), "（ホスト）" if bool(m.get("host", false)) else "", "（自分）" if int(mid) == mp_you else ""])
		mem.text = "メンバー（%d/6人）：%s" % [mp_members.size(), "、".join(names)]
	mem.position = Vector2(344, 212); mem.size = Vector2(432, 52); mem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mem.add_theme_font_size_override("font_size", 19)
	menu_panel.add_child(mem)
	var chat_e := LineEdit.new(); chat_e.text = mp_chat_input; chat_e.max_length = 100
	chat_e.placeholder_text = "チャットを入力"
	chat_e.position = Vector2(24, 282); chat_e.size = Vector2(560, 52)
	chat_e.add_theme_font_size_override("font_size", 21)
	chat_e.text_changed.connect(func(t): mp_chat_input = t)
	chat_e.focus_entered.connect(func(): mp_typing = true)
	chat_e.focus_exited.connect(func(): mp_typing = false)
	var send_chat := func():
		var t := mp_chat_input.strip_edges()
		if t == "" or mp_state != "open": return
		_mp_send({"t": "chat", "text": t.left(100)})
		_mp_log_add("%s：%s" % [user_name, t])
		mp_chat_input = ""
		_refresh_menu()
	chat_e.text_submitted.connect(func(_t): send_chat.call())
	menu_panel.add_child(chat_e)
	var send_b := Button.new(); send_b.text = "送信"
	send_b.position = Vector2(598, 282); send_b.size = Vector2(178, 52)
	send_b.add_theme_font_size_override("font_size", 22)
	send_b.disabled = mp_state != "open"
	send_b.pressed.connect(send_chat)
	menu_panel.add_child(send_b)
	var log_l := Label.new(); log_l.text = mp_log if mp_log != "" else "（チャットと入退室がここに出る）"
	log_l.position = Vector2(24, 348); log_l.size = Vector2(752, 150)
	log_l.add_theme_font_size_override("font_size", 19)
	log_l.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	menu_panel.add_child(log_l)
	var note := Label.new()
	note.text = "ホストの世界に集まる形。位置・向き・攻撃・チャットが同期する。\nホストが退室すると部屋は終了する。コードは知っている人だけに教えてね。"
	note.position = Vector2(24, 508); note.size = Vector2(752, 64)
	note.add_theme_font_size_override("font_size", 17)
	note.add_theme_color_override("font_color", Color(0.75, 0.82, 0.95))
	menu_panel.add_child(note)
	_style_menu_cards()

# Ver43: オプション画面（名前・アイコン・BGM/SE音量・カメラ感度・画質・表示・配置・タイトル）
func _refresh_settings() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "設定"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	_menu_back_button()
	var icon_b := Button.new(); icon_b.position = Vector2(24, 84); icon_b.size = Vector2(96, 96)
	icon_b.icon = user_icon_tex; icon_b.expand_icon = true
	icon_b.pressed.connect(_pick_user_icon)
	menu_panel.add_child(icon_b)
	var icon_lab := Label.new(); icon_lab.text = "ユーザーアイコン（タップで画像変更）"
	icon_lab.position = Vector2(136, 84); icon_lab.add_theme_font_size_override("font_size", 20)
	menu_panel.add_child(icon_lab)
	var name_e := LineEdit.new(); name_e.text = user_name; name_e.max_length = 16
	name_e.position = Vector2(136, 122); name_e.size = Vector2(300, 48)
	name_e.add_theme_font_size_override("font_size", 24)
	name_e.placeholder_text = "ユーザー名"
	var save_name := func():
		var nn := name_e.text.strip_edges()
		if nn != "" and nn != user_name:
			user_name = nn; save_game(); show_msg("ユーザー名を「%s」にした" % user_name)
	name_e.text_submitted.connect(func(_t): save_name.call())
	name_e.focus_exited.connect(save_name)
	menu_panel.add_child(name_e)
	# Ver43: オプション（BGM/SE音量・カメラ感度・画質・表示）。全て保存される
	var opt_rows := [
		["BGM音量", bgm_vol_idx, ["小", "中", "大"], "bgm"],
		["SE音量", se_vol_idx, ["小", "中", "大"], "se"],
		["ボイス音量", voice_vol_idx, ["小", "中", "大"], "voice"],
		["カメラ感度", cam_sens_idx, ["遅い", "標準", "速い"], "sens"],
		["画質", quality_idx, ["軽量", "標準"], "quality"],
	]
	for ri in opt_rows.size():
		var row: Array = opt_rows[ri]
		var lab := Label.new(); lab.text = row[0]
		lab.position = Vector2(24, 178 + ri * 48); lab.add_theme_font_size_override("font_size", 22)
		menu_panel.add_child(lab)
		for i in row[2].size():
			var vb := Button.new(); vb.text = "%s%s" % ["▶" if int(row[1]) == i else "　", row[2][i]]
			vb.position = Vector2(170 + i * 150, 170 + ri * 48); vb.size = Vector2(140, 44)
			vb.add_theme_font_size_override("font_size", 22)
			var vi: int = i; var vkey: String = row[3]
			vb.pressed.connect(func():
				if vkey == "bgm": bgm_vol_idx = vi; _apply_bgm_volume()
				elif vkey == "se": se_vol_idx = vi; _play_se(880.0, 0.18, 0.25)
				elif vkey == "voice": voice_vol_idx = vi; _story_say("stone_pray", "ちびみすと「ボイス音量を変えたよ！」")
				elif vkey == "sens": cam_sens_idx = vi
				elif vkey == "quality": quality_idx = vi; _apply_quality()
				save_game(); _refresh_menu())
			menu_panel.add_child(vb)
	var mm_b := Button.new(); mm_b.text = "ミニマップ：%s" % ("表示" if opt_minimap else "非表示")
	mm_b.position = Vector2(24, 416); mm_b.size = Vector2(240, 52)
	mm_b.add_theme_font_size_override("font_size", 21)
	mm_b.pressed.connect(func(): opt_minimap = not opt_minimap; save_game(); _refresh_menu())
	menu_panel.add_child(mm_b)
	var help_b := Button.new(); help_b.text = "操作案内：%s" % ("表示" if opt_help else "非表示")
	help_b.position = Vector2(280, 416); help_b.size = Vector2(240, 52)
	help_b.add_theme_font_size_override("font_size", 21)
	help_b.pressed.connect(func(): opt_help = not opt_help; save_game(); _refresh_menu())
	menu_panel.add_child(help_b)
	var drag_b := Button.new(); drag_b.text = "タッチボタン配置変更"
	drag_b.position = Vector2(536, 416); drag_b.size = Vector2(240, 52)
	drag_b.add_theme_font_size_override("font_size", 20)
	drag_b.pressed.connect(func(): toggle_menu(); _set_drag_mode(true))
	menu_panel.add_child(drag_b)
	var rc_b := Button.new(); rc_b.text = "遺物の使用確認（雫・強化）：%s" % ("オン" if opt_relic_confirm else "オフ")
	rc_b.position = Vector2(24, 542); rc_b.size = Vector2(372, 46)
	rc_b.add_theme_font_size_override("font_size", 20); rc_b.clip_text = true
	rc_b.set_meta("opt_relic_confirm85", true)
	rc_b.pressed.connect(func(): opt_relic_confirm = not opt_relic_confirm; save_game(); _refresh_menu())
	menu_panel.add_child(rc_b)
	var pad_b := Button.new(); pad_b.text = "コントローラーA/B：%s" % (["自動判定", "そのまま", "入れ替え"][opt_pad_swap + 1])
	pad_b.position = Vector2(412, 542); pad_b.size = Vector2(364, 46)
	pad_b.add_theme_font_size_override("font_size", 20); pad_b.clip_text = true
	pad_b.pressed.connect(func(): opt_pad_swap = (opt_pad_swap + 2) % 3 - 1; save_game(); _refresh_menu())
	menu_panel.add_child(pad_b)
	var title_b := Button.new(); title_b.text = "タイトルに戻る（セーブする）"
	title_b.position = Vector2(24, 482); title_b.size = Vector2(372, 56)
	title_b.add_theme_font_size_override("font_size", 22)
	title_b.pressed.connect(func():
		save_game()
		var t = load("res://title.tscn").instantiate()
		get_tree().root.add_child(t); queue_free())
	menu_panel.add_child(title_b)
	var kb_b := Button.new(); kb_b.text = "キーコンフィグ（ボタン配置も）"  # Ver92
	kb_b.position = Vector2(412, 482); kb_b.size = Vector2(364, 56)
	kb_b.add_theme_font_size_override("font_size", 21); kb_b.clip_text = true
	kb_b.pressed.connect(func(): kb_msg = ""; menu_tab = 13; _refresh_menu())
	menu_panel.add_child(kb_b)
	var note := Label.new()
	note.text = "設定・ボタン配置・アイコンはサーバーにも保存される。"
	note.position = Vector2(412, 462); note.size = Vector2(364, 20); note.clip_text = true
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))
	menu_panel.add_child(note)
	_style_menu_cards()

# Ver26: アイテム一覧（所持品・素材・装備をメニューで確認）
func _refresh_items() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "所持品"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "メニューへ"
	back_b.position = Vector2(560, 14); back_b.size = Vector2(216, 50)
	back_b.add_theme_font_size_override("font_size", 22)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)
	var head := Label.new()
	head.text = "ジェム %d　星核エネルギー %d/%d　星核薬 %d個\n星図の頁 %d　星核鉱 %d　虹の欠片 %d　星脈の書 %d\nりんご %d　焼きりんご %d　星のかけら %d/20" % [gems, star_energy, ENERGY_MAX, star_potions, mats["book"], mats["ore"], mats["shard"], mats["talent"], apples, meals, star_count]
	head.position = Vector2(24, 64); head.size = Vector2(752, 84); head.clip_text = true
	head.add_theme_font_size_override("font_size", 20)
	menu_panel.add_child(head)
	var rec := Label.new()
	rec.text = "記録：討伐 %d体　最高コンボ %d　開拓ランク %d　星骸遺物 %d個　星骸粉 %d　雫 %d個" % [total_kills, best_combo, pioneer_rank, relics.size(), relic_dust, relic_shizuku]
	rec.position = Vector2(24, 150); rec.size = Vector2(752, 26); rec.clip_text = true
	# Ver76: アイテム簡易イラスト一覧（素材・星骸粉・雫まで一目で分かる）
	var item_icons := [
		["gem", Color(0.35, 0.85, 1.0), "ジェム%d" % gems], ["energy", Color(1.0, 0.80, 0.30), "星核%d" % star_energy],
		["potion", Color(0.45, 0.90, 0.60), "星核薬%d" % star_potions], ["page", Color(0.85, 0.65, 0.35), "頁%d" % mats["book"]],
		["ore", Color(0.55, 0.75, 1.0), "鉱%d" % mats["ore"]], ["shard", Color(1.0, 0.55, 0.85), "欠片%d" % mats["shard"]],
		["talent", Color(0.70, 0.50, 1.0), "星脈書%d" % mats["talent"]], ["dust", Color(0.80, 0.65, 1.0), "星骸粉%d" % relic_dust],
		["shizuku", Color(0.35, 0.80, 1.0), "雫%d" % relic_shizuku]]
	for ii in item_icons.size():
		var tr := TextureButton.new()
		tr.texture_normal = _icon_tex(item_icons[ii][0], item_icons[ii][1])
		tr.ignore_texture_size = true; tr.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = Vector2(30 + ii * 84, 184); tr.size = Vector2(60, 48)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_panel.add_child(tr)
		var il := Label.new(); il.text = item_icons[ii][2]
		il.position = Vector2(18 + ii * 84, 234); il.size = Vector2(84, 20)
		il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; il.add_theme_font_size_override("font_size", 15)
		menu_panel.add_child(il)
	rec.add_theme_font_size_override("font_size", 19)
	rec.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	menu_panel.add_child(rec)
	var wlines: Array = [""]
	for w in WEAPONS:
		var have := int(owned_weapons.get(w["id"], 0))
		if have <= 0: continue
		var who: Array = []
		for i in 7:
			if equip_weapon[i] == w["id"]: who.append(party[i]["name"])
		wlines.append("%s %s 攻撃%.0f ×%d%s" % [w["rare"], w["name"], _weapon_eff_atk(w), have, "（%d人装備中）" % who.size() if who.size() > 0 else ""])
	if wlines.size() == 1: wlines.append("まだ持っていない")
	var wl := Label.new(); wl.text = "\n".join(wlines)
	wl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	wl.add_theme_font_size_override("font_size", 16)
	wl.custom_minimum_size = Vector2(356, 0)
	var wscroll := ScrollContainer.new()
	wscroll.position = Vector2(24, 262); wscroll.size = Vector2(372, 254)
	wscroll.add_child(wl); menu_panel.add_child(wscroll)
	var clines: Array = [""]
	for c in COSTUMES:
		var have2 := int(owned_costumes.get(c["id"], 0))
		if have2 <= 0: continue
		clines.append("%s %s 攻撃+%.0f%% ×%d%s" % [c["rare"], c["name"], _costume_eff_bonus(c) * 100.0, have2, "（装備中）" if equip_costume[c["char"]] == c["id"] else ""])
	if clines.size() == 1: clines.append("まだ持っていない")
	var cl := Label.new(); cl.text = "\n".join(clines)
	cl.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	cl.add_theme_font_size_override("font_size", 16)
	cl.custom_minimum_size = Vector2(352, 0)
	var cscroll := ScrollContainer.new()
	cscroll.position = Vector2(408, 262); cscroll.size = Vector2(368, 254)
	cscroll.add_child(cl); menu_panel.add_child(cscroll)
	var credit := Label.new()
	credit.text = "フォント: Noto Sans CJK JP（SIL Open Font License 1.1）／草地テクスチャ: Poly Haven（CC0）／ボイス: VOICEVOX:春日部つむぎ／玄野武宏／九州そら／麒ヶ島宗麟／青山龍星／白上虎太郎／櫻歌ミコ／ちび式じい／四国めたん／剣崎雌雄／ずんだもん／雀松朱司"
	credit.position = Vector2(24, 524); credit.size = Vector2(752, 68); credit.clip_text = true
	credit.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY
	credit.text += "\nBGM: A Legend Will Rise / CodeManu・Town Theme RPG / cynicmusic（OpenGameArt・CC0）"
	credit.add_theme_font_size_override("font_size", 15)
	credit.add_theme_color_override("font_color", Color(0.80, 0.86, 1.0))
	menu_panel.add_child(credit)
	_style_menu_cards()


# Ver46: 装備全般画面（武器・衣装・星骸遺物の着替えとレベル上げを1画面で。キャラモデル表示付き）
func _make_char_preview(idx: int, pos: Vector2, size: Vector2) -> SubViewportContainer:
	var cont := SubViewportContainer.new()
	cont.position = pos; cont.size = size; cont.stretch = true
	var vp := SubViewport.new()
	vp.size = Vector2i(int(size.x), int(size.y)); vp.own_world_3d = true
	vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	cont.add_child(vp)
	var root := Node3D.new(); vp.add_child(root)
	var cam2 := Camera3D.new(); cam2.fov = 42.0; vp.add_child(cam2)
	# Ver65: 身長に合わせてカメラ距離を変え、大人は見切れず小さい子も小さすぎない構図に
	var cam_d: float = clampf(4.6 * pow(_char_body(idx).y, 0.7), 3.9, 5.2)
	cam2.look_at_from_position(Vector3(0, 0.35, cam_d), Vector3(0, 0.1, 0))
	var light := DirectionalLight3D.new(); light.rotation_degrees = Vector3(-40, -30, 0); vp.add_child(light)
	var amb := WorldEnvironment.new(); var env2 := Environment.new()
	env2.background_mode = Environment.BG_COLOR; env2.background_color = Color(0.10, 0.13, 0.30)
	env2.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env2.ambient_light_color = Color(0.75, 0.8, 0.95); env2.ambient_light_energy = 0.9
	amb.environment = env2; vp.add_child(amb)
	# 本体モデル構築をプレビュー用rootへ一時的に振り替える（装備中の武器・衣装も反映）
	var saved_root := build_root; var saved_limbs := limb_parts
	build_root = root; limb_parts = {}
	_build_visual(idx); _add_weapon_visual(idx)
	build_root = saved_root; limb_parts = saved_limbs
	root.position.y += 1.1 - 1.2 * _char_body(idx).y  # Ver65: 身長ぶん中心を合わせて枠内に収める
	preview_root = root; root.set_meta("base_y", root.position.y)
	return cont


# Ver76: 遺物UI補助（自動装備はメイン上限を守って部位ごとに高スコア順／雫改造／上限表示）
var relic_decomp_confirm := -1
func _auto_equip_relics(i: int) -> void:
	for slot in 5:
		var cands: Array = []
		for r in relics:
			if int(r["slot"]) == slot and (int(r["owner"]) < 0 or int(r["owner"]) == i): cands.append(r)
		cands.sort_custom(func(a, b): return _relic_score(a) > _relic_score(b))
		for r in cands:
			if _relic_equip(i, int(r["id"])) == "": break

func _relic_caps_text(i: int) -> String:
	var parts: Array = []
	for k in RELIC_STAT_KEYS:
		var n := _relic_main_count(i, k)
		if n > 0: parts.append("%s%d/%d" % [str(RELIC_STATS[k][0]).replace("ダメージ", "ダメ").replace("星核充填効率", "充填効率").replace("星質付着効率", "付着効率"), n, int(RELIC_STATS[k][3])])  # Ver87: 左カラムで切れない短縮表記
	if parts.is_empty(): return "メイン上限 なし"
	var lines87: Array = []
	var li87 := 0
	while li87 < parts.size():
		lines87.append("・".join(parts.slice(li87, li87 + 2)))
		li87 += 2
	return "メイン上限 " + "\n　".join(lines87)  # Ver87: 2件ごとに改行し左カラムで切れないようにする

# Ver85: 遺物強化の実行（使用確認ダイアログを通ってから呼ぶ）
func _relic_upgrade_apply() -> void:
	var r := _relic_by_id(relic_sel_id)
	if r.is_empty() or int(r["lv"]) >= 5: return
	var cost := _relic_upgrade_cost(int(r["lv"]))
	if relic_dust < cost: show_msg("星骸粉が足りない"); return
	relic_dust -= cost; r["lv"] = int(r["lv"]) + 1
	var si := randi() % 4
	r["subs"][si][1] = int(r["subs"][si][1]) + 1
	_play_se(1175.0, 0.35, 0.14)
	show_msg("Lv%dになった！サブ「%s」が伸びた" % [int(r["lv"]), RELIC_STATS[str(r["subs"][si][0])][0]])
	save_game(); _refresh_menu()

func _shizuku_apply(new_main: String, new_sub := "", confirmed := false) -> void:
	var r := _relic_by_id(relic_sel_id)
	if r.is_empty() or relic_shizuku <= 0:
		show_msg("星核再編の雫が足りない"); relic_shizuku_mode = 0; _refresh_menu(); return
	# 装備中なら新しいメインの上限も守る
	if int(r["owner"]) >= 0 and _relic_main_count(int(r["owner"]), new_main, int(r["slot"])) >= int(RELIC_STATS[new_main][3]):
		show_msg("メイン「%s」は上限に達している。先に同じメインの遺物を外してね" % RELIC_STATS[new_main][0])
		relic_shizuku_mode = 0; _refresh_menu(); return
	if opt_relic_confirm and not confirmed:
		relic_confirm_kind = "shizuku"; relic_confirm_main = new_main; relic_confirm_sub = new_sub
		_refresh_menu(); return
	if new_sub != "":
		for sub in r["subs"]:
			if str(sub[0]) == new_main: sub[0] = new_sub
	r["main"] = new_main
	relic_shizuku -= 1
	relic_shizuku_mode = 0; relic_pending_main = ""
	_play_se(1568.0, 0.5, 0.16)
	show_msg("星核再編の雫でメインを「%s」に改造した！（残り%d個）" % [RELIC_STATS[new_main][0], relic_shizuku])
	save_game(); _refresh_menu()

func _refresh_equip() -> void:
	# Ver84: 装備画面を全画面まで拡大（参考プレビュー layout_preview_equip_v1.png 通り）。
	# 左カラム=キャラ／キャラ切替／セット情報／装備中5部位、中央=タブ・絞り込み・所持一覧
	# （遺物は横5列×縦スクロールの大きめカード）、右=詳細ウインドウ専用スペース（一覧を隠さない）。
	# 育成ボタンは詳細ウインドウ側のみに置き、メイン画面の重複ボタンを削除して一覧を広げた。
	for ch in menu_panel.get_children(): ch.queue_free()
	preview_root = null
	var title := Label.new(); title.text = "装備（武器・衣装・星骸遺物）"
	title.position = Vector2(18, 8); title.size = Vector2(470, 40); title.clip_text = true
	title.add_theme_font_size_override("font_size", 27)
	menu_panel.add_child(title)
	var atk_l := Label.new()
	atk_l.text = "攻撃力 %.0f（%s Lv%d）" % [char_atk(equip_sel), party[equip_sel]["element"], growth[equip_sel]["lv"]]
	atk_l.position = Vector2(492, 14); atk_l.size = Vector2(268, 30); atk_l.clip_text = true
	atk_l.add_theme_font_size_override("font_size", 20)
	atk_l.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	menu_panel.add_child(atk_l)
	var back_b := Button.new(); back_b.text = "メニューへ"
	back_b.position = Vector2(768, 8); back_b.size = Vector2(166, 46)
	back_b.add_theme_font_size_override("font_size", 21)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)
	var prev_bg := Panel.new(); prev_bg.position = Vector2(18, 58); prev_bg.size = Vector2(300, 210)
	prev_bg.set_meta("equip_left84", true)
	var pbsb := StyleBoxFlat.new(); pbsb.bg_color = Color(0.10, 0.13, 0.30, 0.95)
	pbsb.border_color = Color(0.45, 0.65, 1.0); pbsb.set_border_width_all(2); pbsb.set_corner_radius_all(12)
	prev_bg.add_theme_stylebox_override("panel", pbsb); prev_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(prev_bg)
	menu_panel.add_child(_make_char_preview(equip_sel, Vector2(58, 62), Vector2(220, 168)))
	var eq_c := _equipped_costume(equip_sel)
	var prev_cap := Label.new()
	prev_cap.text = party[equip_sel]["name"]
	prev_cap.position = Vector2(18, 230); prev_cap.size = Vector2(300, 34)
	prev_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; prev_cap.clip_text = true
	prev_cap.add_theme_font_size_override("font_size", 24)
	prev_cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(prev_cap)
	var char_b := Button.new()
	char_b.text = "キャラ切替（%s）" % ("閉じる" if equip_char_open else "開く")
	char_b.position = Vector2(18, 272); char_b.size = Vector2(300, 42)
	char_b.add_theme_font_size_override("font_size", 20); char_b.clip_text = true
	char_b.pressed.connect(func(): equip_char_open = not equip_char_open; _refresh_menu())
	menu_panel.add_child(char_b)
	for vi in 2:  # Ver88: 武器／衣装の見た目オン・オフ（キャラごと。性能はそのまま）
		var vb := Button.new()
		var shown88: bool = equip_show_weapon[equip_sel] if vi == 0 else equip_show_costume[equip_sel]
		vb.text = "%s：%s" % ["武器" if vi == 0 else "衣装", "表示" if shown88 else "非表示"]
		vb.position = Vector2(18 + vi * 154, 318); vb.size = Vector2(146, 38)
		vb.add_theme_font_size_override("font_size", 15); vb.clip_text = true
		vb.set_meta("equip_show88", vi)
		var vkind := vi
		vb.pressed.connect(func():
			if vkind == 0: equip_show_weapon[equip_sel] = not equip_show_weapon[equip_sel]
			else: equip_show_costume[equip_sel] = not equip_show_costume[equip_sel]
			if equip_sel == party_idx: _build_visual(party_idx); _add_weapon_visual(party_idx)
			save_game(); _refresh_menu())
		menu_panel.add_child(vb)
	var g: Dictionary = growth[equip_sel]
	var wname := "なし"; var wsub := ""
	for w in WEAPONS:
		if w["id"] == equip_weapon[equip_sel]:
			wname = w["name"]; wsub = "%s 攻撃%.0f 共鳴%d・無限凸" % [w["rare"], _weapon_eff_atk(w), int(owned_weapons.get(w["id"], 1))]
	var cname := "なし"; var csub := ""
	if not eq_c.is_empty():
		cname = eq_c["name"]
		csub = "%s 攻撃+%.0f%% 共鳴%d・無限凸" % [eq_c["rare"], _costume_eff_bonus(eq_c) * 100.0, int(owned_costumes.get(eq_c["id"], 1))]
	var set_counts := _relic_set_counts(equip_sel)
	var set_txt := ""
	for si in 4:
		if set_counts[si] > 0: set_txt += "%s%d " % [RELIC_SERIES[si][0], set_counts[si]]
	var sum_bg := Panel.new(); sum_bg.position = Vector2(18, 360); sum_bg.size = Vector2(300, 92)
	var sbsb := StyleBoxFlat.new(); sbsb.bg_color = Color(0.09, 0.12, 0.28, 0.95)
	sbsb.border_color = Color(0.45, 0.65, 1.0); sbsb.set_border_width_all(2); sbsb.set_corner_radius_all(12)
	sum_bg.add_theme_stylebox_override("panel", sbsb); sum_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(sum_bg)
	var sum_l := Label.new()
	var sel_relic := _relic_by_id(relic_sel_id)
	if equip_list_tab == 2:
		sum_l.text = "セット：%s\n%s\n星骸粉%d　雫%d個　所持遺物%d個\n入手：星骸洞3〜5個／ボス" % [set_txt if set_txt != "" else "なし", _relic_caps_text(equip_sel), relic_dust, relic_shizuku, relics.size()]
	else:
		sum_l.text = "武器：%s（%s）\n衣装：%s（%s）\n素材 頁%d 鉱%d 欠片%d\n星骸粉%d 雫%d" % [wname, wsub, cname, csub, mats["book"], mats["ore"], mats["shard"], relic_dust, relic_shizuku]
	sum_l.position = Vector2(30, 364); sum_l.size = Vector2(278, 86)
	sum_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sum_l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY; sum_l.clip_text = true
	sum_l.add_theme_font_size_override("font_size", 12)  # Ver89: 桁数が大きくても枠内に収め下の見出しと重ねない
	sum_l.add_theme_constant_override("line_spacing", 0)
	sum_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(sum_l)
	var eq_head := Label.new(); eq_head.text = "装備中（5部位）合計%.0f・%s" % [_relic_total_score(equip_sel), _relic_total_rank(_relic_total_score(equip_sel))]  # Ver88: 合計スコアとランク
	eq_head.position = Vector2(18, 456); eq_head.size = Vector2(300, 26)
	eq_head.add_theme_font_size_override("font_size", 18)
	eq_head.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
	eq_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(eq_head)
	for slot_i in 5:
		var eq_r: Dictionary = {}
		for r0 in relics:
			if int(r0["owner"]) == equip_sel and int(r0["slot"]) == slot_i: eq_r = r0
		var eb := Button.new()
		if slot_i < 4:
			eb.position = Vector2(18 + (slot_i % 2) * 154, 484 + (slot_i / 2) * 58); eb.size = Vector2(146, 54)
		else:
			eb.position = Vector2(18, 602); eb.size = Vector2(300, 48)
		eb.clip_text = true; eb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		eb.add_theme_font_size_override("font_size", 15)
		if eq_r.is_empty():
			eb.text = "%s：未装備" % RELIC_SLOTS[slot_i]; eb.disabled = true
			eb.add_theme_color_override("font_disabled_color", Color(0.70, 0.78, 0.95))
		else:
			eb.icon = _icon_tex("relic", RELIC_SERIES[int(eq_r["series"])][1], slot_i)
			eb.set_meta("accent", RELIC_SERIES[int(eq_r["series"])][1])
			eb.add_theme_constant_override("icon_max_width", 30)
			eb.set_meta("selected", int(eq_r["id"]) == relic_sel_id)
			eb.text = "%s Lv%d\n%s+%.0f" % [RELIC_SLOTS[slot_i], int(eq_r["lv"]), RELIC_SHORT[str(eq_r["main"])], float(RELIC_STATS[str(eq_r["main"])][1])]
			eb.tooltip_text = _relic_text(eq_r)
			var erid := int(eq_r["id"])
			eb.pressed.connect(func(): equip_list_tab = 2; relic_sel_id = erid; relic_detail_open = true; relic_decomp_confirm = -1; _refresh_menu())
		menu_panel.add_child(eb)
	var lv_actions := [
		["キャラUP・頁1", func():
			if g["lv"] >= CAPS[g["cap"]]: show_msg("上限到達！キャラ画面で覚醒しよう")
			elif mats["book"] < 1: show_msg("星図の頁が足りない")
			else: mats["book"] -= 1; g["lv"] += 1; save_game(); _refresh_menu()],
		["武器UP・鉱1", func():
			if g["wlv"] >= CAPS[g["wcap"]]: show_msg("武器上限到達！キャラ画面で武器覚醒しよう")
			elif mats["ore"] < 1: show_msg("星核鉱が足りない")
			else: mats["ore"] -= 1; g["wlv"] += 1; save_game(); _refresh_menu()],
		["遺物厳選へ", func(): equip_list_tab = 2; _refresh_menu()],
		["最強装備・自動", func():
			var best_w := ""; var best_a := -1.0
			for w2 in WEAPONS:
				if int(owned_weapons.get(w2["id"], 0)) <= 0: continue
				var holders := 0
				for i2 in 7: if equip_weapon[i2] == w2["id"] and i2 != equip_sel: holders += 1
				if holders >= int(owned_weapons.get(w2["id"], 0)): continue
				if _weapon_eff_atk(w2) > best_a: best_a = _weapon_eff_atk(w2); best_w = w2["id"]
			if best_w != "": equip_weapon[equip_sel] = best_w
			var best_c := ""; var best_b := -1.0
			for c2 in COSTUMES:
				if c2["char"] == equip_sel and owned_costumes.has(c2["id"]) and _costume_eff_bonus(c2) > best_b:
					best_b = _costume_eff_bonus(c2); best_c = c2["id"]
			equip_costume[equip_sel] = best_c
			_auto_equip_relics(equip_sel)
			if equip_sel == party_idx: _build_visual(party_idx); _add_weapon_visual(party_idx)
			show_msg("最強装備にした（遺物も上限内で自動装備）"); save_game(); _refresh_menu()]]
	if equip_list_tab == 2:
		if relic_shizuku_mode > 0:
			lv_actions = [["改造をやめる", func(): relic_shizuku_mode = 0; relic_pending_main = ""; _refresh_menu()]]
		else:
			lv_actions = [
				["装備する／外す", func():
					var r := _relic_by_id(relic_sel_id)
					if r.is_empty(): show_msg("一覧から遺物を選んでね"); return
					if int(r["owner"]) == equip_sel:
						r["owner"] = -1; show_msg("遺物を外した")
					else:
						var err := _relic_equip(equip_sel, relic_sel_id)
						if err != "": show_msg(err); return
						show_msg("%sに装備した" % party[equip_sel]["name"])
					save_game(); _refresh_menu()],
				["強化（星骸粉）", func():
					var r := _relic_by_id(relic_sel_id)
					if r.is_empty(): show_msg("一覧から遺物を選んでね"); return
					if int(r["lv"]) >= 5: show_msg("もうLv5（最大）だよ"); return
					var cost := _relic_upgrade_cost(int(r["lv"]))
					if relic_dust < cost: show_msg("星骸粉が足りない（必要%d・所持%d。不要な遺物を分解しよう）" % [cost, relic_dust]); return
					if opt_relic_confirm:
						relic_confirm_kind = "upgrade"; _refresh_menu(); return
					_relic_upgrade_apply()],
				["分解（星骸粉+）", func():
					var r := _relic_by_id(relic_sel_id)
					if r.is_empty(): show_msg("一覧から遺物を選んでね"); return
					if bool(r["lock"]): show_msg("ロック中は分解できない"); return
					if int(r["owner"]) >= 0: show_msg("装備中は分解できない。先に外してね"); return
					if relic_decomp_confirm != relic_sel_id:
						relic_decomp_confirm = relic_sel_id
						show_msg("もう一度押すと分解する（星骸粉+%d）" % (2 + int(r["lv"]))); return
					relic_decomp_confirm = -1
					relic_dust += 2 + int(r["lv"])
					relics.erase(r); relic_sel_id = -1
					show_msg("分解して星骸粉+%d（所持%d）" % [2 + int(r["lv"]), relic_dust])
					save_game(); _refresh_menu()],
				["ロック切替", func():
					var r := _relic_by_id(relic_sel_id)
					if r.is_empty(): show_msg("一覧から遺物を選んでね"); return
					r["lock"] = not bool(r["lock"])
					show_msg("ロックした" if bool(r["lock"]) else "ロックを外した")
					save_game(); _refresh_menu()],
				["雫でメイン変更", func():
					if _relic_by_id(relic_sel_id).is_empty(): show_msg("一覧から遺物を選んでね"); return
					if relic_shizuku <= 0: show_msg("星核再編の雫が無い（章クリアで1個入手）"); return
					relic_shizuku_mode = 1; _refresh_menu()],
				["遺物・自動装備", func():
					_auto_equip_relics(equip_sel)
					show_msg("メイン上限を守って高スコア遺物を装備した"); save_game(); _refresh_menu()]]
	var tab_names := ["武器一覧", "衣装一覧", "星骸遺物"]
	for i in 3:
		var tb := Button.new(); tb.text = "%s%s" % ["▶" if equip_list_tab == i else "　", tab_names[i]]
		tb.position = Vector2(334 + i * 202, 58); tb.size = Vector2(196, 56)
		tb.add_theme_font_size_override("font_size", 21)
		var ti := i
		tb.pressed.connect(func(): equip_list_tab = ti; equip_scroll_y = 0; _refresh_menu())
		menu_panel.add_child(tb)
	if equip_list_tab == 2 and relic_shizuku_mode == 0:
		var fb1 := Button.new()
		fb1.text = "部位：" + ("全て" if relic_filter_slot < 0 else RELIC_SLOTS[relic_filter_slot])
		fb1.position = Vector2(334, 122); fb1.size = Vector2(132, 48)
		fb1.add_theme_font_size_override("font_size", 17); fb1.clip_text = true
		fb1.pressed.connect(func(): relic_filter_slot = (relic_filter_slot + 2) % 6 - 1; equip_scroll_y = 0; _refresh_menu())
		menu_panel.add_child(fb1)
		var fb2 := Button.new()
		fb2.text = "系列：" + ("全て" if relic_filter_series < 0 else RELIC_SERIES[relic_filter_series][0])
		fb2.position = Vector2(474, 122); fb2.size = Vector2(168, 48)
		fb2.add_theme_font_size_override("font_size", 16); fb2.clip_text = true
		fb2.pressed.connect(func(): relic_filter_series = (relic_filter_series + 2) % 5 - 1; equip_scroll_y = 0; _refresh_menu())
		menu_panel.add_child(fb2)
		var sort_b := Button.new()
		sort_b.text = "並び順：%s" % ["シリーズ順", "部位順", "メインステ順", "レベル順", "スコア順"][relic_sort_mode]
		sort_b.position = Vector2(650, 122); sort_b.size = Vector2(202, 48); sort_b.clip_text = true
		sort_b.add_theme_font_size_override("font_size", 16)
		sort_b.pressed.connect(func(): relic_sort_mode = (relic_sort_mode + 1) % 5; equip_scroll_y = 0; _refresh_menu())
		menu_panel.add_child(sort_b)
		var own_l := Label.new()
		own_l.text = "所持 %d個\n押すと詳細" % relics.size()
		own_l.position = Vector2(858, 120); own_l.size = Vector2(80, 52); own_l.clip_text = true
		own_l.add_theme_font_size_override("font_size", 13)
		own_l.add_theme_color_override("font_color", Color(0.80, 0.88, 1.0))
		own_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_panel.add_child(own_l)
	elif equip_list_tab == 2:
		var cancel_b := Button.new(); cancel_b.text = "改造をやめる"
		cancel_b.position = Vector2(334, 122); cancel_b.size = Vector2(220, 48)
		cancel_b.add_theme_font_size_override("font_size", 18)
		cancel_b.pressed.connect(lv_actions[0][1])
		menu_panel.add_child(cancel_b)
	else:
		for i in lv_actions.size():
			var ab := Button.new(); ab.text = lv_actions[i][0]
			ab.position = Vector2(334 + i * 232, 122); ab.size = Vector2(224, 48)
			ab.add_theme_font_size_override("font_size", 17); ab.clip_text = true
			ab.pressed.connect(lv_actions[i][1])
			menu_panel.add_child(ab)
	var list_bg := Panel.new(); list_bg.position = Vector2(330, 178); list_bg.size = Vector2(608 if equip_list_tab == 2 else 924, 514)
	var lbsb := StyleBoxFlat.new(); lbsb.bg_color = Color(0.06, 0.08, 0.20, 0.90)
	lbsb.border_color = Color(0.35, 0.50, 0.85); lbsb.set_border_width_all(2); lbsb.set_corner_radius_all(12)
	list_bg.add_theme_stylebox_override("panel", lbsb); list_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(list_bg)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(338, 186); scroll.size = Vector2(592 if equip_list_tab == 2 else 908, 498)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_meta("equip_scroll84", true)
	menu_panel.add_child(scroll)
	var vbar := scroll.get_v_scroll_bar()
	vbar.custom_minimum_size.x = 14
	vbar.value_changed.connect(func(v: float): equip_scroll_y = int(v))
	var vbox := VBoxContainer.new(); vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)
	if equip_list_tab == 0:
		for w in WEAPONS:
			var have := int(owned_weapons.get(w["id"], 0))
			if have <= 0: continue
			var holders2: Array = []
			for i in 7: if equip_weapon[i] == w["id"]: holders2.append(party[i]["name"])
			var wb := Button.new()
			wb.text = "%s【%s】%s 攻撃%.0f 共鳴%d ×%d%s" % ["▶装備中 " if equip_weapon[equip_sel] == w["id"] else "", w["rare"], w["name"], _weapon_eff_atk(w), have, have, "（%d人装備中）" % holders2.size() if holders2.size() > 0 else ""]
			wb.icon = _weapon_icon(w); wb.expand_icon = true
			wb.custom_minimum_size = Vector2(888, 64); wb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			wb.add_theme_font_size_override("font_size", 19); wb.clip_text = true
			_style_card_button(wb, equip_weapon[equip_sel] == w["id"], Color(1.0, 0.82, 0.35))
			var wid: String = w["id"]
			wb.pressed.connect(func():
				var cnt := 0
				for i2 in 7: if equip_weapon[i2] == wid and i2 != equip_sel: cnt += 1
				if cnt >= int(owned_weapons.get(wid, 0)):
					show_msg("所持数ぶん装備中（武器は1人1本）。先に誰か外してね"); return
				equip_weapon[equip_sel] = wid
				if equip_sel == party_idx: _build_visual(party_idx); _add_weapon_visual(party_idx)
				save_game(); _refresh_menu())
			vbox.add_child(wb)
	elif equip_list_tab == 1:
		var any_c := false
		for c in COSTUMES:
			if c["char"] != equip_sel: continue
			var have2 := int(owned_costumes.get(c["id"], 0))
			if have2 <= 0: continue
			any_c = true
			var cb := Button.new()
			cb.text = "%s【%s】%s 攻撃+%.0f%% %s 共鳴%d" % ["▶装備中 " if equip_costume[equip_sel] == c["id"] else "", c["rare"], c["name"], _costume_eff_bonus(c) * 100.0, _costume_effect(c)[2], have2]
			cb.icon = _icon_tex("costume", c["scarf"]); cb.expand_icon = true
			cb.custom_minimum_size = Vector2(888, 64); cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
			cb.add_theme_font_size_override("font_size", 19); cb.clip_text = true
			_style_card_button(cb, equip_costume[equip_sel] == c["id"], Color(1.0, 0.82, 0.35))
			var cid: String = c["id"]
			cb.pressed.connect(func():
				equip_costume[equip_sel] = "" if equip_costume[equip_sel] == cid else cid
				if equip_sel == party_idx: _build_visual(party_idx); _add_weapon_visual(party_idx)
				save_game(); _refresh_menu())
			vbox.add_child(cb)
		if not any_c:
			var nl := Label.new(); nl.text = "このキャラの衣装はまだ持っていない（衣装ガチャで入手）"
			nl.add_theme_font_size_override("font_size", 18); vbox.add_child(nl)
	else:
		if relic_shizuku_mode == 1:
			var cur_r := _relic_by_id(relic_sel_id)
			var guide := Label.new()
			guide.text = "星核再編の雫でメインを変更（残り%d個）。新しいメインを選んでね（サブと重複する場合はサブも選び直せる）" % relic_shizuku
			guide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			guide.custom_minimum_size = Vector2(572, 52)
			guide.add_theme_font_size_override("font_size", 17); vbox.add_child(guide)
			for k in RELIC_STAT_KEYS:
				if k == str(cur_r["main"]): continue
				var mb := Button.new()
				mb.icon = _icon_tex("shizuku", Color(0.35, 0.80, 1.0)); mb.expand_icon = true
				mb.text = "メインを「%s+%.0f」にする（装備上限%d個・%sは現在%d個）" % [RELIC_STATS[k][0], float(RELIC_STATS[k][1]), int(RELIC_STATS[k][3]), party[equip_sel]["name"], _relic_main_count(equip_sel, k)]
				mb.custom_minimum_size = Vector2(572, 60); mb.alignment = HORIZONTAL_ALIGNMENT_LEFT
				mb.add_theme_font_size_override("font_size", 17); mb.clip_text = true
				_style_card_button(mb, false, Color(0.45, 0.80, 1.0))
				var kk2: String = k
				mb.pressed.connect(func():
					var r2 := _relic_by_id(relic_sel_id)
					var dup := false
					for sub in r2["subs"]:
						if str(sub[0]) == kk2: dup = true
					if dup:
						relic_pending_main = kk2; relic_shizuku_mode = 2; _refresh_menu()
					else:
						_shizuku_apply(kk2))
				vbox.add_child(mb)
		elif relic_shizuku_mode == 2:
			var cur_r2 := _relic_by_id(relic_sel_id)
			var guide2 := Label.new()
			guide2.text = "メイン「%s」と重複するサブを、別のサブに選び直してね" % RELIC_STATS[relic_pending_main][0]
			guide2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			guide2.custom_minimum_size = Vector2(572, 40)
			guide2.add_theme_font_size_override("font_size", 17); vbox.add_child(guide2)
			var used_subs: Array = []
			for sub in cur_r2["subs"]:
				if str(sub[0]) != relic_pending_main: used_subs.append(str(sub[0]))
			for k in RELIC_STAT_KEYS:
				if k == relic_pending_main or used_subs.has(k): continue
				var sb := Button.new()
				sb.icon = _icon_tex("shizuku", Color(0.55, 0.90, 0.65)); sb.expand_icon = true
				sb.text = "重複サブを「%s+%.0f」に変える" % [RELIC_STATS[k][0], float(RELIC_STATS[k][2])]
				sb.custom_minimum_size = Vector2(572, 60); sb.alignment = HORIZONTAL_ALIGNMENT_LEFT
				sb.add_theme_font_size_override("font_size", 17); sb.clip_text = true
				_style_card_button(sb, false, Color(0.55, 0.90, 0.65))
				var kk3: String = k
				sb.pressed.connect(func(): _shizuku_apply(relic_pending_main, kk3))
				vbox.add_child(sb)
		else:
			var shown: Array = []
			for r in relics:
				if relic_filter_slot >= 0 and int(r["slot"]) != relic_filter_slot: continue
				if relic_filter_series >= 0 and int(r["series"]) != relic_filter_series: continue
				shown.append(r)
			_relic_sort_shown(shown)
			if shown.is_empty():
				var nl2 := Label.new(); nl2.text = "条件に合う遺物がない（星骸洞を周回して集めよう）"
				nl2.add_theme_font_size_override("font_size", 18); vbox.add_child(nl2)
			else:
				var grid := GridContainer.new(); grid.columns = 5
				grid.set_meta("relic_grid84", true)
				grid.add_theme_constant_override("h_separation", 8)
				grid.add_theme_constant_override("v_separation", 8)
				vbox.add_child(grid)
				for r in shown:
					var rb := Button.new()
					rb.custom_minimum_size = Vector2(108, 118)
					rb.set_meta("relic_card84", true)
					rb.tooltip_text = _relic_text(r)
					rb.clip_text = true
					_style_card_button(rb, int(r["id"]) == relic_sel_id, Color(1.0, 0.82, 0.35) if int(r["id"]) == relic_sel_id else RELIC_SERIES[int(r["series"])][1])
					var ric := TextureRect.new()
					ric.texture = _icon_tex("relic", RELIC_SERIES[int(r["series"])][1], int(r["slot"]))
					ric.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; ric.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					ric.position = Vector2(32, 4); ric.size = Vector2(44, 44)  # Ver88: スコア行の分を詰める
					ric.mouse_filter = Control.MOUSE_FILTER_IGNORE
					rb.add_child(ric)
					var rl1 := Label.new()
					rl1.text = "%s Lv%d" % [RELIC_SLOTS[int(r["slot"])], int(r["lv"])]
					rl1.position = Vector2(2, 50); rl1.size = Vector2(104, 26)
					rl1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; rl1.clip_text = true
					rl1.add_theme_font_size_override("font_size", 17)
					rl1.mouse_filter = Control.MOUSE_FILTER_IGNORE
					rb.add_child(rl1)
					var rl2 := Label.new()
					rl2.text = "%s+%.0f" % [RELIC_SHORT[str(r["main"])], float(RELIC_STATS[str(r["main"])][1])]
					rl2.position = Vector2(2, 74); rl2.size = Vector2(104, 24)
					rl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; rl2.clip_text = true
					rl2.add_theme_font_size_override("font_size", 15)
					rl2.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
					rl2.mouse_filter = Control.MOUSE_FILTER_IGNORE
					rb.add_child(rl2)
					var rl3 := Label.new()  # Ver88: スコアとランク
					rl3.text = "%.0f・%s" % [_relic_score(r), _relic_rank(_relic_score(r))]
					rl3.position = Vector2(2, 96); rl3.size = Vector2(104, 22)
					rl3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; rl3.clip_text = true
					rl3.add_theme_font_size_override("font_size", 15)
					rl3.add_theme_color_override("font_color", Color(0.65, 0.95, 0.80))
					rl3.mouse_filter = Control.MOUSE_FILTER_IGNORE
					rb.add_child(rl3)
					if int(r["owner"]) >= 0:
						var dot := ColorRect.new(); dot.color = Color(1.0, 0.82, 0.35)
						dot.position = Vector2(92, 6); dot.size = Vector2(10, 10)
						dot.mouse_filter = Control.MOUSE_FILTER_IGNORE; rb.add_child(dot)
					if bool(r["lock"]):
						var ldot := ColorRect.new(); ldot.color = Color(0.45, 0.80, 1.0)
						ldot.position = Vector2(6, 6); ldot.size = Vector2(10, 10)
						ldot.mouse_filter = Control.MOUSE_FILTER_IGNORE; rb.add_child(ldot)
					var rid := int(r["id"])
					rb.pressed.connect(func(): relic_sel_id = rid; relic_detail_open = true; relic_decomp_confirm = -1; _refresh_menu())
					grid.add_child(rb)
	if equip_scroll_y > 0:
		scroll.set_deferred("scroll_vertical", equip_scroll_y)
	if equip_list_tab == 2 and relic_detail_open and relic_shizuku_mode == 0 and not sel_relic.is_empty():
		var win := Panel.new(); win.position = Vector2(952, 8); win.size = Vector2(304, 692)
		win.set_meta("relic_detail_win84", true)
		var wsb := StyleBoxFlat.new(); wsb.bg_color = Color(0.08, 0.11, 0.28, 0.97)
		wsb.border_color = RELIC_SERIES[int(sel_relic["series"])][1]; wsb.set_border_width_all(3); wsb.set_corner_radius_all(14)
		wsb.shadow_color = Color(0, 0, 0, 0.45); wsb.shadow_size = 6; wsb.shadow_offset = Vector2(0, 3)
		win.add_theme_stylebox_override("panel", wsb); menu_panel.add_child(win)
		var dic := TextureRect.new()
		dic.texture = _icon_tex("relic", RELIC_SERIES[int(sel_relic["series"])][1], int(sel_relic["slot"]))
		dic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; dic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		dic.position = Vector2(964, 18); dic.size = Vector2(54, 54)
		dic.pivot_offset = Vector2(27, 27); dic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_panel.add_child(dic)
		var dtw := dic.create_tween().set_loops()
		dtw.tween_property(dic, "position:y", 14.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		dtw.parallel().tween_property(dic, "rotation", 0.06, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		dtw.tween_property(dic, "position:y", 18.0, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		dtw.parallel().tween_property(dic, "rotation", -0.06, 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var hint := Label.new(); hint.text = "開いたまま\n切替できるよ"
		hint.position = Vector2(1026, 16); hint.size = Vector2(112, 48); hint.clip_text = true
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hint.add_theme_font_size_override("font_size", 15)
		hint.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
		menu_panel.add_child(hint)
		var close_b := Button.new(); close_b.text = "閉じる"
		close_b.position = Vector2(1148, 14); close_b.size = Vector2(92, 44)
		close_b.add_theme_font_size_override("font_size", 17)
		close_b.pressed.connect(func(): relic_detail_open = false; _refresh_menu())
		menu_panel.add_child(close_b)
		var dy := 82.0
		for sec in _relic_detail_sections(sel_relic):
			var band := Panel.new(); band.position = Vector2(964, dy); band.size = Vector2(280, 26)
			band.set_meta("relic_heading84", true)
			var bsb := StyleBoxFlat.new(); bsb.bg_color = Color(0.30, 0.22, 0.55, 0.95)
			bsb.border_color = Color(1.0, 0.82, 0.35); bsb.border_width_left = 6
			bsb.set_corner_radius_all(6)
			band.add_theme_stylebox_override("panel", bsb); band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			menu_panel.add_child(band)
			var hl := Label.new(); hl.text = "◆ " + str(sec[0])
			hl.position = Vector2(976, dy + 2); hl.size = Vector2(264, 27); hl.clip_text = true
			hl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			hl.add_theme_font_size_override("font_size", 19)
			hl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
			menu_panel.add_child(hl)
			dy += 29.0
			for line in sec[1]:
				var wrapped := maxi(1, int(ceil(float(str(line).length()) / 15.0)))
				var bl := Label.new(); bl.text = str(line)
				bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; bl.clip_text = false
				bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				bl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				bl.add_theme_font_size_override("font_size", 16)
				bl.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
				bl.add_theme_constant_override("line_spacing", 2)
				menu_panel.add_child(bl)
				bl.position = Vector2(968, dy)
				bl.custom_minimum_size = Vector2(272, wrapped * 22.0 + 2.0)
				bl.size = Vector2(272, wrapped * 22.0 + 2.0)
				dy += wrapped * 22.0 + 1.0
			dy += 4.0
		for i in lv_actions.size():
			var db := Button.new()
			db.text = ["装備／外す", "強化（粉）", "分解（粉+）", "ロック切替", "雫で変更", "自動装備"][i] if lv_actions.size() == 6 else lv_actions[i][0]
			db.position = Vector2(964 + (i % 2) * 144, dy + (i / 2) * 54); db.size = Vector2(136, 48)
			db.add_theme_font_size_override("font_size", 16); db.clip_text = true
			db.pressed.connect(lv_actions[i][1])
			menu_panel.add_child(db)
	elif equip_list_tab == 2:
		var ph := Panel.new(); ph.position = Vector2(952, 8); ph.size = Vector2(304, 692)
		var phsb := StyleBoxFlat.new(); phsb.bg_color = Color(0.07, 0.10, 0.24, 0.85)
		phsb.border_color = Color(0.40, 0.55, 0.90); phsb.set_border_width_all(2); phsb.set_corner_radius_all(14)
		ph.add_theme_stylebox_override("panel", phsb); ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_panel.add_child(ph)
		var phl := Label.new()
		phl.text = "遺物を押すと\nここに詳細が出るよ\n\n（開いたまま\n別の遺物も選べる）"
		phl.position = Vector2(972, 280); phl.size = Vector2(264, 150)
		phl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		phl.add_theme_font_size_override("font_size", 19)
		phl.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
		phl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_panel.add_child(phl)
	if equip_char_open:
		var drop_bg := Panel.new(); drop_bg.position = Vector2(14, 272); drop_bg.size = Vector2(308, 7 * 52 + 8)
		var dsb := StyleBoxFlat.new(); dsb.bg_color = Color(0.07, 0.09, 0.22, 0.98)
		dsb.border_color = Color(1.0, 0.82, 0.35); dsb.set_border_width_all(2); dsb.set_corner_radius_all(12)
		drop_bg.add_theme_stylebox_override("panel", dsb); menu_panel.add_child(drop_bg)
		for i in party.size():
			var b := Button.new()
			b.text = "%s%s（%s Lv%d）" % ["▶" if equip_sel == i else "　", party[i]["name"], party[i]["element"], growth[i]["lv"]]
			b.position = Vector2(18, 276 + i * 52); b.size = Vector2(300, 48)
			b.add_theme_font_size_override("font_size", 19); b.clip_text = true
			var ci := i
			b.pressed.connect(func(): equip_sel = ci; equip_char_open = false; _refresh_menu())
			menu_panel.add_child(b)
	# Ver85: 雫・遺物強化の使用確認ダイアログ（設定でオフにできる）
	if relic_confirm_kind != "":
		var cr := _relic_by_id(relic_sel_id)
		var dim := Panel.new(); dim.position = Vector2(0, 0); dim.size = Vector2(1268, 708)
		var dsb2 := StyleBoxFlat.new(); dsb2.bg_color = Color(0.02, 0.03, 0.10, 0.72)
		dim.add_theme_stylebox_override("panel", dsb2); menu_panel.add_child(dim)
		var dlg := Panel.new(); dlg.position = Vector2(364, 204); dlg.size = Vector2(540, 308)
		dlg.set_meta("relic_confirm_dlg85", true)
		var gsb := StyleBoxFlat.new(); gsb.bg_color = Color(0.10, 0.13, 0.32, 0.99)
		gsb.border_color = Color(1.0, 0.82, 0.35); gsb.set_border_width_all(3); gsb.set_corner_radius_all(16)
		gsb.shadow_color = Color(0, 0, 0, 0.5); gsb.shadow_size = 8; gsb.shadow_offset = Vector2(0, 4)
		dlg.add_theme_stylebox_override("panel", gsb); menu_panel.add_child(dlg)
		var dtitle := Label.new()
		dtitle.text = "◆ 遺物強化の確認" if relic_confirm_kind == "upgrade" else "◆ 星核再編の雫の使用確認"
		dtitle.position = Vector2(388, 232); dtitle.size = Vector2(492, 36); dtitle.clip_text = true
		dtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dtitle.add_theme_font_size_override("font_size", 24)
		dtitle.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
		dtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE; menu_panel.add_child(dtitle)
		var dbody := Label.new()
		if cr.is_empty():
			dbody.text = "対象の遺物が見つからないよ"
		elif relic_confirm_kind == "upgrade":
			dbody.text = "%s（%s）Lv%d → Lv%d\n星骸粉を%d個使うよ（所持%d個）\nサブステータスのどれか1つが伸びるよ" % [RELIC_SERIES[int(cr["series"])][0], RELIC_SLOTS[int(cr["slot"])], int(cr["lv"]), int(cr["lv"]) + 1, _relic_upgrade_cost(int(cr["lv"])), relic_dust]
		else:
			dbody.text = "%s（%s）のメインを\n「%s」→「%s」に改造するよ\n星核再編の雫を1個使うよ（残り%d個）" % [RELIC_SERIES[int(cr["series"])][0], RELIC_SLOTS[int(cr["slot"])], RELIC_STATS[str(cr["main"])][0], RELIC_STATS[relic_confirm_main][0], relic_shizuku]
			if relic_confirm_sub != "":
				dbody.text += "\n重複サブは「%s」に変わるよ" % RELIC_STATS[relic_confirm_sub][0]
		dbody.position = Vector2(396, 282); dbody.size = Vector2(476, 118); dbody.clip_text = true
		dbody.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dbody.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dbody.add_theme_font_size_override("font_size", 19)
		dbody.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
		dbody.mouse_filter = Control.MOUSE_FILTER_IGNORE; menu_panel.add_child(dbody)
		var yes_b := Button.new(); yes_b.text = "はい、実行する"
		yes_b.position = Vector2(396, 412); yes_b.size = Vector2(232, 60)
		yes_b.add_theme_font_size_override("font_size", 21)
		yes_b.set_meta("relic_confirm_yes85", true)
		yes_b.pressed.connect(func():
			var kind := relic_confirm_kind
			var cm := relic_confirm_main; var cs := relic_confirm_sub
			relic_confirm_kind = ""; relic_confirm_main = ""; relic_confirm_sub = ""
			if kind == "upgrade": _relic_upgrade_apply()
			elif kind == "shizuku": _shizuku_apply(cm, cs, true))
		menu_panel.add_child(yes_b)
		var no_b := Button.new(); no_b.text = "やめる"
		no_b.position = Vector2(640, 412); no_b.size = Vector2(232, 60)
		no_b.add_theme_font_size_override("font_size", 21)
		no_b.set_meta("relic_confirm_no85", true)
		no_b.pressed.connect(func():
			relic_confirm_kind = ""; relic_confirm_main = ""; relic_confirm_sub = ""
			if relic_shizuku_mode > 0: relic_shizuku_mode = 0; relic_pending_main = ""
			_refresh_menu())
		menu_panel.add_child(no_b)
		var dnote := Label.new(); dnote.text = "確認は設定画面でオフにできるよ"
		dnote.position = Vector2(396, 482); dnote.size = Vector2(476, 24); dnote.clip_text = true
		dnote.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dnote.add_theme_font_size_override("font_size", 14)
		dnote.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
		dnote.mouse_filter = Control.MOUSE_FILTER_IGNORE; menu_panel.add_child(dnote)
	_style_menu_cards()


# Ver88: 遊び方・Tips（カテゴリ切替＋検索。1項目は見出し＋短い説明＋数字の具体例）
func _refresh_tips() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "遊び方・Tips"
	title.position = Vector2(18, 8); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "メニューへ"
	back_b.position = Vector2(1082, 8); back_b.size = Vector2(168, 46)
	back_b.add_theme_font_size_override("font_size", 21)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)
	var cats := ["全て", "基本操作", "育成", "星骸遺物", "星核再編の雫", "ステータス用語", "入手先", "ガチャ", "マルチ"]
	for ci in cats.size():
		var cb := Button.new(); cb.text = cats[ci]
		cb.position = Vector2(18 + ci * 138, 56); cb.size = Vector2(130, 44)
		cb.add_theme_font_size_override("font_size", 15); cb.clip_text = true
		cb.set_meta("tips_cat88", ci)
		var cidx := ci
		cb.pressed.connect(func(): tips_cat = cidx; _refresh_menu())
		menu_panel.add_child(cb)
	var search_e := LineEdit.new(); search_e.text = tips_query
	search_e.placeholder_text = "キーワードで探す（例：雫、会心、星骸洞）"
	search_e.position = Vector2(18, 108); search_e.size = Vector2(500, 44)
	search_e.add_theme_font_size_override("font_size", 18)
	search_e.set_meta("tips_search88", true)
	search_e.text_submitted.connect(func(t: String): tips_query = t.strip_edges(); _refresh_menu())
	menu_panel.add_child(search_e)
	var search_b := Button.new(); search_b.text = "検索"
	search_b.position = Vector2(528, 108); search_b.size = Vector2(120, 44)
	search_b.add_theme_font_size_override("font_size", 18)
	search_b.pressed.connect(func(): tips_query = search_e.text.strip_edges(); _refresh_menu())
	menu_panel.add_child(search_b)
	var clear_b := Button.new(); clear_b.text = "全て表示"
	clear_b.position = Vector2(656, 108); clear_b.size = Vector2(130, 44)
	clear_b.add_theme_font_size_override("font_size", 18)
	clear_b.pressed.connect(func(): tips_query = ""; tips_cat = 0; _refresh_menu())
	menu_panel.add_child(clear_b)
	var items := [
		["基本操作", "移動とカメラ", "左スティック／WASDで移動、右ドラッグや矢印でカメラ回転。ダッシュはShift長押し、ジャンプはSpace。空中でもう一度ジャンプで滑空できるよ。"],
		["基本操作", "調べる・話す", "近くの人や物には「調べる」ボタン（Eキー）で話しかけたり調べたりできる。画面上部の目標表示が次に行く場所を教えてくれるよ。"],
		["基本操作", "キャラ交代とスキル", "編成3人は交代ボタン（1・2・3キー）で切り替え。通常攻撃はクリック／攻撃ボタン、スキルはFキー。星質が違うキャラで攻撃すると星質反応が起きてダメージ2倍！"],
		["基本操作", "コントローラー", "Bluetoothコントローラー対応。左スティック移動・右スティックカメラ・Aジャンプ・X攻撃・Yスキル・B調べる。接続すると画面に案内が出るよ。"],
		["育成", "レベルと上限突破", "キャラLvは20ごとに上限が来る。上限突破（覚醒）はストーリー進行と開拓ランクに連動して解放されるので、物語を進めるほど強くなれる。例：開拓ランク6でLv上限がさらに開く。"],
		["育成", "武器・星脈の育成", "武器Lvは星核鉱、星脈は星脈の書で上げる。武器と衣装は重ねるほど無限に凸できて、6凸目以降も少しずつ伸び続けるよ。"],
		["育成", "装備の見た目オン/オフ", "装備画面の左側で、キャラごとに武器・衣装の「見た目だけ」を表示／非表示にできる。性能はそのまま変わらないよ。"],
		["星骸遺物", "遺物の基本（5部位）", "星骸遺物は核・環・塵・渦・コロナの5部位。メインステ1つ＋サブステ4つで、数値は固定。ランダムなのはメインの種類・サブ4種・強化で伸びるサブの3点だけ。"],
		["星骸遺物", "メイン装備上限 2/3/4", "同じメインは全身で上限まで。会心率・会心ダメージ・星質効率・星核充填効率は2個、攻撃％・星質ダメージ％・スキル威力％・星質付着効率は3個、HP％・防御％は4個まで。"],
		["星骸遺物", "強化とサブの伸び", "遺物はLv1〜5。Lvが1上がるたび、サブ4種のどれか1つが初期値ぶん伸びる。例：会心率サブは+3ずつ、攻撃％サブは+5ずつ。強化には星骸粉を使う。"],
		["星骸遺物", "セット効果 2/4", "同じシリーズを2個・4個そろえるとセット効果。例：星骸の残響2個で攻撃％+15、4個で反応ごとに攻撃％+10（最大3重）。4+1や2+2+1の混成もできるよ。"],
		["星骸遺物", "スコアとランク", "スコアはサブの伸びだけを数える共通の物差し（メインは数えない）。部位は85以上でS・78以上でA・68以上でB、5部位合計は425以上でS・390以上でA・340以上でB。Aはそこそこ頑張っても届かないくらい厳しめ。"],
		["星骸遺物", "並び替え・自動装備・分解", "装備画面でシリーズ順／部位順／メインステ順／レベル順／スコア順に並び替えできる。自動装備はメイン上限を守って高スコア順に付ける。不要な遺物は分解して星骸粉にしよう。"],
		["星核再編の雫", "雫でメインを1回だけ改造", "星核再編の雫を使うと、遺物1個のメインステを好きなものに1回だけ選び直せる。サブと重複する場合は、そのサブも自由に選び直せるよ。"],
		["星核再編の雫", "雫の入手先", "章クリアで1個もらえる貴重品。使う前に確認ダイアログが出るので誤タップ安心（設定でオフにもできる）。ここぞという遺物に使おう。"],
		["ステータス用語", "会心率・会心ダメージ", "基礎会心率は5％、基礎会心ダメージは+50％（会心で1.5倍）。遺物や衣装で盛るほど会心が安定して大きくなる。例：会心率メインは+12。"],
		["ステータス用語", "星質効率と反応", "星質反応の倍率は 2×(1+星質効率％)。例：星質効率+30なら反応ダメージは2.6倍。星質の渦4セットならさらに+25％。"],
		["ステータス用語", "星質付着効率（100超え）", "基礎100％。150％なら50％の確率で2回目の付着が起きてダメージ50％分、200％なら確定で同じ倍率の追加ダメージ。200％を超えた分も2回目のダメージに上乗せされるので無駄にならない。"],
		["ステータス用語", "星核充填効率・防御％", "星核充填効率は星核エネルギーの溜まりやすさ。防御％は被ダメージを直接軽減する（上限80％）。HP％・防御％はセット効果で火力にもつながるよ。"],
		["入手先", "星骸洞の周回", "遺物の主入手先は星骸洞。星核エネルギー30で1回挑戦できて、遺物が3〜5個確定で手に入る。洞ごとに落ちやすい部位・シリーズの傾向があるよ。"],
		["入手先", "ボスと週討伐", "フィールドボスは突破素材、週討伐ボス「かげじい（闇落ち）」は豪華報酬。ストーリーやイベント報酬でも遺物や雫が手に入る。"],
		["ガチャ", "カットインが熱い", "ガチャでカットインが出たら期待できる合図。カットインする人数が多いほどUR率が跳ね上がって、4人以上ならURほぼ確定級だよ。"],
		["ガチャ", "10連保証と無限凸", "10連の10枠目はSR以上が確定するよ。重なった武器・衣装は無限凸で伸び続けるから、被りも無駄にならない。"],
		["マルチ", "マルチプレイ（最大6人）", "部屋を作って6文字コードを友達に教えると最大6人で遊べる。位置は5Hz送信＋停止中は送らない省エネ方式で、受信側の補間で滑らかに見えるよ。"],
		["マルチ", "アカウントとサーバーセーブ", "アカウントを作るとセーブがサーバーにも保存されて、端末を変えても引き継げる。オプション設定もアカウントに紐付くよ。"]]
	var shown: Array = []
	for it in items:
		if tips_cat > 0 and str(it[0]) != cats[tips_cat]: continue
		if tips_query != "" and not (str(it[1]) + str(it[2])).contains(tips_query): continue
		shown.append(it)
	var count_l := Label.new(); count_l.text = "%d件" % shown.size()
	count_l.position = Vector2(800, 116); count_l.add_theme_font_size_override("font_size", 18)
	count_l.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
	menu_panel.add_child(count_l)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(18, 164); scroll.size = Vector2(1232, 530)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.set_meta("tips_scroll88", true)
	menu_panel.add_child(scroll)
	var vbox := VBoxContainer.new(); vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)
	if shown.is_empty():
		var nl := Label.new(); nl.text = "見つからなかったよ。キーワードを変えてみてね"
		nl.add_theme_font_size_override("font_size", 20); vbox.add_child(nl)
	for it in shown:
		var card := Panel.new(); card.custom_minimum_size = Vector2(1180, 96)
		card.set_meta("tips_card88", true)
		var csb := StyleBoxFlat.new(); csb.bg_color = Color(0.10, 0.14, 0.34, 0.97)
		csb.border_color = Color(0.45, 0.75, 0.95); csb.set_border_width_all(2); csb.set_corner_radius_all(12)
		card.add_theme_stylebox_override("panel", csb)
		vbox.add_child(card)
		var hl := Label.new(); hl.text = "◆ [%s] %s" % [it[0], it[1]]
		hl.position = Vector2(16, 8); hl.size = Vector2(1148, 30); hl.clip_text = true
		hl.add_theme_font_size_override("font_size", 20)
		hl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.40))
		hl.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(hl)
		var bl := Label.new(); bl.text = str(it[2])
		bl.position = Vector2(16, 42); bl.size = Vector2(1148, 50); bl.clip_text = true
		bl.custom_minimum_size = Vector2(1148, 50)
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.add_theme_font_size_override("font_size", 17)
		bl.add_theme_color_override("font_color", Color(0.93, 0.96, 1.0))
		bl.mouse_filter = Control.MOUSE_FILTER_IGNORE; card.add_child(bl)
	_style_menu_cards()

# Ver88: キャラカード絵（内蔵JPG／パッチ資産のどちらか。届く前はアイコンで代用）
func _card_texture(i: int) -> Texture2D:
	var patch_path := "user://patch_card_%d.jpg" % i
	if FileAccess.file_exists(patch_path):
		var img := Image.load_from_file(patch_path)
		if img and img.get_width() > 0: return ImageTexture.create_from_image(img)
	var res_path := "res://char_card_art/card_%d.jpg" % i
	if ResourceLoader.exists(res_path): return load(res_path)
	return _icon_tex("costume", party[i]["scarf"])

# Ver88: キャラカードを画像として保存（Web版はダウンロード、他はuser://へPNG保存）
func _save_charcard_image() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var crop := img.get_region(Rect2i(6, 6, 1268, 708))
	if OS.has_feature("web"):
		var b64 := Marshalls.raw_to_base64(crop.save_png_to_buffer())
		JavaScriptBridge.eval("var a=document.createElement('a');a.href='data:image/png;base64," + b64 + "';a.download='kirihare_charcard.png';a.click();")
		show_msg("キャラカード画像をダウンロードしたよ")
	else:
		var path := "user://charcard_%s.png" % party[card_sel]["name"]
		crop.save_png(path)
		show_msg("キャラカード画像を保存したよ（%s）" % path)

# Ver88: キャラカード画面（左に書き下ろし絵、中央ステータス、右上に武器・衣装・セット・総合スコア、下に遺物5部位）
func _refresh_charcard() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	card_sel = clampi(card_sel, 0, party.size() - 1)
	var i := card_sel
	var title := Label.new(); title.text = "キャラカード"
	title.position = Vector2(18, 8); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var save_b := Button.new(); save_b.text = "画像を保存"
	save_b.position = Vector2(896, 8); save_b.size = Vector2(172, 46)
	save_b.add_theme_font_size_override("font_size", 21)
	save_b.set_meta("card_save88", true)
	save_b.pressed.connect(_save_charcard_image)
	menu_panel.add_child(save_b)
	var back_b := Button.new(); back_b.text = "メニューへ"
	back_b.position = Vector2(1082, 8); back_b.size = Vector2(168, 46)
	back_b.add_theme_font_size_override("font_size", 21)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)
	for ci in party.size():
		var cb := Button.new(); cb.text = party[ci]["name"]
		cb.position = Vector2(18 + ci * 122, 56); cb.size = Vector2(116, 42)
		cb.add_theme_font_size_override("font_size", 16); cb.clip_text = true
		cb.set_meta("card_sel88", ci)
		var cidx := ci
		cb.pressed.connect(func(): card_sel = cidx; _refresh_menu())
		menu_panel.add_child(cb)
	# 左: 書き下ろしイラスト
	var art_bg := Panel.new(); art_bg.position = Vector2(18, 108); art_bg.size = Vector2(360, 540)
	var asb := StyleBoxFlat.new(); asb.bg_color = Color(0.08, 0.10, 0.26, 0.98)
	asb.border_color = Color(1.0, 0.82, 0.35); asb.set_border_width_all(3); asb.set_corner_radius_all(14)
	art_bg.add_theme_stylebox_override("panel", asb); art_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(art_bg)
	var art := TextureRect.new(); art.texture = _card_texture(i)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.position = Vector2(22, 112); art.size = Vector2(352, 532); art.clip_contents = true
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.set_meta("card_art88", true)
	menu_panel.add_child(art)
	var name_l := Label.new()
	name_l.text = "%s（%s星質）Lv%d" % [party[i]["name"], party[i]["element"], growth[i]["lv"]]
	name_l.position = Vector2(18, 656); name_l.size = Vector2(360, 40); name_l.clip_text = true
	name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_l.add_theme_font_size_override("font_size", 24)
	name_l.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	menu_panel.add_child(name_l)
	# 中央: ステータス一覧（基礎+加算の内訳付き）
	var rst := _relic_stats(i)
	var wname := "なし"; var watk := 5.0
	for w in WEAPONS:
		if w["id"] == equip_weapon[i]: wname = "%s【%s】" % [w["name"], w["rare"]]; watk = _weapon_eff_atk(w)
	var eq_c := _equipped_costume(i)
	var cname := "なし"; var cbonus := 0.0
	if not eq_c.is_empty(): cname = "%s【%s】" % [eq_c["name"], eq_c["rare"]]; cbonus = _costume_eff_bonus(eq_c)
	var stat_bg := Panel.new(); stat_bg.position = Vector2(392, 108); stat_bg.size = Vector2(420, 332)
	var ssb := StyleBoxFlat.new(); ssb.bg_color = Color(0.09, 0.12, 0.30, 0.97)
	ssb.border_color = Color(0.45, 0.65, 1.0); ssb.set_border_width_all(2); ssb.set_corner_radius_all(14)
	stat_bg.add_theme_stylebox_override("panel", ssb); stat_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(stat_bg)
	var stat_l := Label.new()
	stat_l.text = "◆ ステータス\nHP %.0f（基礎%.0f＋遺物%.0f%%）\n攻撃力 %.0f（基礎%.0f＋武器%.0f・衣装+%.0f%%・遺物+%.0f%%）\n防御％ %.0f（被ダメージ軽減）\n会心率 %.0f%%（基礎5＋遺物%.0f）\n会心ダメージ %.0f%%（基礎50＋遺物%.0f）\n星質効率 %.0f（反応%.1f倍）\n星質ダメージ％ %.0f\nスキル威力％ %.0f\n星核充填効率 %.0f\n星質付着効率 %.0f%%（基礎100＋遺物%.0f）\n武器Lv%d　星脈 %d/%d/%d" % [
		max_hp * (1.0 + float(rst["hp"]) / 100.0), max_hp, float(rst["hp"]),
		char_atk(i), party[i]["atk"] * (1.0 + (growth[i]["lv"] - 1) * 0.06), watk, cbonus * 100.0, float(rst["atk"]),
		float(rst["def"]), 5.0 + float(rst["crit"]) + _costume_effect_value(i, "crit") * 100.0, float(rst["crit"]),
		50.0 + float(rst["critdmg"]), float(rst["critdmg"]),
		float(rst["react"]), 2.0 * (1.0 + float(rst["react"]) / 100.0),
		float(rst["elemdmg"]), float(rst["skill"]), float(rst["charge"]),
		100.0 + float(rst["attach"]), float(rst["attach"]),
		growth[i]["wlv"], growth[i]["talent"][0], growth[i]["talent"][1], growth[i]["talent"][2]]
	stat_l.position = Vector2(412, 122); stat_l.size = Vector2(384, 308); stat_l.clip_text = true
	stat_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stat_l.add_theme_font_size_override("font_size", 15)  # Ver90: 攻撃力の内訳行が右端で切れていたため縮小
	stat_l.add_theme_constant_override("line_spacing", 2)
	stat_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(stat_l)
	# 右上: 武器・衣装・セット効果・総合スコア
	var counts := _relic_set_counts(i)
	var set_lines: Array = []
	for si in 4:
		if counts[si] >= 2: set_lines.append("%s %d個（%s）" % [RELIC_SERIES[si][0], counts[si], str(RELIC_SERIES[si][2]).substr(2)])
		if counts[si] >= 4: set_lines.append("　4セット：%s" % str(RELIC_SERIES[si][3]).substr(2))
	var total := _relic_total_score(i)
	var right_bg := Panel.new(); right_bg.position = Vector2(824, 108); right_bg.size = Vector2(426, 332)
	var rsb := StyleBoxFlat.new(); rsb.bg_color = Color(0.11, 0.10, 0.30, 0.97)
	rsb.border_color = Color(0.85, 0.65, 1.0); rsb.set_border_width_all(2); rsb.set_corner_radius_all(14)
	right_bg.add_theme_stylebox_override("panel", rsb); right_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(right_bg)
	var right_l := Label.new()
	right_l.text = "◆ 装備\n武器：%s\n衣装：%s%s\n◆ セット効果\n%s\n◆ 遺物スコア合計\n%.1f（ランク %s）" % [
		wname, cname, ("\n　効果：" + str(_costume_effect(eq_c)[2])) if not eq_c.is_empty() else "",
		"\n".join(set_lines) if not set_lines.is_empty() else "なし（2個そろえると発動）",
		total, _relic_total_rank(total)]
	right_l.position = Vector2(844, 122); right_l.size = Vector2(390, 308); right_l.clip_text = true
	right_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right_l.add_theme_font_size_override("font_size", 16)  # Ver90: 遺物スコア合計の値が下端で切れていたため縮小
	right_l.add_theme_constant_override("line_spacing", 3)
	right_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_panel.add_child(right_l)
	# 下: 装備中遺物5部位カード
	for slot_i in 5:
		var eq_r: Dictionary = {}
		for r0 in relics:
			if int(r0["owner"]) == i and int(r0["slot"]) == slot_i: eq_r = r0
		var card := Panel.new()
		card.position = Vector2(392 + slot_i * 173, 452); card.size = Vector2(166, 196)
		card.set_meta("card_relic88", slot_i)
		var csb := StyleBoxFlat.new(); csb.bg_color = Color(0.09, 0.13, 0.32, 0.97)
		csb.border_color = RELIC_SERIES[int(eq_r["series"])][1] if not eq_r.is_empty() else Color(0.4, 0.5, 0.8)
		csb.set_border_width_all(2); csb.set_corner_radius_all(12)
		card.add_theme_stylebox_override("panel", csb); card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_panel.add_child(card)
		var cl := Label.new()
		if eq_r.is_empty():
			cl.text = "%s\n未装備" % RELIC_SLOTS[slot_i]
		else:
			var sub_lines: Array = []
			for sub in eq_r["subs"]:
				sub_lines.append("%s+%.0f%s" % [RELIC_SHORT[str(sub[0])], float(RELIC_STATS[str(sub[0])][2]) * int(sub[1]), "（%d回伸び）" % (int(sub[1]) - 1) if int(sub[1]) > 1 else ""])
			cl.text = "%s・%s Lv%d\n%s+%.0f\n%s\nスコア %.1f（%s）" % [
				RELIC_SLOTS[slot_i], RELIC_SERIES[int(eq_r["series"])][0], int(eq_r["lv"]),
				RELIC_SHORT[str(eq_r["main"])], float(RELIC_STATS[str(eq_r["main"])][1]),
				"\n".join(sub_lines), _relic_score(eq_r), _relic_rank(_relic_score(eq_r))]
		cl.position = Vector2(400 + slot_i * 173, 462); cl.size = Vector2(152, 178); cl.clip_text = true
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl.add_theme_font_size_override("font_size", 14)  # Ver90: 部位カード見出し（コロナ等）が切れていたため縮小
		cl.add_theme_constant_override("line_spacing", 3)
		cl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_panel.add_child(cl)
	_style_menu_cards()


func _refresh_growth() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "キャラ育成（武器／星骸遺物／星脈）"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "メニューへ"
	back_b.position = Vector2(560, 14); back_b.size = Vector2(216, 50)
	back_b.add_theme_font_size_override("font_size", 22)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)
	for i in party.size():
		var b := Button.new()
		b.text = "%s%s Lv%d" % ["▶" if growth_sel == i else "　", party[i]["name"], growth[i]["lv"]]
		b.position = Vector2(24, 76 + i*58); b.size = Vector2(250, 50)
		b.add_theme_font_size_override("font_size", 21)
		var ci := i
		b.pressed.connect(func(): growth_sel = ci; _refresh_menu())
		menu_panel.add_child(b)
	var g: Dictionary = growth[growth_sel]
	var cap: int = CAPS[g["cap"]]; var wcap: int = CAPS[g["wcap"]]
	var g_counts := _relic_set_counts(growth_sel)
	var arti_txt := ""
	for si in 4:
		if g_counts[si] > 0: arti_txt += "%s%d " % [RELIC_SERIES[si][0], g_counts[si]]
	if arti_txt == "": arti_txt = "未装備"
	var det := Label.new()
	det.text = "%s（%s星質）攻撃力 %.0f\nキャラ Lv%d / 上限%d（覚醒%d段階）\n武器 Lv%d / 上限%d（覚醒%d段階）\n星脈 通常%d・スキル%d・爆発%d\n星骸遺物 %s\n素材 星図の頁%d 星核鉱%d 虹の欠片%d 星脈の書%d ジェム%d" % [
		party[growth_sel]["name"], party[growth_sel]["element"], char_atk(growth_sel),
		g["lv"], cap, g["cap"], g["wlv"], wcap, g["wcap"],
		g["talent"][0], g["talent"][1], g["talent"][2], arti_txt,
		mats["book"], mats["ore"], mats["shard"], mats["talent"], gems]
	det.text += "\n開拓ランク%d（覚醒はストーリー進行と連動）\n星核エネルギー %d/%d（6分で1回復）星核薬 %d個" % [pioneer_rank, star_energy, ENERGY_MAX, star_potions]
	det.position = Vector2(300, 72); det.size = Vector2(476, 248); det.clip_text = true
	det.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	det.add_theme_font_size_override("font_size", 19)
	menu_panel.add_child(det)
	var actions := [
		["レベルUP（書1）", func():
			if g["lv"] >= cap: show_msg("上限到達！覚醒が必要")
			elif mats["book"] < 1: show_msg("星図の頁が足りない")
			else: mats["book"] -= 1; g["lv"] += 1; save_game(); _refresh_menu()],
		["覚醒（欠片%d）" % (g["cap"] + 1), func():
			if g["lv"] < cap: show_msg("まず上限までレベルを上げよう")
			elif g["cap"] >= 4: show_msg("これ以上覚醒できない")
			elif g["cap"] == 0 and story_state < 5: show_msg("覚醒にはストーリーv1.0クリアが必要")
			elif g["cap"] == 1 and pioneer_rank < 2: show_msg("覚醒には開拓ランク2（ストーリーv1.1クリア）が必要")
			elif g["cap"] >= 2 and pioneer_rank < 3: show_msg("覚醒には開拓ランク3（ストーリーv1.2クリア）が必要")
			elif mats["shard"] < g["cap"] + 1: show_msg("虹の欠片が足りない")
			elif g["cap"] >= 1 and char_mats[growth_sel] < 1: show_msg("%sの星核（覚醒素材）が必要。フィールドボス「%s」を倒そう（ミニマップの赤い点）" % [party[growth_sel]["name"], FIELD_BOSS_NAMES[growth_sel]])
			else:
				mats["shard"] -= g["cap"] + 1
				if g["cap"] >= 1: char_mats[growth_sel] -= 1
				g["cap"] += 1; show_msg("覚醒！上限が%dになった" % CAPS[g["cap"]]); save_game(); _refresh_menu()],
		["武器UP（鉱石1）", func():
			if g["wlv"] >= wcap: show_msg("武器上限到達！武器覚醒が必要")
			elif mats["ore"] < 1: show_msg("星核鉱が足りない")
			else: mats["ore"] -= 1; g["wlv"] += 1; save_game(); _refresh_menu()],
		["武器覚醒（欠片%d）" % (g["wcap"] + 1), func():
			if g["wlv"] < wcap: show_msg("まず武器上限まで上げよう")
			elif g["wcap"] >= 4: show_msg("これ以上覚醒できない")
			elif g["wcap"] == 0 and story_state < 5: show_msg("武器覚醒にはストーリーv1.0クリアが必要")
			elif g["wcap"] == 1 and pioneer_rank < 2: show_msg("武器覚醒には開拓ランク2（ストーリーv1.1クリア）が必要")
			elif g["wcap"] >= 2 and pioneer_rank < 3: show_msg("武器覚醒には開拓ランク3（ストーリーv1.2クリア）が必要")
			elif mats["shard"] < g["wcap"] + 1: show_msg("虹の欠片が足りない")
			else: mats["shard"] -= g["wcap"] + 1; g["wcap"] += 1; save_game(); _refresh_menu()],
		["星脈UP（書%d）" % g["talent"][0], func():
			if mats["talent"] < g["talent"][0]: show_msg("星脈の書が足りない")
			else:
				mats["talent"] -= g["talent"][0]
				g["talent"] = [g["talent"][0]+1, g["talent"][1]+1, g["talent"][2]+1]
				save_game(); _refresh_menu()],
		["遺物厳選（装備画面へ）", func():
			equip_sel = growth_sel; equip_list_tab = 2; menu_tab = 10; _refresh_menu()],
		["星核薬を使う（50%%回復・残%d）" % star_potions, func():
			if star_potions <= 0: show_msg("星核薬が無い")
			elif star_energy >= ENERGY_MAX: show_msg("星核エネルギーは満タン")
			else:
				star_potions -= 1
				star_energy = clampi(star_energy + ENERGY_MAX / 2, 0, ENERGY_MAX)
				star_energy_ts = int(Time.get_unix_time_from_system())
				show_msg("星核薬を使った！星核エネルギー %d/%d" % [star_energy, ENERGY_MAX])
				_update_event_label(); save_game(); _refresh_menu()]]
	for i in actions.size():
		var ab := Button.new(); ab.text = actions[i][0]
		ab.position = Vector2(300 + (i % 2) * 246, 330 + (i / 2) * 62); ab.size = Vector2(238, 54)
		ab.add_theme_font_size_override("font_size", 20)
		ab.pressed.connect(actions[i][1])
		menu_panel.add_child(ab)
	_style_menu_cards()

func _roll(pool: Array, sr_guarantee: bool, force_ur := false) -> Dictionary:
	var r := randf() * 100.0
	var rare := "R"
	if force_ur or r < 3.0: rare = "UR"
	elif r < 13.0: rare = "SSR"
	elif r < 45.0 or sr_guarantee: rare = "SR"
	var cand: Array = pool.filter(func(x): return x["rare"] == rare)
	if cand.is_empty(): cand = pool
	return cand[randi() % cand.size()]

# Ver44: UR確定10連（武器／衣装 各1回限り・無料。10枠のうち1枠がUR確定、他は通常排出率）
func _pull_ur10(kind: int) -> void:
	if kind == 0 and ur10_weapon_used: show_msg("武器UR確定10連は受取済み"); return
	if kind == 1 and ur10_costume_used: show_msg("衣装UR確定10連は受取済み"); return
	if kind == 0: ur10_weapon_used = true
	else: ur10_costume_used = true
	gacha_kind = kind
	_pull_gacha(10, true)  # 使用済みフラグは_pull_gacha内のsave_gameで即保存される

func _pull_gacha(count: int, ur_guarantee := false) -> void:
	var cost := 0 if ur_guarantee else 100 * count
	if gems < cost: show_msg("ジェムが足りない（%d必要）" % cost); return
	gems -= cost
	var ur_slot := randi() % count if ur_guarantee else -1
	var pool_w: Array = WEAPONS.filter(func(x): return int(x.get("unlock", 0)) <= story_state and x["id"] != "w_r0")
	var pool_c: Array = COSTUMES.filter(func(x): return int(x.get("unlock", 0)) <= story_state)
	var pool: Array = pool_w if gacha_kind == 0 else pool_c
	# まず抽選だけ行い、熱さ・昇格の調整をしてから所持に加える
	var items: Array = []
	for i in count:
		items.append(_roll(pool, count == 10 and i == 9, i == ur_slot))
	# Ver46: カットイン熱さ（SR以上でカットイン発生＝出た時点で熱い。
	# 人数が多いほど昇格しやすく、4人以上はUR率8割超えになるよう調整する）
	var heat_chars: Array = []
	for it in items:
		if _rare_rank(it["rare"]) >= 1:
			var ci := int(it["char"]) if gacha_kind == 1 else int(WEAPON_CHAR.get(it["id"], party_idx))
			if not heat_chars.has(ci): heat_chars.append(ci)
	var heat := heat_chars.size()
	var best_rank := 0
	for it in items: best_rank = max(best_rank, _rare_rank(it["rare"]))
	var upgrade_to := ""
	if heat >= 4 and best_rank < 3 and randf() < 0.85: upgrade_to = "UR"
	elif heat == 3 and best_rank < 3 and randf() < 0.30: upgrade_to = "UR"
	elif heat >= 2 and best_rank < 2 and randf() < 0.50: upgrade_to = "SSR"
	elif heat == 1 and best_rank < 2 and randf() < 0.28: upgrade_to = "SSR"
	if upgrade_to != "":
		var cand: Array = pool.filter(func(x): return x["rare"] == upgrade_to)
		if not cand.is_empty():
			var low_i := 0
			for i in items.size():
				if _rare_rank(items[i]["rare"]) < _rare_rank(items[low_i]["rare"]): low_i = i
			items[low_i] = cand[randi() % cand.size()]
	# Ver46: ごくまれな昇格（詳細は画面・説明文に出さない）
	var premier_idx := -1
	var premier_from := {}
	if randf() < 0.008:
		var low_i2 := 0
		for i in items.size():
			if _rare_rank(items[i]["rare"]) < _rare_rank(items[low_i2]["rare"]): low_i2 = i
		if _rare_rank(items[low_i2]["rare"]) < 2:
			var target := "UR" if randf() < 0.30 else "SSR"
			var cand2: Array = pool.filter(func(x): return x["rare"] == target)
			if not cand2.is_empty():
				premier_from = items[low_i2]
				items[low_i2] = cand2[randi() % cand2.size()]
				premier_idx = low_i2
	var lines: Array = []
	var results: Array = []
	for i in items.size():
		var it: Dictionary = items[i]
		if gacha_kind == 0:
			owned_weapons[it["id"]] = int(owned_weapons.get(it["id"], 0)) + 1
			var sub := "攻撃%.0f" % _weapon_eff_atk(it)
			if owned_weapons[it["id"]] > 1: sub += " 共鳴%d" % owned_weapons[it["id"]]
			lines.append("【%s】%s（%s）" % [it["rare"], it["name"], sub])
			results.append({"rare": it["rare"], "name": it["name"], "sub": sub, "kind": 0, "char": int(WEAPON_CHAR.get(it["id"], party_idx)), "premier": i == premier_idx, "premier_from": premier_from if i == premier_idx else {}})
		else:
			owned_costumes[it["id"]] = int(owned_costumes.get(it["id"], 0)) + 1
			var sub2 := "攻撃+%.0f%% %s" % [_costume_eff_bonus(it) * 100.0, _costume_effect(it)[2]]
			if owned_costumes[it["id"]] > 1: sub2 += " 共鳴%d" % owned_costumes[it["id"]]
			lines.append("【%s】%s（%s）" % [it["rare"], it["name"], sub2])
			results.append({"rare": it["rare"], "name": it["name"], "sub": sub2, "kind": 1, "char": int(it["char"]), "premier": i == premier_idx, "premier_from": premier_from if i == premier_idx else {}})
	gacha_result = "
".join(lines)
	_update_hud(); save_game()
	_play_gacha_anim(results)

func _rare_color(rare: String) -> Color:
	match rare:
		"UR": return Color(1.0, 0.55, 0.95)
		"SSR": return Color(1.0, 0.82, 0.25)
		"SR": return Color(0.72, 0.45, 1.0)
		_: return Color(0.4, 0.65, 1.0)

func _rare_rank(rare: String) -> int:
	match rare:
		"UR": return 3
		"SSR": return 2
		"SR": return 1
		_: return 0

# Ver35: ガチャ演出（星門→本家イラスト斜め帯カットイン連続→期待度色へ変化／UR降臨→順次開示）
# 上部テロップ・総人数表示は出さない（ネタバレ防止）。熱さは光・音・画面効果の段階変化だけで表す

func _cutin_heat_color(heat: int) -> Color:
	if heat >= 7: return Color(1.0, 0.45, 0.95)
	if heat >= 3: return Color(1.0, 0.35, 0.2)
	if heat == 2: return Color(1.0, 0.65, 0.2)
	return Color(0.55, 0.8, 1.0)

# Ver32: 本家イラスト斜め帯カットイン（顔を大きく寄せ、下に斜め文字帯。参考構図のみ）
func _make_cutin_band(idx: int, w: float, h: float, heat: int, heat_col: Color) -> Control:
	var accents := [Color(0.95, 0.35, 0.30), Color(0.35, 0.65, 1.0), Color(1.0, 0.55, 0.80), Color(0.65, 0.40, 1.0), Color(1.0, 0.45, 0.25), Color(0.45, 0.85, 1.0), Color(1.0, 0.70, 0.45)]
	var root := Control.new(); root.size = Vector2(w, h); root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shadow := ColorRect.new(); shadow.position = Vector2(10, 12); shadow.size = Vector2(w, h)
	shadow.color = Color(0, 0, 0, 0.6); shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(shadow)
	var clip := Control.new(); clip.size = Vector2(w, h); clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(clip)
	var tex := TextureRect.new()
	# 顔の目元〜口元が帯に入るよう、帯の縦横比で切り取り範囲を下寄せに固定（文字帯に口が隠れない）
	var base_tex := _cutin_texture(idx)
	if base_tex:
		var iw := float(base_tex.get_width()); var ih := float(base_tex.get_height())
		var atlas := AtlasTexture.new(); atlas.atlas = base_tex
		if w / h < iw / ih:
			# 縦長帯（4人以上）: 顔中心を軸に横を切り取る（歪ませない）
			var focus_x: float = [0.52, 0.49, 0.55, 0.55, 0.58, 0.66, 0.59][idx]
			var region_w := clampf(ih * w / h, 40.0, iw)
			atlas.region = Rect2(clampf(iw * focus_x - region_w / 2.0, 0.0, iw - region_w), 0, region_w, ih)
		else:
			var region_h := clampf(iw * h / w, 40.0, ih)
			atlas.region = Rect2(0, (ih - region_h) * 0.60, iw, region_h)
		tex.texture = atlas
	tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex.stretch_mode = TextureRect.STRETCH_SCALE
	tex.size = Vector2(w, h)
	tex.mouse_filter = Control.MOUSE_FILTER_IGNORE; clip.add_child(tex)
	# 熱さの光（人数が多いほど濃い。色は熱さ色でレアリティを漏らさない）
	var glow := ColorRect.new(); glow.size = Vector2(w, h)
	glow.color = Color(heat_col.r, heat_col.g, heat_col.b, 0.05 + 0.022 * float(heat))
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE; clip.add_child(glow)
	# 星屑（熱さで増える）
	var rng := RandomNumberGenerator.new(); rng.seed = 2000 + idx * 41 + heat * 131
	for i in 6 + heat * 5:
		var sp := Label.new(); sp.text = "★"
		sp.position = Vector2(rng.randf_range(30, w - 60), rng.randf_range(4, maxf(10.0, h - 70)))
		sp.add_theme_font_size_override("font_size", int(rng.randf_range(14, 34)))
		sp.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE; clip.add_child(sp)
	# 下の斜め文字帯（アクセント色＋黒フチ。名前・セリフはここに全文字収める）
	var th := clampf(h * 0.30, 36.0 if heat >= 4 else 44.0, 104.0)
	var plate := ColorRect.new(); plate.position = Vector2(0, h - th); plate.size = Vector2(w, th)
	plate.color = accents[idx].darkened(0.12); plate.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(plate)
	var edge := ColorRect.new(); edge.position = Vector2(0, h - th - 5); edge.size = Vector2(w, 5)
	edge.color = Color(0, 0, 0, 0.95); edge.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(edge)
	var edge2 := ColorRect.new(); edge2.position = Vector2(0, h - 5); edge2.size = Vector2(w, 5)
	edge2.color = Color(0, 0, 0, 0.95); edge2.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(edge2)
	# 帯の上下フチ（白＋熱さ色）
	for yy in [0.0, h - 7.0]:
		var fr := ColorRect.new(); fr.position = Vector2(0, yy); fr.size = Vector2(w, 7)
		fr.color = heat_col; fr.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(fr)
	return root

func _play_gacha_anim(results: Array) -> void:
	if gacha_anim_layer and is_instance_valid(gacha_anim_layer): gacha_anim_layer.queue_free()
	var best := "R"
	for r in results:
		var rr: String = r["rare"]
		if bool(r.get("premier", false)) and not (r.get("premier_from", {}) as Dictionary).is_empty():
			rr = r["premier_from"]["rare"]
		if _rare_rank(rr) > _rare_rank(best): best = rr
	var col := _rare_color(best)
	var promote := true  # Ver28: 期待度色への変化はカットインの後に行う（結果ネタバレ防止）
	var start_col: Color = Color(0.72, 0.45, 1.0)
	# カットイン対象: 衣装は全レアリティ、武器はSSR/UR。人数は異なるキャラ数
	var cutin_chars: Array = []
	var cutin_best := {}
	for r in results:
		var eligible: bool = _rare_rank(r["rare"]) >= 1  # Ver46: SR以上でカットイン＝出た時点で熱い
		if not eligible: continue
		var ci := int(r.get("char", party_idx))
		if not cutin_chars.has(ci): cutin_chars.append(ci)
		if not cutin_best.has(ci) or _rare_rank(r["rare"]) > _rare_rank(cutin_best[ci]["rare"]): cutin_best[ci] = r
	var heat := cutin_chars.size()
	var layer := CanvasLayer.new(); layer.layer = 20; add_child(layer)
	gacha_anim_layer = layer
	var bg := ColorRect.new(); bg.size = Vector2(1280, 720); bg.color = Color(0.02, 0.02, 0.08, 0.0)
	layer.add_child(bg)
	var door_l := ColorRect.new(); door_l.position = Vector2(340, 60); door_l.size = Vector2(300, 600)
	var door_r := ColorRect.new(); door_r.position = Vector2(640, 60); door_r.size = Vector2(300, 600)
	for d in [door_l, door_r]:
		d.color = Color(0.10, 0.12, 0.30, 1.0); layer.add_child(d)
	var gate_label := Label.new(); gate_label.text = "星 門"
	gate_label.position = Vector2(540, 90); gate_label.add_theme_font_size_override("font_size", 64)
	gate_label.add_theme_color_override("font_color", Color(1, 0.9, 0.55))
	layer.add_child(gate_label)
	var pillar := ColorRect.new(); pillar.position = Vector2(615, 0); pillar.size = Vector2(50, 720)
	pillar.color = Color(start_col.r, start_col.g, start_col.b, 0.0); layer.add_child(pillar)
	var flash := ColorRect.new(); flash.size = Vector2(1280, 720); flash.color = Color(1, 1, 1, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(flash)
	# 星屑は昇格前は紫（ネタバレ防止）。昇格の瞬間に期待度色へ変色
	var stars: Array = []
	for i in 36:
		var st := Label.new(); st.text = "★"
		st.position = Vector2(randf_range(80, 1200), randf_range(-80, 200))
		st.add_theme_font_size_override("font_size", int(randf_range(16, 40)))
		st.add_theme_color_override("font_color", Color(1, 1, 1))
		st.modulate = Color(start_col.r, start_col.g, start_col.b, 0.0)
		layer.add_child(st); stars.append(st)
	var cards: Array = []
	var n := results.size()
	for i in n:
		var r: Dictionary = results[i]
		var card := Panel.new()
		var cw := 200.0 if n > 1 else 340.0
		var chh := 250.0 if n > 1 else 420.0
		if n > 1:
			card.position = Vector2(90 + (i % 5) * 222, 110 + (i / 5) * 280)
		else:
			card.position = Vector2(470, 150)
		card.size = Vector2(cw, chh)
		var disp_rare: String = r["rare"]; var disp_name: String = r["name"]; var disp_sub: String = r["sub"]
		if bool(r.get("premier", false)) and not (r.get("premier_from", {}) as Dictionary).is_empty():
			var pf: Dictionary = r["premier_from"]
			disp_rare = pf["rare"]; disp_name = pf["name"]
			disp_sub = "攻撃%.0f" % pf["atk"] if int(r.get("kind", 0)) == 0 else "攻撃+%.0f%%" % (pf["bonus"] * 100.0)
		var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.07, 0.08, 0.20, 0.98)
		sb.border_color = _rare_color(disp_rare)
		sb.set_border_width_all(6 if disp_rare == "UR" else 4)
		sb.set_corner_radius_all(14)
		card.add_theme_stylebox_override("panel", sb)
		var rl := Label.new(); rl.text = disp_rare
		rl.position = Vector2(0, 18); rl.size = Vector2(cw, 60); rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.add_theme_font_size_override("font_size", 44 if n == 1 else 34)
		rl.add_theme_color_override("font_color", _rare_color(disp_rare)); card.add_child(rl)
		var nl := Label.new(); nl.text = disp_name
		nl.position = Vector2(6, chh * 0.38); nl.size = Vector2(cw - 12, 90)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.add_theme_font_size_override("font_size", 30 if n == 1 else 22); card.add_child(nl)
		var sl2 := Label.new(); sl2.text = disp_sub
		sl2.position = Vector2(0, chh - 58); sl2.size = Vector2(cw, 40); sl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl2.add_theme_font_size_override("font_size", 24 if n == 1 else 19)
		sl2.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0)); card.add_child(sl2)
		card.modulate.a = 0.0; card.pivot_offset = Vector2(cw / 2, chh / 2); card.scale = Vector2(0.6, 0.6)
		layer.add_child(card); cards.append(card)
	var has_premier0 := false
	for r in results:
		if bool(r.get("premier", false)): has_premier0 = true
	var cutin_banner: Label = null
	if best == "UR" and not has_premier0:
		cutin_banner = Label.new(); cutin_banner.text = "★ UR降臨 ★"
		cutin_banner.position = Vector2(240, 300); cutin_banner.size = Vector2(800, 110)
		cutin_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cutin_banner.add_theme_font_size_override("font_size", 84)
		cutin_banner.add_theme_color_override("font_color", Color(1, 0.75, 0.95))
		cutin_banner.add_theme_color_override("font_shadow_color", Color(0.4, 0, 0.5, 0.95))
		cutin_banner.add_theme_constant_override("shadow_offset_x", 4); cutin_banner.add_theme_constant_override("shadow_offset_y", 4)
		cutin_banner.modulate.a = 0.0; layer.add_child(cutin_banner)
	# Ver35: 本家イラスト斜め帯カットインは1画面1人ずつ全画面で連続切り替え（パチスロ発展演出風。テロップ・総人数表示なし）
	var cutin_root := Control.new(); cutin_root.size = Vector2(1280, 720)
	cutin_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cutin_root)
	var cutin_nodes: Array = []
	var cutin_final_x: Array = []
	if heat > 0:
		var dim := ColorRect.new(); dim.size = Vector2(1280, 720); dim.color = Color(0, 0, 0, 0.94); dim.mouse_filter = Control.MOUSE_FILTER_IGNORE; cutin_root.add_child(dim)
		# 背景の斜め光帯（総人数で変えない=ネタバレ防止。中立の紫）
		for bi in 5:
			var band := ColorRect.new(); band.size = Vector2(1650, 52)
			band.position = Vector2(-190, 60 + bi * 112.0)
			band.rotation = -0.10
			band.color = Color(0.55, 0.45, 1.0, 0.13)
			band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cutin_root.add_child(band)
		# 常に1人分を全画面で大きく（帯1420x380を斜めに横切らせる）
		var bw := 1420.0; var bh := 380.0; var top_y := 150.0
		for k in heat:
			var ci2: int = cutin_chars[k]
			var holder := Control.new()
			holder.size = Vector2(bw, bh)
			holder.pivot_offset = Vector2(bw / 2.0, bh / 2.0)
			var fx := 640.0 - bw / 2.0
			holder.position = Vector2(fx + (1500.0 if k % 2 == 0 else -1500.0), top_y)
			holder.rotation = -0.085
			holder.modulate.a = 0.0
			# 後半の人ほど光・星屑を濃く（発展演出の熱さ上昇。色は熱さ色でレアリティを漏らさない）
			holder.add_child(_make_cutin_band(ci2, bw, bh, k + 1, _cutin_heat_color(k + 1)))
			var th2 := clampf(bh * 0.30, 44.0, 104.0)
			var name_l := Label.new()
			name_l.text = party[ci2]["name"] + "　「" + CUTIN_LINES[ci2] + "」"
			name_l.position = Vector2(90, bh - th2); name_l.size = Vector2(bw - 180, th2)
			name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			name_l.add_theme_font_size_override("font_size", 52)
			name_l.add_theme_color_override("font_color", Color(1, 1, 1))
			name_l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
			name_l.add_theme_constant_override("shadow_offset_x", 3); name_l.add_theme_constant_override("shadow_offset_y", 3)
			holder.add_child(name_l)
			cutin_root.add_child(holder)
			cutin_nodes.append(holder); cutin_final_x.append(fx)
	cutin_root.modulate.a = 0.0
	var skip_label := Label.new(); skip_label.text = "タップでスキップ"
	skip_label.position = Vector2(1060, 676); skip_label.add_theme_font_size_override("font_size", 20)
	skip_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.75)); layer.add_child(skip_label)
	# タイムライン（素の演出: 単発約2.6〜3.9秒、10連約4.4〜5.7秒。カットインは別枠で加算）
	var tw := create_tween(); gacha_anim_tween = tw
	tw.tween_callback(func(): _play_se(392.0, 0.5, 0.18))
	tw.tween_property(bg, "color:a", 1.0, 0.25)
	tw.parallel().tween_property(pillar, "color:a", 0.85, 0.45)
	tw.tween_property(door_l, "position:x", 40.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(door_r, "position:x", 940.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(gate_label, "modulate:a", 0.0, 0.5)
	tw.parallel().tween_property(pillar, "size:x", 220.0, 0.7)
	tw.parallel().tween_property(pillar, "position:x", 530.0, 0.7)
	for st in stars:
		tw.parallel().tween_property(st, "modulate:a", 1.0, 0.5)
		tw.parallel().tween_property(st, "position:y", st.position.y + randf_range(240, 480), 0.7)
	if heat > 0:
		tw.tween_property(cutin_root, "modulate:a", 1.0, 0.15)
		# Ver35: 1画面1人ずつどーんと切り替え。次が入る時に前がフェードアウト（後半ほど光・音が派手。総人数は漏らさない）
		for k2 in cutin_nodes.size():
			var holder2: Control = cutin_nodes[k2]
			var kk := k2
			var voice_idx: int = cutin_chars[k2]
			var pitch := 523.0 * pow(1.12, float(k2))
			var is_last := k2 == cutin_nodes.size() - 1
			tw.tween_callback(func():
				_play_cutin_voice(voice_idx)
				_play_se(pitch, 0.45, 0.20 + 0.02 * float(kk))
				if kk >= 2: _play_se(pitch * 1.5, 0.5, 0.16)
				if is_last and heat >= 3:
					shake_t = max(shake_t, 0.35 if heat < 7 else 0.7)
					_play_se(784.0, 0.6, 0.24); _play_se(988.0, 0.6, 0.22); _play_se(1175.0, 0.8, 0.22)
				flash.color.a = minf(0.55, 0.10 + 0.07 * float(kk))
				var ft := create_tween(); ft.tween_property(flash, "color:a", 0.0, 0.30)
			)
			tw.tween_property(holder2, "position:x", cutin_final_x[k2], 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(holder2, "modulate:a", 1.0, 0.18)
			if k2 > 0:
				var prev: Control = cutin_nodes[k2 - 1]
				tw.parallel().tween_property(prev, "modulate:a", 0.0, 0.32)
				tw.parallel().tween_property(prev, "position:x", cutin_final_x[k2 - 1] + (-1500.0 if (k2 - 1) % 2 == 0 else 1500.0), 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tw.tween_interval(maxf(1.20 if is_last and heat >= 3 else 1.05, CUTIN_VOICE_LEN[voice_idx] + 0.15))  # 表示1秒以上＋ボイス終了まで保持
		tw.tween_property(cutin_root, "modulate:a", 0.0, 0.3)
	if promote:
		tw.tween_callback(func(): _play_se(880.0, 0.45, 0.22))
		tw.tween_property(pillar, "color", Color(col.r, col.g, col.b, 0.95), 0.35)
		for st2 in stars:
			tw.parallel().tween_property(st2, "modulate", Color(col.r, col.g, col.b, 1.0), 0.35)
		tw.parallel().tween_property(flash, "color:a", 0.5, 0.1)
		tw.tween_property(flash, "color:a", 0.0, 0.25)
	if best == "UR" and not has_premier0:
		tw.tween_callback(func(): shake_t = max(shake_t, 0.45); _play_se(1046.0, 0.6, 0.24); _play_se(1318.0, 0.7, 0.2))
		if cutin_banner:
			tw.parallel().tween_property(cutin_banner, "modulate:a", 1.0, 0.2)
			tw.tween_interval(0.4)
			tw.tween_property(cutin_banner, "modulate:a", 0.0, 0.25)
	for i in n:
		var card: Panel = cards[i]
		tw.tween_callback(func(): _play_se(660.0, 0.18, 0.1))
		tw.tween_property(card, "modulate:a", 1.0, 0.12)
		tw.parallel().tween_property(card, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if i < n - 1: tw.tween_interval(0.08)
	var premier_r: Dictionary = {}
	for r in results:
		if bool(r.get("premier", false)): premier_r = r
	if not premier_r.is_empty():
		# 一瞬フリーズ（何も動かない間）
		tw.tween_interval(0.85)
		var crack_root := Control.new(); crack_root.size = Vector2(1280, 720)
		crack_root.mouse_filter = Control.MOUSE_FILTER_IGNORE; crack_root.modulate.a = 0.0
		layer.add_child(crack_root)
		var dark := ColorRect.new(); dark.size = Vector2(1280, 720); dark.color = Color(0, 0, 0, 0.55)
		dark.mouse_filter = Control.MOUSE_FILTER_IGNORE; crack_root.add_child(dark)
		var crng := RandomNumberGenerator.new(); crng.seed = 46046
		for ci in 26:
			var crack := ColorRect.new()
			var ang := crng.randf() * TAU
			var len_c := crng.randf_range(180.0, 720.0)
			crack.size = Vector2(len_c, crng.randf_range(2.0, 5.0))
			crack.position = Vector2(640, 360)
			crack.pivot_offset = Vector2(0, crack.size.y / 2.0)
			crack.rotation = ang
			crack.color = Color(1, 1, 1, crng.randf_range(0.55, 0.95))
			crack.mouse_filter = Control.MOUSE_FILTER_IGNORE
			crack_root.add_child(crack)
			var crack2 := ColorRect.new()
			crack2.size = Vector2(len_c * 0.45, 2.0)
			crack2.position = Vector2(640, 360) + Vector2(cos(ang), sin(ang)) * len_c * 0.45
			crack2.rotation = ang + crng.randf_range(-0.9, 0.9)
			crack2.color = Color(0.85, 0.95, 1.0, 0.8)
			crack2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			crack_root.add_child(crack2)
		var title_tex: Texture2D = load("res://title_art.jpg")
		var title_rect := TextureRect.new()
		if title_tex: title_rect.texture = title_tex
		title_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		title_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		title_rect.size = Vector2(1280, 720); title_rect.position = Vector2(1280, 0)
		title_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(title_rect)
		var big_card := Panel.new(); big_card.size = Vector2(460, 520)
		big_card.position = Vector2(410, 100); big_card.pivot_offset = Vector2(230, 260)
		big_card.scale = Vector2(2.6, 2.6); big_card.modulate.a = 0.0
		var bsb := StyleBoxFlat.new(); bsb.bg_color = Color(0.07, 0.08, 0.20, 0.98)
		bsb.border_color = _rare_color(premier_r["rare"]); bsb.set_border_width_all(8); bsb.set_corner_radius_all(18)
		big_card.add_theme_stylebox_override("panel", bsb)
		var brl := Label.new(); brl.text = premier_r["rare"]
		brl.position = Vector2(0, 30); brl.size = Vector2(460, 90); brl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		brl.add_theme_font_size_override("font_size", 72)
		brl.add_theme_color_override("font_color", _rare_color(premier_r["rare"])); big_card.add_child(brl)
		var bnl := Label.new(); bnl.text = premier_r["name"]
		bnl.position = Vector2(16, 190); bnl.size = Vector2(428, 150); bnl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bnl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bnl.add_theme_font_size_override("font_size", 44); big_card.add_child(bnl)
		var bsl := Label.new(); bsl.text = premier_r["sub"]
		bsl.position = Vector2(0, 420); bsl.size = Vector2(460, 56); bsl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bsl.add_theme_font_size_override("font_size", 30)
		bsl.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0)); big_card.add_child(bsl)
		layer.add_child(big_card)
		tw.tween_callback(func():
			shake_t = max(shake_t, 0.65)
			_play_se(2093.0, 0.5, 0.26); _play_se(1568.0, 0.7, 0.2); _play_se(1046.0, 0.9, 0.18))
		tw.tween_property(crack_root, "modulate:a", 1.0, 0.08)
		tw.tween_interval(0.75)
		tw.tween_property(title_rect, "position:x", 0.0, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(crack_root, "modulate:a", 0.0, 0.38)
		tw.tween_callback(func(): _play_se(880.0, 0.6, 0.22); _play_se(1318.0, 0.8, 0.2))
		tw.tween_interval(1.15)
		tw.tween_property(title_rect, "modulate:a", 0.0, 0.30)
		tw.parallel().tween_property(big_card, "modulate:a", 1.0, 0.12)
		tw.parallel().tween_property(big_card, "scale", Vector2.ONE, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func(): shake_t = max(shake_t, 0.4); _play_se(1046.0, 0.7, 0.24); _play_se(1568.0, 0.9, 0.2))
		tw.tween_interval(1.5)
	else:
		tw.tween_interval(0.9)
	tw.tween_callback(func(): _finish_gacha_anim(layer))
	var has_premier := false
	for r in results:
		if bool(r.get("premier", false)): has_premier = true
	if has_premier: skip_label.visible = false  # Ver46: この演出はスキップできない
	var skip_b := Button.new(); skip_b.size = Vector2(1280, 720); skip_b.flat = true
	skip_b.disabled = has_premier
	skip_b.focus_mode = Control.FOCUS_NONE
	layer.add_child(skip_b)
	skip_b.pressed.connect(func(): _finish_gacha_anim(layer))


func _finish_gacha_anim(layer: CanvasLayer) -> void:
	if not is_instance_valid(layer): return
	if gacha_anim_tween and gacha_anim_tween.is_valid(): gacha_anim_tween.kill()
	if gacha_anim_layer == layer: gacha_anim_layer = null
	layer.queue_free()
	_refresh_menu()

func _refresh_gacha() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "ガチャ（1回100／10連SR以上1枠確定）"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 27)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "メニューへ"
	back_b.position = Vector2(560, 14); back_b.size = Vector2(216, 50)
	back_b.add_theme_font_size_override("font_size", 22)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)
	for i in 2:
		var kb := Button.new(); kb.text = "%s%sガチャ" % ["▶" if gacha_kind == i else "　", "武器" if i == 0 else "衣装"]
		kb.position = Vector2(24 + i*220, 72); kb.size = Vector2(210, 52)
		kb.add_theme_font_size_override("font_size", 23)
		var ki := i
		kb.pressed.connect(func(): gacha_kind = ki; _refresh_menu())
		menu_panel.add_child(kb)
	var gem_l := Label.new(); gem_l.text = "所持ジェム %d" % gems
	gem_l.position = Vector2(500, 84); gem_l.add_theme_font_size_override("font_size", 23)
	menu_panel.add_child(gem_l)
	for i in 2:
		var pb := Button.new(); pb.text = "1回引く（100）" if i == 0 else "10連（1000）"
		pb.position = Vector2(24 + i*220, 140); pb.size = Vector2(210, 56)
		pb.add_theme_font_size_override("font_size", 23)
		var cnt := 1 if i == 0 else 10
		pb.pressed.connect(func(): _pull_gacha(cnt))
		menu_panel.add_child(pb)
	# Ver44: UR確定10連ボタン（各1回限り・無料。回した後は受取済み表示で押せない）
	for i in 2:
		var ub := Button.new()
		var used: bool = ur10_weapon_used if i == 0 else ur10_costume_used
		ub.text = "%sUR確定10連\n%s" % ["武器" if i == 0 else "衣装", "受取済み" if used else "無料・1回限り"]
		ub.position = Vector2(24 + i * 368, 202); ub.size = Vector2(356, 44)
		ub.add_theme_font_size_override("font_size", 18)
		ub.disabled = used
		var uk := i
		ub.pressed.connect(func(): _pull_ur10(uk))
		menu_panel.add_child(ub)
	var res := Label.new(); res.text = gacha_result
	res.position = Vector2(24, 252); res.size = Vector2(752, 238); res.clip_text = true
	res.add_theme_font_size_override("font_size", 16)
	res.add_theme_constant_override("line_spacing", 0)
	menu_panel.add_child(res)
	var rate_l := Label.new()
	var pool_now: Array = (WEAPONS if gacha_kind == 0 else COSTUMES).filter(func(x): return int(x.get("unlock", 0)) <= story_state)
	var ur_names: Array = []
	var ssr_names: Array = []
	for x in pool_now:
		if x["rare"] == "UR": ur_names.append(x["name"])
		elif x["rare"] == "SSR": ssr_names.append(x["name"])
	var ssr_half := 2
	rate_l.text = "排出率 UR3%% SSR10%% SR32%% R55%%（10連10枠目はSR以上）\nUR: %s\nSSR: %s\n　%s" % ["・".join(ur_names), "・".join(ssr_names.slice(0, ssr_half)), "・".join(ssr_names.slice(ssr_half))]
	rate_l.position = Vector2(24, 498); rate_l.size = Vector2(456, 100); rate_l.clip_text = true
	rate_l.autowrap_mode = TextServer.AUTOWRAP_ARBITRARY  # Ver44: 日本語の長い行も折り返す
	rate_l.add_theme_font_size_override("font_size", 14)
	rate_l.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	menu_panel.add_child(rate_l)
	var eq_b := Button.new(); eq_b.text = "最強装備を自動装備\n（武器は1人1本）"
	eq_b.position = Vector2(496, 508); eq_b.size = Vector2(280, 60)
	eq_b.add_theme_font_size_override("font_size", 19)
	eq_b.pressed.connect(func():
		# 武器: 共鳴込み実効攻撃の高い順に、所持数の範囲で1人1本ずつ割り当て
		var copies: Array = []
		for w in WEAPONS:
			for k in mini(int(owned_weapons.get(w["id"], 0)), 7):
				copies.append(w)
		copies.sort_custom(func(a, b): return _weapon_eff_atk(a) > _weapon_eff_atk(b))
		var order: Array = [0, 1, 2, 3, 4, 5, 6]
		order.sort_custom(func(a, b): return party[a]["atk"] > party[b]["atk"])
		for i in 7:
			equip_weapon[order[i]] = copies[i]["id"] if i < copies.size() else ""
		# 衣装: キャラごとに共鳴込みボーナス最大のものを装備
		for i in 7:
			var best_c := ""; var best_b := -1.0
			for c in COSTUMES:
				if c["char"] == i and owned_costumes.has(c["id"]) and _costume_eff_bonus(c) > best_b: best_b = _costume_eff_bonus(c); best_c = c["id"]
			equip_costume[i] = best_c
		show_msg("最強装備を装備した"); _build_visual(party_idx); _add_weapon_visual(party_idx); save_game(); _refresh_menu())
	menu_panel.add_child(eq_b)
	_style_menu_cards()


# ===== Ver44: メールボックス =====
func _unclaimed_mail_count() -> int:
	var n := 0
	for m in MAIL_DEFS: if not mail_claimed.has(m["id"]): n += 1
	return n

func _claim_mail(mid: String) -> void:
	if mail_claimed.has(mid): return
	for m in MAIL_DEFS:
		if m["id"] == mid:
			gems += int(m.get("gems", 0))
			mail_claimed.append(mid)
			_update_hud(); save_game()
			show_msg("「%s」を受け取った！ジェム+%d（所持%d）" % [m["title"], int(m.get("gems", 0)), gems])
			_play_se(880.0, 0.25, 0.15)
			_refresh_menu()
			return

func _refresh_mailbox() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "メールボックス（プレゼント受取）"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	_menu_back_button()
	var y := 84
	if MAIL_DEFS.is_empty():
		var none := Label.new(); none.text = "メールはありません"
		none.position = Vector2(24, y); none.add_theme_font_size_override("font_size", 22)
		menu_panel.add_child(none)
	for m in MAIL_DEFS:
		var claimed: bool = mail_claimed.has(m["id"])
		var head := Label.new()
		head.text = "%s%s　ジェム%d個" % ["【受取済み】" if claimed else "【未受取】", m["title"], int(m.get("gems", 0))]
		head.position = Vector2(24, y); head.add_theme_font_size_override("font_size", 24)
		head.add_theme_color_override("font_color", Color(0.6, 0.65, 0.75) if claimed else Color(1.0, 0.88, 0.45))
		menu_panel.add_child(head)
		var body := Label.new(); body.text = m["body"]
		body.position = Vector2(24, y + 36); body.size = Vector2(520, 96)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		body.add_theme_font_size_override("font_size", 19)
		menu_panel.add_child(body)
		var cb := Button.new(); cb.text = "受取済み" if claimed else "受け取る"
		cb.position = Vector2(580, y + 24); cb.size = Vector2(180, 56)
		cb.add_theme_font_size_override("font_size", 23)
		cb.disabled = claimed
		var mid: String = m["id"]
		cb.pressed.connect(func(): _claim_mail(mid))
		menu_panel.add_child(cb)
		y += 150
	var gem_l := Label.new(); gem_l.text = "所持ジェム %d" % gems
	gem_l.position = Vector2(24, 530); gem_l.add_theme_font_size_override("font_size", 22)
	menu_panel.add_child(gem_l)
	_style_menu_cards()

# ===== Ver44: サーバーセーブ／アカウント =====
func _init_server_sync() -> void:
	sync_http = HTTPRequest.new(); sync_http.timeout = 10.0; add_child(sync_http)
	sync_http.request_completed.connect(_on_sync_done)
	acct_http = HTTPRequest.new(); acct_http.timeout = 10.0; add_child(acct_http)
	acct_http.request_completed.connect(_on_acct_done)
	if FileAccess.file_exists("user://session.json"):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://session.json"))
		if typeof(d) == TYPE_DICTIONARY and str(d.get("token", "")) != "":
			acct_name = str(d.get("name", "")); acct_token = str(d.get("token", ""))
			server_rev = int(d.get("rev", server_rev))
			sync_status = "%s でログイン中（サーバー同期ON）" % acct_name
			sync_dirty = true; sync_t = 3.0

func _write_session() -> void:
	var f := FileAccess.open("user://session.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"name": acct_name, "token": acct_token, "rev": server_rev}))

func _stamp_local_rev() -> void:
	# 同期成功後、端末セーブのリビジョン表示だけを合わせる（再同期は起こさない）
	if not FileAccess.file_exists("user://save.json"): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
	if typeof(d) != TYPE_DICTIONARY: return
	d["_server_rev"] = server_rev; d["_server_account"] = acct_name
	var f := FileAccess.open("user://save.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))

func _sync_tick(delta: float) -> void:
	if acct_token == "" or sync_busy or not sync_dirty: return
	sync_t -= delta
	if sync_t > 0.0: return
	if not FileAccess.file_exists("user://save.json"): return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
	if typeof(d) != TYPE_DICTIONARY: return
	d["_server_rev"] = server_rev; d["_server_account"] = acct_name
	sync_busy = true; sync_dirty = false
	var err := sync_http.request(ACCT_URL + "/api/save", ["Content-Type: application/json"],
		HTTPClient.METHOD_POST, JSON.stringify({"name": acct_name, "token": acct_token, "rev": server_rev, "data": d}))
	if err != OK:
		sync_busy = false; sync_dirty = true; sync_t = 15.0
		sync_status = "サーバーへ接続できません（端末セーブで継続中）"

func _on_sync_done(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	sync_busy = false
	var d: Variant = JSON.parse_string(body.get_string_from_utf8()) if body.size() > 0 else null
	if result == HTTPRequest.RESULT_SUCCESS and code == 200 and typeof(d) == TYPE_DICTIONARY:
		server_rev = int(d.get("rev", server_rev))
		_write_session(); _stamp_local_rev()
		sync_status = "%s でログイン中（同期済み rev.%d）" % [acct_name, server_rev]
	elif code == 409:
		sync_status = "別の端末の新しいセーブがあります。タイトルから再ログインするとそちらを読み込みます"
		show_msg("サーバーに新しいセーブがあります（上書き防止で同期停止）")
	elif code == 401:
		sync_status = "セッションが切れました（別端末ログイン等）。アカウント画面で再ログインしてください"
		acct_token = ""
	else:
		sync_dirty = true; sync_t = 20.0
		sync_status = "同期に失敗（あとで自動再試行）"

func _acct_request(path: String, payload: Dictionary) -> void:
	acct_status = "通信中…"
	var err := acct_http.request(ACCT_URL + path, ["Content-Type: application/json"],
		HTTPClient.METHOD_POST, JSON.stringify(payload))
	if err != OK: acct_status = "通信を開始できませんでした"
	if menu_open and menu_tab == 9: _refresh_menu()

func _valid_acct_input() -> bool:
	var nm := acct_input_name.strip_edges()
	if nm == "" or nm.length() > 16:
		acct_status = "ユーザー名は1〜16文字で入力してください"; return false
	if acct_input_pass.length() != 6:
		acct_status = "パスワードは半角英数字6文字です"; return false
	for ch in acct_input_pass:
		if not (ch >= "a" and ch <= "z" or ch >= "A" and ch <= "Z" or ch >= "0" and ch <= "9"):
			acct_status = "パスワードは半角英数字6文字です"; return false
	return true

func _on_acct_done(result: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	var d: Variant = JSON.parse_string(body.get_string_from_utf8()) if body.size() > 0 else null
	if result != HTTPRequest.RESULT_SUCCESS or typeof(d) != TYPE_DICTIONARY:
		acct_status = "サーバーに接続できませんでした（無料枠の上限や通信環境を確認）"
		if menu_open and menu_tab == 9: _refresh_menu()
		return
	if code != 200:
		var msgs := {"name_taken": "そのユーザー名は既に使われています", "no_account": "アカウントがありません（新規登録してください）",
			"wrong_pass": "パスワードが違います", "bad_pass": "パスワードは半角英数字6文字です",
			"accounts_full": "アカウント上限（30人）に達しています", "locked": "失敗が続いたため5分ほど待ってください",
			"bad_name": "ユーザー名が使えません", "bad_input": "入力を確認してください"}
		acct_status = msgs.get(str(d.get("error", "")), "失敗しました（%s）" % str(d.get("error", code)))
		if menu_open and menu_tab == 9: _refresh_menu()
		return
	if not d.has("token"):  # ログアウト応答
		acct_name = ""; acct_token = ""; server_rev = -1
		DirAccess.remove_absolute("user://session.json")
		sync_status = "未ログイン（端末セーブのみ）"; acct_status = "ログアウトしました"
		if menu_open and menu_tab == 9: _refresh_menu()
		return
	acct_name = str(d.get("name", acct_input_name.strip_edges()))
	acct_token = str(d.get("token", ""))
	server_rev = int(d.get("rev", 0))
	_write_session()
	_save_saved_account(acct_name, acct_input_pass)
	var server_data: Variant = d.get("data", null)
	if typeof(server_data) == TYPE_DICTIONARY and int(server_data.get("_server_rev", -999)) != -999 or typeof(server_data) == TYPE_DICTIONARY:
		# サーバーセーブが正。今の端末セーブと違う場合はサーバー側を読み直す
		var local_rev := -999
		if FileAccess.file_exists("user://save.json"):
			var ld: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://save.json"))
			if typeof(ld) == TYPE_DICTIONARY and str(ld.get("_server_account", "")) == acct_name:
				local_rev = int(ld.get("_server_rev", -999))
		if local_rev != server_rev:
			server_data["_server_rev"] = server_rev; server_data["_server_account"] = acct_name
			var f := FileAccess.open("user://save.json", FileAccess.WRITE)
			if f: f.store_string(JSON.stringify(server_data))
			acct_status = "ログイン成功。サーバーセーブを読み込みます…"
			sync_status = "%s でログイン中（サーバー同期ON）" % acct_name
			# パッチ適用を保つためタイトル経由で読み直す（自動ログインでサーバーセーブが正になる）
			var title_scene = load("res://title.tscn").instantiate()
			get_tree().root.add_child(title_scene); queue_free()
			return
	sync_status = "%s でログイン中（サーバー同期ON）" % acct_name
	acct_status = "ログイン成功！今のセーブをサーバーへ同期します"
	save_game()  # サーバーが空／同リビジョンなら今の端末セーブを正として送る
	if menu_open and menu_tab == 9: _refresh_menu()

func _save_saved_account(nm: String, pw: String) -> void:
	var accounts: Array = []
	if FileAccess.file_exists("user://accounts.json"):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string("user://accounts.json"))
		if typeof(d) == TYPE_DICTIONARY: accounts = d.get("accounts", [])
	accounts = accounts.filter(func(a): return str(a.get("name", "")) != nm)
	accounts.append({"name": nm, "pass": pw})
	var f := FileAccess.open("user://accounts.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify({"selected": nm, "accounts": accounts}))

func _refresh_account() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "アカウント／サーバーセーブ"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	_menu_back_button()
	var st := Label.new(); st.text = sync_status + ("\n" + acct_status if acct_status != "" else "")
	st.position = Vector2(24, 58); st.size = Vector2(752, 64)
	st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	st.add_theme_font_size_override("font_size", 20)
	st.add_theme_color_override("font_color", Color(0.65, 0.95, 1.0))
	menu_panel.add_child(st)
	var name_e := LineEdit.new(); name_e.text = acct_input_name; name_e.max_length = 16
	name_e.placeholder_text = "ユーザー名（1〜16文字）"
	name_e.position = Vector2(24, 132); name_e.size = Vector2(340, 52)
	name_e.add_theme_font_size_override("font_size", 22)
	name_e.text_changed.connect(func(t): acct_input_name = t)
	menu_panel.add_child(name_e)
	var pass_e := LineEdit.new(); pass_e.text = acct_input_pass; pass_e.max_length = 6
	pass_e.secret = true; pass_e.placeholder_text = "パスワード（半角英数字6文字）"
	pass_e.position = Vector2(380, 132); pass_e.size = Vector2(340, 52)
	pass_e.add_theme_font_size_override("font_size", 22)
	pass_e.text_changed.connect(func(t): acct_input_pass = t)
	menu_panel.add_child(pass_e)
	var login_b := Button.new(); login_b.text = "ログイン"
	login_b.position = Vector2(24, 198); login_b.size = Vector2(220, 56)
	login_b.add_theme_font_size_override("font_size", 23)
	login_b.pressed.connect(func():
		if _valid_acct_input(): _acct_request("/api/login", {"name": acct_input_name.strip_edges(), "pass": acct_input_pass})
		elif menu_tab == 9: _refresh_menu())
	menu_panel.add_child(login_b)
	var reg_b := Button.new(); reg_b.text = "新規登録（今のセーブを引き継ぐ）"
	reg_b.position = Vector2(260, 198); reg_b.size = Vector2(340, 56)
	reg_b.add_theme_font_size_override("font_size", 21)
	reg_b.pressed.connect(func():
		if _valid_acct_input(): _acct_request("/api/register", {"name": acct_input_name.strip_edges(), "pass": acct_input_pass})
		elif menu_tab == 9: _refresh_menu())
	menu_panel.add_child(reg_b)
	var out_b := Button.new(); out_b.text = "ログアウト"
	out_b.position = Vector2(616, 198); out_b.size = Vector2(160, 56)
	out_b.add_theme_font_size_override("font_size", 22)
	out_b.disabled = acct_token == ""
	out_b.pressed.connect(func(): _acct_request("/api/logout", {"name": acct_name, "token": acct_token}))
	menu_panel.add_child(out_b)
	var note := Label.new()
	note.text = "・セーブはサーバーが正です。ログインするとサーバーのセーブを読み込み、以降は自動で同期します\n・同時ログインはできません（後からログインした端末が優先され、先の端末は同期が止まります）\n・パスワードを忘れると復旧できません。アカウントは最大30人まで\n・ログイン情報はこの端末に保存され、タイトル画面で自動ログインします（切り替えもタイトルで）"
	note.position = Vector2(24, 274); note.size = Vector2(752, 130)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 18)
	menu_panel.add_child(note)
	var sync_b := Button.new(); sync_b.text = "今すぐ同期"
	sync_b.position = Vector2(24, 500); sync_b.size = Vector2(220, 56)
	sync_b.add_theme_font_size_override("font_size", 23)
	sync_b.disabled = acct_token == ""
	sync_b.pressed.connect(func(): save_game(); sync_t = 0.0; acct_status = "同期を開始しました"; _refresh_menu())
	menu_panel.add_child(sync_b)
	_style_menu_cards()

func switch_slot(d: int) -> void:
	slot_idx = (slot_idx + d) % 3
	switch_party(active_party[slot_idx])

func switch_party(i: int) -> void:
	party_idx = i
	if i in active_party: slot_idx = active_party.find(i)
	var c: Dictionary = party[i]
	_build_visual(i); _add_weapon_visual(i)
	switch_pop = 1.0  # Ver36: 交代ポップ＋星質色リング＋キャラ別音程
	_mp_send_event("char")  # Ver42: マルチ相手の見た目も交代に合わせる
	_burst(player.position + Vector3(0, 0.9 * _char_body(i).y, 0), ELEM_COLORS.get(c["element"], Color(1,1,1)), 26)  # Ver65
	_play_se(660.0 + i * 70.0, 0.22, 0.12)
	show_msg("%s（%s星質）に交代！" % [c["name"], c["element"]])
	_update_hud()

func use_meal() -> void:
	if meals > 0 and hp < eff_max_hp():
		var heal_amt := 40.0 * (1.0 + _costume_effect_value(party_idx, "heal"))  # Ver46: 衣装の回復量
		meals -= 1; hp = min(eff_max_hp(), hp + heal_amt); _update_hud(); show_msg("焼きりんごを食べた HP+%d" % int(heal_amt))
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
	var coat := MeshInstance3D.new(); var com := CylinderMesh.new()
	com.top_radius = 1.9; com.bottom_radius = 2.9; com.height = 3.6
	coat.mesh = com; coat.material_override = mat(Color(0.88,0.88,0.92)); coat.position.y = -1.2; boss.add_child(coat)
	box(boss, Vector3(0, 0.6, 2.05), Vector3(1.5, 3.2, 0.4), Color(0.1,0.1,0.15))
	var pend := MeshInstance3D.new(); var pem := SphereMesh.new(); pem.radius = 0.42; pem.height = 0.84
	pend.mesh = pem
	var pmat := mat(Color(0.95,0.78,0.25)); pmat.emission_enabled = true; pmat.emission = Color(0.95,0.7,0.2)
	pend.material_override = pmat; pend.position = Vector3(0, 1.9, 2.25); boss.add_child(pend)
	for i in 7:
		var ha := -1.2 + i * 0.4
		var spike := MeshInstance3D.new(); var spm2 := CylinderMesh.new()
		spm2.top_radius = 0.05; spm2.bottom_radius = 0.55; spm2.height = 2.4
		spike.mesh = spm2
		spike.material_override = mat(Color(0.9,0.15,0.2) if i == 4 else Color(0.85,0.87,0.92))
		spike.position = Vector3(sin(ha)*1.7, 5.0, -cos(ha)*0.7); spike.rotation.z = -sin(ha)*0.7; boss.add_child(spike)
	for sx in [-1, 1]:
		var arm2 := MeshInstance3D.new(); var amm := CylinderMesh.new()
		amm.top_radius = 0.55; amm.bottom_radius = 0.45; amm.height = 3.4
		arm2.mesh = amm; arm2.material_override = mat(Color(0.85,0.85,0.9))
		arm2.position = Vector3(sx*2.6, 0.4, 0); arm2.rotation.z = sx*0.35; boss.add_child(arm2)
		for cx in [-0.35, 0.0, 0.35]:
			var claw := MeshInstance3D.new(); var clm := CylinderMesh.new()
			clm.top_radius = 0.03; clm.bottom_radius = 0.16; clm.height = 1.0
			claw.mesh = clm; claw.material_override = mat(Color(0.65,0.35,1.0))
			claw.position = Vector3(sx*3.2 + cx, -1.7, 0.3); claw.rotation.x = PI; boss.add_child(claw)
	boss_shards.clear()
	for shi in 6:
		var shard := MeshInstance3D.new(); var shm := CylinderMesh.new()
		shm.top_radius = 0.02; shm.bottom_radius = 0.4; shm.height = 1.7; shard.mesh = shm
		var shmat := mat(Color(0.65, 0.35, 1.0)); shmat.emission_enabled = true; shmat.emission = Color(0.6, 0.3, 1.0)
		shard.material_override = shmat; boss.add_child(shard); boss_shards.append(shard)
	var aura := OmniLight3D.new(); aura.light_color = Color(0.7,0.25,1.0); aura.omni_range = 30
	aura.position.y = 3; boss.add_child(aura)
	var col := CollisionShape3D.new(); var cs := CapsuleShape3D.new(); cs.radius = 2.2; cs.height = 7.0
	col.shape = cs; boss.add_child(col)
	player.position = boss_pos + Vector3(0, 1.2, -18)
	_story_say("boss_appear", "かげじい（闇落ち）が現れた！")
	_update_boss_label()

func _update_boss_label() -> void:
	if boss_label:
		boss_label.text = "かげじい（闇落ち） HP %d/%d" % [int(max(boss_hp,0)), int(boss_max_hp)] if boss_active else ""
	if boss_bar: boss_bar.visible = boss_active
	if boss_bar_bg: boss_bar_bg.visible = boss_active

func show_msg(t: String) -> void:
	if msg_type_tween and msg_type_tween.is_valid(): msg_type_tween.kill()
	msg_label.text = t; msg_label.visible_ratio = 1.0; msg_t = 4.0; msg_pop = 1.0  # Ver39: 出現時に僅かにポップする
	msg_label.modulate.a = 1.0
	if speaker_label: speaker_label.text = ""; speaker_label.modulate.a = 0.0
	if msg_bg: msg_bg.modulate.a = 1.0  # Ver38: 下地も一緒に表示

# Ver45: メインストーリー／村人セリフのフルボイス。音声は story_voice.json（ビルド同梱＋パッチ資産で配布）。
# 音声が無い環境（旧版パッチのみ・通信不可）では字幕だけ出て進行は止まらない。
func _load_story_voice() -> void:
	if not story_voice_data.is_empty(): return
	for path in ["user://patch_story_voice.json", "res://story_voice.json"]:
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if typeof(d) == TYPE_DICTIONARY and not d.is_empty():
				story_voice_data = d; return
func _story_say(key: String, t: String) -> void:
	_load_story_voice()
	var entry: Dictionary = story_voice_data.get(key, {})
	var dur := float(entry.get("dur", 0.0))
	show_msg(t)
	msg_t = maxf(4.0, dur + 0.8)  # ボイスが終わるまで字幕を残す
	if speaker_label and entry.has("name"):
		speaker_label.text = "◆ " + str(entry["name"]); speaker_label.modulate.a = 1.0
	# タイプライター表示（声に合わせて文字が進む。長すぎる場合は上限あり）
	msg_label.visible_ratio = 0.0
	msg_type_tween = create_tween()
	msg_type_tween.tween_property(msg_label, "visible_ratio", 1.0, clampf(dur * 0.85, 0.4, 3.2))
	if entry.is_empty(): return
	if not story_voice_cache.has(key):
		var stream := AudioStreamMP3.new()
		stream.data = Marshalls.base64_to_raw(str(entry.get("b64", "")))
		story_voice_cache[key] = stream
	if not voice_player:
		voice_player = AudioStreamPlayer.new(); voice_player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(voice_player)
	voice_player.stop()
	voice_player.stream = story_voice_cache[key]
	voice_player.volume_db = [-14.0, -6.0, -1.0][clampi(voice_vol_idx, 0, 2)]
	voice_player.play()

func interact() -> void:
	if story_state == 22:  # Ver82: v1.5 祭りの手伝い（3地点・順不同）
		for i in 3:
			if fest_sites.has(i): continue
			var fp := _fest_site_pos(i)
			if player.position.distance_to(Vector3(fp.x, player.position.y, fp.z)) < 5.5:
				fest_sites.append(i)
				_burst(player.position + Vector3(0, 2, 0), Color(1.0, 0.75, 0.4), 50)
				if fest_sites.size() >= 3:
					story_state = 23; shake_t = maxf(shake_t, 0.9)
					_story_say("v15_fall", "あきちゃん「祭りだー！…あれ、空から何か落ちた！池の東だよ！」")
				elif i == 0:
					_story_say("v15_fest", "あきちゃん「果物の屋台、手伝ったよ！あと%dか所だね」" % (3 - fest_sites.size()))
				elif i == 1:
					_story_say("v15_fest", "ゼフォン「魚の屋台は任せろ。あと%dか所だ」" % (3 - fest_sites.size()))
				else:
					_story_say("v15_fest", "エルル「花の屋台、飾れたよ。あと%dか所」" % (3 - fest_sites.size()))
				_update_story_label(); save_game(); return
	if story_state == 23 and player.position.distance_to(Vector3(frag_pos.x, player.position.y, frag_pos.z)) < 7.0:
		# Ver82: v1.5 空の金属片を調べると、金属をまとったスライムが集まってくる
		story_state = 24; frag_kills = 0; shake_t = 0.7
		_spawn_enemies(4)
		for e in enemies.slice(enemies.size()-4):
			e["node"].position = frag_pos + Vector3(randf_range(-9,9), 1, randf_range(-9,9))
			e["hp"] = 280.0; e["frag"] = true; e["golden"] = false; e["node"].scale = Vector3(1.7,1.7,1.7); e["base_sx"] = 1.7
			if e.has("label"): e["label"].text = "金属スライム HP 280"; e["label"].modulate = Color(0.75, 0.9, 1.0)
		_story_say("v15_frag", "かげじい「空から落ちた金属片…表面の刻印、星図と同じだ。スライムが集まってくる！」")
		_burst(frag_pos + Vector3(0,3,0), Color(0.45, 0.85, 1.0), 80)
		_update_story_label(); save_game(); return
	if story_state == 19:  # Ver63: v1.4 大地の傷の調査（3地点・順不同）
		for i in 3:
			if scar_sites.has(i): continue
			var sp := _scar_site_pos(i)
			if player.position.distance_to(Vector3(sp.x, player.position.y, sp.z)) < 6.5:
				scar_sites.append(i); shake_t = maxf(shake_t, 0.35)
				_burst(player.position + Vector3(0, 2, 0), Color(0.5, 0.9, 1.0), 60)
				if scar_sites.size() >= 3:
					story_state = 20
					_story_say("v14_hill", "かげじい「三地点とも同じ角度だ。地形が作られたものだ。碑へ戻ろう」")
				elif i == 0:
					_story_say("v14_cliff", "かげじい「崖の断面がまっすぐすぎる。自然の侵食じゃない。あと%d地点だ」" % (3 - scar_sites.size()))
				elif i == 1:
					_story_say("v14_pond", "あきちゃん「池の底、まんまるに整ってるよ！誰かが掘ったみたい。あと%d地点だね」" % (3 - scar_sites.size()))
				else:
					_story_say("v14_hill", "かげじい「丘の稜線まで計算された形だ。あと%d地点を確かめよう」" % (3 - scar_sites.size()))
				_update_story_label(); save_game(); return
	if story_state == 15 and player.position.distance_to(tower_pos + Vector3(0,1,0)) < 8.0:
		# Ver49: v1.3 観測塔で闇落ちの影と初遭遇（影スライム5体）
		story_state = 16; shadow_kills = 0; shake_t = 0.8
		_spawn_enemies(5)
		for e in enemies.slice(enemies.size()-5):
			e["node"].position = tower_pos + Vector3(randf_range(-10,10), 1, randf_range(-10,10))
			e["hp"] = 220.0; e["shadow"] = true; e["golden"] = false; e["node"].scale = Vector3(1.6,1.6,1.6); e["base_sx"] = 1.6
			if e.has("label"): e["label"].text = "影スライム HP 220"; e["label"].modulate = Color(0.75,0.55,1.0)
		_story_say("v13_shadow", "かげじい（闇落ち）「観測者は見ている。お前たちは、査定の途中だ」影スライムが現れた！")
		_burst(tower_pos + Vector3(0,3,0), Color(0.55,0.25,0.95), 80)
		_update_story_label(); save_game(); return
	if story_state == 7 and player.position.distance_to(ruins_pos + Vector3(0,1,0)) < 7.0:
		story_state = 8; guardian_kills = 0; shake_t = 0.7
		_spawn_enemies(3)
		for e in enemies.slice(enemies.size()-3):
			e["node"].position = ruins_pos + Vector3(randf_range(-9,9), 1, randf_range(-9,9))
			e["hp"] = 160.0; e["guardian"] = true; e["node"].scale = Vector3(2.0,2.0,2.0)
			if e.has("label"): e["label"].text = "HP 160"
		_story_say("ruins_guard", "観測遺跡が反応した！守護スライム3体が現れた！")
		_update_story_label(); save_game(); return
	if not boss_active and player.position.distance_to(boss_pos + Vector3(0,1,-20)) < 8.0:
		if weekly_cleared_week == week_key():
			show_msg("今週の週討伐はクリア済み（報酬は来週また）練習として挑戦する")
		start_boss(); return
	var near_portal := -1
	if not in_dungeon:
		for pi in portal_positions.size():
			if player.position.distance_to(portal_positions[pi] + Vector3(0, 1, 0)) < 4.5: near_portal = pi
	if near_portal >= 0:
		dungeon_type = near_portal
		in_dungeon = true
		dungeon_run_kills = 0
		player.position = dungeon_origin + Vector3(0, 1.2, 20)
		var dungeon_alive := 0
		for de in enemies:
			if bool(de.get("dungeon", false)):
				dungeon_alive += 1; de["hp"] = DUNGEON_DEFS[dungeon_type]["hp"]
		if dungeon_alive == 0:
			boss_spawned = true
			_spawn_enemies(5)
			for e in enemies.slice(enemies.size()-5):
				e["node"].position = dungeon_origin + Vector3(randf_range(-15,15), 1, randf_range(-20,0))
				var dhp: float = DUNGEON_DEFS[dungeon_type]["hp"] # Ver46: 洞ごとに強さが違う
				e["hp"] = dhp; e["dungeon"] = true; e["base_y"] = dungeon_origin.y + 0.75
				e["node"].scale = Vector3(1.8,1.8,1.8)
				if e.has("label"): e["label"].text = "HP %d" % int(dhp)
		if story_state == 2:
			story_state = 3; _check_story()
		show_msg("%sに入った！強敵スライムを倒そう（出口で星核エネルギー30消費・遺物報酬）" % DUNGEON_DEFS[dungeon_type]["name"])
		save_game(); return
	if in_dungeon and player.position.distance_to(dungeon_origin + Vector3(0,1,24)) < 4.5:
		in_dungeon = false; player.position = portal_pos + Vector3(0,1.2,4)
		if dungeon_run_kills > 0:
			if star_energy >= 30:
				star_energy -= 30; star_energy_ts = int(Time.get_unix_time_from_system()); gems += 60
				mats["book"] += 2; mats["ore"] += 2; mats["talent"] += 1
				# Ver76: 星骸洞周回が遺物厳選の主軸（3〜5個確定。開拓ランクで個数増、洞ごとにシリーズ・部位傾向）
				var drop_n := 3 + (1 if pioneer_rank >= 3 else 0) + (1 if pioneer_rank >= 5 else 0)
				var fav_series = [[0, 2], [3, 1], [2, 0]][dungeon_type]
				var got_relics := _relic_drop(drop_n, fav_series, DUNGEON_DEFS[dungeon_type]["slots"])
				show_msg("%s報酬！星核-30 ジェム+60 素材＋星骸遺物%d個：%s" % [DUNGEON_DEFS[dungeon_type]["name"], drop_n, "／".join(got_relics)])
			else:
				show_msg("星核エネルギーが足りない（30必要・現在%d）星骸洞報酬なし" % star_energy)
			dungeon_run_kills = 0
		else:
			show_msg("星骸洞から戻った")
		_update_hud(); _update_event_label(); save_game(); return
	if _fishing_interact(): return  # Ver52: 桟橋の釣り
	if player.position.distance_to(second_town_pos + Vector3(-13, 1, -7)) < 4.5:
		show_msg("星見の里。施設は準備中だ（ストーリーが進むと開く）町の中は安全だよ")
		return
	for c in chests:
		if not c["opened"] and player.position.distance_to(c["node"].position + Vector3(0,1,0)) < 3.5:
			c["opened"] = true; _mark_collected(collected_chests, int(c.get("id", -1)))
			gems += 50; _gain_exp(20); _sub_progress("chest")
			c["node"].rotation.x = -0.5; _update_hud(); save_game()
			_check_explore_rewards()
			show_msg("宝箱を開けた！ジェム+50 経験値+20"); return
	if _near_stall_idx() >= 0:  # Ver56: 屋台の試食（1日1回、HPとスタミナ回復）
		var stall_today := Time.get_date_string_from_system()
		if stall_taste_day != stall_today:
			stall_taste_day = stall_today; hp = min(eff_max_hp(), hp + 25); stamina = 100.0
			_burst(player.position + Vector3(0, 1.4, 0), Color(1.0, 0.8, 0.4), 18)
			_play_se(784.0, 0.3, 0.10)
			show_msg("屋台で試食した。おいしい！（HP+25・スタミナ全回復、また明日）")
			_update_hud(); save_game()
		else:
			show_msg("屋台「今日の試食は終わりだよ。また明日ね」")
		return
	if plaza_cat and player.position.distance_to(plaza_cat.position + Vector3(0, 0.5, 0)) < 2.6:  # Ver55: 広場の猫をなでる
		var cat_today := Time.get_date_string_from_system()
		var cat_tw := create_tween()
		cat_tw.tween_property(plaza_cat, "scale", Vector3(1.1, 0.88, 1.1), 0.10)
		cat_tw.tween_property(plaza_cat, "scale", Vector3(0.95, 1.12, 0.95), 0.12)
		cat_tw.tween_property(plaza_cat, "scale", Vector3.ONE, 0.20).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		_burst(plaza_cat.position + Vector3(0, 1.0, 0), Color(1.0, 0.55, 0.75), 16)
		_play_se(523.0, 0.35, 0.10); _play_se(659.0, 0.4, 0.08)
		if cat_pet_day != cat_today:
			cat_pet_day = cat_today; hp = min(eff_max_hp(), hp + 10)
			show_msg("猫をなでた。ほっとした（HP+10、また明日）")
			_update_hud(); save_game()
		else:
			show_msg("猫は気持ちよさそうに目を細めた")
		return
	for vg in villagers:  # Ver40: 歩き回る村人と話せる（贈り物は1日1回だけ）
		var vgn: Node3D = vg["node"]
		if player.position.distance_to(vgn.position + Vector3(0, 1, 0)) < 3.4:
			vg["pause"] = max(float(vg["pause"]), 2.5)
			var to_pl := player.position - vgn.position; to_pl.y = 0
			if to_pl.length() > 0.1: vgn.rotation.y = lerp_angle(vgn.rotation.y, atan2(to_pl.x, to_pl.z), 0.85)
			var today := Time.get_date_string_from_system()
			var vkey: String = {"ハナ": "hana", "トマ": "toma", "ルル": "ruru", "ジン": "jin"}.get(vg["name"], "")
			var pop_tw := create_tween()  # Ver45: 話しかけると嬉しそうに跳ねる
			pop_tw.tween_property(vgn, "scale", Vector3(1.08, 0.92, 1.08), 0.10)
			pop_tw.tween_property(vgn, "scale", Vector3(0.96, 1.10, 0.96), 0.12)
			pop_tw.tween_property(vgn, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			if villager_gift_day != today:
				villager_gift_day = today; gems += 30; apples += 1
				_burst(vgn.position + Vector3(0, 1.8, 0), Color(1.0, 0.8, 0.45), 18)
				_story_say(vkey, "%s「%s」贈り物：ジェム+30 りんご+1（また明日）" % [vg["name"], vg["line"]])
				_update_hud(); save_game()
			else:
				_story_say(vkey, "%s「%s」" % [vg["name"], vg["line"]])
			return
	if player.position.distance_to(camp_pos + Vector3(0,1,0)) < 4.0:
		if apples >= 2:
			apples -= 2; meals += 1; _update_hud()
			show_msg("焼きりんごを作った！（Rキー／回復ボタンでHP+40）")
		else: show_msg("料理にはりんごが2個必要（現在%d個）" % apples)
		return
	if player.position.distance_to(npc_pos + Vector3(0,1,0)) < 4.0:
		if story_state == 21:  # Ver82: v1.5開始
			story_state = 22; fest_sites = []
			_story_say("v15_start", "村長「今日は村の祭りだ。屋台3か所の手伝いを頼めるかい」")
			_update_story_label(); save_game()
		elif story_state == 18:  # Ver63: v1.4開始
			story_state = 19; scar_sites = []
			_story_say("v14_start", "村長「崖・池・風見の丘の3地点を調べてきてくれ」")
			_update_story_label(); save_game()
		elif story_state == 14:
			story_state = 15; shadow_kills = 0
			_story_say("v13_start", "村長「星見の観測塔の周りに、黒い影が集まってる。調べてきてくれ」")
			_update_story_label(); save_game()
		elif story_state == 4:
			story_state = 5; gems += 300; _gain_exp(100); mats["shard"] += 2
			_story_say("v10_clear", "ストーリーv1.0クリア！村長「霧が晴れてきたよ」ジェム+300 虹の欠片+2")
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 10:
			story_state = 11; reaction_count = 0
			_story_say("v12_start", "村長「星質の反応は、世界の法則を書き換えてるみたいだ。8回起こして確かめてくれ」")
			_check_story(); save_game()
		elif story_state == 5:
			story_state = 6
			_story_say("v11_start", "村長「星のかけらは、空を見ていた何かの破片らしい。8個集めてみてくれ」")
			_check_story(); save_game()
		elif quest_state == 0:
			quest_state = 1; quest_kills = 0
			show_msg("村人「スライムが増えて困ってるんだ。5体倒してくれないか？」")
		elif quest_state == 2:
			quest_state = 3; gems += 100; _gain_exp(50)
			show_msg("村人「ありがとう！お礼にジェム100個だ」")
			_update_hud()
		else: show_msg("村人「気をつけてな、冒険者」")
	elif player.position.distance_to(statue_pos + Vector3(0,1,0)) < 5.0:
		hp = eff_max_hp(); stamina = 100.0; _update_hud()
		if story_state == 25:  # Ver82: v1.5クリア
			story_state = 26; pioneer_rank = 6; gems += 1300; _gain_exp(600); mats["shard"] += 7; shake_t = 0.9
			_story_say("v15_clear", "v1.5クリア！かげじい「金属片は軌道の遺跡の破片だ。空の上に、何かある」開拓ランク6！ジェム+1300")
			_burst(player.position + Vector3(0,2,0), Color(1.0, 0.8, 0.45), 140)
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 20:  # Ver63: v1.4クリア
			story_state = 21; pioneer_rank = 5; gems += 1100; _gain_exp(500); mats["shard"] += 6; shake_t = 0.9
			_story_say("v14_clear", "v1.4クリア！かげじい「大地は整えられていた。査定の舞台、というわけか」開拓ランク5！ジェム+1100")
			_burst(player.position + Vector3(0,2,0), Color(0.5,0.9,1.0), 130)
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 17:
			story_state = 18; pioneer_rank = 4; gems += 900; _gain_exp(400); mats["shard"] += 5; shake_t = 0.9
			_story_say("v13_clear", "v1.3クリア！かげじい「あれは俺じゃない。観測者と査定…覚えておこう」開拓ランク4！ジェム+900")
			_burst(player.position + Vector3(0,2,0), Color(0.75,0.55,1.0), 120)
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 13:
			story_state = 14; pioneer_rank = 3; gems += 700; _gain_exp(300); mats["shard"] += 4; shake_t = 0.9
			_story_say("v12_clear", "v1.2クリア！かげじい「星質は法則への干渉だった」開拓ランク3！ジェム+700")
			_burst(player.position + Vector3(0,2,0), Color(0.55,0.85,1.0), 110)
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 9:
			story_state = 10; pioneer_rank = 2; gems += 500; _gain_exp(200); mats["shard"] += 3; shake_t = 0.8
			_story_say("v11_clear", "ストーリーv1.1クリア！青年みすと「星図の断片が繋がった」開拓ランク2！ジェム+500 虹の欠片+3")
			_burst(player.position + Vector3(0,2,0), Color(1.0,0.85,0.4), 90)
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 0:
			story_state = 1; _check_story(); save_game()
			_story_say("stone_pray", "ちびみすと「星詠みの碑に祈ったよ。星のかけらを3個集めよう！」（全回復）")
		else:
			show_msg("星詠みの碑の加護で全回復した")
	elif player.position.distance_to(warp_pos + Vector3(0,1,0)) < 5.0:
		if not warp_unlocked:
			warp_unlocked = true; _gain_exp(30); _update_hud()
			show_msg("星門を解放した！（Eで村へ戻れる）")
		else:
			player.position = Vector3(0, 1.2, 10); show_msg("村へ星門転移した")
	_update_quest()

func _story_text() -> String:
	match story_state:
		0: return "v1.0「霧晴れの始まり」：星詠みの碑で祈ろう"
		1: return "v1.0：星のかけらを集めよう（%d/3）" % min(star_count, 3)
		2: return "v1.0：星骸洞のポータルから中に入ろう"
		3: return "v1.0：星骸洞の強敵スライムを倒そう（%d/3）" % min(dungeon_kills, 3)
		4: return "v1.0：村人に報告しよう"
		5: return "v1.0クリア！村人に話しかけよう（開拓ランク%d）" % pioneer_rank
		6: return "v1.1「星のかけら」：星のかけらを集めよう（%d/8）" % min(star_count, 8)
		7: return "v1.1：北西の観測遺跡を調べよう（光柱が目印）"
		8: return "v1.1：守護スライムを倒そう（%d/3）" % min(guardian_kills, 3)
		9: return "v1.1：星詠みの碑に星図の断片をかざそう"
		10: return "v1.1クリア！村人に話しかけよう（開拓ランク%d）" % pioneer_rank
		11: return "v1.2「星質の理」：星質反応を起こそう（%d/8）別の星質で攻撃" % min(reaction_count, 8)
		12: return "v1.2：星骸洞の奥で強敵を倒そう（%d/5）" % min(story_dungeon_kills, 5)
		13: return "v1.2：星詠みの碑で演算回路を起動しよう"
		14: return "v1.2クリア！村人に話しかけよう（開拓ランク%d）" % pioneer_rank
		15: return "v1.3「闇落ちの影」：北東の星見の観測塔を調べよう"
		16: return "v1.3：影スライムを倒そう（%d/5）" % min(shadow_kills, 5)
		17: return "v1.3：星詠みの碑で影の記録を封じよう"
		18: return "v1.3クリア！村人に話しかけよう（開拓ランク%d）" % pioneer_rank
		19: return "v1.4「大地の傷」：崖・池・風見の丘を調べよう（%d/3）光る結晶が目印" % scar_sites.size()
		20: return "v1.4：星詠みの碑で調査結果を報告しよう"
		21: return "v1.4クリア！村人に話しかけよう（開拓ランク%d）" % pioneer_rank
		22: return "v1.5「村の祭りと来訪者」：屋台3か所を手伝おう（%d/3）提灯が目印" % fest_sites.size()
		23: return "v1.5：池の東に落ちた金属片を調べよう"
		24: return "v1.5：金属スライムを倒そう（%d/4）" % min(frag_kills, 4)
		25: return "v1.5：星詠みの碑で金属片の記録を報告しよう"
		_: return "v1.5クリア！開拓ランク%d 自由に探索しよう（星のかけら %d/20）" % [pioneer_rank, star_count]

func _objective_target() -> Array:
	# Ver33: 現在のストーリー目的地 [位置, 有効か]（収集・討伐系はビーコンなし）
	match story_state:
		0, 9, 13, 17: return [statue_pos, true]
		15: return [tower_pos, true]
		2: return [portal_pos, true]
		3, 12: return [dungeon_origin + Vector3(0, 0, 24), in_dungeon]
		4, 5, 10, 14, 18, 21: return [npc_pos, true]
		20, 25: return [statue_pos, true]
		23: return [frag_pos, true]
		22:
			for i in 3:
				if not fest_sites.has(i): return [_fest_site_pos(i), true]
			return [npc_pos, true]
		19:
			for i in 3:
				if not scar_sites.has(i): return [_scar_site_pos(i), true]
			return [statue_pos, true]
		7: return [ruins_pos, true]
		_: return [Vector3.ZERO, false]

func _update_story_label() -> void:
	if story_label:
		var txt := _story_text()
		var obj := _objective_target()
		if bool(obj[1]) and player:
			var dist_m := int(player.position.distance_to(obj[0]))
			if dist_m > 6: txt += "（あと%dm）" % dist_m
		story_label.text = txt

func _check_story() -> void:
	var changed := true
	while changed:
		changed = false
		if story_state == 1 and star_count >= 3:
			story_state = 2; changed = true
			_story_say("stars_got", "青年みすと「星のかけらが集まった。星骸洞のポータルへ行こう」")
		elif story_state == 3 and dungeon_kills >= 3:
			story_state = 4; changed = true
			_story_say("dungeon_clear", "あきちゃん「星骸洞の強敵を倒したよ！村人に報告しよう」")
		elif story_state == 6 and star_count >= 8:
			story_state = 7; changed = true
			_story_say("ruins_call", "かげじい「星のかけらが震えている…北西の観測遺跡へ行こう」")
		elif story_state == 11 and reaction_count >= 8:
			story_state = 12; story_dungeon_kills = 0; changed = true
			_story_say("reaction_done", "かげじい「反応の記録が揃った。星骸洞の奥、演算回路を確かめよう」")
		elif story_state == 12 and story_dungeon_kills >= 5:
			story_state = 13; changed = true
			_story_say("circuit_got", "ゼフォン「演算回路の欠片を手に入れた！星詠みの碑へ持っていこう！」")
		elif story_state == 16 and shadow_kills >= 5:
			story_state = 17; changed = true
			_story_say("v13_done", "あきちゃん「影が晴れたよ！星詠みの碑で記録を封じよう」")
		elif story_state == 24 and frag_kills >= 4:
			story_state = 25; changed = true
			_story_say("v15_done", "青年みすと「金属片の刻印を記録した。星詠みの碑へ報告しよう」")
		elif story_state == 8 and guardian_kills >= 3:
			story_state = 9; changed = true
			_story_say("guardian_clear", "エルル「守護スライムを倒した。星図の断片を、星詠みの碑へ」")
	_update_story_label()

func _new_subquest() -> void:
	var kinds := ["slime", "slime"]
	# 収集物は有限（星20・宝箱8・りんご15）。残数が足りない種別は生成しない（全取得後に詰まらないように）
	if _remaining_collectibles("apple") > 0: kinds.append("apple")
	if _remaining_collectibles("star") > 0: kinds.append("star")
	if _remaining_collectibles("chest") > 0: kinds.append("chest")
	var kind: String = kinds[randi() % kinds.size()]
	var need := 1
	match kind:
		"slime": need = 6 + level * 2
		"apple": need = mini(3, _remaining_collectibles("apple"))
		"star": need = mini(2, _remaining_collectibles("star"))
		"chest": need = 1
	subquest = {"type": kind, "need": need, "have": 0, "reward": 60 + need * 15 + level * 10}
	_update_sub_label()

func _sub_text() -> String:
	if subquest.is_empty(): return ""
	var names := {"slime": "スライム討伐", "apple": "りんご集め", "star": "星のかけら集め", "chest": "宝箱あけ"}
	return "サブクエスト「%s」%d/%d（報酬ジェム%d）" % [names.get(subquest["type"], "?"), subquest["have"], subquest["need"], subquest["reward"]]

func _update_sub_label() -> void:
	if sub_label: sub_label.text = _sub_text()

func _ensure_star_potion_grant() -> void:
	if star_potion_granted: return
	star_potion_granted = true
	star_potions += 30
	if star_energy_ts == 0: star_energy_ts = int(Time.get_unix_time_from_system())
	save_game()

func _event_text() -> String:
	var goals := [10, 25, 50]
	var nxt: String = "全報酬受取済み" if event_claimed >= goals.size() else "次は%d体" % goals[event_claimed]
	return "星核 %d/%d 薬%d個｜星祭り討伐%d体（%s）｜今日の討伐 %s" % [star_energy, ENERGY_MAX, star_potions, event_kills, nxt, "達成！" if daily_done else "%d/15" % daily_kills]

func _update_event_label() -> void:
	if event_label: event_label.text = _event_text()

func _event_progress() -> void:
	# Ver47: デイリー討伐（日付が変わったらリセット。達成でジェム150＋星核薬1、1日1回）
	var today := Time.get_date_string_from_system()
	if daily_day != today:
		daily_day = today; daily_kills = 0; daily_done = false
	if not daily_done:
		daily_kills += 1
		if daily_kills >= 15:
			daily_done = true; gems += 150; star_potions += 1
			_burst(player.position + Vector3(0, 1.6, 0), Color(1.0, 0.9, 0.4), 50)
			_play_se(1047.0, 0.5, 0.18); _play_se(1319.0, 0.6, 0.16)
			show_msg("今日の討伐15体達成！ジェム+150 星核薬+1（また明日）")
	var wk := week_key()
	if event_week != wk:
		event_week = wk; event_kills = 0; event_claimed = 0
	event_kills += 1
	var goals := [10, 25, 50]
	var rewards := [100, 200, 400]
	while event_claimed < goals.size() and event_kills >= goals[event_claimed]:
		gems += rewards[event_claimed]
		mats["book"] += 2; mats["ore"] += 2; star_potions += 1
		show_msg("イベント「星祭り討伐」%d体達成！ジェム+%d 素材＋星核薬+1" % [goals[event_claimed], rewards[event_claimed]])
		event_claimed += 1
	_update_event_label()

func _sub_progress(kind: String) -> void:
	if subquest.is_empty() or subquest["type"] != kind: return
	subquest["have"] = int(subquest["have"]) + 1
	if int(subquest["have"]) >= int(subquest["need"]):
		gems += int(subquest["reward"])
		show_msg("サブクエスト達成！ジェム+%d" % int(subquest["reward"]))
		_update_hud(); _new_subquest(); save_game()
	else:
		_update_sub_label()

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
	var b := Button.new(); b.text = text; b.position = pos; b.size = Vector2(96, 64)
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", Color(1,1,1,0.92))
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08,0.22,0.18,0.55) if state == "pressed" else Color(0.08,0.22,0.18,0.34)
		sb.corner_radius_top_left = 16; sb.corner_radius_top_right = 16
		sb.corner_radius_bottom_left = 16; sb.corner_radius_bottom_right = 16
		sb.border_width_left = 2; sb.border_width_right = 2; sb.border_width_top = 2; sb.border_width_bottom = 2
		sb.border_color = Color(1,1,1,0.35)
		b.add_theme_stylebox_override(state, sb)
	b.button_down.connect(func(): if not drag_mode: cb.call(true))
	b.button_up.connect(func(): if not drag_mode: cb.call(false))
	touch_buttons[text] = b; touch_defaults[text] = pos
	b.gui_input.connect(func(event):
		if not drag_mode: return
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			b.position = (b.position + event.relative).clamp(Vector2.ZERO, Vector2(1280,720) - b.size)
		elif event is InputEventScreenDrag:  # Ver92: タッチドラッグでも配置できる
			b.position = (b.position + event.relative).clamp(Vector2.ZERO, Vector2(1280,720) - b.size))
	parent.add_child(b)

func _set_drag_mode(on: bool) -> void:
	drag_mode = on; drag_banner.visible = on
	if on:
		joy_base.visible = true; joy_knob.visible = true
		for tk3 in touch_buttons: touch_buttons[tk3].visible = true
	joy_base.mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE  # Ver92: 配置モード中だけスティックを掴める
	_sync_mouse_mode()
	if not on: _save_touch_layout(); show_msg("ボタン配置を保存した")

func _touch_layout_dict() -> Dictionary:
	var d := {}
	for k in touch_buttons: d[k] = [touch_buttons[k].position.x, touch_buttons[k].position.y]
	if joy_base: d["_joy"] = [joy_base.position.x, joy_base.position.y]  # Ver92: スティック位置も保存
	return d

func _save_touch_layout() -> void:
	var d := _touch_layout_dict()
	var f := FileAccess.open("user://touch_layout.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))
	save_game()  # Ver46: 配置もアカウントに紐付けてサーバー保存（端末ファイルはキャッシュ）

func _load_touch_layout() -> void:
	if not FileAccess.file_exists("user://touch_layout.json"): return
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://touch_layout.json"))
	if d is Dictionary:
		for k in d:
			if touch_buttons.has(k): touch_buttons[k].position = Vector2(d[k][0], d[k][1])
			elif k == "_joy" and joy_base: joy_base.position = Vector2(d[k][0], d[k][1]); joy_knob.position = joy_base.position + Vector2(55, 55)  # Ver92
		# Ver50: 左下ミニマップと被る位置のメニューボタンは右上へ移す
		if touch_buttons.has("メニュー") and touch_buttons["メニュー"].position.x < 216 and touch_buttons["メニュー"].position.y > 440:
			touch_buttons["メニュー"].position = Vector2(1168, 16)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		# Ver43: ホイールはクリック扱いにしない（メニュー中ホイールでカーソルが消える不具合の修正）。
		# フィールドではカメラ距離調整に使う。
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if not menu_open and not drag_mode:
				cam_zoom = clampf(cam_zoom + (-1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0), -3.0, 4.0)
			_sync_mouse_mode()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if menu_open or drag_mode:
				_sync_mouse_mode()  # メニュー内の空き部分クリックでもカーソルを消さない
			else:
				if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: attack()
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# Ver89: メニュー中はフィールド操作を発火させない（X攻撃などが裏で出る矛盾の修正）
	if event is InputEventKey and event.pressed and _kb_key("attack") != 0 and event.keycode == _kb_key("attack") and not menu_open and not drag_mode: attack()  # Ver92
	if event is InputEventKey and event.pressed and _kb_key("skill") != 0 and event.keycode == _kb_key("skill") and not menu_open and not drag_mode: skill()  # Ver92
	if event is InputEventKey and event.pressed and _kb_key("interact") != 0 and event.keycode == _kb_key("interact") and not menu_open and not drag_mode: interact()  # Ver92
	if event is InputEventKey and event.pressed and _kb_key("heal") != 0 and event.keycode == _kb_key("heal") and not menu_open and not drag_mode: use_meal()  # Ver92
	if event is InputEventKey and event.pressed and event.keycode == KEY_1 and not menu_open: switch_party(active_party[0])
	if event is InputEventKey and event.pressed and event.keycode == KEY_2 and not menu_open: switch_party(active_party[1])
	if event is InputEventKey and event.pressed and event.keycode == KEY_3 and not menu_open: switch_party(active_party[2])
	if event is InputEventKey and event.pressed and _kb_key("menu") != 0 and event.keycode == _kb_key("menu"): toggle_menu()  # Ver92
	if event is InputEventKey and event.pressed and _kb_key("back") != 0 and event.keycode == _kb_key("back"):  # Ver92
		if menu_open: _pad_back()
		elif drag_mode: _set_drag_mode(false)
		else: toggle_menu()
	if event is InputEventJoypadButton and event.pressed and _kb_pad("menu") >= 0 and event.button_index == _kb_pad("menu"):  # Ver92
		if drag_mode: _set_drag_mode(false)
		else: toggle_menu()
	if event is InputEventKey and event.pressed and _kb_key("fullscreen") != 0 and event.keycode == _kb_key("fullscreen"):  # Ver92
		get_window().mode = Window.MODE_WINDOWED if get_window().mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
	if event is InputEventKey and event.pressed and _kb_key("save") != 0 and event.keycode == _kb_key("save"): save_game(); show_msg("セーブした")  # Ver92
	if event is InputEventKey and event.pressed and _kb_key("switch") != 0 and event.keycode == _kb_key("switch") and not menu_open: switch_slot(1)  # Ver92
	# Ver91: 決定/戻るは配置判定したボタンで明示的に処理する（標準ui_accept頼みにしない）
	if event is InputEventJoypadButton and event.pressed and menu_open and event.button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
		var dd := Vector2i.ZERO
		if event.button_index == JOY_BUTTON_DPAD_UP: dd = Vector2i(0, -1)
		elif event.button_index == JOY_BUTTON_DPAD_DOWN: dd = Vector2i(0, 1)
		elif event.button_index == JOY_BUTTON_DPAD_LEFT: dd = Vector2i(-1, 0)
		else: dd = Vector2i(1, 0)
		_pad_move(dd)
	if event is InputEventJoypadButton and event.pressed and _kb_pad("decide") >= 0 and event.button_index == _kb_pad("decide"):  # Ver92
		if gacha_anim_layer and is_instance_valid(gacha_anim_layer): _finish_gacha_anim(gacha_anim_layer)
		elif menu_open:
			var fo := get_viewport().gui_get_focus_owner()
			if fo is LineEdit: DisplayServer.virtual_keyboard_show((fo as LineEdit).text)
			elif fo is Button and not (fo as Button).disabled: (fo as Button).pressed.emit()
	# Ver92: タブ切替/キャラ交代/戻る/調べる/攻撃/スキル/回復はキーコンフィグの割り当てで動く
	if event is InputEventJoypadButton and event.pressed and menu_open and _kb_pad("tab_prev") >= 0 and event.button_index == _kb_pad("tab_prev"): _pad_cycle_tab(-1)
	if event is InputEventJoypadButton and event.pressed and menu_open and _kb_pad("tab_next") >= 0 and event.button_index == _kb_pad("tab_next"): _pad_cycle_tab(1)
	if event is InputEventJoypadButton and event.pressed and not menu_open and not drag_mode and _kb_pad("switch") >= 0 and event.button_index == _kb_pad("switch"): switch_slot(1)
	if event is InputEventJoypadButton and event.pressed and _kb_pad("back") >= 0 and event.button_index == _kb_pad("back"):
		if gacha_anim_layer and is_instance_valid(gacha_anim_layer): _finish_gacha_anim(gacha_anim_layer)
		elif drag_mode: _set_drag_mode(false)
		elif menu_open: _pad_back()
	if event is InputEventJoypadButton and event.pressed and not menu_open and not drag_mode and _kb_pad("interact") >= 0 and event.button_index == _kb_pad("interact"): interact()
	if event is InputEventJoypadButton and event.pressed and _kb_pad("attack") >= 0 and event.button_index == _kb_pad("attack"):
		if gacha_anim_layer and is_instance_valid(gacha_anim_layer): _finish_gacha_anim(gacha_anim_layer)
		elif not menu_open and not drag_mode: attack()
	if event is InputEventJoypadButton and event.pressed and _kb_pad("skill") >= 0 and event.button_index == _kb_pad("skill") and not menu_open and not drag_mode: skill()
	if event is InputEventJoypadButton and event.pressed and _kb_pad("heal") >= 0 and event.button_index == _kb_pad("heal") and not menu_open and not drag_mode: use_meal()
	# Ver43: ui_cancel（Esc）でのカーソル解放は廃止。Escはメニュー開閉に一本化し、
	# 閉じた直後にカーソルだけ表示状態になる矛盾をなくした。
	if event is InputEventScreenTouch:
		if not touch_ui_shown:
			touch_ui_shown = true; joy_base.visible = true; joy_knob.visible = true
			for tk2 in touch_buttons: touch_buttons[tk2].visible = true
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
			var tsens: float = 0.006 * [0.6, 1.0, 1.5][clampi(cam_sens_idx, 0, 2)]  # Ver43
			yaw -= event.relative.x * tsens
			pitch = clamp(pitch - event.relative.y * tsens, -1.2, 0.6)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var msens: float = 0.003 * [0.6, 1.0, 1.5][clampi(cam_sens_idx, 0, 2)]  # Ver43
		yaw -= event.relative.x * msens
		pitch = clamp(pitch - event.relative.y * msens, -1.2, 0.6)

func _physics_process(delta: float) -> void:
	_sync_tick(delta)  # Ver44: サーバー同期（2秒デバウンス）
	_sync_mouse_mode()  # Ver43: どの操作の後でもカーソル状態を保証する
	# Ver40: ヒットストップ（反応・討伐の瞬間だけ僅かに遅くなる。UI・BGMは通常速度）
	if hitstop_t > 0.0:
		hitstop_t = max(0.0, hitstop_t - delta / max(Engine.time_scale, 0.01))  # 実時間で数える
		Engine.time_scale = lerpf(Engine.time_scale, 0.12, clamp(delta * 60.0, 0.0, 1.0))
	elif Engine.time_scale != 1.0:
		# Ver47: 復帰も一瞬で戻さず滑らかに加速する（カクつき感を減らす）
		Engine.time_scale = lerpf(Engine.time_scale, 1.0, clamp(delta * 18.0, 0.0, 1.0))
		if Engine.time_scale > 0.995: Engine.time_scale = 1.0
	_update_bgm(delta)
	_mp_poll(delta)  # Ver42: マルチプレイ（メニュー中も接続・他プレイヤー表示は続く）
	for srm2 in safe_ring_mats:  # Ver42: 安全地帯リングの脈動
		srm2.albedo_color.a = 0.22 + 0.12 * (0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0016))
	_update_v47_life(delta)  # Ver47: ルミ・花・鳥
	_update_v48_tower(delta)  # Ver48: 観測塔の光
	_update_v51(delta)  # Ver51: 桟橋ランタンの脈動
	_update_v52(delta)  # Ver52: 鯉の泳ぎと釣り
	_update_v53(delta)  # Ver53: トンボ・葦の揺れ・足元の土煙
	_update_v54_wind(delta)  # Ver54: 風の更新（メニュー中も流れ続ける）
	_update_v55(delta)  # Ver55: 洗濯物のはためき
	_update_v56(delta)  # Ver56: 屋台の幌のはためき
	_update_v59(delta)  # Ver59: 展望台の旗・風見の丘の発見
	_update_v61(delta)  # Ver61: 星屑の小径の光の流れ
	_update_v63(delta)  # Ver63: 大地の傷マーカーの脈動・表示切替
	_update_v82(delta)  # Ver82: 祭り提灯の揺れ・金属片の明滅
	if preview_root and is_instance_valid(preview_root): # Ver46/77: 装備画面モデル回転＋呼吸の上下・傾き（補間の二次運動）
		preview_root.rotation.y += delta * 0.9
		var pt := Time.get_ticks_msec() * 0.001
		preview_root.position.y = float(preview_root.get_meta("base_y", preview_root.position.y)) + sin(pt * 1.7) * 0.03
		preview_root.rotation.z = sin(pt * 1.7 + 0.6) * 0.02
	_pad_poll(delta)  # Ver89: メニュー中のコントローラー操作
	if menu_open: return
	play_seconds += delta  # Ver41: 冒険時間
	field_boss_check_t -= delta # Ver46: フィールドボスの復活チェック（5秒ごと）
	if field_boss_check_t <= 0.0:
		field_boss_check_t = 5.0; _spawn_field_bosses()
	if _apply_star_energy_recovery(int(Time.get_unix_time_from_system())) > 0:
		_update_event_label()
	_update_hud()
	if boss_active and boss:
		boss_atk_cd = max(0.0, boss_atk_cd - delta)
		var to_p2 := player.position - boss.position; to_p2.y = 0
		var spd := 5.5 if boss_hp > boss_max_hp * 0.5 else 7.5
		var bdir: Vector3 = to_p2.normalized() if to_p2.length() > 2.2 else Vector3.ZERO
		bdir = _safe_steer(boss.position, bdir)  # Ver42: ボスも町へは入らない
		boss.velocity.x = lerpf(boss.velocity.x, bdir.x * spd, delta * 3.5)
		boss.velocity.z = lerpf(boss.velocity.z, bdir.z * spd, delta * 3.5)
		boss.velocity.y = -20.0 if not boss.is_on_floor() else 0.0
		boss.move_and_slide()
		if to_p2.length() > 0.1: boss.rotation.y = lerp_angle(boss.rotation.y, atan2(to_p2.x, to_p2.z), delta * 5.0)
		if to_p2.length() >= 7.0 and boss_atk_cd < 0.45: boss_atk_cd = 0.45; boss_warned = false  # Ver39: 離れている間は予告前で待つ
		# Ver39: 衝撃波の予告（赤い輪が広がってから当たるので避けられる）
		if to_p2.length() < 9.0 and boss_atk_cd <= 0.45 and boss_atk_cd > 0.0 and not boss_warned:
			boss_warned = true
			var warn := MeshInstance3D.new(); var wam := TorusMesh.new()
			wam.inner_radius = 0.92; wam.outer_radius = 1.0; warn.mesh = wam
			var wmat := mat(Color(1.0, 0.25, 0.25, 0.55)); wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			wmat.emission_enabled = true; wmat.emission = Color(1.0, 0.2, 0.2)
			warn.material_override = wmat; warn.position = boss.position + Vector3(0, 0.55, 0)
			warn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(warn)
			var wtw := create_tween(); wtw.set_parallel(true)
			wtw.tween_property(warn, "scale", Vector3(6.5, 1.6, 6.5), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			wtw.tween_property(wmat, "albedo_color:a", 0.32, 0.45)
			wtw.chain().tween_callback(warn.queue_free)
			_play_se(392.0, 0.3, 0.1)
		if to_p2.length() < 7.0 and boss_atk_cd <= 0:
			boss_warned = false
			boss_atk_cd = 2.2 if boss_hp > boss_max_hp * 0.5 else 1.5
			var fx2 := MeshInstance3D.new(); var fxm := TorusMesh.new()
			fxm.inner_radius = 0.9; fxm.outer_radius = 1.0; fx2.mesh = fxm
			var fxmat := mat(Color(0.75, 0.3, 1.0, 0.8)); fxmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			fxmat.emission_enabled = true; fxmat.emission = Color(0.7, 0.3, 1.0)
			fx2.material_override = fxmat; fx2.position = boss.position + Vector3(0, 0.4, 0); add_child(fx2)
			var fxtw := create_tween(); fxtw.set_parallel(true)
			fxtw.tween_property(fx2, "scale", Vector3(7.0, 2.2, 7.0), 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			fxtw.tween_property(fxmat, "albedo_color:a", 0.0, 0.4)
			fxtw.chain().tween_callback(fx2.queue_free)
			_play_se(147.0, 0.4, 0.18)
			if to_p2.length() < 6.5 and not _in_safe_town(player.position):
				hp -= 22.0 * (1.0 - _costume_effect_value(party_idx, "guard")) * (1.0 - minf(float(_relic_stats(party_idx)["def"]), 80.0) / 100.0); combo = 0;  # Ver46: 衣装の軽減 hurt_flash_a = 1.0; knock_vel = to_p2.normalized() * 9.0; knock_vel.y = 3.0
				_update_hud(); show_msg("かげじいの闇の衝撃波！")
				if hp <= 0:
					hp = eff_max_hp(); player.position = Vector3(0,1.2,10)
					boss_active = false; boss.queue_free(); boss = null; _update_boss_label()
					show_msg("倒れた…村に戻された（再挑戦できる）")
	if boss_active and boss:
		for shi2 in boss_shards.size():
			var sh2: MeshInstance3D = boss_shards[shi2]
			var sha: float = anim_t * 1.5 + TAU * shi2 / max(boss_shards.size(), 1)
			sh2.position = Vector3(cos(sha) * 4.1, 1.6 + sin(anim_t * 2.2 + shi2) * 0.7, sin(sha) * 4.1)
			sh2.rotation.y = -sha; sh2.rotation.z = 0.35
		disp_boss = lerpf(disp_boss, clamp(boss_hp / max(boss_max_hp, 1.0), 0.0, 1.0), delta * 6.0)
		if boss_bar: boss_bar.size.x = 594.0 * disp_boss
	prev_skill_cd = skill_cd
	skill_cd = max(0.0, skill_cd - delta)
	if echo_t > 0.0:  # Ver76: 残響4セットのスタックは10秒で消える
		echo_t -= delta
		if echo_t <= 0.0: echo_stacks = 0
	if prev_skill_cd > 0.0 and skill_cd <= 0.0: _play_se(1568.0, 0.2, 0.09)
	if combo_t > 0:
		combo_t -= delta
		if combo_t <= 0: combo = 0
	fov_target = lerpf(fov_target, 75.0, delta * 2.2)
	if cam: cam.fov = lerpf(cam.fov, fov_target, clamp(delta * 7.0, 0.0, 1.0))
	hurt_flash_a = max(0.0, hurt_flash_a - delta * 1.6)
	if hurt_flash:  # Ver38: 被弾フラッシュ＋HP低下時の脈動警告を統合
		var low_a: float = (0.07 + 0.05 * sin(anim_t * 5.0)) if hp < eff_max_hp() * 0.3 else 0.0
		hurt_flash.color.a = max(hurt_flash_a * 0.28, low_a)
	if windmill_blades: windmill_blades.rotation.z += delta * (0.25 + wind_strength * 0.9)  # Ver54: 風車で風の強さが分かる
	for bf2 in butterflies:
		bf2["t"] += delta
		var bn: Node3D = bf2["node"]
		var bt: float = bf2["t"]
		bn.position = bf2["home"] + Vector3(sin(bt * 0.35) * 9.0, 0.6 + sin(bt * 2.3) * 0.45, cos(bt * 0.27) * 8.0)
		bn.rotation.y = cos(bt * 0.35) * 1.2
		var flap := sin(bt * 18.0) * 0.85
		for wch in bn.get_children():
			if wch.name == "w-1": wch.rotation.z = flap
			elif wch.name == "w1": wch.rotation.z = -flap
	anim_t += delta
	# Ver33: 目的ビーコン（滑らかに移動し脈動）・浮遊島・虹・攻撃チェーン期限
	if swing_chain_t > 0.0: swing_chain_t = max(0.0, swing_chain_t - delta)
	var obj_now := _objective_target()
	objective_valid = bool(obj_now[1])
	if objective_valid: objective_pos = obj_now[0]
	if objective_beacon:
		objective_beacon.visible = objective_valid and not menu_open
		objective_gem.visible = objective_beacon.visible
		if objective_valid:
			var beacon_target := objective_pos + Vector3(0, 23, 0)
			if objective_beacon.position.distance_to(beacon_target) > 60.0:
				objective_beacon.position = beacon_target
			else:
				objective_beacon.position = objective_beacon.position.lerp(beacon_target, clamp(delta * 5.0, 0.0, 1.0))
			var pulse := 1.0 + sin(anim_t * 3.2) * 0.16
			objective_beacon.scale = Vector3(pulse, 1.0, pulse)
			objective_gem.position = objective_beacon.position + Vector3(0, -19.2 + sin(anim_t * 2.4) * 0.45, 0)
			objective_gem.rotation.y += delta * 2.6
	for isl2 in float_islands:
		var isl_node: Node3D = isl2["node"]
		isl_node.position.y = isl2["base"].y + sin(anim_t * 0.45 + isl2["phase"]) * 1.6
		isl_node.rotation.y += delta * 0.05
	for cl2 in clouds:
		cl2.position.x += delta * 0.8
		if cl2.position.x > 250: cl2.position.x = -250
	if portal_node: portal_node.rotation.z += delta * 0.9
	if ruins_crystal:
		ruins_crystal.rotation.y += delta * 1.4
		ruins_crystal.position.y = 4.2 + sin(anim_t * 1.8) * 0.35
	if ruins_ring:
		ruins_ring.rotation.z += delta * 0.8
	for cri in circuit_rings.size():
		circuit_rings[cri].rotation.y += delta * (0.35 if cri % 2 == 0 else -0.5)  # Ver31: 演算回路の緩やかな逆回転
	shake_t = max(0.0, shake_t - delta)
	for bn2 in banners:
		bn2["t"] += delta
		var fl: MeshInstance3D = bn2["flag"]
		fl.rotation.y = sin(bn2["t"] * 2.2) * 0.28
		fl.rotation.z = sin(bn2["t"] * 3.1) * 0.07
	# Ver37: 操作案内は15秒で薄くなり、画面を占有し続けない（薄く残るので確認はできる）
	help_t += delta
	if help_label: help_label.modulate.a = lerpf(help_label.modulate.a, 0.0 if (boss_active or not opt_help) else (0.35 if help_t > 15.0 else 1.0), clamp(delta * 2.5, 0.0, 1.0))  # Ver39: ボス中は操作案内を消して被りを防ぐ
	if balloon:  # Ver41: 気球はゆっくり周回し、上下に漂う
		balloon_t += delta * 0.016
		balloon.position = Vector3(cos(balloon_t) * 88.0, 46.0 + sin(anim_t * 0.32) * 2.6, sin(balloon_t) * 88.0)
		balloon.rotation.y = -balloon_t + PI * 0.5
		balloon.rotation.z = sin(anim_t * 0.45) * 0.035
	for lp2 in lily_pads:  # Ver41: 睡蓮が水面で揺れる
		var lpn: MeshInstance3D = lp2["node"]
		var lph: float = float(lp2["phase"])
		lpn.position.y = float(lp2["base_y"]) + sin(anim_t * 1.5 + lph) * 0.05
		lpn.rotation.x = sin(anim_t * 1.2 + lph) * 0.05
		lpn.rotation.z = cos(anim_t * 1.05 + lph) * 0.05
		if lp2["lotus"]:
			lp2["lotus"].position.y = lpn.position.y + 0.34
			lp2["lotus"].rotation.z = sin(anim_t * 1.3 + lph) * 0.08
	for ps2 in plaza_stars:  # Ver38: 星飾りは輪を描いて浮遊・回転
		var psn: MeshInstance3D = ps2["node"]; var psa: float = anim_t * 0.35 + float(ps2["phase"])
		psn.position = Vector3(cos(psa) * 8.6, 2.0 + sin(anim_t * 1.8 + float(ps2["phase"]) * 3.0) * 0.28, sin(psa) * 9.0)
		psn.rotation.y += delta * 2.4; psn.rotation.z = sin(anim_t * 2.2 + float(ps2["phase"])) * 0.3
	for smk2 in chimney_smoke:  # Ver39: 煙がゆっくり立ち上って薄れる。Ver55: 風向きへ流れる
		var scyc: float = fmod(anim_t * 0.16 + float(smk2["phase"]), 1.0)
		var smn: MeshInstance3D = smk2["node"]
		var local_wind := Basis(Vector3.UP, float(smk2.get("rot", 0.0))).inverse() * Vector3(sin(wind_angle), 0, cos(wind_angle))
		smn.position = Vector3(1.8, 5.6 + scyc * 2.6, sin(anim_t + float(smk2["phase"]) * 9.0) * 0.12) + local_wind * scyc * (0.5 + wind_strength * 2.4)
		var sms: float = 0.7 + scyc * 1.9
		smn.scale = Vector3(sms, sms * 0.8, sms)
		smk2["mat"].albedo_color.a = 0.55 * (1.0 - scyc) * minf(scyc * 6.0, 1.0)
	for jet2 in fountain_jets:  # Ver39: 噴水の粒が放物線で落ちる
		var jcyc: float = fmod(anim_t * 0.85 + float(jet2["phase"]), 1.0)
		var jang: float = float(jet2["angle"])
		jet2["node"].position = Vector3(cos(jang) * jcyc * 1.55, 2.55 + sin(jcyc * PI) * 0.85 - jcyc * 1.45, sin(jang) * jcyc * 1.55)
		var jsc: float = 1.0 - jcyc * 0.35
		jet2["node"].scale = Vector3(jsc, jsc, jsc)
	for pen2 in pennants:  # Ver37: 三角旗の揺れ
		var pn: MeshInstance3D = pen2["node"]
		pn.rotation.z = sin(anim_t * 2.6 + pen2["phase"]) * 0.22
		pn.rotation.x = PI + sin(anim_t * 3.4 + pen2["phase"] * 1.7) * 0.14
	# Ver36: 提灯の揺れ・流れ星・接地影の更新
	for lant2 in lanterns:
		var ln: MeshInstance3D = lant2["node"]
		ln.position = lant2["base"] + Vector3(sin(anim_t * 1.3 + lant2["phase"]) * 0.09, sin(anim_t * 1.7 + lant2["phase"] * 1.4) * 0.06, cos(anim_t * 1.1 + lant2["phase"]) * 0.09)
		ln.rotation.z = sin(anim_t * 1.3 + lant2["phase"]) * 0.16
	if blob_shadow:
		var ground_y := -59.9 if in_dungeon else _terrain_h(player.position.x, player.position.z) + 0.06
		var hgt: float = clamp(player.position.y - ground_y, 0.0, 12.0)
		blob_shadow.position = Vector3(player.position.x, ground_y + 0.03, player.position.z)
		var bs_scale: float = clamp(1.15 - hgt * 0.055, 0.45, 1.15) * _char_body(party_idx).x  # Ver65: 接地影も体の幅に合わせる
		blob_shadow.scale = Vector3(bs_scale, 1.0, bs_scale)
		blob_shadow.material_override.albedo_color.a = clamp(0.36 - hgt * 0.022, 0.1, 0.36)
	# Ver29: 波紋・鳥・ターゲットマーカーの更新
	for rp in pond_ripples:
		rp["t"] = fmod(float(rp["t"]) + delta * 0.28, 1.0)
		var rps: float = 0.6 + float(rp["t"]) * 5.2
		rp["node"].scale = Vector3(rps, 1.0, rps)
		rp["mat"].albedo_color.a = 0.55 * (1.0 - float(rp["t"]))
	for bd2 in birds:
		bd2["t"] += delta * 0.11
		var bn3: Node3D = bd2["node"]; var ba3: float = bd2["t"]
		bn3.position = Vector3(cos(ba3) * bd2["r"], bd2["h"] + sin(anim_t * 0.9 + bd2["r"]) * 1.6, sin(ba3) * bd2["r"])
		bn3.rotation.y = -ba3
		var bflap := sin(anim_t * 9.0 + bd2["r"]) * 0.55
		for bwch in bn3.get_children():
			if bwch.name == "bw-1": bwch.rotation.z = bflap
			elif bwch.name == "bw1": bwch.rotation.z = -bflap
	if target_marker:
		var tbest: Node3D = null; var tbest_d := 13.0
		for te in enemies:
			if bool(te.get("dungeon", false)) != in_dungeon: continue
			var td: float = te["node"].position.distance_to(player.position)
			if td < tbest_d: tbest_d = td; tbest = te["node"]
		target_marker.visible = tbest != null and not menu_open
		if tbest:
			var tms: float = 1.25 + sin(anim_t * 6.0) * 0.14
			target_marker.position = tbest.position + Vector3(0, -0.55, 0)
			target_marker.scale = Vector3(tms, 1.0, tms)
			target_marker.rotation.y += delta * 2.4
	msg_pop = max(0.0, msg_pop - delta * 4.5)
	if msg_bg:  # Ver39: メッセージピルのポップ（下地と文字を一緒に）
		var mps: float = 1.0 + sin(msg_pop * PI) * 0.035
		msg_bg.pivot_offset = Vector2(400, 26); msg_bg.scale = Vector2(mps, mps)
		if msg_label: msg_label.pivot_offset = Vector2(450, 20); msg_label.scale = Vector2(mps, mps)
	if msg_t > 0:
		msg_t -= delta
		var msg_a: float = clamp(msg_t / 0.6, 0.0, 1.0)
		if msg_label: msg_label.modulate.a = msg_a
		if msg_bg: msg_bg.modulate.a = msg_a  # Ver38: 下地も一緒にフェード
		if speaker_label and speaker_label.text != "": speaker_label.modulate.a = msg_a
	disp_hp = lerpf(disp_hp, clamp(hp / max(eff_max_hp(), 1.0), 0.0, 1.0), delta * 7.0)
	disp_st = lerpf(disp_st, clamp(stamina / 100.0, 0.0, 1.0), delta * 10.0)
	disp_sk = lerpf(disp_sk, 1.0 - clamp(skill_cd / 8.0, 0.0, 1.0), delta * 10.0)
	if hp_bar:
		hp_bar.size.x = 340.0 * disp_hp
		hp_bar.color = Color(0.95, 0.3, 0.3) if hp < eff_max_hp() * 0.3 and sin(anim_t * 6.0) > 0.0 else Color(0.25, 0.85, 0.4)
	if st_bar:
		st_bar.size.x = 340.0 * disp_st
		st_bar.color = Color(0.95, 0.35, 0.3) if stamina < 20.0 and sin(anim_t * 7.0) > 0.0 else Color(0.35, 0.75, 1.0)
	if combo_bar:
		combo_bar.visible = combo >= 3 and combo_t > 0.0
		if combo_bar.visible: combo_bar.size.x = 220.0 * clamp(combo_t / 3.5, 0.0, 1.0)
	if sk_bar:
		sk_bar.size.x = 340.0 * disp_sk
		# Ver37: スキル回復完了後はバーが脈動して使えることが分かる
		sk_bar.color = Color(1.0, 0.8, 0.3).lerp(Color(1.0, 0.95, 0.6), 0.5 + sin(anim_t * 6.0) * 0.5) if skill_cd <= 0.0 else Color(0.75, 0.6, 0.35)
	if combo_pop > 0: combo_pop = max(0.0, combo_pop - delta * 3.5)
	if combo_label:
		var cs := 1.0 + combo_pop * 0.35
		combo_label.scale = Vector2(cs, cs)
		combo_label.pivot_offset = Vector2(320, 30)
	if fire_node:
		var fs := 1.0 + sin(anim_t * 11.0) * 0.14
		fire_node.scale = Vector3(fs, 1.0 + sin(anim_t * 13.0) * 0.2, fs)
	# 昼夜サイクル（1周=約4分）
	day_t = fmod(day_t + delta / 240.0, 1.0)
	var sun_a := day_t * TAU
	sun.rotation_degrees = Vector3(-rad_to_deg(sin(sun_a)) * 0.9 - 10, -30, 0)
	var daylight: float = clamp(sin(sun_a) * 1.6 + 0.35, 0.06, 1.0)
	# Ver50: 夜が暗すぎないよう、太陽光に下限＋月明かり＋環境光＋足元の星明かりで底上げ。
	# daylight自体は星・蛍・窓明かり等の判定用に従来のまま（急な切り替わりなし）
	var night_f: float = clamp((0.55 - daylight) * 2.2, 0.0, 1.0)
	sun.light_energy = 0.44 + daylight * 0.30  # Ver89: 昼の上限0.74まで下げ白飛び抑制、夜の下限は維持
	sun.light_color = Color(1.0, 0.98, 0.94).lerp(Color(1.0, 0.72, 0.5), clamp(1.0 - abs(daylight - 0.45) * 2.6, 0.0, 1.0) * 0.55)
	if moon: moon.light_energy = night_f * 0.5
	if env_ref:
		env_ref.ambient_light_energy = 0.72 + daylight * 0.08  # Ver89: 昼の環境光上限0.80、夜は従来通り
		env_ref.fog_light_color = Color(0.75, 0.85, 0.95).lerp(Color(0.3, 0.38, 0.58), night_f)
	if player_lantern and player:
		player_lantern.position = player.position + Vector3(0, 2.4, 0)
		player_lantern.light_energy = night_f * 0.85 + (0.55 if in_dungeon else 0.0)
	psm.sky_top_color = Color(0.25,0.55,0.95).lerp(Color(0.1,0.16,0.38), 1.0 - daylight)
	psm.sky_horizon_color = Color(0.62,0.80,0.98).lerp(Color(0.3,0.36,0.56), 1.0 - daylight)
	psm.ground_bottom_color = Color(0.2,0.35,0.2).lerp(Color(0.12,0.18,0.26), 1.0 - daylight)
	psm.ground_horizon_color = psm.sky_horizon_color
	for ll2 in lamp_lights: ll2.light_energy = (1.0 - daylight) * 1.5
	for wm2 in window_mats: wm2.emission_energy_multiplier = 0.35 + (1.0 - daylight) * 1.7  # Ver39: 夜は窓明かり
	for lo in lantern_orbs:
		var lp := 0.35 + (1.0 - daylight) * 1.5 + sin(anim_t * 3.0 + lo.global_position.x) * 0.12 * (1.0 - daylight)
		lo.material_override.emission_energy_multiplier = lp
	if fireflies: fireflies.emitting = daylight < 0.35 and not in_dungeon
	if star_mat: star_mat.albedo_color.a = clamp((0.42 - daylight) * 2.2, 0.0, 0.95) * (0.82 + sin(anim_t * 2.6) * 0.18)
	for rbm2 in rainbow_mats: rbm2.albedo_color.a = 0.36 * daylight  # Ver33: 虹は昼だけ
	for ss2 in shooting_stars:  # Ver36: 流れ星は夜だけ周期的に流れる
		var cyc: float = fmod(anim_t * 0.14 + ss2["phase"], 1.0)
		var night_a: float = clamp((0.4 - daylight) * 2.4, 0.0, 1.0)
		ss2["mat"].albedo_color.a = night_a * sin(cyc * PI) * 0.9
		var sx0: float = -140.0 + fmod(ss2["seed"] * 13.0, 180.0)
		ss2["node"].position = Vector3(sx0 + cyc * 90.0, 78.0 - cyc * 26.0, -120.0 + fmod(ss2["seed"], 60.0))
		ss2["node"].rotation.z = -0.28
	for ap in apple_nodes.duplicate():
		ap.rotation.z = sin(anim_t * 2.0 + ap.position.x * 0.7) * 0.16  # Ver41: りんごが風に揺れる
		ap.position.y = _terrain_h(ap.position.x, ap.position.z) + 0.7 + sin(anim_t * 1.7 + ap.position.z * 0.6) * 0.07
		if ap.position.distance_to(player.position) < 1.8:
			apples += 1; _mark_collected(collected_apples, int(ap.get_meta("cid", -1)))
			ap.queue_free(); apple_nodes.erase(ap); _sub_progress("apple"); _check_explore_rewards()
			show_msg("りんごを入手（%d個）" % apples); _update_hud(); save_game()
	# 星のかけら収集
	for st in stars.duplicate():
		st.rotation.y += delta * 2.0
		st.position.y = _terrain_h(st.position.x, st.position.z) + 1.2 + sin(anim_t * 2.1 + st.position.x * 0.35) * 0.22  # Ver41: 星のかけらが浮遊する
		var st_s: float = 1.0 + sin(anim_t * 3.4 + st.position.z * 0.4) * 0.12
		st.scale = Vector3(st_s, st_s, st_s)
		if st.position.distance_to(player.position) < 2.2:
			star_count += 1; gems += 20; _mark_collected(collected_stars, int(st.get_meta("cid", -1)))
			_burst(st.position, Color(1.0,0.85,0.35), 26); st.queue_free(); stars.erase(st)
			_sub_progress("star"); _check_story(); _check_explore_rewards()
			show_msg("星のかけらを入手！（%d/20）ジェム+20" % star_count)
			_update_hud(); _update_quest(); save_game()
	# Ver40: 村人の巡回（加減速・向き・腕振り・上下動を補間して滑らかに歩く）
	for vg2 in villagers:
		var vn2: Node3D = vg2["node"]
		var vphase: float = float(vg2["phase"]) + anim_t * 5.2
		if float(vg2["pause"]) > 0.0:
			vg2["pause"] = float(vg2["pause"]) - delta
			vg2["vel"] = (vg2["vel"] as Vector3).lerp(Vector3.ZERO, clamp(delta * 6.0, 0.0, 1.0))
			vn2.position.y = lerpf(vn2.position.y, 0.0, clamp(delta * 8.0, 0.0, 1.0))
			vn2.rotation.z = lerpf(vn2.rotation.z, sin(anim_t * 1.6 + float(vg2["phase"])) * 0.02, clamp(delta * 5.0, 0.0, 1.0))  # Ver55: 立ち止まりの呼吸揺れ
			for vai in 2:
				var varm2: MeshInstance3D = vg2["arms"][vai]
				varm2.rotation.x = lerpf(varm2.rotation.x, sin(anim_t * 1.6 + float(vg2["phase"])) * 0.08, clamp(delta * 5.0, 0.0, 1.0))
		else:
			var vtarget: Vector3 = vg2["route"][int(vg2["wp"])]
			var vto := vtarget - vn2.position; vto.y = 0
			if vto.length() < 0.7:
				vg2["wp"] = (int(vg2["wp"]) + 1) % 4
				vg2["pause"] = randf_range(1.6, 3.6)
			else:
				var vdir := vto.normalized()
				var vspd: float = float(vg2["speed"]) * clamp(vto.length() / 3.0, 0.35, 1.0)
				vg2["vel"] = (vg2["vel"] as Vector3).lerp(vdir * vspd, clamp(delta * 3.2, 0.0, 1.0))
				vn2.rotation.y = lerp_angle(vn2.rotation.y, atan2(vdir.x, vdir.z), clamp(delta * 4.5, 0.0, 1.0))
				vn2.position.y = abs(sin(vphase)) * 0.07
				vn2.rotation.z = sin(vphase) * 0.045  # Ver55: 歩行の腰揺れ（骨格の二次運動）
				for vai2 in 2:
					var varm3: MeshInstance3D = vg2["arms"][vai2]
					varm3.rotation.x = sin(vphase) * 0.5 * (1.0 if vai2 == 0 else -1.0)
		vn2.position += (vg2["vel"] as Vector3) * delta
		vn2.position.y = max(vn2.position.y, 0.0)
	# Ver40: 猫は噴水の周りをゆっくり回り、時々止まってしっぽを揺らす
	if plaza_cat:
		cat_t += delta * 0.055
		var cat_r := 11.5 + sin(cat_t * 2.3) * 1.6
		var cat_pos := Vector3(cos(cat_t) * cat_r, 0, sin(cat_t) * cat_r)
		var cat_dir := cat_pos - plaza_cat.position; cat_dir.y = 0
		plaza_cat.position = plaza_cat.position.lerp(cat_pos, clamp(delta * 2.2, 0.0, 1.0))
		plaza_cat.position.y = abs(sin(anim_t * 6.5)) * 0.045
		if cat_dir.length() > 0.05:
			plaza_cat.rotation.y = lerp_angle(plaza_cat.rotation.y, atan2(cat_dir.x, cat_dir.z), clamp(delta * 4.0, 0.0, 1.0))
		if cat_tail: cat_tail.rotation.z = sin(anim_t * 3.4) * 0.45
		for cli in cat_legs.size():  # Ver55: 猫の脚（対角の脚が一緒に動く歩行）
			var cleg: MeshInstance3D = cat_legs[cli]
			cleg.rotation.x = sin(anim_t * 7.0 + (0.0 if cli % 3 == 0 else PI)) * 0.5
		if cat_head_node: cat_head_node.position.y = 0.58 + sin(anim_t * 7.0) * 0.035  # Ver55: 頭の上下
	# Ver41: 調べられる相手の案内（interact() の対象・範囲と対応。近い時だけ滑らかに出す）
	var prompt_now := ""
	if story_state == 7 and player.position.distance_to(ruins_pos + Vector3(0,1,0)) < 7.0: prompt_now = "E／調べる：観測遺跡に触れる"
	elif not boss_active and player.position.distance_to(boss_pos + Vector3(0,1,-20)) < 8.0: prompt_now = "E／調べる：週討伐に挑む"
	elif not in_dungeon and _near_portal_idx() >= 0: prompt_now = "E／調べる：%sに入る" % DUNGEON_DEFS[_near_portal_idx()]["name"]
	elif in_dungeon and player.position.distance_to(dungeon_origin + Vector3(0,1,24)) < 4.5: prompt_now = "E／調べる：星骸洞から戻る"
	elif fish_state == 2: prompt_now = "E／釣り上げる！"
	elif fish_state == 1: prompt_now = "釣り中…「！」を待とう（Eで糸を上げる）"
	elif player.position.distance_to(_pier_end_pos()) < 3.6: prompt_now = "E／調べる：桟橋で釣りをする"
	else:
		for c2 in chests:
			if not c2["opened"] and player.position.distance_to(c2["node"].position + Vector3(0,1,0)) < 3.5:
				prompt_now = "E／調べる：宝箱を開ける"; break
		if prompt_now == "" and _near_stall_idx() >= 0:
			prompt_now = "E／調べる：屋台で試食する"  # Ver56
		if prompt_now == "" and plaza_cat and player.position.distance_to(plaza_cat.position + Vector3(0, 0.5, 0)) < 2.6:
			prompt_now = "E／調べる：猫をなでる"  # Ver55
		if prompt_now == "":
			for vg4 in villagers:
				if player.position.distance_to(vg4["node"].position + Vector3(0,1,0)) < 3.4:
					prompt_now = "E／調べる：%sと話す" % vg4["name"]; break
		if prompt_now == "" and player.position.distance_to(second_town_pos + Vector3(-13, 1, -7)) < 4.5: prompt_now = "E／調べる：星見の里の看板"
		if prompt_now == "" and player.position.distance_to(camp_pos + Vector3(0,1,0)) < 4.0: prompt_now = "E／調べる：料理する（りんご2個）"
		if prompt_now == "" and player.position.distance_to(npc_pos + Vector3(0,1,0)) < 4.0: prompt_now = "E／調べる：村人と話す"
		if prompt_now == "" and player.position.distance_to(statue_pos + Vector3(0,1,0)) < 5.0: prompt_now = "E／調べる：星詠みの碑で回復"
		if prompt_now == "" and player.position.distance_to(warp_pos + Vector3(0,1,0)) < 5.0: prompt_now = "E／調べる：星門（村へ転移）" if warp_unlocked else "E／調べる：星門を解放する"
	if prompt_now != "" and prompt_now != prompt_text_cache:
		prompt_text_cache = prompt_now
		if prompt_label: prompt_label.text = prompt_now
	prompt_a = lerpf(prompt_a, 1.0 if prompt_now != "" else 0.0, clamp(delta * 9.0, 0.0, 1.0))
	if prompt_bg: prompt_bg.modulate.a = prompt_a * (0.92 + sin(anim_t * 4.0) * 0.08)
	if prompt_label: prompt_label.modulate.a = prompt_a
	# ミニマップ更新（プレイヤー中心・北が上・0.15秒間隔で軽量化）
	mm_t -= delta
	if minimap and mm_t <= 0:
		mm_t = 0.15
		_update_story_label()  # Ver33: 目的地までの距離を更新
		# Ver37: ドットはプール再利用（0.15秒ごとの生成・破棄をやめてカクつきを減らす）
		var mm_used := [0]
		var center := minimap.position + Vector2(100, 100)
		_update_minimap_terrain()  # Ver42: 地形図もプレイヤー中心で流す
		var add_dot = func(world_pos: Vector3, c: Color, sz: float):
			var rel := Vector2(world_pos.x - player.position.x, world_pos.z - player.position.z) * 0.9
			rel = rel.clamp(Vector2(-94, -94), Vector2(94, 94))  # Ver42: 四角マップの縁で止める
			var di: int = mm_used[0]; mm_used[0] += 1
			var dot: Panel
			if di < mm_dots.size():
				dot = mm_dots[di]
			else:
				dot = Panel.new(); dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var nsb := StyleBoxFlat.new(); dot.add_theme_stylebox_override("panel", nsb)
				minimap.get_parent().add_child(dot); mm_dots.append(dot)
			var sb: StyleBoxFlat = dot.get_theme_stylebox("panel")
			sb.bg_color = c; sb.set_corner_radius_all(int(sz / 2))
			dot.size = Vector2(sz, sz); dot.position = center + rel - Vector2(sz/2, sz/2)
			dot.visible = not menu_open and opt_minimap
		add_dot.call(npc_pos, Color(1,0.85,0.2), 12)
		for vg3 in villagers: add_dot.call(vg3["node"].position, Color(1, 0.75, 0.55), 9)  # Ver40: 村人の位置
		add_dot.call(statue_pos, Color(0.5,0.9,1), 12)
		add_dot.call(ruins_pos, Color(0.45,0.9,1.0), 13)
		add_dot.call(boss_pos, Color(0.85,0.3,1), 14)
		add_dot.call(warp_pos, Color(1,0.3,0.3) if not warp_unlocked else Color(0.4,0.7,1), 12)
		for e in enemies: add_dot.call(e["node"].position, Color(1,0.3,0.3) if int(e.get("field_boss", -1)) >= 0 else Color(0.4,1,0.5), 15 if int(e.get("field_boss", -1)) >= 0 else 8) # Ver46
		# Ver41: 近くの未取得の星のかけら・宝箱も表示（探索の手がかり。遠いものは出さない）
		for st2 in stars:
			if st2.position.distance_to(player.position) < 110.0: add_dot.call(st2.position, Color(1.0, 0.85, 0.3), 7)
		for c3 in chests:
			if not c3["opened"] and c3["node"].position.distance_to(player.position) < 110.0: add_dot.call(c3["node"].position, Color(0.85, 0.5, 1.0), 9)
		if objective_valid: add_dot.call(objective_pos, Color(1,0.82,0.25), 16)  # Ver33: 目的地は金色
		add_dot.call(player.position, Color(1,1,1), 14)
		if mm_arrow:  # Ver39: 向き矢印（北が上のまま回る）
			mm_arrow.visible = not menu_open
			mm_arrow.rotation = atan2(cos(player.rotation.y), sin(player.rotation.y))
		for extra_i in range(mm_used[0], mm_dots.size()): mm_dots[extra_i].visible = false  # Ver37: 余ったプールは隠す
	if face_t > 0.0:
		face_t = max(0.0, face_t - delta)
		player.rotation.y = lerp_angle(player.rotation.y, face_yaw, clamp(delta * 18.0, 0.0, 1.0))
	hurt_cd = max(0.0, hurt_cd - delta); attack_cd = max(0.0, attack_cd - delta)
	for e in enemies:
		if bool(e.get("dungeon", false)) != in_dungeon: continue
		var n: CharacterBody3D = e["node"]; e["t"] += delta
		# Ver33: スライムの瞬き（個体ごとにずらして自然に）
		if e.has("eyes"):
			var blink_phase := fmod(float(e["t"]) * 0.55, 3.7)
			var eye_sy := 0.12 if blink_phase < 0.13 else 1.0
			for eye_node in e["eyes"]:
				if is_instance_valid(eye_node): eye_node.scale.y = lerpf(eye_node.scale.y, eye_sy, clamp(delta * 26.0, 0.0, 1.0))
		if e.has("sprout") and is_instance_valid(e["sprout"]):  # Ver56: 芽が跳ねに遅れて揺れる（二次運動）
			e["sprout"].rotation.z = 0.35 + sin(float(e["t"]) * 6.0 - 0.9) * 0.20
			e["sprout"].rotation.x = sin(float(e["t"]) * 6.0 - 1.4) * 0.12
		var to_p := player.position - n.position; to_p.y = 0
		var dir := Vector3.ZERO
		# Ver42: プレイヤーが町の中にいる間は追跡しない（町は安全地帯）
		if to_p.length() < 22.0 and not _in_safe_town(player.position): dir = to_p.normalized()
		else: dir = Vector3(sin(e["t"]*0.7), 0, cos(e["t"]*0.5)).normalized() * 0.4
		dir = _safe_steer(n.position, dir)
		var kbv: Vector3 = e.get("kb_vel", Vector3.ZERO)
		kbv = kbv.move_toward(Vector3.ZERO, delta * 22.0); e["kb_vel"] = kbv
		# Ver29: 攻撃の予備動作（潰れてから当たるので避けられる）
		var windup: float = float(e.get("windup", 0.0))
		if to_p.length() < 2.0 and hurt_cd <= 0 and not _in_safe_town(player.position): windup += delta
		else: windup = max(0.0, windup - delta * 2.0)
		e["windup"] = windup
		if e.has("label") and is_instance_valid(e["label"]):
			e["label"].visible = to_p.length() < 18.0
		if e.has("alert") and is_instance_valid(e["alert"]):  # Ver38: 近づいて追跡中／予備動作中だけ「！」
			e["alert"].visible = to_p.length() < 14.0 and (float(e.get("windup", 0.0)) > 0.0 or to_p.length() < 7.0)
			var alert_s: float = 1.0 + sin(anim_t * 9.0 + float(e["t"])) * 0.18
			e["alert"].scale = Vector3(alert_s, alert_s, alert_s)
		var espd: float = [3.2, 4.3, 3.0, 2.3][int(e.get("kind", 0))]
		if windup > 0.0: espd *= 0.25
		if to_p.length() < 22.0: espd *= clamp(to_p.length() / 6.0, 0.3, 1.0)
		var sep := Vector3.ZERO
		for e2 in enemies:  # Ver52: 別エリアの敵とは分離計算しない
			if e2 == e or bool(e2.get("dungeon", false)) != in_dungeon: continue
			var sd: Vector3 = n.position - e2["node"].position; sd.y = 0
			if sd.length() > 0.01 and sd.length() < 1.7: sep += sd.normalized() * (1.7 - sd.length()) * 1.6
		n.velocity.x = lerpf(n.velocity.x, dir.x * espd + kbv.x + sep.x, delta * 6.0)
		n.velocity.z = lerpf(n.velocity.z, dir.z * espd + kbv.z + sep.z, delta * 6.0)
		n.velocity.y = -20.0 if not n.is_on_floor() else 0.0
		n.move_and_slide()
		var hop: float = 0.5 - 0.5 * cos(e["t"] * 6.0)
		n.position.y = (float(e.get("base_y", 0.75)) if in_dungeon else _terrain_h(n.position.x, n.position.z) + float(e.get("base_y", 0.75))) + hop * hop * 0.4
		var sq2 := 1.0 + sin(e["t"] * 6.0) * 0.08
		n.scale.y = n.scale.x * (2.0 - sq2) * (1.0 - clamp(float(e.get("windup", 0.0)) / 0.38, 0.0, 1.0) * 0.38)
		var bsx: float = float(e.get("base_sx", n.scale.x))  # Ver37: 被弾ポップの減衰
		n.scale.x = lerpf(n.scale.x, bsx, clamp(delta * 9.0, 0.0, 1.0)); n.scale.z = n.scale.x
		n.rotation.z = sin(e["t"] * 6.0) * 0.07
		# Ver39: 近くではプレイヤー、遠くでは進む向きを向く（向きが自然に読める）
		var face_dir: Vector3 = to_p if to_p.length() < 22.0 else Vector3(n.velocity.x, 0, n.velocity.z)
		if face_dir.length() > 0.1: n.rotation.y = lerp_angle(n.rotation.y, atan2(face_dir.x, face_dir.z), delta * 6.0)
		if to_p.length() < 1.9 and hurt_cd <= 0 and float(e.get("windup", 0.0)) >= 0.38 and not _in_safe_town(player.position):
			e["windup"] = 0.0
			var hurt_amt := (24.0 if int(e.get("field_boss", -1)) >= 0 else 8.0) * (1.0 - _costume_effect_value(party_idx, "guard")) * (1.0 - minf(float(_relic_stats(party_idx)["def"]), 80.0) / 100.0)  # Ver76: 防御％は被ダメージ直接軽減（上限80％）
			hp -= hurt_amt; hurt_cd = 0.8; combo = 0; combo_t = 0.0; hurt_flash_a = 1.0; _update_hud(); _play_se(196.0, 0.25, 0.16)
			_dmg_number(player.position, hurt_amt, Color(1,0.4,0.4))
			knock_vel = -to_p.normalized() * 7.0; knock_vel.y = 2.5
			if hp <= 0:
				hp = eff_max_hp(); player.position = Vector3(0, 1.2, 10); _update_hud()
	for g in pickups.duplicate():
		g.rotation.y += delta * 3.0
		g.position.y = (dungeon_origin.y + 0.8 if g.position.y < -10.0 else _terrain_h(g.position.x, g.position.z) + 0.8) + sin(anim_t * 3.2 + g.position.x) * 0.14
		var gd: float = g.position.distance_to(player.position + Vector3(0, 0.8, 0))
		if gd < 6.0 and gd > 0.01:
			g.position = g.position.lerp(player.position + Vector3(0, 0.8, 0), clamp(delta * (7.0 - gd) * 1.1, 0.0, 0.55))
		if g.position.distance_to(player.position) < 1.5:
			gems += 5; g.queue_free(); pickups.erase(g); _update_hud(); _play_se(1318.0, 0.18, 0.12)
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
	smooth_input = smooth_input.lerp(input_dir, clamp(delta * 11.0, 0.0, 1.0))
	if smooth_input.length() < 0.02 and input_dir.length() < 0.02: smooth_input = Vector2.ZERO
	input_dir = smooth_input
	var dash := ((_kb_key("dash") != 0 and Input.is_key_pressed(_kb_key("dash"))) or touch_dash or (pads.size() > 0 and ((_kb_pad("dash") >= 0 and Input.is_joy_button_pressed(pads[0], _kb_pad("dash"))) or Input.get_joy_axis(pads[0], JOY_AXIS_TRIGGER_RIGHT) > 0.4)))  # Ver92: RTは固定の予備 and stamina > 1.0 and input_dir.length() > 0.1
	if dash: stamina = max(0.0, stamina - delta * 22.0)
	elif player.is_on_floor(): stamina = min(100.0, stamina + delta * 18.0)
	var speed := (14.0 if dash else 7.0) * (1.0 + _costume_effect_value(party_idx, "speed"))  # Ver46: 衣装の移動速度
	if dash: fov_target = max(fov_target, 80.0)
	var dir := (Basis(Vector3.UP, yaw) * Vector3(input_dir.x, 0, input_dir.y))
	if dir.length() > 0.01:
		dir = dir.normalized()
		player.rotation.y = lerp_angle(player.rotation.y, atan2(dir.x, dir.z), delta * 12.0)
	var in_water: bool = Vector2(player.position.x-pond_pos.x, player.position.z-pond_pos.z).length() < 17.0 and player.position.y < 1.6
	var near_cliff: bool = abs(player.position.z - (cliff_pos.z - 2.6)) < 1.6 and abs(player.position.x - cliff_pos.x) < 8.5 and player.position.y < 14.5
	var climbing: bool = near_cliff and input_dir.y < -0.3 and stamina > 1.0
	if in_water:
		speed = 4.5
		stamina = max(0.0, stamina - delta * (10.0 if dash else 4.0))
		player.velocity.y = (1.0 - player.position.y) * 3.0
	var accel := 26.0 if dir.length() > 0.01 else 34.0
	if not player.is_on_floor(): accel = 12.0
	var target_hv: Vector2 = Vector2(dir.x, dir.z) * speed * min(input_dir.length(), 1.0)
	var cur_hv: Vector2 = Vector2(player.velocity.x, player.velocity.z).move_toward(target_hv, accel * delta)
	knock_vel = knock_vel.move_toward(Vector3.ZERO, delta * 26.0)
	lunge_vel = lunge_vel.move_toward(Vector3.ZERO, delta * 14.0)
	player.velocity.x = cur_hv.x + knock_vel.x + lunge_vel.x; player.velocity.z = cur_hv.y + knock_vel.z + lunge_vel.z
	if climbing:
		player.velocity.y = 4.0; player.velocity.z = -1.0
		stamina = max(0.0, stamina - delta * 16.0)
	gliding = not climbing and not in_water and not player.is_on_floor() and player.velocity.y < 0 and stamina > 1.0 and ((_kb_key("jump") != 0 and Input.is_key_pressed(_kb_key("jump"))) or touch_jump or (pads.size() > 0 and _kb_pad("jump") >= 0 and Input.is_joy_button_pressed(pads[0], _kb_pad("jump"))))  # Ver92: パッドでも滑空可に
	if gliding:
		player.velocity.y = max(player.velocity.y - 6.0 * delta, -2.2)
		# Ver54: 風に乗ると滑空が伸び、スタミナ消費も少し減る（向き・強さで変化）
		var wind_vec := Vector3(sin(wind_angle), 0, cos(wind_angle)) * wind_strength
		player.velocity.x += wind_vec.x * delta * 2.4
		player.velocity.z += wind_vec.z * delta * 2.4
		stamina = max(0.0, stamina - delta * (12.0 - wind_strength * 3.0))
	elif not player.is_on_floor() and not in_water and not climbing: player.velocity.y -= 30.0 * delta
	elif jump_buf_t > 0 and (player.is_on_floor() or coyote_t > 0):
		player.velocity.y = 11.0; jump_buf_t = 0.0; coyote_t = 0.0; _play_se(659.0, 0.16, 0.08)
	if knock_vel.y > 0.5 and player.is_on_floor(): player.velocity.y = knock_vel.y; knock_vel.y = 0.0
	fall_speed = player.velocity.y
	player.move_and_slide()
	if player.is_on_floor():
		coyote_t = 0.12
		if not was_on_floor and fall_speed < -6.0:
			land_squash = clamp(-fall_speed / 22.0, 0.25, 0.8)
			cam_land_dip = land_squash * 0.38  # Ver48: 着地でカメラも僅かに沈んで滑らかに戻る
			_burst(player.position + Vector3(0, 0.25, 0), Color(0.9, 0.88, 0.8), 14)
	else:
		coyote_t = max(0.0, coyote_t - delta)
	was_on_floor = player.is_on_floor()
	jump_buf_t = max(0.0, jump_buf_t - delta)
	if (_kb_key("jump") != 0 and Input.is_key_pressed(_kb_key("jump"))) or touch_jump or (pads.size() > 0 and _kb_pad("jump") >= 0 and Input.is_joy_button_pressed(pads[0], _kb_pad("jump"))):  # Ver92
		jump_buf_t = 0.12
	var hspeed := Vector2(player.velocity.x, player.velocity.z).length()
	var yaw_rate: float = wrapf(yaw - prev_yaw, -PI, PI) / max(delta, 0.001)
	prev_yaw = yaw
	if in_water:
		visual.position.y = lerpf(visual.position.y, -0.35 + sin(anim_t * 2.6) * 0.07, delta * 6.0)
		visual.rotation.x = lerpf(visual.rotation.x, 0.32, delta * 5.0)
		visual.rotation.z = sin(anim_t * 2.2) * 0.06
	elif climbing:
		visual.position.y = lerpf(visual.position.y, 0.0, delta * 8.0)
		visual.rotation.x = lerpf(visual.rotation.x, -0.18, delta * 6.0)
		visual.rotation.z = sin(anim_t * 5.5) * 0.09
	elif gliding:
		visual.rotation.x = lerpf(visual.rotation.x, 0.55, delta * 6.0)
		visual.rotation.z = lerpf(visual.rotation.z, clamp(yaw_rate * 0.16, -0.55, 0.55), delta * 5.0)
		visual.position.y = lerpf(visual.position.y, sin(anim_t * 2.0) * 0.05, delta * 6.0)
	elif hspeed > 0.5 and player.is_on_floor():
		walk_phase += delta * hspeed * 1.55 / sqrt(_char_body(party_idx).y)  # Ver65: 小さい子は歩幅が短く足運びが速い
		visual.position.y = abs(sin(walk_phase)) * 0.13 * clamp(hspeed / 7.0, 0.4, 1.3) * _char_body(party_idx).y  # Ver65: 上下動も身長に比例
		visual.rotation.x = lerpf(visual.rotation.x, 0.16 if dash else 0.07, delta * 8.0)
		turn_lean = lerpf(turn_lean, clamp(yaw_rate * 0.10, -0.30, 0.30) * clamp(hspeed / 10.0, 0.0, 1.0), clamp(delta * 6.0, 0.0, 1.0))  # Ver54: 旋回で体が内側へ傾く
		visual.rotation.z = sin(walk_phase) * 0.045 + turn_lean
		hip_sway = lerpf(hip_sway, sin(walk_phase) * 0.055 * clamp(hspeed / 7.0, 0.4, 1.2), clamp(delta * 12.0, 0.0, 1.0))  # Ver55: 腰の横揺れ
		visual.position.x = hip_sway
		dust_t -= delta
		if dash and dust_t <= 0:
			dust_t = 0.09
			_burst(player.position + Vector3(0, 0.2, 0), Color(0.92, 0.9, 0.82), 3)
	# Ver41: ダッシュ・滑空の残像（星質色の半透明シルエットが遅れて消える）
	ghost_t -= delta
	if (dash or gliding) and ghost_t <= 0.0 and hspeed > 5.0:
		ghost_t = 0.07 if dash else 0.11
		var gcol: Color = ELEM_COLORS.get(party[party_idx]["element"], Color(1,1,1))
		var ghost := MeshInstance3D.new(); var ghm := CapsuleMesh.new()
		ghm.radius = 0.42; ghm.height = 1.5; ghost.mesh = ghm
		var ghmat := mat(Color(gcol.r, gcol.g, gcol.b, 0.34))
		ghmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ghmat.emission_enabled = true; ghmat.emission = gcol
		ghost.material_override = ghmat
		ghost.position = player.position + Vector3(0, 0.85 * _char_body(party_idx).y, 0)  # Ver65: 残像も身長に合わせる
		ghost.scale = _char_body(party_idx)
		ghost.rotation.y = player.rotation.y
		ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ghost)
		var ghtw := create_tween(); ghtw.set_parallel(true)
		ghtw.tween_property(ghmat, "albedo_color:a", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ghtw.tween_property(ghost, "scale", Vector3(0.72, 1.06, 0.72), 0.34)
		ghtw.chain().tween_callback(ghost.queue_free)
	else:
		# Ver63: 待機の重心移動（骨格の二次運動）。ゆっくり左右へ体重を移し、
		# 肩の傾きも僅かに連動する。止まっている時も棒立ちにならない
		var idle_shift := sin(anim_t * 0.9) * 0.045 if player.is_on_floor() else 0.0
		visual.position.y = lerpf(visual.position.y, abs(sin(anim_t * 0.9)) * -0.02 if player.is_on_floor() else 0.0, delta * 8.0)
		visual.rotation.x = lerpf(visual.rotation.x, 0.0, delta * 8.0)
		visual.rotation.z = lerpf(visual.rotation.z, idle_shift * 0.55, delta * 4.0)
		hip_sway = lerpf(hip_sway, idle_shift, clamp(delta * 4.0, 0.0, 1.0)); visual.position.x = hip_sway  # Ver55/63
	# Ver27: 手足の振り（歩行・滑空・泳ぎ・登攀・待機で姿勢が滑らかに変わる）
	var swing_amp: float = clamp(hspeed / 7.0, 0.0, 1.4) * 0.6 if player.is_on_floor() and hspeed > 0.5 else 0.0
	for lk in limb_parts:
		var lp: MeshInstance3D = limb_parts[lk]
		if not is_instance_valid(lp): continue
		var side := -1.0 if str(lk).contains("-1") else 1.0
		if lk.begins_with("arm"):
			var arm_target: float = sin(walk_phase) * swing_amp * side
			if swing_t > 0.0 and side > 0.0:  # Ver37: 攻撃中は右腕を大きく振り抜く（2段目は逆向き）
				var swp2: float = (0.28 - max(swing_t, 0.0)) / 0.28
				var sweep: float = sin(swp2 * PI) * (1.0 if swing_step != 1 else -0.7)
				arm_target = -0.4 - sweep * 1.9
			if gliding: arm_target = -0.9
			elif in_water: arm_target = sin(anim_t * 4.2) * 0.85 * side
			elif climbing: arm_target = -2.4 + sin(anim_t * 5.5) * 0.35 * side
			elif not player.is_on_floor(): arm_target = -0.55 + sin(anim_t * 3.0) * 0.12 * side
			elif hspeed <= 0.5 and swing_t <= 0.0: arm_target = sin(anim_t * 1.8 + side * 0.6) * 0.06  # Ver56: 待機の呼吸で腕が僅かに揺れる
			lp.rotation.x = lerpf(lp.rotation.x, arm_target, clamp(delta * 10.0, 0.0, 1.0))
			# Ver65: 呼吸で肩が僅かに上下する（骨格の二次運動。待機でも生きて見える）
			lp.position.y = float(lp.get_meta("base_y", lp.position.y)) + sin(anim_t * 2.2 + side * 0.15) * 0.018
			var arm_z: float = side * ((1.05 if gliding else 0.32) + land_squash * 0.55)  # Ver56: 着地の衝撃で腕が外へ広がる
			lp.rotation.z = lerpf(lp.rotation.z, arm_z, clamp(delta * 7.0, 0.0, 1.0))
		elif lk.begins_with("leg"):
			var leg_phase: float = walk_phase + (0.0 if side * (1.0 if str(lk).ends_with("1") and lk.contains("_") else -1.0) > 0.0 else PI)
			var leg_target: float = sin(leg_phase) * swing_amp * 0.9
			if gliding: leg_target = 0.35
			elif in_water: leg_target = sin(anim_t * 5.0) * 0.5 * side
			elif not player.is_on_floor(): leg_target = 0.28 * side
			lp.rotation.x = lerpf(lp.rotation.x, leg_target, clamp(delta * 10.0, 0.0, 1.0))
		elif lk.begins_with("elbow"):  # Ver50: 肘の曲がり（歩行で自然に、攻撃で伸び切る）
			var elbow_target: float = -0.35 - abs(sin(walk_phase - 0.35)) * swing_amp * 0.55 - land_squash * 0.6  # Ver58: 肘は腕の振りに遅れて曲がる／Ver59: 着地クッション分がコメントに食われていたのを修正
			if swing_t > 0.0 and side > 0.0: elbow_target = -0.08
			elif gliding: elbow_target = -0.15
			elif in_water: elbow_target = -0.7 + sin(anim_t * 4.2 + side) * 0.45
			elif climbing: elbow_target = -0.9 + sin(anim_t * 5.5) * 0.4 * side
			elif not player.is_on_floor(): elbow_target = -0.55
			lp.rotation.x = lerpf(lp.rotation.x, elbow_target, clamp(delta * 10.0, 0.0, 1.0))
		elif lk.begins_with("hand"):  # Ver60: 手首は肘の動きに少し遅れてしなる（骨格の二次運動）
			var hand_target: float = sin(walk_phase - 0.8) * swing_amp * 0.5 * side
			if swing_t > 0.0 and side > 0.0: hand_target = -0.5
			elif gliding: hand_target = 0.25
			elif in_water: hand_target = sin(anim_t * 4.2 - 0.6) * 0.4 * side
			elif not player.is_on_floor(): hand_target = -0.3
			lp.rotation.x = lerpf(lp.rotation.x, hand_target, clamp(delta * 8.0, 0.0, 1.0))
		elif lk.begins_with("knee"):  # Ver50: 膝の曲がり（脚が前に出る時に曲がる）
			var knee_target: float = max(0.0, -sin(walk_phase + (0.0 if side > 0.0 else PI))) * swing_amp * 0.85 + land_squash * 0.9  # Ver55: 着地で膝がクッションになる
			if gliding: knee_target = 0.18
			elif in_water: knee_target = 0.45 + sin(anim_t * 5.0) * 0.3 * side
			elif not player.is_on_floor(): knee_target = 0.4
			lp.rotation.x = lerpf(lp.rotation.x, knee_target, clamp(delta * 10.0, 0.0, 1.0))
		elif lk.begins_with("foot"):  # Ver59: 足首の蹴り出し（脚が後ろへ抜ける時に爪先が伸びる）
			var foot_phase: float = walk_phase + (0.0 if side > 0.0 else PI)
			var foot_target: float = clampf(sin(foot_phase - 0.7), 0.0, 1.0) * swing_amp * 0.75
			if gliding: foot_target = 0.55  # 滑空はつま先を伸ばす
			elif in_water: foot_target = 0.35 + sin(anim_t * 5.0 + side) * 0.3  # 泳ぎは足首で水を蹴る
			elif not player.is_on_floor(): foot_target = 0.3
			lp.rotation.x = lerpf(lp.rotation.x, foot_target, clamp(delta * 10.0, 0.0, 1.0))
		elif lk.begins_with("scarf"):
			lp.rotation.z = lerpf(lp.rotation.z, side * -0.38 + sin(anim_t * 3.4 + side) * 0.07 - clamp(hspeed, 0.0, 14.0) * 0.016 * side, clamp(delta * 6.0, 0.0, 1.0))
			lp.rotation.x = lerpf(lp.rotation.x, clamp(hspeed, 0.0, 14.0) * 0.03, clamp(delta * 5.0, 0.0, 1.0))
		elif lk.begins_with("ear"):  # Ver38: あきちゃんの耳が歩行・待機でぴこぴこ揺れる
			lp.rotation.z = lerpf(lp.rotation.z, sin(anim_t * (9.0 if hspeed > 0.5 else 3.0) + side) * (0.22 if hspeed > 0.5 else 0.08) * side, clamp(delta * 8.0, 0.0, 1.0))
		elif lk == "tail":
			lp.rotation.z = sin(anim_t * (7.0 if hspeed > 0.5 else 3.2)) * 0.45
		elif lk == "ur_orb":
			lp.position = Vector3(cos(anim_t * 2.4) * 0.85, 0.45 + sin(anim_t * 3.1) * 0.18, sin(anim_t * 2.4) * 0.85)
		elif lk == "elem_gem":  # Ver36: 星質ジェムの脈動
			var gem_s: float = 1.0 + sin(anim_t * 4.2) * 0.16
			lp.scale = Vector3(gem_s, gem_s, gem_s); lp.rotation.y += delta * 2.2
		elif lk.begins_with("lid"):  # Ver64: まばたき（骨格・表情の二次運動。約3.7秒周期で滑らかに閉じて開く）
			var bt: float = fmod(anim_t, 3.7)
			var blink: float = smoothstep(0.0, 0.07, bt) * (1.0 - smoothstep(0.10, 0.20, bt)) if bt < 0.20 else 0.0
			lp.scale.y = 1.0 + blink * 4.2
			lp.position.y = float(lp.get_meta("lid_y", lp.position.y)) - blink * 0.055
		elif lk == "face_eyes":  # Ver67: まばたきは目パッチを滑らかに縦圧縮（閉じ目化）＋視線の微移動
			var bt2: float = fmod(anim_t, 3.7)
			var blink2: float = smoothstep(0.0, 0.07, bt2) * (1.0 - smoothstep(0.10, 0.20, bt2)) if bt2 < 0.20 else 0.0
			lp.scale.y = 1.0 - blink2 * 0.76  # Ver70: 圧縮の下限を上げ、細い目（かげじい）がまばたきで消えないようにする
			lp.position.x = lerpf(lp.position.x, clampf(smooth_input.x * 0.018 - yaw_rate * 0.001, -0.025, 0.025), clamp(delta * 9.0, 0.0, 1.0))
		elif lk == "face_mouth":  # Ver67: 口パッチは呼吸・歩行に僅かに連動（表情の二次運動）
			lp.scale.y = 1.0 + sin(anim_t * 2.2) * 0.03 + clampf(hspeed, 0.0, 10.0) * 0.004
			lp.scale.x = 1.0 + sin(anim_t * 2.2 - 0.6) * 0.015  # Ver70: 口パッチの横の二次運動（呼吸で僅かに広がる）
		elif lk.begins_with("blush"):  # Ver68: 頬の赤みが呼吸・歩行に僅かに連動（表情の二次運動）
			var bs: Vector3 = lp.get_meta("base_scl", lp.scale)
			var bp: float = 1.0 + sin(anim_t * 2.2) * 0.05 + clampf(hspeed, 0.0, 10.0) * 0.006
			lp.scale = Vector3(bs.x * bp, bs.y * bp, bs.z)
		elif lk == "cel90_calf":  # Ver90: ふくらはぎの光帯が歩行に少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.18)) + sin(anim_t * 2.6 - 4.6) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel90_belly":  # Ver90: 腹部の光帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var bs90: Vector3 = lp.get_meta("base_scl", lp.scale)
			var bp90: float = 1.0 + sin(anim_t * 2.2 - 2.7) * 0.04 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(bs90.x * bp90, bs90.y, bs90.z)
		elif lk == "cel88_wrist":  # Ver88: 手首の光帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.35)) + sin(anim_t * 2.1 - 4.3) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel88_waist":  # Ver88: 腰の光帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var ws88: Vector3 = lp.get_meta("base_scl", lp.scale)
			var wp88: float = 1.0 + sin(anim_t * 2.2 - 2.4) * 0.04 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(ws88.x * wp88, ws88.y, ws88.z)
		elif lk == "cel87_elbow":  # Ver87: 肘の光帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.30)) + sin(anim_t * 2.1 - 4.0) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel87_back":  # Ver87: 背中の光帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var bs87: Vector3 = lp.get_meta("base_scl", lp.scale)
			var bp87: float = 1.0 + sin(anim_t * 2.2 - 2.1) * 0.04 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(bs87.x * bp87, bs87.y, bs87.z)
		elif lk == "cel86_shoulder":  # Ver86: 肩先の光帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.35)) + sin(anim_t * 2.1 - 3.7) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel86_chest":  # Ver86: 胸元の光帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var cs86: Vector3 = lp.get_meta("base_scl", lp.scale)
			var cp86: float = 1.0 + sin(anim_t * 2.2 - 1.8) * 0.04 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(cs86.x * cp86, cs86.y, cs86.z * cp86)
		elif lk == "cel85_backhair":  # Ver85: 後ろ髪の光帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", 0.10)) + sin(anim_t * 2.1 - 3.4) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel85_knee":  # Ver85: 膝の光帯は歩行・呼吸で僅かに伸縮する（二次運動）
			var ks85: Vector3 = lp.get_meta("base_scl", lp.scale)
			var kp85: float = 1.0 + sin(anim_t * 2.6 - 1.2) * 0.04 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(ks85.x * kp85, ks85.y, ks85.z)
		elif lk == "cel84_sidehair":  # Ver84: 横髪の光帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", 0.52)) + sin(anim_t * 2.1 - 3.1) * 0.035 + clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel84_hem":  # Ver84: 裾の光帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var hs84: Vector3 = lp.get_meta("base_scl", lp.scale)
			var hp84: float = 1.0 + sin(anim_t * 2.3 - 1.5) * 0.035 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(hs84.x * hp84, hs84.y, hs84.z * hp84)
		elif lk == "cel83_bang":  # Ver83: 前髪の光帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.14)) + sin(anim_t * 2.1 - 2.8) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel83_arm":  # Ver83: 腕の光帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var as83: Vector3 = lp.get_meta("base_scl", lp.scale)
			var ap83: float = 1.0 + sin(anim_t * 2.3 - 1.2) * 0.04 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(as83.x * ap83, as83.y, as83.z)
		elif lk == "cel82_shoe":  # Ver82: 靴の光帯は歩行・呼吸で僅かに伸縮する（二次運動）
			var sh82: Vector3 = lp.get_meta("base_scl", lp.scale)
			var shp82: float = 1.0 + sin(anim_t * 2.6 - 0.9) * 0.035 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(sh82.x * shp82, sh82.y, sh82.z * shp82)
		elif lk == "cel82_collar":  # Ver82: 首元の光帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", 0.0)) + sin(anim_t * 2.1 - 2.5) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel78_rim":  # Ver78: 反対側の髪リム帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.55)) + sin(anim_t * 2.1 - 2.2) * 0.04 + clampf(hspeed, 0.0, 14.0) * 0.010
		elif lk == "cel78_side":  # Ver78: 反対側の脇影は呼吸・歩行で僅かに伸縮する（二次運動）
			var ss78: Vector3 = lp.get_meta("base_scl", lp.scale)
			var sp78: float = 1.0 + sin(anim_t * 2.2 - 1.0) * 0.035 + clampf(hspeed, 0.0, 10.0) * 0.004
			lp.scale = Vector3(ss78.x * sp78, ss78.y, ss78.z)
		elif lk == "cel75_shoulder":  # Ver75: 反対側の肩影が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", 0.42)) + sin(anim_t * 2.1 - 1.9) * 0.03 + clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel75_belt":  # Ver75: 腰帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var bs75: Vector3 = lp.get_meta("base_scl", lp.scale)
			var bp75: float = 1.0 + sin(anim_t * 2.2 - 0.7) * 0.03 + clampf(hspeed, 0.0, 10.0) * 0.004
			lp.scale = Vector3(bs75.x * bp75, bs75.y, bs75.z * bp75)
		elif lk == "cel74_crown":  # Ver74: 頭頂の光面が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.18)) + sin(anim_t * 2.1 - 1.6) * 0.03 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel74_ankle":  # Ver74: 足首帯は歩行・呼吸で僅かに伸縮する（二次運動）
			var as74: Vector3 = lp.get_meta("base_scl", lp.scale)
			var ap74: float = 1.0 + sin(anim_t * 2.6 - 0.3) * 0.035 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(as74.x * ap74, as74.y, as74.z * ap74)
		elif lk == "cel73_shoulder":  # Ver73: 肩の影帯が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.42)) + sin(anim_t * 2.1 - 1.3) * 0.03 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel73_hairhem":  # Ver73: 髪裾の光帯は呼吸・歩行で僅かに伸縮する（二次運動）
			var hs73: Vector3 = lp.get_meta("base_scl", lp.scale)
			var hp73: float = 1.0 + sin(anim_t * 2.4 - 0.5) * 0.04 + clampf(hspeed, 0.0, 10.0) * 0.005
			lp.scale = Vector3(hs73.x * hp73, hs73.y, hs73.z)
		elif lk == "cel72_chest":  # Ver72: 胸の光面が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", 0.28)) + sin(anim_t * 2.1 - 0.8) * 0.03 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel72_waist":  # Ver72: 腰の影帯は呼吸で僅かに伸縮する（二次運動）
			var ws72: Vector3 = lp.get_meta("base_scl", lp.scale)
			var wp72: float = 1.0 + sin(anim_t * 2.2 - 0.2) * 0.035
			lp.scale = Vector3(ws72.x * wp72, ws72.y, ws72.z)
		elif lk == "cel71_fore":  # Ver71: 額影が体の動きに少し遅れてずれる（骨格の二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", -0.06)) + sin(anim_t * 2.1 - 1.1) * 0.03 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk == "cel71_neck":  # Ver71: 首影は呼吸で僅かに伸縮する（表情・骨格の二次運動）
			var ns71: Vector3 = lp.get_meta("base_scl", lp.scale)
			var np71: float = 1.0 + sin(anim_t * 2.2 - 0.4) * 0.04
			lp.scale = Vector3(ns71.x * np71, ns71.y, ns71.z)
		elif lk == "cel69_rim":  # Ver69: 髪の側面リム帯が体の動きに少し遅れてずれる（二次運動）
			lp.rotation.z = float(lp.get_meta("base_rz", 0.55)) + sin(anim_t * 2.1 - 0.9) * 0.04 - clampf(hspeed, 0.0, 14.0) * 0.010
		elif lk == "cel68_hair":  # Ver68: 髪の二段目の影が体の動きに少し遅れてずれる
			lp.rotation.z = -0.30 + sin(anim_t * 2.1 - 0.6) * 0.035 - clampf(hspeed, 0.0, 14.0) * 0.009
		elif lk == "hair_hl":  # Ver64: 髪の光の面が体の動きに少し遅れてずれる（二次運動）
			lp.rotation.z = 0.25 + sin(anim_t * 2.1) * 0.03 - clampf(hspeed, 0.0, 14.0) * 0.008
		elif lk.begins_with("strand"):  # Ver66: 毛束ラインが歩行・風に少し遅れてしなる（二次運動）
			var sidx: int = int(str(lk).substr(6))
			lp.rotation.z = float(lp.get_meta("base_rz", 0.0)) + sin(anim_t * 3.0 - float(sidx) * 0.7) * (0.03 + clampf(hspeed, 0.0, 10.0) * 0.008)
		elif lk.begins_with("pupil"):  # Ver66: 瞳が進む向きを少し先に見る（表情の二次運動）
			var look_x: float = clampf(smooth_input.x * 0.022 - yaw_rate * 0.0012, -0.03, 0.03)
			lp.position.x = lerpf(lp.position.x, float(lp.get_meta("base_x", lp.position.x)) + look_x, clamp(delta * 9.0, 0.0, 1.0))
		elif lk == "ur_aura":
			var aura_s: float = 1.0 + sin(anim_t * 3.6) * 0.09
			lp.scale = Vector3(aura_s, 1.0, aura_s); lp.rotation.y += delta * 1.8
	# Ver39: 横移動・旋回で体が僅かに傾く（補間済みでカクつかない）
	var lean_target: float = clamp(-input_dir.x * 0.1 - yaw_rate * 0.02, -0.16, 0.16) if hspeed > 0.5 else 0.0
	lean_s = lerpf(lean_s, lean_target, clamp(delta * 7.0, 0.0, 1.0))
	visual.rotation.z += lean_s
	# Ver57: 斜面では体の前後傾きを坂に合わせる（骨格・重心の二次運動。上りで前傾・下りで後傾）
	var slope_target := 0.0
	if player.is_on_floor() and not in_dungeon:
		var fwd2 := Vector3(sin(player.rotation.y), 0, cos(player.rotation.y))
		var dh_slope := _terrain_h(player.position.x + fwd2.x * 1.6, player.position.z + fwd2.z * 1.6) - _terrain_h(player.position.x - fwd2.x * 1.6, player.position.z - fwd2.z * 1.6)
		slope_target = clampf(atan(dh_slope / 3.2), -0.22, 0.22)
	slope_pitch_s = lerpf(slope_pitch_s, slope_target, clamp(delta * 6.0, 0.0, 1.0))
	visual.rotation.x += slope_pitch_s
	# Ver61: 速く走るほど重心が前へ倒れ、止まると滑らかに戻る（骨格・重心の二次運動）
	var dash_target: float = clampf((hspeed - 4.0) * 0.018, 0.0, 0.16) if player.is_on_floor() else 0.0
	dash_lean_s = lerpf(dash_lean_s, dash_target, clamp(delta * 5.0, 0.0, 1.0))
	visual.rotation.x += dash_lean_s
	land_squash = max(0.0, land_squash - delta * 3.2)
	switch_pop = max(0.0, switch_pop - delta * 3.4)  # Ver36: 交代ポップの減衰
	var pop_s: float = 1.0 + sin(switch_pop * PI) * 0.22
	# Ver39: 上昇で僅かに伸び、落下で僅かに縮む（ジャンプの勢いが見える）
	var air_stretch: float = clamp(player.velocity.y * 0.006, -0.05, 0.07) if not player.is_on_floor() and not gliding else 0.0
	var swing_squash: float = sin(clampf((0.28 - max(swing_t, 0.0)) / 0.28, 0.0, 1.0) * PI) * 0.09 if swing_t > 0.0 else 0.0  # Ver62: 振り抜きで腰を落とす潰れ（骨格の二次運動）
	visual.scale.y = (1.0 + sin(anim_t * 2.2) * 0.015) * (1.0 - land_squash * 0.28) * pop_s * (1.0 + air_stretch) * (1.0 - swing_squash)
	visual.scale.x = (1.0 + land_squash * 0.18) * pop_s; visual.scale.z = (1.0 + land_squash * 0.18) * pop_s
	if swing_t > 0:
		swing_t -= delta
		var swp: float = (0.28 - max(swing_t, 0.0)) / 0.28
		visual.rotation.y = sin(swp * swp * (3.0 - 2.0 * swp) * PI) * (-1.15 if swing_step != 1 else 1.15)  # Ver37: 2段目は逆回転で斬り返す
	else:
		# Ver55: 歩行時は肩が腰と逆向きに回る（骨格の二次運動）。攻撃中は上の回転が優先
		# Ver58: 旋回時は肩が先にねじれて向きを予告する（骨格・重心移動）
		var shoulder_target: float = (sin(walk_phase) * 0.07 + clampf(-yaw_rate * 0.05, -0.22, 0.22)) if player.is_on_floor() and hspeed > 0.5 else 0.0
		visual.rotation.y = lerpf(visual.rotation.y, shoulder_target, clamp(delta * 12.0, 0.0, 1.0))
	cam_yaw = lerp_angle(cam_yaw, yaw, clamp(delta * 14.0, 0.0, 1.0))  # Ver51: 低fpsでも行き過ぎない
	cam_pitch_s = lerpf(cam_pitch_s, pitch, clamp(delta * 14.0, 0.0, 1.0))
	# Ver37: 移動方向へ少し先読みして、進行方向の視界を広げる（補間済みなので酔わない範囲）
	var target := player.position + Vector3(player.velocity.x, 0, player.velocity.z) * 0.14 + Vector3(0, 2.2 * sqrt(_char_body(party_idx).y), 0)  # Ver65: カメラの狙いも身長に追随
	if not cam_target_init: cam_target_s = target; cam_target_init = true
	cam_target_s = cam_target_s.lerp(target, clamp(delta * 12.0, 0.0, 1.0))
	var dist_target := (11.0 if gliding else (10.4 if dash else 9.0)) + cam_zoom  # Ver43: ホイール距離
	cam_dist_s = lerpf(cam_dist_s, dist_target, clamp(delta * 3.5, 0.0, 1.0))
	var offset := Basis(Vector3.UP, cam_yaw) * Basis(Vector3.RIGHT, cam_pitch_s) * Vector3(0, 0, cam_dist_s)
	if not cam_init: cam_pos_s = cam_target_s + offset; cam_init = true
	cam_pos_s = cam_pos_s.lerp(cam_target_s + offset, clamp(delta * 10.0, 0.0, 1.0))
	cam_pos_s.y = max(cam_pos_s.y, (dungeon_origin.y + 0.7) if in_dungeon else _terrain_h(cam_pos_s.x, cam_pos_s.z) + 0.7)  # Ver41: カメラが地面に潜らない（Ver57: 起伏追随）
	cam_land_dip = lerpf(cam_land_dip, 0.0, clamp(delta * 7.0, 0.0, 1.0))  # Ver48: 着地ディップの復帰
	cam.position = cam_pos_s - Vector3(0, cam_land_dip, 0)
	if shake_t > 0:
		cam.position += Vector3(randf_range(-1,1), randf_range(-1,1), randf_range(-1,1)) * shake_t * shake_t * 0.5
	cam.look_at(cam_target_s - Vector3(0, cam_land_dip * 0.5, 0))
	cam_roll_s = lerpf(cam_roll_s, clamp(yaw_rate * -0.018, -0.045, 0.045) if dash else 0.0, clamp(delta * 4.0, 0.0, 1.0))  # Ver38: ダッシュ旋回で僅かに傾く
	if abs(cam_roll_s) > 0.0005: cam.rotate_object_local(Vector3.FORWARD, cam_roll_s)
