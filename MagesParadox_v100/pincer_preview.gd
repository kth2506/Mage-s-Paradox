extends RefCounted


var mage: = preload("res://mage_stride.gd").new()
var start: = -1.0

func toggle(g):
	start = g.anim_time if start < 0 else -1.0

func draw(g, sky: Rect2):
	var t: = fposmod(g.anim_time - start, 4.4)
	var cross: = smoothstep(2.34, 2.86, t)
	var appear: = smoothstep(0.74, 1.08, t)
	var fade: = 1.0 - smoothstep(4.04, 4.4, t)
	var contact: = 1.0 - smoothstep(0, 0.39, absf(t - 2.6))
	var center: = sky.get_center() + Vector2(0, 31)
	var left: = center - Vector2(116, 0)
	var right: = center + Vector2(116, 0)
	var player: = left.lerp(right, cross)
	var twin: = right.lerp(left, cross)
	var gold: = Color("ffe0a1")
	var mint: = Color("94ffe5")
	var en: bool = g.options84.english
	var line: = "Floor 6+  ·  Break the seal" if en else "6층부터  ·  봉인이 풀리면"
	var key: = ""
	if t >= 0.83 and t < 1.75:
		line = "Place your clone behind the boss" if en else "보스 뒤에 분신 놓기"
		key = "Q"
	elif t >= 1.75 and t < 2.62:
		line = "Swap through the boss" if en else "보스를 사이에 두고 교대"
		key = "R"
	elif t >= 2.62:
		line = "Twin strike!" if en else "협공 성공!"
	g.text_center_fit(sky.get_center() - Vector2(0, 81), line, 333, 19, mint if t > 2.62 else gold)
	for p in [left, center, right]:
		g.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(39, 8), Vector2(78, 21)), false, Color("18132ea0"))
	if appear > 0:
		var a: = left - Vector2(0, 21)
		var b: = right - Vector2(0, 21)
		if t < 2.34: g.draw_dashed_line(a, b, Color(mint, appear * 0.8), 2.5, 8)
		elif t < 3.14:
			g.draw_line(a, b, Color("ba90ff", contact * 0.75), 10)
			g.draw_line(a, b, Color(mint, contact), 3)
	var boss: = center - Vector2(0, 39 + contact * 12)
	g.draw_texture_rect(g.moon_guardians.texture(1, 2), Rect2(boss - Vector2(46, 46), Vector2(92, 92)), false, Color(1, 1 - contact * 0.27, 1 - contact * 0.27))
	mage.draw(g, player, 0.175, Color.WHITE, mage.IDLE, cross >= 0.5)
	if appear > 0:
		g.draw_texture_rect(g.GLOW_ART, Rect2(twin - Vector2(56, 86), Vector2(112, 112)), false, Color(mint, 0.5 * appear * fade))
		mage.draw(g, twin - Vector2(0, 18 * (1 - appear)), 0.175, Color(0.53, 1.35, 1.6, 0.8 * appear * fade), mage.IDLE, cross < 0.5)
	if contact > 0:
		for j in 8:
			var dir: = Vector2.from_angle(j * TAU / 8 + 0.25)
			g.draw_line(boss + dir * (22 + 24 * (1 - contact)), boss + dir * 55, Color(gold, contact), 4)
		g.MoonUI.glint(g, boss, roundi(24 * contact), Color(gold, contact))
	if key != "" and not g.touch.enabled:
		var box: = Rect2(center + Vector2(-24, 19), Vector2(48, 38))
		g.cute_panel(box, mint if key == "Q" else gold, Color("151328"), 10, 2)
		g.text_center_fit(box.get_center() + Vector2(0, 7), key, 38, 22, Color("251930"))
