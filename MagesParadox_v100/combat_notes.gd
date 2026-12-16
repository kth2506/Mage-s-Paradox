extends RefCounted

func number(value: float) -> String:
	return str(roundi(value)) if is_equal_approx(value, roundf(value)) else String.num(value, 2)

func change(label: String, a: float, b: float, unit: = "") -> String:
	return "%s  %s → %s%s" % [label, number(a), number(b), unit]

func general(g, kind: String) -> String:
	var n: int = g.run_upgrade_level(kind)
	match kind:
		"wind": return change("기본 이동", 245 * g.speed_mult, 245 * (g.speed_mult + 0.03), "/초")
		"fortune":
			var rate: float = g.run_difficulty * (1 + 0.05 * g.rank46(18) + g.shop_gold_bonus + g.rate(29))
			return change("골드 획득", 100 * rate, 100 * rate + 6 * g.run_difficulty, "%")
		"precision": return change("치명타 피해", 100 * g.critical_multiplier(), 100 * g.critical_multiplier() + 8, "%")
		"shell": return change("피해 감소", 100 * g.armor_reduction(g.armor), 100 * g.armor_reduction(g.armor + 10), "%")
		"hourglass":
			var id: int = g.ultimate_kind(g.spells)
			if id < 0: return change("궁극기 대기 감소", 2 * n, 2 * n + 2, "%")
			var now: float = g.ultimate_cooldown_duration(id)
			return change(g.ULT_NAMES[id], now, now * (1 - 0.02 * (n + 1)) / (1 - 0.02 * n), "초")
		"resonance": return change("분신 메아리 배율", 100 + 10 * n, 110 + 10 * n, "%")
		"study": return change("경험치 획득", 100 * g.xp_gain_multiplier(), 100 * g.xp_gain_multiplier() + 15 * g.run_difficulty, "%")
		"strength": return change("공격 배율", 100 * g.effective_damage85(), 100 * g.effective_damage85(g.damage_mult + 0.12), "%")
		"guard": return change("최대 체력", g.max_hp, g.max_hp + 15) + "\n방어력 +5" + ("" if g.no_heal else "  ·  체력 +15")
		"magnet": return change("전리품 획득 반경", g.xp_pickup_range(), g.xp_pickup_range() + 45)
		"threat": return change("적 체력", 100 + 15 * n, 115 + 15 * n, "%") + "\n" + change("받는 피해", 100 + 10 * n, 110 + 10 * n, "%") + "\n" + change("경험치", 100 * g.xp_gain_multiplier(), 100 * g.xp_gain_multiplier() + 35 * g.run_difficulty, "%")
		"horde":
			var step: int = g.HORDE_PERCENT_PER_LEVEL
			return change("웨이브 적 수", 100 + n * step, 100 + (n + 1) * step, "%") + "\n" + change("경험치", 100 * g.xp_gain_multiplier(), 100 * g.xp_gain_multiplier() + 20 * g.run_difficulty, "%") + ("\n마지막 증원은 빠른 약체 무리" if n + 1 == g.RUN_UPGRADE_CAP else "")
	return ""

func support(g, spell: Dictionary, feature: String) -> String:
	match feature:
		"focus":
			var base: float = g.spell_damage(spell) * g.spell_hit_factor(spell.shape)
			return change("타격 피해", base, 1.18 * base)
		"wide":
			var after: = spell.duplicate(true)
			g.add_trait(after, "modifier", "wide")
			return change("공격 반경", g.spell_radius(spell), g.spell_radius(after))
		"critical": return "치명타 시 반경 58 폭발\n주변에 타격 피해의 35%"
		"kill": return "처치 시 반경 58 폭발\n주변에 타격 피해의 35%"
		"Blast": return "처치 시 반경 65 폭발\n주변에 타격 피해의 30%"
		"Chain": return "반경 100 안의 적 최대 2명\n타격 피해의 24% 전이"
		"Leech": return "피해의 %.1f%% 흡혈\n전체 회복 한도 초당 %.1f" % [100 * g.LEECH_RATIO, g.LEECH_HP_PER_SECOND]
	return ""

func preview(g, card: Dictionary) -> String:
	if g.run_upgrade_level(card.kind) >= 0: return general(g, card.kind)
	if card.kind in g.SUPPORT_TYPES:
		return support(g, g.spells[card.slot], card.value) + "\n보조  %d / %d" % [g.support_training[card.slot] + 1, g.SUPPORT_CAP]
	if card.kind in ["power", "geometry"]:
		var spell: Dictionary = g.spells[card.slot]
		var power: bool = card.kind == "power"
		var after: = spell.duplicate()
		after.power = mini(g.SPELL_POWER_CAP, spell.power + (card.value if power else 1))
		var gain: int = after.power - spell.power
		if not power:
			after[card.value] = int(spell.get(card.value, 0)) + 1
			if gain == 0: return str(card.desc).replace(" · ", "\n")

		var factor: float = g.spell_hit_factor(spell.shape)
		var hit: = "타격 피해 %.1f → %.1f" % [g.spell_damage(spell) * factor, g.spell_damage(spell, gain, int(power)) * factor]
		var stat: = ""
		if not power:
			stat = str(card.desc).get_slice(" · ", 0)
		elif not g.choices.any( func(other): return other.kind == "geometry" and other.slot == card.slot) and (spell.shape != "Bolt" or g.bolt_count(after) == g.bolt_count(spell)):
			stat = str(card.desc).get_slice(" · ", 1)
		elif spell.shape == "Bolt":
			stat = "한 번에 %d발 → %d발" % [g.bolt_count(spell), g.bolt_count(after)]
		else:
			stat = change("공격 반경", g.spell_radius(spell), g.spell_radius(after))
		if not power and spell.shape == "Bolt" and card.value != "shot_bonus" and g.bolt_count(after) > g.bolt_count(spell):
			stat += " · +1발"
		return stat + "\n" + hit
	return str(card.desc).replace(" · ", "\n") if not str(card.desc).contains("\n") else card.desc

func recipe_hint(g, id: int) -> String:
	var slots: = [0, 0, 0, 0, 0, 0]
	for sp in g.spells: slots[sp.element] += 1
	var counts: Array = g.mastery(g.spells)
	var shape: Array = g.recipe_shape(id)
	var gaps: = PackedStringArray()
	for i in range(shape.size()):
		var el: int = g.ULT_RECIPES[id][i]
		var need: int = shape[i] - slots[el]
		if need > 0: gaps.append("%s ×%d" % [g.ko(g.ELEMENTS[el]), need])
	if not gaps.is_empty(): return "필요 슬롯   " + "  ".join(gaps)
	for i in range(shape.size()):
		var el: int = g.ULT_RECIPES[id][i]
		var need: int = g.mastery_need(shape[i]) - counts[el]
		if need > 0: gaps.append("%s +%d" % [g.ko(g.ELEMENTS[el]), need])
	if not gaps.is_empty(): return "숙련도   " + "  ".join(gaps)
	return "장착 가능" if id in g.fused_ults else "제단에서 합성 가능"


func brief(g, card: Dictionary) -> String:
	match card.kind:
		"geometry":
			return str(card.desc).get_slice(" · ", 0)
		"power":
			return preview(g, card).get_slice("\n", 1)
		"unlock":
			var en: bool = g.options84.english
			if card.shape == "Bolt": return "Fire at the nearest foe" if en else "가까운 적에게 발사"
			if card.shape == "Orbit": return "Hit enemies around you" if en else "내 주변의 적을 한 번에 공격"
			if card.value == 5: return "Blast the farthest foe" if en else "가장 먼 적 주변에서 폭발"
			return "Blast the nearest foe" if en else "가까운 적 주변에서 폭발"
		"trigger": return "치명타를 주면 폭발" if card.value == "critical" else "적을 처치하면 폭발"
		"effect":
			match card.value:
				"Blast": return "처치한 적이 폭발"
				"Chain": return "주변 적 2명에게 피해"
				"Leech": return "피해의 %.1f%% 회복 · 초당 최대 %.1f" % [100 * g.LEECH_RATIO, g.LEECH_HP_PER_SECOND]
		"guard": return "최대 체력 +15 · 방어력 +5" + ("" if g.no_heal else "\n체력 15 회복")
		"threat": return "경험치 +35%p\n적 체력 +15%p · 받는 피해 +10%p"
		"horde": return "경험치 +20%%p · 적 수 +%d%%p" % g.HORDE_PERCENT_PER_LEVEL
	return str(card.desc)
