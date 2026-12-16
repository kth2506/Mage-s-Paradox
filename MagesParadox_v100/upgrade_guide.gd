extends RefCounted

const OPEN: = Rect2(307, 109, 210, 46)
const BACK: = Rect2(1030, 24, 210, 48)
const DEFAULT_ORDER: = Rect2(45, 25, 200, 45)
const HINTS: = [
	"최대 체력과 출발 체력이 함께 증가", "모든 시작 주문의 타격 강화", "자동 주문을 더 자주 시전", "피격 시 받는 피해 경감",
	"첫 레벨업을 앞당기는 경험치 보너스", "멀리 있는 경험치 보석까지 회수", "치명타가 발생할 기회 증가", "치명타 한 번의 피해 증가",
	"회전·장판 주문의 공격 반경 확대", "투사체가 먼 적에게 더 빨리 도달", "투사체 시전 시 한 발 추가 확률", "투사체가 적을 뚫고 다음 적 타격",
	"전투 중 잃은 체력을 서서히 회복", "피해를 줄 때 흡혈 한도 내 회복", "피격 순간 일정 확률로 피해 회피", "내게 걸린 상태이상 시간 단축",
	"포탈로 새 방에 들어갈 때 다시 충전", "한 판에 한 번 쓰러진 뒤 부활", "전투에서 획득하는 골드 증가", "등반 정산 시 받는 파편 증가",
	"레벨업에서 희귀 강화 등장 확률 증가", "레벨업 선택지를 다시 뽑을 기회", "희귀 강화 확률을 한 단계로 크게 높임", "첫 슬롯과 새로 배우는 주문 레벨 상승",
	"편성한 모든 화염 주문에 적용", "편성한 모든 냉기 주문에 적용", "편성한 모든 번개 주문에 적용", "편성한 모든 독 주문에 적용",
	"합성한 궁극기의 피해 증가", "사용한 궁극기가 더 빨리 준비됨", "궁극기가 닿는 범위 확대", "궁극기로 건 상태이상 연장",
	"이동 속도 증가로 위험 지대 탈출", "전투 상점의 물품 가격 절약", "휴식 선택 시 체력 회복량 증가", "정예 적에게 주문 피해 증가",
	"주문 교체 비용 감소", "재구성할 때 레벨과 숙련도 보존", "편성한 모든 빛 주문에 적용", "편성한 모든 어둠 주문에 적용"]
const BUILDS: = [
	["처음 시작할 때", 23, 16, 1], ["첫 보스 생존", 0, 3, 17], ["빠른 성장", 4, 5, 21], ["회피 기동", 32, 14, 15],
	["연속 사격", 2, 10, 9], ["관통 사격", 11, 9, 1], ["치명타 사격", 6, 7, 10], ["근접 회전", 8, 3, 12],
	["장판 사냥", 8, 32, 2], ["상점 순환", 18, 33, 36], ["희귀 강화", 20, 22, 21], ["재구성 연구", 23, 36, 37],
	["궁극기 연사", 28, 29, 30], ["광역 제어", 30, 31, 29], ["화염 집중", 24, 1, 6], ["냉기 집중", 25, 8, 2],
	["번개 집중", 26, 6, 7], ["독 집중", 27, 2, 8], ["빛 집중", 38, 2, 1], ["어둠 집중", 39, 1, 35]]

const NEXT: = [
	[0, 32, 17], [16, 14, 12], [20, 23, 22], [3, 16, 0],
	[11, 1, 6], [10, 2, 35], [11, 1, 2], [16, 32, 0],
	[35, 1, 6], [19, 4, 37], [23, 4, 19], [33, 18, 4],
	[31, 35, 1], [28, 32, 16], [7, 2, 35], [30, 31, 32],
	[35, 2, 10], [1, 35, 32], [16, 12, 14], [32, 8, 16]]
const STYLE: = [
	"첫 주문을 더 높은 레벨로 시작하고 방마다 보호막을 받아요", "최대 체력을 늘리고 받는 피해를 줄여요", "경험치를 더 얻고 레벨업 카드를 다시 뽑아요", "더 빨리 움직이고 느려지는 시간을 줄여요",
	"더 자주 쏘고 한 번에 더 많이 쏴요", "한 발로 뒤에 있는 적까지 맞혀요", "치명타가 더 자주, 더 세게 터져요", "주변 적을 때리며 체력을 회복해요",
	"더 넓은 바닥을 더 자주 공격해요", "골드를 더 벌고 상점에서 싸게 사요", "희귀 카드가 나올 확률을 높여요", "주문을 바꿀 때 골드와 레벨을 아껴요",
	"궁극기를 더 자주, 더 넓게 써요", "궁극기로 더 많은 적을 오래 묶어 둬요", "화염 공격과 치명타를 강화해요", "더 넓은 범위의 적을 얼려요",
	"번개를 더 자주 쏴요", "빠르게 움직이며 독을 퍼뜨려요", "빛 주문을 강화하고 보호막을 받아요", "어둠 주문으로 정예 적에게 더 큰 피해를 줘요"]
const GROUPS: = [[0, 1, 2, 3], [4, 5, 6, 7, 8], [9, 10, 11, 12, 13], [14, 15, 16, 17, 18, 19]]
var group: = 0
var selected: = -1

func path_ids(index: int) -> Array:
	return BUILDS[index].slice(1) + NEXT[index]

func priority(g, index: int) -> Array:
	var path: = path_ids(index)
	var order: = []
	for done in [false, true]:
		for id in path:
			if (g.rank46(id) >= g.META_CAP[id]) == done: order.append(id)
	return order

func arrange(g, index: int):
	selected = index
	var order: Array = []
	if index >= 0: order = priority(g, index)
	g.sanctuary.category = 0
	g.sanctuary.cheap = false
	g.menu_notice = ""
	for id in g.ELEMENT_RANK_IDS:
		if not order.has(id): order.append(id)
	for id in range(g.META_NAMES.size()):
		if not order.has(id): order.append(id)
	g.meta_catalog_order = order
	g.meta_top_row = 0
	g.catalog_grab_offset = -1
	g.state = "meta"

func tab(i: int) -> Rect2:
	return Rect2(148 + i * 249, 99, 235, 49)

func box(i: int) -> Rect2:
	var pos: int = GROUPS[group].find(i)
	return Rect2(144 + pos % 2 * 504, 182 + floori(pos / 2.0) * 134, 488, 118)

func draw(g):
	g.draw_menu_backdrop()
	g.MoonUI.heading(g, 62, "추천 강화")
	g.cute_button(DEFAULT_ORDER, "전체 목록")
	g.cute_button(BACK, "Back" if g.options84.english else "돌아가기", true)
	for i in GROUPS.size():
		g.sanctuary.chip(g, tab(i), ["처음이라면", "공격 방식", "성장과 궁극기", "속성별"][i], group == i)
	for i in GROUPS[group]:
		var r: = box(i)
		var hot: = r.has_point(g.ui_cursor.position)

		var path: = priority(g, i)
		var id: int = path[0]
		var el: int = g.ELEMENT_RANK_IDS.find(id)
		var ink: Color = g.COLORS[el] if el >= 0 else Color("aaf5e6")
		g.cute_panel(r, Color("323d61") if hot or selected == i else Color("28213e"), ink if hot or selected == i else Color("655481"), 18, 2)
		var p: = r.position + Vector2(37, 34)
		if el >= 0: g.draw_skill_icon(p, el, "", 43)
		else: g.title_menu.icon(g, p, g.UPGRADE_PIXEL_ICONS, g.UPGRADE_ICON_KEYS.find(g.META_ICONS[id]), 42)
		g.label_fit(r.position + Vector2(72, 41), BUILDS[i][0], 166, 21, ink)
		var done: = 0
		var total: = 0
		for item in path:
			done += g.rank46(item)
			total += g.META_CAP[item]
		var detail: String = "모두 완료" if done == total else g.META_NAMES[id]
		if done < total:
			g.draw_currency_value(Rect2(r.position + Vector2(397, 18), Vector2(82, 34)), g.Currency.SHARD, str(g.meta_price(id)), 16, g.MOON_TEXT)
		g.label_fit(r.position + Vector2(245, 40), detail, 154, 16, Color("93e6d7") if done == total or g.meta.shards >= g.meta_price(id) else Color("dbc9e8"))
		g.sanctuary.meter(g, Rect2(r.position + Vector2(23, 98), Vector2(440, 6)), float(done) / total, ink)
		g.label_fit(r.position + Vector2(24, 79), STYLE[i], 443, 17, Color("eceafa"))
	g.centered(626, "고른 주제에 맞는 강화 6개를 맨 위에 보여줘요", 19, Color("c4d5ef"))
	g.centered(661, "추천을 골라도 파편은 쓰지 않아요", 17, Color("97e6d8"))

func handle(g, event) -> bool:
	var click: bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	var point: Vector2 = g.make_input_local(event).position if click else Vector2.ZERO
	if g.state == "meta" and click and OPEN.has_point(point):
		g.state = "upgrade_guides"
		group = 0
		for i in GROUPS.size():
			if selected in GROUPS[i]: group = i
		return true
	if g.state != "upgrade_guides": return false
	if (click and BACK.has_point(point)) or (event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE): g.state = "meta"
	elif click:
		if DEFAULT_ORDER.has_point(point): arrange(g, -1)
		for i in GROUPS.size():
			if tab(i).has_point(point):
				group = i
				return true
		for i in GROUPS[group]:
			if box(i).has_point(point): arrange(g, i);break
	return true
