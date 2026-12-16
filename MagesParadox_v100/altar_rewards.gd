extends RefCounted

const LIMIT: = 12.0
const VOUCHER_CAP: = 2
const SURPLUS_GOLD: = 5
var time_left: = 0.0
var crossed: = false
var vouchers: = 0
var used_vouchers: = 0
var extra_echo: = false
var stored_seconds: = 0.0

func reset_encounter():
	time_left = 0
	crossed = false

func restart():
	reset_encounter()
	vouchers = 0
	used_vouchers = 0
	extra_echo = false
	stored_seconds = 0

func reward_label(g) -> String:
	if vouchers < VOUCHER_CAP: return "Free shop refresh +1" if g.options84.english else "상점 무료 교체권 +1"
	return "+%d G" % floori(g.gold_fraction + g.gold_reward(SURPLUS_GOLD))

func grant(g) -> String:
	var label: = reward_label(g)
	if vouchers < VOUCHER_CAP: vouchers += 1
	else: g.gain_gold(SURPLUS_GOLD)
	return label

func pass_target(g):
	if crossed or g.active_encounter_index < 0 or g.challenge_wave != 0: return
	crossed = true
	g.sfx("snap")
	g.announce83(("On clear · " if g.options84.english else "관통 성공 · 처치하면 ") + reward_label(g))

func second_wave(g):
	time_left = LIMIT
	g.fill_echo()
	g.double_recharge = 0
	g.sfx("rise")
	g.announce83("분신 완충 · 12초 안에 격파")

func charge(g, twice: bool):
	g.fill_echo()
	g.double_recharge = 0
	if twice: extra_echo = true

func after_burst(g):
	if not extra_echo: return
	extra_echo = false
	g.fill_echo()
	g.double_recharge = 0

func shorten(g, seconds: float) -> String:
	var applied: = minf(seconds, g.ult_cooldown)
	g.ult_cooldown -= applied
	stored_seconds += seconds - applied
	if stored_seconds > 0.01: return "궁극기 단축 · %.1f초 이월" % stored_seconds
	return "궁극기 대기 −%d초" % roundi(applied)

func spend_time(g):
	var applied: = minf(stored_seconds, g.ult_cooldown)
	stored_seconds -= applied
	g.ult_cooldown -= applied

func target_mark(g, e: Dictionary, height: float):
	var color: = Color("ff9962") if g.challenge_wave else (Color("92ffd2") if crossed else Color("ffdf85"))
	var p: = Vector2(0, - height - 12 + 2 * sin(g.anim_time * 5))
	for size in [10, 7, 3]:
		var h: Vector2 = Vector2.RIGHT * size
		var v: Vector2 = Vector2.DOWN * size
		g.draw_target.draw_colored_polygon(PackedVector2Array([p - h, p - v, p + h, p + v]), color if size == 7 else Color("19172d"))

func hud(g):
	var challenge: bool = g.challenge_wave > 0
	var title: String = "도전 %d/2" % g.challenge_wave if challenge else g.map_event().name
	var tint: = Color("ffb779") if challenge else Color("93eedb")
	var detail: = ("관통 성공 · " if crossed else "R 관통 · ") + reward_label(g)
	if g.options84.english: detail = ("Clear · " if crossed else "R · ") + reward_label(g)
	if challenge:
		detail = "격파 시 분신 완충" if g.challenge_wave == 1 else ("연속 방출  %.1f초" % time_left if time_left > 0 else "기본 보상 유지")
	var box: = Rect2(16, 186, 204, 65)
	g.cute_panel(box, Color("191b35", 0.95), tint, 14, 1)
	g.label_fit(Vector2(29, 210), title, 120, 15, Color("fff2ce"))
	g.text_center_fit(Vector2(180, 210), "%d 남음" % g.event_remaining, 64, 14, tint)
	g.label_fit(Vector2(29, 233), detail, 180, 14, tint)
	if g.challenge_wave == 2:
		g.draw_hud_resource(Rect2(30, 240, 175, 4), time_left / LIMIT, tint)
