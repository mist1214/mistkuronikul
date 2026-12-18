extends Node3D

# Ver30: ガチャカットイン用イラスト風斜め枠（2D描画。外部画像・3Dモデル不使用）
class CutinStrip:
	extends Control
	var idx := 0
	var heat := 1
	var heat_col := Color(0.55, 0.8, 1.0)
	var accent := Color(0.35, 0.55, 1.0)
	func _poly(pts: Array, c: Color) -> void:
		var arr := PackedVector2Array()
		for q in pts: arr.append(q)
		draw_colored_polygon(arr, c)
	func _ellipse(cen: Vector2, rx: float, ry: float, c: Color) -> void:
		var arr := PackedVector2Array()
		for i in 28:
			var a := TAU * float(i) / 28.0
			arr.append(cen + Vector2(cos(a) * rx, sin(a) * ry))
		draw_colored_polygon(arr, c)
	func _seg(a: Vector2, b: Vector2, c: Color, wdt: float) -> void:
		draw_line(a, b, c, wdt, true)
		draw_circle(a, wdt * 0.5, c)
		draw_circle(b, wdt * 0.5, c)
	func _eye(cen: Vector2, rx: float, ry: float, iris: Color) -> void:
		_ellipse(cen, rx, ry, Color(1, 1, 1))
		_ellipse(cen, rx * 0.72, ry * 0.92, iris)
		_ellipse(cen + Vector2(0, ry * 0.12), rx * 0.34, ry * 0.48, Color(0.05, 0.06, 0.16))
		draw_circle(cen + Vector2(-rx * 0.28, -ry * 0.34), rx * 0.30, Color(1, 1, 1))
		draw_circle(cen + Vector2(rx * 0.30, ry * 0.38), rx * 0.16, Color(1, 1, 1, 0.9))
		draw_arc(cen, rx * 1.02, PI * 1.08, PI * 1.92, 18, Color(0.16, 0.12, 0.14), maxf(2.5, rx * 0.22), true)
	func _draw() -> void:
		var w := size.x
		var h := size.y
		var slant := minf(74.0, w * 0.30)
		var frame := [Vector2(slant, 0), Vector2(w, 0), Vector2(w - slant, h), Vector2(0, h)]
		var shadow: Array = []
		for q in frame: shadow.append(q + Vector2(12, 14))
		_poly(shadow, Color(0, 0, 0, 0.55))
		# 斜め枠内のグラデーション（帯を重ねて平行四辺形に収める）
		var top_c := Color(0.05, 0.07, 0.24)
		var bot_c := accent.darkened(0.45)
		for i in 64:
			var t0 := float(i) / 64.0
			var t1 := float(i + 1) / 64.0
			var y0 := h * t0
			var y1 := h * t1 + 1.0
			var lx0 := slant * (1.0 - t0)
			var lx1 := slant * (1.0 - t1)
			_poly([Vector2(lx0, y0), Vector2(w - slant * t0, y0), Vector2(w - slant * t1, y1), Vector2(lx1, y1)], top_c.lerp(bot_c, t0))
		# 集中線・星屑（熱さで増える。色は熱さ色でレアリティを漏らさない）
		var rng := RandomNumberGenerator.new()
		rng.seed = 1000 + idx * 37 + heat * 101
		for i in 10 + heat * 4:
			var yy := rng.randf_range(18.0, h - 90.0)
			var xx := rng.randf_range(slant * 0.4, maxf(slant, w - 130.0))
			var ln := rng.randf_range(46.0, 150.0)
			_seg(Vector2(xx, yy), Vector2(xx + ln, yy - ln * 0.34), Color(1, 1, 1, 0.16), 3.0)
		for i in 8 + heat * 5:
			var sp := Vector2(rng.randf_range(24.0, maxf(30.0, w - 24.0)), rng.randf_range(16.0, h - 110.0))
			var r := rng.randf_range(3.0, 8.0)
			_poly([sp + Vector2(0, -r * 1.8), sp + Vector2(r * 0.45, -r * 0.45), sp + Vector2(r * 1.8, 0), sp + Vector2(r * 0.45, r * 0.45), sp + Vector2(0, r * 1.8), sp + Vector2(-r * 0.45, r * 0.45), sp + Vector2(-r * 1.8, 0), sp + Vector2(-r * 0.45, -r * 0.45)], Color(heat_col.r, heat_col.g, heat_col.b, 0.75))
		_draw_char(w, h)
		# 下部の名前プレート（斜め帯）
		var py := h - 104.0
		var plx := slant * (104.0 / h)
		_poly([Vector2(plx, py), Vector2(w - slant * (py / h), py), Vector2(w - slant, h), Vector2(0, h)], Color(0.03, 0.04, 0.13, 0.88))
		_seg(Vector2(plx, py), Vector2(w - slant * (py / h), py), heat_col, 5.0)
		# 枠線
		var outline := PackedVector2Array()
		for q in frame: outline.append(q)
		outline.append(frame[0])
		draw_polyline(outline, Color(1, 1, 1, 0.95), 9.0, true)
		draw_polyline(outline, heat_col, 5.0, true)
	func _draw_char(w: float, h: float) -> void:
		var cx := w * 0.5
		var s := minf(w / 300.0, 1.02)
		if heat == 1: s = 1.18
		elif heat == 2: s = 1.02
		var skin := Color(1.0, 0.88, 0.76)
		var hair := Color(0.79, 0.75, 0.69)
		var iris := Color(0.14, 0.42, 0.96)
		var cloth := Color(0.98, 0.98, 0.99)
		match idx:
			2: hair = Color(0.62, 0.42, 0.36); cloth = Color(0.14, 0.20, 0.45)
			3: hair = Color(0.90, 0.91, 0.94); iris = Color(0.85, 0.12, 0.16); cloth = Color(0.96, 0.96, 0.97)
			4: hair = Color(0.88, 0.14, 0.12); cloth = Color(0.13, 0.12, 0.16)
			5: hair = Color(0.88, 0.93, 1.0); iris = Color(0.45, 0.70, 1.0); cloth = Color(0.75, 0.86, 0.98)
			6: hair = Color(0.98, 0.98, 0.99); iris = Color(0.20, 0.35, 0.80); cloth = Color(0.98, 0.98, 0.99)
		var fy := 150.0 * s + 26.0  # 顔中心
		var frx := (92.0 if idx == 0 else (88.0 if idx == 2 or idx == 6 else (64.0 if idx == 1 else 72.0))) * s  # Ver31: 青年は細長く、ちびは丸く
		var fry := (80.0 if idx == 0 else (82.0 if idx == 2 or idx == 6 else (96.0 if idx == 1 else 88.0))) * s
		if idx == 6:
			# きりか：白い小型犬
			for sx in [-1.0, 1.0]:
				_poly([Vector2(cx + sx * frx * 0.72, fy - fry * 0.62), Vector2(cx + sx * frx * 1.02, fy - fry * 1.55), Vector2(cx + sx * frx * 0.18, fy - fry * 0.92)], hair)
				_poly([Vector2(cx + sx * frx * 0.66, fy - fry * 0.78), Vector2(cx + sx * frx * 0.88, fy - fry * 1.30), Vector2(cx + sx * frx * 0.36, fy - fry * 0.92)], Color(1.0, 0.72, 0.78))
			_ellipse(Vector2(cx, fy + fry * 1.55), frx * 1.05, fry * 0.95, hair)
			_ellipse(Vector2(cx, fy), frx, fry, hair)
			_ellipse(Vector2(cx, fy + fry * 0.42), frx * 0.52, fry * 0.42, Color(0.99, 0.96, 0.93))
			_eye(Vector2(cx - frx * 0.42, fy - fry * 0.12), frx * 0.16, fry * 0.20, iris)
			_eye(Vector2(cx + frx * 0.42, fy - fry * 0.12), frx * 0.16, fry * 0.20, iris)
			_ellipse(Vector2(cx, fy + fry * 0.30), frx * 0.16, fry * 0.11, Color(0.15, 0.12, 0.14))
			draw_arc(Vector2(cx, fy + fry * 0.38), frx * 0.30, PI * 0.15, PI * 0.85, 20, Color(0.45, 0.28, 0.30), 4.0 * s, true)
			for sx in [-1.0, 1.0]:
				_ellipse(Vector2(cx + sx * frx * 0.72, fy + fry * 0.34), frx * 0.20, fry * 0.12, Color(1.0, 0.70, 0.68, 0.85))
				# ピンクのリボン
				_poly([Vector2(cx + sx * frx * 0.28, fy - fry * 1.02), Vector2(cx + sx * frx * 0.78, fy - fry * 1.28), Vector2(cx + sx * frx * 0.72, fy - fry * 0.72)], Color(0.95, 0.45, 0.60))
				_ellipse(Vector2(cx + sx * frx * 0.62, fy + fry * 2.18), frx * 0.30, fry * 0.20, hair)
				_ellipse(Vector2(cx + sx * frx * 0.62, fy + fry * 2.24), frx * 0.15, fry * 0.10, Color(1.0, 0.62, 0.68))
			draw_circle(Vector2(cx, fy - fry * 1.0), 10.0 * s, Color(0.95, 0.45, 0.60))
			_seg(Vector2(cx - frx * 0.62, fy + fry * 1.02), Vector2(cx + frx * 0.62, fy + fry * 1.02), Color(0.87, 0.15, 0.20), 16.0 * s)
			draw_circle(Vector2(cx, fy + fry * 1.24), 13.0 * s, Color(0.95, 0.80, 0.30))
			return
		# 後ろ髪（あきちゃんの波髪／エルルの長髪）
		if idx == 2 or idx == 5:
			for sx in [-1.0, 1.0]:
				_ellipse(Vector2(cx + sx * frx * 0.96, fy + fry * 0.55), frx * 0.42, fry * (1.45 if idx == 5 else 1.15), hair)
				_ellipse(Vector2(cx + sx * frx * 1.02, fy + fry * 1.55), frx * 0.36, fry * 0.62, hair)
		# 胴（上半身）
		var ty := fy + fry * 0.92
		_poly([Vector2(cx - frx * 1.28, h - 96.0), Vector2(cx - frx * 0.92, ty), Vector2(cx + frx * 0.92, ty), Vector2(cx + frx * 1.28, h - 96.0)], cloth)
		# 腕（ポーズ）
		var arm_c := cloth
		if idx == 4:
			_seg(Vector2(cx - frx * 0.95, ty + 18.0 * s), Vector2(cx - frx * 1.55, ty + 96.0 * s), arm_c, 30.0 * s)
			_seg(Vector2(cx + frx * 0.95, ty + 18.0 * s), Vector2(cx + frx * 1.55, ty + 96.0 * s), arm_c, 30.0 * s)
			for sx in [-1.0, 1.0]:
				# 双銃
				_poly([Vector2(cx + sx * frx * 1.42, ty + 82.0 * s), Vector2(cx + sx * frx * 1.86, ty + 66.0 * s), Vector2(cx + sx * frx * 1.90, ty + 92.0 * s), Vector2(cx + sx * frx * 1.48, ty + 112.0 * s)], Color(0.25, 0.25, 0.30))
				draw_circle(Vector2(cx + sx * frx * 1.50, ty + 100.0 * s), 13.0 * s, skin)
		elif idx == 2:
			_seg(Vector2(cx - frx * 0.95, ty + 16.0 * s), Vector2(cx - frx * 0.30, ty + 108.0 * s), Color(0.98, 0.98, 1.0), 28.0 * s)
			_seg(Vector2(cx + frx * 0.95, ty + 16.0 * s), Vector2(cx + frx * 0.30, ty + 108.0 * s), Color(0.98, 0.98, 1.0), 28.0 * s)
		else:
			_seg(Vector2(cx - frx * 0.95, ty + 16.0 * s), Vector2(cx - frx * 1.42, ty + 104.0 * s), arm_c, 30.0 * s)
			_seg(Vector2(cx + frx * 0.95, ty + 16.0 * s), Vector2(cx + frx * 1.42, ty + 104.0 * s), arm_c, 30.0 * s)
			draw_circle(Vector2(cx - frx * 1.45, ty + 110.0 * s), 14.0 * s, skin)
			draw_circle(Vector2(cx + frx * 1.45, ty + 110.0 * s), 14.0 * s, skin)
		# 衣装の前立て・特徴
		if idx == 2:
			_poly([Vector2(cx - frx * 0.62, ty + 8.0 * s), Vector2(cx + frx * 0.62, ty + 8.0 * s), Vector2(cx + frx * 0.86, h - 96.0), Vector2(cx - frx * 0.86, h - 96.0)], Color(0.98, 0.98, 1.0))
			for sx in [-1.0, 1.0]:
				_poly([Vector2(cx, ty + 34.0 * s), Vector2(cx + sx * frx * 0.52, ty + 12.0 * s), Vector2(cx + sx * frx * 0.50, ty + 62.0 * s)], Color(0.20, 0.45, 0.95))
			draw_circle(Vector2(cx, ty + 36.0 * s), 11.0 * s, Color(0.20, 0.45, 0.95))
			# 抱えたひまわりの種
			_ellipse(Vector2(cx, ty + 112.0 * s), 24.0 * s, 38.0 * s, Color(0.45, 0.30, 0.18))
			_ellipse(Vector2(cx, ty + 112.0 * s), 12.0 * s, 30.0 * s, Color(0.98, 0.92, 0.80))
		elif idx == 3:
			_poly([Vector2(cx - frx * 0.42, ty), Vector2(cx + frx * 0.42, ty), Vector2(cx + frx * 0.34, h - 96.0), Vector2(cx - frx * 0.34, h - 96.0)], Color(0.12, 0.12, 0.16))
			_seg(Vector2(cx - frx * 0.30, ty + 6.0 * s), Vector2(cx, ty + 58.0 * s), Color(0.95, 0.75, 0.20), 4.0 * s)
			_seg(Vector2(cx + frx * 0.30, ty + 6.0 * s), Vector2(cx, ty + 58.0 * s), Color(0.95, 0.75, 0.20), 4.0 * s)
			draw_circle(Vector2(cx, ty + 68.0 * s), 13.0 * s, Color(0.95, 0.75, 0.20))
			draw_circle(Vector2(cx, ty + 68.0 * s), 6.0 * s, Color(0.85, 0.15, 0.20))
		elif idx == 4:
			_poly([Vector2(cx - frx * 0.55, ty), Vector2(cx + frx * 0.55, ty), Vector2(cx + frx * 0.62, h - 96.0), Vector2(cx - frx * 0.62, h - 96.0)], Color(0.98, 0.98, 0.99))
			# 赤いZ
			var zy := ty + 34.0 * s
			_seg(Vector2(cx - 26.0 * s, zy), Vector2(cx + 26.0 * s, zy), Color(0.90, 0.15, 0.18), 10.0 * s)
			_seg(Vector2(cx + 24.0 * s, zy), Vector2(cx - 24.0 * s, zy + 52.0 * s), Color(0.90, 0.15, 0.18), 10.0 * s)
			_seg(Vector2(cx - 26.0 * s, zy + 54.0 * s), Vector2(cx + 26.0 * s, zy + 54.0 * s), Color(0.90, 0.15, 0.18), 10.0 * s)
			for sx in [-1.0, 1.0]:
				_seg(Vector2(cx + sx * frx * 0.62, ty + 4.0 * s), Vector2(cx + sx * frx * 0.78, h - 100.0), Color(0.85, 0.15, 0.18), 7.0 * s)
		elif idx == 5:
			_seg(Vector2(cx + frx * 1.30, ty - 70.0 * s), Vector2(cx + frx * 1.52, h - 96.0), Color(0.55, 0.42, 0.30), 9.0 * s)
			_poly([Vector2(cx + frx * 1.28, ty - 128.0 * s), Vector2(cx + frx * 1.52, ty - 82.0 * s), Vector2(cx + frx * 1.28, ty - 42.0 * s), Vector2(cx + frx * 1.04, ty - 82.0 * s)], Color(0.60, 0.90, 1.0))
		# 首・顔
		_poly([Vector2(cx - 18.0 * s, fy + fry * 0.72), Vector2(cx + 18.0 * s, fy + fry * 0.72), Vector2(cx + 20.0 * s, ty + 16.0 * s), Vector2(cx - 20.0 * s, ty + 16.0 * s)], skin.darkened(0.06))
		_ellipse(Vector2(cx, fy), frx, fry, skin)
		if idx == 2:
			for sx in [-1.0, 1.0]:
				_ellipse(Vector2(cx + sx * frx * 0.74, fy + fry * 0.38), frx * 0.30, fry * 0.24, Color(1.0, 0.90, 0.80))
		# 前髪（跳ね毛束のイラスト風シルエット：楕円＋三角の毛束）
		_ellipse(Vector2(cx, fy - fry * 0.62), frx * 1.06, fry * 0.72, hair)
		var spikes := [-0.92, -0.62, -0.32, -0.02, 0.28, 0.58, 0.88]
		for i in spikes.size():
			var fx: float = spikes[i]
			var tip_y := fy - fry * (0.34 + 0.16 * absf(sin(float(i) * 2.1 + float(idx))))
			if idx == 2: tip_y = fy - fry * 0.48
			_poly([Vector2(cx + (fx - 0.17) * frx, fy - fry * 0.78), Vector2(cx + (fx + 0.17) * frx, fy - fry * 0.78), Vector2(cx + fx * frx, tip_y)], hair)
		# Ver31: 猫耳に見える三角をやめ、上へ跳ねる毛束を複数立てる
		for tx in [-0.78, -0.45, -0.12, 0.22, 0.55, 0.85]:
			var th := 1.28 + 0.22 * absf(sin(tx * 4.7 + float(idx)))
			_poly([Vector2(cx + (tx - 0.16) * frx, fy - fry * 1.02), Vector2(cx + (tx + 0.16) * frx, fy - fry * 1.02), Vector2(cx + (tx + signf(tx) * 0.14) * frx, fy - fry * th)], hair)
		# サイドの毛束
		for sx in [-1.0, 1.0]:
			_poly([Vector2(cx + sx * frx * 0.88, fy - fry * 0.72), Vector2(cx + sx * frx * 1.16, fy + fry * 0.30), Vector2(cx + sx * frx * 0.78, fy + fry * 0.18)], hair)
		if idx == 2:
			for sx in [-1.0, 1.0]:
				draw_circle(Vector2(cx + sx * frx * 0.72, fy - fry * 1.02), frx * 0.32, Color(0.66, 0.46, 0.38))
				draw_circle(Vector2(cx + sx * frx * 0.72, fy - fry * 1.02), frx * 0.18, Color(1.0, 0.62, 0.72))
		if idx == 3:
			# 赤いインナー・前髪メッシュ
			_poly([Vector2(cx + frx * 0.10, fy - fry * 1.05), Vector2(cx + frx * 0.38, fy - fry * 0.98), Vector2(cx + frx * 0.24, fy - fry * 0.30)], Color(0.90, 0.15, 0.20))
			_poly([Vector2(cx - frx * 0.52, fy - fry * 0.96), Vector2(cx - frx * 0.30, fy - fry * 1.02), Vector2(cx - frx * 0.40, fy - fry * 0.42)], Color(0.90, 0.15, 0.20))
		if idx == 5:
			_poly([Vector2(cx + frx * 0.72, fy - fry * 1.28), Vector2(cx + frx * 0.94, fy - fry * 0.92), Vector2(cx + frx * 0.58, fy - fry * 0.86)], Color(0.55, 0.88, 1.0))
			_poly([Vector2(cx + frx * 0.94, fy - fry * 1.10), Vector2(cx + frx * 1.14, fy - fry * 0.82), Vector2(cx + frx * 0.82, fy - fry * 0.76)], Color(0.75, 0.94, 1.0))
		# 眉・目・頬・口（歯は区切り線なしの一枚の白）
		for sx in [-1.0, 1.0]:
			_seg(Vector2(cx + sx * frx * 0.24, fy - fry * 0.30), Vector2(cx + sx * frx * 0.60, fy - fry * (0.24 if idx == 3 else 0.36)), hair.darkened(0.35), 5.0 * s)
			_eye(Vector2(cx + sx * frx * 0.42, fy + fry * 0.02), frx * 0.17, fry * 0.24, iris)
			_ellipse(Vector2(cx + sx * frx * 0.70, fy + fry * 0.40), frx * 0.20, fry * 0.11, Color(1.0, 0.68, 0.62, 0.80))
		if idx == 3:
			# にやり口＋眼鏡
			draw_arc(Vector2(cx + frx * 0.08, fy + fry * 0.38), frx * 0.30, PI * 0.08, PI * 0.72, 20, Color(0.55, 0.22, 0.24), 5.0 * s, true)
			for sx in [-1.0, 1.0]:
				draw_arc(Vector2(cx + sx * frx * 0.42, fy + fry * 0.02), frx * 0.24, 0, TAU, 28, Color(0.20, 0.20, 0.26), 4.0 * s, true)
			_seg(Vector2(cx - frx * 0.15, fy), Vector2(cx + frx * 0.15, fy), Color(0.20, 0.20, 0.26), 4.0 * s)
		elif idx == 5:
			draw_arc(Vector2(cx, fy + fry * 0.40), frx * 0.20, PI * 0.18, PI * 0.82, 18, Color(0.62, 0.34, 0.36), 4.0 * s, true)
		else:
			_ellipse(Vector2(cx, fy + fry * 0.50), frx * 0.22, fry * 0.17, Color(0.72, 0.26, 0.30))
			_poly([Vector2(cx - frx * 0.20, fy + fry * 0.40), Vector2(cx + frx * 0.20, fy + fry * 0.40), Vector2(cx + frx * 0.16, fy + fry * 0.52), Vector2(cx - frx * 0.16, fy + fry * 0.52)], Color(1, 1, 1))
		# みすとの赤ヘッドホン＋H／赤マフラー、エルルの水色マフラー
		if idx == 0 or idx == 1:
			draw_arc(Vector2(cx, fy - fry * 0.18), frx * 1.10, PI * 1.02, PI * 1.98, 32, Color(0.16, 0.16, 0.20), 13.0 * s, true)
			for sx in [-1.0, 1.0]:
				_ellipse(Vector2(cx + sx * frx * 1.08, fy + fry * 0.02), frx * 0.30, fry * 0.42, Color(0.87, 0.10, 0.14))
				_ellipse(Vector2(cx + sx * frx * 1.08, fy + fry * 0.02), frx * 0.19, fry * 0.30, Color(0.12, 0.12, 0.16))
				var hx: float = cx + sx * frx * 1.08
				_seg(Vector2(hx - 7.0 * s, fy - fry * 0.16), Vector2(hx - 7.0 * s, fy + fry * 0.20), Color(1, 1, 1), 5.0 * s)
				_seg(Vector2(hx + 7.0 * s, fy - fry * 0.16), Vector2(hx + 7.0 * s, fy + fry * 0.20), Color(1, 1, 1), 5.0 * s)
				_seg(Vector2(hx - 7.0 * s, fy + fry * 0.02), Vector2(hx + 7.0 * s, fy + fry * 0.02), Color(1, 1, 1), 5.0 * s)
			_ellipse(Vector2(cx, ty + 8.0 * s), frx * 0.86, 30.0 * s, Color(0.87, 0.10, 0.14))
			_poly([Vector2(cx - frx * 0.42, ty + 18.0 * s), Vector2(cx + frx * 0.42, ty + 18.0 * s), Vector2(cx, ty + 92.0 * s)], Color(0.80, 0.08, 0.12))
			for sx in [-1.0, 1.0]:
				_poly([Vector2(cx + sx * frx * 0.72, ty + 24.0 * s), Vector2(cx + sx * frx * 1.42, ty + 62.0 * s), Vector2(cx + sx * frx * 1.30, ty + 92.0 * s), Vector2(cx + sx * frx * 0.62, ty + 54.0 * s)], Color(0.87, 0.10, 0.14))
		elif idx == 5:
			_ellipse(Vector2(cx, ty + 8.0 * s), frx * 0.80, 27.0 * s, Color(0.55, 0.82, 1.0))
			_poly([Vector2(cx - frx * 0.36, ty + 16.0 * s), Vector2(cx + frx * 0.36, ty + 16.0 * s), Vector2(cx + frx * 0.10, ty + 84.0 * s)], Color(0.45, 0.74, 0.98))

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
var menu_panel: Panel
var touch_buttons := {}
var touch_defaults := {}
var drag_mode := false
var drag_banner: Panel
var menu_open := false
var selected_slot := 0
# 育成：キャラLv/武器Lvは20おき上限＋覚醒素材、星骸遺物5部位（核/環/塵/渦/コロナ）、星脈3種
var CAPS := [20, 40, 60, 80, 100]
var growth: Array = []
var mats := {"book": 10, "ore": 10, "shard": 3, "talent": 5}
var menu_tab := 0
var growth_sel := 0
# ガチャ：武器ガチャ／衣装ガチャ（キャラは全員使用可、衣装で性能変化）
var WEAPONS := [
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
var owned_weapons := {}
var owned_costumes := {}
var equip_weapon := ["","","","","","",""]
var equip_costume := ["","","","","","",""]
var gacha_result := "まだ引いていない"
var gacha_kind := 0  # 0:武器 1:衣装
var gacha_anim_layer: CanvasLayer
var gacha_anim_tween: Tween
# Ver26: キャラカットイン（人数で熱さ変化）／演出SE（生成音）
var se_cache := {}
var CUTIN_LINES := ["星の門は、開いた！", "霧の向こうへ、一緒に行こう", "わたしの星が、きらめくよ！", "観測完了。面白くなってきた", "双銃の出番だ、任せな！", "氷の星屑が、舞い降りる", "わん！　星の匂いがする！"]
var WEAPON_CHAR := {"w_ur1": 0, "w_ur2": 4, "w_ssr1": 5, "w_ssr2": 1, "w_ssr3": 2, "w_ur3": 1, "w_ssr4": 3, "w_ur4": 5}
# Ver18: メインストーリー第1章／サブクエスト（無限生成）／スキル
var story_state := 0  # 0-4:v1.0 5:クリア 6-9:v1.1 10:クリア 11-13:v1.2進行 14:v1.2クリア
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

func mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; return m

func box(parent: Node, pos: Vector3, size: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = size
	mi.mesh = b; mi.material_override = mat(c); mi.position = pos; parent.add_child(mi); return mi

func _ready() -> void:
	ThemeDB.fallback_font = load("res://font_jp.ttf")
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
	psm.sky_top_color = Color(0.25,0.55,0.95); psm.sky_horizon_color = Color(0.75,0.88,1.0)
	psm.ground_bottom_color = Color(0.2,0.35,0.2); psm.ground_horizon_color = Color(0.75,0.88,1.0)
	sky.sky_material = psm; env.sky = sky; env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.fog_enabled = true; env.fog_light_color = Color(0.75,0.85,0.95)
	env.fog_density = 0.0012
	we.environment = env; add_child(we)
	sun = DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50,-30,0)
	sun.shadow_enabled = true; add_child(sun)
	# 地面（草原）
	var ground := StaticBody3D.new(); add_child(ground)
	var gmesh := box(ground, Vector3(0,-0.5,0), Vector3(400,1,400), Color(0.35,0.65,0.3))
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
	for i in 130:
		var p := Vector3(rng.randf_range(-190,190), 0, rng.randf_range(-190,190))
		if p.length() < 8: continue
		var tree := Node3D.new(); tree.position = p; add_child(tree)
		var trunk := MeshInstance3D.new(); var cm := CylinderMesh.new()
		cm.top_radius = 0.25; cm.bottom_radius = 0.4; cm.height = 2.2
		trunk.mesh = cm; trunk.material_override = mat(Color(0.45,0.3,0.18)); trunk.position.y = 1.1; tree.add_child(trunk)
		var greens := [Color(0.13,0.48,0.20), Color(0.20,0.58,0.24), Color(0.10,0.42,0.26)]
		for k in 3:
			var leaf := MeshInstance3D.new(); var lm := SphereMesh.new()
			lm.radius = rng.randf_range(1.1,1.9); lm.height = lm.radius * 1.7
			lm.radial_segments = 10; lm.rings = 6
			leaf.mesh = lm; leaf.material_override = mat(greens[k % 3])
			leaf.position = Vector3(rng.randf_range(-0.8,0.8), 3.1 + k*0.75, rng.randf_range(-0.8,0.8))
			tree.add_child(leaf)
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
		box(house, Vector3(0,1.5,0), Vector3(5,3,4), Color(0.95,0.9,0.8))
		var roof := MeshInstance3D.new(); var pm := PrismMesh.new()
		pm.size = Vector3(5.8,1.8,4.8); roof.mesh = pm
		roof.material_override = mat(Color(0.72,0.26,0.20)); roof.position.y = 3.9; house.add_child(roof)
		box(house, Vector3(0,1.0,2.05), Vector3(1.1,2.0,0.1), Color(0.4,0.25,0.15))
		for wx in [-1.6, 1.6]:
			var win := box(house, Vector3(wx,1.7,2.05), Vector3(0.8,0.8,0.1), Color(1.0,0.85,0.45))
			win.material_override.emission_enabled = true; win.material_override.emission = Color(1.0,0.8,0.4)
		box(house, Vector3(1.8,4.6,0), Vector3(0.6,1.4,0.6), Color(0.55,0.5,0.48))
		box(house, Vector3(0,0.18,0), Vector3(5.4,0.36,4.4), Color(0.62,0.58,0.54))
		box(house, Vector3(0,4.82,0), Vector3(5.9,0.22,0.5), Color(0.55,0.18,0.14))
		var knob := MeshInstance3D.new(); var ksm := SphereMesh.new(); ksm.radius = 0.09; ksm.height = 0.18
		knob.mesh = ksm; knob.material_override = mat(Color(0.95,0.8,0.3)); knob.position = Vector3(0.38,1.0,2.16); house.add_child(knob)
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
	plaza.mesh = plm; plaza.material_override = mat(Color(0.7,0.64,0.54)); plaza.position.y = 0.06; add_child(plaza)
	var plaza_ring := MeshInstance3D.new(); var prm := TorusMesh.new()
	prm.inner_radius = 8.6; prm.outer_radius = 9.3; plaza_ring.mesh = prm
	plaza_ring.material_override = mat(Color(0.65,0.45,0.3)); plaza_ring.position.y = 0.14; add_child(plaza_ring)
	var basin := MeshInstance3D.new(); var bam := CylinderMesh.new()
	bam.top_radius = 2.0; bam.bottom_radius = 2.3; bam.height = 0.9
	basin.mesh = bam; basin.material_override = mat(Color(0.72,0.74,0.8)); basin.position.y = 0.45; add_child(basin)
	var fwater := MeshInstance3D.new(); var fwm := CylinderMesh.new()
	fwm.top_radius = 1.75; fwm.bottom_radius = 1.75; fwm.height = 0.18
	fwater.mesh = fwm; fwater.material_override = mat(Color(0.35,0.75,1.0,0.85))
	fwater.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fwater.position.y = 0.92; add_child(fwater)
	box(self, Vector3(0,1.5,0), Vector3(0.55,1.4,0.55), Color(0.72,0.74,0.8))
	var ftop := MeshInstance3D.new(); var ftm := SphereMesh.new(); ftm.radius = 0.55; ftm.height = 1.1
	ftop.mesh = ftm; ftop.material_override = mat(Color(0.5,0.85,1.0,0.9))
	ftop.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ftop.position.y = 2.45; add_child(ftop)
	# 街灯（広場4基に光源、道沿いは発光のみで軽量に）
	for i in 12:
		var la := TAU * i / 12.0
		var lp := Vector3(cos(la), 0, sin(la)) * (10.2 if i % 3 == 0 else 26.0)
		var lamp := Node3D.new(); lamp.position = lp; add_child(lamp)
		var pole := MeshInstance3D.new(); var pom := CylinderMesh.new()
		pom.top_radius = 0.09; pom.bottom_radius = 0.13; pom.height = 3.4
		pole.mesh = pom; pole.material_override = mat(Color(0.25,0.22,0.28)); pole.position.y = 1.7; lamp.add_child(pole)
		var bulb := MeshInstance3D.new(); var bum := SphereMesh.new(); bum.radius = 0.34; bum.height = 0.68
		bulb.mesh = bum
		var bmat := mat(Color(1.0,0.85,0.5)); bmat.emission_enabled = true
		bmat.emission = Color(1.0,0.8,0.45); bmat.emission_energy_multiplier = 1.6
		bulb.material_override = bmat; bulb.position.y = 3.6; lamp.add_child(bulb)
		box(lamp, Vector3(0,4.05,0), Vector3(0.85,0.14,0.85), Color(0.3,0.25,0.35))
		if i % 3 == 0:
			var ll := OmniLight3D.new(); ll.light_color = Color(1,0.82,0.55)
			ll.omni_range = 15; ll.light_energy = 0.0; ll.position.y = 3.6; lamp.add_child(ll)
			lamp_lights.append(ll)
	# 道沿いの柵
	for dir in [Vector3(1,0,0), Vector3(-1,0,0), Vector3(0,0,1), Vector3(0,0,-1)]:
		var side := Vector3(dir.z, 0, dir.x)
		for sgn in [-1, 1]:
			var rail_c: Vector3 = dir * 32.0 + side * sgn * 2.6
			box(self, rail_c + Vector3(0,0.85,0), Vector3(36,0.14,0.14) if dir.x != 0 else Vector3(0.14,0.14,36), Color(0.55,0.4,0.25))
			for k in 9:
				box(self, dir * (15.0 + k * 4.25) + side * sgn * 2.6 + Vector3(0,0.5,0), Vector3(0.22,1.0,0.22), Color(0.48,0.34,0.2))
	# 行き先看板
	var sign_data := [[Vector3(12.5,0,-3), "崖・週討伐 →"], [Vector3(-12.5,0,3), "← 池・観測遺跡"], [Vector3(-3,0,-12.5), "星骸洞 ↑"], [Vector3(5.5,0,12.5), "焚き火 ↓"]]
	for sd in sign_data:
		var sign := Node3D.new(); sign.position = sd[0]; add_child(sign)
		box(sign, Vector3(0,1.0,0), Vector3(0.24,2.0,0.24), Color(0.45,0.32,0.18))
		box(sign, Vector3(0,1.9,0), Vector3(2.6,0.8,0.14), Color(0.72,0.55,0.34))
		var stl := Label3D.new(); stl.text = sd[1]; stl.font_size = 72; stl.pixel_size = 0.0045
		stl.modulate = Color(0.25,0.16,0.08); stl.position = Vector3(0,1.9,0.12); sign.add_child(stl)
	# 桜の木（村の周り）
	for i in 8:
		var sa := TAU * i / 8.0 + 0.39
		var sakura := Node3D.new(); sakura.position = Vector3(cos(sa), 0, sin(sa)) * 24.0; add_child(sakura)
		var strunk := MeshInstance3D.new(); var stm2 := CylinderMesh.new()
		stm2.top_radius = 0.22; stm2.bottom_radius = 0.42; stm2.height = 2.8
		strunk.mesh = stm2; strunk.material_override = mat(Color(0.4,0.28,0.2)); strunk.position.y = 1.4; sakura.add_child(strunk)
		for k in 4:
			var bl := MeshInstance3D.new(); var blm := SphereMesh.new()
			blm.radius = rng.randf_range(1.3,1.9); blm.height = blm.radius * 1.5
			blm.radial_segments = 10; blm.rings = 6
			bl.mesh = blm; bl.material_override = mat(Color(1.0,0.72,0.82) if k % 2 == 0 else Color(1.0,0.82,0.88))
			bl.position = Vector3(rng.randf_range(-1.0,1.0), 3.6 + k*0.6, rng.randf_range(-1.0,1.0)); sakura.add_child(bl)
	# 草むら（MultiMesh）
	var gmm := MultiMesh.new(); gmm.transform_format = MultiMesh.TRANSFORM_3D; gmm.use_colors = true
	var gmesh2 := CylinderMesh.new(); gmesh2.top_radius = 0.02; gmesh2.bottom_radius = 0.2; gmesh2.height = 0.75
	gmesh2.radial_segments = 5; gmm.mesh = gmesh2; gmm.instance_count = 900
	var gcols := [Color(0.18,0.52,0.2), Color(0.26,0.62,0.24), Color(0.14,0.45,0.28)]
	for i in 900:
		var gp := Vector3(rng.randf_range(-185,185), 0.36, rng.randf_range(-185,185))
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
		rock.position = Vector3(rp.x, rm.height*0.25, rp.z); rock.rotation.y = rng.randf()*TAU; add_child(rock)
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
	pond.position = Vector3(pond_pos.x, 0.25, pond_pos.z); add_child(pond)
	var sand := MeshInstance3D.new(); var sam := CylinderMesh.new()
	sam.top_radius = 20.5; sam.bottom_radius = 20.5; sam.height = 0.22
	sand.mesh = sam; sand.material_override = mat(Color(0.85,0.76,0.55))
	sand.position = Vector3(pond_pos.x, 0.1, pond_pos.z); add_child(sand)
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
		var chest := Node3D.new(); chest.position = cp; add_child(chest)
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
	# 星骸洞ポータル
	var portal := MeshInstance3D.new(); var pm2 := TorusMesh.new()
	pm2.inner_radius = 1.6; pm2.outer_radius = 2.2; portal.mesh = pm2
	portal.material_override = mat(Color(0.65,0.3,1.0)); portal.position = portal_pos + Vector3(0,2.4,0); portal_node = portal
	add_child(portal)
	var pol := Label3D.new(); pol.text = "星骸洞（調べるで入る）"; pol.font_size = 80
	pol.position = portal_pos + Vector3(0,5.4,0); pol.billboard = BaseMaterial3D.BILLBOARD_ENABLED; add_child(pol)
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
		st.set_meta("cid", i); add_child(st); stars.append(st)
	# 観測遺跡（v1.1）：石柱サークル＋浮遊結晶＋回転リング＋光柱
	var ruins := Node3D.new(); ruins.position = ruins_pos; add_child(ruins)
	var rbase := MeshInstance3D.new(); var rbm := CylinderMesh.new()
	rbm.top_radius = 13; rbm.bottom_radius = 14; rbm.height = 0.5
	rbase.mesh = rbm; rbase.material_override = mat(Color(0.55,0.56,0.62)); rbase.position.y = 0.25; ruins.add_child(rbase)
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
	# 花畑（MultiMesh・村の南西〜池方面に色とりどり）
	var flmm := MultiMesh.new(); flmm.transform_format = MultiMesh.TRANSFORM_3D; flmm.use_colors = true
	var flmesh := SphereMesh.new(); flmesh.radius = 0.16; flmesh.height = 0.3
	flmesh.radial_segments = 8; flmesh.rings = 5; flmm.mesh = flmesh; flmm.instance_count = 420
	var flcols := [Color(1, 0.45, 0.6), Color(1, 0.85, 0.3), Color(0.75, 0.55, 1), Color(1, 1, 1), Color(1, 0.55, 0.3)]
	for i in 420:
		var fa2 := rng.randf() * TAU; var fd := rng.randf_range(2, 26)
		var fp := Vector3(-38 + cos(fa2) * fd, 0.42, 34 + sin(fa2) * fd * 0.8)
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
	# プレイヤー（ちびみすと仮モデル：赤マフラー付きカプセル）
	player = CharacterBody3D.new(); player.position = Vector3(0,1.2,10); add_child(player)
	visual = Node3D.new(); player.add_child(visual)
	_build_visual(0); _add_weapon_visual(0)
	var pcol := CollisionShape3D.new(); var pcs := CapsuleShape3D.new(); pcs.radius = 0.45; pcs.height = 1.5
	pcol.shape = pcs; player.add_child(pcol)
	cam = Camera3D.new(); add_child(cam)
	# Ver29: 最寄りの敵を示す金色マーカー（攻撃の狙いが分かる）
	target_marker = MeshInstance3D.new(); var tmm := TorusMesh.new()
	tmm.inner_radius = 0.92; tmm.outer_radius = 1.05; target_marker.mesh = tmm
	var tmmat := mat(Color(1.0, 0.82, 0.3, 0.9)); tmmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tmmat.emission_enabled = true; tmmat.emission = Color(1.0, 0.75, 0.25)
	target_marker.material_override = tmmat; target_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	target_marker.visible = false; add_child(target_marker)
	var ui := CanvasLayer.new(); add_child(ui)
	# Ver29: 左上HUDの半透明下地（明るい空・草でも文字が読める）
	var hud_bg := Panel.new(); hud_bg.position = Vector2(8, 8); hud_bg.size = Vector2(672, 276)
	hud_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hsb := StyleBoxFlat.new(); hsb.bg_color = Color(0.04, 0.08, 0.14, 0.42)
	hsb.corner_radius_top_left = 14; hsb.corner_radius_top_right = 14
	hsb.corner_radius_bottom_left = 14; hsb.corner_radius_bottom_right = 14
	hud_bg.add_theme_stylebox_override("panel", hsb); ui.add_child(hud_bg)
	var label := Label.new(); label.text = "ミストクロニクル オープンワールド試作\nWASD:移動 Shift:ダッシュ Space:ジャンプ マウス:カメラ（クリックで捕捉、Escで解除）"
	label.add_theme_font_size_override("font_size", 20); label.position = Vector2(16,12); ui.add_child(label)
	label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	label.add_theme_constant_override("shadow_offset_x", 2); label.add_theme_constant_override("shadow_offset_y", 2)
	label.text = "ミストクロニクル ～霧晴れの大地～\nWASD:移動 Shift:ダッシュ Space:ジャンプ F:スキル E:調べる Q:交代 M:メニュー"
	# スマホ用仮想スティック（左下）とボタン（右下）
	joy_base = _touch_circle(ui, Vector2(70, 470), 180, Color(1,1,1,0.18))
	joy_knob = _touch_circle(ui, Vector2(125, 525), 70, Color(1,1,1,0.45))
	# 右側にコントローラー風の十字配置（下端バーと被らない高さ）
	_touch_button(ui, "調べる", Vector2(1068, 300), func(down): if down: interact())
	_touch_button(ui, "スキル", Vector2(1172, 300), func(down): if down: skill())
	_touch_button(ui, "交代", Vector2(964, 380), func(down): if down: switch_slot(1))
	_touch_button(ui, "攻撃", Vector2(1172, 380), func(down): if down: attack())
	_touch_button(ui, "ジャンプ", Vector2(1068, 460), func(down): touch_jump = down)
	_touch_button(ui, "ダッシュ", Vector2(964, 545), func(down): touch_dash = down)
	_touch_button(ui, "回復", Vector2(1172, 545), func(down): if down: use_meal())
	_touch_button(ui, "メニュー", Vector2(16, 545), func(down): if down: toggle_menu())
	drag_banner = Panel.new(); drag_banner.position = Vector2(340, 16); drag_banner.size = Vector2(600, 64)
	drag_banner.visible = false; ui.add_child(drag_banner)
	var db_label := Label.new(); db_label.text = "配置モード：ボタンをドラッグで移動"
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
		_save_touch_layout())
	drag_banner.add_child(db_reset)
	_load_touch_layout()
	# Ver29: タッチUIはタッチ端末（または最初のタッチ）でのみ表示し、PC画面をすっきりさせる
	touch_ui_shown = DisplayServer.is_touchscreen_available()
	joy_base.visible = touch_ui_shown; joy_knob.visible = touch_ui_shown
	for tk in touch_buttons: touch_buttons[tk].visible = touch_ui_shown
	menu_panel = Panel.new(); menu_panel.position = Vector2(240, 60); menu_panel.size = Vector2(800, 600)
	menu_panel.visible = false; ui.add_child(menu_panel)
	var msb := StyleBoxFlat.new(); msb.bg_color = Color(0.08,0.1,0.22,0.97)
	msb.corner_radius_top_left = 16; msb.corner_radius_top_right = 16
	msb.corner_radius_bottom_left = 16; msb.corner_radius_bottom_right = 16
	menu_panel.add_theme_stylebox_override("panel", msb)
	quest_label = Label.new(); quest_label.position = Vector2(16, 152)
	quest_label.add_theme_font_size_override("font_size", 24); ui.add_child(quest_label)
	quest_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	quest_label.add_theme_constant_override("shadow_offset_x", 2); quest_label.add_theme_constant_override("shadow_offset_y", 2)
	boss_label = Label.new(); boss_label.position = Vector2(340, 16)
	boss_label.add_theme_font_size_override("font_size", 30); ui.add_child(boss_label)
	msg_label = Label.new(); msg_label.position = Vector2(190, 600); msg_label.size = Vector2(900, 40)
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	msg_label.add_theme_constant_override("shadow_offset_x", 2); msg_label.add_theme_constant_override("shadow_offset_y", 2)
	msg_label.add_theme_font_size_override("font_size", 28); ui.add_child(msg_label)
	minimap = _touch_circle(ui, Vector2(1060, 16), 200, Color(0.05,0.1,0.15,0.65))
	var north_lab := Label.new(); north_lab.text = "北"; north_lab.position = Vector2(1148, 18)
	north_lab.add_theme_font_size_override("font_size", 20)
	north_lab.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	north_lab.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(north_lab)
	hud = Label.new(); hud.position = Vector2(16, 70)
	hud.add_theme_font_size_override("font_size", 21); ui.add_child(hud)
	hud.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	hud.add_theme_constant_override("shadow_offset_x", 2); hud.add_theme_constant_override("shadow_offset_y", 2)
	story_label = Label.new(); story_label.position = Vector2(16, 186)
	story_label.add_theme_font_size_override("font_size", 23)
	story_label.add_theme_color_override("font_color", Color(1.0,0.88,0.45))
	story_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	story_label.add_theme_constant_override("shadow_offset_x", 2); story_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(story_label)
	sub_label = Label.new(); sub_label.position = Vector2(16, 220)
	sub_label.add_theme_font_size_override("font_size", 21)
	sub_label.add_theme_color_override("font_color", Color(0.75,0.95,1.0))
	sub_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	sub_label.add_theme_constant_override("shadow_offset_x", 2); sub_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(sub_label)
	event_label = Label.new(); event_label.position = Vector2(16, 254)
	event_label.add_theme_font_size_override("font_size", 20)
	event_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.95))
	event_label.add_theme_color_override("font_shadow_color", Color(0,0,0,0.85))
	event_label.add_theme_constant_override("shadow_offset_x", 2); event_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(event_label)
	# HP／スタミナ／スキルバー（数値の補助・一目で分かる）
	var bar_defs := [[100, Color(0.25, 0.85, 0.4)], [118, Color(0.35, 0.75, 1.0)], [132, Color(1.0, 0.8, 0.3)]]
	var made_bars: Array = []
	for bd in bar_defs:
		var bg := ColorRect.new(); bg.position = Vector2(16, bd[0]); bg.size = Vector2(264, 12)
		bg.color = Color(0, 0, 0, 0.55); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; ui.add_child(bg)
		var fg := ColorRect.new(); fg.position = Vector2(18, bd[0] + 2); fg.size = Vector2(260, 8)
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
	_spawn_enemies(12)
	_update_hud()
	_update_quest()
	load_game()
	_ensure_star_potion_grant()
	if subquest.is_empty() or not _subquest_feasible(): _new_subquest()
	_check_story()
	_update_story_label()
	_update_sub_label()
	_update_event_label()

func _spawn_enemies(n: int) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = int(Time.get_ticks_msec() % 100000)
	for i in n:
		var e := CharacterBody3D.new()
		var a := rng.randf() * TAU; var d := rng.randf_range(25, 90)
		e.position = player.position + Vector3(cos(a)*d, 1.0, sin(a)*d)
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
		for sx in [-0.3, 0.3]:
			var eye := MeshInstance3D.new(); var em := SphereMesh.new()
			em.radius = 0.11; em.height = 0.22; eye.mesh = em
			eye.material_override = mat(Color(0.05,0.05,0.1))
			eye.position = Vector3(sx, 0.15, 0.72); e.add_child(eye)
		var hl := MeshInstance3D.new(); var hm := SphereMesh.new()
		hm.radius = 0.22; hm.height = 0.44; hl.mesh = hm
		hl.material_override = mat(Color(1,1,1,0.75)); hl.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		hl.position = Vector3(-0.3, 0.42, 0.55); e.add_child(hl)
		var mouth := MeshInstance3D.new(); var mm2 := SphereMesh.new()
		mm2.radius = 0.13; mm2.height = 0.16; mouth.mesh = mm2
		mouth.material_override = mat(Color(0.1,0.35,0.18)); mouth.position = Vector3(0,-0.18,0.74); e.add_child(mouth)
		var col := CollisionShape3D.new(); var cs := SphereShape3D.new(); cs.radius = 0.8
		col.shape = cs; e.add_child(col)
		enemies.append({"node": e, "hp": 90.0 if golden else kind_hp, "home": e.position, "t": rng.randf()*10.0, "status": "",
			"label": hp_lab, "dungeon": false, "base_y": 0.75, "golden": golden, "kind": kind})

func attack() -> void:
	if attack_cd > 0: return
	attack_cd = 0.45
	swing_t = 0.28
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
	_play_se(520.0, 0.14, 0.10)
	# 斬撃エフェクト（星質色の弧・二段重ねで軌跡らしく）
	var ecol2: Color = ELEM_COLORS.get(party[party_idx]["element"], Color(1,1,1))
	for fi in 2:
		var fx := box(self, player.position + Vector3(sin(player.rotation.y),0.8,cos(player.rotation.y))*(1.6 - fi*0.45),
			Vector3(2.6 - fi*0.5,0.12,1.2), Color(ecol2.r, ecol2.g, ecol2.b, 0.85 - fi*0.35))
		fx.rotation.y = player.rotation.y + (0.5 - fi*0.45)
		fx.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fx.material_override.emission_enabled = true; fx.material_override.emission = ecol2
		var ftw := create_tween(); ftw.set_parallel(true)
		ftw.tween_property(fx.material_override, "albedo_color:a", 0.0, 0.2 + fi * 0.06).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ftw.tween_property(fx, "scale", Vector3(1.25, 0.6, 1.1), 0.2 + fi * 0.06)
		ftw.chain().tween_callback(fx.queue_free)
	for e in enemies.duplicate():
		var n: Node3D = e["node"]
		if bool(e.get("dungeon", false)) != in_dungeon: continue
		if n.position.distance_to(player.position) < 3.2:
			_damage_enemy(e, char_atk(party_idx), party[party_idx]["element"])
	if boss_active and boss and boss.position.distance_to(player.position) < 6.5:
		var elem2: String = party[party_idx]["element"]
		var dmg2: float = char_atk(party_idx) * 2.0
		if boss_status != "" and boss_status != elem2:
			dmg2 *= 2.0; reaction_count += 1; _check_story(); show_msg("星質反応！%s＋%sで大ダメージ！" % [boss_status, elem2]); boss_status = ""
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
	if st != "" and st != elem:
		dmg *= 2.0; reacted = true; shake_t = max(shake_t, 0.18)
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
	shake_t = max(shake_t, 0.07)  # Ver29: 当てた手応えの小さな揺れ
	dmg *= 1.0 + min(combo, 20) * 0.03
	e["hp"] -= dmg
	_dmg_number(n.position, dmg, Color(1,0.85,0.3) if reacted else Color(1,1,1), reacted)
	if e.has("label") and is_instance_valid(e["label"]):
		e["label"].text = "HP %d" % int(max(e["hp"], 0))
	var pt := CPUParticles3D.new(); pt.amount = 16; pt.one_shot = true; pt.explosiveness = 0.9
	pt.lifetime = 0.45; pt.direction = Vector3(0,1,0); pt.spread = 55.0
	pt.initial_velocity_min = 3.0; pt.initial_velocity_max = 6.0; pt.gravity = Vector3(0,-9,0)
	pt.scale_amount_min = 0.05; pt.scale_amount_max = 0.12
	pt.color = ELEM_COLORS.get(elem, Color(1,0.9,0.4)); pt.position = n.position + Vector3(0,0.6,0)
	add_child(pt); pt.emitting = true
	get_tree().create_timer(0.8).timeout.connect(pt.queue_free)
	var kb := n.position - player.position; kb.y = 0
	if kb.length() > 0.1: e["kb_vel"] = kb.normalized() * 7.0
	if e["hp"] <= 0:
		_drop_gem(n.position)
		if int(e.get("kind", -1)) == 2 and randf() < 0.6: _drop_gem(n.position + Vector3(0.9, 0, 0.4))
		n.queue_free(); enemies.erase(e)
		total_kills += 1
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
		var drop := randf()
		if drop < 0.35: mats["book"] += 1; show_msg("星図の頁を入手！")
		elif drop < 0.6: mats["ore"] += 1; show_msg("星核鉱を入手！")
		elif drop < 0.7: mats["talent"] += 1; show_msg("星脈の書を入手！")
		elif drop < 0.75: mats["shard"] += 1; show_msg("虹の欠片（覚醒素材）を入手！")
		exp += 10
		if quest_state == 1:
			quest_kills += 1
			if quest_kills >= 5: quest_state = 2; show_msg("スライム討伐完了！村人に報告しよう")
			_update_quest()
		if exp >= exp_next:
			level += 1; exp -= exp_next; exp_next = int(exp_next * 1.5)
			max_hp += 20; hp = max_hp
			show_msg("レベルアップ！Lv.%dになった（全回復）" % level)
			_play_se(784.0, 0.4, 0.16); _play_se(1174.0, 0.45, 0.12)
			var up := CPUParticles3D.new(); up.amount = 40; up.one_shot = true; up.explosiveness = 0.85
			up.lifetime = 0.9; up.direction = Vector3(0,1,0); up.spread = 40.0
			up.initial_velocity_min = 4.0; up.initial_velocity_max = 7.0; up.gravity = Vector3(0,-4,0)
			up.scale_amount_min = 0.06; up.scale_amount_max = 0.14; up.color = Color(1,0.9,0.4)
			up.position = player.position + Vector3(0,0.5,0); add_child(up); up.emitting = true
			get_tree().create_timer(1.4).timeout.connect(up.queue_free)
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
		_update_hud(); _update_story_label(); save_game()
	if enemies.size() < 6: _spawn_enemies(6)

func skill() -> void:
	if skill_cd > 0:
		show_msg("スキルはあと%d秒" % int(ceil(skill_cd))); return
	skill_cd = 8.0
	fov_target = 84.0
	_play_se(740.0, 0.35, 0.16); _play_se(1108.0, 0.3, 0.10)
	var elem: String = party[party_idx]["element"]
	var ecol: Color = ELEM_COLORS.get(elem, Color(1,1,1))
	var dmg: float = char_atk(party_idx) * (2.2 + 0.25 * (growth[party_idx]["talent"][1] - 1))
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
		weekly_cleared_week = week_key(); gems += 500; exp += 200
		show_msg("週討伐クリア！ジェム+500 経験値+200")
	else:
		gems += 50; show_msg("討伐成功！（今週の報酬は受取済み）ジェム+50")
	_update_hud(); save_game()

func _drop_gem(pos: Vector3) -> void:
	var g := MeshInstance3D.new(); var pm := PrismMesh.new(); pm.size = Vector3(0.5,0.8,0.5)
	g.mesh = pm; g.material_override = mat(Color(0.3,0.9,1.0))
	g.position = Vector3(pos.x, 0.8, pos.z); g.scale = Vector3.ONE * 0.2; add_child(g); pickups.append(g)
	var gtw := create_tween(); gtw.tween_property(g, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _update_hud() -> void:
	if combo_label: combo_label.text = ("%d コンボ！" % combo) if combo >= 3 else ""
	if hud: hud.text = "%s（%s星質） Lv.%d 開拓%d" % [party[party_idx]["name"], party[party_idx]["element"], level, pioneer_rank]

func save_game() -> void:
	var data := {"hp": hp, "max_hp": max_hp, "level": level, "exp": exp, "exp_next": exp_next,
		"gems": gems, "apples": apples, "meals": meals, "quest_state": quest_state,
		"story_state": story_state, "dungeon_kills": dungeon_kills, "reaction_count": reaction_count, "story_dungeon_kills": story_dungeon_kills, "pioneer_rank": pioneer_rank, "guardian_kills": guardian_kills, "subquest": subquest, "total_kills": total_kills,
		"quest_kills": quest_kills, "star_count": star_count, "collected_stars": collected_stars, "collected_chests": collected_chests, "collected_apples": collected_apples, "best_combo": best_combo, "milestone_idx": milestone_idx, "warp_unlocked": warp_unlocked,
		"star_energy": star_energy, "star_potions": star_potions, "star_potion_granted": star_potion_granted, "star_energy_ts": star_energy_ts if star_energy_ts > 0 else int(Time.get_unix_time_from_system()),
		"event_week": event_week, "event_kills": event_kills, "event_claimed": event_claimed,
		"party_idx": party_idx, "growth": growth, "mats": mats, "owned_weapons": owned_weapons, "owned_costumes": owned_costumes, "equip_weapon": equip_weapon, "equip_costume": equip_costume, "weekly_cleared_week": weekly_cleared_week, "active_party": active_party, "pos": [player.position.x, player.position.y, player.position.z]}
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
	var gr: Array = data.get("growth", [])
	if gr.size() == party.size():
		for i in gr.size():
			growth[i] = {"lv": int(gr[i]["lv"]), "cap": int(gr[i]["cap"]), "wlv": int(gr[i]["wlv"]),
				"wcap": int(gr[i]["wcap"]), "talent": [int(gr[i]["talent"][0]), int(gr[i]["talent"][1]), int(gr[i]["talent"][2])],
				"arti": [int(gr[i]["arti"][0]), int(gr[i]["arti"][1]), int(gr[i]["arti"][2]), int(gr[i]["arti"][3]), int(gr[i]["arti"][4])]}
	owned_weapons = data.get("owned_weapons", {})
	owned_costumes = data.get("owned_costumes", {})
	var ew: Array = data.get("equip_weapon", [])
	var ec: Array = data.get("equip_costume", [])
	if ew.size() == 7: equip_weapon = ew
	if ec.size() == 7: equip_costume = ec
	var mt: Dictionary = data.get("mats", {})
	for k in mats: if mt.has(k): mats[k] = int(mt[k])
	weekly_cleared_week = data.get("weekly_cleared_week", weekly_cleared_week)
	story_state = int(data.get("story_state", 0))
	dungeon_kills = int(data.get("dungeon_kills", 0))
	pioneer_rank = int(data.get("pioneer_rank", 3 if story_state >= 14 else (2 if story_state >= 10 else 1)))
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
	show_msg("セーブデータを読み込んだ")
	if migrated: save_game()  # 旧セーブ移行の結果を即保存して固定する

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

func _sphere(r: float) -> SphereMesh:
	var m := SphereMesh.new(); m.radius = r; m.height = r * 2; return m

func _cone(r: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new(); m.top_radius = 0.01; m.bottom_radius = r; m.height = h; return m

func _build_visual(idx: int) -> void:
	limb_parts.clear()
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
		# Ver29: ハムスターらしい頬袋と、抱えたひまわりの種
		for sx in [-1, 1]: _part(visual, _sphere(0.17), Color(1.0,0.9,0.8), Vector3(sx*0.34, 0.4, 0.3), Vector3.ZERO, Vector3(1,0.8,0.7))
		_part(visual, _sphere(0.13), Color(0.45,0.3,0.18), Vector3(0, -0.02, 0.46), Vector3.ZERO, Vector3(0.75,1.25,0.55))
		_part(visual, _sphere(0.07), Color(0.98,0.92,0.8), Vector3(0, -0.02, 0.53), Vector3.ZERO, Vector3(0.6,1.15,0.4))
		# 紺ワンピース＋白エプロン＋青リボン
		var dress := CylinderMesh.new(); dress.top_radius = 0.3; dress.bottom_radius = 0.64; dress.height = 1.0
		_part(visual, dress, Color(0.14,0.2,0.45), Vector3(0, -0.18, 0))
		var apron := CylinderMesh.new(); apron.top_radius = 0.26; apron.bottom_radius = 0.5; apron.height = 0.8
		_part(visual, apron, Color(0.98,0.98,1.0), Vector3(0, -0.2, 0.24), Vector3.ZERO, Vector3(0.8,1,0.55))
		for sx in [-1, 1]:
			_part(visual, _cone(0.13, 0.3), Color(0.2,0.45,0.95), Vector3(sx*0.14, 0.22, 0.36), Vector3(0,0,sx*1.35))
			var aarm := CylinderMesh.new(); aarm.top_radius = 0.1; aarm.bottom_radius = 0.09; aarm.height = 0.48
			limb_parts["arm%d" % sx] = _part(visual, aarm, Color(0.98,0.98,1.0), Vector3(sx*0.44, 0.02, 0), Vector3(0,0,sx*0.3))
			_part(visual, _sphere(0.13), skin, Vector3(sx*0.52, -0.2, 0))
			limb_parts["leg%d" % sx] = _part(visual, _sphere(0.15), Color(0.35,0.2,0.16), Vector3(sx*0.22, -0.82, 0.06), Vector3.ZERO, Vector3(1,0.6,1.4))
		_part(visual, _sphere(0.08), Color(0.2,0.45,0.95), Vector3(0, 0.22, 0.38))
		_part(visual, _cone(0.07, 0.42), hair_a, Vector3(0.08, 1.32, 0), Vector3(-0.3, 0, -0.55))
		var frill := TorusMesh.new(); frill.inner_radius = 0.52; frill.outer_radius = 0.68
		_part(visual, frill, Color(0.98,0.98,1.0), Vector3(0, -0.66, 0), Vector3.ZERO, Vector3(1,0.55,1))
		for sx in [-1, 1]:
			var brow := box(visual, Vector3(sx*0.17, 0.78, 0.42), Vector3(0.16,0.035,0.03), Color(0.45,0.3,0.26))
			brow.rotation.z = sx*-0.18
			_part(visual, _cone(0.11, 0.26), Color(0.95,0.45,0.7), Vector3(sx*0.44, 1.02, 0.18), Vector3(0,0,sx*1.25))
			var sock := CylinderMesh.new(); sock.top_radius = 0.11; sock.bottom_radius = 0.1; sock.height = 0.3
			_part(visual, sock, Color(0.98,0.98,1.0), Vector3(sx*0.22, -0.72, 0.02))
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
		# Ver29: ヘッドホン外側の白いHマーク
		for hz in [-0.09, 0.09]: box(visual, Vector3(sx*(hr*1.06+0.1), hy-hr*0.05, hz), Vector3(0.04, hr*0.42, 0.055), Color(1,1,1))
		box(visual, Vector3(sx*(hr*1.06+0.1), hy-hr*0.05, 0), Vector3(0.04, 0.055, 0.22), Color(1,1,1))
	# 赤マフラー：首巻き＋前面の三角＋両側の長い垂れ
	var scarf_c := Color(0.87,0.1,0.14)
	var wrap := TorusMesh.new(); wrap.inner_radius = hr*0.66; wrap.outer_radius = hr*1.08
	_part(visual, wrap, scarf_c, Vector3(0, hy-hr*0.98, 0), Vector3.ZERO, Vector3(1,0.75,1))
	_part(visual, _cone(0.27, 0.48), scarf_c, Vector3(0, hy-hr*1.45, 0.32), Vector3(2.9,0,0), Vector3(1.3,1,0.4))
	for sx in [-1, 1]:
		var tail := box(visual, Vector3(sx*0.62, hy-hr*1.75, -0.12), Vector3(0.62,0.2,0.09), scarf_c)
		tail.rotation.z = sx*-0.38; limb_parts["scarf%d" % sx] = tail
	# 白シャツ長袖＋手
	var torso := CapsuleMesh.new(); torso.radius = 0.33 if tall else 0.4; torso.height = 0.9 if tall else 0.66
	_part(visual, torso, Color(0.98,0.98,0.99), Vector3(0, hy-hr-0.38, 0))
	for sx in [-1, 1]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.13; arm.bottom_radius = 0.11; arm.height = 0.62 if tall else 0.5
		limb_parts["arm%d" % sx] = _part(visual, arm, Color(0.98,0.98,0.99), Vector3(sx*0.46, hy-hr-0.42, 0), Vector3(0,0,sx*0.35))
		_part(visual, _sphere(0.13), skin, Vector3(sx*0.57, hy-hr-0.72, 0))
		# グレーズボン＋赤スニーカー（白いつま先）
		var leg := CylinderMesh.new(); leg.top_radius = 0.16; leg.bottom_radius = 0.14; leg.height = 0.6 if tall else 0.38
		limb_parts["leg%d" % sx] = _part(visual, leg, Color(0.44,0.46,0.51), Vector3(sx*0.19, -0.6 if tall else -0.66, 0))
		box(visual, Vector3(sx*0.19, -0.92, 0.08), Vector3(0.25,0.15,0.44), Color(0.87,0.12,0.15))
		box(visual, Vector3(sx*0.19, -0.94, 0.28), Vector3(0.25,0.11,0.1), Color(1,1,1))
	for sx in [-1, 1]:
		var brow2 := box(visual, Vector3(sx*hr*0.42, hy+hr*0.28, hr*0.88), Vector3(hr*0.34,0.035,0.03), Color(0.45,0.38,0.32))
		brow2.rotation.z = sx*-0.15
		for fx in [-0.18, 0.0, 0.18]:
			box(visual, Vector3(sx*0.86, hy-hr*1.92+fx*0.4, -0.12), Vector3(0.2,0.07,0.08), scarf_c)
	box(visual, Vector3(0, -0.42 if tall else -0.5, 0), Vector3(0.62,0.14,0.56), Color(0.3,0.22,0.16))
	box(visual, Vector3(0, -0.42 if tall else -0.5, 0.3), Vector3(0.18,0.12,0.05), Color(0.95,0.8,0.3))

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
				limb_parts["leg%d_%d" % [sx, 1 if lz > 0 else -1]] = _part(visual, leg, Color(0.97,0.97,0.98), Vector3(sx*0.24, -0.78, lz))
		limb_parts["tail"] = _part(visual, _cone(0.13, 0.55), Color(0.98,0.98,0.99), Vector3(0,-0.15,-0.68), Vector3(-0.9,0,0))
		_part(visual, _sphere(0.15), Color(0.98,0.98,0.99), Vector3(0,0.08,-0.86))
		# Ver29: 前足の肉球
		for sx in [-1, 1]: _part(visual, _sphere(0.09), Color(1.0,0.62,0.68), Vector3(sx*0.24, -0.96, 0.42), Vector3.ZERO, Vector3(1,0.45,1))
		var collar := TorusMesh.new(); collar.inner_radius = 0.26; collar.outer_radius = 0.36
		_part(visual, collar, Color(0.87,0.15,0.2), Vector3(0,-0.28,0.42), Vector3(0.5,0,0))
		_part(visual, _sphere(0.1), Color(0.95,0.8,0.3), Vector3(0,-0.48,0.62))
		for sx in [-1, 1]:
			_part(visual, _sphere(0.09), Color(1.0,0.7,0.68), Vector3(sx*0.27, -0.12, 0.78), Vector3.ZERO, Vector3(1,0.6,0.5))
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
		# 赤い前髪のメッシュ＋金ペンダント＋眼鏡＋白衣の裾
		_part(visual, _cone(0.11, 0.5), Color(0.9,0.15,0.2), Vector3(0.16, hy+0.22, 0.3), Vector3(2.8,0,-0.25))
		_part(visual, _cone(0.09, 0.42), Color(0.9,0.15,0.2), Vector3(-0.2, hy+0.18, 0.28), Vector3(2.8,0,0.3))
		_part(visual, _sphere(0.09), Color(0.95,0.75,0.2), Vector3(0, hy-hr*1.25, 0.34))
		box(visual, Vector3(0, hy-hr-0.42, 0.3), Vector3(0.34,0.7,0.12), Color(0.12,0.12,0.16))
		for sx in [-1, 1]:
			var lens := TorusMesh.new(); lens.inner_radius = 0.11; lens.outer_radius = 0.14
			_part(visual, lens, Color(0.2,0.2,0.26), Vector3(sx*hr*0.42, hy-hr*0.08, hr*0.95))
			var tail2 := box(visual, Vector3(sx*0.24, -0.55, -0.38), Vector3(0.4,0.85,0.1), coat_c)
			tail2.rotation.x = 0.22
		box(visual, Vector3(0, hy-hr*0.08, hr*0.95), Vector3(0.16,0.04,0.04), Color(0.2,0.2,0.26))
	if idx == 4:
		# Zシャツの金エンブレム＋ベルト＋ホルスター
		box(visual, Vector3(0, hy-hr-0.22, 0.36), Vector3(0.34,0.09,0.05), Color(0.95,0.75,0.25))
		var zdiag := box(visual, Vector3(0, hy-hr-0.42, 0.36), Vector3(0.42,0.09,0.05), Color(0.95,0.75,0.25))
		zdiag.rotation.z = 0.85
		box(visual, Vector3(0, hy-hr-0.62, 0.36), Vector3(0.34,0.09,0.05), Color(0.95,0.75,0.25))
		box(visual, Vector3(0, -0.42, 0), Vector3(0.66,0.15,0.58), Color(0.42,0.28,0.16))
		for sx in [-1, 1]:
			box(visual, Vector3(sx*0.42, -0.62, 0.05), Vector3(0.2,0.42,0.26), Color(0.5,0.34,0.2))
	if idx == 5:
		# 氷の結晶髪飾り＋水色マフラー＋杖
		_part(visual, _cone(0.12, 0.42), Color(0.55,0.88,1.0), Vector3(0.34, hy+0.32, 0.14), Vector3(0,0,-0.4))
		_part(visual, _cone(0.09, 0.32), Color(0.75,0.94,1.0), Vector3(0.46, hy+0.2, 0.1), Vector3(0,0,-0.9))
		var esc := TorusMesh.new(); esc.inner_radius = 0.24; esc.outer_radius = 0.4
		_part(visual, esc, Color(0.55,0.82,1.0), Vector3(0, hy-hr*1.05, 0), Vector3.ZERO, Vector3(1,0.7,1))
		var staff := CylinderMesh.new(); staff.top_radius = 0.04; staff.bottom_radius = 0.04; staff.height = 1.7
		_part(visual, staff, Color(0.55,0.42,0.3), Vector3(0.62, -0.15, 0.1), Vector3(0.12,0,0.1))
		_part(visual, _sphere(0.16), Color(0.6,0.9,1.0), Vector3(0.7, 0.72, 0.2))
	# Ver29: かげじい／ゼフォン／エルルにも口と頬（表情の底上げ）
	_part(visual, _sphere(0.07), Color(0.72,0.3,0.32), Vector3(0, hy-hr*0.5, hr*0.88), Vector3.ZERO, Vector3(1.25,0.75,0.5))
	for sx in [-1, 1]: _part(visual, _sphere(0.075), Color(1.0,0.7,0.64), Vector3(sx*hr*0.72, hy-hr*0.42, hr*0.74), Vector3.ZERO, Vector3(1,0.55,0.4))
	for sx in [-1, 1]:
		var brow3 := box(visual, Vector3(sx*hr*0.42, hy+hr*0.26, hr*0.9), Vector3(hr*0.32,0.035,0.03), hair_c.darkened(0.35))
		brow3.rotation.z = sx*-0.12
	# コート／上着＋脚＋靴
	var torso := CapsuleMesh.new(); torso.radius = 0.35; torso.height = 1.0
	_part(visual, torso, coat_c, Vector3(0, hy-hr-0.42, 0))
	var skirt := CylinderMesh.new(); skirt.top_radius = 0.34; skirt.bottom_radius = 0.52; skirt.height = 0.55
	_part(visual, skirt, coat_c, Vector3(0, -0.32, -0.05))
	for sx in [-1, 1]:
		var arm := CylinderMesh.new(); arm.top_radius = 0.12; arm.bottom_radius = 0.1; arm.height = 0.62
		limb_parts["arm%d" % sx] = _part(visual, arm, coat_c, Vector3(sx*0.46, hy-hr-0.45, 0), Vector3(0,0,sx*0.3))
		_part(visual, _sphere(0.12), skin, Vector3(sx*0.56, hy-hr-0.78, 0))
		if idx == 4:
			# 双銃
			box(visual, Vector3(sx*0.58, hy-hr-0.85, 0.18), Vector3(0.09,0.14,0.42), Color(0.25,0.25,0.3))
			box(visual, Vector3(sx*0.58, hy-hr-0.78, 0.36), Vector3(0.07,0.07,0.14), Color(0.85,0.65,0.25))
		var leg := CylinderMesh.new(); leg.top_radius = 0.15; leg.bottom_radius = 0.13; leg.height = 0.55
		limb_parts["leg%d" % sx] = _part(visual, leg, Color(0.2,0.2,0.26) if idx != 5 else Color(0.9,0.93,0.98), Vector3(sx*0.19, -0.62, 0))
		box(visual, Vector3(sx*0.19, -0.92, 0.07), Vector3(0.24,0.15,0.42), Color(0.14,0.13,0.18))

func _burst(pos: Vector3, c: Color, amount: int) -> void:
	var pt := CPUParticles3D.new(); pt.amount = amount; pt.one_shot = true; pt.explosiveness = 0.9
	pt.lifetime = 1.0; pt.direction = Vector3(0,1,0); pt.spread = 65.0
	pt.initial_velocity_min = 5.0; pt.initial_velocity_max = 11.0; pt.gravity = Vector3(0,-5,0)
	pt.scale_amount_min = 0.07; pt.scale_amount_max = 0.17; pt.color = c; pt.position = pos
	add_child(pt); pt.emitting = true
	get_tree().create_timer(1.6).timeout.connect(pt.queue_free)

func _add_weapon_visual(idx: int) -> void:
	# 装備武器の見た目（レアリティで発光色・大きさが変わる）＋UR衣装オーラ
	var rare := ""
	for w in WEAPONS:
		if w["id"] == equip_weapon[idx]: rare = w["rare"]
	if rare != "":
		var cols := {"UR": Color(1.0,0.8,0.3), "SSR": Color(0.75,0.45,1.0), "SR": Color(0.4,0.8,1.0), "R": Color(0.8,0.85,0.9)}
		var wc: Color = cols.get(rare, Color(1,1,1))
		var blen := 1.15 if rare == "UR" else (0.95 if rare == "SSR" else 0.8)
		var blade := box(visual, Vector3(0.72, -0.15, 0.35), Vector3(0.09, blen, 0.2), wc)
		blade.rotation.z = -0.5
		blade.material_override.emission_enabled = true; blade.material_override.emission = wc
		blade.material_override.emission_energy_multiplier = 1.6 if rare == "UR" else 0.9
		var guard := box(visual, Vector3(0.58, -0.62, 0.35), Vector3(0.34, 0.08, 0.26), Color(0.95,0.8,0.3))
		guard.rotation.z = -0.5
		box(visual, Vector3(0.52, -0.78, 0.35), Vector3(0.1, 0.34, 0.12), Color(0.3,0.2,0.14)).rotation.z = -0.5
		if rare == "UR":
			var orb2 := _part(visual, _sphere(0.13), wc, Vector3(-0.75, 0.45, 0))
			limb_parts["ur_orb"] = orb2
			orb2.material_override.emission_enabled = true; orb2.material_override.emission = wc
	for c in COSTUMES:
		if c["id"] == equip_costume[idx] and c["rare"] == "UR":
			var aura := TorusMesh.new(); aura.inner_radius = 0.72; aura.outer_radius = 0.82
			var am := _part(visual, aura, c["scarf"], Vector3(0, -0.88, 0))
			limb_parts["ur_aura"] = am
			am.material_override.emission_enabled = true; am.material_override.emission = c["scarf"]

func toggle_menu() -> void:
	menu_open = not menu_open
	menu_panel.visible = menu_open
	if menu_open:
		menu_panel.move_to_front()
		menu_panel.modulate.a = 0.0; menu_panel.position.y = 84.0
		var mtw := create_tween(); mtw.set_parallel(true)
		mtw.tween_property(menu_panel, "modulate:a", 1.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		mtw.tween_property(menu_panel, "position:y", 60.0, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if menu_open else Input.MOUSE_MODE_CAPTURED
	if menu_open: _refresh_menu()

# Ver26: 共鳴込みの実効値（武器=共鳴1ごとに攻撃+10%、衣装=共鳴1ごとに攻撃ボーナス+3%pt・最大+15%pt）
func _weapon_eff_atk(w: Dictionary) -> float:
	return w["atk"] * (1.0 + 0.1 * max(int(owned_weapons.get(w["id"], 1)) - 1, 0))

func _costume_eff_bonus(c: Dictionary) -> float:
	return c["bonus"] + 0.03 * min(max(int(owned_costumes.get(c["id"], 1)) - 1, 0), 5)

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
	player.volume_db = linear_to_db(maxf(vol, 0.001))
	add_child(player); player.play()
	player.finished.connect(player.queue_free)

func char_atk(i: int) -> float:
	var g: Dictionary = growth[i]
	var arti_atk := 0.0
	for a in g["arti"]: arti_atk += a * 1.5
	var wbase := 5.0
	for w in WEAPONS:
		if w["id"] == equip_weapon[i]: wbase = _weapon_eff_atk(w)
	var cbonus := 0.0
	for c in COSTUMES:
		if c["id"] == equip_costume[i]: cbonus = _costume_eff_bonus(c)
	return (party[i]["atk"] * (1.0 + (g["lv"] - 1) * 0.06) + wbase + g["wlv"] * 1.2 + arti_atk) * (1.0 + (g["talent"][0] - 1) * 0.08) * (1.0 + cbonus)

func _refresh_menu() -> void:
	if menu_tab == 1: _refresh_growth(); return
	if menu_tab == 2: _refresh_gacha(); return
	if menu_tab == 3: _refresh_items(); return
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "メニュー　編成"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var tab_b := Button.new(); tab_b.text = "育成画面へ"
	tab_b.position = Vector2(560, 58); tab_b.size = Vector2(216, 44)
	tab_b.add_theme_font_size_override("font_size", 22)
	tab_b.pressed.connect(func(): menu_tab = 1; _refresh_menu())
	menu_panel.add_child(tab_b)
	var item_b := Button.new(); item_b.text = "アイテム画面へ"
	item_b.position = Vector2(560, 108); item_b.size = Vector2(216, 44)
	item_b.add_theme_font_size_override("font_size", 22)
	item_b.pressed.connect(func(): menu_tab = 3; _refresh_menu())
	menu_panel.add_child(item_b)
	var gacha_b := Button.new(); gacha_b.text = "ガチャ画面へ"
	gacha_b.position = Vector2(560, 464); gacha_b.size = Vector2(216, 44)
	gacha_b.add_theme_font_size_override("font_size", 22)
	gacha_b.pressed.connect(func(): menu_tab = 2; _refresh_menu())
	menu_panel.add_child(gacha_b)
	var info := Label.new()
	info.text = "Lv.%d HP %d/%d ジェム %d 星 %d/20 週討伐 %s\n星核エネルギー %d/%d 星核薬 %d個" % [level, int(hp), int(max_hp), gems, star_count, "クリア済み" if weekly_cleared_week == week_key() else "未クリア", star_energy, ENERGY_MAX, star_potions]
	info.position = Vector2(24, 58); info.add_theme_font_size_override("font_size", 22)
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
	var title_b := Button.new(); title_b.text = "タイトルに戻る"
	title_b.position = Vector2(560, 520); title_b.size = Vector2(216, 56)
	title_b.add_theme_font_size_override("font_size", 22)
	title_b.pressed.connect(func():
		save_game()
		var t = load("res://title.tscn").instantiate()
		get_tree().root.add_child(t)
		queue_free())
	menu_panel.add_child(title_b)
	var drag_b := Button.new(); drag_b.text = "タッチボタン配置変更"
	drag_b.position = Vector2(24, 520); drag_b.size = Vector2(300, 56)
	drag_b.add_theme_font_size_override("font_size", 22)
	drag_b.pressed.connect(func(): toggle_menu(); _set_drag_mode(true))
	menu_panel.add_child(drag_b)
	var close_b := Button.new(); close_b.text = "閉じる（M／Esc）"
	close_b.position = Vector2(560, 14); close_b.size = Vector2(216, 50)
	close_b.add_theme_font_size_override("font_size", 22)
	close_b.pressed.connect(toggle_menu)
	menu_panel.add_child(close_b)

# Ver26: アイテム一覧（所持品・素材・装備をメニューで確認）
func _refresh_items() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "メニュー　アイテム"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "編成画面へ"
	back_b.position = Vector2(560, 14); back_b.size = Vector2(216, 50)
	back_b.add_theme_font_size_override("font_size", 22)
	back_b.pressed.connect(func(): menu_tab = 0; _refresh_menu())
	menu_panel.add_child(back_b)
	var head := Label.new()
	head.text = "ジェム %d　星核エネルギー %d/%d　星核薬 %d個\n星図の頁 %d　星核鉱 %d　虹の欠片 %d　星脈の書 %d\nりんご %d　焼きりんご %d　星のかけら %d/20" % [gems, star_energy, ENERGY_MAX, star_potions, mats["book"], mats["ore"], mats["shard"], mats["talent"], apples, meals, star_count]
	head.position = Vector2(24, 66); head.add_theme_font_size_override("font_size", 21)
	menu_panel.add_child(head)
	var rec := Label.new()
	rec.text = "冒険記録：討伐 %d体　最高コンボ %d　宝箱 %d/8　開拓ランク %d" % [total_kills, best_combo, collected_chests.size(), pioneer_rank]
	rec.position = Vector2(24, 150); rec.add_theme_font_size_override("font_size", 19)
	rec.add_theme_color_override("font_color", Color(1.0, 0.88, 0.45))
	menu_panel.add_child(rec)
	var wlines: Array = [""]
	for w in WEAPONS:
		var have := int(owned_weapons.get(w["id"], 0))
		if have <= 0: continue
		var who: Array = []
		for i in 7:
			if equip_weapon[i] == w["id"]: who.append(party[i]["name"])
		wlines.append("%s %s 攻撃%.0f ×%d%s" % [w["rare"], w["name"], _weapon_eff_atk(w), have, "（" + "・".join(who) + "）" if who.size() > 0 else ""])
	if wlines.size() == 1: wlines.append("まだ持っていない")
	var wl := Label.new(); wl.text = "\n".join(wlines)
	wl.position = Vector2(24, 186); wl.add_theme_font_size_override("font_size", 18)
	menu_panel.add_child(wl)
	var clines: Array = [""]
	for c in COSTUMES:
		var have2 := int(owned_costumes.get(c["id"], 0))
		if have2 <= 0: continue
		clines.append("%s %s 攻撃+%.0f%% ×%d%s" % [c["rare"], c["name"], _costume_eff_bonus(c) * 100.0, have2, "（装備中）" if equip_costume[c["char"]] == c["id"] else ""])
	if clines.size() == 1: clines.append("まだ持っていない")
	var cl := Label.new(); cl.text = "\n".join(clines)
	cl.position = Vector2(408, 186); cl.add_theme_font_size_override("font_size", 18)
	menu_panel.add_child(cl)

func _refresh_growth() -> void:
	for ch in menu_panel.get_children(): ch.queue_free()
	var title := Label.new(); title.text = "育成（キャラ／武器／星骸遺物／星脈）"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 28)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "編成画面へ"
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
	var arti_txt := ""
	var slots := ["核", "環", "塵", "渦", "コロナ"]
	for k in 5: arti_txt += "%s+%d " % [slots[k], g["arti"][k]]
	var det := Label.new()
	det.text = "%s（%s星質）攻撃力 %.0f\nキャラ Lv%d / 上限%d（覚醒%d段階）\n武器 Lv%d / 上限%d（覚醒%d段階）\n星脈 通常%d・スキル%d・爆発%d\n星骸遺物 %s\n素材 星図の頁%d 星核鉱%d 虹の欠片%d 星脈の書%d ジェム%d" % [
		party[growth_sel]["name"], party[growth_sel]["element"], char_atk(growth_sel),
		g["lv"], cap, g["cap"], g["wlv"], wcap, g["wcap"],
		g["talent"][0], g["talent"][1], g["talent"][2], arti_txt,
		mats["book"], mats["ore"], mats["shard"], mats["talent"], gems]
	det.text += "\n開拓ランク%d（覚醒はストーリー進行と連動）\n星核エネルギー %d/%d（6分で1回復）星核薬 %d個" % [pioneer_rank, star_energy, ENERGY_MAX, star_potions]
	det.position = Vector2(300, 76); det.add_theme_font_size_override("font_size", 22)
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
			else: mats["shard"] -= g["cap"] + 1; g["cap"] += 1; show_msg("覚醒！上限が%dになった" % CAPS[g["cap"]]); save_game(); _refresh_menu()],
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
		["星骸遺物強化（ジェム20）", func():
			if gems < 20: show_msg("ジェムが足りない")
			else:
				gems -= 20
				var weakest := 0
				for k in 5: if g["arti"][k] < g["arti"][weakest]: weakest = k
				g["arti"][weakest] += 1; _update_hud(); save_game(); _refresh_menu()],
		["星核薬を使う（50%回復・残%d）" % star_potions, func():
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

func _roll(pool: Array, sr_guarantee: bool) -> Dictionary:
	var r := randf() * 100.0
	var rare := "R"
	if r < 3.0: rare = "UR"
	elif r < 13.0: rare = "SSR"
	elif r < 45.0 or sr_guarantee: rare = "SR"
	var cand: Array = pool.filter(func(x): return x["rare"] == rare)
	if cand.is_empty(): cand = pool
	return cand[randi() % cand.size()]

func _pull_gacha(count: int) -> void:
	var cost := 100 * count
	if gems < cost: show_msg("ジェムが足りない（%d必要）" % cost); return
	gems -= cost
	var lines: Array = []
	var results: Array = []
	var pool_w: Array = WEAPONS.filter(func(x): return int(x.get("unlock", 0)) <= story_state)
	var pool_c: Array = COSTUMES.filter(func(x): return int(x.get("unlock", 0)) <= story_state)
	for i in count:
		if gacha_kind == 0:
			var w := _roll(pool_w, count == 10 and i == 9)
			owned_weapons[w["id"]] = int(owned_weapons.get(w["id"], 0)) + 1
			var sub := "攻撃%.0f" % _weapon_eff_atk(w)
			if owned_weapons[w["id"]] > 1: sub += " 共鳴%d" % owned_weapons[w["id"]]
			lines.append("【%s】%s（%s）" % [w["rare"], w["name"], sub])
			results.append({"rare": w["rare"], "name": w["name"], "sub": sub, "kind": 0, "char": int(WEAPON_CHAR.get(w["id"], party_idx))})
		else:
			var c := _roll(pool_c, count == 10 and i == 9)
			owned_costumes[c["id"]] = int(owned_costumes.get(c["id"], 0)) + 1
			var sub2 := "攻撃+%.0f%%" % (_costume_eff_bonus(c) * 100.0)
			if owned_costumes[c["id"]] > 1: sub2 += " 共鳴%d" % owned_costumes[c["id"]]
			lines.append("【%s】%s（%s）" % [c["rare"], c["name"], sub2])
			results.append({"rare": c["rare"], "name": c["name"], "sub": sub2, "kind": 1, "char": int(c["char"])})
	gacha_result = "\n".join(lines)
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

# Ver30: ガチャ演出（星門→イラスト風斜め枠カットイン（熱さ・1秒以上）→期待度色へ変化／UR降臨→順次開示。結果ネタバレはカットイン後）
func _cutin_heat_text(heat: int) -> String:
	if heat >= 7: return "最熱！！　全員集合カットイン！"
	if heat >= 3: return "激熱！　%d人カットイン！" % heat
	if heat == 2: return "熱い！　2人カットイン！"
	return "カットイン！"

func _cutin_heat_color(heat: int) -> Color:
	if heat >= 7: return Color(1.0, 0.45, 0.95)
	if heat >= 3: return Color(1.0, 0.35, 0.2)
	if heat == 2: return Color(1.0, 0.65, 0.2)
	return Color(0.55, 0.8, 1.0)

# Ver30: イラスト風斜め枠カットイン（2D描画）
func _make_cutin_strip(idx: int, w: float, h: float, heat: int, heat_col: Color) -> Control:
	var strip := CutinStrip.new()
	strip.idx = idx
	strip.heat = heat
	strip.heat_col = heat_col
	var accents := [Color(0.95, 0.35, 0.30), Color(0.35, 0.65, 1.0), Color(1.0, 0.55, 0.80), Color(0.65, 0.40, 1.0), Color(1.0, 0.45, 0.25), Color(0.45, 0.85, 1.0), Color(1.0, 0.70, 0.45)]
	strip.accent = accents[idx]
	strip.size = Vector2(w, h)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return strip

func _play_gacha_anim(results: Array) -> void:
	if gacha_anim_layer and is_instance_valid(gacha_anim_layer): gacha_anim_layer.queue_free()
	var best := "R"
	for r in results:
		if _rare_rank(r["rare"]) > _rare_rank(best): best = r["rare"]
	var col := _rare_color(best)
	var promote := true  # Ver28: 期待度色への変化はカットインの後に行う（結果ネタバレ防止）
	var start_col: Color = Color(0.72, 0.45, 1.0)
	# カットイン対象: 衣装は全レアリティ、武器はSSR/UR。人数は異なるキャラ数
	var cutin_chars: Array = []
	var cutin_best := {}
	for r in results:
		var eligible: bool = int(r.get("kind", 0)) == 1 or _rare_rank(r["rare"]) >= 2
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
		var sb := StyleBoxFlat.new(); sb.bg_color = Color(0.07, 0.08, 0.20, 0.98)
		sb.border_color = _rare_color(r["rare"])
		sb.set_border_width_all(6 if r["rare"] == "UR" else 4)
		sb.set_corner_radius_all(14)
		card.add_theme_stylebox_override("panel", sb)
		var rl := Label.new(); rl.text = r["rare"]
		rl.position = Vector2(0, 18); rl.size = Vector2(cw, 60); rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.add_theme_font_size_override("font_size", 44 if n == 1 else 34)
		rl.add_theme_color_override("font_color", _rare_color(r["rare"])); card.add_child(rl)
		var nl := Label.new(); nl.text = r["name"]
		nl.position = Vector2(6, chh * 0.38); nl.size = Vector2(cw - 12, 90)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.add_theme_font_size_override("font_size", 30 if n == 1 else 22); card.add_child(nl)
		var sl2 := Label.new(); sl2.text = r["sub"]
		sl2.position = Vector2(0, chh - 58); sl2.size = Vector2(cw, 40); sl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl2.add_theme_font_size_override("font_size", 24 if n == 1 else 19)
		sl2.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0)); card.add_child(sl2)
		card.modulate.a = 0.0; card.pivot_offset = Vector2(cw / 2, chh / 2); card.scale = Vector2(0.6, 0.6)
		layer.add_child(card); cards.append(card)
	var cutin_banner: Label = null
	if best == "UR":
		cutin_banner = Label.new(); cutin_banner.text = "★ UR降臨 ★"
		cutin_banner.position = Vector2(240, 300); cutin_banner.size = Vector2(800, 110)
		cutin_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cutin_banner.add_theme_font_size_override("font_size", 84)
		cutin_banner.add_theme_color_override("font_color", Color(1, 0.75, 0.95))
		cutin_banner.add_theme_color_override("font_shadow_color", Color(0.4, 0, 0.5, 0.95))
		cutin_banner.add_theme_constant_override("shadow_offset_x", 4); cutin_banner.add_theme_constant_override("shadow_offset_y", 4)
		cutin_banner.modulate.a = 0.0; layer.add_child(cutin_banner)
	# Ver30: イラスト風斜め枠カットイン（人数で熱さが変わる。枠の重なり・光・星屑が人数で派手になる）
	var cutin_root := Control.new(); cutin_root.size = Vector2(1280, 720)
	cutin_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(cutin_root)
	var cutin_nodes: Array = []
	var cutin_final_x: Array = []
	if heat > 0:
		var heat_col := _cutin_heat_color(heat)
		var dim := ColorRect.new(); dim.size = Vector2(1280, 720); dim.color = Color(0.01, 0.01, 0.06, 0.78); dim.mouse_filter = Control.MOUSE_FILTER_IGNORE; cutin_root.add_child(dim)
		# 背景の斜め帯（人数が多いほど本数と濃さが増える）
		for bi in 2 + heat:
			var band := ColorRect.new(); band.size = Vector2(1650, 54 + heat * 7)
			band.position = Vector2(-190, 92 + bi * (430.0 / float(1 + heat)))
			band.rotation = -0.10
			band.color = Color(heat_col.r, heat_col.g, heat_col.b, minf(0.22, 0.10 + 0.018 * float(heat)))
			band.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cutin_root.add_child(band)
		var heat_label := Label.new(); heat_label.text = _cutin_heat_text(heat)
		heat_label.position = Vector2(140, 24); heat_label.size = Vector2(1000, 90)
		heat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		heat_label.add_theme_font_size_override("font_size", 72 if heat >= 3 else 58)
		heat_label.add_theme_color_override("font_color", heat_col)
		heat_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
		heat_label.add_theme_constant_override("shadow_offset_x", 5); heat_label.add_theme_constant_override("shadow_offset_y", 5)
		cutin_root.add_child(heat_label)
		var pw := 860.0
		var step := 0.0
		if heat == 2:
			pw = 570.0; step = 485.0
		elif heat >= 3:
			step = 1160.0 / float(heat); pw = step - 8.0  # Ver31: 重なりを無くしセリフ・名前が隣枠に隠れない
		var total_w := pw + step * float(heat - 1)
		for k in heat:
			var ci2: int = cutin_chars[k]
			var holder := Control.new()
			holder.size = Vector2(pw, 500)
			var fx := 640.0 - total_w / 2.0 + step * k
			var fy2 := 118.0 + (26.0 if k % 2 == 1 else 0.0)
			if heat == 1: fy2 = 112.0
			holder.position = Vector2(fx + (1450.0 if k % 2 == 0 else -1450.0), fy2)
			holder.rotation = -0.035 if k % 2 == 0 else 0.025
			holder.modulate.a = 0.0
			var strip := _make_cutin_strip(ci2, pw, 500, heat, heat_col)
			holder.add_child(strip)
			var name_l := Label.new(); name_l.text = party[ci2]["name"]
			name_l.position = Vector2(4, 402); name_l.size = Vector2(pw - 8, 52)
			name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_l.add_theme_font_size_override("font_size", 46 if heat == 1 else (40 if heat == 2 else (32 if heat == 3 else (24 if heat == 4 else (21 if heat == 5 else (19 if heat == 6 else 17))))))
			name_l.add_theme_color_override("font_color", Color(1, 0.96, 0.82))
			name_l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
			name_l.add_theme_constant_override("shadow_offset_x", 3); name_l.add_theme_constant_override("shadow_offset_y", 3)
			holder.add_child(name_l)
			if heat <= 3:
				var line_l := Label.new(); line_l.text = "「" + CUTIN_LINES[ci2] + "」"
				line_l.position = Vector2(20, 452); line_l.size = Vector2(pw - 40, 44)
				line_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				line_l.add_theme_font_size_override("font_size", 26 if heat == 1 else (22 if heat == 2 else 16))
				line_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				line_l.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
				holder.add_child(line_l)
			cutin_root.add_child(holder)
			cutin_nodes.append(holder); cutin_final_x.append(fx)
		if heat > 3:
			var all_line := Label.new(); all_line.text = "「星の門は、開いた！」"
			all_line.position = Vector2(240, 640); all_line.size = Vector2(800, 48)
			all_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			all_line.add_theme_font_size_override("font_size", 34)
			all_line.add_theme_color_override("font_color", Color(0.96, 0.96, 1.0))
			all_line.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.95))
			all_line.add_theme_constant_override("shadow_offset_x", 3); all_line.add_theme_constant_override("shadow_offset_y", 3)
			cutin_root.add_child(all_line)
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
		# Ver31: 全枠を少しずつずらして並行スライドイン（人数が多くても待ち時間が伸びない）
		for k2 in cutin_nodes.size():
			var holder2: Control = cutin_nodes[k2]
			var pitch := 523.0 * pow(1.12, float(k2)) * (1.25 if heat >= 3 else 1.0)
			var delay2 := float(k2) * (0.07 if heat >= 3 else 0.12)
			tw.parallel().tween_callback(func(): _play_se(pitch, 0.4, 0.22)).set_delay(delay2)
			tw.parallel().tween_property(holder2, "position:x", cutin_final_x[k2], 0.34).set_delay(delay2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(holder2, "modulate:a", 1.0, 0.18).set_delay(delay2)
		tw.tween_interval(0.34 + float(maxi(cutin_nodes.size() - 1, 0)) * (0.07 if heat >= 3 else 0.12))
		if heat >= 3:
			tw.tween_callback(func(): shake_t = max(shake_t, 0.35 if heat < 7 else 0.7); _play_se(784.0, 0.6, 0.24); _play_se(988.0, 0.6, 0.22); _play_se(1175.0, 0.8, 0.22))
			tw.parallel().tween_property(flash, "color:a", 0.35 if heat < 7 else 0.55, 0.1)
			tw.tween_property(flash, "color:a", 0.0, 0.25)
		tw.tween_interval(1.20 if heat >= 3 else 1.10)  # Ver30: カットイン表示は1秒以上確保
		tw.tween_property(cutin_root, "modulate:a", 0.0, 0.3)
	if promote:
		tw.tween_callback(func(): _play_se(880.0, 0.45, 0.22))
		tw.tween_property(pillar, "color", Color(col.r, col.g, col.b, 0.95), 0.35)
		for st2 in stars:
			tw.parallel().tween_property(st2, "modulate", Color(col.r, col.g, col.b, 1.0), 0.35)
		tw.parallel().tween_property(flash, "color:a", 0.5, 0.1)
		tw.tween_property(flash, "color:a", 0.0, 0.25)
	if best == "UR":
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
	tw.tween_interval(0.9)
	tw.tween_callback(func(): _finish_gacha_anim(layer))
	var skip_b := Button.new(); skip_b.size = Vector2(1280, 720); skip_b.flat = true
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
	var title := Label.new(); title.text = "ガチャ（1回ジェム100／10連はSR以上1枠確定）"
	title.position = Vector2(24, 14); title.add_theme_font_size_override("font_size", 27)
	menu_panel.add_child(title)
	var back_b := Button.new(); back_b.text = "編成画面へ"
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
	var res := Label.new(); res.text = gacha_result
	res.position = Vector2(24, 214); res.add_theme_font_size_override("font_size", 21)
	menu_panel.add_child(res)
	var rate_l := Label.new()
	var pool_now: Array = (WEAPONS if gacha_kind == 0 else COSTUMES).filter(func(x): return int(x.get("unlock", 0)) <= story_state)
	var ur_names: Array = []
	var ssr_names: Array = []
	for x in pool_now:
		if x["rare"] == "UR": ur_names.append(x["name"])
		elif x["rare"] == "SSR": ssr_names.append(x["name"])
	rate_l.text = "排出率 UR3%% SSR10%% SR32%% R55%%（10連の10枠目はSR以上確定）\nUR: %s\nSSR: %s" % ["・".join(ur_names), "・".join(ssr_names)]
	rate_l.position = Vector2(24, 452); rate_l.size = Vector2(760, 64)
	rate_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rate_l.add_theme_font_size_override("font_size", 17)
	rate_l.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	menu_panel.add_child(rate_l)
	var eq_b := Button.new(); eq_b.text = "所持品から最強装備を自動装備（武器は1人1本）"
	eq_b.position = Vector2(24, 520); eq_b.size = Vector2(460, 56)
	eq_b.add_theme_font_size_override("font_size", 21)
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

func switch_slot(d: int) -> void:
	slot_idx = (slot_idx + d) % 3
	switch_party(active_party[slot_idx])

func switch_party(i: int) -> void:
	party_idx = i
	if i in active_party: slot_idx = active_party.find(i)
	var c: Dictionary = party[i]
	_build_visual(i); _add_weapon_visual(i)
	show_msg("%s（%s星質）に交代！" % [c["name"], c["element"]])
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
	show_msg("かげじい（闇落ち）が現れた！")
	_update_boss_label()

func _update_boss_label() -> void:
	if boss_label:
		boss_label.text = "かげじい（闇落ち） HP %d/%d" % [int(max(boss_hp,0)), int(boss_max_hp)] if boss_active else ""
	if boss_bar: boss_bar.visible = boss_active
	if boss_bar_bg: boss_bar_bg.visible = boss_active

func show_msg(t: String) -> void:
	msg_label.text = t; msg_t = 4.0
	msg_label.modulate.a = 1.0

func interact() -> void:
	if story_state == 7 and player.position.distance_to(ruins_pos + Vector3(0,1,0)) < 7.0:
		story_state = 8; guardian_kills = 0; shake_t = 0.7
		_spawn_enemies(3)
		for e in enemies.slice(enemies.size()-3):
			e["node"].position = ruins_pos + Vector3(randf_range(-9,9), 1, randf_range(-9,9))
			e["hp"] = 160.0; e["guardian"] = true; e["node"].scale = Vector3(2.0,2.0,2.0)
			if e.has("label"): e["label"].text = "HP 160"
		show_msg("観測遺跡が反応した！守護スライム3体が現れた！")
		_update_story_label(); save_game(); return
	if not boss_active and player.position.distance_to(boss_pos + Vector3(0,1,-20)) < 8.0:
		if weekly_cleared_week == week_key():
			show_msg("今週の週討伐はクリア済み（報酬は来週また）練習として挑戦する")
		start_boss(); return
	if not in_dungeon and player.position.distance_to(portal_pos + Vector3(0,1,0)) < 4.5:
		in_dungeon = true
		dungeon_run_kills = 0
		player.position = dungeon_origin + Vector3(0, 1.2, 20)
		var dungeon_alive := 0
		for de in enemies: if bool(de.get("dungeon", false)): dungeon_alive += 1
		if dungeon_alive == 0:
			boss_spawned = true
			_spawn_enemies(5)
			for e in enemies.slice(enemies.size()-5):
				e["node"].position = dungeon_origin + Vector3(randf_range(-15,15), 1, randf_range(-20,0))
				e["hp"] = 90.0; e["dungeon"] = true; e["base_y"] = dungeon_origin.y + 0.75
				e["node"].scale = Vector3(1.8,1.8,1.8)
				if e.has("label"): e["label"].text = "HP 90"
		if story_state == 2:
			story_state = 3; _check_story()
		show_msg("星骸洞に入った！強敵スライムを倒そう（出口で星核エネルギー30消費・報酬）")
		save_game(); return
	if in_dungeon and player.position.distance_to(dungeon_origin + Vector3(0,1,24)) < 4.5:
		in_dungeon = false; player.position = portal_pos + Vector3(0,1.2,4)
		if dungeon_run_kills > 0:
			if star_energy >= 30:
				star_energy -= 30; star_energy_ts = int(Time.get_unix_time_from_system()); gems += 60
				mats["book"] += 2; mats["ore"] += 2; mats["talent"] += 1
				show_msg("星骸洞報酬！星核エネルギー-30 ジェム+60 星図の頁+2 星核鉱+2 星脈の書+1")
			else:
				show_msg("星核エネルギーが足りない（30必要・現在%d）星骸洞報酬なし" % star_energy)
			dungeon_run_kills = 0
		else:
			show_msg("星骸洞から戻った")
		_update_hud(); _update_event_label(); save_game(); return
	for c in chests:
		if not c["opened"] and player.position.distance_to(c["node"].position + Vector3(0,1,0)) < 3.5:
			c["opened"] = true; _mark_collected(collected_chests, int(c.get("id", -1)))
			gems += 50; exp += 20; _sub_progress("chest")
			c["node"].rotation.x = -0.5; _update_hud(); save_game()
			show_msg("宝箱を開けた！ジェム+50 経験値+20"); return
	if player.position.distance_to(camp_pos + Vector3(0,1,0)) < 4.0:
		if apples >= 2:
			apples -= 2; meals += 1; _update_hud()
			show_msg("焼きりんごを作った！（Rキー／回復ボタンでHP+40）")
		else: show_msg("料理にはりんごが2個必要（現在%d個）" % apples)
		return
	if player.position.distance_to(npc_pos + Vector3(0,1,0)) < 4.0:
		if story_state == 4:
			story_state = 5; gems += 300; exp += 100; mats["shard"] += 2
			show_msg("ストーリーv1.0クリア！村人「霧が晴れてきたよ」ジェム+300 虹の欠片+2")
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 10:
			story_state = 11; reaction_count = 0
			show_msg("村人「星質の反応は、世界の法則を書き換えてるみたいだ。8回起こして確かめてくれ」")
			_check_story(); save_game()
		elif story_state == 5:
			story_state = 6
			show_msg("村人「星のかけらは、空を見ていた何かの破片らしい。8個集めてみてくれ」")
			_check_story(); save_game()
		elif quest_state == 0:
			quest_state = 1; quest_kills = 0
			show_msg("村人「スライムが増えて困ってるんだ。5体倒してくれないか？」")
		elif quest_state == 2:
			quest_state = 3; gems += 100; exp += 50
			show_msg("村人「ありがとう！お礼にジェム100個だ」")
			_update_hud()
		else: show_msg("村人「気をつけてな、冒険者」")
	elif player.position.distance_to(statue_pos + Vector3(0,1,0)) < 5.0:
		hp = max_hp; stamina = 100.0; _update_hud()
		if story_state == 13:
			story_state = 14; pioneer_rank = 3; gems += 700; exp += 300; mats["shard"] += 4; shake_t = 0.9
			show_msg("v1.2クリア！星質は法則への干渉だった。開拓ランク3！ジェム+700")
			_burst(player.position + Vector3(0,2,0), Color(0.55,0.85,1.0), 110)
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 9:
			story_state = 10; pioneer_rank = 2; gems += 500; exp += 200; mats["shard"] += 3; shake_t = 0.8
			show_msg("ストーリーv1.1クリア！星図の断片が繋がった。開拓ランク2！ジェム+500 虹の欠片+3")
			_burst(player.position + Vector3(0,2,0), Color(1.0,0.85,0.4), 90)
			_update_hud(); _update_story_label(); save_game()
		elif story_state == 0:
			story_state = 1; _check_story(); save_game()
			show_msg("星詠みの碑に祈った。星のかけらを3個集めよう（全回復）")
		else:
			show_msg("星詠みの碑の加護で全回復した")
	elif player.position.distance_to(warp_pos + Vector3(0,1,0)) < 5.0:
		if not warp_unlocked:
			warp_unlocked = true; exp += 30; _update_hud()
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
		_: return "v1.2クリア！開拓ランク%d 自由に探索しよう（星のかけら %d/20）" % [pioneer_rank, star_count]

func _update_story_label() -> void:
	if story_label: story_label.text = _story_text()

func _check_story() -> void:
	var changed := true
	while changed:
		changed = false
		if story_state == 1 and star_count >= 3:
			story_state = 2; changed = true
			show_msg("星のかけらが集まった！星骸洞のポータルへ行こう")
		elif story_state == 3 and dungeon_kills >= 3:
			story_state = 4; changed = true
			show_msg("星骸洞の強敵を倒した！村人に報告しよう")
		elif story_state == 6 and star_count >= 8:
			story_state = 7; changed = true
			show_msg("星のかけらが震えている…北西の観測遺跡へ行こう")
		elif story_state == 11 and reaction_count >= 8:
			story_state = 12; story_dungeon_kills = 0; changed = true
			show_msg("反応の記録が揃った！星骸洞の奥にある演算回路を確かめよう")
		elif story_state == 12 and story_dungeon_kills >= 5:
			story_state = 13; changed = true
			show_msg("演算回路の欠片を手に入れた！星詠みの碑へ持っていこう")
		elif story_state == 8 and guardian_kills >= 3:
			story_state = 9; changed = true
			show_msg("守護スライムを倒した！星図の断片を星詠みの碑へ持っていこう")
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
	return "星核 %d/%d 薬%d個｜今週のイベント「星祭り討伐」%d体（%s）" % [star_energy, ENERGY_MAX, star_potions, event_kills, nxt]

func _update_event_label() -> void:
	if event_label: event_label.text = _event_text()

func _event_progress() -> void:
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
		if drag_mode and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			b.position = (b.position + event.relative).clamp(Vector2.ZERO, Vector2(1280,720) - b.size))
	parent.add_child(b)

func _set_drag_mode(on: bool) -> void:
	drag_mode = on; drag_banner.visible = on
	if on:
		joy_base.visible = true; joy_knob.visible = true
		for tk3 in touch_buttons: touch_buttons[tk3].visible = true
	if on: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else: _save_touch_layout(); show_msg("ボタン配置を保存した")

func _save_touch_layout() -> void:
	var d := {}
	for k in touch_buttons: d[k] = [touch_buttons[k].position.x, touch_buttons[k].position.y]
	var f := FileAccess.open("user://touch_layout.json", FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(d))

func _load_touch_layout() -> void:
	if not FileAccess.file_exists("user://touch_layout.json"): return
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://touch_layout.json"))
	if d is Dictionary:
		for k in d:
			if touch_buttons.has(k): touch_buttons[k].position = Vector2(d[k][0], d[k][1])

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: attack()
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and event.keycode == KEY_X: attack()
	if event is InputEventKey and event.pressed and event.keycode == KEY_F: skill()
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
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_X: attack()
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_Y: skill()
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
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
			yaw -= event.relative.x * 0.006
			pitch = clamp(pitch - event.relative.y * 0.006, -1.2, 0.6)
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.003
		pitch = clamp(pitch - event.relative.y * 0.003, -1.2, 0.6)

func _physics_process(delta: float) -> void:
	if menu_open: return
	if _apply_star_energy_recovery(int(Time.get_unix_time_from_system())) > 0:
		_update_event_label()
	_update_hud()
	if boss_active and boss:
		boss_atk_cd = max(0.0, boss_atk_cd - delta)
		var to_p2 := player.position - boss.position; to_p2.y = 0
		var spd := 5.5 if boss_hp > boss_max_hp * 0.5 else 7.5
		var bdir: Vector3 = to_p2.normalized() if to_p2.length() > 2.2 else Vector3.ZERO
		boss.velocity.x = lerpf(boss.velocity.x, bdir.x * spd, delta * 3.5)
		boss.velocity.z = lerpf(boss.velocity.z, bdir.z * spd, delta * 3.5)
		boss.velocity.y = -20.0 if not boss.is_on_floor() else 0.0
		boss.move_and_slide()
		if to_p2.length() > 0.1: boss.rotation.y = lerp_angle(boss.rotation.y, atan2(to_p2.x, to_p2.z), delta * 5.0)
		if to_p2.length() < 7.0 and boss_atk_cd <= 0:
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
			if to_p2.length() < 6.5:
				hp -= 22.0; combo = 0; hurt_flash_a = 1.0; knock_vel = to_p2.normalized() * 9.0; knock_vel.y = 3.0
				_update_hud(); show_msg("かげじいの闇の衝撃波！")
				if hp <= 0:
					hp = max_hp; player.position = Vector3(0,1.2,10)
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
	if prev_skill_cd > 0.0 and skill_cd <= 0.0: _play_se(1568.0, 0.2, 0.09)
	if combo_t > 0:
		combo_t -= delta
		if combo_t <= 0: combo = 0
	fov_target = lerpf(fov_target, 75.0, delta * 2.2)
	if cam: cam.fov = lerpf(cam.fov, fov_target, clamp(delta * 7.0, 0.0, 1.0))
	if hurt_flash_a > 0.0:
		hurt_flash_a = max(0.0, hurt_flash_a - delta * 1.6)
		if hurt_flash: hurt_flash.color.a = hurt_flash_a * 0.28
	if windmill_blades: windmill_blades.rotation.z += delta * 0.55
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
	if msg_t > 0:
		msg_t -= delta
		if msg_label: msg_label.modulate.a = clamp(msg_t / 0.6, 0.0, 1.0)
	disp_hp = lerpf(disp_hp, clamp(hp / max(max_hp, 1.0), 0.0, 1.0), delta * 7.0)
	disp_st = lerpf(disp_st, clamp(stamina / 100.0, 0.0, 1.0), delta * 10.0)
	disp_sk = lerpf(disp_sk, 1.0 - clamp(skill_cd / 8.0, 0.0, 1.0), delta * 10.0)
	if hp_bar:
		hp_bar.size.x = 260.0 * disp_hp
		hp_bar.color = Color(0.95, 0.3, 0.3) if hp < max_hp * 0.3 and sin(anim_t * 6.0) > 0.0 else Color(0.25, 0.85, 0.4)
	if st_bar:
		st_bar.size.x = 260.0 * disp_st
		st_bar.color = Color(0.95, 0.35, 0.3) if stamina < 20.0 and sin(anim_t * 7.0) > 0.0 else Color(0.35, 0.75, 1.0)
	if combo_bar:
		combo_bar.visible = combo >= 3 and combo_t > 0.0
		if combo_bar.visible: combo_bar.size.x = 220.0 * clamp(combo_t / 3.5, 0.0, 1.0)
	if sk_bar: sk_bar.size.x = 260.0 * disp_sk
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
	sun.light_energy = daylight
	psm.sky_top_color = Color(0.25,0.55,0.95).lerp(Color(0.02,0.04,0.14), 1.0 - daylight)
	psm.sky_horizon_color = Color(0.75,0.88,1.0).lerp(Color(0.1,0.12,0.28), 1.0 - daylight)
	for ll2 in lamp_lights: ll2.light_energy = (1.0 - daylight) * 1.5
	for lo in lantern_orbs:
		var lp := 0.35 + (1.0 - daylight) * 1.5 + sin(anim_t * 3.0 + lo.global_position.x) * 0.12 * (1.0 - daylight)
		lo.material_override.emission_energy_multiplier = lp
	if fireflies: fireflies.emitting = daylight < 0.35 and not in_dungeon
	if star_mat: star_mat.albedo_color.a = clamp((0.42 - daylight) * 2.2, 0.0, 0.95) * (0.82 + sin(anim_t * 2.6) * 0.18)
	for ap in apple_nodes.duplicate():
		if ap.position.distance_to(player.position) < 1.8:
			apples += 1; _mark_collected(collected_apples, int(ap.get_meta("cid", -1)))
			ap.queue_free(); apple_nodes.erase(ap); _sub_progress("apple")
			show_msg("りんごを入手（%d個）" % apples); _update_hud(); save_game()
	# 星のかけら収集
	for st in stars.duplicate():
		st.rotation.y += delta * 2.0
		if st.position.distance_to(player.position) < 2.2:
			star_count += 1; gems += 20; _mark_collected(collected_stars, int(st.get_meta("cid", -1)))
			_burst(st.position, Color(1.0,0.85,0.35), 26); st.queue_free(); stars.erase(st)
			_sub_progress("star"); _check_story()
			show_msg("星のかけらを入手！（%d/20）ジェム+20" % star_count)
			_update_hud(); _update_quest(); save_game()
	# ミニマップ更新（プレイヤー中心・北が上・0.15秒間隔で軽量化）
	mm_t -= delta
	if minimap and mm_t <= 0:
		mm_t = 0.15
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
		add_dot.call(ruins_pos, Color(0.45,0.9,1.0), 13)
		add_dot.call(boss_pos, Color(0.85,0.3,1), 14)
		add_dot.call(warp_pos, Color(1,0.3,0.3) if not warp_unlocked else Color(0.4,0.7,1), 12)
		for e in enemies: add_dot.call(e["node"].position, Color(0.4,1,0.5), 8)
		add_dot.call(player.position, Color(1,1,1), 14)
	if face_t > 0.0:
		face_t = max(0.0, face_t - delta)
		player.rotation.y = lerp_angle(player.rotation.y, face_yaw, clamp(delta * 18.0, 0.0, 1.0))
	hurt_cd = max(0.0, hurt_cd - delta); attack_cd = max(0.0, attack_cd - delta)
	for e in enemies:
		if bool(e.get("dungeon", false)) != in_dungeon: continue
		var n: CharacterBody3D = e["node"]; e["t"] += delta
		var to_p := player.position - n.position; to_p.y = 0
		var dir := Vector3.ZERO
		if to_p.length() < 22.0: dir = to_p.normalized()
		else: dir = Vector3(sin(e["t"]*0.7), 0, cos(e["t"]*0.5)).normalized() * 0.4
		var kbv: Vector3 = e.get("kb_vel", Vector3.ZERO)
		kbv = kbv.move_toward(Vector3.ZERO, delta * 22.0); e["kb_vel"] = kbv
		# Ver29: 攻撃の予備動作（潰れてから当たるので避けられる）
		var windup: float = float(e.get("windup", 0.0))
		if to_p.length() < 2.0 and hurt_cd <= 0: windup += delta
		else: windup = max(0.0, windup - delta * 2.0)
		e["windup"] = windup
		if e.has("label") and is_instance_valid(e["label"]):
			e["label"].visible = to_p.length() < 18.0
		var espd: float = [3.2, 4.3, 3.0, 2.3][int(e.get("kind", 0))]
		if windup > 0.0: espd *= 0.25
		if to_p.length() < 22.0: espd *= clamp(to_p.length() / 6.0, 0.3, 1.0)
		var sep := Vector3.ZERO
		for e2 in enemies:
			if e2 == e: continue
			var sd: Vector3 = n.position - e2["node"].position; sd.y = 0
			if sd.length() > 0.01 and sd.length() < 1.7: sep += sd.normalized() * (1.7 - sd.length()) * 1.6
		n.velocity.x = lerpf(n.velocity.x, dir.x * espd + kbv.x + sep.x, delta * 6.0)
		n.velocity.z = lerpf(n.velocity.z, dir.z * espd + kbv.z + sep.z, delta * 6.0)
		n.velocity.y = -20.0 if not n.is_on_floor() else 0.0
		n.move_and_slide()
		var hop: float = 0.5 - 0.5 * cos(e["t"] * 6.0)
		n.position.y = float(e.get("base_y", 0.75)) + hop * hop * 0.4
		var sq2 := 1.0 + sin(e["t"] * 6.0) * 0.08
		n.scale.y = n.scale.x * (2.0 - sq2) * (1.0 - clamp(float(e.get("windup", 0.0)) / 0.38, 0.0, 1.0) * 0.38)
		n.rotation.z = sin(e["t"] * 6.0) * 0.07
		if to_p.length() > 0.1: n.rotation.y = lerp_angle(n.rotation.y, atan2(to_p.x, to_p.z), delta * 6.0)
		if to_p.length() < 1.9 and hurt_cd <= 0 and float(e.get("windup", 0.0)) >= 0.38:
			e["windup"] = 0.0
			hp -= 8.0; hurt_cd = 0.8; combo = 0; combo_t = 0.0; hurt_flash_a = 1.0; _update_hud(); _play_se(196.0, 0.25, 0.16)
			_dmg_number(player.position, 8, Color(1,0.4,0.4))
			knock_vel = -to_p.normalized() * 7.0; knock_vel.y = 2.5
			if hp <= 0:
				hp = max_hp; player.position = Vector3(0, 1.2, 10); _update_hud()
	for g in pickups.duplicate():
		g.rotation.y += delta * 3.0
		g.position.y = 0.8 + sin(anim_t * 3.2 + g.position.x) * 0.14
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
	var dash := (Input.is_key_pressed(KEY_SHIFT) or touch_dash or (pads.size() > 0 and (Input.is_joy_button_pressed(pads[0], JOY_BUTTON_RIGHT_SHOULDER) or Input.get_joy_axis(pads[0], JOY_AXIS_TRIGGER_RIGHT) > 0.4))) and stamina > 1.0 and input_dir.length() > 0.1
	if dash: stamina = max(0.0, stamina - delta * 22.0)
	elif player.is_on_floor(): stamina = min(100.0, stamina + delta * 18.0)
	var speed := 14.0 if dash else 7.0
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
	gliding = not climbing and not in_water and not player.is_on_floor() and player.velocity.y < 0 and stamina > 1.0 and (Input.is_key_pressed(KEY_SPACE) or touch_jump)
	if gliding:
		player.velocity.y = max(player.velocity.y - 6.0 * delta, -2.2)
		stamina = max(0.0, stamina - delta * 12.0)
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
			_burst(player.position + Vector3(0, 0.25, 0), Color(0.9, 0.88, 0.8), 14)
	else:
		coyote_t = max(0.0, coyote_t - delta)
	was_on_floor = player.is_on_floor()
	jump_buf_t = max(0.0, jump_buf_t - delta)
	if Input.is_key_pressed(KEY_SPACE) or touch_jump or (pads.size() > 0 and Input.is_joy_button_pressed(pads[0], JOY_BUTTON_A)):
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
		walk_phase += delta * hspeed * 1.55
		visual.position.y = abs(sin(walk_phase)) * 0.13 * clamp(hspeed / 7.0, 0.4, 1.3)
		visual.rotation.x = lerpf(visual.rotation.x, 0.16 if dash else 0.07, delta * 8.0)
		visual.rotation.z = sin(walk_phase) * 0.045
		dust_t -= delta
		if dash and dust_t <= 0:
			dust_t = 0.09
			_burst(player.position + Vector3(0, 0.2, 0), Color(0.92, 0.9, 0.82), 3)
	else:
		visual.position.y = lerpf(visual.position.y, 0.0, delta * 8.0)
		visual.rotation.x = lerpf(visual.rotation.x, 0.0, delta * 8.0)
		visual.rotation.z = lerpf(visual.rotation.z, 0.0, delta * 8.0)
	# Ver27: 手足の振り（歩行・滑空・泳ぎ・登攀・待機で姿勢が滑らかに変わる）
	var swing_amp: float = clamp(hspeed / 7.0, 0.0, 1.4) * 0.6 if player.is_on_floor() and hspeed > 0.5 else 0.0
	for lk in limb_parts:
		var lp: MeshInstance3D = limb_parts[lk]
		if not is_instance_valid(lp): continue
		var side := -1.0 if str(lk).contains("-1") else 1.0
		if lk.begins_with("arm"):
			var arm_target: float = sin(walk_phase) * swing_amp * side
			if gliding: arm_target = -0.9
			elif in_water: arm_target = sin(anim_t * 4.2) * 0.85 * side
			elif climbing: arm_target = -2.4 + sin(anim_t * 5.5) * 0.35 * side
			elif not player.is_on_floor(): arm_target = -0.55 + sin(anim_t * 3.0) * 0.12 * side
			lp.rotation.x = lerpf(lp.rotation.x, arm_target, clamp(delta * 10.0, 0.0, 1.0))
			var arm_z: float = side * (1.05 if gliding else 0.32)
			lp.rotation.z = lerpf(lp.rotation.z, arm_z, clamp(delta * 7.0, 0.0, 1.0))
		elif lk.begins_with("leg"):
			var leg_phase: float = walk_phase + (0.0 if side * (1.0 if str(lk).ends_with("1") and lk.contains("_") else -1.0) > 0.0 else PI)
			var leg_target: float = sin(leg_phase) * swing_amp * 0.9
			if gliding: leg_target = 0.35
			elif in_water: leg_target = sin(anim_t * 5.0) * 0.5 * side
			elif not player.is_on_floor(): leg_target = 0.28 * side
			lp.rotation.x = lerpf(lp.rotation.x, leg_target, clamp(delta * 10.0, 0.0, 1.0))
		elif lk.begins_with("scarf"):
			lp.rotation.z = lerpf(lp.rotation.z, side * -0.38 + sin(anim_t * 3.4 + side) * 0.07 - clamp(hspeed, 0.0, 14.0) * 0.016 * side, clamp(delta * 6.0, 0.0, 1.0))
			lp.rotation.x = lerpf(lp.rotation.x, clamp(hspeed, 0.0, 14.0) * 0.03, clamp(delta * 5.0, 0.0, 1.0))
		elif lk == "tail":
			lp.rotation.z = sin(anim_t * (7.0 if hspeed > 0.5 else 3.2)) * 0.45
		elif lk == "ur_orb":
			lp.position = Vector3(cos(anim_t * 2.4) * 0.85, 0.45 + sin(anim_t * 3.1) * 0.18, sin(anim_t * 2.4) * 0.85)
		elif lk == "ur_aura":
			var aura_s: float = 1.0 + sin(anim_t * 3.6) * 0.09
			lp.scale = Vector3(aura_s, 1.0, aura_s); lp.rotation.y += delta * 1.8
	land_squash = max(0.0, land_squash - delta * 3.2)
	visual.scale.y = (1.0 + sin(anim_t * 2.2) * 0.015) * (1.0 - land_squash * 0.28)
	visual.scale.x = 1.0 + land_squash * 0.18; visual.scale.z = 1.0 + land_squash * 0.18
	if swing_t > 0:
		swing_t -= delta
		var swp: float = (0.28 - max(swing_t, 0.0)) / 0.28
		visual.rotation.y = sin(swp * swp * (3.0 - 2.0 * swp) * PI) * -1.15
	else:
		visual.rotation.y = lerpf(visual.rotation.y, 0.0, delta * 14.0)
	cam_yaw = lerp_angle(cam_yaw, yaw, delta * 14.0)
	cam_pitch_s = lerpf(cam_pitch_s, pitch, delta * 14.0)
	var target := player.position + Vector3(0, 2.2, 0)
	if not cam_target_init: cam_target_s = target; cam_target_init = true
	cam_target_s = cam_target_s.lerp(target, clamp(delta * 12.0, 0.0, 1.0))
	var dist_target := 11.0 if gliding else (10.4 if dash else 9.0)
	cam_dist_s = lerpf(cam_dist_s, dist_target, clamp(delta * 3.5, 0.0, 1.0))
	var offset := Basis(Vector3.UP, cam_yaw) * Basis(Vector3.RIGHT, cam_pitch_s) * Vector3(0, 0, cam_dist_s)
	if not cam_init: cam_pos_s = cam_target_s + offset; cam_init = true
	cam_pos_s = cam_pos_s.lerp(cam_target_s + offset, clamp(delta * 10.0, 0.0, 1.0))
	cam.position = cam_pos_s
	if shake_t > 0:
		cam.position += Vector3(randf_range(-1,1), randf_range(-1,1), randf_range(-1,1)) * shake_t * shake_t * 0.5
	cam.look_at(cam_target_s)
