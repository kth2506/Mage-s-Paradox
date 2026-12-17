extends Node2D

const UltimateWave: = preload("res://ultimate_wave.gd")
const CombatHUD: = preload("res://combat_hud.gd")
const MoonUI: = preload("res://moon_ui.gd")

const SETTINGS84 = "user://display_settings_v84.cfg"
const RES84 = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]
const DEFAULT_OPTIONS84: = {"vibration": true, "battery": false, "mobile_720p": true, "english": false, "resolution": 2, "mode": 0, "master": 100, "music": 80, "sfx": 80, "repeat_sfx": 80, "particles": 1, "skill_fx": true, "spell_opacity": 100, "fog": true, "glow": true, "hitstop": true, "numbers": true, "tutorial": true, "hints": true, "shake": true}
var options84: Dictionary = DEFAULT_OPTIONS84.duplicate()
var settings_return84: String = "pause"
var settings_tab84: int = 0
var settings_focus842: int = 0
var display_pending842: bool = false
var applied_display842: Vector2i = Vector2i(2, 0)
var settings_notice84: String = ""
var settings_clock84: float = 0.0
const W = 1280.0
const H = 720.0
const SAVE = "user://paradox_v08.json"
const META_SAVE = "user://paradox_profile_v2.json"
var climb_save: = preload("res://climb_save.gd").new()
const META_NAMES = ["생명력", "마력 증폭", "마법 가속", "강철 피부", "깨달음", "마력 흡수", "치명적 주문", "파괴의 의지", "마력 확산", "마력 가속", "다중 영창", "관통의 지혜", "재생의 축복", "영혼 흡수", "그림자 걸음", "불굴의 의지", "마력 보호막", "죽음의 저항", "황금의 손", "기억 수집가", "행운의 별", "현자의 선택", "금단의 선택", "마도서 연구", "화염의 이해", "냉기의 이해", "번개의 이해", "맹독의 이해", "초월의 힘", "금단의 영창", "심연의 공명", "마력 응축", "바람의 축복", "상인의 신뢰", "안식의 축복", "정예 사냥꾼", "연금술사의 지혜", "완전한 계승", "별빛 렌즈", "밤의 잉크"]
const META_BONUSES: = [
	["체력", 5.0, ""],
	["공격", 4.0, "%"],
	["시전", 3.0, "%"],
	["방어", 2.7, ""],
	["경험치", 4.0, "%"],
	["흡수 반경", 10.0, ""],
	["치명타 확률", 2.0, "%"],
	["치명타 피해", 5, "%"],
	["공격 범위", 4.0, "%"],
	["투사체 속도", 6.0, "%"],
	["추가 투사체 확률", 2.4, "%"],
	["추가 관통", 1.0, ""],
	["초당 회복", 0.2, " HP"],
	["피해 흡혈", 0.1, "%"],
	["회피 확률", 2.0, "%"],
	["상태이상 지속시간", -6.0, "%"],
	["방마다 보호막", 4.0, ""],
	["여정당 부활", 1.0, "회"],
	["골드 획득", 5.0, "%"],
	["파편 획득", 4.0, "%"],
	["희귀 강화 확률", 5.0, "%"],
	["강화 새로고침", 1.0, "회"],
	["희귀 강화 확률", 15.0, "%"],
	["첫 슬롯·새 주문 레벨", 1.0, ""],
	["화염 피해", 4.0, "%"],
	["냉기 피해", 4.0, "%"],
	["번개 피해", 4.0, "%"],
	["독 피해", 4.0, "%"],
	["궁극기 피해", 3, "%"],
	["궁극기 쿨타임", -2.4, "%"],
	["궁극기 범위", 4.0, "%"],
	["궁극기 상태이상 지속", 4.0, "%"],
	["이동", 2.4, "%"],
	["상점 가격", -4.0, "%"],
	["휴식 회복", 6.0, "%"],
	["정예 피해", 4.0, "%"],
	["재구성 비용", -5.0, "%"],
	["재구성 계승률", 5.0, "%"],
	["빛 주문 피해", 4.0, "%"],
	["어둠 주문 피해", 4.0, "%"]
]
const META_CAP = [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 2, 5, 5, 5, 5, 5, 1, 5, 5, 5, 3, 1, 1, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5]
const START_NAMES = ["화염탄", "냉기 고리", "독성 장판", "번개 창", "별빛 화살", "그믐 우물"]
const START_SHAPES = ["Bolt", "Orbit", "Field", "Bolt", "Bolt", "Field"]
const START_ELEMENTS = [0, 1, 3, 2, 4, 5]
const ATTACK_TYPES: = ["Bolt", "Orbit", "Field"]
const ATTACK_LABELS: = ["투사체", "회전", "장판"]
const START_KIT_PRICE: = 300
const SCORE_PER_SEAL: = 50
const START_KIT_BUTTON: = Rect2(380, 429, 520, 76)
const PERK_NAMES = ["지옥의 계승자", "영원의 겨울", "폭풍의 사도", "역병의 군주", "원소술사", "순혈 마법사", "금단의 지식", "원소의 조화", "전장의 마법사", "광기의 영창", "파멸의 주문", "연쇄의 저주", "피의 계약", "거인의 마력", "암살자의 본능", "금단의 폭주", "불멸의 영혼", "수호자의 맹세", "그림자 방랑자", "고대의 보호", "천재 마법사", "부유한 여행자", "운명의 총아", "금서의 발견", "유리 대포", "피의 마법사", "심연의 거래", "죽음의 유혹", "시간의 역행", "탐욕의 저주", "고독한 현자", "역설의 계약", "운명의 재작성", "금단의 연금술사", "새벽의 전령", "밤의 계승자"]
var forge: = preload("res://legacy_forge.gd").new()
var active_legacy_ranks: = {}

func bonus(i: int) -> int:
	return forge.value(i, int(active_legacy_ranks.get(str(i), 0))) if perk(i) else 0

func rate(i: int) -> float:
	return bonus(i) * 0.01
const PERK_COST = [2, 2, 2, 2, 3, 2, 3, 2, 1, 1, 2, 2, 2, 2, 2, 3, 3, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 2, 2, 2]
var meta_top_row: = 0
var perk_top_row: = 0
var catalog_grab_offset: = -1.0
const WORDMARK: = preload("res://art/reboot100/mage-wordmark.png")
const META_ICONS: = ["guard", "power", "haste", "guard", "study", "magnet", "critical", "blast", "wide", "bolt", "shots", "pierce", "guard", "leech", "haste", "guard", "guard", "leech", "magnet", "study", "focus", "study", "threat", "mastery", "blast", "orbit", "chain", "field", "power", "shots", "chain", "focus", "haste", "magnet", "leech", "kill", "study", "mastery", "focus", "leech"]
const PERK_ICONS: = ["blast", "orbit", "chain", "field", "mastery", "focus", "study", "mastery", "bolt", "haste", "blast", "chain", "leech", "guard", "critical", "haste", "leech", "guard", "guard", "guard", "study", "magnet", "study", "power", "leech", "threat", "threat", "haste", "magnet", "focus", "chain", "mastery", "study", "mastery", "focus", "orbit"]
var active_perks: Array = []
var shield_hp = 0.0
var revives = 0
var rerolls = 0
var status_slow = 0.0
var status_burn = 0.0
var status_poison = 0.0
var gold_fraction = 0.0
var xp_fraction = 0.0
var run_xp_bonus: = 0.0
var threat_stacks: = 0
var horde_stacks: = 0
var stat_upgrade_levels: = {}
const RUN_UPGRADE_CAP: = 10
const HORDE_PERCENT_PER_LEVEL: = 20
var pickup_bonus: = 0.0
var reforge_cache: Dictionary = {}
var run_slot_cap = 4

var first_climb: = preload("res://first_climb.gd").new()
var skins := preload("res://skin_shop.gd").new()
var memory_lord := preload("res://memory_lord.gd").new()
var clone_stats = preload("res://clone_stats.gd").new()
var apprentice := preload("res://apprentice.gd").new()
var meta: Dictionary = {"pal_levels": {}, "staff_rank": 0, "apprentice_pages": 0, "heard_signals": {}, "restored_days": {}, "viewed_homecomings": [], "clone_goal": "", "clone_stats": {}, "lord": {}, "lord_paid": false, "skins": [0], "skin": 0, "lessons": {}, "seen_cues": {}, "legacy_ranks": {}, "legacy_capacity": 0, "checkpoint": "", "royal_claims": {}, "high_best": [0, 0], "sky_crowned": false, "ink_crowned": false, "dream_best": 0, "counter_casts": {}, "counter_wins": {}, "counter_margin": {}, "counter_target": 0, "counter_patterns": {}, "charm_target": -1, "mission_claims": {}, "mission_bests": {}, "shop_pins": [], "spire_unlocked": false, "spire_best": 0, "dream_crowned": false, "tower_crowned": false, "archipelago_unlocked": false, "archipelago_best": 0, "climb_stamps": {}, "climb_pin": "", "climb_trail": -1, "climb_pal": -1, "seen_pals": 0, "seal_lesson_complete": false, "form_bests": {}, "reaction_bests": {}, "favorite_kit": {}, "climb_percent": 100, "twin_strikes": 0, "retired_stamps": 0, "mirror_medals": [], "mirror_charm": -1, "mirror_drills": {}, "mirror_unlocks": [], "endless_journal": [], "story_seen": [], "perks46": [], "equipped46": [], "migration46": false, "wins": 0, "hard_wins": 0, "used_ults": [], "highest_spell": 0, "low_hp_win": false, "four_element_win": false, "paradox_win": false, "shards": 0, "cores": 0, "ranks": [0, 0, 0, 0, 0, 0], "unlocked": [true, false, false, false], "start": 0, "perks": [true, false, false, false], "perk": 0, "best": 0, "runs": 0, "history": [], "endings": [], "endless_best_round": 0, "endless_best_score": 0, "endless_best_floor": 0, "sanctuary_gold": 0, "starter_kit_unlocked": false, "starter_kit_active": false, "starter_selection": [], "solo_attack_type": "", "kit_attack_types": ["", "", "", ""]}
var echo_record: Dictionary = {}
var contracts: Array = []
var archive_index = 0
var echo_cursor = 0
var replay_id = -1
var echo_sources: Array = []
var echo_hazards: Array = []
var hazard_clock = 0.0
var cast_fx: Array = []
const CAST_POSE_DURATION: = 0.34
const MAGE_VISUAL_SCALE: = 0.86
const MageStride: = preload("res://mage_stride.gd")
const MOON_MAGE: = MageStride.SHEET
const MAGE_REGIONS: = MageStride.REGIONS
const MAGE_FEET: = MageStride.FEET
const MAGE_ORBS: = [Vector2(408, 267), Vector2(925, 277), Vector2(1398, 213), Vector2(2082, 292)]
const MAGE_CAST_POSES: = [0, 2, 3, 3, 0]
const MAGE_ART_SCALE: = 0.177
var spell_visuals: Array = []
var pure_surge: = preload("res://pure_surge.gd").new()
var traits: = preload("res://element_traits.gd").new()
var bloom: = preload("res://spell_bloom.gd").new()
var clear_banner = 0.0
const ULT_NAMES = ["지옥의 심판", "절대영도", "열역학적 붕괴", "천벌", "광휘 폭주", "영겁의 폭풍", "천지의 격변", "죽음의 정원", "역병의 불길", "그림자 범람", "멸망의 연금술", "재앙의 전류", "악신의 심판", "영혼의 침식", "마법사의 역설", "새벽 종소리", "밤의 소용돌이", "쌍성 공명"]
const ULT_CD = [15.0, 15.0, 18.0, 15.0, 30.0, 30.0, 40.0, 15.0, 30.0, 30.0, 40.0, 18.0, 40.0, 40.0, 25.0, 16.0, 16.0, 20.0]
const ULT_ELEMENTS = [0, 1, 0, 2, 0, 1, 0, 3, 0, 1, 0, 2, 0, 1, 0, 4, 5, 5]
var ult_cooldown = 0.0
var ult_fx = 0.0
var ult_traits: = preload("res://ultimate_traits.gd").new()
var ult_last = -1
var ult_history: Array = []
var echo_ult_timer = 12.0
var echo_ult_warning = 0.0
var echo_ult_pos = Vector2.ZERO
var echo_ult_kind = -1
var bosses_killed = 0
var rooms_cleared = 0
const RESULT_STATS: = Rect2(183, 484, 235, 62)
const RESULT_KIT: = Rect2(862, 484, 235, 62)
const RESULT_CHEST: = RESULT_KIT
const RESULT_EDIT: = Rect2(646, 624, 194, 47)
const RESULT_LOG: = Rect2(440, 624, 194, 47)
const RESULT_SCORE: = Rect2(915, 348, 162, 38)
var stats_return: = "pause"
var show_score_parts: = false
var previous_best_score: = 0
var run_score = 0
var earned_shards = 0
var earned_cores = 0
var settled = false
var retired: = false
var menu_notice = ""
var gold = 0
var earned_seals: = 0
var max_hp = 100.0
var damage_mult = 1.0
var haste = 1.0
var speed_mult = 1.0
var enemy_mult = 1.0
var no_heal = false
var armor = 0.0
var crit_chance = 0.08
var relics: Array = []
var offer: Array = []
var services: Array = []
var pending_door = -1
var shop_stock: Array[Dictionary] = []
var shop_purchases: = 0
var held_product: = -1
var bought_counts: = {}
var spell_hits_damage: = {}
var double_damage: = 0.0
var past_damage: = 0.0
var shop_rerolls: = 0
var shop_focus: = -1
var shop_receipt: = ""
var event_remaining: = 0
var active_encounter_index: = -1
var challenge_wave: = 0
const SPRING_RADIUS: = 230.0
var altar: = preload("res://altar_rewards.gd").new()
const SHOP_MARKUP_PER_PURCHASE: = 20
const SHOP_REROLL_RECT: = Rect2(475, 578, 330, 56)
const MAP_EVENTS: = [
	{"name": "보물 경비병", "hint": "경비병 1마리 · 골드 35", "count": 1, "health": 1.8, "speed": 0.9, "gold": 35},
	{"name": "룬 수호자", "hint": "수호자 2마리 · 경험치 12", "count": 2, "health": 1.25, "speed": 1.0, "xp": 12},
	{"name": "거울쥐 소동", "hint": "거울쥐 4마리 · R 연속 방출 ×2", "count": 4, "health": 0.6, "speed": 1.27, "form": "Rat", "charge": true},
	{"name": "잃어버린 교정본", "hint": "필경사 2마리 · 레벨업 리롤 +1", "count": 2, "health": 1.15, "speed": 0.88, "form": "Scribe", "reroll": 1},
	{"name": "멈춘 별시계", "hint": "골렘 1마리 · 궁극기 대기 −15초", "count": 1, "health": 2.25, "speed": 0.72, "form": "Golem", "cooldown": 15},
	{"name": "추격자의 습격", "hint": "추격자 3마리 · 보호막 25", "count": 3, "health": 0.68, "speed": 1.2, "shield": 25},
]
const SHOP_PIXEL_ICONS = preload("res://art/reboot100/shop-pixel-icons.png")
const SHOP_ICON_CELLS: = {
	"mirror_thread": 10, "mirror_coil": 8, "mirror_prism": 19, "mirror_bell": 3, "mirror_purse": 5,
	"heal": 0, "max_hp": 1, "max_hp_large": 2, "shield": 3, "shield_large": 4, "armor": 5,
	"armor_large": 6, "damage": 7, "damage_large": 7, "haste": 8, "haste_large": 8, "move": 9,
	"enemy_slow": 10, "crit": 11, "leech": 12, "xp": 13, "xp_now": 14, "gold_gain": 5,
	"reroll": 15, "revive": 16, "pierce": 17, "field": 18, "reforge": 19
}
const SHOP_CATALOG: = [
	["mirror_thread", "달실 타래", "보스 미끼 유지 +0.35초", 28, 1],
	["mirror_coil", "되감기 태엽", "보스 반격 시 궁극기 대기 −1.5초", 30, 1],
	["mirror_prism", "겹빛 프리즘", "같은 보스에게 두 번째 반격부터 추가 폭발", 39, 1],
	["mirror_bell", "막판 방울", "미끼가 끝나기 0.3초 전 반격하면 보호막 +9", 26, 1],
	["mirror_purse", "풀잎 지갑", "보스 격파 시 반격당 6 G · 최대 30 G", 22, 1],
	["heal", "생명의 물약", "구매 즉시 체력 30 회복", 12, 30.0],
	["mastery_poison", "독 인장", "독 궁극기 숙련도 +1", 26, 3],
	["max_hp", "하트 쿠키", "최대 체력 +12 · 체력 12 회복", 23, 12.0],
	["max_hp_large", "하트 케이크", "최대 체력 +25 · 체력 25 회복", 42, 25.0],
	["shield", "솜구름 방패", "현재 방 보호막 +20", 14, 20.0],
	["shield_large", "달빛 방패", "현재 방 보호막 +45", 27, 45.0],
	["armor", "도토리 갑옷", "방어력 +5", 24, 5.0],
	["armor_large", "별철 망토", "방어력 +11", 43, 11.0],
	["damage", "반짝 렌즈", "공격력 배율 +12%p", 25, 0.12],
	["damage_large", "별빛 렌즈", "공격력 배율 +24%p", 44, 0.24],
	["haste", "토끼 시계", "시전 속도 배율 +10%p", 25, 0.1],
	["haste_large", "은빛 시계", "시전 속도 배율 +20%p", 44, 0.2],
	["move", "풍선 신발", "이동 속도 배율 +7%p", 19, 0.07],
	["enemy_slow", "끈적 사탕", "적 이동 속도 배율 -8%p", 27, 0.08],
	["crit", "행운 단추", "치명타 확률 +6%p", 25, 0.06],
	["leech", "박쥐 젤리", "마법 피해 흡혈 +0.3%p", 38, 0.003],
	["xp", "초승달 책갈피", "경험치 획득 배율 +15%p", 22, 0.15],
	["xp_now", "별사탕 주머니", "즉시 경험치 +10", 16, 10],
	["pickup", "구름 자석", "경험치·골드 흡수 반경 +40", 18, 40.0],
	["gold_gain", "황금 도토리", "골드 획득 배율 +15%p", 29, 0.15],
	["reroll", "점박이 주사위", "레벨업 새로고침 +1회", 15, 1],
	["revive", "두 번째 심장", "쓰러지면 체력 50%로 부활 +1회", 66, 1],
	["shots", "쌍둥이 꼬리별", "현재 투사체 주문마다 발사 수 +1", 36, "Bolt"],
	["pierce", "종이 바늘", "현재 투사체 주문마다 관통 +1", 25, "Bolt"],
	["orbit", "큰 보름달", "현재 회전 주문마다 반경 +24", 28, "Orbit"],
	["field", "버섯 우산", "현재 광역 주문마다 폭발 반경 +22", 28, "Field"],
	["mastery_fire", "불씨 인장", "화염 궁극기 숙련도 +1", 26, 0],
	["mastery_frost", "눈송이 인장", "냉기 궁극기 숙련도 +1", 26, 1],
	["mastery_light", "새벽 인장", "빛 궁극기 숙련도 +1", 26, 4],
	["mastery_dark", "그믐 인장", "어둠 궁극기 숙련도 +1", 26, 5],
	["mastery_storm", "번개 인장", "번개 궁극기 숙련도 +1", 26, 2],
]
const ELEMENT_RANK_IDS: = [24, 25, 26, 27, 38, 39]
const RUNE_DAMAGE_PERCENT: = 12
var shop_rune_stacks: = [0, 0, 0, 0, 0, 0]
var shop_gold_bonus: = 0.0
var shop_leech_bonus: = 0.0
var boss_phase = 0
var boss_pending: Dictionary = {}
var region_music: = preload("res://region_music.gd").new()
var audio_tracks: Dictionary = {}
var audio_next: Dictionary = {}
const SPELL_SOUNDS: = ["fire", "ice", "storm", "venom", "light", "shadow"]
const MOB_SOUNDS: = {"mob_snap": "snap", "mob_swing": "swing", "mob_slam": "slam"}
const FOCUS_CUES: = ["threat", "fracture", "riposte", "unlock", "warning", "rise"]
const FOCUS_RELEASE_MS: = 380
var pending_cast_sounds: = 0
var next_cast_sound: = 0
var anim_time = 0.0
var gait: = MageStride.new()
var facing_left = false
var moving = false
var damage_texts: Array = []
var hit_flash = 0.0
var hit_pause81: float = 0.0
var hit_pause_cd81: float = 0.0
var motes81: Array = []
const SOFT81 = preload("res://art/soft_mask81.png")
const LevelRise: = preload("res://level_rise.gd")
var levelup_fx: = 0.0
const PANEL50 = preload("res://art/external/panel_iron_dark.png")
const BUTTON50 = preload("res://art/external/btn_primary_normal.png")
const HOVER50 = preload("res://art/external/btn_primary_hover.png")
const DISABLED50 = preload("res://art/external/btn_primary_disabled.png")
const CAST50 = preload("res://art/cast50.png")
const FIELD50 = preload("res://art/field50.png")
var fusion_reward: = preload("res://fusion_reward.gd").new()
var evolution_reward: = preload("res://evolution_reward.gd").new()
var evolution: = preload("res://spell_evolution.gd").new()
var battle_art: = preload("res://battle_art.gd").new()
var panel_style50: StyleBoxTexture
const UI_FRAME = preload("res://art/ui/frame.png")
const ELITE_ART = {"Rat": preload("res://art/elite_Rat.png"), "Skeleton": preload("res://art/elite_Skeleton.png"), "Tome": preload("res://art/elite_Tome.png"), "Scribe": preload("res://art/elite_Scribe.png"), "Cultist": preload("res://art/elite_Cultist.png"), "Hound": preload("res://art/elite_Hound.png"), "Golem": preload("res://art/elite_Golem.png"), "Drone": preload("res://art/elite_Drone.png"), "Echo": preload("res://art/elite_Echo.png"), "Knight": preload("res://art/elite_Knight.png")}
const ART90_ARCANE = preload("res://art/reboot90/arcane.jpg")
const ART90_FIRE = preload("res://art/reboot90/fire.jpg")
const ART90_FROST = preload("res://art/reboot90/frost.jpg")
const ART90_POISON = preload("res://art/reboot90/poison.jpg")
const ART90_PORTRAIT = preload("res://art/reboot90/portrait.jpg")
const ART90_STORM = preload("res://art/reboot90/storm.jpg")
const WORDMARK94 = preload("res://art/reboot94/wordmark.png")
const SANCTUARY_ART = preload("res://art/sanctuary.png")
const VIGNETTE_ART = preload("res://art/vignette.png")
const GLOW_ART = preload("res://art/glow.png")
const ACTOR91 = {"mage": preload("res://art/reboot91/mage.png"), "Skeleton": preload("res://art/reboot91/Skeleton.png"), "Knight": preload("res://art/reboot91/Knight.png"), "Cultist": preload("res://art/reboot91/Cultist.png"), "Hound": preload("res://art/reboot91/Hound.png"), "Golem": preload("res://art/reboot91/Golem.png"), "Tome": preload("res://art/reboot91/Tome.png"), "Rat": preload("res://art/reboot91/Rat.png"), "Drone": preload("res://art/reboot91/Drone.png"), "Mirror": preload("res://art/reboot91/Mirror.png"), "Scribe": preload("res://art/reboot91/Scribe.png"), "Warden": preload("res://art/reboot91/Warden.png"), "Crawler": preload("res://art/reboot91/Rat.png"), "Wraith": preload("res://art/reboot91/Cultist.png"), "Brute": preload("res://art/reboot91/Warden.png"), "Archer": preload("res://art/reboot91/Skeleton.png"), "Boss": preload("res://art/reboot91/Warden.png"), "Echo": preload("res://art/reboot91/mage.png"), "Archivist": preload("res://art/reboot91/Scribe.png"), "Hierophant": preload("res://art/reboot91/Cultist.png"), "Construct": preload("res://art/reboot91/Golem.png")}
const PILLAR92 = preload("res://art/reboot92/pillar.png")
const MENU_FADE92 = preload("res://art/reboot92/menu_fade.png")
const FLOOR_ART = preload("res://art/reboot100/floor_atlas.jpg")
const BRAZIER95 = preload("res://art/reboot95/brazier.png")
const ACTOR_ART = {"mage": preload("res://art/mage.png"), "Crawler": preload("res://art/Crawler.png"), "Wraith": preload("res://art/Wraith.png"), "Brute": preload("res://art/Brute.png"), "Archer": preload("res://art/Archer.png"), "Boss": preload("res://art/Boss.png")}
const BIOME_ART = {"Rat": preload("res://art/Rat.png"), "Skeleton": preload("res://art/Skeleton.png"), "Tome": preload("res://art/Tome.png"), "Scribe": preload("res://art/Scribe.png"), "Cultist": preload("res://art/Cultist.png"), "Hound": preload("res://art/Hound.png"), "Golem": preload("res://art/Golem.png"), "Drone": preload("res://art/Drone.png"), "Echo": preload("res://art/Echo.png"), "Knight": preload("res://art/Knight.png"), "Warden": preload("res://art/Warden.png"), "Archivist": preload("res://art/Archivist.png"), "Hierophant": preload("res://art/Hierophant.png"), "Construct": preload("res://art/Construct.png"), "Mirror": preload("res://art/Mirror.png")}
const BIOME_MOBS = [["Rat", "Skeleton"], ["Tome", "Scribe"], ["Cultist", "Hound"], ["Golem", "Drone"], ["Echo", "Knight"]]
const BIOME_BOSSES = ["Warden", "Archivist", "Hierophant", "Construct", "Mirror"]
const BOSS_HP_WEIGHTS: = [2.25, 6.9, 7.5, 8.1, 9.0]
const TOWER_BOSS_HP_MULTIPLIER: = 1.45
const TOWER_BOSS_MIN_WEIGHT: = 15.0
const TOWER_FINAL_WEIGHT: = 20.0


const BOSS_PROJECTILE_SPEED: = 0.82
const BOSS_CAST_RATE: = 0.8
const BOSS_WINDUP_SCALE: = 1.3
const BRANCH_GUARDIANS: = [
	{"type": "PageKeeper", "name": "책장지기", "pattern": "책장 사이로 번지는 마력 파동"},
	{"type": "BellKeeper", "name": "노을 종지기", "pattern": "두 번 울리는 노을 장판"},
	{"type": "CoilKeeper", "name": "전류 감시자", "pattern": "가로세로 번갈아 켜지는 전력선"},
	{"type": "GlassKeeper", "name": "유리 분신", "pattern": "양옆의 거울에서 날아오는 탄막"},
]
const GUARDIAN_REWARDS: = [
	{"kind": "guardian_power", "name": "증폭의 인장", "desc": "공격 배율 +12%p · 모든 마법 레벨 +1", "color": "efb0df"},
	{"kind": "guardian_guard", "name": "수호의 인장", "desc": "최대 체력 +15 · 방어력 +8 · 체력 25 회복", "color": "a2dbc6"},
	{"kind": "guardian_haste", "name": "속도의 인장", "desc": "시전 속도 배율 +20%p · 이동 속도 배율 +8%p", "color": "a9d7ff"},
]
var guardian_started: = false
var guardian_reward_pending: = false
var finale_cast_count: = 0
var finale_last_target: = Vector2.ZERO
var boss_counter_regions: Array[Dictionary] = []
var boss_pattern_hit: = false
var mirror: = preload("res://mirror_counter.gd").new()
var boss_exposure: = 0.0
var boss_release: = preload("res://boss_release.gd").new()
var guardian_volley_pending: = false
var warden_charge_time: = 0.0
var warden_charge_hit: = false
const BOSS_EXPOSURE_DURATION: = 2.8
const BOSS_HIT_GRACE: = 0.35
var boss_hit_grace: = 0.0
var boss_health_trail: = 1.0
var boss_trail_delay: = 0.0
const BOSS_EXPOSURE_MULTIPLIER: = 1.3
const WARDEN_WINDUP: = 0.7
const WARDEN_SLAM_WINDUP: = 0.78
const WARDEN_SLAM_RADIUS: = 108.0
const BIOME_HINTS = ["잎새쥐와 민들레 토끼", "날개 마법서와 부엉이 서기", "등불 박쥐와 불꼬리 여우", "새싹 골렘과 꿀벌", "연꽃 유령과 달팽이"]
var floor_intro = 0.0
var awakening = 0.0
var passage := preload("res://moon_passage.gd").new()
var arrival_fx = 0.0
var afterimages: Array = []
var trail_clock = 0.0

var layout_id = 0
var enemy_variants = ["Crawler", "Wraith", "Brute", "Archer"]
const ELEMENTS = ["Fire", "Frost", "Storm", "Poison", "Light", "Dark"]
const COLORS = [Color("ff8a46"), Color("70dfff"), Color("ffe26b"), Color("a4ed65"), Color("ffda96"), Color("bb9bf6")]
var rng = RandomNumberGenerator.new()
var player = Vector2(640, 360)
var hp = 100.0
var elapsed = 0.0


const OPENING_PICK_GAP: = 4.0
var next_card_at: = 0.0
var spawn_clock = 0.0
const REINFORCEMENT_TIMEOUT: = 5.0
const REINFORCEMENT_GRACE: = 0.65
const EXIT_REACH: = 66.0
const ELITE_MAGNET_DROP_CHANCE: = 0.08
const BOSS_MAGNET_DROP_CHANCE: = 0.25
var portal_guide: = preload("res://portal_guide.gd").new()
var exit_open: = false
var exit_position: = Vector2.ZERO
var cast_clock = 0.0
var spells: Array = []
var helper: = preload("res://tower_helpers.gd").new()
var device: = preload("res://region_devices.gd").new()
var grimoire_return = "title"
var grimoire_at_shrine: = false
var fused_ults: Array[int] = []
var impact_pulse = 0.0
var ultimate_notice = 0.0
var last_unlocked = -1
var equipped_ult = -1
var known_ults: Array = []
const GEOMETRY_UPGRADE_CAP: = 5

const ACTIVE_ULTIMATES: = [0, 1, 3, 7, 15, 16, 17, 2, 11, 14]
const ULT_RECIPES = [[0], [1], [0, 1], [2], [0, 2], [1, 2], [0, 1, 2], [3], [0, 3], [1, 3], [0, 1, 3], [2, 3], [0, 2, 3], [1, 2, 3], [0, 1, 2, 3], [4], [5], [4, 5]]
const ULT_DETAILS = ["걸은 자리에 불길", "적과 적탄을 잠시 빙결", "증기로 주변 적 밀치기", "체력이 가장 높은 적에게 낙뢰", "초고열 낙뢰", "빙결과 감전", "삼중 원소 폭발", "중독된 적 처치 시 독꽃", "전염성 화염", "빙결과 부식", "부식성 열충격", "중독된 적을 잇는 번개", "화염 독성 낙뢰", "영혼 침식", "잔상이 주문 4개를 차례로 시전", "체력 회복과 적탄 차단 결계", "먼 곳으로 적을 끌어당김", "첫 교대 때 양쪽에서 폭발"]
var slot_choices: Dictionary = {}
const MAX_SLOTS = 4
var reaction_count = 0
var boss_clock = 0.0
var level = 1
var xp = 0
var kills = 0
var treats: = preload("res://field_treats.gd").new()
var xp_stars: = preload("res://xp_stars.gd").new()
var pop: = preload("res://combat_pop.gd").new()
var feedback: = preload("res://battle_feedback.gd").new()
var signal_mail := preload("res://apprentice_signal.gd").new()
var rhythm: = preload("res://climb_rhythm.gd").new()
var enemies: Array = []
var gems: Array = []
var shots: Array = []
var sparks: Array = []
const SPELL_POWER_CAP: = 10
const SLOT_TRAINING_CAP: = SPELL_POWER_CAP - 1
const GENERAL_SLOT_CAP: = 5
const SUPPORT_CAP: = 3
const SUPPORT_TYPES: = {"effect": ["Blast", "Chain", "Leech"], "modifier": ["focus", "wide"], "trigger": ["critical", "kill"]}
const SUPPORT_NAMES: = {"Blast": "폭발", "Chain": "연쇄", "Leech": "흡혈", "focus": "집중 룬", "wide": "확장 룬", "critical": "치명 각인", "kill": "처형 각인"}
var slot_training: = [0, 0, 0, 0]
var general_slots: Array[Dictionary] = []
var support_training: = [0, 0, 0, 0]
var choices: Array = []
var state = "title"
var boss_spawned = false
var legacy: Dictionary = {}
const ARENA = Rect2(100, 150, 1080, 480)

const WIDE_ROOM_CELL_MIN: = Vector2i(-22, -15)
const WIDE_ROOM_CELL_END: = Vector2i(48, 27)
const WIDE_ARENA: = Rect2(Vector2(-780, -450), Vector2(2800, 1680))
const INTRO_ROOM_BOUNDS: = Rect2(-620, -250, 2480, 1200)
const INTRO_ROOM_GRID: = Rect2i(-18, -10, 62, 30)
const TOP_DOWN_ZOOM: = 0.79
const ULT_SHRINE_POSITION: = Vector2(800, 388)
const ULT_SHRINE_REACH: = 111.0
const TOP_DOWN_ROOM_CENTER: = Vector2(640, 390)
const TOP_DOWN_FRAME_CENTER: = Vector2(640, 346)
const TITLE_SCENE_ART = preload("res://art/reboot100/endless-tower-title.png")
var sanctuary: = preload("res://sanctuary.gd").new()
var seal_prompt: = preload("res://seal_prompt.gd").new()
var pads: = preload("res://seal_pads.gd").new()
var seal_art: = preload("res://seal_art.gd").new()
var cues: = preload("res://encounter_hints.gd").new()
var compass: = preload("res://encounter_compass.gd").new()
var seal_view: = preload("res://seal_view.gd").new()
var title_menu: = preload("res://title_menu.gd").new()
const RESULT_RETRY: = Rect2(440, 484, 400, 62)
const RESULT_HOME: = Rect2(440, 560, 400, 48)
const SERVICE_CLOSE: = Rect2(1030, 24, 210, 48)
const REROLL_KEY: = KEY_T
const UPGRADE_REROLL: = Rect2(485, 591, 310, 45)
const TITLE_ARCHIVE: = Rect2(444, 261, 392, 49)
const TITLE_GRIMOIRE: = Rect2(444, 320, 392, 49)
const TITLE_QUIT: = Rect2(444, 379, 392, 49)
const TITLE_BACK: = Rect2(444, 450, 392, 49)
var title_more_open: = false
var endless_mode: = false
var familiars: = preload("res://tower_familiars.gd").new()
var dream: = preload("res://dream_realm.gd").new()
var dream_boss: = preload("res://crown_boss.gd").new()
var sovereign: = preload("res://sovereigns.gd").new()
var crown: = dream_boss
var island_seal: = preload("res://island_seals.gd").new()
var region_art := preload("res://region_art.gd").new()
var districts: = preload("res://tower_districts.gd").new()
var archipelago: = preload("res://moon_archipelago.gd").new()
var high_start: = 0
var upper: = preload("res://upper_boss.gd").new()
var dream_start: = false
var spire_start: = false
var island_start: = false
var island_region: = -1
var endless_round: = 1
var endless_boss_cursor: = 0
var endless_variation_active: = false
const ARENA_IDENTITIES: = [
	"풀밭 · 가시덤불",
	"책숲 · 마력 파동",
	"꽃밭 · 적을 회복시키는 꽃",
	"과수원 · 가로세로 전력선",
	"호수 · 물 위에 남는 잔상",
]
const CELLBLOCK_3D_SCENE = "res://cellblock_3d.tscn"
const CELLBLOCK_HALL_SCENE = "res://cellblock_hall_3d.tscn"
const CELLBLOCK_ENTRY = Vector2(578, 466)
const CELLBLOCK_SPAWNS = [
	Vector2(744, 403), Vector2(447, 299), Vector2(854, 388),
	Vector2(388, 425), Vector2(848, 268), Vector2(855, 515), Vector2(728, 286),
]
const CELLBLOCK_WAVE_ONE = ["Skeleton", "Rat", "Skeleton", "Rat", "Skeleton", "Skeleton"]
const CELLBLOCK_WAVE_TWO = ["Skeleton", "Rat", "Skeleton", "Skeleton", "Rat", "Skeleton", "Knight"]
const THEMES = preload("res://woodland.gd").FIRST
const FLOOR = [Color("353747"), Color("40354b"), Color("493039"), Color("263e40"), Color("34304e")]
const WALL = [Color("55596a"), Color("665371"), Color("76505b"), Color("527473"), Color("69628e")]
var stage = 0
var room = 0
const LAST_ZONE83 = 4
const ZONE_WIDTH83 = 1280.0
var camera83: float = 0.0
var camera_y85: float = 0.0
const DIR85 = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
const STORY_BOSS_NAMES: = ["도토리 고양이", "책숲 부엉이", "노을 박쥐", "꿀벌 골렘", "호수의 분신"]
const STORY_ENDING: = "너머의 나"
const STORY_ENDING_TEXT: = "과거의 분신을 넘어선 마법사는 깨진 거울 너머, 누구도 기록하지 않은 길로 걸어갔다."
var practice_result: = false
var journey_boss_reinforce: = 0.0
var portal_batches: = 0
const SERVICE_POINTS: = [Vector2(238, 490), Vector2(1040, 490), Vector2(-330, 150), Vector2(1510, 690), Vector2(-240, 720), Vector2(320, 210)]
const SERVICE_REACH: = 86.0
var props: = preload("res://tower_props.gd").new()
var draw_offset83: Vector2 = Vector2.ZERO
var world_draw98: bool = false
func project98(p: Vector2) -> Vector2:
	return p + draw_offset83

func upright98(p: Vector2, angle: float = 0.0, scaling: Vector2 = Vector2.ONE):
	draw_target.draw_set_transform(project98(p) if world_draw98 else p, angle, scaling)

var gimmick_used83: bool = false
var device_pulses: = 0
var device_clock: = 0.0
var essence83: int = 0
var special_offer83: bool = false
var notice83: String = ""
var notice_time83: float = 0.0
const GIMMICK83 = ["정령의 나무집", "부엉이 책방", "노을꽃 제단", "속성 발전기", "호수의 분신"]
const DEVICE_ACTIONS: = ["E · 정령 결투 · 주문 강화", "E · 금서 선택 · R 복제 2회", "E · 꽃피우기 · 적탄 흡수", "E · 분신 소환 · 동시 방전 3회", "E · 결투 승리 시 분신 연사 ×2"]
var wave = 0
var wave_total = 2
const ROOM_ROUTES: = [
	{"label": "보물 방", "detail": "클리어 골드 +30", "color": Color("f8d18e"), "waves": 2, "extra": 0, "gold": 30, "heal": 0},
	{"label": "습격 방", "detail": "웨이브마다 적 +3", "color": Color("faa79b"), "waves": 2, "extra": 3, "gold": 0, "heal": 0},
	{"label": "회복 방", "detail": "1웨이브 · 클리어 체력 +20", "color": Color("a9e5b9"), "waves": 1, "extra": 0, "gold": 0, "heal": 20},
]
var wave_quota = 0
var wave_spawned = 0
var wave_batch_index: = 0
var formation: = preload("res://wave_formation.gd").new()
var rush_start: = -1
var room_kill_start = 0
var phase_guard = 0.0
var contact_cooldown := 0.0
var seal_mob_grace: = 0.0
var duels: = preload("res://tower_duels.gd").new()
var dream_lights: = preload("res://dream_lights.gd").new()
var sequences := preload("res://boss_sequences.gd").new()
var royal: = preload("res://royal_assault.gd").new()
var summit := preload("res://summit_seal.gd").new()
var seal_pressure: = preload("res://seal_pressure.gd").new()
const SealClues := preload("res://seal_clues.gd")
var seal_locked: = false
var reef_net: = preload("res://reef_net.gd").new()
var clockfall: = preload("res://clockfall.gd").new()
var clock_echo: = preload("res://clock_echo.gd").new()
var boss_link: = preload("res://boss_link.gd").new()
var pincer: = preload("res://pincer_echo.gd").new()
var seal_retry: = 0.0
var seal_left: = Vector2.ZERO
var seal_right: = Vector2.ZERO
var seal_spirit: = Vector2.ZERO
var seal_charge: = 0.0
var seal_relay: = 0
var book_turn: = 0
var paper_direction: = Vector2.RIGHT
var paper_distance: = 0.0
var paper_hit: = false
const SEAL_PATTERNS: = [[2], [3], [6], [9, 10], [12, 14]]
var story_text = ""
var story_return = "play"
var story_pages: Array = []
var story_page = 0
var story_title = ""
var story_art_key = ""
var reforge_count = 0
var book_reforge: = false
var general_change: = preload("res://general_change.gd").new()
const CHANGE_SPELL: = Rect2(1009, 635, 225, 48)
var reforge_sets: = preload("res://reforge_sets.gd").new()
var reforge_target: = -1
var reforge_view: = preload("res://reforge_view.gd").new()
var reforge_slot = -1
var reforge_options: Array = []
var reforge_element_choice = -1
var damage_taken = 0.0
var ult_uses = 0
const STORY_LINES = ["다시 돌아온다면, 절대 아래로 내려가지 마라.", "첫 번째 시간 역행 실험은 성공했다. 대가는 아직 알 수 없다.", "당신은 우리를 구하겠다고 약속했잖아요.", "죽은 것은 내가 아니었다. 내가 버린 세계였다.", "심연의 끝에서 기다리는 것은 버려진 나 자신이었다."]
const STORY_HEADER = {"prologue": "프롤로그 · 죽음을 거부한 자", "stage0": "제1장 · 잊혀진 지하감옥", "stage1": "제2장 · 금서의 도서관", "stage2": "제3장 · 피의 성소", "stage3": "제4장 · 붕괴된 실험실", "stage4": "제5장 · 망각의 성채", "boss": "최종장 · 버려진 자신"}
const STORY_EVENTS = {
	"prologue": [
		"모든 인간에게 죽음은 공평했다. 그러나 한 마법사는 그 공평함을 받아들이지 못했다. 그는 누군가를 구하기 위해 시간을 되돌렸고, 다시 한 번 실수를 바로잡기 위해 같은 금단을 반복했다.",
		"되돌아간 세계는 사라지지 않았다. 실패한 시간선의 기억, 버려진 마력, 죽음 직전의 후회가 모두 심연에 가라앉았다. 그리고 그곳에서 나를 닮은 무언가가 눈을 떴다.",
		"나는 차가운 지하감옥에서 깨어난다. 벽에는 피로 쓴 경고가 남아 있다. ‘이번이 마지막이어야 한다. 다시 돌아온다면, 절대 아래로 내려가지 마라.’ 필체는 분명 나의 것이다."
	],
	"stage0": [
		"감옥의 철창은 이미 오래전에 부서졌지만, 공기 속의 침묵은 아직 나를 붙잡는다. 바닥에는 마력의 흔적이 원형으로 남아 있고, 그것은 수백 번 반복된 탈출 의식의 잔재처럼 보인다.",
		"벽을 더듬자 닳아버린 문장이 드러난다. ‘기억을 잃더라도 아래로 내려가지 마라.’ 누군가는 나 자신에게 계속 같은 말을 남기고 있었다. 그만큼 아래에 있는 진실이 위험하다는 뜻이다."
	],
	"stage1": [
		"금서의 도서관에는 먼지보다 기록이 더 많이 쌓여 있다. 봉인된 장서들은 모두 같은 이름을 적고 있다. 저자는 나, 그러나 시기는 제각각이다. 어떤 일지는 아직 오지 않은 미래의 것이고, 어떤 기록은 이미 버려진 과거의 것이다.",
		"연구 기록 제137호. ‘시간 역행에 성공했다. 하지만 어제 죽었던 조수가 다시 나를 찾아왔다. 그는 자신이 죽었던 순간을 기억하고 있었다.’ 나는 무엇을 되돌린 것인가. 사람의 시간을? 아니면 단지 나의 실패만을 덮어버린 것인가."
	],
	"stage2": [
		"피의 성소에 도달하자 향이 아니라 비명 같은 기도가 나를 감싼다. 희생된 영혼들은 나를 보며 서로 다른 이름으로 부른다. 스승, 구원자, 사형집행인. 그 모든 호칭이 어째서인지 틀리지 않은 것처럼 들린다.",
		"‘당신은 우리를 구하겠다고 약속했잖아요.’ 영혼의 울음은 칼보다 날카롭다. 나는 죽음을 되돌린 것이 아니었다. 단지 견딜 수 없는 세계를 버리고 다음 시간선으로 도망쳤을 뿐이었다."
	],
	"stage3": [
		"붕괴된 실험실의 거울은 하나같이 다른 나를 비춘다. 화염에 타버린 나, 얼어붙은 나, 독으로 문드러진 나, 번개에 찢겨버린 나. 그들은 모두 내가 포기한 가능성이다.",
		"‘우리는 네가 버린 시간선이다. 네가 강해질 때마다 우리도 강해졌다.’ 거울 속 분신들이 말한다. 내가 얻은 성장과 승리는 심연 반대편에서 또 다른 재앙의 연료가 되고 있었다."
	],
	"stage4": [
		"망각의 성채는 왕국이라기보다 장례식장에 가깝다. 깨진 거울 조각이 벽을 장식하고, 바닥에는 내가 지나온 수많은 여정의 흔적이 깔려 있다. 던전의 끝이 가까워질수록, 이 모든 공간이 나를 기다리기 위해 만들어졌다는 확신이 짙어진다.",
		"왕좌를 향해 걸을수록 심연이 속삭인다. ‘너는 아직도 자신이 진짜라고 믿는군.’ 이제 남은 것은 단 하나. 내가 버린 모든 시간선의 총합, 버려진 나 자신과 마주하는 일뿐이다."
	],
	"boss": [
		"왕좌 위의 존재는 나와 똑같은 얼굴을 하고 있지만, 훨씬 더 많은 패배와 승리를 기억하고 있다. ‘또 돌아왔군. 이번에는 어떤 힘을 훔쳐 왔지?’ 그의 목소리는 조롱이 아니라 확신으로 가득 차 있다.",
		"‘네가 버린 모든 삶을 나는 기억한다. 네가 얻은 힘은 모두 나의 것이기도 하다.’ 분신은 내 과거의 빌드를 그대로 흉내 내며 손을 든다. 이번 싸움은 단순한 결투가 아니라, 내가 외면해 온 모든 여정과의 정산이다."
	]
}
const STORY_ART = {"prologue": preload("res://art/story_prologue.png"), "stage0": preload("res://art/story_stage0.png"), "stage1": preload("res://art/story_stage1.png"), "stage2": preload("res://art/story_stage2.png"), "stage3": preload("res://art/story_stage3.png"), "stage4": preload("res://art/story_stage4.png"), "boss": preload("res://art/story_boss.png")}
var room_clear = false
var elite_kills = 0
var loot_count = 0
var room_spawns = 0
const WALL_ART = preload("res://art/reboot100/wall_atlas.jpg")
const GRATE86 = preload("res://art/prison_grate86.png")
var tiles: Array[Color] = []
var font: Font = ThemeDB.fallback_font
var pause_return = "play"
var biome_clock82: float = 5.0
var biome_marks82: Array = []
var biome_turn82: int = 0
const BIOME_NAMES82 = ["가시덤불", "책숲의 파동", "노을꽃", "과수원 전류", "물결 잔상"]
const BIOME_RULES82 = ["붉은 원에서 가시가 솟습니다", "금빛 띠를 벗어나 마력 파동을 피하세요", "붉은 꽃밭에서 적이 회복합니다", "전기 띠에 닿으면 이동이 둔화됩니다", "기록된 위치에 두 차례 역설이 폭발합니다"]
const PAUSE_RESUME82 = Rect2(320, 600, 300, 76)
const PAUSE_TITLE82 = Rect2(660, 600, 300, 76)
const ABANDON_YES82 = Rect2(330, 410, 290, 76)
const ABANDON_NO82 = Rect2(660, 410, 290, 76)
const KO = {"Bolt": "투사체", "Orbit": "회전", "Field": "광역", "Fire": "화염", "Frost": "냉기", "Storm": "번개", "Poison": "독", "Light": "빛", "Dark": "어둠", "None": "효과 없음", "Blast": "폭발", "Chain": "연쇄", "Leech": "흡혈", "Shop": "상점", "Contract": "금단의 제단", "Event": "이벤트", "Rest": "휴식", "power": "위력 강화", "heal": "회복", "shape": "형태 변경", "element": "속성 변경", "effect": "특수 효과", "unlock": "슬롯 해금", "trigger": "발동 각인", "modifier": "보조 룬"}

func ko(value: String) -> String:
	return "보조 룬" if value == "modifier" else str(KO.get(value, value))

func begin_story(key: String, return_state: String = "play"):
	story_art_key = key
	story_title = str(STORY_HEADER.get(key, "심연의 기록"))
	story_pages = (STORY_EVENTS.get(key, [story_text]) as Array).duplicate()
	if story_pages.is_empty(): story_pages = [story_text]
	story_page = 0
	story_return = return_state
	state = "story"

func advance_story():
	if story_page < story_pages.size() - 1:
		story_page += 1
	else:
		state = story_return

func apply_passive_growth():
	max_hp += 1.0
	heal(1.0)
	damage_mult += 0.002

func level_growth():
	max_hp += 2.0
	armor += 0.35
	crit_chance = minf(0.75, crit_chance + 0.0012)
	heal(2.0)
	damage_mult += 0.006
	haste += 0.0036
	speed_mult += 0.002


var ui_cursor: = Sprite2D.new()
var keyboard: = preload("res://keyboard_menu.gd").new()
var kit_swap_slot: = 0
var twin: = preload("res://twin_burst.gd").new()
var star_lane: = preload("res://star_lane.gd").new()
var star_loop: = preload("res://star_loop.gd").new()
var echo_art: = preload("res://echo_art.gd").new()
var swap_path: = preload("res://swap_path.gd").new()
var training: = preload("res://clone_training.gd").new()
var clone_growth: = preload("res://clone_growth.gd").new()
var inheritance: = preload("res://boss_inheritance.gd").new()
var tower_echo: = preload("res://tower_echo.gd").new()
var collection: = preload("res://climb_collection.gd").new()
var merchant: = preload("res://merchant_book.gd").new()
var upgrade_guide: = preload("res://upgrade_guide.gd").new()
var atelier: = preload("res://spell_atelier.gd").new()
var boss_cycle_elapsed: = 0.0
const BOSS_CYCLE_SECONDS: = 60.0
const MAX_CLEAR_BONUS: = 15.0
var clear_bonus: = 0.0
var run_difficulty: = 1.0

var touch: = preload("res://touch_controls.gd").new()

func _notification(what):
	if not is_node_ready(): return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if climb_save.can_suspend(self): climb_save.leave(self, true)
		else: get_tree().quit()
		return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		swap_path.cancel_aim()
		if state == "memory_lord" and memory_lord.active(): memory_lord.paused = true
	if state == "memory_room" and past_mage.duel >= 0 and what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT]:
		past_mage.room.paused = true
	if not touch.enabled: return
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		touch.reset(self)
		if state == "play":
			pause_return = state
			state = "pause"
		if what == NOTIFICATION_APPLICATION_PAUSED and climb_save.can_suspend(self):
			climb_save.capture(self)
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		touch.back(self)

func _ready():
	get_tree().auto_accept_quit = false
	ui_cursor.texture = preload("res://art/reboot100/crystal-cursor.png")
	ui_cursor.centered = false
	ui_cursor.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ui_cursor.z_index = 4095
	add_child(ui_cursor)
	ui_cursor.position = get_local_mouse_position()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	get_window().mouse_exited.connect(ui_cursor.hide)
	if touch.enabled:
		touch.reset(self)
		options84.particles = 1
	else: get_window().mouse_entered.connect( func():
		if not keyboard.active: ui_cursor.show())
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	setup_dungeon_lighting()
	rng.randomize()
	panel_style50 = StyleBoxTexture.new()
	panel_style50.texture = PANEL50
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]: panel_style50.set_texture_margin(side, 24.0)
	load_meta()
	collection.setup(self)
	meta.shop_pins.erase("reforge")
	merchant.setup(self)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var system_font = SystemFont.new()
	system_font.font_names = PackedStringArray(["Malgun Gothic", "맑은 고딕", "Noto Sans CJK KR", "Noto Sans KR", "Apple SD Gothic Neo", "NanumGothic"])
	if system_font.has_char(54620):
		font = system_font
	for key in ["cast", "hit", "reward", "boss", "door", "magnet", "fire", "ice", "storm", "venom", "light", "shadow", "swing", "slam", "snap", "warning", "swap", "ward", "hurt", "tap", "ultimate", "clear", "rise", "threat", "riposte", "fracture", "graze"]:
		var voice: = AudioStreamPlayer.new()
		var path: = "res://audio/%s.wav" % key if key in ["cast", "hit", "reward", "boss", "door", "magnet"] else "res://audio/moon/%s.wav" % key
		voice.stream = load(path)
		add_child(voice)
		audio_tracks[key] = voice

	for key in MOB_SOUNDS:
		var mob_voice: = AudioStreamPlayer.new()
		mob_voice.stream = audio_tracks[MOB_SOUNDS[key]].stream
		add_child(mob_voice)
		audio_tracks[key] = mob_voice
	var unlock: = AudioStreamPlayer.new()
	unlock.stream = boss_release.sound()
	add_child(unlock)
	audio_tracks.unlock = unlock
	var crossing: = AudioStreamPlayer.new()
	crossing.stream = twin.rush.sound()
	add_child(crossing)
	audio_tracks.crossing = crossing
	var cue_ready := AudioStreamPlayer.new()
	cue_ready.stream = twin.ready_sound()
	add_child(cue_ready)
	audio_tracks.swap_ready = cue_ready
	var windup: = AudioStreamPlayer.new()
	windup.stream = audio_tracks.swing.stream
	add_child(windup)
	audio_tracks.windup = windup
	for cue in ["strike", "critical", "unison", "coin", "chain", "sweep", "primed", "twin", "star_lane"]:
		var voice: = AudioStreamPlayer.new()
		voice.stream = twin.sound(cue == "twin", cue == "star_lane") if cue in ["primed", "twin", "star_lane"] else pop.sound(cue)
		add_child(voice)
		audio_tracks[cue] = voice
	for row in clone_growth.EVOLUTIONS + clone_growth.LINKS:
		var name_key: String = row[3]
		var sample = load("res://audio/evolution/%s.wav" % name_key.to_snake_case())
		var prefixes := ["ascend_"] if row in clone_growth.LINKS else ["echo_", "learn_"]
		for prefix in prefixes:
			var player_audio := AudioStreamPlayer.new()
			player_audio.stream = sample
			add_child(player_audio)
			audio_tracks[prefix + name_key] = player_audio
	for cue in ["evolve", "coronation", "fusion"]:
		var music_box: = AudioStreamPlayer.new()
		music_box.stream = evolution_reward.melody(cue == "coronation", cue == "fusion")
		add_child(music_box)
		audio_tracks[cue] = music_box
	load_settings84()
	region_music.setup(self, int(options84.music))
	apply_audio84()
	if FileAccess.file_exists(SAVE):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if parsed is Dictionary:
			legacy = parsed

func _exit_tree():
	if collection.bests_dirty: save_meta()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for player_audio in audio_tracks.values() + region_music.current + region_music.outgoing:
		if is_instance_valid(player_audio):
			player_audio.stop()
			player_audio.stream = null


	var mix_period: = AudioServer.get_time_since_last_mix() + AudioServer.get_time_to_next_mix()
	OS.delay_msec(clampi(ceili(3000.0 * mix_period), 64, 200))

func starter_spell(template_index: int) -> Dictionary:
	return {"shape": START_SHAPES[template_index], "element": START_ELEMENTS[template_index], "effect": "None", "power": 1, "clock": 0.0}

func start_attack_type(template: int, slot: int = -1) -> String:
	var saved = meta.solo_attack_type if slot < 0 else meta.kit_attack_types[slot]
	return saved if saved in ATTACK_TYPES else START_SHAPES[template]

func attack_type_rect(index: int) -> Rect2:
	return Rect2(71 + index * 382, 341, 372, 88)

var chest_ult: = -1
var chest_focus: = -1

func starting_spells(full_kit: bool, perks: Array, treasure: = -1, focus: = -1) -> Array:
	var starter: = clampi(int(meta.start), 0, START_NAMES.size() - 1)
	var result: Array = [starter_spell(starter)]
	if treasure in ACTIVE_ULTIMATES:
		result.clear()
		var elements: = atelier.recipe_elements(self, treasure, true)
		var forms: = atelier.chest_forms(treasure, focus)
		for i in MAX_SLOTS:
			var spell: = starter_spell(START_ELEMENTS.find(elements[i]))
			spell.shape = ATTACK_TYPES[forms[i]]
			result.append(spell)
	elif full_kit:
		result.clear()
		for slot in range(meta.starter_selection.size()):
			var template: int = meta.starter_selection[slot]
			var spell: = starter_spell(template)
			spell.shape = start_attack_type(template, slot)
			result.append(spell)
	else:
		result[0].shape = start_attack_type(starter)
	for id in forge.ELEMENT_IDS:
		if id not in perks: continue
		var el: = forge.ELEMENT_IDS.find(id)
		if not full_kit: result[0].element = el
		for spell in result:
			if spell.element == el:
				spell.power = forge.value(id, forge.rank_of(self, id))
				break
	if (4 in perks or 26 in perks) and not full_kit:
		result.append({"shape": "Bolt", "element": (int(result[0].element) + 1) % ELEMENTS.size(), "effect": "None", "power": 1, "clock": 0.0})
	if 4 in perks: result[1].power = mini(SPELL_POWER_CAP, result[1].power + forge.value(4, forge.rank_of(self, 4)))
	result[0].power = mini(SPELL_POWER_CAP, result[0].power + rank46(23) + (forge.value(23, forge.rank_of(self, 23)) if 23 in perks else 0))
	return result

func set_start_magic(treasure: int, focus: int):
	chest_ult = treasure if treasure in ACTIVE_ULTIMATES and replay_id < 0 and endless_mode else -1
	chest_focus = focus if chest_ult >= 0 and focus in [0, 1, 2] else -1
	tracked_recipe = chest_ult
	var full_kit: bool = chest_ult >= 0 or (replay_id < 0 and meta.starter_kit_unlocked and meta.starter_kit_active)
	run_slot_cap = 2 if perk(30) and not full_kit else MAX_SLOTS
	spells.assign(starting_spells(full_kit, active_perks, chest_ult, chest_focus))
	if perk(10): add_trait(spells[0], "effect", "Blast")
	if perk(11): add_trait(spells[0], "effect", "Chain")
	if perk(12): add_trait(spells[0], "effect", "Leech")
	support_training[0] = spell_supports(spells[0]).size()

func restart(start_endless: bool = false, start_at_islands: bool = false, start_at_spire: bool = false, start_at_dream: bool = false, start_high: int = 0, treasure: int = -1, focus: int = -1, guest: int = -1):
	var fee := 0
	if start_endless and not climb_save.restoring and replay_id < 0:
		var route := start_high if start_high > 0 else (3 if start_at_dream else (2 if start_at_spire else int(start_at_islands)))
		if route > 0:
			if state != "shortcut_fee" or route != title_menu.pending_route or not title_menu.enabled(self, route): return
			fee = title_menu.ENTRY_COSTS[route]
			if meta.shards < fee: return
	passage.elapsed = -1.0
	pending_cast_sounds = 0
	next_cast_sound = 0
	audio_next.clear()
	update_audio_focus(Time.get_ticks_msec())
	gait.reset()
	tower_echo.reset()
	inheritance.reset()
	clone_growth.reset()
	training.reset()
	high_start = start_high if start_endless and ((start_high == 4 and meta.dream_crowned) or (start_high == 5 and meta.sky_crowned)) else 0
	dream_start = high_start == 0 and start_endless and start_at_dream and meta.tower_crowned
	spire_start = not dream_start and start_endless and start_at_spire and meta.spire_unlocked
	island_start = not dream_start and not spire_start and start_endless and start_at_islands and meta.archipelago_unlocked
	crown = dream_boss
	crown.configure(1)
	dream.select(-1)
	island_region = -1
	mirror.reset_run()
	collection.reset_run()
	if guest>=0 and guest==collection.rewards.growth.specialist(treasure): collection.rewards.combat.guest=guest
	merchant.receipts.clear()
	merchant.reroll_spent = 0
	atelier.hits.clear()
	atelier.bonus_hits.clear()
	practice_result = false
	endless_mode = start_endless
	past_mage.begin_run(self)
	run_difficulty = clampi(int(meta.climb_percent), 75, 200) / 100.0 if start_endless else 1.0
	endless_round = 0 if start_region() > 0 and replay_id < 0 else 1
	shop_stock.clear()
	shop_purchases = 0
	held_product = -1
	bought_counts.clear()
	spell_hits_damage.clear()
	double_damage = 0
	past_damage = 0
	shop_rerolls = 0
	altar.restart()
	shop_receipt = ""
	guidebook.show_all = false
	ready_recipes_only = false
	shop_gold_bonus = 0.0
	shop_leech_bonus = 0.0
	shop_rune_stacks.fill(0)
	leech_budget = LEECH_HP_PER_SECOND
	reforge_target = -1
	reforge_count = 0
	book_reforge = false
	gold_fraction = 0.0
	xp_fraction = 0.0
	run_xp_bonus = 0.0
	slot_training.fill(0)
	evolution_reward.reset()
	last_pick_frame = -1
	chain_pick = {}
	xp_stars.pulse_left = 0
	general_slots.clear()
	support_training.fill(0)
	threat_stacks = 0
	horde_stacks = 0
	for card in GROWTH_UPGRADES:
		stat_upgrade_levels[card.kind] = 0
	pickup_bonus = 0.0
	active_perks = meta.equipped46.duplicate()
	active_legacy_ranks = meta.legacy_ranks.duplicate()
	shield_hp = 0.0
	status_slow = 0.0
	status_burn = 0.0
	status_poison = 0.0
	revives = rank46(17) + (1 if perk(16) else 0)
	rerolls = rank46(21) + bonus(22)
	damage_taken = 0.0
	pair_uses.clear()
	fastest_boss = -1
	flawless_bosses = 0
	total_gold = 0
	total_healed = 0
	total_absorbed = 0
	swap_casts = 0
	swap_hits = 0
	echo_slot = 0
	echo_charge = 0
	echo_bursts = 0
	echo_best_line = 0
	ult_uses = 0
	ult_cast_counts.clear()
	ult_peak_hits.clear()
	ult_cooldown = 0.0
	ult_history.clear()
	equipped_ult = -1
	fused_ults.clear()
	fusion_reward.clear()
	grimoire_at_shrine = false
	known_ults.clear()
	last_unlocked = -1
	ultimate_notice = 0.0
	impact_pulse = 0.0
	ult_last = -1
	contracts.clear()
	echo_cursor = 0
	echo_record = legacy.duplicate(true)
	migrate_ults(echo_record)
	build_echo()
	echo_hazards.clear()
	cast_fx.clear()
	spell_visuals.clear()
	bloom.effects.clear()
	player = Vector2(640, 360)
	hp = 100.0
	max_hp = 100.0
	armor = 0.0
	crit_chance = 0.08
	gold = 0
	earned_seals = 0
	bosses_killed = 0
	rooms_cleared = 0
	settled = false
	retired = false
	damage_mult = 1.0
	haste = 1.0
	speed_mult = 1.0
	enemy_mult = 1.0
	no_heal = false
	relics.clear()
	services.clear()
	elapsed = 0.0
	next_card_at = 0.0
	cues.reset()
	first_climb.reset()
	spawn_clock = 0.0
	cast_clock = 0.0
	boss_clock = 0.0
	level = 1
	xp = 0
	kills = 0
	signal_mail.reset()
	rhythm.reset()
	rhythm.peak = 0
	elite_kills = 0
	loot_count = 0
	set_start_magic(treasure, focus)
	max_hp += 5.0 * rank46(0)
	damage_mult += 0.04 * rank46(1)
	haste += 0.03 * rank46(2)
	armor += 2.7 * rank46(3)
	crit_chance += 0.02 * rank46(6)
	speed_mult += 0.024 * rank46(32)
	damage_mult += rate(26)
	altar.vouchers += bonus(32)
	damage_mult += rate(8)
	haste += rate(9)
	crit_chance += rate(14)
	max_hp *= 1.0 + rate(17)
	speed_mult += rate(18)
	gold += bonus(21)
	if perk(23):
		level = 3
	if perk(24):
		damage_mult += rate(24)
		max_hp *= 0.5
	haste += rate(25)
	hp = max_hp
	slot_choices.clear()
	reaction_count = 0
	enemies.clear()
	gems.clear()
	shots.clear()
	sparks.clear()
	motes81.clear()
	hit_pause81 = 0.0
	hit_pause_cd81 = 0.0
	damage_texts.clear()
	feedback.reset()
	pop.reset()
	hit_flash = 0.0
	levelup_fx = 0.0
	awakening = 0.0
	afterimages.clear()
	trail_clock = 0.0
	choices.clear()
	boss_spawned = false
	stage = 0
	room = 0
	essence83 = 0
	camera83 = 0.0
	camera_y85 = 0.0
	if endless_mode:
		enter_endless_round()
		if not climb_save.restoring:
			first_climb.begin(self)
			clone_growth.milestone(self, tower_floor(), true)
		# Commit the entry fee and new checkpoint in the same profile write.
		meta.shards -= fee
		if not climb_save.capture(self) and fee > 0:
			meta.shards += fee
			state = "title"
		return
	enter_room()
	if replay_id < 0 and int(meta.runs) == 0:
		begin_story("prologue")

func room_route(zone: int) -> Dictionary:
	var index: = zone % 5
	if endless_mode or replay_id >= 0 or index < 1 or index >= LAST_ZONE83:
		return {}
	return ROOM_ROUTES[(index - 1 + region86(zone)) % ROOM_ROUTES.size()]

func district_name() -> String:
	if districts.k >= 0: return districts.NAMES[districts.k]
	if dream.index >= 0: return dream.NAMES[dream.index]
	return archipelago.REGIONS[island_region] if island_region >= 0 else THEMES[stage]

func enter_room(continue_from_player: bool = false):
	summit.kind = -1
	summit.returning = false
	districts.select(tower_floor() if endless_mode else 0)
	cues.lesson.reset()
	tower_echo.flash = 0
	pure_surge.clear()
	inheritance.clear_room()
	clone_growth.clear_room()
	training.clear_room()
	region_music.select(19 + dream.index if dream.index >= 10 else 15 + dream.index if dream.index >= 0 else 5 + island_region if island_region >= 0 else stage)
	mirror.reset_boss()
	boss_health_trail = 1.0
	boss_trail_delay = 0.0
	boss_hit_grace = 0.0
	contact_cooldown = 0.0
	seal_mob_grace = 0.0
	destination = Vector2.INF
	reset_time_double()
	collection.rewards.combat.reset()
	past_mage.reset_room()
	endless_boss_cursor = 0
	endless_variation_active = false
	guardian_started = false
	guardian_reward_pending = false
	finale_cast_count = 0
	finale_last_target = Vector2.ZERO
	boss_counter_regions.clear()
	boss_pattern_hit = false
	guardian_volley_pending = false
	boss_exposure = 0.0
	warden_charge_time = 0.0
	warden_charge_hit = false
	journey_boss_reinforce = 4.0
	gimmick_used83 = false
	device.reset()
	helper.reset()
	device_pulses = 0
	device_clock = 0.0
	special_offer83 = false
	notice_time83 = 0.0
	biome_clock82 = 5.0 if room == LAST_ZONE83 else 8.5
	biome_turn82 = 0
	biome_marks82.clear()
	ult_fx = 0.0
	ult_traits.clear()
	ult_pulses = 0
	echo_ult_timer = 12.0
	echo_ult_warning = 0.0
	echo_hazards.clear()
	cast_fx.clear()
	spell_visuals.clear()
	bloom.effects.clear()
	hazard_clock = 6.0
	clear_banner = 0.0
	arrival_fx = 0.5
	floor_intro = 2.6 if room == 0 else 0.0
	layout_id = (stage + room) % 4
	boss_phase = 0
	boss_pending.clear()
	services.clear()
	event_remaining = 0
	active_encounter_index = -1
	challenge_wave = 0
	altar.reset_encounter()
	if replay_id < 0:
		var side_service: String = ["Contract", "Event", "Rest"][posmod(stage + room, 3)]
		if room == 0: side_service = "Event"
		services.assign(["Shop", side_service, "Cache", "Spring", "Challenge", "Reforge"])
	sfx("door")
	wave = 1
	wave_total = int(room_route(node86()).get("waves", 2))
	prepare_wave()
	room_kill_start = kills
	phase_guard = 0.0
	clock_echo.clear()
	boss_link.reset()
	pincer.reset()
	boss_release.reset()
	seal_locked = false
	seal_pressure.reset_attempts()
	seal_retry = 0.0
	reforge_cache.clear()
	status_slow = 0.0
	status_burn = 0.0
	status_poison = 0.0
	recent_hit_time = 0.0
	recovery_pressure = false
	shield_hp = 4.0 * rank46(16) + bonus(19) + pal_bonus(15)
	room_clear = false
	exit_open = false
	portal_guide.walking = false
	room_spawns = 0
	boss_spawned = false
	spawn_clock = 0.0
	cast_clock = 0.0
	for spell in spells: spell.clock = 0.0
	boss_clock = 0.0
	if continue_from_player:
		var old_position: Vector2 = player
		if not on_floor(player, 13.0):
			player = nearest_player_floor(player)
		var shift: Vector2 = player - old_position
		camera83 += shift.x
		camera_y85 += shift.y
	else:
		player = CELLBLOCK_ENTRY if is_intro_cellblock() else Vector2(640, 490)
		camera83 = player.x - TOP_DOWN_ROOM_CENTER.x
		camera_y85 = player.y - TOP_DOWN_ROOM_CENTER.y
	treats.place(self)
	crowd.next_merge = 0
	enemies.clear()
	shots.clear()
	sparks.clear()
	motes81.clear()
	hit_pause81 = 0.0
	hit_pause_cd81 = 0.0
	damage_texts.clear()
	feedback.reset()
	pop.reset()
	hit_flash = 0.0
	afterimages.clear()
	trail_clock = 0.0
	tiles.clear()
	for i in range(27 * 12):
		tiles.append(FLOOR[stage].lerp(Color.WHITE if rng.randf() < 0.5 else Color.BLACK, rng.randf_range(0.0, 0.09)))
	if room == LAST_ZONE83 and not endless_mode:
		spawn_enemy(true)
		boss_spawned = true
	state = "play"
	if replay_id < 0 and not stage in meta.story_seen:
		meta.story_seen.append(stage)

func quota_for_wave() -> int:
	var base_quota: int
	if endless_mode:
		base_quota = 14 + difficulty_round() * 4
	elif is_intro_cellblock():
		base_quota = 9 if wave == 1 else 11
	else:
		base_quota = roundi((8 + combat_depth() * 2 + room + wave * 3) * 1.65) + int(room_route(node86()).get("extra", 0))
	return base_quota + roundi(base_quota * horde_stacks * HORDE_PERCENT_PER_LEVEL / 100.0)

func prepare_wave():
	wave_spawned = 0
	wave_batch_index = 0
	wave_quota = quota_for_wave()
	rush_start = wave_quota - maxi(1, roundi(wave_quota / 15.0)) if horde_stacks == RUN_UPGRADE_CAP else -1

func portal_floor(origin: Vector2) -> Vector2:
	var base: = nearest_player_floor(origin)
	var places: = field_places()
	for item in treats.items: places.append([item.p])
	if has_region_device() and gimmick_used83: places.append([gimmick_position83()])
	for radius in [0, 48, 96, 144, 192, 240]:
		for i in (1 if radius == 0 else 16):
			var point: Vector2 = base + Vector2.from_angle(TAU * i / 16) * radius
			if not on_floor(point, 13): continue
			if portal_guide.stairs(self):
				if not on_floor(point + Vector2.DOWN * 25, 13) or not on_floor(point + Vector2.DOWN * 52, 13): continue
				if point.distance_to(player) < 105: continue
			var free: = true
			for place in places:
				if point.distance_squared_to(place[0]) < 132 * 132:
					free = false
					break
			if free: return point
	return base

func open_exit(position: Vector2):
	exit_position = portal_floor(position + Vector2(0, -52))
	exit_open = true
	portal_batches = 0
	journey_boss_reinforce = 1.6 if endless_mode else 4.0
	var cleared: = tower_floor()
	if skins.staff.award(self,cleared) and cleared>180: save_meta()
	if endless_mode and replay_id < 0:
		var elements: = {}
		for spell in spells: elements[spell.element] = true
		if elements.size() >= 4: meta.four_element_win = true
		if hp <= max_hp * 0.1: meta.low_hp_win = true
		if 14 in ult_history: meta.paradox_win = true
	if endless_mode and replay_id < 0 and cleared == 6 * TOWER_SPAN:
		meta.ink_crowned = true
		skins.award_half(self)
		save_meta()
		announce83("180° · Half Moon unlocked" if options84.english else "180° · 반월의 궤도 해금")
	elif endless_mode and replay_id < 0 and cleared == 5 * TOWER_SPAN:
		meta.sky_crowned = true
		save_meta()
		announce83("150층 정복 · 먹빛 서고 개방")
	elif endless_mode and replay_id < 0 and cleared == 4 * TOWER_SPAN:
		meta.dream_crowned = true
		save_meta()
		announce83("120층 정복 · 구름 항구 개방")
	elif endless_mode and replay_id < 0 and cleared == 3 * TOWER_SPAN:
		meta.tower_crowned = true
		save_meta()
		announce83("90층 정복 · 꿈왕의 영역 개방")
	elif endless_mode and replay_id < 0 and cleared == 2 * TOWER_SPAN:
		meta.spire_unlocked = true
		save_meta()
		announce83("60층 정복 · 천문 시계탑 개방")
	elif endless_mode and replay_id < 0 and cleared == TOWER_SPAN:
		meta.archipelago_unlocked = true
		save_meta()
		announce83("30층 정복 · 달빛 군도 개방")
	else:
		if endless_mode and replay_id < 0 and (cleared in [3, 9] or cleared % TOWER_SPAN == 15) and clone_growth.cleared_floor < cleared:
			clone_growth.drop_stone(self, position)
		else: announce83(("Stairs open" if options84.english else "계단 개방") if portal_guide.stairs(self) else "포탈 개방")

func enter_exit(climbed := false):
	if not exit_open or player.distance_to(exit_position) > EXIT_REACH: return
	if portal_guide.vault(self) and not climbed:
		clone_growth.milestone(self, tower_floor())
		climb_save.capture(self)
		return
	if not climbed and portal_guide.stairs(self): apprentice.remember(self)
	portal_guide.walking = false
	exit_open = false
	room_clear = true
	gems.clear()
	clear_banner = 2.5
	rooms_cleared += 1
	var route: = room_route(node86())
	var route_heal: = int(route.get("heal", 0))
	var route_gold: = int(route.get("gold", 0))
	var hp_before: float = hp
	var gold_before: int = gold
	heal(8.0)
	heal(float(route_heal))
	gain_gold(18 + stage * 6 + route_gold)
	if route_gold > 0:
		announce83("%s 클리어 · 골드 +%d" % [route.label, gold - gold_before])
	elif route_heal > 0:
		var restored: = "%d" % roundi(hp - hp_before)
		var recovery: = "회복 불가" if no_heal else ("체력 +%s" % restored if hp > hp_before else "체력 최대")
		announce83("%s 클리어 · %s" % [route.label, recovery])
	sfx("reward")
	if endless_mode:
		endless_round += 1
		enter_endless_round(true)
		if climbed and tower_floor() == 181:
			announce83("“Teacher… I hear you!”" if options84.english else "조수  “선생님… 들려요!”")
			notice_time83 = 3.5
		inheritance.joining = replay_id < 0 and not inheritance.slots.is_empty()
		climb_save.capture(self)
		return
	if replay_id >= 0 or (stage == THEMES.size() - 1 and room == LAST_ZONE83):
		finish(true)
		return
	if guardian_started:
		guardian_reward_pending = true
		held_choice = -1
		upgrade_focus = 0 if keyboard.active else -1
		choices.assign(GUARDIAN_REWARDS)
		state = "upgrade"
		return
	advance_journey()

const TOWER_SPAN: = 30

func start_region() -> int:
	return high_start if high_start else 3 if dream_start else 2 if spire_start else 1 if island_start else 0

func chest_retry_available() -> bool:
	return chest_ult in ACTIVE_ULTIMATES

func retry_result():
	replay_id = -1
	if start_region() > 0:
		title_menu.first_spell.begin(self, start_region(), chest_ult, chest_focus)
		return
	if chest_retry_available():
		restart(true, false, false, false, 0, chest_ult, chest_focus, collection.rewards.combat.guest)
	else:
		retry_climb()

func retry_climb():
	title_menu.first_spell.begin(self, start_region())

# A shortcut skips encounters and their XP. Give it a bounded head start
# on the combat curve without changing floor IDs, rewards or boss timing.
func difficulty_round() -> int:
	var region := start_region()
	return maxi(1, endless_round) + (3 + 3 * region if region > 0 else 0)

func tower_floor() -> int:
	return endless_round + TOWER_SPAN * start_region()

func best_tower_floor() -> int:
	var best: = maxi(tower_floor(), int(meta.endless_best_floor))
	if int(meta.archipelago_best) > 0: best = maxi(best, TOWER_SPAN + int(meta.archipelago_best))
	if int(meta.spire_best) > 0: best = maxi(best, 2 * TOWER_SPAN + int(meta.spire_best))
	for i in 2:
		if int(meta.high_best[i]) > 0: best = maxi(best, (4 + i) * TOWER_SPAN + int(meta.high_best[i]))
	if int(meta.dream_best) > 0: best = maxi(best, 3 * TOWER_SPAN + int(meta.dream_best))
	return best

func enter_endless_round(continue_from_player: bool = false):
	signal_mail.reset()
	rhythm.reset()
	boss_cycle_elapsed = 0.0
	clear_bonus = 0.0
	var floor_number: = 1 + posmod(tower_floor() - 1, 6 * TOWER_SPAN)


	var second_half: bool = (floor_number - 1) % TOWER_SPAN >= 15
	crown = upper if floor_number > 120 else sovereign if second_half else dream_boss
	crown.configure(floor_number)
	if tower_floor() > 180 and crown.id >= 0: crown.hard = true
	dream.select((floor_number - 91) / 3 if floor_number > 90 else -1)
	if floor_number > 3 * TOWER_SPAN: floor_number = 1 + posmod(floor_number - 1, TOWER_SPAN)
	var guardian: = posmod(floori((floor_number - 1) / 3.0), 5)
	island_region = (5 if floor_number > 2 * TOWER_SPAN else 0) + guardian if floor_number > TOWER_SPAN else -1
	stage = [1, 2, 3, 4, 1][guardian] if island_region >= 0 else guardian
	room = LAST_ZONE83 if endless_round % 3 == 0 else (endless_round - 1) % 3
	enter_room(continue_from_player)
	wave_total = 1
	arrival_fx = 0.0
	if boss_spawned:
		boss_clock = 1.0
	else:
		spawn_wave_batch()

func story_trial_room() -> int:

	var profile: = 1 if stage in [1, 3] else 2
	return posmod(profile - stage, 3) + 1

func story_treasure_room() -> int:
	return posmod( - stage, 3) + 1

func advance_journey():
	if stage == 0 or room == LAST_ZONE83:
		stage += 1
		room = 0
	elif room == 0:
		room = story_trial_room()
	elif room == story_trial_room():
		room = story_treasure_room()
	else:
		room = LAST_ZONE83
	enter_room(true)
	arrival_fx = 0.0
	if not boss_spawned:
		spawn_wave_batch()
	else:
		boss_clock = 0.85

var crowd: = preload("res://crowd.gd").new()
const PORTAL_XP_CHANCE: = 0.15

func wave_batch_size() -> int:
	if endless_mode:

		if difficulty_round() <= 3:
			var local_time: = boss_cycle_elapsed + clear_bonus - (difficulty_round() - 1) * BOSS_CYCLE_SECONDS / 3.0
			return 1 + 2 * difficulty_round() + int(local_time >= 10.0)
		return 9 + floori((difficulty_round() - 4) * 0.68)
	return 4 if is_intro_cellblock() else 6

func endless_boss_tier() -> int:
	return mini(3, floori(float(difficulty_round()) / 6.0))

func tower_boss_hp_weight() -> float:

	var climb: = 1.0 + 0.025 * (difficulty_round() - 1)


	climb *= lerpf(1.65, 2.5, clampf((difficulty_round() - 3) / 27.0, 0, 1))
	if tower_floor() % TOWER_SPAN == 0:
		return TOWER_FINAL_WEIGHT * climb


	var ramp: = clampf((difficulty_round() - 3) / 12.0, 0.0, 1.0)
	var endurance: float = archipelago.ENDURANCE[island_region] if island_region >= 0 else [1.2, 1.32, 1.38, 1.35, 1.42][stage]
	var weight: float = BOSS_HP_WEIGHTS[stage]
	if crown.id >= 0 and stage == 0: weight *= 3.0
	weight *= lerpf(1.2, endurance, ramp) * TOWER_BOSS_HP_MULTIPLIER
	return maxf(weight, TOWER_BOSS_MIN_WEIGHT * ramp) * climb

func spawn_wave_batch():
	var group_size: = wave_batch_size()
	var rush: = rush_start >= 0 and wave_spawned >= rush_start
	var batch_end: int = rush_start if rush_start >= 0 and not rush else wave_quota
	var planned: = mini(group_size, batch_end - wave_spawned)
	var count: = crowd.reserve(self, planned)
	var layout: = posmod(endless_round - 1 if endless_mode else stage + room + wave, 3)
	var first_side: = posmod(stage + wave + wave_batch_index, 4)
	var seats: = formation.plan(self, count, 2 if rush else layout, first_side)
	for i in range(count):
		var side: = first_side
		if layout == 1: side = first_side ^ (i % 2)
		if layout == 2 or rush: side = posmod(first_side + i, 4)

		spawn_enemy(false, false, -1 if is_intro_cellblock() else side, i, false, seats[i] if not seats.is_empty() else Vector2.INF)
		if rush:
			var foe: Dictionary = enemies[-1]
			if not foe.elite:
				foe["horde_rush"] = true
				foe.speed *= 1.38
				foe.max *= 0.65
				foe.hp = foe.max
		wave_spawned += 1
	wave_spawned += planned - count
	wave_batch_index += 1
	spawn_clock = 0.85 if wave_spawned == rush_start else reinforcement_timeout()

func portal_batch_size() -> int:
	if not endless_mode: return 4 + mini(16, portal_batches * 2)

	var step_index: = mini(6, portal_batches)
	var extra: = maxi(0, wave_batch_size() - 8)
	return 8 + 3 * step_index + floori(extra * (0.55 + 0.05 * step_index))

func update_room_spawns(dt: float):
	# Keep the duel on its original floor, even at the end of a wave.
	if past_mage.duel >= 0: return
	if exit_open:
		journey_boss_reinforce -= dt
		if journey_boss_reinforce <= 0.0:
			var count: = crowd.reserve(self, portal_batch_size())
			var seats: = formation.plan(self, count, 2, portal_batches % 4)
			for i in range(count):
				spawn_enemy(false, false, (portal_batches + i) % 4, i, true, seats[i] if not seats.is_empty() else Vector2.INF)
			portal_batches += 1
			journey_boss_reinforce = maxf(1.2, 2.5 - portal_batches * 0.2) if endless_mode else maxf(1.8, 4.2 - portal_batches * 0.24)
		return
	if boss_spawned:
		# Let the player read a new rule before adding more targets to the board.
		if summit.live(self) or sequences.memory.active(self) or (seal_locked and seal_pressure.reading(self)): return
		journey_boss_reinforce -= dt
		if journey_boss_reinforce > 0.0: return
		var count: = 2 + (floori(float(difficulty_round()) / 6.0) if endless_mode else 0)
		var pressing: = seal_locked and endless_mode and tower_floor() > 3


		if pressing:
			count = 2 + boss_phase + floori(sqrt(float(mini(difficulty_round(), level))) / 3.0)
		count = crowd.reserve(self, count)
		var seats: = formation.plan(self, count, 2, room_spawns % 4)
		for i in range(count):
			spawn_enemy(false, false, posmod(room_spawns, 4), i, false, seats[i] if not seats.is_empty() else Vector2.INF)
		journey_boss_reinforce = reinforcement_timeout() + 1.0
		if pressing: journey_boss_reinforce = maxf(3.5, journey_boss_reinforce)
		return
	if endless_mode:
		boss_cycle_elapsed += dt
		var floor_in_cycle: = posmod(endless_round - 1, 3) + 1
		if boss_cycle_elapsed + clear_bonus >= BOSS_CYCLE_SECONDS * floor_in_cycle / 3.0:
			if floor_in_cycle == 3:
				spawn_enemy(true)
				if crown == upper: upper.arrive(self, enemies[-1])
				elif crown == sovereign: sovereign.arrive(self, enemies[-1])
				boss_spawned = true
				if not ((crown == upper and upper.final) or (crown == sovereign and sovereign.final)):
					sfx("boss", 0.97 if tower_floor() % 30 else 0.84)
				helper.boss_arrived()
				star_lane.clear()
				rhythm.reset()
				past_mage.summon(self, true)
				boss_clock = 1.3
				return
			rooms_cleared += 1
			endless_round += 1
			first_climb.preview_reward(self)
			room = LAST_ZONE83 if endless_round % 3 == 0 else (endless_round - 1) % 3
			prepare_wave()
			spawn_wave_batch()
			climb_save.capture(self)
			return
	spawn_clock -= dt

	if endless_mode and enemies.size() <= (1 if endless_round == 1 else 2) and spawn_clock > 0.0:

		clear_bonus = minf(MAX_CLEAR_BONUS, clear_bonus + minf(1.5, spawn_clock))
		spawn_clock = 0.0
	if not reinforcements_ready(): return
	if wave_spawned >= wave_quota:
		if endless_mode:
			prepare_wave()
			spawn_wave_batch()
			return
		if wave == wave_total:
			guardian_started = not endless_mode and stage > 0 and room == story_trial_room()
			spawn_enemy(true)
			boss_spawned = true
			boss_clock = 1.3
			return
		wave += 1
		prepare_wave()
	spawn_wave_batch()

func reinforcement_timeout() -> float:
	return maxf(1.5, 3.6 - (difficulty_round() - 1) * 0.12) if endless_mode else REINFORCEMENT_TIMEOUT

func reinforcements_ready() -> bool:
	if wave_spawned == rush_start: return spawn_clock <= 0.0
	var threshold: = 2 if is_intro_cellblock() else 3
	if endless_mode:
		threshold = mini(crowd.budget(self) / 2, floori(wave_batch_size() * 0.5))
	return spawn_clock <= 0.0 or (enemies.size() <= threshold and spawn_clock <= reinforcement_timeout() - REINFORCEMENT_GRACE)

func combat_depth() -> int:
	if endless_mode: return clampi(floori(float(difficulty_round() - 1) / 5.0), 0, 3)
	return 4 if replay_id >= 0 else clampi(rooms_cleared, 0, 2)

func node86() -> int:
	return stage * 5 + room

func region86(zone: int) -> int:
	return floori(float(zone) / 5.0)

func is_intro_cellblock() -> bool:
	return not endless_mode and stage == 0 and room == 0

func floor_cell(x: int, y: int) -> bool:
	var opening: = is_intro_cellblock()
	var first: = INTRO_ROOM_GRID.position if opening else WIDE_ROOM_CELL_MIN
	var end: = INTRO_ROOM_GRID.end if opening else WIDE_ROOM_CELL_END
	if y < first.y or y >= end.y or x < first.x or x >= end.x:
		return false
	if opening:
		return true
	var edge: = mini(x - first.x, end.x - 1 - x)
	var depth: = mini(y - first.y, end.y - 1 - y)
	var across: = absi(x - 13)
	var height: = absi(y - 6)
	if districts.k >= 5: return districts.shape(x - 13, y - 6)
	if dream.index >= 0: return dream.shape(across, height)
	if island_region >= 0: return archipelago.floor_shape(island_region, across, height)
	match stage:
		0:

			return edge + depth >= 3 and (edge >= 2 or height <= 9)
		1:

			return across <= 12 or height <= 10 or (across <= 26 and height <= 16)
		2:

			return across <= 6 or height <= 5 or edge + depth >= 13
		3:

			return height <= 9 or (across <= 7 or absi(across - 23) <= 5)
		_:

			return (across <= 10 or height <= 8 or (across <= 25 and height <= 16)) and edge + depth >= 2

func on_floor(p: Vector2, radius: float = 0.0) -> bool:


	var pad: = Vector2(radius, radius)
	var lo: = Vector2i(((p - pad - ARENA.position) / 40.0).floor())
	if not floor_cell(lo.x, lo.y): return false
	if radius == 0: return true
	var hi: = Vector2i(((p + pad - ARENA.position) / 40.0).floor())
	if hi.x != lo.x and not floor_cell(hi.x, lo.y): return false
	if hi.y != lo.y:
		if not floor_cell(lo.x, hi.y): return false
		if hi.x != lo.x and not floor_cell(hi.x, hi.y): return false
	if hi.x - lo.x > 1 or hi.y - lo.y > 1: return on_floor(p)
	return true

func safe_spawn(p: Vector2) -> Vector2:
	for i in range(30):
		if on_floor(p, 14.0): return p
		p = p.move_toward(Vector2(640, 390), 20.0)
	return Vector2(640, 390)

func nearest_player_floor(origin: Vector2) -> Vector2:
	var grid: = room_grid()
	var nearest_point: = WIDE_ARENA.get_center()
	var nearest_distance: = INF
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not floor_cell(x, y): continue
			var corner: = ARENA.position + Vector2(x, y) * 40.0
			var point: = origin.clamp(corner + Vector2(14, 14), corner + Vector2(26, 26))
			var distance: = origin.distance_squared_to(point)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_point = point
	return nearest_point

func move_actor(p: Vector2, delta: Vector2, radius: float) -> Vector2:
	var room_bounds: = INTRO_ROOM_BOUNDS if is_intro_cellblock() else WIDE_ARENA
	var bounds85: Rect2 = room_bounds.grow( - radius)
	var q85: Vector2 = p
	for axis85 in [0, 1]:
		var candidate85: Vector2 = q85
		candidate85[axis85] += delta[axis85]
		if q85[axis85] < bounds85.position[axis85]:
			candidate85[axis85] = maxf(q85[axis85], candidate85[axis85])
		elif q85[axis85] > bounds85.end[axis85]:
			candidate85[axis85] = minf(q85[axis85], candidate85[axis85])
		else:
			candidate85[axis85] = clampf(candidate85[axis85], bounds85.position[axis85], bounds85.end[axis85])
		if on_floor(candidate85, radius): q85 = candidate85
	return q85

func enemy_cell(position: Vector2) -> Vector2i:
	return Vector2i((position / 64.0).floor())

func enemy_neighborhoods() -> Dictionary:
	var cells: = {}
	for enemy in enemies:
		if enemy.hp <= 0.0: continue
		var cell: = enemy_cell(enemy.p)
		if not cells.has(cell):
			cells[cell] = []
		cells[cell].append(enemy)
	return cells

func move_enemy(p: Vector2, motion: Vector2) -> Vector2:
	var q = p + motion
	if on_floor(q, 6): return q
	var x = p + Vector2(motion.x, 0)
	if on_floor(x, 6): return x
	var y = p + Vector2(0, motion.y)
	if on_floor(y, 6): return y
	return p.move_toward(Vector2(640, 390), motion.length())

func _process(dt):
	if state != "play":
		swap_path.cancel_aim()
		twin.queued = false
		boss_link.cancel_request(false)
	if touch.enabled and ((state != "play" and (touch.stick >= 0 or touch.finger >= 0)) or (touch.menu >= 0 and state != touch.screen)):
		touch.reset(self)
	anim_time += dt
	# A slow frame loading the first upgrades must not skip the whole reveal.
	var rise_dt := minf(dt, 0.08)
	if levelup_fx > 0 and state in ["play", "awakening", "upgrade"]:
		levelup_fx = maxf(0, levelup_fx - rise_dt)
	fusion_reward.tick(self, minf(dt, 0.05))
	settings_clock84 = maxf(0.0, settings_clock84 - dt)
	if state == "play":
		update_combat_camera(dt)
		if destination == ULT_SHRINE_POSITION and near_ultimate_shrine(): destination = Vector2.INF
		elif destination.is_finite() and player.distance_to(destination) < (treats.REACH if destination_name in treats.NAMES else 52): destination = Vector2.INF
		notice_time83 = maxf(0.0, notice_time83 - dt)
	hit_pause_cd81 = maxf(0.0, hit_pause_cd81 - dt)
	hit_pause81 = maxf(0.0, hit_pause81 - dt)
	if state == "play":
		update_motes81(minf(dt, 0.05))
		xp_stars.pulse_left = maxf(0, xp_stars.pulse_left - dt)
		evolution_reward.tick(minf(dt, 0.05))
	var target_mix: = 0.0
	if state == "play": target_mix = 1.0 if boss_spawned and not exit_open else 0.4
	if state == "title": region_music.select(region_music.TITLE)
	if state == "memory_lord" and memory_lord.active() and not memory_lord.paused: target_mix = 1.0
	update_audio_focus(Time.get_ticks_msec())
	region_music.update(dt, target_mix)
	if passage.active():
		passage.tick(self,dt)
	elif state == "journal" and apprentice.replay != null:
		apprentice.replay.tick(self,minf(dt,0.05))
		if apprentice.replay.finished: apprentice.replay = null
	elif state == "memory_lord":
		memory_lord.tick(self, minf(dt, 0.05))
	elif state == "memory_room":
		past_mage.room.tick(self, minf(dt, 0.05))
	elif state == "first_spell":
		title_menu.first_spell.tick(self, minf(dt, 0.05))
	elif state == "clone_growth" and clone_growth.in_vault:
		clone_growth.vault.tick(self, minf(dt, 0.05))
	elif state == "awakening":
		awakening = maxf(0, awakening - rise_dt)
		if awakening <= 0.0: state = "upgrade"
	elif state == "play":
		arrival_fx = maxf(0.0, arrival_fx - dt)
		floor_intro = maxf(0.0, floor_intro - dt)
		var lesson_speed: = first_climb.speed(self, dt)
		step(minf(dt, 0.05) * (0.2 if hit_pause81 > 0.0 and options84.hitstop else lesson_speed), dt * lesson_speed)
	update_dungeon_lighting(dt)
	queue_redraw()

func _input(event):
	if passage.active() and (event is InputEventScreenDrag or event.is_pressed()):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		keyboard.pointer(self)
		if not touch.enabled:
			touch.enabled = true
			touch.reset(self)
		touch.handle(self, event)
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouse:
		if keyboard.active and event is InputEventMouseMotion and event.relative.is_zero_approx(): return
		keyboard.pointer(self)
		if event is InputEventMouseMotion:
			if state == "service" and is_shop_service(): shop_focus = -1
			if state == "upgrade": upgrade_focus = -1
		ui_cursor.position = make_input_local(event).position
		if not touch.enabled: ui_cursor.show()

func focused_card(key_index: int, count: int) -> int:
	if key_index >= 0 and key_index < count: return key_index
	for i in range(count):
		if card_rect(i).has_point(ui_cursor.position): return i
	return -1

func _unhandled_input(event):
	if event is InputEventMouseButton: keyboard.pointer(self)
	if event is InputEventKey and event.pressed:


		if last_pick_frame == Engine.get_process_frames():
			if state == "upgrade" and event.keycode in [KEY_SPACE, KEY_1, KEY_2, KEY_3]: return
			if state == "play" and event.keycode == KEY_SPACE: return
		if not keyboard.active and not event.echo:
			if state == "upgrade": upgrade_focus = maxi(0, focused_card(upgrade_focus, choices.size()))
			if state == "service" and is_shop_service(): shop_focus = focused_card(shop_focus, shop_stock.size())
		if not keyboard.handle(self, event): dispatch_input(event)
		keyboard.sync(self, state != "play", event.keycode)
	else:
		dispatch_input(event)

func dispatch_input(event):
	if passage.active() and event.is_pressed(): return
	if state == "memory_lord":
		memory_lord.handle(self, event)
		return
	if state == "shortcut_fee":
		title_menu.fee_input(self, event)
		return
	if state == "memory_room":
		past_mage.room.handle(self, event)
		return
	if state == "first_spell":
		title_menu.first_spell.handle(self, event)
		return
	if state == "clone_growth":
		clone_growth.handle(self, event)
		return
	if reforge_sets.handle(self, event): return
	if general_change.handle(self, event): return
	if past_mage.offered(self):
		if (event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F) or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and past_mage.button(self).has_point(make_input_local(event).position)):
			past_mage.challenge(self)
			return
	if state in ["reforge_slot", "reforge_element", "reforge_shape"] and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and sanctuary.BACK.has_point(make_input_local(event).position):
		reforge_back()
		return
	if forge.handle(self, event): return
	if title_menu.handle(self, event) or sanctuary.handle(self, event): return
	if merchant.handle(self, event): return
	if skins.handle(self, event): return
	if upgrade_guide.handle(self, event): return
	if collection.handle(self, event): return
	if atelier.handle(self, event): return
	if swap_path.keyboard(self, event): return
	if journal_input(event): return
	if state == "service" and is_shop_service() and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		for i in range(shop_stock.size()):
			if card_rect(i).has_point(make_input_local(event).position):
				toggle_product_hold(i)
				break
		return
	if state == "grimoire" and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var point: Vector2 = make_input_local(event).position
		if REACTION_TAB.has_point(point):
			reaction_page = not reaction_page
			return
		if reaction_page:
			if READY_FILTER.has_point(point) and grimoire_return != "title": build_pairs_only = not build_pairs_only
			if GRIMOIRE_CLOSE.has_point(point): state = grimoire_return
			return
	if state == "grimoire" and reaction_page and event is InputEventMouseButton: return
	if state == "upgrade" and not guardian_reward_pending and rerolls > 0 and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		for i in range(choices.size()):
			if card_rect(i).has_point(make_input_local(event).position):
				held_choice = -1 if held_choice == i else i
				return
	if field_input(event) or settings_pointer(event) or track_recipe_input(event): return
	if state == "meta" or (state == "loadout" and sanctuary.expanded):
		var row: = meta_top_row if state == "meta" else perk_top_row
		if event is InputEventMouseMotion and catalog_grab_offset >= 0.0:
			if event.button_mask & MOUSE_BUTTON_MASK_LEFT:
				scroll_catalog_to(make_input_local(event).position.y)
				return
			catalog_grab_offset = -1.0
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			catalog_grab_offset = -1.0
		if event is InputEventMouseButton and event.pressed:
			if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				set_catalog_row(row + (-1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1))
				return
			if event.button_index == MOUSE_BUTTON_LEFT:
				var track: = catalog_track()
				var point: Vector2 = make_input_local(event).position
				if track.grow(4).has_point(point):
					var thumb: = catalog_thumb()
					catalog_grab_offset = point.y - thumb.position.y if thumb.grow(2).has_point(point) else thumb.size.y * 0.5
					catalog_grab_offset = clampf(catalog_grab_offset, 0, thumb.size.y)
					scroll_catalog_to(point.y)
					return
		if event is InputEventKey and event.pressed and event.keycode in [KEY_HOME, KEY_END, KEY_PAGEUP, KEY_PAGEDOWN]:
			match event.keycode:
				KEY_HOME: set_catalog_row(0)
				KEY_END: set_catalog_row(catalog_max_row())
				KEY_PAGEUP: set_catalog_row(row - catalog_rows())
				KEY_PAGEDOWN: set_catalog_row(row + catalog_rows())
			return
		if event is InputEventKey and event.pressed and event.keycode in [KEY_UP, KEY_DOWN]:
			set_catalog_row(row + (-1 if event.keycode == KEY_UP else 1))
			return
	if OS.is_debug_build() and state == "title" and event is InputEventKey and event.pressed and event.keycode == KEY_F9:
		get_tree().change_scene_to_file("res://art_lab.tscn")
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if state == "loadout" and not sanctuary.expanded and meta.starter_kit_active and event.keycode >= KEY_1 and event.keycode <= KEY_4:
			kit_swap_slot = event.keycode - KEY_1
			sanctuary.editing = true
			return
		if state == "settings84":
			match event.keycode:
				KEY_HOME: click_settings84(RESET_SETTINGS.get_center())
				KEY_F:
					if settings_tab84 == 1: click_settings84(COMFORT_BUTTON.get_center())
				KEY_ESCAPE: close_settings842()
				KEY_TAB:
					if volume_drag >= 0: save_settings84()
					volume_drag = -1
					settings_tab84 = posmod(settings_tab84 + (-1 if event.shift_pressed else 1), 4)
					settings_focus842 = 0
				KEY_UP: settings_focus842 = posmod(settings_focus842 - 1, setting_rows84().size())
				KEY_DOWN: settings_focus842 = posmod(settings_focus842 + 1, setting_rows84().size())
				KEY_LEFT: change_setting842(settings_focus842, -1)
				KEY_RIGHT: change_setting842(settings_focus842, 1)
				KEY_SPACE:
					if has_slider(settings_focus842): toggle_volume(settings_focus842)
					else: change_setting842(settings_focus842, 1)
				KEY_ENTER:
					if display_pending842: apply_pending842()
			return
		if state == "worldmap86":
			if event.keycode in [KEY_TAB, KEY_ESCAPE]: state = "play"
			return
		if state == "play" and event.keycode == KEY_TAB and replay_id < 0 and not endless_mode:
			state = "worldmap86"
			return
		if event.keycode == KEY_TAB and (state == "pause" or (state == "play" and endless_mode)):
			open_stats()
			return
		if state == "stats84":
			if event.keycode in [KEY_ESCAPE, KEY_TAB]: state = stats_return
			return
		if state == "quit84":
			if event.keycode == KEY_ESCAPE: state = "pause"
			elif event.keycode == KEY_ENTER: climb_save.leave(self, true)
			return
		if state == "lore":
			if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_ESCAPE, KEY_F]: state = "archive"
			return
		if state == "archive":
			match event.keycode:
				KEY_F: state = "lore"
				KEY_LEFT, KEY_A: archive_index = maxi(0, archive_index - 1)
				KEY_RIGHT, KEY_D: archive_index = mini(maxi(0, meta.history.size() - 1), archive_index + 1)
				KEY_ESCAPE: state = "journal"
			return
		if state == "story":
			if event.keycode in [KEY_SPACE, KEY_ENTER]: advance_story()
			elif event.keycode == KEY_ESCAPE: state = story_return
			return
		if state in ["reforge_slot", "reforge_element", "reforge_shape"]:
			if event.keycode == KEY_ESCAPE:
				reforge_back()
			elif event.keycode >= KEY_1 and event.keycode <= KEY_6:
				var index = event.keycode - KEY_1
				if state == "reforge_slot" and index < spells.size(): prepare_reforge(index)
				elif state == "reforge_element" and index < ELEMENTS.size(): choose_reforge_element(index)
				elif state == "reforge_shape" and index < 3: commit_reforge_shape(["Bolt", "Orbit", "Field"][index])
			return
		if event.keycode == KEY_G:
			if state == "grimoire": state = grimoire_return
			elif state in ["title", "play", "upgrade", "pause"]:
				open_magic_book()
			return
		if state == "grimoire":
			if event.keycode in [KEY_ENTER, KEY_KP_ENTER] and grimoire_at_shrine and not reaction_page and grimoire_return == "play":
				for recipe in available_ults(spells):
					if recipe in visible_recipes():
						select_ultimate(recipe)
						break
			elif event.keycode == KEY_TAB:
				reaction_page = not reaction_page
			elif event.keycode == KEY_F and grimoire_return != "title":
				if reaction_page: build_pairs_only = not build_pairs_only
				else: ready_recipes_only = not ready_recipes_only
			elif event.keycode == KEY_BACKSPACE:
				recipe_filter = -1
				ready_recipes_only = false
				build_pairs_only = false
			elif not reaction_page and event.keycode >= KEY_1 and event.keycode <= KEY_6:
				var el: int = event.keycode - KEY_1
				recipe_filter = -1 if recipe_filter == el else el
			if event.keycode == KEY_ESCAPE: state = grimoire_return
			return
		if event.keycode == KEY_R and state == "play":
			if not event.shift_pressed and swap_path.directing:
				swap_path.release_aim(self, true)
			else:
				swap_path.cancel_aim()
				if event.shift_pressed and double_active: reposition_double()
				else: begin_time_double()
			return
		if event.keycode == KEY_E and state == "play":
			interact83()
			return
		if event.keycode == KEY_SPACE and state == "play":
			use_ultimate()
			return
		if state == "abandon82":
			if event.keycode == KEY_ESCAPE: state = "pause"
			elif event.keycode == KEY_ENTER: abandon_run82()
			return
		if state == "pause" and event.keycode == KEY_F5 and can_retire():
			climb_save.leave(self)
			return
		if state == "pause" and event.keycode == KEY_Q:
			state = "abandon82"
			return
		if event.keycode == KEY_ESCAPE:
			if state == "dead" and endless_mode:
				state = "title"
				return
			if state == "title" and title_more_open:
				title_more_open = false
				return
			if state in ["meta", "loadout", "archive"]:
				menu_notice = ""
				state = "journal" if state == "archive" else "title"
				return
			if state in ["play", "upgrade", "awakening"]:
				pause_return = state
				state = "pause"
				return
			elif state == "pause":
				state = pause_return
				return
		if state == "title" and not title_more_open and event.keycode in [KEY_M, KEY_ENTER, KEY_KP_ENTER]:
			title_menu.start(self)
			return
		if event.keycode == KEY_ENTER:
			if state == "dead" and endless_mode:
				retry_result()
				return
			elif state in ["dead", "win"]: state = "title"
		if state == "service":
			if event.keycode == KEY_ESCAPE:
				state = "play"
				special_offer83 = false
			elif is_shop_service() and event.keycode == KEY_F and not event.echo: toggle_product_hold(focused_card(shop_focus, shop_stock.size()))
			elif event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]: select_service(event.keycode - KEY_1)
			elif event.keycode == REROLL_KEY and is_shop_service(): reroll_shop()
			return
		if state == "upgrade":
			if choices.is_empty(): return
			if upgrade_focus < 0 or upgrade_focus >= choices.size(): upgrade_focus = 0
			if event.keycode == KEY_TAB and not guardian_reward_pending: upgrade_detail = not upgrade_detail
			elif event.keycode in [KEY_LEFT, KEY_A, KEY_UP, KEY_W]:
				upgrade_focus = posmod(upgrade_focus - 1, choices.size())
			elif event.keycode in [KEY_RIGHT, KEY_D, KEY_DOWN, KEY_S]:
				upgrade_focus = posmod(upgrade_focus + 1, choices.size())
			elif event.keycode == KEY_SPACE:
				select_upgrade(upgrade_focus)
				return
			elif event.keycode == KEY_F and not guardian_reward_pending and rerolls > 0:
				var hovered: = focused_card(upgrade_focus, choices.size())
				if hovered >= 0: held_choice = -1 if held_choice == hovered else hovered
			elif event.keycode >= KEY_1 and event.keycode <= KEY_3:
				select_upgrade(event.keycode - KEY_1)
			elif event.keycode == REROLL_KEY and rerolls > 0 and not guardian_reward_pending:
				reroll_choices()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var click87: Vector2 = make_input_local(event).position
		if not event.double_click and combat_click(click87, event.shift_pressed):
			get_viewport().set_input_as_handled()
			return
		if state == "play" and HUD_PAUSE_BOUNDS.has_point(click87):
			pause_return = state
			state = "pause"
			get_viewport().set_input_as_handled()
		elif state == "settings84":
			click_settings84(click87)
			get_viewport().set_input_as_handled()
		elif state == "stats84":
			if sanctuary.BACK.has_point(click87): state = stats_return
		elif state == "quit84":
			if ABANDON_YES82.has_point(click87): climb_save.leave(self, true)
			elif ABANDON_NO82.has_point(click87): state = "pause"
		elif state == "lore":
			state = "archive"
		elif state == "story":
			advance_story()
		elif state == "reforge_slot":
			for i in range(spells.size()):
				if reforge_view.slot_rect(i, spells.size()).has_point(click87): prepare_reforge(i);break
		elif state == "reforge_element":
			for i in range(ELEMENTS.size()):
				if reforge_view.element_rect(i).has_point(click87): choose_reforge_element(i);break
		elif state == "reforge_shape":
			for i in range(3):
				if reforge_view.shape_rect(i).has_point(click87): commit_reforge_shape(["Bolt", "Orbit", "Field"][i]);break
		elif state == "grimoire":
			if GRIMOIRE_CLOSE.has_point(click87):
				state = grimoire_return
				return
			for el in range(ELEMENTS.size()):
				if (grimoire_return == "title" or guidebook.show_all or recipe_filter >= 0) and element_filter_rect(el).has_point(click87):
					recipe_filter = -1 if recipe_filter == el else el
					return
			if grimoire_return != "title":
				var recipes: = visible_recipes()
				for index in range(recipes.size()):
					if grimoire_rect(index, recipes.size()).has_point(click87):
						var id: int = recipes[index]
						if recipes.size() <= 3 and guidebook.action_rect(grimoire_rect(index, recipes.size())).has_point(click87) and guidebook.can_mark(self, id):
							tracked_recipe = id
							choose_destination(ULT_SHRINE_POSITION, "합성 제단")
							return
						if id in available_ults(spells) and (grimoire_at_shrine or id in fused_ults or replay_id >= 0): select_ultimate(id)
						else: tracked_recipe = -1 if tracked_recipe == id else id
						break
		elif state == "pause":
			for pause_index84 in range(pause_count()):
				if pause_rect84(pause_index84).has_point(click87):
					match pause_index84:
						0: state = pause_return
						1: open_stats()
						2: open_settings84("pause")
						3:
							if can_retire(): climb_save.leave(self)
							else: state = "abandon82"
						4: state = "abandon82" if can_retire() else "quit84"
						5: state = "quit84"
					break
		elif state == "abandon82":
			if ABANDON_YES82.has_point(click87): abandon_run82()
			elif ABANDON_NO82.has_point(click87): state = "pause"
		elif state == "upgrade":
			if event.double_click or last_pick_frame == Engine.get_process_frames(): return
			if UPGRADE_DETAIL.has_point(click87) and not guardian_reward_pending:
				upgrade_detail = not upgrade_detail
				return
			if not guardian_reward_pending and rerolls > 0 and UPGRADE_REROLL.has_point(click87):
				reroll_choices()
				return
			for i in range(choices.size()):
				if card_rect(i).has_point(click87): select_upgrade(i);break
		elif state == "service":
			if is_shop_service() and event.double_click: return
			if is_shop_service() and SERVICE_CLOSE.has_point(click87):
				state = "play"
			elif is_shop_service() and SHOP_REROLL_RECT.has_point(click87):
				reroll_shop()
			else:
				for i in range(offer.size()):
					if card_rect(i).has_point(click87): select_service(i);break
		elif state in ["title", "meta", "loadout", "archive", "dead", "win"]: menu_click(click87, event.shift_pressed)

func pal_bonus(id: int) -> float:
	return collection.rewards.growth.bonus(self,id)

func base_walk_speed(bonus_speed := 0.0) -> float:
	return 245.0 * (speed_mult + bonus_speed) * (1.0 + pal_bonus(13) / 100.0)

func walk_speed() -> float:
	return base_walk_speed() * (0.75 if status_slow > 0 else 1.0)

func move_input() -> Vector2:
	if touch.stick >= 0: return touch.axis
	var right: = Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right")
	var left: = Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left")
	var down: = Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down")
	var up: = Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")
	return Vector2(float(right) - float(left), float(down) - float(up))

func step(dt, combat_seconds: float = -1.0):
	if past_mage.meet(self): return
	swap_path.recent_time = maxf(0, swap_path.recent_time - dt)
	tower_echo.flash = maxf(0, tower_echo.flash - dt)
	mirror.tick(dt)
	boss_hit_grace = maxf(0, boss_hit_grace - dt)
	seal_mob_grace = maxf(0.0, seal_mob_grace - dt)
	boss_trail_delay = maxf(0, boss_trail_delay - dt)
	tick_recovery(dt)
	update_region_device(dt)
	helper.tick(self, dt)
	phase_guard = maxf(0.0, phase_guard - dt)
	ult_cooldown = maxf(0.0, ult_cooldown - dt)
	if ult_fx > 0.0:
		if not room_clear: ult_traits.tick(self, minf(dt, ult_fx))
		ult_fx = maxf(0.0, ult_fx - dt)
		while ult_pulses > 0 and ult_fx <= ULT_DURATION * ult_pulses / ULT_WAVES:
			ult_pulses -= 1
			if not room_clear:
				ultimate_pulse(ult_last, ult_elements, ult_damage * 0.2, false)
				if ult_pulses == 0:
					ultimate_finisher(ult_last, ult_damage, ultimate_radius(ult_last))
					if first_climb.inaugural and ult_last == chest_ult and ult_last not in fused_ults and not boss_spawned:
						if level == 2: first_climb.gather_choice(self)
						if options84.hints and notice_time83<=0: announce83("Grow your spells to awaken this ultimate" if options84.english else "주문을 키우면 이 궁극기가 깨어나요")
	update_ultimate_echo(dt)
	impact_pulse = maxf(0.0, impact_pulse - dt * 5.0)
	ultimate_notice = maxf(0.0, ultimate_notice - dt)
	for u in available_ults(spells):
		if u == reforge_target or (u == chest_ult and u not in fused_ults):
			if u not in fused_ults: awaken_ultimate(u)
			if u == reforge_target: reforge_target = -1
			equipped_ult = u
			if tracked_recipe == u: tracked_recipe = -1
		elif not u in known_ults:
			known_ults.append(u)
			last_unlocked = u
			ultimate_notice = 2.8
			sfx("reward")
	if equipped_ult < 0: equipped_ult = ultimate_kind(spells)
	clear_banner = maxf(0.0, clear_banner - dt)
	for visual in spell_visuals: visual.life -= dt
	spell_visuals = spell_visuals.filter( func(visual): return visual.life > 0.0)
	for fx in cast_fx: fx.life -= dt
	cast_fx = cast_fx.filter( func(fx): return fx.life > 0.0)
	pure_surge.tick(self, dt)
	update_echo_hazards(dt)

	if room == LAST_ZONE83 or guardian_started or endless_mode or stage > 0:
		update_biome82(dt)
	elapsed += dt
	cues.tick(self, dt)
	rhythm.tick(dt)
	signal_mail.tick(self,dt)
	if challenge_wave == 2: altar.time_left = maxf(0, altar.time_left - dt)
	feedback.tick(dt)
	pop.tick(self, dt)
	boss_release.tick(self, dt)
	pincer.tick(dt)
	if not room_clear:
		if status_burn > 0.0:
			cues.log_loss(self, "화상", 2.0 * dt)
			hp -= 2.0 * dt
			damage_taken += 2.0 * dt
		if status_poison > 0.0:
			cues.log_loss(self, "중독", 3.0 * dt)
			hp -= 3.0 * dt
			damage_taken += 3.0 * dt
	status_slow = maxf(0.0, status_slow - dt)
	status_burn = maxf(0.0, status_burn - dt)
	status_poison = maxf(0.0, status_poison - dt)
	var dir: = portal_guide.direction(self, swap_path.movement(self, move_input(), dt))
	moving = dir.length_squared() > 0.0
	first_climb.tick(self, dt)
	if dir.x != 0.0: facing_left = dir.x < 0.0
	if moving: dir = dir.limit_length(1.0)
	hit_flash = maxf(0.0, hit_flash - dt)
	trail_clock -= dt
	for a in afterimages: a.life -= dt
	afterimages = afterimages.filter( func(a): return a.life > 0.0)
	for t in damage_texts:
		t.life -= dt
		if not t.get("damage", false): t.p.y -= 30.0 * dt
	damage_texts = damage_texts.filter( func(t): return t.life > 0.0)
	var before_step: Vector2 = player
	player = move_actor(player, dir * walk_speed() * dt, 13.0)
	if swap_path.directing: swap_path.follow_movement(player - before_step)
	gait.advance(player - before_step)
	if portal_guide.arrived(self, before_step):
		passage.begin(self,false)
		return
	if gait.frame != MageStride.IDLE and trail_clock <= 0.0:
		afterimages.append({"p": player, "life": 0.32, "frame": gait.frame, "row": gait.row, "flip": gait.flipped()})
		if afterimages.size() > 8: afterimages.pop_front()
		trail_clock = 0.045
	star_loop.tick(self, dt)
	treats.tick(self, dt)
	if not room_clear: update_room_spawns(combat_seconds if endless_mode and combat_seconds >= 0.0 else dt)
	if not room_clear:
		bloom.update(self, dt)
		for spell in spells:
			spell.clock -= dt
			if spell.clock <= 0.0 and not first_climb.holding_first_cast(self):
				spell.clock = cast_period85(int(spell.power))
				cast(spell)
	update_time_double(dt)
	collection.rewards.combat.tick(self,collection.rewards,dt)
	clone_growth.tick(self, dt)
	training.tick(self, dt)
	inheritance.tick(self, dt)
	past_mage.update(self, dt)
	var cast_dt: float = dt * BOSS_CAST_RATE if endless_mode and boss_exposure <= 0 and phase_guard <= 0 else dt
	boss_clock -= cast_dt
	boss_exposure = maxf(0.0, boss_exposure - dt)
	clock_echo.tick(self, dt)
	boss_link.opening = maxf(0, boss_link.opening - dt)
	boss_link.tick_strike(self, dt)
	if not boss_pending.is_empty():
		boss_pending.time -= dt
		if boss_pending.time <= 0:
			if player.distance_to(boss_pending.p) < boss_pending.radius: take_boss_hit(boss_pending.damage)
			elif mirror.bait > 0 and double_position.distance_to(boss_pending.p) < boss_pending.radius: mirror.resolve(self, double_position, int(boss_pending.element))
			burst(boss_pending.p, boss_pending.radius, Color("ff556e"))
			boss_pending.clear()
	tick_contact(dt)
	var neighborhoods: = enemy_neighborhoods()
	for e in enemies:
		if e.hp <= 0: continue
		e["freeze"] = maxf(0.0, float(e.get("freeze", 0.0)) - dt)
		e.flash = maxf(0.0, float(e.get("flash", 0.0)) - dt)
		e.slow = maxf(0.0, e.slow - dt)
		e.poison = maxf(0.0, e.poison - dt)
		e.burn = maxf(0.0, e.burn - dt)
		if e.has("flare_damage"):
			damage_with_leech(e, e.flare_damage, float(e.get("burn_leech", 0.0)))
			e.erase("flare_damage")
		if e.burn > 0: damage_with_leech(e, 5.0 * dt, float(e.get("burn_leech", 0.0)))
		e["reaction_cd"] = maxf(0.0, float(e.get("reaction_cd", 0.0)) - dt)
		if e.poison > 0: damage_with_leech(e, (8.0 + float(e.get("poison_power", 0.0)) * int(e.get("venom", 0))) * dt, float(e.get("poison_leech", 0.0)))
		else:
			e["venom"] = 0
			e.erase("contagious")
		if e.burn <= 0:
			e["heat"] = 0
			if e.get("ignited", false): e.ignited = false
		if e.slow <= 0: e["chill"] = 0
		e["attack_release"] = maxf(0.0, float(e.get("attack_release", 0.0)) - dt)
		if e.get("short_frost", false) and (e.freeze <= 0 or e.freeze > 0.6): e.short_frost = false
		if e.hp <= 0 or (e.freeze > 0.0 and not e.boss): continue
		if e.boss and endless_mode: royal.record(self, e, dt)
		if e.boss and seal_locked:
			if crown.id >= 0:
				if summit.live(self):
					if phase_guard <= 0 and summit.update(self, e, dt): complete_clone_seal()
				elif phase_guard <= 0 and crown.update(self, e, dt):
					complete_clone_seal(sovereign.return_origin() if crown == sovereign else Vector2.INF)
				continue
			if island_region >= 0 and island_region != 1:
				if phase_guard <= 0:
					if island_seal.update(self, e, dt):
						var source: = Vector2.INF
						if island_region == 0: source = island_seal.reef.hit - Vector2(0, 24)
						elif island_region == 2: source = island_seal.anchors[1]
						elif island_region == 6: source = island_seal.aim
						complete_clone_seal(source)
					elif boss_clock <= 0: archipelago.volley(self, e, island_region)
				continue
			if island_region == 1:
				seal_retry -= dt
				if phase_guard <= 0 and seal_retry <= 0 and boss_counter_regions.is_empty():
					archipelago.signature(self, e, island_region)
				continue
			if stage == 3 and boss_phase == 2:
				if phase_guard <= 0: duels.slam(self, e, dt)
				continue
			if stage in [1, 2]:
				if phase_guard <= 0: update_first_tower_seal(e, dt)
				continue
			if stage > 0 and phase_guard <= 0 and update_clone_seal(dt): continue
			seal_retry -= dt
			if phase_guard <= 0 and seal_retry <= 0 and boss_counter_regions.is_empty():
				var patterns: Array = SEAL_PATTERNS[stage]
				if teaching_seal():
					start_hammer_lesson()
				else:
					mirror.cast_pattern(self, e, patterns[(boss_phase - 1) % patterns.size()])
				for mark in boss_counter_regions: mark["seal"] = stage == 0
				seal_retry = 4.0 if stage == 0 else 6.0
			continue
		if e.boss and boss_exposure > 0.0:
			continue
		if e.boss and endless_mode:
			if stage == 4 and crown.id < 0 and island_region < 0:
				if not e.has("footprints"): e.footprints = []
				var path: Array = e.footprints
				if path.is_empty() or player.distance_to(path.back()) >= 90:
					path.append(player)
					if path.size() > 3: path.pop_front()
			if e.get("major_casting", false):
				if not boss_counter_regions.is_empty(): continue
				e.erase("major_casting")
				e.erase("dive_stun")
			e["major_clock"] = float(e.get("major_clock", 0.7)) - cast_dt
			if e.major_clock <= 0 and phase_guard <= 0 and boss_counter_regions.is_empty() and not guardian_volley_pending and warden_charge_time <= 0 and float(e.get("attack_windup", 0)) <= 0:
				if sequences.due(self, e):
					sequences.cast(self, e)
					continue
				if crown.id >= 0 and royal.due(self, e):
					royal.cast(self, e)
				elif reef_net.due(self, e):
					reef_net.cast(self, e)
				elif clockfall.due(self, e):
					clockfall.cast(self, e)
				elif crown.id >= 0 and dream_lights.due(self, e):
					dream_lights.cast(self, e)
				elif crown == upper and upper.dives.due(self, e):
					upper.dives.cast(self, e)
				elif crown == upper and upper.strokes.due(self, e):
					upper.strokes.cast(self, e)
				elif crown.id >= 0:
					crown.signature(self, e)
					crown.Pursuit.prime(self)
				elif island_region >= 0:
					archipelago.signature(self, e, island_region)
				elif mirror.pattern_cursor % 2 == (0 if stage == 0 else 1):
					mirror.cast_pattern(self, e, stage * 3 + (mirror.pattern_cursor / 2) % 3)
				else:
					mirror.armed_cast = -1
					cast_boss_major(e)
				if tower_floor() > 180 and crown.id < 0:

					var heading: Vector2 = e.p.direction_to(player)
					if heading.is_zero_approx(): heading = Vector2.RIGHT
					for side in [-1, 1]:
						archipelago.launch(self, e.p, heading.rotated(side * 0.36) * 195, tower_echo.region(tower_floor()) % 10)
				mirror.pattern_cursor += 1
				continue
		if e.boss and crown.id < 0 and stage == 0 and replay_id < 0:
			update_warden_attack(e, dt)
			continue
		var delta = player - e.p
		var speed = float(e.speed) * (0.48 if e.slow > 0 else 1.0) * (1.25 if e.type == "Hound" and sin(elapsed * 3.0 + e.p.x * 0.02) > 0.75 else 1.0)
		var casting: bool = not e.boss and e.type in RANGED_ENEMIES
		if not e.boss and update_enemy_attack(e, delta, casting, dt):
			continue
		if not e.boss and combat_depth() >= 1:
			e["skill85"] = float(e.get("skill85", 3.0)) - dt
			if e.type == "Cultist" and e.skill85 <= 0.0:
				e.skill85 = 4.5
				for ally85 in enemies:
					if not is_same(ally85, e) and ally85.hp > 0 and not ally85.boss and ally85.p.distance_squared_to(e.p) < 145.0 * 145.0:
						ally85.hp = minf(ally85.max, ally85.hp + ally85.max * 0.04)
				burst(e.p - Vector2(0, 18), 24.0, Color("77c9a1"))
		var steering = delta.normalized()
		if e.get("familiar", -1) >= familiars.DREAM_START:
			steering = familiars.approach(e.familiar, steering, delta.length(), elapsed + e.get("stride", 0.0))
		if not e.boss:
			var separation = Vector2.ZERO
			var cell: = enemy_cell(e.p)
			for y in range(-1, 2):
				for x in range(-1, 2):
					for other in neighborhoods.get(cell + Vector2i(x, y), []):
						if is_same(other, e) or other.hp <= 0: continue
						var gap: Vector2 = e.p - other.p
						var distance_sq: = gap.length_squared()
						if distance_sq > 0.0001 and distance_sq < 1296.0:
							separation += gap * (1.0 / sqrt(distance_sq) - 1.0 / 36.0)
			steering = (steering + separation.limit_length(1.0) * 0.8).limit_length(1.0)
		if not e.boss or boss_clock > 0.43 or phase_guard > 0.0:
			var previous: Vector2 = e.p
			e.p = move_enemy(e.p, steering * speed * enemy_mult * dt)
			if not e.boss and boss_spawned and dt > 0 and (seal_locked or boss_link.opening > 0):
				e["pursuit"] = (e.p - previous) / dt
		if e.boss and boss_hit_grace <= 0 and e.hp > 0 and delta.length() < e.r + 13: take_damage(18.0 * pow(1.2, combat_depth()) * dt, -1, false, "보스 접촉")
		if e.boss and boss_clock <= 0.0 and phase_guard <= 0.0:
			e["attack_aim"] = delta.normalized()
			e["attack_release"] = 0.24
		if e.boss and guardian_started and boss_clock <= 0.0 and phase_guard <= 0.0:
			boss_clock = 3.75 if stage == 4 else 2.45
			guardian_cast(e.p)
		elif e.boss and crown.id >= 0 and boss_clock <= 0 and phase_guard <= 0:
			crown.volley(self, e)
		elif e.boss and island_region >= 0 and boss_clock <= 0.0 and phase_guard <= 0.0:
			archipelago.volley(self, e, island_region)
		elif e.boss and endless_mode and boss_clock <= 0.0 and phase_guard <= 0.0:
			var variation: = next_endless_boss_variation(2)
			if variation >= 0:
				cast_endless_boss_variation(variation)
			elif variation == -1:
				boss_clock = 3.0
				cast_finale_signature()
			else:
				boss_clock = maxf(1.65, 2.15 - 0.18 * boss_phase)
				boss_cast(e)
		elif e.boss and is_campaign_finale() and boss_clock <= 0.0 and phase_guard <= 0.0:
			finale_cast_count += 1
			if finale_cast_count % 2 == 1:
				boss_clock = 3.0
				cast_finale_signature()
			else:
				boss_clock = maxf(1.65, 2.15 - 0.18 * boss_phase)
				boss_cast(e)
		elif e.boss and boss_clock <= 0 and phase_guard <= 0.0:
			boss_clock = (1.95 - boss_phase * 0.28) * (0.8 if stage == 4 and "time" in echo_record.get("contracts", []) else 1.0)
			boss_cast(e)
			if (boss_phase > 0 or stage > 0) and boss_pending.is_empty():
				boss_pending = {"p": player, "time": 0.85, "radius": 65.0 + stage * 7, "damage": (12.0 + stage * 2) * 2.0, "element": mirror.REGION_ELEMENT[stage]}
				sfx("threat")

	if seal_locked: seal_pressure.watch(self, dt)
	var projectile_cells: Dictionary = enemy_neighborhoods() if shots.any( func(shot): return not shot.hostile) else {}
	for shot in shots:
		var origin: Vector2 = shot.p
		if shot.has("practice"):
			first_climb.move_spark(self, shot)
			continue
		var flight_dt: float = dt
		if shot.has("frost_time"):
			flight_dt = maxf(0, dt - shot.frost_time)
			shot.frost_time -= dt
			if shot.frost_time <= 0: shot.erase("frost_time")
		if shot.has("flight"): upper.steer(shot, flight_dt)
		shot.p += shot.v * flight_dt
		shot.life -= flight_dt
		if shot.hostile:
			if mirror.bait > 0 and (shot.get("boss_shot", false) or shot.get("guardian_volley", false)) and not origin.is_equal_approx(shot.p):
				var contact: = Geometry2D.get_closest_point_to_segment(double_position, origin, shot.p)
				if contact.distance_to(double_position) < shot.r + 18 and player.distance_to(contact) > shot.r + 12 and mirror.resolve(self, contact, int(shot.element)):
					shot.life = 0
					continue
			if clone_growth.absorb(self, shot, origin):
				shot.life = 0
				continue

			if ult_fx > 0 and ult_last == 15 and not room_clear and ult_traits.block(self, shot, origin):
				shot.life = 0
				continue
			if pincer.block(self, shot, origin):
				shot.life = 0
				continue
			if shot.p.distance_squared_to(player) < pow(shot.r + 12.0, 2.0):
				if shot.get("guardian_volley", false): boss_pattern_hit = true
				if shot.get("boss_shot", false) or shot.get("guardian_volley", false):
					take_boss_hit(shot.damage, int(shot.get("element", -1)))
				else:
					take_damage(shot.damage, int(shot.get("element", -1)), false, "과거의 나" if shot.get("rival", false) else "적 투사체")
				shot.life = 0.0
		else:
			resolve_spell_projectile(shot, origin, projectile_cells)
	shots = shots.filter( func(s): return s.life > 0)
	if guardian_volley_pending and not shots.any( func(shot): return shot.get("guardian_volley", false)):
		guardian_volley_pending = false
		if not boss_pattern_hit: expose_boss()
	for e in enemies:
		if e.boss:
			var fraction: = clampf(float(e.hp) / e.max, 0, 1)
			if boss_trail_delay <= 0: boss_health_trail = move_toward(boss_health_trail, fraction, dt * 0.55)
			var thresholds = boss_thresholds()
			if seal_locked:
				e.hp = e.max * thresholds[boss_phase - 1]
			elif phase_guard <= 0.0 and boss_phase < thresholds.size() and e.hp <= e.max * thresholds[boss_phase]:
				e.hp = e.max * thresholds[boss_phase]
				boss_phase += 1
				e["major_clock"] = 0.3
				phase_guard = 1.2
				clock_echo.clear()
				boss_link.reset()
				seal_locked = endless_mode
				if seal_locked:
					boss_hit_grace = phase_guard
					mirror.feedback_time = 0
					sfx("ward")
					if not double_active:
						double_position = double_landing()
						double_active = true
					if replay_id < 0 and tower_floor() % TOWER_SPAN == 0 and boss_phase == 2:
						summit.begin(self, e)
					elif crown.id >= 0: crown.begin(self, e)
					elif island_region >= 0: island_seal.begin(self)
					elif stage > 0: prepare_clone_seal(e)
					seal_pressure.begin(self)
					if stage != 0 and cues.teaching(self): cues.seal(self)
					seal_mob_grace = 0.0
					seal_retry = 0.0
					double_recharge = 0.0
					mirror.bait = 0
					e.erase("major_casting")
					guardian_volley_pending = false
					echo_hazards.clear()
				boss_clock = phase_guard + 0.85
				shots = shots.filter( func(sh): return not sh.hostile)
				boss_pending.clear()
				biome_marks82.clear()
				boss_exposure = 0.0
				if stage == 0 and replay_id < 0:
					warden_charge_time = 0.0
					e["attack_windup"] = 0.0
					e["attack_release"] = 0.0
					e.erase("warden_attack")
					e.erase("copy_power")
				boss_counter_regions.clear()
				if is_campaign_finale():
					finale_cast_count = 0
					finale_last_target = Vector2.ZERO
				echo_ult_warning = 0.0
				burst(e.p, 120.0, Color("e4c18a"))
			elif phase_guard > 0.0:
				var floor_hp = e.max * thresholds[boss_phase - 1] if boss_phase > 0 else e.max
				e.hp = maxf(e.hp, floor_hp)
			if e.hp > 0: e.erase("legacy_finish")
	var portal_opened: = false
	for i in range(enemies.size() - 1, -1, -1):
		var e = enemies[i]
		if e.hp <= 0:
			kills += 1
			if e.get("legacy_finish", false): past_mage.legacy_kills += 1
			if not e.boss:
				if ult_fx > 0 and ult_last == 7 and e.poison > 0: ult_traits.bloom(e.p)
				rhythm.kill(self)
				helper.kill(self)
				feedback.defeated(self, int(e.get("last_element", 2)))
			collection.record(self, "kill")
			collection.record_field_kill(self, e)
			collection.record(self, "hunt%d" % int(e.get("last_element", -1)))
			if stage == 2: essence83 += 1
			if e.get("map_event", false):
				event_remaining -= 1
			if e.get("trial83", false):
				device.victory(self, e)
				helper.start(self)
			traits.on_defeat(self, e)
			if e.boss:
				var drop: Vector2 = upper.dives.loot_floor(self, e.p) if e.has("dive_phase") else e.p
				mirror.award_bounty(self, drop)
				if endless_mode and replay_id < 0:
					inheritance.reward(boss_legacy())
					if crown == upper: upper.award(self)
					elif crown == sovereign: sovereign.award(self)
				bosses_killed += 1
				collection.record(self, "boss")
				collection.rewards.celebrate(self)
				var duration: float = maxf(0, elapsed - boss_start_time)
				if endless_mode: feedback.victory(duration, is_equal_approx(boss_start_damage, damage_taken))
				if fastest_boss < 0 or duration < fastest_boss: fastest_boss = duration
				if is_equal_approx(boss_start_damage, damage_taken):
					flawless_bosses += 1
					collection.record(self, "clean%d" % stage)
				hit_pause81 = 0.11
				hit_pause_cd81 = 0.5
				impact_pulse = 1.0
				boss_release.defeat(self, e)
				boss_link.reset()
				if options84.particles > 0: spawn_motes81(e.p, Color("ffe0a1"), 12, true)
				sfx("clear")
				gems.append({"p": drop, "value": 12 if guardian_started else 25 + stage * 5, "tier": 3, "kind": "xp", "speed": 0.0, "boss_drop": true})
				gems.append({"p": drop + Vector2(20, 0), "value": 18 if guardian_started else 30, "tier": 3, "kind": "loot", "speed": 0.0, "boss_drop": true})
			elif e.get("portal_reinforcement", false):
				collection.record(self, "late")
				if rng.randf() < (PORTAL_XP_CHANCE if endless_mode else 0.01):
					gems.append({"p": e.p, "value": 1, "tier": 0, "kind": "xp", "speed": 0.0})
				if rng.randf() < 0.002: pop.credit(self, e.p, gain_gold(1))
			elif e.elite:
				elite_kills += 1
				collection.record(self, "elite")
				gems.append({"p": e.p, "value": 6 + stage * 2, "tier": 2, "kind": "xp", "speed": 0.0})
				gems.append({"p": e.p + Vector2(18, 0), "value": 8 + stage * 3, "tier": 2, "kind": "loot", "speed": 0.0})
			else:
				if rng.randf() < 0.28: pop.credit(self, e.p, gain_gold(1))
				gems.append({"p": e.p, "value": 1, "tier": 0, "kind": "xp", "speed": 0.0})
			var magnet_chance: = BOSS_MAGNET_DROP_CHANCE if e.boss else (ELITE_MAGNET_DROP_CHANCE if e.elite else 0.0)
			if magnet_chance > 0.0 and rng.randf() < magnet_chance:
				crowd.magnet(self, safe_spawn(e.p + Vector2(-24, 0)))
			if e.boss:
				open_exit(e.p)
				portal_opened = true
				boss_spawned = false
				shots = shots.filter( func(shot): return not shot.hostile)
				biome_marks82.clear()
				echo_hazards.clear()
				echo_ult_warning = 0.0
				boss_exposure = 0.0
				boss_pending.clear()
				boss_counter_regions.clear()
				guardian_volley_pending = false
			else:
				pop.drop(self, e.p, int(e.get("last_element", 2)), e.elite, e.get("push_dir", Vector2.ZERO) if e.get("flash", 0) > 0 else Vector2.ZERO)
			enemies.remove_at(i)
	star_lane.gather(self)
	rhythm.play_cue(self)
	if active_encounter_index >= 0 and event_remaining == 0:
		if challenge_wave == 1:
			challenge_wave = 2
			altar.second_wave(self)
			spawn_challenge_wave()
		else:
			claim_map_event()
	crowd.merge_xp(self)
	var pickup_range: = xp_pickup_range()
	for i in range(gems.size() - 1, -1, -1):
		var drop: Dictionary = gems[i]
		if drop.kind != "magnet" or player.distance_squared_to(drop.p) >= 24.0 * 24.0: continue
		gems.remove_at(i)
		for item in gems:
			if item.kind != "magnet": item["magnetized"] = true
		sfx("magnet")
	for i in range(gems.size() - 1, -1, -1):
		var g: Dictionary = gems[i]
		if g.kind == "magnet": continue
		if g.get("magnetized", false):
			g.speed = maxf(1650.0, player.distance_to(g.p) * 4.0)
		elif g.speed > 0 or player.distance_squared_to(g.p) < pickup_range * pickup_range:
			g.speed = minf(600.0, g.speed + dt * 1500.0)
		if g.speed > 0.0:
			g.p = g.p.move_toward(player, g.speed * dt)
		if g.p.distance_squared_to(player) < 17.0 * 17.0:
			take_drop(g)
			gems.remove_at(i)
	for s in sparks: s.life -= dt
	sparks = sparks.filter( func(s): return s.life > 0)
	if hp <= 0 and not clone_growth.sacrifice(self):
		if revives > 0:
			revives -= 1
			cues.hits.clear()
			hp = max_hp * maxf(0.5, rate(16))
			status_burn = 0.0
			status_poison = 0.0
			shots = shots.filter( func(sh): return not sh.hostile)
			burst(player, 90, Color("e2e5ec"))
		else: finish(false);return
	if portal_opened: climb_save.capture(self)
	if clone_growth.collect_stone(self, dt): return
	if not first_climb.opening_step(self, dt): process_level_gain(false)
	play_cast_sound()

func process_level_gain(queued: bool):
	if state != "play" or xp < needed() or elapsed + 1e-06 < next_card_at: return
	var passive := training_complete()
	if not queued and not passive:
		if boss_link.opportunity(self) and (swap_path.directing or swap_path.aiming or boss_link.queued or boss_link.can_buffer(self)): return
		if options84.skill_fx:
			if boss_release.broken > 0 or boss_link.strike_time > 0 or pincer.finishing(): return
			if twin.rush.flying(self, twin) and twin.age < twin.rush.TRAVEL: return
	xp -= needed()
	xp_stars.pulse_left = 0
	level += 1
	levelup_fx = LevelRise.DURATION
	sfx("rise", 1.08 if queued else 1.0)
	if not passive:
		slot_choices.clear()
		make_choices()
	if passive or choices.is_empty():
		apply_passive_growth()
		return
	level_growth()
	if queued:
		# Keep chained picks responsive. The new level animates on the next card header.
		state = "upgrade"
	else:
		awakening = LevelRise.lift_time(self)
		state = "awakening"

func resolve_spell_projectile(shot: Dictionary, origin: Vector2, cells: Dictionary):
	var end: Vector2 = shot.p
	var padding: = Vector2.ONE * (float(shot.r) + 28.0)
	var first: = enemy_cell(origin.min(end) - padding)
	var last: = enemy_cell(origin.max(end) + padding)
	var contacts: Array = []
	var already_hit: Array = shot.get("hit_targets", [])
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1):
			for enemy in cells.get(Vector2i(x, y), []):
				if enemy.boss and seal_locked and not gear_targetable(): continue
				if enemy.hp <= 0 or already_hit.any( func(previous): return is_same(previous, enemy)): continue
				var nearest_point: = origin if origin.is_equal_approx(end) else Geometry2D.get_closest_point_to_segment(enemy.p, origin, end)
				var reach: float = shot.r + enemy.r
				if nearest_point.distance_squared_to(enemy.p) < reach * reach:
					contacts.append({"enemy": enemy, "distance": origin.distance_squared_to(nearest_point)})
	contacts.sort_custom( func(left, right): return left.distance < right.distance)
	for contact in contacts:
		var enemy: Dictionary = contact.enemy
		if enemy.hp <= 0: continue
		if shot.get("woven", false):
			if enemy.boss and seal_locked: continue
			var before: float = enemy.hp
			damage_with_leech(enemy, shot.damage, 0)
			double_damage += maxf(0, before - maxf(0, enemy.hp))
			enemy.last_element = shot.element
			enemy.flash = 0.14
			add_player_visual(enemy.p, shot.element, "impact", 34, 0.22)
		else:
			hit(enemy, shot.damage, shot.spell, shot.v.normalized())
		if int(shot.get("pierce", 0)) == 0:
			shot.life = 0.0
			return
		shot.pierce -= 1
		already_hit.append(enemy)
		shot["hit_targets"] = already_hit

func take_drop(drop: Dictionary):
	if drop.kind == "loot":
		pop.credit(self, player, gain_gold(drop.value))
		loot_count += 1
		if options84.particles <= 0: sfx("coin")
	elif drop.kind == "xp":
		receive_xp(drop.value)
		if drop.tier >= 2: burst(player, 36, Color("e3b7ff"))

# Difficulty, run bonuses and pet bonuses are three percentage factors.
# Keep all six decimal places and remove binary drift before taking whole units.
func reward_total(remainder: float, earned: float) -> float:
	return roundf((remainder + earned) * 1000000.0) / 1000000.0

func xp_progress() -> float:
	return xp + xp_fraction

func receive_xp(amount: int) -> int:
	return settle_xp(amount * xp_gain_multiplier())

func settle_xp(earned := 0.0) -> int:
	if earned > 0: xp_stars.collect(xp_progress())
	var total := reward_total(xp_fraction, earned)
	var whole := floori(total)
	xp += whole
	xp_fraction = total - whole
	return whole

func xp_gain_multiplier(extra := 0.0) -> float:
	return run_difficulty * (1.0 + run_xp_bonus + extra + 0.04 * rank46(4) + rate(20)) * (1.0+pal_bonus(12)/100.0)

func xp_pickup_range() -> float:
	return 105.0 + 10.0 * rank46(5) + pickup_bonus + pal_bonus(10)

func needed() -> int:
	if level <= 2: return 3 if level == 1 else 6
	var base: int = 5 + level * 3
	if not endless_mode: return base

	var growth: = clampi(level - 10, 0, 90)
	return base + roundi(growth * growth / 25.0)

func spawn_enemy(boss, event_spawn: bool = false, side: int = -1, formation_index: int = 0, portal_reinforcement: bool = false, seat: = Vector2.INF):
	var direction: int = side if side >= 0 else rng.randi_range(0, 3)
	var cardinal: Vector2 = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN][direction]
	var local_offset: = cardinal * rng.randf_range(315.0, 455.0) + cardinal.orthogonal() * rng.randf_range(-190.0, 190.0)

	var p: Vector2 = seat
	if not seat.is_finite():
		var bounds: Rect2 = (INTRO_ROOM_BOUNDS if is_intro_cellblock() else WIDE_ARENA).grow(-45.0)
		p = (player + local_offset).clamp(bounds.position, bounds.end)
		if p.distance_squared_to(player) < 225.0 * 225.0:
			p = (player - local_offset).clamp(bounds.position, bounds.end)
	if boss:
		mirror.reset_boss()
		boss_health_trail = 1.0
		boss_trail_delay = 0.0
		boss_hit_grace = 0.0
		boss_start_time = elapsed
		boss_start_damage = damage_taken
		var default_position: = Vector2(640, 296 if guardian_started or is_campaign_finale() else 190)
		if player.distance_to(default_position) < 500.0: p = default_position
	elif not portal_reinforcement and is_intro_cellblock() and wave_spawned < CELLBLOCK_SPAWNS.size():
		var spot: Vector2 = CELLBLOCK_SPAWNS[posmod(wave_spawned + (2 if wave > 1 else 0), CELLBLOCK_SPAWNS.size())]
		if player.distance_to(spot) < 630.0 and player.distance_to(spot) > 125.0: p = spot
	if not seat.is_finite(): p = safe_spawn(p)
	var depth86: = combat_depth()
	var health = (240.0 + depth86 * 180.0) if boss else (22.0 + depth86 * 12.0 + room * 5.0)
	var variant = (BRANCH_GUARDIANS[stage - 1].type if guardian_started else BIOME_BOSSES[stage]) if boss else BIOME_MOBS[stage][0 if wave == 1 else (1 if wave == wave_total and rng.randf() < 0.7 else rng.randi_range(0, 1))]
	if is_intro_cellblock() and not boss:
		var lineup: = CELLBLOCK_WAVE_ONE if wave == 1 else CELLBLOCK_WAVE_TWO
		variant = lineup[mini(wave_spawned, lineup.size() - 1)]
	elif not boss and side >= 0:
		variant = BIOME_MOBS[stage][1 if (formation_index + wave_batch_index) % 3 == 2 else 0]
	var familiar: int = -1
	if not boss and (dream.index >= 0 or island_region >= 0):
		var ranged: bool = (formation_index + wave_batch_index) % 3 == 2 if side >= 0 else rng.randf() < 0.35
		familiar = (familiars.DREAM_START + dream.index * 2 if dream.index >= 0 else island_region * 2) + int(ranged)
		variant = familiars.profile(familiar)[2]
	if boss and variant in ["Golem", "Knight"]: health *= 2.0
	var opening_tome: bool = endless_mode and stage == 0 and tower_floor() <= 3 and elapsed >= 7.0 and side >= 0 and not (boss or event_spawn or portal_reinforcement or boss_spawned) and room_spawns % 8 == 0
	if opening_tome: variant = "Tome"
	var elite = false
	if not boss:
		if not event_spawn and not portal_reinforcement:
			room_spawns += 1
			elite = (wave == wave_total and wave_spawned == wave_quota - 1) if stage == 0 and room == 0 else (room_spawns % 16 == 0 or (wave == wave_total and wave_spawned == wave_quota - 1))
		if endless_mode:
			# One curve for every wave, including boss rooms and reinforcements.
			health = crowd.mob_health(tower_floor(), variant, elite)
		else:
			health *= (3.0 if elite else 1.35) * (1.4 if variant in ["Golem", "Knight"] else 1.0)
	if boss:
		if endless_mode:
			health *= tower_boss_hp_weight()
		else:
			health *= (11.0 + depth86 * 6.0) if replay_id >= 0 else BOSS_HP_WEIGHTS[stage]
		if guardian_started: health *= 0.33
		elif room != LAST_ZONE83 and not is_intro_cellblock(): health *= 0.32
		if endless_mode:
			health *= 1.0 + log(1.0 + (difficulty_round() - 1) * 0.11)
	health *= (1.25 if perk(26) else 1.0)
	health *= (1.0 + threat_stacks * 0.15) * run_difficulty
	if exit_open and not boss: health *= 1.2
	if crown.id < 0 and boss and island_region < 0 and stage == 4: health *= 1.0 + minf(0.3, float(echo_record.get("level", 1)) * 0.008) + (0.2 if "hollow" in echo_record.get("contracts", []) else 0.0)
	enemies.append({"type": variant, "clock": rng.randf_range(0.5, 2.0), "p": p, "hp": health, "max": health, "speed": 65.0 if boss else rng.randf_range(48, 76) + depth86 * 6 + (18 if variant in ["Rat", "Hound"] else (-17 if variant in ["Golem", "Knight"] else 0)), "r": 28.0 if boss else (17.0 if variant in ["Golem", "Knight"] else 11.0), "boss": boss, "elite": elite, "slow": 0.0, "poison": 0.0, "burn": 0.0})

	crowd.prepare(self, enemies[-1])
	if opening_tome:
		enemies[-1]["opening_tome"] = true
		enemies[-1].clock = 0.32
	if familiar >= 0: enemies[-1]["familiar"] = familiar
	if familiar >= familiars.DREAM_START: enemies[-1]["stride"] = p.x * 0.013 + p.y * 0.007
	if exit_open and not boss: enemies[-1].speed *= 1.08
	if portal_reinforcement: enemies[-1]["portal_reinforcement"] = true

func spell_reach_factor(spell: Dictionary) -> float:
	return minf(2.0, (1.25 if has_trait(spell, "modifier", "wide") else 1.0) * (1.0 + 0.1 * clampi(int(spell.power) - 2, 0, 3) + 0.04 * rank46(8) + rate(13)))

func spell_radius(spell: Dictionary) -> float:
	var shape: String = spell.shape
	var base: = 105.0 if shape == "Orbit" else (85.0 if shape == "Field" else 7.0)
	return (base * spell_reach_factor(spell) + spell_size_step(shape) * int(spell.get("size_bonus", 0))) * (1.0+pal_bonus(14)/100.0)

func spell_size_step(shape: String) -> float:
	return 24.0 if shape == "Orbit" else (22.0 if shape == "Field" else 3.0)

func bolt_count(spell: Dictionary) -> int:
	return mini(3, 1 + floori(float(spell.power) / 5.0)) + int(spell.get("shot_bonus", 0))

const MONO_DAMAGE: = 20
const MONO_COPY: = 40

func mono_element(build: Array) -> int:
	if build.size() != MAX_SLOTS: return -1
	var element: int = build[0].element
	for i in range(1, MAX_SLOTS):
		if build[i].element != element: return -1
	return element

func element_damage_percent(element: int) -> int:
	var focus_bonus: = MONO_DAMAGE if mono_element(spells) == element else 0
	return focus_bonus + 4 * rank46(ELEMENT_RANK_IDS[element]) + RUNE_DAMAGE_PERCENT * int(shop_rune_stacks[element])

const IMPACT_CAP: = 5
const IMPACT_PERCENT: = 10

func spell_damage(spell: Dictionary, extra_levels: int = 0, extra_impact: int = 0) -> float:
	var damage: = (27.0 + (int(spell.power) + extra_levels) * 3.35) * effective_damage85() * (1.0 + element_damage_percent(int(spell.element)) / 100.0)
	if endless_mode and replay_id<0: damage *= 1.0 + int(meta.staff_rank)*0.01
	if spell.get("shape","")=="Bolt": damage *= 1.0+pal_bonus(17)/100.0
	damage *= 1.0 + mini(IMPACT_CAP, int(spell.get("impact_rank", 0)) + extra_impact) * IMPACT_PERCENT / 100.0
	if not spells.is_empty() and is_same(spell, spells[0]):
		damage *= 1.0 + rate(30) + rate(10) + rate(11) + rate(12)
	return damage * (0.8 if perk(28) else 1.0) * (1.0 + rate(15) if hp < max_hp * 0.3 else 1.0) * (1.18 if has_trait(spell, "modifier", "focus") else 1.0)

func spell_hit_factor(shape: String) -> float:
	return 0.85 if shape == "Orbit" else (0.75 if shape == "Field" else 1.0)

func spell_stat_summary(spell: Dictionary) -> String:
	if spell.shape == "Bolt":
		return "투사체 %d발 · 반경 %.1f · 관통 %d" % [bolt_count(spell), spell_radius(spell), rank46(11) + int(spell.get("pierce_bonus", 0))]
	return "%s 반경 %d" % ["회전" if spell.shape == "Orbit" else "폭발", roundi(spell_radius(spell))]

const SWAP_COOLDOWN: = 1.6
const DOUBLE_REACH: = 460.0
var past_mage: = preload("res://past_mage.gd").new()
var double_active: = false
var double_position: = Vector2.ZERO
var double_recharge: = 0.0
var double_shot_clock: = 0.0
var double_faces_left: = false

const ECHO_CAPACITY: = 4
const ECHO_BURSTS: = ["불꽃 고리", "눈꽃 방울", "쌍별 번개", "독꽃 개화", "새벽 방패", "그믐 소용돌이"]
var echo_charge: = 0
var charged_slot: = 0
var echo_slot: = 0
var echo_pose: = 0.0
var echo_bursts: = 0
var echo_best_line: = 0

func echo_spell() -> Dictionary:
	return spells[posmod(echo_slot, spells.size())]

func swap_spell() -> Dictionary:
	return spells[posmod(charged_slot, spells.size())] if echo_charge == ECHO_CAPACITY else echo_spell()

func release_echo(origin: Vector2, element: int, power: float, paired: = false):
	collection.record(self, "echo")
	echo_charge = 0
	echo_bursts += 1
	power *= 1.0 + 0.1 * run_upgrade_level("resonance")
	echo_burst_at(origin, element, power, 1.0 + 0.1 * training.rank("burst") if paired else 1.0)

func echo_burst_at(origin: Vector2, element: int, power: float, reach_scale: = 1.0):
	var radius: = 145.0 * reach_scale
	add_player_visual(origin, element, "field", radius, 0.52)
	if element == 4: shield_hp += minf(6, maxf(0, 18 - shield_hp))
	var linked: = 0
	for foe in enemies:
		if foe.hp <= 0: continue
		var distance: = origin.distance_to(foe.p)
		if element == 2:
			if distance > 245 * reach_scale or linked >= 3: continue
			linked += 1
			add_player_visual(origin, element, "link", 1, 0.36, foe.p - origin)
		elif distance > radius: continue
		damage_with_leech(foe, power * (0.78 if element == 0 else 0.45), 0)
		match element:
			0: foe.burn = maxf(foe.burn, 3.5)
			1:
				if not foe.boss: foe["freeze"] = maxf(foe.get("freeze", 0.0), 0.9)
				foe.slow = maxf(foe.slow, 1.6)
			3:
				foe.poison = maxf(foe.poison, 4)
				foe["venom"] = mini(10, int(foe.get("venom", 0)) + 2)
				foe["poison_power"] = maxf(foe.get("poison_power", 0.0), power * 0.12)
			5:
				traits.gather(self, foe, origin, 85)

func reset_time_double():

	boss_link.clear_input()
	boss_link.strike_time = 0
	star_loop.clear()
	star_lane.clear()
	swap_path.clear()
	twin.clear()
	echo_pose = 0.0
	double_active = false
	double_recharge = 0.0
	double_shot_clock = 0.0

func double_landing() -> Vector2:
	if past_mage.duel >= 0 and not seal_locked:
		var offset: Vector2 = past_mage.point - player
		return swap_path.walk_back(self, (offset + offset.normalized() * 80).limit_length(swap_path.RANGE))

	var groups: = {}
	for enemy in enemies:
		if enemy.hp <= 0 or (enemy.boss and seal_locked) or player.distance_squared_to(enemy.p) > DOUBLE_REACH * DOUBLE_REACH: continue
		if (enemy.get("map_event", false) and challenge_wave == 0 and not altar.crossed) or (device.chain and enemy.get("trial83", false)):
			var span: = minf(DOUBLE_REACH + 76, player.distance_to(enemy.p) + 76)
			var aimed: = swap_path.walk_back(self, player.direction_to(enemy.p) * span)
			if swap_path.crosses(enemy, player, aimed, seal_locked, swap_path.attack_width(self)): return aimed
		var cell: = Vector2i((Vector2(enemy.p) / 112.0).floor())
		var group: Dictionary = groups.get(cell, {"sum": Vector2.ZERO, "count": 0})
		group.sum += enemy.p
		group.count += 1
		groups[cell] = group
	var aim: Vector2 = player + Vector2.LEFT * 180.0 if facing_left else player + Vector2.RIGHT * 180.0
	for group in groups.values():
		group.center = group.sum / group.count
		group.score = group.count - player.distance_to(group.center) / (DOUBLE_REACH + 1.0)
	var fallback: = swap_path.walk_back(self, player.direction_to(aim) * 256)
	if fallback.distance_to(player) < 64: fallback = swap_path.walk_back(self, aim.direction_to(player) * 256)
	return swap_path.choose(self, groups, fallback)

func reposition_double():
	if room_clear or double_recharge > 0: return
	if boss_link.opportunity(self):
		if boss_link.can_strike(self): return
		var flank: = boss_link.flank(self)
		if flank.is_finite(): mirror.place(self, flank)
		return
	mirror.bait = 0
	var previous: = double_position
	double_position = double_landing()
	duels.clone_moved(self)
	double_faces_left = double_position.x > player.x
	double_recharge = twin.RESET if star_lane.armed(self) else SWAP_COOLDOWN
	tower_echo.cooldown_factor = double_recharge / SWAP_COOLDOWN
	double_shot_clock = 0.22
	add_spell_visual(previous, 5, "impact", 36, 0.3)
	add_spell_visual(double_position, 4, "cast", 44, 0.32)
	sfx("cast")

func begin_time_double(landing: Vector2 = Vector2.INF):
	if room_clear: return
	if double_recharge > 0:
		if not landing.is_finite():
			if boss_link.placed.is_finite(): boss_link.request(self)
			elif twin.can_queue(self): twin.queued = true
		return
	var origin: Vector2 = player
	boss_link.clear_input()
	var started_locked: = seal_locked
	var summoning: = not double_active


	var target: = mirror.boss(self) if boss_link.opportunity(self) else {}
	var before: float = target.get("hp", 0.0)
	var loop_hits: = 0
	var spell: = swap_spell()
	var element: int = spell.element
	var charged: = echo_charge == ECHO_CAPACITY
	var guided: = first_climb.partner and first_climb.opening(self) and double_active
	var hits: = 0
	var bonus: = twin.ready(self)
	var use_lane: = star_lane.ready(self)
	var width: = swap_path.attack_width(self)
	if not bonus: twin.combo_kills = 0
	twin.tallying = true
	twin.targets.clear()
	first_climb.done(self, "swap" if double_active else "summon")
	if double_active:
		star_loop.close_loop(self, spell_damage(spell) * 1.65, element)
		loop_hits = star_loop.last_count
		player = double_position
		double_position = origin
		clone_growth.swapped(origin)
		clock_echo.record_swap(self, origin)
		mirror.arm(self, origin, charged)
		if summit.live(self): summit.swapped(self, origin)
		elif crown == upper: upper.swapped(self, origin)
		elif crown.id >= 0: crown.trace.record(self, crown, origin)
		if crown == sovereign and not summit.live(self): sovereign.swapped(self, origin)
		elif seal_locked and phase_guard <= 0 and crown.id < 0 and island_region >= 0:
			island_seal.swapped(self, origin)
		if seal_locked or not started_locked: boss_link.swap(self, origin)
	else:
		double_position = landing if landing.is_finite() else double_landing()
		double_active = true
		past_mage.summon(self, false)
	duels.clone_moved(self)
	star_loop.start(self)
	var end: Vector2 = player if player != origin else double_position
	double_faces_left = double_position.x > player.x
	tower_echo.cooldown_factor = 1.0
	double_recharge = 0.0 if started_locked and not seal_locked else SWAP_COOLDOWN

	if seal_locked and crown.id < 0 and island_region == 3 and island_seal.charge > 0:
		double_recharge = island_seal.reef.RETURN_DELAY
	double_shot_clock = 0.22
	swap_casts += 1
	collection.record(self, "swap")
	collection.fx_start = origin
	collection.fx_end = end
	collection.fx_clock = anim_time
	var power: = spell_damage(spell) * 1.65
	var rune := clone_growth.rune
	var rune_swap := player != origin and not started_locked
	var dressed := rune_swap and endless_mode and replay_id<0 and not seal_locked and not exit_open
	var pierce_power := power * skins.Orbit.power(meta.skin,charged,origin.distance_to(end)) if dressed else power
	if rune_swap: pierce_power *= 1.0+pal_bonus(11)/100.0
	var lance := rune_swap and rune.lance_ready(self, origin, end)
	swap_path.shattered = 0
	var crossing_fx: = not started_locked and player != origin and origin.distance_to(end) >= twin.rush.MIN_DISTANCE
	for enemy in enemies:
		if not swap_path.crosses(enemy, origin, end, seal_locked, width): continue
		if enemy.get("map_event", false): altar.pass_target(self)
		if enemy.get("trial83", false): device.break_chain(self, enemy.p)
		swap_hits += 1
		hits += 1
		if twin.targets.size() < 12: twin.targets.append(enemy.p)
		if player != origin and clone_growth.cross_frozen(self, enemy): swap_path.shattered += 1
		if dressed: skins.Orbit.pierce(meta.skin,enemy,charged)
		damage_with_leech(enemy, pierce_power * 1.5 if lance else pierce_power, minf(PASSIVE_LEECH_CAP, shop_leech_bonus + 0.001 * rank46(13)))
		enemy.push_dir = origin.direction_to(end)
		enemy.heavy_hit = charged
		enemy.flash = 0.18
		enemy.last_element = element
		if not crossing_fx:
			add_player_visual(enemy.p - Vector2(0, 12), element, "impact", 30.0, 0.25)
	var opening_combo := guided and player != origin and hits > 0
	var earned_charge := player != origin and not started_locked and rhythm.pierce(self, hits)
	var bounces: = rhythm.discharge(self, origin, end, hits, element, power, bonus)
	swap_path.recent = hits
	swap_path.recent_time = swap_path.RECENT_DURATION
	swap_path.arrived = player != origin
	echo_best_line = maxi(echo_best_line, hits)
	if player != origin and not started_locked and hits > past_mage.best_count:
		past_mage.best_count = hits
		past_mage.best_angle = (end - origin).angle()
	if hits >= 4: collection.record(self, "line")
	if charged:
		release_echo(end, element, power, bonus)
		if endless_mode and replay_id < 0: tower_echo.release(self, origin, end, power)
		altar.after_burst(self)
	else:
		echo_charge = ECHO_CAPACITY if opening_combo or earned_charge else mini(ECHO_CAPACITY, echo_charge + hits + loop_hits)
		if echo_charge == ECHO_CAPACITY: charged_slot = echo_slot
	treats.collect(self, origin, end)
	if exit_open and player != origin: portal_guide.collect(self, origin, end, width)
	device.swap(self, origin, end)
	if summoning and crown == upper: upper.strokes.prepare(self)
	if origin != player and not started_locked:
		if crown == upper: upper.strokes.swap(self, origin)
		helper.exchange(self, origin, end)
		if ult_fx > 0 and ult_last == 17: ult_traits.exchange(self, origin)
	inheritance.swap(self)
	var filled: = not charged and echo_charge == ECHO_CAPACITY
	past_mage.on_swap(self, origin, end, charged)
	twin.resolve(self, origin, end, element, hits, filled, bonus, power, player != origin and not started_locked)
	if loop_hits > 0: star_loop.arm(self)
	rhythm.accelerate(self, bounces)
	if opening_combo:
		first_climb.opening_hit(self, origin, end, element, power)
	if hits > 0 and player != origin and not started_locked:
		forge.swap(self, origin, end, spell)
	if player != origin:
		update_combat_camera(0.0, true)
		training.swapped(self, origin)
		clone_growth.on_swap(self, origin, end)
	if training.rank("step") > 0 and double_recharge > 0:
		double_recharge = minf(double_recharge, SWAP_COOLDOWN - training.STEP_REDUCTION * training.rank("step"))
		tower_echo.cooldown_factor = double_recharge / SWAP_COOLDOWN
	if dressed: skins.Orbit.swapped(self,origin,charged,hits,element,power)
	if rune_swap:
		rune.trigger(self, origin, end, hits)
		signal_mail.swapped(self,origin,end,earned_charge)
	twin.tallying = false
	star_lane.resolve(self, origin, end, use_lane, width)
	if not target.is_empty() and boss_link.strike_time > 0:
		boss_link.record_strike(self, target, before, power)
	burst(end, 44, COLORS[element], true)

func update_time_double(dt: float):
	star_lane.tick(self, dt)
	twin.tick(self, dt)
	if not double_active:
		boss_link.clear_input()
		return
	var recharged := double_recharge > 0 and double_recharge <= dt
	double_recharge = maxf(0.0, double_recharge - dt)
	if boss_link.tick_input(self, dt) or (twin.queued and (twin.ready(self) or star_lane.ready(self))):


		if first_climb.returning:
			for shot in shots:
				if shot.has("practice"): first_climb.move_spark(self, shot)
		begin_time_double()
		return
	if recharged and not room_clear and not boss_spawned and (twin.ready(self) or star_lane.ready(self)):
		sfx("swap_ready", 1.25 if star_lane.ready(self) else 1.0)
	echo_pose = maxf(0, echo_pose - dt)
	double_shot_clock -= dt
	if double_shot_clock > 0.0: return
	var spell: = echo_spell()
	var target: Dictionary = traits.target(self, double_position, spell, DOUBLE_REACH)
	if target.is_empty() or double_position.distance_to(target.p) > DOUBLE_REACH:
		double_shot_clock = 0.12
		return
	var direction: = double_position.direction_to(target.p)
	var shape: String = spell.shape
	var radius: = spell_radius(spell)
	if shape == "Orbit" and double_position.distance_to(target.p) > radius:

		echo_slot = posmod(echo_slot + 1, spells.size())
		double_shot_clock = 0.22
		return
	double_faces_left = direction.x < 0
	echo_pose = 0.3
	var copy: = spell.duplicate()
	copy["double"] = true
	var start_index: = shots.size()
	cast_companion(double_position, target, copy, 0.4 if clone_growth.ranks.has(clone_growth.TWIN) else 0.55)
	if first_climb.showcase_left > 0 and echo_slot == first_climb.showcase_slot and shots.size() > start_index:
		first_climb.show_volley(self, double_position, shots.size() - start_index, true)
	if training.rank("copy") > 0 and rng.randf() < 0.08 * training.rank("copy"):
		training.duplicate_slot = echo_slot
		training.duplicate_delay = 0.2
	echo_slot = posmod(echo_slot + 1, spells.size())
	double_shot_clock = (0.7 if device.haste_left > 0 else 1.4) / (1.0 + 0.1 * training.rank("speed"))

func cast_companion(origin: Vector2, target: Dictionary, spell: Dictionary, scale_factor: float):
	var direction: = origin.direction_to(target.p)
	if direction.is_zero_approx(): direction = Vector2.RIGHT
	var shape: String = spell.shape
	var radius: = spell_radius(spell)
	var el: int = spell.element
	var power: = spell_damage(spell) * spell_hit_factor(shape) * scale_factor
	if spell.get("double", false): power *= (1.0 + 0.1 * training.rank("power") + clone_growth.extra_power()) * (1.0+pal_bonus(19)/100.0)
	if shape == "Bolt":
		var count: = mini(3, bolt_count(spell))
		for i in range(count):
			var aim: = direction.rotated((i - (count - 1) * 0.5) * 0.13)
			shots.append({"wingman": spell.power >= 10 and i != count / 2, "p": origin, "v": aim * 415.0, "r": radius, "pierce": int(spell.get("pierce_bonus", 0)), "life": 1.25, "damage": power, "color": COLORS[el], "hostile": false, "spell": spell.duplicate(), "element": el, "shape": shape})
	else:
		var center: Vector2 = origin if shape == "Orbit" else target.p
		add_player_visual(center, el, "orbit" if shape == "Orbit" else "field", radius, 0.48, Vector2.RIGHT, spell.power, true)
		spell_visuals.back().echo_style = spell.get("double", false)
		for foe in enemies:
			if foe.hp > 0 and center.distance_to(foe.p) <= radius: hit(foe, power, spell, center.direction_to(foe.p))

func draw_time_double(crowded: = false):
	clone_growth.ghosts(self)
	training.draw(self)
	collection.draw_trail(self)
	twin.draw(self)
	if star_loop.imprint.transformed(self):
		star_loop.imprint.draw_clone(self)
		return
	if mirror.bait > 0:
		var tint: Color = COLORS[mirror.element]
		var tip: = double_position + Vector2(0, -73)
		draw_target.draw_colored_polygon(PackedVector2Array([tip + Vector2(-7, -6), tip + Vector2(7, -6), tip + Vector2(0, 3)]), tint)
		if stage == 0 and not seal_locked:

			draw_target.draw_rect(Rect2(double_position + Vector2(-19, 8), Vector2(38, 6)), Color("17112e"))
			draw_target.draw_rect(Rect2(double_position + Vector2(-18, 9), Vector2(36 * clampf(mirror.bait / 1.55, 0, 1), 4)), seal_art.MINT)
	var pose: = 2 if echo_pose > 0.17 else (3 if echo_pose > 0.04 else 0)
	var preview: = swap_path.aiming and swap_path.target != double_position
	var flip: = Vector2(-1 if double_faces_left else 1, 1)
	var bob: = - absf(sin(anim_time * 2.8))
	if crowded and not preview:
		for side in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			upright98(double_position.round() + side * 2.3, 0, flip)
			draw_echo_pose(pose, bob, Color("08132b"))
	upright98(double_position.round(), 0, flip)
	var regalia := clone_growth.attire.current(clone_growth)
	draw_echo_pose(pose, bob, Color("ffffff78") if preview else Color("ffffffef"), regalia)
	transform83(Vector2.ZERO)

func cast(spell: Dictionary):
	var color: Color = COLORS[int(spell.element)]
	var shape: String = spell.shape
	var damage: = spell_damage(spell) * spell_hit_factor(shape)
	var radius: = spell_radius(spell)
	if enemies.is_empty(): return
	var target: Dictionary = {}
	if shape != "Orbit":
		target = traits.target(self, player, spell)
	if shape != "Orbit" and target.is_empty(): return
	if shape == "Orbit" and seal_locked and not gear_targetable() and enemies.size() == 1: return
	var debut: = evolution_reward.consume_cast(self, spell)
	var showcase: bool = debut and first_climb.showcase_left > 0 and is_same(spell, spells[first_climb.showcase_slot])
	bloom.on_cast(self, spell, target, damage)
	if double_active and clone_growth.ranks.has(clone_growth.MIRROR): clone_growth.fire(self, double_position, clone_growth.MIRROR_POWER, spell)
	pending_cast_sounds |= 1 << int(spell.element)
	var pose_duration: = CAST_POSE_DURATION
	cast_fx.append({"p": player, "life": pose_duration, "duration": pose_duration, "element": int(spell.element), "shape": shape, "target": target.get("p", player)})
	if cast_fx.size() > 24: cast_fx.pop_front()
	if shape == "Bolt":
		var angle = (target.p - player).angle()
		add_player_visual(player - Vector2(0, 20), int(spell.element), "cast", 38.0, 0.32, Vector2.from_angle(angle))
		if debut: spell_visuals.back().debut = true
		var count: = bolt_count(spell) + (1 if rng.randf() < rank46(10) * 0.024 else 0)
		var spacing: = minf(0.15, 0.74 / float(maxi(1, count - 1)))
		for i in range(count):
			var a: float = angle + (float(i) - float(count - 1) * 0.5) * spacing
			shots.append({"wingman": spell.power >= 10 and i != count / 2, "p": player, "v": Vector2.from_angle(a) * 460 * (1.0 + 0.06 * rank46(9)), "pierce": rank46(11) + int(spell.get("pierce_bonus", 0)), "life": 1.7, "r": radius, "damage": damage, "color": color, "hostile": false, "spell": spell.duplicate(), "element": spell.element, "shape": shape})
		if showcase:
			first_climb.show_volley(self, player, count, false)
	elif shape == "Orbit":
		add_player_visual(player, int(spell.element), "orbit", radius, 0.48, Vector2.RIGHT, spell.power)
		if debut: spell_visuals.back().debut = true
		if showcase and not first_climb.showcase_power: spell_visuals.back().from_radius = first_climb.old_radius
		for e in enemies:
			if e.hp > 0 and e.p.distance_to(player) < radius: hit(e, damage, spell)
	else:
		var p = target.p
		add_player_visual(p, int(spell.element), "field", radius, 0.65, Vector2.RIGHT, spell.power)
		if debut: spell_visuals.back().debut = true
		if showcase and not first_climb.showcase_power: spell_visuals.back().from_radius = first_climb.old_radius
		for e in enemies:
			if e.hp > 0 and e.p.distance_to(p) < radius: hit(e, damage, spell, Vector2(p).direction_to(e.p))
		if spell.element == 5 and mono_element(spells) == 5:
			pure_surge.reclaim(self, p, radius)

func gear_targetable() -> bool:
	return crown.id < 0 and island_region == 5 and phase_guard <= 0 and island_seal.gear_open()

func farthest_shadow_target(caster: Vector2, reach: float) -> Dictionary:
	var target: Dictionary = {}
	var farthest: float = -1.0
	for foe in enemies:
		if foe.hp <= 0 or caster.distance_squared_to(foe.p) > reach * reach: continue
		if foe.boss and seal_locked:
			if gear_targetable(): return foe
			continue
		var distance: = player.distance_squared_to(foe.p)
		if distance > farthest:
			farthest = distance
			target = foe
	return target

func nearest(p):
	var best: Dictionary = {}
	var dist = INF
	for e in enemies:
		if e.boss and seal_locked:
			if gear_targetable(): return e
			continue
		if e.hp > 0 and e.p.distance_squared_to(p) < dist:
			dist = e.p.distance_squared_to(p)
			best = e
	return best

const LEECH_RATIO: = 0.015
const PASSIVE_LEECH_CAP: = 0.025
const LEECH_HP_PER_SECOND: = 1.2
var leech_budget: = LEECH_HP_PER_SECOND
const RECOVERY_WINDOW: = 2.5
var recent_hit_time: = 0.0
var recovery_pressure: = false


func climb_damage(base: float, boss_attack: bool) -> float:
	if not endless_mode or difficulty_round() <= 16: return base
	var extra: = base * (difficulty_round() - 16) / (40.0 if boss_attack else 60.0)

	return base + minf(extra, max_hp * (0.12 if boss_attack else 0.045))

func sustain_factor() -> float:
	return 0.5 if recovery_pressure else 1.0

func tick_recovery(dt: float):
	recent_hit_time = maxf(0, recent_hit_time - dt)
	if recent_hit_time <= 0: recovery_pressure = false
	leech_budget = minf(LEECH_HP_PER_SECOND, leech_budget + dt * LEECH_HP_PER_SECOND)
	if not room_clear and not perk(25): heal(0.2 * rank46(12) * dt * sustain_factor())


func boss_damage_scale(enemy: Dictionary) -> float:
	if seal_locked and enemy.get("boss", false): return 0.0
	return BOSS_EXPOSURE_MULTIPLIER if enemy.get("boss", false) and boss_exposure > 0.0 else 1.0

func damage_with_leech(enemy: Dictionary, amount: float, leech: float):
	amount *= boss_damage_scale(enemy)
	var dealt: = minf(maxf(float(enemy.hp), 0.0), amount)
	if dealt <= 0.0:
		return
	if enemy.boss and boss_health_trail <= float(enemy.hp) / enemy.max: boss_trail_delay = 0.18
	enemy.hp -= amount
	if twin.tallying and enemy.hp <= 0 and not enemy.boss: twin.combo_kills += 1
	if leech > 0.0 and not no_heal and hp < max_hp:
		var recovered: = minf(minf(dealt * leech, leech_budget), max_hp - hp)
		heal(recovered * sustain_factor())
		leech_budget -= recovered

const REACTION_BOOK: = {
	3: ["열충격", "추가 피해 45% · 빙결 해제"], 5: ["과부하", "반경 85 안의 적에게 피해 28%"], 9: ["독성 연소", "추가 피해 22% + 독 1중첩당 8% · 독 소모"],
	6: ["초전도", "거리 135 안의 다른 적에게 피해 24%"], 10: ["괴사", "3초 둔화 · 독 2중첩"], 12: ["전염 전류", "반경 105 · 3초 중독 · 독 1중첩"],
	17: ["태양 불씨", "반경 90 · 3.5초 화상"], 18: ["서리 프리즘", "반경 90 · 2초 둔화"],
	20: ["별사슬", "거리 180 안의 적 둘에게 피해 32%"], 24: ["정화광", "추가 피해 15% + 독 1중첩당 6%"],
	33: ["검은 화약", "대상 뒤 140 거리까지 관통 · 피해 34%"], 34: ["밤서리", "일반 적 0.8초 빙결 · 보스 추가 피해 45%"],
	36: ["중력뢰", "반경 120 안의 일반 적을 최대 56만큼 흡인"], 40: ["독안개", "반경 90 · 3초 중독 · 독 2중첩"],
	48: ["개기일식", "대상에게 추가 피해 55%"]
}
const REACTION_TAB: = Rect2(43, 20, 180, 44)
var reaction_page: = false
var build_pairs_only: = false
var pair_uses: = {}

func celestial_reaction(pair: int, target: Dictionary, damage: float, leech: float):
	var origin: Vector2 = target.p
	match pair:
		18, 17, 36, 40:
			var radius: = 120.0 if pair == 36 else 90.0
			var el: int = {17: 0, 18: 1, 36: 5, 40: 3}[pair]
			add_player_visual(origin, el, "field", radius, 0.45)
			for foe in enemies:
				if foe.hp <= 0 or origin.distance_squared_to(foe.p) > radius * radius: continue
				match pair:
					17:
						foe.burn = maxf(foe.burn, 3.5)
						foe["burn_leech"] = maxf(foe.get("burn_leech", 0.0), leech)
					18: foe.slow = maxf(foe.slow, 2.0)
					36:
						traits.gather(self, foe, origin, 56)
					40:
						foe.poison = maxf(foe.poison, 3.0)
						foe["venom"] = mini(10, int(foe.get("venom", 0)) + 2)
						foe["poison_power"] = maxf(foe.get("poison_power", 0.0), damage * 0.12)
		20:
			var count: = 0
			for foe in enemies:
				if foe == target or foe.hp <= 0 or origin.distance_squared_to(foe.p) > 180 * 180: continue
				damage_with_leech(foe, damage * 0.32, leech)
				add_player_visual(origin, 4, "link", 1, 0.35, foe.p - origin)
				count += 1
				if count == 2: break
		24: damage_with_leech(target, damage * (0.15 + 0.06 * mini(10, int(target.get("venom", 0)))), leech)
		33:
			var end: = origin + player.direction_to(origin) * 140
			if origin.is_equal_approx(end): end = origin + Vector2.RIGHT * 140
			add_player_visual(origin, 0, "link", 1, 0.4, end - origin)
			for foe in enemies:
				if foe.hp > 0 and Geometry2D.get_closest_point_to_segment(foe.p, origin, end).distance_to(foe.p) < 20 + foe.r:
					damage_with_leech(foe, damage * 0.34, leech)
		34:
			if target.boss: damage_with_leech(target, damage * 0.45, leech)
			else: target["freeze"] = maxf(target.get("freeze", 0.0), 0.8)

func visible_reactions() -> Array:
	if grimoire_return == "title" or not build_pairs_only: return REACTION_BOOK.keys()
	var owned: = 0
	for sp in spells: owned |= 1 << int(sp.element)
	return REACTION_BOOK.keys().filter( func(mask): return (owned & mask) == mask)

func reaction_rect(index: int) -> Rect2:
	return Rect2(76 + ((index % 3) * 380), 120 + floori(index / 3.0) * 96, 365, 82)

func draw_reaction_book():
	MoonUI.heading(self, 62, "원소 연계")
	cute_button(REACTION_TAB, "궁극기 합성")
	var owned: = 0
	for sp in spells: owned |= 1 << int(sp.element)
	var in_run: bool = grimoire_return != "title"
	if in_run: cute_button(READY_FILTER, "장착 원소만" if not build_pairs_only else "장착 원소만 ✓", build_pairs_only)
	var index: = 0
	for mask in visible_reactions():
		var row: = reaction_rect(index)
		var info: Array = REACTION_BOOK[mask]
		var usable: bool = in_run and (owned & mask) == mask
		cute_panel(row, Color("243451") if usable else Color("22203b"), MOON_BLUE if usable else Color("61577f"), 16, 1)
		if row.has_point(ui_cursor.position):
			draw_hover_rim(row, 16)
			var missing: = PackedStringArray()
			for el in range(ELEMENTS.size()):
				if mask & (1 << el) and not (owned & (1 << el)): missing.append(ko(ELEMENTS[el]))
			var need: = "연계 가능" if usable else ("필요 원소  " + " · ".join(missing) if in_run else "")
			var best: = maxi(int(meta.reaction_bests.get(str(mask), 0)), int(pair_uses.get(mask, 0)) if in_run else 0)
			centered(644, "%s    한 판 최고 %d회" % [need, best], 16, MOON_BLUE)
		var x: = row.position.x + 25
		for el in range(ELEMENTS.size()):
			if mask & (1 << el):
				draw_skill_icon(Vector2(x, row.get_center().y), el, "", 34)
				x += 32
		label_fit(row.position + Vector2(87, 33), info[0], 190, 19, Color("ffead7"))
		label_fit(row.position + Vector2(87, 60), info[1], 267, 15, Color("d5c5df"))
		if in_run and pair_uses.has(mask): label_fit(row.position + Vector2(286, 30), "%d회" % pair_uses[mask], 68, 13, Color("c3edcd"))
		index += 1
	if index == 0: centered(352, "서로 다른 두 원소를 장착하면 연계가 열려요", 20, Color("dfd0e2"))
	cute_button(GRIMOIRE_CLOSE, "닫기" if touch.enabled else "닫기 · ESC")

func hit(e, damage, spell: Dictionary, heading: = Vector2.ZERO):
	if e.boss and seal_locked:
		if spell.get("past", false): return
		if gear_targetable() and island_seal.progress < 2:
			island_seal.progress += 1
			sfx("snap")
			burst(e.p, 32, Color("ffdb97"))
		return
	var element = int(spell.element)
	var form: int = ATTACK_TYPES.find(spell.shape)
	if not spell.get("double", false) and (past_mage.remaining > 0 or spell.get("past", false) or e.has("past_hit")):
		var visitor: bool = spell.get("past", false)
		var other: = "player_hit" if visitor else "past_hit"
		var own: = "past_hit" if visitor else "player_hit"
		if elapsed - float(e.get(other, -1.0)) <= 0.35:
			e.erase(other)
			e.erase(own)
			damage *= 1.35
			past_mage.harmonies += 1
			add_player_visual(e.p, 4, "impact", 50, 0.4)
		else:
			e[own] = elapsed
	if form >= 0 and not spell.get("past", false):
		if atelier.favored(self, e, element, form):
			damage *= 1.15
			if e.hp > 0 and boss_damage_scale(e) > 0:
				collection.record(self, "form%d" % (element * 3 + form))
				var form_id: int = element * 3 + form
				atelier.bonus_hits[form_id] = int(atelier.bonus_hits.get(form_id, 0)) + 1
		if endless_mode and e.hp > 0 and boss_damage_scale(e) > 0:
			var key: = str(element * 3 + form)
			atelier.hits[key] = int(atelier.hits.get(key, 0)) + 1
	var critical = rng.randf() < minf(crit_chance, 0.75)
	damage *= [1.0, 0.85, 0.95, 0.72, 0.94, 0.82][element]
	damage *= 1.0 + 0.025 * int(e.get("venom", 0))
	if critical:
		damage *= critical_multiplier()
	if e.elite: damage *= 1.0 + 0.04 * rank46(35)
	var leech: = 0.0 if spell.get("past", false) else minf(PASSIVE_LEECH_CAP, 0.001 * rank46(13) + shop_leech_bonus)
	if has_trait(spell, "effect", "Leech"):
		leech += LEECH_RATIO
	if clone_growth.ranks.has(clone_growth.RESONANCE): damage *= clone_growth.resonate(self, e, spell)
	var direct: = minf(maxf(0, e.hp), damage * boss_damage_scale(e))
	if spell.get("inherited", false):

		var floor_hp: = 0.0
		if e.boss:
			var thresholds = boss_thresholds()
			if phase_guard > 0: floor_hp = e.max * thresholds[boss_phase - 1] if boss_phase > 0 else e.max
			elif boss_phase < thresholds.size(): floor_hp = e.max * thresholds[boss_phase]
		past_mage.legacy_damage += minf(direct, maxf(0, e.hp - floor_hp))
		if direct > 0 and direct >= e.hp and floor_hp == 0: e["legacy_finish"] = true
	elif spell.get("past", false): past_damage += direct
	elif spell.get("double", false):
		double_damage += direct
		if direct > 0 and direct >= e.hp and not e.boss: training.credit(self)
	elif form >= 0:
		var key: int = element * 3 + form
		spell_hits_damage[key] = spell_hits_damage.get(key, 0.0) + direct
	var wounded: bool = element == 4 and e.hp < e.max * traits.FINISHER_THRESHOLD
	damage_with_leech(e, damage, leech)
	if not e.boss and direct > 0:
		var away: = player.direction_to(e.p)
		e.push_dir = away if heading.is_zero_approx() or (element in [4, 5] and heading.dot(away) < 0) else heading
		e.heavy_hit = critical
	if direct > 0:
		if not e.boss or not options84.skill_fx: e.flash = 0.14
		pop.contact(self, e, spell, heading, critical)
		feedback.number(self, e, direct, critical)
	e["last_element"] = element
	if (has_trait(spell, "trigger", "critical") and critical) or (has_trait(spell, "trigger", "kill") and e.hp <= 0):
		burst(e.p, 58, COLORS[element], true)
		for victim in enemies:
			if victim != e and victim.hp > 0 and victim.p.distance_to(e.p) < 58: damage_with_leech(victim, damage * 0.35, leech)
	if float(e.get("freeze", 0.0)) > 0.0 and element != 1:
		damage_with_leech(e, damage * (0.12 if e.get("short_frost", false) and e.freeze <= 0.6 else 0.24), leech)
		e["freeze"] = 0.0
		e["short_frost"] = false
		traits.trace(self, e.p, 1, "shatter", 50.0, 0.38)
	var previous = int(e.get("affinity", -1))
	if previous >= 0 and previous != element and float(e.get("reaction_cd", 0.0)) <= 0.0:
		var pair = (1 << previous) | (1 << element)
		e["reaction_cd"] = 1.0
		reaction_count += 1
		pair_uses[pair] = int(pair_uses.get(pair, 0)) + 1
		collection.combo(self, pair, e)
		match pair:
			17, 18, 20, 24, 33, 34, 36, 40: celestial_reaction(pair, e, damage, leech)
			48:
				damage_with_leech(e, damage * 0.55, leech)
				add_player_visual(e.p, 4, "field", 44.0, 0.35)
			3:
				damage_with_leech(e, damage * 0.45, leech)
				e["freeze"] = 0.0
			5:
				for other in enemies:
					if other.hp > 0 and other.p.distance_to(e.p) < 85: damage_with_leech(other, damage * 0.28, leech)
			9:
				damage_with_leech(e, damage * (0.22 + 0.08 * int(e.get("venom", 0))), leech)
				e["venom"] = 0
			6:
				for other in enemies:
					if other != e and other.hp > 0 and other.p.distance_to(e.p) < 135:
						damage_with_leech(other, damage * 0.24, leech)
						add_player_visual(e.p, 2, "link", 1.0, 0.3, other.p - e.p)
			10:
				e.slow = 3.0
				e["venom"] = mini(10, int(e.get("venom", 0)) + 2)
			12:
				for other in enemies:
					if other.hp > 0 and other.p.distance_to(e.p) < 105:
						other.poison = 3.0
						other["poison_leech"] = leech
						other["venom"] = mini(10, int(other.get("venom", 0)) + 1)
		add_player_visual(e.p, element, "impact", 55.0, 0.5)
	e["affinity"] = element
	match element:
		0:
			e.burn = 3.5
			e["ignited"] = true
			e["burn_leech"] = leech
			e["heat"] = int(e.get("heat", 0)) + 1
			if e.heat >= 5:
				e.heat = 0
				for other in enemies:
					if other.hp > 0 and other.p.distance_to(e.p) < 90: damage_with_leech(other, damage * 0.42, leech)
				add_player_visual(e.p, 0, "field", 90.0, 0.6)
		1:
			e.slow = maxf(e.slow, 2.0)
			e["chill"] = int(e.get("chill", 0)) + 1
			if e.chill >= (4 if e.boss else 2):
				e.chill = 0
				if e.boss: damage_with_leech(e, damage * 0.24, leech)
				elif e.get("freeze", 0.0) <= 0.6:
					e["freeze"] = 0.6
					e["short_frost"] = true
				traits.trace(self, e.p, 1, "shatter", 45.0, 0.36)
		2:
			e["charge"] = int(e.get("charge", 0)) + 1
			if e.charge >= 4 or critical:
				e.charge = 0
				damage_with_leech(e, damage * 0.42, leech)
				add_player_visual(e.p, 2, "impact", 60.0, 0.45)
		3:
			e.poison = 5.0
			if not e.has("contagious"): e["contagious"] = true
			e["poison_leech"] = leech
			e["venom"] = mini(10, int(e.get("venom", 0)) + 1)
			e["poison_power"] = maxf(float(e.get("poison_power", 0.0)), damage * 0.18)
			if e.venom == 3 and e.contagious: traits.spread(self, e)
		4:
			if e.hp > 0 and e.hp < e.max * traits.FINISHER_THRESHOLD:
				damage_with_leech(e, damage * (0.45 + 0.2 * int(spell.get("attunement", 0))), leech)
				wounded = true
			if wounded: traits.trace(self, e.p, 4, "sunbeam", 40.0, 0.4)
		5: traits.shadow(self, e, spell)
	if int(spell.power) >= 4 and element == 0 and e.hp <= 0:
		for victim in enemies:
			if victim != e and victim.hp > 0 and victim.p.distance_to(e.p) < 75: damage_with_leech(victim, damage * 0.35, leech)
	if element == 2 or has_trait(spell, "effect", "Chain"):
		traits.arc(self, e, damage, leech, spell)
	if has_trait(spell, "effect", "Blast") and e.hp <= 0:
		add_player_visual(e.p, element, "field", 65.0, 0.48)
		burst(e.p, 65, COLORS[element], true)
		for other in enemies:
			if other != e and other.hp > 0 and other.p.distance_to(e.p) < 65: damage_with_leech(other, damage * 0.3, leech)

# Use the strongest overlap once per interval, regardless of crowd size.
func tick_contact(dt: float):
	contact_cooldown = maxf(0, contact_cooldown - dt)
	if contact_cooldown > 0 or room_clear or clone_growth.grace > 0 or seal_mob_grace > 0: return
	var damage := 0.0
	for foe in enemies:
		if foe.boss or foe.hp <= 0 or foe.get("freeze", 0.0) > 0: continue
		var reach: float = foe.r + 13.0
		if player.distance_squared_to(foe.p) <= reach * reach:
			damage = maxf(damage, (8.0 if foe.elite else 4.0) * foe.get("force", 1.0))
	if damage > 0:
		contact_cooldown = 0.65
		take_damage(damage, -1, false, "접촉 피해")

func enemy_attack_reach(enemy: Dictionary) -> float:
	match enemy.type:
		"Golem": return 77.0
		"Knight": return 52.0
		"Hound": return 62.0
		"Rat": return 32.0
		_: return 39.0

const RANGED_ENEMIES: = ["Tome", "Scribe", "Drone", "Echo"]


func melee_origin(enemy: Dictionary) -> Vector2:
	if enemy.type not in ["Hound", "Rat"]: return enemy.p
	var step: = 22.0 if enemy.type == "Hound" else 10.0
	return move_enemy(enemy.p, enemy.attack_aim * step)

func melee_hits(enemy: Dictionary, origin: Vector2, point: Vector2) -> bool:
	var delta: = point - origin
	var reach: = enemy_attack_reach(enemy)
	return delta.length_squared() <= reach * reach and (delta.length_squared() < 4.0 or enemy.attack_aim.dot(delta.normalized()) >= 0.56)

func update_enemy_attack(enemy: Dictionary, delta: Vector2, casting: bool, dt: float) -> bool:
	var windup: = float(enemy.get("attack_windup", 0.0))
	if windup > 0.0:
		enemy.attack_windup = maxf(0.0, windup - dt)
		if enemy.attack_windup > 0.0: return true
		var aim: Vector2 = enemy.attack_aim
		enemy["attack_release"] = 0.24
		if enemy.p.distance_squared_to(player) < 420 * 420:
			sfx("mob_snap" if casting or enemy.type in ["Hound", "Rat"] else ("mob_slam" if enemy.type == "Golem" else "mob_swing"))
		enemy.clock = (1.65 if enemy.type == "Drone" else 2.5) if casting else 0.85
		if casting:
			if enemy.get("familiar", -1) >= familiars.DREAM_START:
				familiars.cast(self, enemy, aim)
				return true
			var records: Array = echo_record.get("spells", [])
			var past: Dictionary = records[int(elapsed) % records.size()] if stage == 4 and not records.is_empty() else {}
			var element: = clampi(int(past.get("element", 0)), 0, ELEMENTS.size() - 1)
			if enemy.has("familiar"): element = familiars.profile(enemy.familiar)[5]
			var enhanced: bool = enemy.get("trial83", false) and not past.is_empty()
			var count: = 5 if enhanced and past.get("shape", "Bolt") != "Bolt" else 1
			var speed: = 210.0 if enhanced else (245.0 if enemy.type == "Drone" else 180.0)
			var damage: = 8.0 + minf(8.0, float(past.get("power", 1))) if enhanced else 5.0
			if enemy.get("opening_tome", false):
				speed = 145.0
				damage = 3.0
			damage *= enemy.get("force", 1.0) * (1.65 if enemy.elite else 1.0)
			for i in range(count):
				var spread: = (float(i) - float(count - 1) * 0.5) * 0.23
				shots.append({"weavable": not enemy.get("trial83", false) and not enemy.get("boss", false), "p": enemy.p, "v": aim.rotated(spread) * speed, "life": 3.0, "r": 7.0 if enhanced else 6.0, "damage": damage, "color": COLORS[element], "hostile": true, "shape": "Bolt", "element": element})
		else:
			enemy.p = melee_origin(enemy)
			if melee_hits(enemy, enemy.p, player):
				take_damage((19.0 if enemy.elite else 10.0) * enemy.get("force", 1.0) * pow(1.2, combat_depth()))
		return true
	enemy.clock -= dt
	if enemy.get("attack_release", 0.0) > 0.0: return true
	var reach: = 305.0 if casting else enemy_attack_reach(enemy)
	if enemy.get("opening_tome", false): reach = 450.0
	if enemy.clock <= 0.0 and delta.length() <= reach - 2.0:
		var duration: = 0.48 if casting else (0.68 if enemy.type == "Golem" else 0.42)
		if enemy.type == "Golem" or casting: sfx("windup", 0.78)
		enemy["attack_windup"] = duration
		enemy["attack_duration"] = duration
		enemy["attack_aim"] = delta.normalized() if delta.length_squared() > 0.0001 else Vector2.RIGHT
		return true
	return false

const MAJOR_NAMES: = ["망치 내려찍기", "흩날리는 책장", "노을 봉인", "두 번 내려찍기", "거꾸로 걷는 그림자"]

func cast_boss_major(enemy: Dictionary):
	var aim: Vector2 = player
	var first: = biome_marks82.size()
	var damage: float = 29.0 + stage * 2.0 + endless_boss_tier() * 2.0
	var arena: = WIDE_ARENA

	match stage:
		0:
			for x in [-110, 110]:
				add_biome_mark82(aim, 0, 1.2, 0.34, Rect2(aim.x + x - 32, arena.position.y, 64, arena.size.y), damage)
			add_biome_mark82(aim, 0, 2.05, 0.34, Rect2(arena.position.x, aim.y - 32, arena.size.x, 64), damage)
		1:

			var side: = 1 if aim.y < 390 else -1
			for j in 4:
				var y: float = aim.y + side * [0, 86, 172, 0][j]
				var band: = Rect2(arena.position.x, y - 36, arena.size.x, 72)
				add_biome_mark82(aim, 0, 1.05 + j * 0.46, 0.23, band, damage)
		2:

			add_biome_mark82(aim, 295, 1.08, 0.33, Rect2(), damage, 164)
			add_biome_mark82(aim, 172, 1.52, 0.27, Rect2(), damage, 80)
			add_biome_mark82(aim, 83, 2.57, 0.24, Rect2(), damage)
		3:
			var axis: Vector2 = enemy.p.direction_to(aim)
			if axis.is_zero_approx(): axis = Vector2.DOWN
			var decoy: Vector2 = double_position if double_active else aim + axis * 175
			var landing: = safe_spawn(aim + (decoy - aim).limit_length(340))
			add_biome_mark82(landing, 91, 1.08, 0.24, Rect2(), damage)
			biome_marks82.back().leap = true
			biome_marks82.back().jump_from = enemy.p
			add_biome_mark82(aim, 114, 2.1, 0.24, Rect2(), damage)
			biome_marks82.back().leap = true
			biome_marks82.back().jump_from = landing
			add_biome_mark82(aim, 240, 2.81, 0.22, Rect2(), damage, 137)
		4:

			var trail: Array = enemy.get("footprints", [])
			if not trail.is_empty(): trail[-1] = aim
			for j in 3:
				var q: Vector2 = trail[-1 - j] if trail.size() > j else aim.lerp(enemy.p, j * 0.36)
				add_biome_mark82(q, 72, 1.02 + j * 0.62, 0.32, Rect2(), damage)
			enemy.footprints = []
	for j in range(first, biome_marks82.size()): biome_marks82[j].major = true
	archipelago.add_lap_marks(self, aim, damage)
	register_boss_marks(first)
	boss_pattern_hit = false
	endless_variation_active = true
	enemy["major_clock"] = 15.0
	enemy["major_casting"] = true
	boss_clock = 3.2

func guardian_cast(origin: Vector2):
	boss_pattern_hit = false
	var first_index: = biome_marks82.size()
	match stage:
		1:
			var band: = Rect2(WIDE_ARENA.position.x, player.y - 29.0, WIDE_ARENA.size.x, 58.0)
			add_biome_mark82(player, 0.0, 1.1, 0.3, band)
			if boss_phase > 0:
				var cross: = Rect2(player.x - 29.0, WIDE_ARENA.position.y, 58.0, WIDE_ARENA.size.y)
				add_biome_mark82(player, 0.0, 1.7, 0.3, cross)
		2:
			add_biome_mark82(player, 61.0, 0.95, 0.27)
			var offset: = Vector2(116.0 if player.x < 640.0 else -116.0, 0.0)
			add_biome_mark82(safe_spawn(player + offset), 55.0, 1.5, 0.3)
			if boss_phase > 0:
				add_biome_mark82(safe_spawn(player - offset), 55.0, 1.9, 0.3)
		3:
			biome_turn82 += 1
			var band: = Rect2(player.x - 29.0, WIDE_ARENA.position.y, 58.0, WIDE_ARENA.size.y)
			if biome_turn82 % 2 == 0:
				band = Rect2(WIDE_ARENA.position.x, player.y - 29.0, WIDE_ARENA.size.x, 58.0)
			add_biome_mark82(player, 0.0, 1.2, 0.8, band)
			if boss_phase > 0:
				var offset: = Vector2(104.0, 0.0) if biome_turn82 % 2 == 1 else Vector2(0.0, 104.0)
				band.position += offset if biome_turn82 % 4 < 2 else - offset
				add_biome_mark82(player, 0.0, 1.85, 0.32, band)
		4:
			for offset in [-96.0, 96.0]:
				var mirror: = safe_spawn(origin + Vector2(offset, 0.0))
				var direction: = mirror.direction_to(player)
				add_spell_visual(mirror, 2, "cast", 44.0, 0.5, direction)
				var spreads: = [-0.19, 0.0, 0.19] if boss_phase > 0 else [-0.15, 0.15]
				for spread in spreads:
					shots.append({"p": mirror, "v": direction.rotated(spread) * 180.0, "life": 3.4, "r": 7.0, "damage": 12.0, "color": COLORS[2], "hostile": true, "shape": "Bolt", "element": 2, "guardian_volley": true})
			guardian_volley_pending = true
	register_boss_marks(first_index)

func expose_boss(reflected: = false):
	if not boss_spawned or seal_locked: return
	boss_exposure = maxf(boss_exposure, BOSS_EXPOSURE_DURATION)
	boss_clock = boss_exposure + 1.2
	if boss_release.broken <= 0: sfx("riposte" if reflected else "reward")

func update_warden_attack(enemy: Dictionary, dt: float):
	if phase_guard > 0.0: return
	if warden_charge_time > 0.0:
		var aim: Vector2 = enemy.attack_aim
		var before: Vector2 = enemy.p
		enemy.p = move_actor(before, aim * minf(warden_charge_time, dt) * (610.0 if boss_phase > 0 else 550.0), enemy.r)
		var closest: = before if before == enemy.p else Geometry2D.get_closest_point_to_segment(player, before, enemy.p)
		if not warden_charge_hit and player.distance_to(closest) <= float(enemy.r) + 13.0:
			warden_charge_hit = true
			take_boss_hit(24.0)
		warden_charge_time = maxf(0.0, warden_charge_time - dt) if not enemy.p.is_equal_approx(before) else 0.0
		if not warden_charge_hit and mirror.bait > 0:
			var gate: = before if before.is_equal_approx(enemy.p) else Geometry2D.get_closest_point_to_segment(double_position, before, enemy.p)
			if gate.distance_to(double_position) < enemy.r + 22 and mirror.resolve(self, double_position, mirror.REGION_ELEMENT[0], false, int(enemy.get("mirror_charge_id", -1))):
				enemy.erase("mirror_charge_id")
				burst(double_position, 70, Color("f6c77d"))
				return
		if warden_charge_time <= 0.0:
			enemy.erase("mirror_charge_id")
			if not warden_charge_hit:
				expose_boss()
			else:
				boss_clock = 1.6
		return
	var windup: = float(enemy.get("attack_windup", 0.0))
	if windup > 0.0:
		enemy.attack_windup = maxf(0.0, windup - dt)
		if enemy.attack_windup <= 0.0:
			enemy["attack_release"] = 0.24
			star_loop.imprint.release_warden(self, enemy)
			if enemy.warden_attack == "slam":
				if player.distance_to(enemy.p) <= WARDEN_SLAM_RADIUS:
					take_boss_hit(24.0 if boss_phase > 0 else 20.0)
					boss_clock = 1.35
				elif mirror.bait <= 0 or double_position.distance_to(enemy.p) > WARDEN_SLAM_RADIUS or not mirror.resolve(self, double_position, mirror.REGION_ELEMENT[0]):
					expose_boss()
			else:
				warden_charge_time = 0.62
				warden_charge_hit = false
			sfx("boss")
		return
	if boss_clock <= 0.0:
		if endless_mode:
			var variation: = next_endless_boss_variation(1)
			if variation >= 0:
				cast_endless_boss_variation(variation)
				return
		var close: = player.distance_to(enemy.p) <= WARDEN_SLAM_RADIUS
		var slam: bool = close and (enemy.get("warden_attack", "") == "charge" or boss_phase > 0 and not enemy.has("warden_attack"))
		var aim: Vector2 = enemy.p.direction_to(player)
		var duration: = WARDEN_SLAM_WINDUP if slam else WARDEN_WINDUP
		if endless_mode: duration *= BOSS_WINDUP_SCALE
		enemy["warden_attack"] = "slam" if slam else "charge"
		enemy["attack_aim"] = aim if aim.length_squared() > 0.01 else Vector2.RIGHT
		enemy["attack_windup"] = duration
		enemy["attack_duration"] = duration
		sfx("threat")
		star_loop.imprint.opening(self)
	else:
		enemy.p = move_enemy(enemy.p, enemy.p.direction_to(player) * float(enemy.speed) * dt)

func is_campaign_finale() -> bool:
	return stage > 0 and room == LAST_ZONE83 and replay_id < 0

func next_endless_boss_variation(base_patterns: int) -> int:
	var added: = endless_boss_tier()
	var position: = posmod(endless_boss_cursor + added - 1, base_patterns + added) if added > 0 else endless_boss_cursor % base_patterns
	endless_boss_cursor += 1
	return position if position < added else - (position - added + 1)

func cast_endless_boss_variation(variation: int):

	endless_variation_active = true
	boss_pattern_hit = false
	var first_index: = biome_marks82.size()
	var aim: Vector2 = player
	var damage: = 13.0 + float(endless_boss_tier()) * 2.0
	match variation:
		0:
			add_biome_mark82(aim, 58.0, 1.0, 0.32, Rect2(), damage)
			for side in [-1, 1]:
				var offset: = Vector2(114.0 * float(side), 0.0) if stage % 2 == 0 else Vector2(0.0, 105.0 * float(side))
				add_biome_mark82(safe_spawn(aim + offset), 55.0, 1.65, 0.32, Rect2(), damage)
		1:
			for side in [-1, 1]:
				var vertical: bool = (stage + boss_phase) % 2 == 0
				var band: = Rect2(aim.x + 95.0 * float(side) - 28.0, WIDE_ARENA.position.y, 56.0, WIDE_ARENA.size.y)
				if not vertical:
					band = Rect2(WIDE_ARENA.position.x, aim.y + 95.0 * float(side) - 28.0, WIDE_ARENA.size.x, 56.0)
				add_biome_mark82(aim, 0.0, 1.25 if side < 0 else 1.85, 0.34, band, damage)
		2:
			add_biome_mark82(aim, 60.0, 1.12, 0.28, Rect2(), damage)
			add_biome_mark82(aim, 144.0, 1.82, 0.38, Rect2(), damage, 76.0)
			add_biome_mark82(aim, 69.0, 2.45, 0.3, Rect2(), damage)
	register_boss_marks(first_index)
	boss_clock = 3.6

func cast_finale_signature():
	endless_variation_active = false
	boss_pattern_hit = false
	boss_counter_regions.clear()
	var first_index: = biome_marks82.size()
	var aim: Vector2 = player
	var arena: = WIDE_ARENA
	match stage:
		1:
			var first_y: = clampf(aim.y - 33.0, arena.position.y, arena.end.y - 66.0)
			var second_y: = clampf(first_y + (130.0 if aim.y < arena.get_center().y else -130.0), arena.position.y, arena.end.y - 66.0)
			add_biome_mark82(aim, 0.0, 1.25, 0.32, Rect2(arena.position.x, first_y, arena.size.x, 66.0), 16.0)
			add_biome_mark82(aim, 0.0, 1.9, 0.32, Rect2(arena.position.x, second_y, arena.size.x, 66.0), 16.0)
		2:
			add_biome_mark82(aim, 62.0, 1.1, 0.32, Rect2(), 14.0)
			var inner: = 77.0
			var outer: = 137.0 if boss_phase == 0 else 167.0
			add_biome_mark82(aim, outer, 1.85, 0.32, Rect2(), 18.0, inner)
		3:
			var vertical: = Rect2(aim.x - 35.0, arena.position.y, 70.0, arena.size.y)
			var horizontal: = Rect2(arena.position.x, aim.y - 35.0, arena.size.x, 70.0)
			var reverse: = boss_phase == 2 or finale_cast_count % 4 == 3
			add_biome_mark82(aim, 0.0, 1.2, 0.33, horizontal if reverse else vertical, 16.0)
			add_biome_mark82(aim, 0.0, 1.82, 0.33, vertical if reverse else horizontal, 16.0)
		4:
			var fallback: = safe_spawn(aim + Vector2(108.0 if aim.x < arena.get_center().x else -108.0, 0.0))
			var echo: = finale_last_target if finale_last_target != Vector2.ZERO and finale_last_target.distance_to(aim) >= 84.0 else fallback
			add_biome_mark82(aim, 66.0, 1.15, 0.3, Rect2(), 16.0)
			add_biome_mark82(echo, 63.0, 1.8, 0.3, Rect2(), 16.0)
			finale_last_target = aim
	register_boss_marks(first_index)

func register_boss_marks(first_index: int, element: int = -1):
	boss_counter_regions.clear()
	for index in range(first_index, biome_marks82.size()):
		var mark: Dictionary = biome_marks82[index]
		if endless_mode and not seal_locked:
			mark.warning *= BOSS_WINDUP_SCALE
		mark["signature"] = true
		mark["element"] = element if element >= 0 else mirror.REGION_ELEMENT[stage]
		boss_counter_regions.append(mark)
	if not boss_counter_regions.is_empty():
		sfx("threat")
		star_loop.imprint.opening(self)

func commit_moving_attack(boss: Dictionary, first: int, cooldown: float):
	crown.echo_delay = -1
	register_boss_marks(first, crown.element() if crown.id >= 0 else archipelago.ELEMENT[island_region])
	boss_pattern_hit = false
	endless_variation_active = true
	mirror.armed_cast = -1
	boss.major_clock = cooldown
	boss.major_casting = true

	var clear: = 0.0
	for i in boss_counter_regions.size():
		var m: Dictionary = boss_counter_regions[i]
		m.order = i
		clear = maxf(clear, m.warning + m.duration)
	boss_clock = clear * BOSS_CAST_RATE + 0.8
	biome_clock82 = maxf(biome_clock82, clear + 0.4)
	if crown == sovereign: sovereign.strike_clock = maxf(sovereign.strike_clock, clear + 0.4)

func landed_in_counter_position() -> bool:
	var first: Dictionary = boss_counter_regions[0]
	var second: Dictionary = boss_counter_regions[1]
	match stage:
		1:
			var upper: Rect2 = first.rect if first.rect.position.y < second.rect.position.y else second.rect
			var lower: Rect2 = second.rect if first.rect == upper else first.rect
			return player.y >= upper.end.y and player.y < lower.position.y
		2:
			return player.distance_to(second.pos) < float(second.inner)
		3:
			return not first.rect.has_point(player) and not second.rect.has_point(player)
		4:
			return player.distance_to(first.pos) >= float(first.radius) and player.distance_to(second.pos) >= float(second.radius)
	return false

func boss_title() -> String:
	if crown.id >= 0: return crown.title()
	var base: String = archipelago.BOSSES[island_region] if island_region >= 0 else STORY_BOSS_NAMES[stage]
	return ("각성 " if endless_mode and tower_floor() > 180 else "") + base

func boss_legacy() -> int:
	if crown == sovereign: return 40 + sovereign.key
	return 20 + upper.k if crown == upper else 15 + crown.id if dream.index >= 0 else tower_echo.region(tower_floor())

func boss_thresholds() -> Array:
	if crown.id >= 0: return [0.65, 0.3] if crown.hard else [0.5]
	if stage == 0: return [0.5] if replay_id < 0 else []
	if guardian_started: return [0.5]
	if stage == 4: return [0.7, 0.3]
	return [0.68, 0.34] if stage == 3 else [0.5]

func boss_cast(e):
	if endless_mode and crown.id < 0 and island_region < 0 and stage in [1, 2, 3, 4]:
		e.pose_until = elapsed + 0.32

		if stage == 4 and e.get("echo_next", false):
			e.echo_next = false
		else:
			duels.volley(self, e)
			if stage == 4: e.echo_next = true
			return
	var old = {"shape": "Bolt", "element": 2} if stage == 4 else {"shape": ["Bolt", "Field", "Orbit", "Field"][stage], "element": stage % 4}
	var old_spells = echo_record.get("spells", [])
	if stage == THEMES.size() - 1 and old_spells is Array and not old_spells.is_empty():
		old = old_spells[echo_cursor % old_spells.size()]
		echo_cursor += 1
	var old_shape = str(old.get("shape", "Bolt"))
	var old_element = clampi(int(old.get("element", 2)), 0, ELEMENTS.size() - 1)
	var n = 10 if old_shape == "Orbit" else (6 if old_shape == "Field" else 3)
	n += boss_phase * 2
	if stage == 4:
		if has_trait(old, "modifier", "wide"): n += 2
		n += mini(3, floori(float(old.get("power", 1)) / 3.0))
		if "blood" in echo_record.get("contracts", []): n += 2
		if has_trait(old, "effect", "Blast"): boss_pending = {"p": player, "time": 0.85, "radius": 75.0, "damage": 22.0, "element": old_element}
		if has_trait(old, "effect", "Chain"): n += 2
		if has_trait(old, "trigger", "critical") and echo_cursor % 3 == 0: n += 2
		if has_trait(old, "trigger", "kill") and echo_cursor % 3 == 0: boss_pending = {"p": player, "time": 0.85, "radius": 90.0, "damage": 22.0, "element": old_element}
		if has_trait(old, "effect", "Leech") and echo_cursor % 3 == 0: e.hp = minf(e.max, e.hp + e.max * 0.004)
	if boss_phase > 0 and stage == 4 and echo_cursor % 2 == 0:
		old_shape = "Orbit"
	if boss_phase == 2 and stage == 4 and not is_campaign_finale():
		for j in range(3):
			var q = player + Vector2.from_angle(j * TAU / 3.0 + elapsed) * 100.0
			if on_floor(q): echo_hazards.append({"p": q, "life": 1.2, "element": old_element, "radius": 58.0})
	n = mini(n, 18)
	var a = (player - e.p).angle()
	for i in range(n):
		var theta = a + TAU * float(i) / n if old_shape != "Bolt" else a + (i - float(n - 1) / 2) * 0.23
		shots.append({"p": e.p, "v": Vector2.from_angle(theta) * (235.0 + 15.0 * boss_phase) * (BOSS_PROJECTILE_SPEED if endless_mode else 1.0), "life": 4.0, "r": 9.0, "damage": (20.0 + stage * 3.5) * (1.12 if has_trait(old, "modifier", "focus") else 1.0), "color": COLORS[old_element], "boss_shot": true, "hostile": true, "shape": old_shape, "element": old_element})

func spawn_motes81(p: Vector2, c: Color, count: int, strong: bool, player_fx: = false):
	for j in range(count if int(options84.particles) == 1 else (maxi(1, floori(float(count) / 2.0)) if int(options84.particles) == 0 else count * 2)):
		if motes81.size() >= [90, 180, 300][int(options84.particles)]: break
		var angle: float = TAU * float(j) / float(count) + anim_time * 7.0
		var speed: float = (100.0 if strong else 65.0) + float(j % 4) * 22.0
		var life: float = 0.24 + float(j % 4) * 0.055
		motes81.append({"player_fx": player_fx, "p": p, "v": Vector2.from_angle(angle) * speed, "life": life, "max": life, "c": c, "size": 3.0 if strong else 1.6})

func update_motes81(dt: float):
	for m in motes81:
		m.life -= dt
		m.p += m.v * dt
		m.v *= exp(-3.4 * dt)
		m.v.y += 72.0 * dt
	motes81 = motes81.filter( func(m): return m.life > 0.0)

func near_mages(point: Vector2, radius: float) -> bool:
	return point.distance_squared_to(player) < radius * radius or (double_active and point.distance_squared_to(double_position) < radius * radius)

func draw_motes81(crowded: bool):
	for m in motes81:
		if not options84.skill_fx and m.player_fx: continue
		var a: float = clampf(float(m.life) / float(m.max), 0.0, 1.0)
		var q: Vector2 = m.p
		if m.player_fx: a *= spell_alpha()
		if crowded and m.player_fx and near_mages(q, 135): a *= 0.32
		var v: Vector2 = m.v
		var c: Color = m.c
		var tail: Vector2 = v * 0.055
		draw_target.draw_line(q - tail, q, Color(c, a * 0.32), float(m.size) * 2.5, true)
		draw_target.draw_line(q - tail * 0.55, q, Color(c.lightened(0.65), a), float(m.size), true)

func burst(p, r, c, player_fx: = false):
	if state == "memory_room":
		past_mage.room.sparks.append({"p": p, "r": r, "color": c, "life": 0.24})
		return
	if sparks.size() < 350: sparks.append({"player_fx": player_fx, "p": p, "r": r, "color": c, "life": 0.24})

const SKILL_PIXEL_ICONS = preload("res://art/reboot100/skill-pixel-icons.png")
const SKILL_ICON_SHAPES: = ["Bolt", "Orbit", "Field"]
const UPGRADE_PIXEL_ICONS = preload("res://art/reboot100/upgrade-pixel-icons.png")
const UPGRADE_ICON_KEYS: = ["shots", "pierce", "bolt", "orbit", "field", "power", "mastery", "blast", "chain", "leech", "focus", "wide", "critical", "kill", "threat", "horde", "study", "guard", "magnet", "haste"]

const RISK_UPGRADES: = [
	{"kind": "threat", "name": "위험한 계약", "desc": "적 체력 +15%p · 받는 피해 +10%p · 경험치 +35%p", "color": "eea39e"},
	{"kind": "horde", "name": "우르르 소환", "desc": "웨이브 적 수 +%d%%p · 경험치 +20%%p\nLv.10 · 마지막 증원은 빠른 약체 무리" % HORDE_PERCENT_PER_LEVEL, "color": "eac388"},
]
const GROWTH_UPGRADES: = [
	{"kind": "wind", "name": "구름 신발", "desc": "이동 속도 +3%p", "color": "a7e6ff"},
	{"kind": "fortune", "name": "행운 주머니", "desc": "골드 획득량 +6%p", "color": "ffd686"},
	{"kind": "precision", "name": "매의 눈", "desc": "치명타 피해 +8%p", "color": "fba3ae"},
	{"kind": "shell", "name": "거북이 등딱지", "desc": "방어력 +10", "color": "9be5b3"},
	{"kind": "hourglass", "name": "달빛 모래시계", "desc": "궁극기 재사용 시간 -2%p", "color": "ceb5ff"},
	{"kind": "resonance", "name": "울림 방울", "desc": "분신 메아리 피해 +10%p", "color": "ffbede"},
	{"kind": "study", "name": "집중 수련", "desc": "경험치 +15%p", "color": "a9d7ff"},
	{"kind": "strength", "name": "마력 단련", "desc": "공격 배율 +12%p", "color": "efb0df"},
	{"kind": "guard", "name": "튼튼한 망토", "desc": "최대 체력 +15 · 방어력 +5 · 체력 15 회복", "color": "a2dbc6"},
	{"kind": "magnet", "name": "반짝이 자석", "desc": "경험치 보석과 전리품 획득 범위 +45", "color": "c3b2ff"},
]

func power_card(slot: int, levels: int) -> Dictionary:
	var spell: Dictionary = spells[slot]
	var factor: = spell_hit_factor(spell.shape)
	return {"kind": "power", "slot": slot, "value": levels, "name": "위력 집중" if levels == 1 else "희귀 · 위력 집중", "desc": "타격 피해 %.1f → %.1f · 위력 +%d%%p  (%d/%d)" % [spell_damage(spell) * factor, spell_damage(spell, levels, 1) * factor, IMPACT_PERCENT, int(spell.get("impact_rank", 0)) + 1, IMPACT_CAP]}

func geometry_cards(spell: Dictionary, slot: int) -> Array:
	var cards: Array = []
	var shape: String = spell.shape
	var current: = spell_radius(spell)
	if int(spell.element) in [4, 5] and int(spell.get("attunement", 0)) < 3:
		var light: = int(spell.element) == 4
		cards.append({"kind": "geometry", "slot": slot, "value": "attunement", "name": "새벽의 잔광" if light else "그믐의 손길", "desc": "약해진 적에게 추가 피해 +20%p · 숙련도 +1" if light else ("밀어내는 거리 +12 · 숙련도 +1" if shape == "Field" else "끌어당기는 거리 +12 · 숙련도 +1")})
	if int(spell.get("size_bonus", 0)) < GEOMETRY_UPGRADE_CAP:
		var title: = "투사체 크기 확대" if shape == "Bolt" else ("회전 범위 확대" if shape == "Orbit" else "폭발 범위 확대")
		var after: = spell.duplicate()
		after.power = mini(SPELL_POWER_CAP, after.power + 1)
		after.size_bonus = int(after.get("size_bonus", 0)) + 1
		var description: = "공격 반경 %s → %s · 숙련도 +1" % [str(snappedf(current, 0.1)), str(snappedf(spell_radius(after), 0.1))]
		cards.append({"kind": "geometry", "slot": slot, "value": "size_bonus", "name": title, "desc": description})
	if shape == "Bolt":
		if int(spell.get("shot_bonus", 0)) < GEOMETRY_UPGRADE_CAP:
			var count: = bolt_count(spell)
			var after: = spell.duplicate()
			after.power = mini(SPELL_POWER_CAP, after.power + 1)
			var next_count: = bolt_count(after) + 1
			cards.append({"kind": "geometry", "slot": slot, "value": "shot_bonus", "name": "투사체 +%d" % (next_count - count), "desc": "한 번에 %d발 → %d발 · 숙련도 +1" % [count, next_count]})
		if int(spell.get("pierce_bonus", 0)) < GEOMETRY_UPGRADE_CAP:
			var pierce: = rank46(11) + int(spell.get("pierce_bonus", 0))
			cards.append({"kind": "geometry", "slot": slot, "value": "pierce_bonus", "name": "관통 +1", "desc": "추가 관통 %d → %d마리 · 숙련도 +1" % [pierce, pierce + 1]})
	return cards

func run_upgrade_level(kind: String) -> int:
	match kind:
		"threat": return threat_stacks
		"horde": return horde_stacks
	return int(stat_upgrade_levels.get(kind, -1))

var combat_notes: = preload("res://combat_notes.gd").new()
var reroll_notice: = ""
var held_choice: = -1
var upgrade_focus: = -1
var upgrade_detail: = false
var last_pick_frame: = -1
var chain_pick: = {}
const UPGRADE_DETAIL: = Rect2(1032, 93, 184, 52)

func same_upgrade(a: Dictionary, b: Dictionary) -> bool:
	return a.kind == b.kind and a.get("value") == b.get("value") and a.get("slot") == b.get("slot") and a.get("shape") == b.get("shape")

func reroll_prefix() -> String:
	return "" if touch.enabled else OS.get_keycode_string(REROLL_KEY) + "   "

func reroll_choices():
	if state != "upgrade" or guardian_reward_pending or rerolls <= 0 or choices.is_empty(): return
	var old: = choices.duplicate()
	var held: = held_choice
	var focus: = upgrade_focus
	var best: = old.duplicate()
	var fewest_repeats: = old.size() - (1 if held >= 0 else 0)
	for attempt in range(12):
		make_choices(false)
		if held >= choices.size(): continue
		if held >= 0: choices[held] = old[held]
		var repeats: = 0
		var unique: = true
		for i in range(choices.size()):
			for j in range(i):
				if same_upgrade(choices[i], choices[j]): unique = false
			if i != held and old.any( func(c): return same_upgrade(c, choices[i])): repeats += 1
		if unique and repeats < fewest_repeats:
			best = choices.duplicate()
			fewest_repeats = repeats
			if repeats == 0: break
	if best != old: rerolls -= 1
	reroll_notice = "다른 선택지가 없어 횟수를 유지했어요" if best == old else ""
	choices = best
	held_choice = held
	upgrade_focus = mini(focus, choices.size() - 1)

func spell_supports(spell: Dictionary) -> Array[String]:
	var result: Array[String] = []
	for kind in SUPPORT_TYPES:
		for value in SUPPORT_TYPES[kind]:
			if has_trait(spell, kind, value): result.append(value)
	return result

func can_take_general(kind: String) -> bool:
	var rank: = run_upgrade_level(kind)
	return rank >= 0 and rank < RUN_UPGRADE_CAP and (rank > 0 or general_slots.size() < GENERAL_SLOT_CAP)

func support_available(slot: int) -> bool:

	return support_training[slot] < SUPPORT_CAP and spell_supports(spells[slot]).size() < SUPPORT_CAP

func rolls_full() -> bool:
	return rerolls >= crowd.ROLLS or training_complete()

func free_roll_label() -> String:
	if not rolls_full(): return "Card reroll +1" if options84.english else "레벨업 새로고침 +1"
	return altar.reward_label(self)

func give_free_roll() -> String:
	if rolls_full(): return altar.grant(self)
	var label: = free_roll_label()
	rerolls += 1
	return label

func training_complete() -> bool:
	if general_slots.size() < GENERAL_SLOT_CAP or spells.size() < run_slot_cap: return false
	for card in general_slots:
		if run_upgrade_level(card.kind) < RUN_UPGRADE_CAP: return false
	for slot in range(spells.size()):
		if slot_training[slot] < SLOT_TRAINING_CAP or support_available(slot): return false
	return true

func make_choices(pair_spells: = true):
	reroll_notice = ""
	held_choice = -1
	upgrade_focus = 0 if keyboard.active else -1
	var pool: Array = []
	var upgrades: Array = []
	for slot in range(spells.size()):
		var spell: Dictionary = spells[slot]
		var local_pool: = []
		if slot_training[slot] < SLOT_TRAINING_CAP:
			var shapes: = geometry_cards(spell, slot)
			for card in shapes:
				if spell.power < SPELL_POWER_CAP:
					card.desc = card.desc.replace("숙련도 +1", "마법 Lv. +1")
				upgrades.append(card)
			if spell.power < SPELL_POWER_CAP and spell.get("impact_rank", 0) < IMPACT_CAP:
				var rare: bool = rng.randf() < rank46(20) * 0.05 + rank46(22) * 0.15 and spell.power <= SPELL_POWER_CAP - 2
				local_pool.append(power_card(slot, 2 if rare else 1))
			elif shapes.is_empty():
				local_pool.append({"kind": "mastery", "name": "원소 연구", "desc": "숙련도 +2"})
		if support_available(slot):
			for effect in ["Blast", "Chain", "Leech"]:
				if effect == "Chain" and spell.element == 2: continue
				if effect == "Leech" and no_heal: continue
				if not has_trait(spell, "effect", effect): local_pool.append({"kind": "effect", "value": effect, "name": effect, "desc": "흡혈 1.5% · 총 회복 초당 1.2 한도" if effect == "Leech" else "%s 추가" % ko(effect)})
			for mod in ["focus", "wide"]:
				if mod == "wide" and spell_reach_factor(spell) >= 2.0: continue
				if not has_trait(spell, "modifier", mod): local_pool.append({"kind": "modifier", "value": mod, "name": "집중 룬" if mod == "focus" else "확장 룬", "desc": "주문 피해 +18%" if mod == "focus" else "기본 반경 +25%"})
			for trigger in ["critical", "kill"]:
				if not has_trait(spell, "trigger", trigger): local_pool.append({"kind": "trigger", "value": trigger, "name": "치명 각인" if trigger == "critical" else "처형 각인", "desc": "추가 폭발"})
		for option in local_pool:
			option["slot"] = slot
			pool.append(option)
	pool.shuffle()
	upgrades.shuffle()
	guidebook.prioritize(self, upgrades, pool)

	if pair_spells and (level == 2 or level % 5 == 0):
		for i in range(upgrades.size() - 1, -1, -1):
			var option: Dictionary = upgrades[i]
			if level == 2:
				var preferred: = "shot_bonus" if spells[0].shape == "Bolt" else "size_bonus"
				if option.slot != 0 or option.value != preferred: continue
			var j: = pool.find_custom( func(c): return c.kind == "power" and c.slot == option.slot)
			if j < 0: continue
			upgrades.append(upgrades.pop_at(i))
			pool.append(pool.pop_at(j))
			break
	choices = []
	if not upgrades.is_empty(): choices.append(upgrades.pop_back())
	if not pool.is_empty(): choices.append(pool.pop_back())
	var general: Array = []
	for card in GROWTH_UPGRADES + RISK_UPGRADES:
		if can_take_general(card.kind): general.append(card)
	general.shuffle()
	if spells.size() < run_slot_cap and level >= spells.size() * 3:
		var new_pool: Array = []
		for el in range(ELEMENTS.size()):
			for shape in ["Bolt", "Orbit", "Field"]:
				new_pool.append({"kind": "unlock", "value": el, "shape": shape, "name": ELEMENTS[el], "desc": "%s · %s · Lv.%d" % [ko(ELEMENTS[el]), ko(shape), 1 + rank46(23)], "slot": -1})
		new_pool.shuffle()
		if run_slot_cap == 4: guidebook.offer(self, new_pool)
		else: choices.push_front(new_pool[0])
	if choices.size() < 3 and not general.is_empty(): choices.append(general.pop_back())
	var remaining: = pool + upgrades + general
	remaining.shuffle()
	choices.append_array(remaining.slice(0, 3 - choices.size()))

func has_trait(sp: Dictionary, key: String, value: String) -> bool:
	return value in sp.get(key + "s", []) or sp.get(key, "") == value

func add_trait(sp: Dictionary, key: String, value: String):
	var values: Array = sp.get(key + "s", []).duplicate()
	var old = sp.get(key, "")
	if old not in ["", "None"] and not old in values: values.append(old)
	if not value in values: values.append(value)
	sp[key + "s"] = values
	sp[key] = value

func effect_label(sp: Dictionary) -> String:
	var labels: PackedStringArray = []
	for e in ["Blast", "Chain", "Leech"]:
		if has_trait(sp, "effect", e): labels.append(ko(e))
	return "효과 없음" if labels.is_empty() else "+".join(labels)

func preview_ultimate(c: Dictionary) -> int:
	if c.kind in SUPPORT_TYPES: return -1
	var build = spells.duplicate(true)
	if c.kind == "unlock": build.append({"element": c.value, "power": 1 + rank46(23)})
	elif c.kind == "mastery" or (c.kind == "geometry" and build[int(c.slot)].power >= SPELL_POWER_CAP):
		var upgraded: Dictionary = build[int(c.slot)]
		upgraded["mastery_bonus"] = int(upgraded.get("mastery_bonus", 0)) + (2 if c.kind == "mastery" else 1)
	elif c.get("slot", -1) >= 0: build[int(c.slot)].power = mini(SPELL_POWER_CAP, int(build[int(c.slot)].power) + (int(c.value) if c.kind == "power" else 1))
	else: return -1
	var before = available_ults(spells)
	var after = available_ults(build)
	var best = -1
	for i in after:
		if not i in before and (best < 0 or ULT_RECIPES[i].size() > ULT_RECIPES[best].size()): best = i
	if best >= 0: return best
	return -1

func apply_general_delta(kind: String, delta: int):
	match kind:
		"threat":
			var previous_scale: = 1.0 + threat_stacks * 0.15
			threat_stacks += delta
			var health_scale: = (1.0 + threat_stacks * 0.15) / previous_scale
			for enemy in enemies:
				if enemy.hp > 0.0:
					enemy.hp *= health_scale
					enemy.max *= health_scale
			run_xp_bonus += 0.35 * delta
		"horde":
			horde_stacks += delta
			run_xp_bonus += 0.2 * delta
		"wind": speed_mult += 0.03 * delta
		"fortune": shop_gold_bonus += 0.06 * delta
		"shell": armor += 10 * delta
		"study":
			run_xp_bonus += 0.15 * delta
		"strength":
			damage_mult += 0.12 * delta
		"guard":
			max_hp += 15.0 * delta
			armor += 5.0 * delta
			hp = minf(hp, max_hp)
		"magnet":
			pickup_bonus += 45.0 * delta

func select_upgrade(i):
	if state != "upgrade" or i < 0 or i >= choices.size(): return
	var c = choices[i]
	if c.kind == "clone": return
	if c.kind == "power" and (spells[c.slot].power >= SPELL_POWER_CAP or spells[c.slot].get("impact_rank", 0) >= IMPACT_CAP): return
	if c.kind in SUPPORT_TYPES:
		var target: Dictionary = spells[c.slot]
		if has_trait(target, c.kind, c.value): return
	var upgrade_level: = run_upgrade_level(c.kind)
	if upgrade_level >= 0:
		if not can_take_general(c.kind): return
		if upgrade_level == 0: general_slots.append(c)
		if stat_upgrade_levels.has(c.kind): stat_upgrade_levels[c.kind] = upgrade_level + 1
		apply_general_delta(c.kind, 1)
		if c.kind == "guard": heal(15.0)
	elif c.kind in SUPPORT_TYPES:
		if not support_available(c.slot): return
		support_training[c.slot] += 1
	elif int(c.get("slot", -1)) >= 0:
		if slot_training[c.slot] >= SLOT_TRAINING_CAP: return
		slot_training[c.slot] += 1
	var spell = spells[clampi(int(c.get("slot", 0)), 0, spells.size() - 1)]
	var pure: = mono_element(spells)
	var previous_mastery: int = mastery(spells)[pure] if pure >= 0 else 0
	var old_tier: = evolution.tier(spell.power)
	var previous_radius: = spell_radius(spell) if c.kind == "geometry" else 0.0
	match c.kind:
		"guardian_power":
			damage_mult += 0.12
			for active_spell in spells:
				active_spell.power = mini(SPELL_POWER_CAP, active_spell.power + 1)
		"guardian_guard":
			max_hp += 15.0
			armor += 8.0
			heal(25.0)
		"guardian_haste":
			haste += 0.2
			speed_mult += 0.08
		"mastery": spell["mastery_bonus"] = int(spell.get("mastery_bonus", 0)) + 2
		"unlock":
			spells.append({"shape": c.shape, "element": c.value, "effect": "None", "power": 1 + rank46(23), "clock": 0.0})
			if tracked_recipe >= 0 and tracked_recipe not in guidebook.viable(self, spells): tracked_recipe = -1
		"power":
			spell.power = mini(SPELL_POWER_CAP, spell.power + int(c.value))
			spell.impact_rank = int(spell.get("impact_rank", 0)) + 1
		"geometry":
			spell[c.value] = int(spell.get(c.value, 0)) + 1
			if spell.power < SPELL_POWER_CAP:
				spell.power += 1
			else:
				spell["mastery_bonus"] = int(spell.get("mastery_bonus", 0)) + 1
		"effect", "trigger", "modifier":
			add_trait(spell, c.kind, c.value)
	if not guardian_reward_pending:
		var pace_cards := (tower_floor() <= 3 and not boss_spawned) or (first_climb.inaugural and tower_floor() <= 9)
		if endless_mode and replay_id < 0 and pace_cards and not exit_open and not training_complete():
			next_card_at = elapsed + OPENING_PICK_GAP
		pure_surge.upgrade(self, pure, previous_mastery, spell)
		evolution_reward.picked(self, c, card_rect(i), upgrade_level >= 0)
	first_climb.play_pick(self, c, previous_radius)
	if not guardian_reward_pending: first_climb.done(self, "compare")
	last_pick_frame = Engine.get_process_frames()
	chain_pick = {}
	choices.clear()
	levelup_fx = 0.0
	state = "play"
	if guardian_reward_pending:
		relics.append(c.name)
		advance_journey()
		announce83(c.name + " 획득 · 보물 방")
	else:
		if c.kind in ["geometry", "power"] and evolution.tier(spell.power) > old_tier:
			spell.clock = 0.0
			evolution_reward.award(self, c.slot, spell)
		if first_climb.showcase_left <= 0: process_level_gain(true)
		if state == "upgrade": chain_pick = c

const JOURNAL_OPEN: = Rect2(440, 624, 400, 47)
const JOURNAL_BACK: = Rect2(1030, 24, 210, 48)
const JOURNAL_SORT: = Rect2(70, 95, 348, 43)
const JOURNAL_ARCHIVE: = Rect2(940, 630, 260, 50)
const ARCHIVE_LORE: = Rect2(465, 565, 350, 65)
var journal_return: = "title"
var journal_index: = 0
var journal_by_score: = false
var boss_start_time: = 0.0
var boss_start_damage: = 0.0
var fastest_boss: = -1.0
var flawless_bosses: = 0
var swap_hits: = 0
var swap_casts: = 0
var total_healed: = 0.0
var total_absorbed: = 0.0
var total_gold: = 0

func top_hit_spell() -> int:
	var best: = -1
	for id in spell_hits_damage:
		if best < 0 or spell_hits_damage[id] > spell_hits_damage[best]: best = id
	return best

func save_endless_summary(won: = false):
	var icons: = []
	for spell in spells:
		var ranks: = {}
		for key in ["shot_bonus", "size_bonus", "impact_rank", "pierce_bonus"]:
			if spell.has(key): ranks[key] = spell[key]
		icons.append([spell.element, spell.shape, spell.power, ranks])
	var top_pair: = 0
	for mask in pair_uses:
		if pair_uses[mask] > pair_uses.get(top_pair, 0): top_pair = mask
	var logbook: Array = meta.endless_journal
	logbook.push_front({"skin": meta.skin, "cross_count": past_mage.best_count, "cross_angle": past_mage.best_angle,
		"inherited_spell": past_mage.report(), "won": won, "retired": retired, "top_spell": top_hit_spell(), "past_damage": roundi(past_damage), "double_damage": roundi(double_damage), "high_start": high_start, "dream_start": dream_start, "spire_start": spire_start, "island_start": island_start, "score": run_score, "floor": endless_round, "elapsed": elapsed, "level": level,
		"kills": kills, "streak": rhythm.peak, "bosses": bosses_killed, "fastest": fastest_boss, "flawless": flawless_bosses,
		"healed": total_healed, "absorbed": total_absorbed, "gold": total_gold, "buys": shop_purchases,
		"rerolls": shop_rerolls, "swaps": swap_casts, "hits": swap_hits, "bursts": echo_bursts, "best_line": echo_best_line, "ults": ult_uses,
		"harmonies": past_mage.harmonies, "past_casts": past_mage.casts - past_mage.legacy_casts, "clean_counters": mirror.clean_kills.size(), "counter_timing": mirror.closest_timing, "counters": mirror.count, "counter_range": roundi(mirror.best_distance), "pincers": collection.counts.get("pincers", 0), "pair": top_pair, "uses": pair_uses.get(top_pair, 0), "build": icons})
	clone_stats.record(self, logbook[0])
	if replay_id < 0: memory_lord.consider(self, logbook[0])
	if logbook.size() > 12: logbook.resize(12)

func journal_floor(record: Dictionary) -> int:
	var offset: = int(record.get("high_start", 0)) if record.get("high_start", 0) else 3 if record.get("dream_start", false) else 2 if record.get("spire_start", false) else (1 if record.get("island_start", false) else 0)
	return int(record.floor) + offset * TOWER_SPAN

func journal_entries() -> Array:
	var entries: Array = meta.endless_journal.duplicate()
	if journal_by_score: entries.sort_custom( func(a, b): return a.score > b.score)
	return entries

func open_journal(back: String):
	apprentice.gallery.visible = false
	apprentice.visible = false
	apprentice.replay = null
	clone_stats.reset()
	journal_return = back
	journal_by_score = false
	journal_index = 0
	state = "journal"

func journal_row(index: int) -> Rect2:
	return Rect2(70, 153 + index * 37, 348, 34)

func journal_input(event) -> bool:
	if state != "journal": return false
	if not clone_stats.visible and apprentice.handle(self,event): return true
	if clone_stats.handle(self, event): return true
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_ESCAPE: state = journal_return
			KEY_UP: journal_index = maxi(0, journal_index - 1)
			KEY_TAB:
				if not event.echo:
					journal_by_score = not journal_by_score
					journal_index = 0
			KEY_F:
				if journal_return == "title" and not event.echo:
					archive_index = maxi(0, meta.history.size() - 1)
					state = "archive"
			KEY_DOWN: journal_index = mini(maxi(0, meta.endless_journal.size() - 1), journal_index + 1)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var p: Vector2 = make_input_local(event).position
		if JOURNAL_BACK.has_point(p): state = journal_return
		elif JOURNAL_ARCHIVE.has_point(p) and journal_return == "title":
			archive_index = maxi(0, meta.history.size() - 1)
			state = "archive"
		elif JOURNAL_SORT.has_point(p):
			journal_by_score = not journal_by_score
			journal_index = 0
		else:
			for i in range(meta.endless_journal.size()):
				if journal_row(i).has_point(p): journal_index = i
	return true

func run_clock(seconds: float) -> String:
	return "%d:%02d" % [floori(seconds / 60), int(seconds) % 60]

func draw_journal():
	draw_menu_backdrop()
	if clone_stats.visible:
		clone_stats.draw(self)
		return
	apprentice.draw(self)
	if apprentice.visible or apprentice.gallery.visible: return
	cute_button(clone_stats.OPEN, ("Clone records" if options84.english else "분신 전투 기록") + ("" if touch.enabled else "   B"))
	MoonUI.heading(self, 66, "등반 일지")
	cute_button(JOURNAL_SORT, ("점수순 ↕" if journal_by_score else "최근순 ↕") + ("" if touch.enabled else "   Tab"))
	var entries: = journal_entries()
	for i in range(entries.size()):
		var entry: Dictionary = entries[i]
		var row: = journal_row(i)
		cute_panel(row, Color("57415d") if i == journal_index else Color("30273d"), Color("c79fc3") if i == journal_index else Color("675671"), 11, 1)
		if row.has_point(ui_cursor.position): draw_hover_rim(row, 11)
		label_fit(row.position + Vector2(15, 23), "%s%d층   ·   %d점" % ["구름 항구 " if entry.get("high_start", 0) == 4 else "먹빛 서고 " if entry.get("high_start", 0) == 5 else "꿈왕국 " if entry.get("dream_start", false) else "시계탑 " if entry.get("spire_start", false) else ("군도 " if entry.get("island_start", false) else ""), journal_floor(entry), entry.score], 230, 16, Color("f3e1e9"))
		text_center_fit(row.position + Vector2(298, 23), run_clock(entry.elapsed), 83, 14, Color("cfc2d9"))
	if entries.is_empty(): centered(355, "등반을 마치면 이곳에 기록돼요", 21, Color("dfd0e2"))
	else:
		var rec: Dictionary = entries[journal_index]
		var box: = Rect2(451, 95, 751, 504)
		cute_panel(box, Color("2d243d"), Color("937998"), 22, 2)
		label_fit(Vector2(480, 143), "%d층   ·   Lv.%d   ·   %d점" % [journal_floor(rec), rec.level, rec.score], 650, 26, Color("ffe7c4"))
		for i in range(rec.build.size()):
			var slot: Array = rec.build[i]
			var point: = Vector2(525 + i * 116, 211)
			draw_skill_icon(point, int(slot[0]), slot[1], 48)
			text_center_fit(point + Vector2(0, 48), "Lv.%d" % slot[2], 94, 15, COLORS[int(slot[0])])
		var inherited_record: Dictionary = rec.get("inherited_spell", {})
		if not inherited_record.is_empty():
			past_mage.draw_report(self, Rect2(940, 159, 237, 112), inherited_record)
		elif rec.get("past_casts", 0) > 0:
			text_center_fit(Vector2(1054, 206), "과거의 나", 220, 16, Color("ffdb94"))
			text_center_fit(Vector2(1054, 235), "시전 %d회 · 공명 %d회" % [rec.past_casts, rec.harmonies], 242, 15, Color("f5deed"))
		var top: int = int(rec.get("top_spell", -1))
		if top >= 0 and top < 18:
			label_fit(Vector2(925, 143), "최다 직격 피해 · " + atelier.NAMES[top / 3][top % 3], 251, 16, Color("ffdb94"))
		var pair: int = int(rec.pair)
		var rows: = [
			["전투", "%d처치 · 분당 %.1f처치" % [rec.kills, rec.kills * 60 / maxf(1, rec.elapsed)] + (" · 최고 연속 %d" % rec.streak if rec.has("streak") else "")],
			["보스", "%d처치 · 무피해 %d회 · 최단 %s" % [rec.bosses, rec.flawless, ("%.1f초" % rec.fastest) if rec.fastest >= 0 else "—"]],
			["분신 / 궁극기", "교대 %d · 명중 %d · 궁극기 %d" % [rec.swaps, rec.hits, rec.ults]],
			["분신 방출", "방출 %d회 · 한 번에 최대 %d명" % [rec.bursts, rec.best_line] if rec.has("bursts") else "—"],
			["보스 반격", "%d회 · 최장 %d" % [rec.counters, rec.counter_range] + (" · 협공 %d회" % rec.pincers if rec.has("pincers") else "") if rec.has("counters") else "—"],
			["최다 연계", "%s · %d회" % [REACTION_BOOK[pair][0], rec.uses] if pair in REACTION_BOOK else "—"],
			["생존", "실제 회복 %.1f · 보호막 흡수 %.1f" % [rec.healed, rec.absorbed]],
			["경제", "획득 %d G · 구매 %d회 · 진열 교체 %d회" % [rec.gold, rec.buys, rec.rerolls]]]
		if not inherited_record.is_empty():
			rows.append(["과거의 나", "시전 %d회 · 직격 %d · 공명 %d회" % [rec.past_casts, rec.past_damage, rec.harmonies]])
		if rec.has("clone_builds"): rows.append(["Outcome / Build" if options84.english else "결과 / 분신", clone_stats.report(self, rec)])
		for i in range(rows.size()):
			var y: = 290 + i * mini(38, 278 / (rows.size() - 1))
			label_fit(Vector2(482, y), rows[i][0], 164, 16, Color("c7b1d4"))
			label_fit(Vector2(654, y), rows[i][1], 511, 17, Color("f5e8db"))
			draw_line(Vector2(482, y + 14), Vector2(1168, y + 14), Color("4d4058"), 1)
	cute_button(JOURNAL_BACK, "돌아가기 · ESC")
	if journal_return == "title": cute_button(JOURNAL_ARCHIVE, "기억의 회랑" + ("" if touch.enabled else "   F"))

func score_parts() -> Array:
	return [["처치", kills * 10], ["정예", elite_kills * 100], ["보스", bosses_killed * 750], ["구역", rooms_cleared * 150], ["속성 연계", reaction_count * 3], ["전리품", loot_count * 25]]

func run_rewards(score: int) -> Vector3i:
	if replay_id >= 0: return Vector3i.ZERO
	var shards: = roundi((int(score / 100.0) + rooms_cleared * 5) * run_difficulty * (1.0 + 0.04 * rank46(19)))
	return Vector3i(shards, bosses_killed + int(elite_kills / 5.0), floori(float(score) * run_difficulty / SCORE_PER_SEAL))

func current_score() -> int:
	return score_parts().reduce( func(total, part): return total + part[1], 0)

func can_retire() -> bool:
	return endless_mode and replay_id < 0 and not settled

func finish(won):
	if settled: return
	settled = true
	run_score = current_score()
	show_score_parts = false
	previous_best_score = int(meta.endless_best_score)
	var payout: = run_rewards(run_score)
	earned_shards = payout.x
	earned_cores = payout.y
	earned_seals = payout.z
	if replay_id < 0:
		meta.sanctuary_gold = int(meta.sanctuary_gold) + earned_seals
		for id in ult_history:
			if id not in meta.used_ults: meta.used_ults.append(id)
		for sp in spells: meta.highest_spell = maxi(int(meta.highest_spell), int(sp.power))
	if endless_mode:
		meta.checkpoint = ""
		climb_save.floor_no = 0
		atelier.record_run(self)
		save_endless_summary(won)
		if high_start:
			meta.high_best[high_start - 4] = maxi(int(meta.high_best[high_start - 4]), endless_round)
		elif dream_start:
			meta.dream_best = maxi(int(meta.dream_best), endless_round)
		elif spire_start:
			meta.spire_best = maxi(int(meta.spire_best), endless_round)
		elif island_start:
			meta.archipelago_best = maxi(int(meta.archipelago_best), endless_round)
		else:
			meta.endless_best_floor = maxi(int(meta.endless_best_floor), endless_round)
			meta.endless_best_round = maxi(int(meta.endless_best_round), endless_round - 1)
		meta.endless_best_score = maxi(int(meta.endless_best_score), run_score)
		meta.shards += earned_shards
		meta.cores += earned_cores
		if not won: first_climb.result(self)
		save_meta()
		state = "dead"
		return
	if won: earned_shards += 15 * mini(3, echo_record.get("contracts", []).size())
	var record = {"seconds": elapsed, "damage_taken": damage_taken, "ult_uses": ult_uses, "spells": spells.duplicate(true), "relics": relics.duplicate(), "contracts": contracts.duplicate(), "stage": stage + 1, "level": level, "score": run_score, "won": won, "id": int(meta.runs) + 1, "defeated": false, "sources": echo_sources.duplicate(), "seed": rng.randi(), "reactions": reaction_count, "ultimate_version": 2, "ultimates": ult_history.duplicate()}
	if won and replay_id < 0:
		if STORY_ENDING not in meta.endings: meta.endings.append(STORY_ENDING)
		record["ending"] = STORY_ENDING
		record["journey"] = "스토리"
	if won:
		for rec in meta.history:
			if int(rec.get("id", -1)) in echo_sources: rec["defeated"] = true
	if replay_id >= 0:
		practice_result = true
		earned_shards = 0
		earned_cores = 0
		if won:
			for rec in meta.history:
				if int(rec.get("id", -1)) == replay_id: rec["defeated"] = true
		save_meta()
		state = "win" if won else "dead"
		replay_id = -1
		return
	if won:
		meta.wins += 1
		if hp / max_hp <= 0.1: meta.low_hp_win = true
		var elements_used: Array = []
		for sp in spells:
			if not sp.element in elements_used: elements_used.append(sp.element)
		if elements_used.size() >= 4: meta.four_element_win = true
		if 14 in ult_history: meta.paradox_win = true
	meta.history.append(record)
	if meta.history.size() > 30: meta.history.pop_front()
	meta.shards += earned_shards
	meta.cores += earned_cores
	meta.best = maxi(int(meta.best), run_score)
	meta.runs += 1
	save_meta()
	state = "win" if won else "dead"
	legacy = record
	var f = FileAccess.open(SAVE, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(legacy))

var language: = preload("res://language.gd").new()

func ui_text(value: String) -> String:
	if touch.enabled:
		if value in ["Enter", "Esc", "ESC", "Tab", "Q", "N", "Enter로 시작", "ESC · 변경 사항 자동 저장"]: return ""
		if value == "카드를 눌러 목표 변경" if touch.enabled else "카드 클릭 · 목표 변경     1–6 · 원소     F · 필터     Tab · 연계": return "Hold to track" if options84.english else "길게 눌러 추적"
		if value == "클릭 · 목적지 표시     우클릭 · 표식 지우기": return "Tap to mark · Hold to clear" if options84.english else "탭 · 목적지 표시     길게 누르기 · 표식 지우기"
		value = value.trim_prefix("E · ").trim_prefix("R · ").replace("우클릭 · F", "길게 누르기").replace("지금 R · 분신 남기기", "지금 분신 소환").replace("G · 조합", "조합").replace("SPACE", "궁극기")
	return language.translate_ui(value) if options84.english else value

func label_at(p, t, size = 20, c = Color.WHITE):
	t = ui_text(t)
	if world_draw98:
		upright98(p)
		draw_target.draw_string(font, Vector2.ZERO, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)
		transform83(Vector2.ZERO)
	else:
		draw_target.draw_string(font, p, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

func centered(y, t, size = 28, c = Color.WHITE):
	t = ui_text(t)
	var tw = font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	label_at(Vector2((W - tw) / 2, y), t, size, c)

func fit_text(t: String, max_width: float, size: int) -> String:
	t = ui_text(t)
	if font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x <= max_width:
		return t
	var ell = "…"
	var out = t
	while out.length() > 1 and font.get_string_size(out + ell, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > max_width:
		out = out.substr(0, out.length() - 1)
	return out + ell

func label_fit(p: Vector2, t: String, width: float, size: = 20, c: = Color.WHITE):
	draw_target.draw_string(font, p, fit_text(t, width, size), HORIZONTAL_ALIGNMENT_LEFT, width, size, c)

func text_center_fit(p: Vector2, value: String, width: float, size: int, color: Color):
	var clipped = fit_text(value, width, size)
	var tw = font.get_string_size(clipped, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if world_draw98:
		upright98(p)
		draw_target.draw_string(font, Vector2( - tw / 2, 0), clipped, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)
		transform83(Vector2.ZERO)
	else:
		label_at(p - Vector2(tw / 2, 0), clipped, size, color)

func card_rect(i):
	if state == "upgrade":
		var width: = 370 if touch.enabled else 344
		var compact: = not upgrade_detail and not guardian_reward_pending
		return Rect2(640 - width * 0.5 + (i - (choices.size() - 1) * 0.5) * (width + 23), 225 if compact else 211, width, 310 if compact else 348)
	if state == "service" and is_shop_service(): return Rect2(43 + i * 303, 164, 285, 380)
	if state == "service" and offer.size() > 3: return Rect2(44 + i * 301, 232, 288, 336)
	return Rect2(155 + i * 323, 232, 300, 336)

func stone_block(r: Rect2, height: float, c: Color):
	draw_target.draw_texture_rect(SOFT81, Rect2(r.position + Vector2(-8, 0), r.size + Vector2(24, 18)), false, Color(0, 0, 0, 0.62))
	var top93: Rect2 = Rect2(r.position - Vector2(0, height), r.size)
	var tile93: int = posmod(int(r.position.x / 20.0) + int(r.position.y / 20.0), 8)
	draw_target.draw_texture_rect_region(FLOOR_ART, top93, Rect2(tile93 * 320, stage * 320, 320, 320), Color.WHITE.lerp(c, 0.26))
	draw_target.draw_texture_rect_region(WALL_ART, Rect2(Vector2(r.position.x, r.end.y - height), Vector2(r.size.x, height)), Rect2((tile93 % 4) * 320, stage * 496 + 248, 320, 248), Color(0.68, 0.66, 0.76))
	draw_target.draw_line(top93.position, top93.position + Vector2(top93.size.x, 0), Color(0.72, 0.7, 0.75, 0.3), 1.0, true)

const DECOR42 = preload("res://art/decor42.png")

var torch_layout_key: = Vector2i(-1, -1)
var torch_layout: Array[Vector2] = []

func torch_points93() -> Array[Vector2]:
	var key: = Vector2i(stage, 42 + districts.k if districts.k >= 0 else 12 + dream.index if dream.index >= 0 else 2 + island_region if island_region >= 0 else int(is_intro_cellblock()))
	if key == torch_layout_key: return torch_layout
	var points93: Array[Vector2] = []
	var grid: = room_grid()
	var columns: = [260, 480, 800, 1010] if is_intro_cellblock() else [180, 480, 800, 1100]
	for x93 in columns:
		var row93: = grid.position.y
		var column: = floori((x93 - 100) / 40.0)
		while row93 < grid.end.y and not floor_cell(column, row93):
			row93 += 1
		if row93 < grid.end.y:
			points93.append(Vector2(x93, 169 + row93 * 40))
	var side_row: = 7
	var west: = grid.position.x
	var east: = grid.end.x - 1
	while west < east and not floor_cell(west, side_row): west += 1
	while east > west and not floor_cell(east, side_row): east -= 1
	points93.append(ARENA.position + Vector2(west * 40 + 6, side_row * 40 + 12))
	points93.append(ARENA.position + Vector2(east * 40 + 34, side_row * 40 + 12))
	torch_layout_key = key
	torch_layout = points93
	return torch_layout

const HUD_PAUSE_BOUNDS: = Rect2(1219, 11, 51, 47)

const CELLBLOCK_PROPS = preload("res://art/reboot100/cellblock-props.png")
const STORM_EFFECTS = preload("res://art/reboot100/storm-effects.png")
const JOURNEY_DECOR = preload("res://art/reboot100/journey-pixel-decor.png")
const LIBRARY_PIXEL_POSES = preload("res://art/reboot100/library-pixel-poses.png")
const LIBRARY_ACTOR_ROWS: = {"Archivist": 0, "Tome": 1, "Scribe": 2, "PageKeeper": 3}
const HOSTILE_SHOT_COLOR: = Color("ff805f")
const CAMPAIGN_STONE = preload("res://art/reboot100/campaign-pixel-tiles.png")
const CAMPAIGN_PIXEL_SPRITES = preload("res://art/reboot100/campaign-pixel-sprites.png")
const PIXEL_ACTOR_CELLS: = {
	"mage": 0, "Skeleton": 2, "Rat": 4, "Knight": 6, "Tome": 16, "Scribe": 17,
	"Cultist": 18, "Hound": 19, "Golem": 20, "Drone": 21, "Echo": 22,
	"Warden": 23, "Archivist": 24, "Hierophant": 25, "Construct": 26, "Mirror": 27,
	"Crawler": 4, "Wraith": 18, "Brute": 23, "Archer": 2, "Boss": 23,
	"PageKeeper": 48, "BellKeeper": 49, "CoilKeeper": 50, "GlassKeeper": 51,
}
const PIXEL_PROP_CELLS: = {
	"cage": 32, "rubble": 33, "banner": 34, "bookcase": 35, "lectern": 36, "altar": 37,
	"statue": 38, "alchemy": 39, "generator": 40, "mirror": 41, "crystal": 42, "chest": 43,
}
const CAMPAIGN_DARK: = [Color("373751"), Color("3d2c3b"), Color("49202c"), Color("1c3d47"), Color("342a52")]
const CAMPAIGN_REGION_COLOR: = [Color("a99ccc"), Color("dfbf87"), Color("df8497"), Color("79c5d4"), Color("c99bed")]
const DUNGEON_LIGHT = preload("res://art/reboot100/light.png")
const DUNGEON_LIGHT_MASK = 2
const TORCH_COLORS = [Color("ffae68"), Color("e1ac6e"), Color("de5366"), Color("79cce0"), Color("b08ae3")]
var draw_target: Node2D = self
var dungeon_view: Node2D
var dungeon_scenery: Node2D
var spell_layer: Node2D
var dungeon_world: Node2D
var dungeon_backdrop: Node2D
var dungeon_ground: Node2D
var torch_lights: Array[PointLight2D] = []
var spell_lights: Array[PointLight2D] = []
var mage_light: PointLight2D
var storm_light: PointLight2D

func setup_dungeon_lighting():
	dungeon_backdrop = Node2D.new()
	dungeon_backdrop.z_index = -2
	dungeon_backdrop.draw.connect(draw_dungeon_backdrop)
	add_child(dungeon_backdrop)
	dungeon_view = Node2D.new()
	dungeon_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(dungeon_view)
	dungeon_ground = Node2D.new()
	dungeon_ground.z_index = -1
	dungeon_ground.light_mask = DUNGEON_LIGHT_MASK
	dungeon_ground.draw.connect(draw_floor_emblems)
	dungeon_view.add_child(dungeon_ground)


	dungeon_scenery = Node2D.new()
	spell_layer = Node2D.new()
	for layer in [dungeon_scenery, spell_layer]:
		layer.z_index = -1
		layer.light_mask = DUNGEON_LIGHT_MASK
		dungeon_view.add_child(layer)
	dungeon_scenery.draw.connect(draw_scenery)
	spell_layer.draw.connect(draw_allied_magic)
	dungeon_world = Node2D.new()
	dungeon_world.z_index = -1
	dungeon_world.light_mask = DUNGEON_LIGHT_MASK
	dungeon_world.draw.connect(draw_dungeon_world)
	dungeon_view.add_child(dungeon_world)
	for i in range(4):
		torch_lights.append(make_dungeon_light(360.0))
		spell_lights.append(make_dungeon_light(144.0))
	for i in range(2):
		torch_lights.append(make_dungeon_light(305.0))
	mage_light = make_dungeon_light(240.0)
	storm_light = make_dungeon_light(380.0)
	storm_light.color = Color("a568ff")
	update_dungeon_lighting()

func draw_dungeon_backdrop():
	if districts.k >= 0:
		dungeon_backdrop.draw_rect(Rect2(0, 0, W, H), districts.colors[4])
		return
	if dream.index >= 0:
		dungeon_backdrop.draw_rect(Rect2(0, 0, W, H), dream.colors[2].darkened(0.54))
		return
	dungeon_backdrop.draw_rect(Rect2(0, 0, W, H), Color("0d0a19"))
	dungeon_backdrop.draw_texture_rect(SOFT81, Rect2(-170, 250, 1620, 840), false, Color(CAMPAIGN_DARK[stage].lightened(0.2), 0.64))

func make_dungeon_light(diameter: float) -> PointLight2D:
	var light: = PointLight2D.new()
	light.texture = DUNGEON_LIGHT
	light.height = 32.0
	light.texture_scale = diameter / DUNGEON_LIGHT.get_width()
	light.range_item_cull_mask = DUNGEON_LIGHT_MASK
	light.range_z_min = -1
	light.range_z_max = -1
	dungeon_view.add_child(light)
	return light

func update_combat_camera(dt: float, swapped: = false):
	var opening: = is_intro_cellblock()
	var arena: Rect2 = INTRO_ROOM_BOUNDS if opening else WIDE_ARENA
	var zoom: = 0.94 if opening else TOP_DOWN_ZOOM
	var anchor: = Vector2(640, 374) if opening else TOP_DOWN_FRAME_CENTER
	var visible_padding: = Vector2(38, 38)
	var min_focus: = arena.position + anchor / zoom - visible_padding
	var max_focus: = arena.end - (Vector2(W, H) - anchor) / zoom + visible_padding
	var focus: Vector2 = player
	if not swapped and state == "play" and not room_clear and boss_release.falling <= 0:
		focus += twin.rush.follow(self, swap_path.camera_offset(self, anchor, zoom))
		focus = region_art.frame(self, focus, anchor, zoom)
	if upper.dives.live(self):
		focus = upper.dives.frame(self, focus, anchor, zoom)
	if not opening and (seal_locked or boss_exposure > 0 or boss_release.falling > 0):
		var clearance: = boss_release.clearance(self, anchor.y, zoom)
		if clearance > 0: focus.y = minf(focus.y, player.y - clearance)
		if summit.live(self):
			focus = seal_view.keep_visible(self, focus, anchor, zoom, Rect2(summit.hub - Vector2.ONE * 198, Vector2.ONE * 396))
		elif seal_locked and crown.id < 0 and island_region < 0 and stage == 3 and boss_phase == 2:
			focus = duels.frame(self, focus)
		elif seal_locked and crown == sovereign and sovereign.key == 0:
			focus = sovereign.keep.frame(self, sovereign, focus, anchor, zoom)
		elif seal_locked and crown == sovereign and sovereign.key in [2, 3, 11, 14, 16, 19]:
			focus = sovereign.trial.frame(focus, player, anchor, zoom)
		elif seal_locked and crown == upper and upper.k != 4:
			focus = upper.badge.frame(focus, player, anchor, zoom)
	focus = focus.clamp(min_focus, max_focus)
	if sequences.memory.active(self):
		focus = sequences.memory.frame(self, focus, anchor, zoom)
	elif seal_locked and crown == sovereign and sovereign.key in [2, 3]:
		focus = sovereign.trial.keep_visible(self, focus, anchor, zoom)
	elif seal_locked and crown == sovereign and sovereign.key == 4 and not summit.live(self):
		focus = sovereign.keep.frame_gate(self, sovereign, focus, anchor, zoom)
	elif seal_locked and crown.id < 0 and island_region in [0, 1, 3]:
		focus = island_seal.reef.frame(self, island_seal, focus, anchor, zoom)
	elif seal_locked and crown.id < 0 and island_region == 2:
		focus = island_seal.loom.frame(self, focus, anchor, zoom)
	var desired: Vector2 = focus - TOP_DOWN_ROOM_CENTER
	if swapped:

		var center: = TOP_DOWN_ROOM_CENTER + Vector2(camera83, camera_y85)
		var landing: Vector2 = anchor + (player - center) * zoom
		var safe: Vector2 = landing.clamp(Vector2(125, 226 if boss_spawned else 168), Vector2(W - 185, H - 166))
		safe.x = swap_path.clear_x(self, safe)
		if landing != safe:
			var corrected: Vector2 = (center + (landing - safe) / zoom).clamp(min_focus, max_focus) - TOP_DOWN_ROOM_CENTER
			camera83 = corrected.x
			camera_y85 = corrected.y
		twin.rush.frame(self, TOP_DOWN_ROOM_CENTER + Vector2(camera83, camera_y85))
		return
	var tracking: = 1.0 - exp( - dt * 9.0)


	if boss_link.strike_time > 0 and not swap_path.aiming and not seal_locked and not exit_open:
		var travel: = player.distance_to(boss_link.strike_end + Vector2.DOWN * 24)
		var hold: = smoothstep(0.0, boss_link.CONTACT_LEFT - 0.05, boss_link.strike_time)
		tracking *= 1.0 - hold * (1.0 - smoothstep(4, 42, travel))
	camera83 = lerpf(camera83, desired.x, tracking)
	camera_y85 = lerpf(camera_y85, desired.y, tracking)

func dungeon_camera_offset() -> Vector2:
	var offset: = Vector2( - camera83, - camera_y85)
	if options84.shake and state == "play" and impact_pulse > 0.0:
		if twin.age < twin.rush.KICK_TIME and swap_path.arrived and not twin.targets.is_empty() and not seal_locked:
			offset += twin.rush.recoil(twin)
		else:
			offset += Vector2(sin(anim_time * 91.0), cos(anim_time * 73.0)) * impact_pulse * 3.5
	return offset

func project_ground(point: Vector2) -> Vector2:
	return point + dungeon_camera_offset()

func update_dungeon_lighting(dt: float = 0.0):
	var show_ground: bool = state not in ["shortcut_fee", "memory_lord", "memory_room", "merchant_book", "skins", "upgrade_guides", "journal", "field_map", "worldmap86", "settings84", "lore", "story", "reforge_slot", "reforge_element", "reforge_shape", "reforge_recipe", "reforge_confirm", "general_change", "grimoire", "title", "meta", "loadout", "archive", "dead", "win"]
	dungeon_backdrop.visible = show_ground
	var in_opening_room: = is_intro_cellblock()
	var zoom: = 0.94 if in_opening_room else TOP_DOWN_ZOOM
	var center: = Vector2(640, 374) if in_opening_room else TOP_DOWN_FRAME_CENTER
	dungeon_view.scale = Vector2.ONE * zoom
	dungeon_view.position = center - TOP_DOWN_ROOM_CENTER * zoom
	dungeon_ground.visible = show_ground
	dungeon_world.visible = show_ground
	dungeon_scenery.visible = show_ground
	spell_layer.visible = show_ground and options84.skill_fx
	spell_layer.self_modulate.a = spell_alpha()
	if show_ground:

		if double_active or swap_path.enabled or swap_path.directing or touch.aim != Vector2.ZERO:
			swap_path.scan(self, touch.aim != Vector2.ZERO or swap_path.directing)
		cues.lesson.frame(self, dt)
		update_floor_chunks()
		dungeon_scenery.queue_redraw()
		if spell_layer.visible: spell_layer.queue_redraw()
		dungeon_world.queue_redraw()
	var enabled: bool = show_ground and options84.glow
	mage_light.enabled = enabled
	storm_light.enabled = false
	for light in torch_lights:
		light.enabled = false
	for i in range(spell_lights.size()):
		spell_lights[i].enabled = enabled and i < shots.size() and (options84.skill_fx or shots[i].hostile)
	if not enabled:
		return
	mage_light.position = project_ground(player)
	var rise: = LevelRise.pulse(levelup_fx)
	mage_light.color = Color("b08aff").lerp(LevelRise.GOLD, rise)
	mage_light.energy = (0.94 if stage == 0 else 0.58) + 0.86 * rise
	var torches: = torch_points93()
	for i in range(torches.size()):
		var torch: = torch_lights[i]
		torch.enabled = true
		torch.position = project_ground(torches[i]) - Vector2(0, 22)
		torch.color = districts.colors[2] if districts.k >= 0 else dream.colors[3] if dream.index >= 0 else Color("ffb173") if in_opening_room else TORCH_COLORS[stage]
		torch.energy = (2.05 if in_opening_room else 1.67) + 0.12 * sin(anim_time * 8.0 + i * 2.0)
	for i in range(mini(shots.size(), spell_lights.size())):
		var light: = spell_lights[i]
		light.position = project_ground(shots[i].p)
		var shot: Dictionary = shots[i]
		light.color = HOSTILE_SHOT_COLOR if shot.hostile else (Color("a876ff") if int(shot.element) == 2 else shot.color)
		light.energy = 0.19 if shot.hostile else 0.44 * spell_alpha()

	for i in range(spell_visuals.size() - 1, -1, -1):
		var visual: Dictionary = spell_visuals[i]
		if not visible_spell_fx(visual) or visual.kind != "field" or visual.element != 2:
			continue
		var phase: = 1.0 - float(visual.life) / float(visual.duration)
		storm_light.enabled = true
		storm_light.position = project_ground(visual.p) - Vector2(0, 15)
		var surge: = exp( - pow((phase - 0.5) / 0.11, 2.0))
		var storm_energy: = 2.14 if in_opening_room else 1.8
		storm_light.energy = (storm_energy + surge * 1.48) * storm_envelope(phase)
		if visual.get("player_fx", false): storm_light.energy *= spell_alpha()
		if not cast_fx.is_empty() and cast_fx[-1].element == 2:
			mage_light.energy += float(cast_fx[-1].life) * 2.0 * spell_alpha()
		break

func campaign_stone_sample(cell: Vector2i, region: int) -> Rect2:
	var variant: = posmod(cell.x * 11 + cell.y * 7 + cell.x * cell.y, 3)
	return Rect2(variant * 16, region * 16, 16, 16)

func draw_pixel_sprite(target: Node2D, cell: int, bounds: Rect2, tint: Color = Color.WHITE):
	var source: = Rect2(posmod(cell, 8) * 32, floori(cell / 8.0) * 32, 32, 32)
	target.draw_texture_rect_region(CAMPAIGN_PIXEL_SPRITES, bounds, source, tint)

func room_grid() -> Rect2i:
	if is_intro_cellblock():
		return INTRO_ROOM_GRID
	return Rect2i(WIDE_ROOM_CELL_MIN, WIDE_ROOM_CELL_END - WIDE_ROOM_CELL_MIN)

func draw_journey_decor(target: Node2D, region: int, row: int, bounds: Rect2, tint: Color = Color.WHITE):
	target.draw_texture_rect_region(JOURNEY_DECOR, bounds, Rect2(region * 32, row * 32, 32, 32), tint)

func draw_arena_inlays(target: Node2D, grid: Rect2i):
	var accent: Color = CAMPAIGN_REGION_COLOR[stage]
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not floor_cell(x, y): continue
			var cell: = Vector2i(x, y)
			var top_left: = ARENA.position + Vector2(cell) * 40.0
			if island_region >= 0: archipelago.tile(target, top_left, cell, island_region)
			else: draw_region_floor_detail(target, cell, top_left, accent)

func draw_floor_emblems():
	if districts.k < 0 and dream.index < 0: draw_emblems(dungeon_ground, room_grid())

func draw_emblems(target: Node2D, grid: Rect2i):
	if island_region >= 0: return
	var center: = Vector2(640, 390)
	var visible: = Rect2(ARENA.position + Vector2(grid.position) * 40, Vector2(grid.size) * 40)
	if stage in [2, 4]:
		for x in [100, 640, 1180]:
			var medallion: = Vector2(x, 390)
			if visible.grow(180).has_point(medallion):
				draw_journey_decor(target, stage, 0, Rect2(medallion - Vector2(68, 68), Vector2(136, 136)), Color(1, 1, 1, 0.58))
	elif visible.grow(100).has_point(center) and stage in [1, 3]:
		draw_journey_decor(target, stage, 0, Rect2(center - Vector2(48, 48), Vector2(96, 96)), Color(1, 1, 1, 0.75))

func draw_region_floor_detail(target: Node2D, cell: Vector2i, top_left: Vector2, accent: Color):
	var x: = cell.x
	var y: = cell.y
	var tile: = Rect2(top_left, Vector2(40, 40))
	var across: = absi(x - 13)
	var height: = absi(y - 6)
	match stage:
		0:
			if height in [4, 5]:
				target.draw_rect(tile, Color("212132", 0.6))
				for offset in [7, 17, 27]:
					target.draw_rect(Rect2(top_left + Vector2(offset, 2), Vector2(3, 36)), Color("68637e", 0.48))
				target.draw_rect(Rect2(top_left + Vector2(0, 17), Vector2(40, 4)), Color("1f1a2b", 0.72))
		1:
			if across <= 2 or height <= 2:
				var is_trim: = (across == 2 and height > 2) or (height == 2 and across > 2)
				target.draw_rect(tile, Color("6f3d69", 0.78) if not is_trim else Color("925b78", 0.77))
				if is_trim:
					var center: = tile.get_center()
					target.draw_colored_polygon(PackedVector2Array([center + Vector2.UP * 4.0, center + Vector2.RIGHT * 5.0, center + Vector2.DOWN * 4.0, center + Vector2.LEFT * 5.0]), Color("deb07f", 0.75))
			elif posmod(x, 7) == 0 and posmod(y, 5) == 0:
				draw_journey_decor(target, stage, 0, tile.grow(-6.0), Color(1, 1, 1, 0.58))
		2:
			var local_x: = absi(posmod(x + 1, 14) - 7)
			var band: = local_x + height
			if band in [6, 7]:
				target.draw_rect(tile.grow(-1), Color("7e3d4d", 0.54))
				if posmod(x + y, 2) == 0:
					target.draw_rect(Rect2(tile.get_center() - Vector2(3, 3), Vector2(6, 6)), Color("e1a1a7", 0.75))
			elif height < 2 or across < 2:
				target.draw_rect(tile, Color("a26866", 0.28))
		3:
			var vertical: = posmod(x - 2, 12) in [0, 1]
			var horizontal: = height in [3, 12]
			if vertical or horizontal:
				target.draw_rect(tile, Color("203949", 0.84))
				if vertical:
					target.draw_rect(Rect2(top_left + Vector2(7, 0), Vector2(5, 40)), Color(accent, 0.6))
				if horizontal:
					target.draw_rect(Rect2(top_left + Vector2(0, 27), Vector2(40, 5)), Color(accent, 0.6))
				if vertical and horizontal:
					target.draw_rect(Rect2(tile.get_center() - Vector2(6, 6), Vector2(12, 12)), Color("dbd381", 0.85))
			elif posmod(x + y, 2) == 0:
				target.draw_rect(tile.grow(-2), Color("7ca4a6", 0.16))
		_:
			var check: = posmod(floori(x / 2.0) + floori(y / 2.0), 2) == 0
			target.draw_rect(tile, Color("846eb6", 0.32) if check else Color("271b49", 0.46))
			if across == 8 or height == 7:
				target.draw_rect(tile.grow(-14), Color("d5acff", 0.52))
func visible_room_grid(projected: bool) -> Rect2i:
	var bounds: = room_grid()
	var offset: = dungeon_camera_offset() if projected else Vector2.ZERO
	var zoom: = dungeon_view.scale.x if projected else 1.0
	var origin: = dungeon_view.position if projected else Vector2.ZERO
	var canvas_min: = ( - origin / zoom - offset - ARENA.position) / 40.0
	var canvas_max: = ((Vector2(W, H) - origin) / zoom - offset - ARENA.position) / 40.0
	var low: = Vector2i(canvas_min.floor()) - Vector2i(2, 2)
	var high: = Vector2i(canvas_max.ceil()) + Vector2i(2, 2)
	return bounds.intersection(Rect2i(low, high - low))



const FLOOR_BLOCK: = 8
var floor_signature: Array = []
var floor_blocks: Dictionary = {}

func update_floor_chunks():
	dungeon_ground.position = dungeon_camera_offset()
	var signature: = [stage, room, layout_id, island_region, dream.index, is_intro_cellblock(), districts.k]
	if signature != floor_signature:
		floor_signature = signature
		for block in floor_blocks.values():
			block.hide()
			block.queue_free()
		floor_blocks.clear()
		dungeon_backdrop.queue_redraw()
		dungeon_ground.queue_redraw()
	var grid: = visible_room_grid(true)
	var low: = grid.position - Vector2i(posmod(grid.position.x, FLOOR_BLOCK), posmod(grid.position.y, FLOOR_BLOCK))
	for y in range(low.y, grid.end.y, FLOOR_BLOCK):
		for x in range(low.x, grid.end.x, FLOOR_BLOCK):
			var cell: = Vector2i(x, y)
			if floor_blocks.has(cell): continue
			var block: = Node2D.new()
			block.light_mask = DUNGEON_LIGHT_MASK
			block.show_behind_parent = true
			var bounds: = room_grid().intersection(Rect2i(cell, Vector2i.ONE * FLOOR_BLOCK))
			block.draw.connect(draw_floor_block.bind(block, bounds))
			dungeon_ground.add_child(block)
			floor_blocks[cell] = block

func draw_floor_block(target: Node2D, grid: Rect2i):
	draw_dungeon_floor(target, grid)
	if districts.k >= 0: return
	if dream.index < 0: draw_walls(target, grid)
	elif dream.index < 10: dream.draw_walls(self, target, grid)

func draw_dungeon_floor(target: Node2D, grid: Rect2i):
	if districts.k >= 0:
		districts.floor_art(self, target, grid)
		return
	if dream.index >= 0:
		dream.floor_art(self, target, grid)
		return
	var region_dark: Color = CAMPAIGN_DARK[stage]
	var accent: Color = CAMPAIGN_REGION_COLOR[stage]
	var ambient: = Color.WHITE.lerp(region_dark, 0.13)
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not floor_cell(x, y):
				continue
			var r: = Rect2(ARENA.position + Vector2(x, y) * 40.0, Vector2(40, 40))
			var stone_cell: = Vector2i(x + layout_id * 3, y + room * 2)
			var damp: = 0.5 + 0.5 * sin(x * 0.43 + cos(y * 0.61) * 1.6)
			var variation: = posmod(stone_cell.x * 37 + stone_cell.y * 71 + stone_cell.x * stone_cell.y * 3, 23)
			var distance_from_center: = absf(r.get_center().x - 640.0) / 700.0
			var tint: = ambient.lerp(region_dark, damp * 0.08 + distance_from_center * 0.16)
			tint = tint.lightened(0.07) if variation < 4 else tint
			var sample: = campaign_stone_sample(stone_cell, stage)
			if is_intro_cellblock():
				var parent: = Vector2i(floori(x / 2.0), floori(y / 2.0))
				sample = campaign_stone_sample(parent, stage)
				sample = Rect2(sample.position + Vector2(posmod(x, 2), posmod(y, 2)) * 8.0, Vector2(8, 8))
			target.draw_texture_rect_region(CAMPAIGN_STONE, r, sample, tint, false, false)

			if variation == 2 or variation == 18:
				var chip: = r.position + Vector2(8 + posmod(x * 5, 12), 13 + posmod(y * 3, 10))
				target.draw_rect(Rect2(chip + Vector2(0, 2), Vector2(8, 2)), Color(region_dark.darkened(0.6), 0.5))
				target.draw_rect(Rect2(chip, Vector2(5, 2)), Color(accent, 0.2))
			elif variation == 11:
				var crack: = r.position + Vector2(8, 11)
				target.draw_polyline(PackedVector2Array([crack, crack + Vector2(8, 0), crack + Vector2(8, 5), crack + Vector2(14, 5), crack + Vector2(14, 9)]), Color(region_dark.darkened(0.58), 0.49), 2)
	draw_arena_inlays(target, grid)

func draw_dungeon():
	var torches93: Array[Vector2] = torch_points93()
	var grid: = visible_room_grid(world_draw98)


	if not world_draw98:
		draw_dungeon_floor(self, grid)
		if districts.k < 0 and dream.index < 0: draw_emblems(self, grid)
	if districts.k >= 0:
		districts.scenery(self, grid)
		return
	if dream.index >= 0:
		dream.scenery(self, grid)
		return
	if not world_draw98: draw_walls(draw_target, grid)
	if stage >= 2 and not echo_record.get("spells", []).is_empty():
		var ec = COLORS[clampi(int(echo_record.spells[0].element), 0, ELEMENTS.size() - 1)]
		for i in range(8):
			var q = Vector2(250 + i * 110, 390 + sin(i * 2.0) * 120)
			if on_floor(q, 18): draw_target.draw_texture_rect(GLOW_ART, Rect2(q - Vector2(70, 70), Vector2(140, 140)), false, Color(ec, 0.28))
	for i in range(18):
		var q = Vector2(110 + fmod(i * 119.0 + anim_time * (6.0 + float(i % 5)), 1080.0), 170 + fmod(i * 77.0 + anim_time * (4.0 + float(i % 4)) * 0.6, 450.0))
		if on_floor(q, 12):
			draw_target.draw_circle(q, 1.5 + float(i % 3) * 0.5, Color(0.8, 0.84, 1.0, 0.05))
			if i % 8 == 0: draw_target.draw_texture_rect(GLOW_ART, Rect2(q - Vector2(14, 14), Vector2(28, 28)), false, Color("c3b4ff", 0.03))
	var w = WALL[stage]

	for i in range(12):
		var p = Vector2(112 + (i * 137 + layout_id * 67) % 1056, 162 + (i * 83 + stage * 39) % 456)
		if on_floor(p, 8):
			draw_target.draw_line(p, p + Vector2(5, 2), Color(0.07, 0.06, 0.09, 0.5), 2)
			draw_target.draw_rect(Rect2(p + Vector2(1, -2), Vector2(4, 2)), Color(w, 0.55))
	if stage > 0:
		var banners: = [Vector2(335, 151), Vector2(945, 151)]
		for foot in banners:
			upright98(foot)
			draw_journey_decor(draw_target, stage, 2, Rect2(-34, -38, 68, 68))
			transform83(Vector2.ZERO)
	for p in torches93:
		var x: float = p.x
		var glow: Color = TORCH_COLORS[stage]
		var flicker: float = 0.82 + 0.12 * sin(anim_time * 8.0 + x) + 0.06 * sin(anim_time * 19.0 + x * 0.3)
		draw_target.draw_texture_rect(SOFT81, Rect2(p - Vector2(155, 65), Vector2(310, 260)), false, Color(glow, 0.13 * flicker))
		draw_target.draw_texture_rect(GLOW_ART, Rect2(p - Vector2(52, 44), Vector2(104, 104)), false, Color(glow, 0.34 * flicker))
		draw_target.draw_texture_rect(SOFT81, Rect2(p - Vector2(65, 17), Vector2(130, 68)), false, Color(glow, 0.19 * flicker))
		draw_target.draw_texture_rect(SOFT81, Rect2(p - Vector2(27, -17), Vector2(54, 17)), false, Color(0, 0, 0, 0.65))
		upright98(p)
		if stage == 0:
			draw_pixel_sprite(draw_target, 10, Rect2(-22, -34, 44, 44))
		else:
			draw_journey_decor(draw_target, stage, 1, Rect2(-26, -40, 52, 52))
		transform83(Vector2.ZERO)
		for j in range([2, 4, 6][int(options84.particles)]):
			var ember_phase: float = fmod(anim_time * (0.75 + float(j) * 0.12) + float(j) * 0.27, 1.0)
			var q: Vector2 = p + Vector2(sin(ember_phase * 6.0 + j) * 7.0, - ember_phase * 36.0)
			draw_target.draw_circle(q, 1.5 * (1.0 - ember_phase), Color(glow.lightened(0.35), (1.0 - ember_phase) * 0.75))


func draw_atlas_cell(texture: Texture2D, cell: Vector2i, destination: Rect2, tint: Color = Color.WHITE):
	var cell_size: = texture.get_size() * 0.5
	draw_target.draw_texture_rect_region(texture, destination, Rect2(Vector2(cell) * cell_size, cell_size), tint)

func draw_walls(target: Node2D, grid: Rect2i):
	for y in range(grid.position.y, grid.end.y):
		for x in range(grid.position.x, grid.end.x):
			if not floor_cell(x, y):
				continue
			var cell: = Vector2i(x, y)
			var base: = ARENA.position + Vector2(cell) * 40.0
			for side in DIR85:
				if floor_cell(x + side.x, y + side.y):
					continue
				draw_top_down_wall(target, base, cell, side)

func draw_top_down_wall(target: Node2D, base: Vector2, cell: Vector2i, side: Vector2i):
	var horizontal: = side.y != 0
	var tangent: = Vector2.RIGHT if horizontal else Vector2.DOWN
	var start: = base + Vector2(maxi(side.x, 0), maxi(side.y, 0)) * 40.0
	var along: = tangent * 40.0
	var outward: = Vector2(side)
	var sample: = campaign_stone_sample(cell, stage)
	var thickness: = 31 if horizontal else 23
	var size: = Vector2(40, thickness) if horizontal else Vector2(thickness, 40)
	var corner: = start + Vector2(mini(side.x, 0), mini(side.y, 0)) * thickness
	var tint: = Color.WHITE.lerp(CAMPAIGN_REGION_COLOR[stage], 0.27)
	var stone: = Rect2(corner, size)
	target.draw_rect(stone.grow(2), Color("151323"))
	target.draw_texture_rect_region(CAMPAIGN_STONE, stone, sample, tint.lightened(0.12))
	var face: = Color(CAMPAIGN_DARK[stage].darkened(0.4), 0.62)
	target.draw_line(start + outward * 15.0, start + along + outward * 15.0, face, 12.0)
	var coping: = Color(CAMPAIGN_REGION_COLOR[stage], 0.5)
	target.draw_line(start + outward * 4.0, start + along + outward * 4.0, coping, 3.0)
	target.draw_line(start + outward * 8.0, start + along + outward * 8.0, Color("212031"), 2.0)
	target.draw_line(start - outward * 4.0, start + along - outward * 4.0, Color(0.02, 0.014, 0.032, 0.65), 8.0)
	var seam: = start + along * (0.3 if posmod(cell.x + cell.y, 2) == 0 else 0.68)
	target.draw_line(seam + outward * 10.0, seam + outward * (thickness - 3.0), Color(face.darkened(0.2), 0.8), 2.0)
	if horizontal and side.y < 0 and posmod(cell.x, 7) == 3:
		var inset: = Rect2(start + Vector2(8, -25), Vector2(24, 18))
		target.draw_rect(inset, Color("171421"))
		for x in [5, 11, 17]:
			target.draw_rect(Rect2(inset.position + Vector2(x, 2), Vector2(2, 14)), Color(tint, 0.48))

func take_boss_hit(amount: float, element: int = -1):
	if boss_hit_grace > 0: return
	var before: float = hp + shield_hp
	take_damage(amount, element, true)
	if hp + shield_hp < before: boss_hit_grace = BOSS_HIT_GRACE

func armor_reduction(points: float) -> float:
	return minf(0.65, points / (100.0 + points))

func take_damage(amount: float, element: int = -1, boss_attack: bool = false, source: String = "근접 공격", fixed: = false):
	if clone_growth.grace > 0: return

	var mob_hit: = not boss_attack and not fixed and amount >= 1.0
	if mob_hit and seal_mob_grace > 0: return


	if mob_hit and seal_locked and island_seal.bells_guard(self): return
	if not fixed and amount >= 1.0 and rng.randf() < minf(0.35, 0.02 * rank46(14)): return
	if mob_hit and seal_locked: seal_mob_grace = 0.32
	var actual = amount if fixed else climb_damage(amount, boss_attack) * run_difficulty * (1.0 + threat_stacks * 0.1) * (1.0 - armor_reduction(armor)) * (1.25 if perk(27) else 1.0) * (1.5 if perk(31) and boss_attack and (crown.id >= 0 or (stage == 4 and room == LAST_ZONE83)) else 1.0)
	var absorbed = minf(shield_hp, actual)
	total_absorbed += absorbed
	shield_hp -= absorbed
	actual -= absorbed
	cues.log_loss(self, "보스 공격" if boss_attack and not fixed else source, actual)
	hp -= actual
	if actual >= 1.0: damage_sound(boss_attack or actual >= max_hp * 0.14)
	elif absorbed >= 1.0: sfx("ward")
	damage_taken += actual

	if endless_mode and difficulty_round() > 30 and actual > 0 and amount >= 1.0:
		recovery_pressure = recent_hit_time > 0
		recent_hit_time = RECOVERY_WINDOW
	if actual > 0.0:
		var duration = 1.5 * (1.0 - 0.06 * rank46(15))
		if element == 0: status_burn = duration
		if element == 1: status_slow = duration
		if element == 3: status_poison = duration
	feedback.hit(self, actual, absorbed)

func draw_actor_cast_shadow(pos: Vector2, size: float) -> float:
	var source: = Vector2(340, 169)
	var distance: = INF
	for torch in torch_points93():
		var candidate: = pos.distance_squared_to(torch)
		if candidate < distance:
			source = torch
			distance = candidate
	var direction: = source.direction_to(pos)
	var length: = lerpf(22.0, 44.0, clampf(sqrt(distance) / 280.0, 0.0, 1.0)) * size
	transform83(pos, direction.angle())
	draw_target.draw_texture_rect(SOFT81, Rect2(-7, -11 * size, length + 7, 22 * size), false, Color(0.025, 0.014, 0.04, 0.53))
	transform83(Vector2.ZERO)
	return 1.0 - smoothstep(42.0, 240.0, sqrt(distance))


func mage_cast_frame(visual: Dictionary) -> int:
	var t: = clampf(1.0 - float(visual.life) / float(visual.duration), 0.0, 1.0)
	if t < 0.15: return 0
	if t < 0.31: return 1
	if t < 0.57: return 2
	if t < 0.76: return 3
	return 4

func draw_echo_pose(frame: int, bounce: float, tint: Color, regalia := ""):
	var region: Rect2 = MAGE_REGIONS[frame]
	var offset: Vector2 = (region.position - MAGE_FEET[frame]) * MAGE_ART_SCALE
	echo_art.draw(draw_target, Rect2(offset + Vector2(0, bounce), region.size * MAGE_ART_SCALE), frame, tint, clone_growth.attire.fabric(self, regalia, true).get("sheet"))

func draw_moon_mage(frame: int, bounce: float, tint: Color, fabric := {}):
	var region: Rect2 = MAGE_REGIONS[frame]
	var offset: Vector2 = (region.position - MAGE_FEET[frame]) * MAGE_ART_SCALE
	var k: float = fabric.get("scale", 1.0)
	draw_target.draw_texture_rect_region(fabric.get("sheet", MOON_MAGE), Rect2(offset + Vector2(0, bounce), region.size * MAGE_ART_SCALE), Rect2(region.position * k, region.size * k), tint)

var moon_guardians: = preload("res://moon_guardians.gd").new()
var lantern_mobs: = preload("res://lantern_mobs.gd").new()

func uses_keep_sprites() -> bool:
	return endless_mode and crown == sovereign and sovereign.region == 0

func draw_actor(pos: Vector2, kind: String, scale_factor: float, flip: bool, flash: bool, elite: bool = false, pose: Vector2 = Vector2.ZERO, attack_pose: int = 0):
	var torch_bounce: = draw_actor_cast_shadow(pos, scale_factor)
	draw_target.draw_texture_rect(SOFT81, Rect2(pos + Vector2(-19, -7) * scale_factor, Vector2(38, 17) * scale_factor), false, Color(0, 0, 0, 0.7))
	var mage: = kind == "mage"
	var phase: float = anim_time * (2.5 if mage else 8.0) + pos.x * 0.025
	var bounce: = - absf(sin(phase)) * (0.7 if mage else 1.15)
	if mage:
		draw_target.draw_texture_rect(SOFT81, Rect2(pos + Vector2(-35, -16), Vector2(70, 32)), false, Color("9055cb", 0.28))
	var tint: = Color.WHITE.lerp(TORCH_COLORS[stage].lightened(0.55), torch_bounce * 0.24)
	if flash and mage:
		tint = Color("96ecff") if feedback.guarded else Color(1.55, 0.44, 0.52)
		if options84.shake: pose.y += sin(hit_flash * TAU / 0.18) * 4
	elif mage and levelup_fx > 0 and options84.glow:
		tint = tint.lerp(Color(1.58, 1.84, 1.3), LevelRise.pulse(levelup_fx))
	elif flash: tint = Color(1.3, 1.2, 1.2)
	elif elite: tint = Color("fff2d9") if kind in lantern_mobs.KINDS else Color("f4d7b3")
	var anchor: = project98(pos) + Vector2(pose.y, 0)
	if mage: anchor += LevelRise.offset(self)
	draw_target.draw_set_transform(anchor, pose.x, Vector2(-1 if flip else 1, 1))
	if mage:
		if not cast_fx.is_empty() and not room_clear:
			var frame: int = MAGE_CAST_POSES[mage_cast_frame(cast_fx[-1])]
			draw_moon_mage(frame, 0, tint)
			skins.staff.draw(self,Vector2.ZERO,MAGE_ART_SCALE,meta.skin,frame)
		else:
			draw_target.draw_set_transform(anchor, pose.x, Vector2(-1 if gait.flipped() else 1, 1))
			gait.draw(draw_target, Vector2.ZERO, MAGE_ART_SCALE, tint, gait.frame, false, gait.row)
			skins.staff.draw(self,Vector2.ZERO,MAGE_ART_SCALE,meta.skin,0,false,gait)
	elif kind in moon_guardians.BOSSES:
		moon_guardians.paint(self, kind, phase, attack_pose, tint, flip)
	elif kind in lantern_mobs.KINDS:
		lantern_mobs.draw(draw_target, kind, scale_factor, phase, attack_pose, tint, uses_keep_sprites())
	elif LIBRARY_ACTOR_ROWS.has(kind):
		var size: = 61.0 * scale_factor
		var source: = Rect2(attack_pose * 48, int(LIBRARY_ACTOR_ROWS[kind]) * 48, 48, 48)
		draw_target.draw_texture_rect_region(LIBRARY_PIXEL_POSES, Rect2( - size * 0.5, - size + bounce + 6, size, size), source, tint)
	else:
		var frame: int = PIXEL_ACTOR_CELLS.get(kind, 23)
		if frame < 8 and sin(phase * 1.8) > 0.0:
			frame += 1
		var size: = 62.0 * scale_factor
		draw_pixel_sprite(draw_target, frame, Rect2( - size * 0.47, - size + bounce + 3, size, size), tint)
	transform83(Vector2.ZERO)

const ENEMY_STROKES: = preload("res://art/combat/enemy_strokes.png")

func enemy_stroke(row: int, frame: int, point: Vector2, heading: float, size: float, opacity: float = 1.0):
	transform83(point.round(), heading)
	var bounds: = Rect2( - size / 2, - size / 2, size, size)
	draw_target.draw_texture_rect_region(ENEMY_STROKES, bounds, Rect2(clampi(frame, 0, 5) * 48, row * 48, 48, 48), Color(1, 1, 1, opacity))
	transform83(Vector2.ZERO)

func draw_enemy_attack_pose(enemy: Dictionary, actor_scale: float):
	var windup: = float(enemy.get("attack_windup", 0.0))
	var release: = float(enemy.get("attack_release", 0.0)) / 0.24
	var charge: = 1.0 - windup / float(enemy.get("attack_duration", 1.0)) if windup > 0.0 else 0.0
	var aim: Vector2 = enemy.get("attack_aim", Vector2.RIGHT)
	var casting: bool = enemy.boss or enemy.type in RANGED_ENEMIES
	if enemy.boss and stage > 0 and boss_exposure <= 0.0 and phase_guard <= 0.0 and boss_clock > 0.0 and boss_clock < 0.43 and release <= 0.0:
		charge = 1.0 - boss_clock / 0.43
		aim = enemy.p.direction_to(player)
	var faces_left: bool = aim.x < 0.0 if charge > 0.0 or release > 0.0 else player.x < enemy.p.x
	var sign_x: = -1.0 if faces_left else 1.0
	var recoil: = clampf(float(enemy.get("flash", 0.0)) / 0.14, 0.0, 1.0)
	var strike: = 1.0 - release
	var spring: = sin(PI * pow(strike, 0.52)) if release > 0 else 0.0
	var beast: bool = enemy.type in ["Hound", "Rat", "Crawler"]
	var heavy: bool = enemy.type in ["Golem", "Brute"]
	var recoil_dir: Vector2 = enemy.get("push_dir", player.direction_to(enemy.p)) if not enemy.boss else player.direction_to(enemy.p)
	if not enemy.boss and recoil > 0:
		recoil *= 1.8 if enemy.get("heavy_hit", false) else 1.25
	var draw_pos: Vector2 = enemy.p + aim * (9.0 * spring - 6.0 * charge) + recoil_dir * (5.0 * recoil)
	if enemy.boss and seal_locked and crown.id < 0 and island_region < 0 and stage == 3 and boss_phase == 2:
		draw_pos = duels.pose(draw_pos)
	draw_pos.y -= 6.0 * charge if casting else 7.0 * spring
	if beast:
		draw_pos += aim * (8.0 * spring - 3.0 * charge)
		draw_pos.y += 7.0 * charge - 6.0 * spring
	elif heavy:
		draw_pos.y -= 9.0 * charge
		draw_pos.y += 8.0 * spring
	elif casting:
		draw_pos -= aim * spring * 8.0
	var lean: = sign_x * (-0.24 * charge + 0.36 * spring - 0.07 * recoil)
	var opening_mob: bool = not enemy.boss and not enemy.has("familiar") and enemy.type in lantern_mobs.KINDS
	var attack_pose: = 1 if LIBRARY_ACTOR_ROWS.has(enemy.type) and (charge > 0.0 or release > 0.0) else 0
	if opening_mob:

		attack_pose = 2 if release > 0.21 else (1 if windup > 0 else 0)
		lean *= 0.32
	if enemy.boss and enemy.type in moon_guardians.BOSSES:
		if charge > 0 or enemy.get("major_casting", false) or (seal_locked and stage == 3 and boss_phase == 2 and duels.left > 0):
			attack_pose = 1
		if enemy.get("major_casting", false) and crown.attack_pose(self, enemy) == crown.Pose.STRIKE:
			attack_pose = 2
		if release > 0 or enemy.get("pose_until", 0) > elapsed: attack_pose = 2
	if enemy.type == "Warden" and (windup > 0.0 or warden_charge_time > 0.0):
		attack_pose = 2 if warden_charge_time > 0 else 1
	if enemy.has("familiar"):
		familiars.draw(self, enemy, draw_pos, faces_left, lean, recoil > 0.52)
	else:
		draw_actor(draw_pos, enemy.type, actor_scale, faces_left, recoil > 0.52, enemy.elite, Vector2(lean, - sign_x * recoil * 4.0), attack_pose)
	if enemy.boss and (seal_locked or boss_exposure > 0): return
	if charge <= 0.0 and release <= 0.0: return
	if casting:
		var spark: Vector2 = draw_pos + Vector2(sign_x * 18.0 * actor_scale, -39.0 * actor_scale)
		if opening_mob:

			spark = draw_pos + Vector2(sign_x * 17, -12) * lantern_mobs.pitch(actor_scale)
		elif enemy.has("familiar"): spark = draw_pos + Vector2(sign_x * 15, -25)
		enemy_stroke(3, int(charge * 5) if charge > 0 else int(release * 5), spark, 0, 38 + charge * 14, clampf(charge * 2 + release, 0, 1))
		if charge > 0.0:
			for i in range(3):
				var mote: = spark + Vector2.from_angle(i * TAU / 3 + charge * 2) * (28 - 23 * charge)
				draw_target.draw_rect(Rect2(mote.round() - Vector2.ONE * 2, Vector2.ONE * 5), battle_art.HOT)
			draw_target.draw_circle(spark, 2 + charge * 4, battle_art.DANGER)
		return
	var sword: bool = enemy.type == "Archer"
	if charge > 0 and not aim.is_zero_approx():
		var at: Vector2 = enemy.p - Vector2(0, 9) + aim * (15 + 7 * charge)
		var side: = aim.orthogonal() * 6
		draw_target.draw_polyline(PackedVector2Array([at + side, at + aim * 7, at - side]), Color(battle_art.HOT, 0.4 + 0.6 * charge), 3)
	if sword and not enemy.has("familiar"):
		var grip: Vector2 = draw_pos + Vector2(sign_x * 10.0, -23.0) * actor_scale
		var blade_dir: = Vector2(sign_x, 0.0).rotated(sign_x * (-0.55 - charge * 1.26 + spring * 1.04))
		var edge: = blade_dir.orthogonal()
		var tip: = grip + blade_dir * 22.0 * actor_scale
		draw_target.draw_colored_polygon(PackedVector2Array([grip - edge * 2.0, tip - edge, tip + blade_dir * 3.0, tip + edge, grip + edge * 2.0]), Color("f1d5b5"))
		draw_target.draw_line(grip - edge * 4.0, grip + edge * 4.0, Color("9e6980"), 2)
	if release > 0.0:
		var row: = 2 if heavy else (1 if beast else 0)
		var point: Vector2 = enemy.p + aim * enemy_attack_reach(enemy) * 0.58
		point.y -= 3 if heavy else 12
		var size: = enemy_attack_reach(enemy) * (1.65 if heavy else 1.8)
		enemy_stroke(row, int(strike * 6), point, 0 if heavy else aim.angle(), size, minf(1, release * 3))


func draw_cast_focus(visual: Dictionary, left: bool, pose: Vector2):
	var life: = clampf(float(visual.life) / float(visual.duration), 0.0, 1.0)
	var strength: = sqrt(life) * spell_alpha()
	var frame: = mage_cast_frame(visual)
	var pose_index: int = MAGE_CAST_POSES[frame]
	var tip: Vector2 = (MAGE_ORBS[pose_index] - MAGE_FEET[pose_index]) * MAGE_ART_SCALE
	strength *= [0.32, 0.6, 1.0, 0.72, 0.38][frame]
	tip.x *= -1 if left else 1
	var staff: = tip.rotated(pose.x) + Vector2(pose.y, 0) + LevelRise.offset(self)
	var tint: Color = Color("b477ff") if visual.element == 2 else COLORS[visual.element]
	upright98(player)
	draw_target.draw_texture_rect(GLOW_ART, Rect2(staff - Vector2(21, 21), Vector2(42, 42)), false, Color(tint, strength * 0.76))
	draw_target.draw_circle(staff, 2.0 + strength * 2.5, Color(tint.lightened(0.67), strength), true, -1.0, true)
	if visual.shape == "Field" and visual.element == 2:
		var destination: = project98(visual.target) - project98(player) - Vector2(0, 19)
		var path: = PackedVector2Array()
		for i in range(15):
			var t: = float(i) / 14.0
			path.append(staff.lerp(destination, t) + Vector2(0, sin(t * TAU * 1.3 + anim_time * 23.0) * sin(t * PI) * 11.0))
		draw_target.draw_polyline(path, Color(tint, strength * 0.35), 6.0, true)
		draw_target.draw_polyline(path, Color(tint.lightened(0.6), strength * 0.68), 1.2, true)
	transform83(Vector2.ZERO)

func draw_prop96(key: String, foot: Vector2, width: float, height: float, tint: Color = Color.WHITE):
	var size: = minf(width, height)
	draw_target.draw_texture_rect(SOFT81, Rect2(foot - Vector2(size * 0.52, 10), Vector2(size * 1.04, 18)), false, Color(0, 0, 0, 0.68))
	upright98(foot)
	draw_pixel_sprite(draw_target, PIXEL_PROP_CELLS[key], Rect2( - size * 0.5, - size, size, size), tint)
	transform83(Vector2.ZERO)

func near_ultimate_shrine() -> bool:
	var distance: = player.distance_to(ULT_SHRINE_POSITION)
	if replay_id >= 0 or distance > ULT_SHRINE_REACH: return false
	if not gimmick_used83 and not seal_locked and has_region_device():
		var other: = player.distance_to(gimmick_position83())
		if other <= 95 and other < distance: return false
	return true

func at_portal() -> bool:
	return exit_open and player.distance_to(exit_position) <= EXIT_REACH

func draw_ultimate_shrine():
	var active: = near_ultimate_shrine() and not at_portal()
	var ready: = active and guidebook.ready_recipe(self) >= 0
	upright98(ULT_SHRINE_POSITION)
	props.prop(self, "Shrine", ULT_SHRINE_POSITION, active)
	var title: = "합성 제단"
	if active: title = ("" if touch.enabled else "E · ") + ("궁극기 합성" if ready else "마법서")
	if active: props.label(self, ULT_SHRINE_POSITION, title, MOON_GOLD if ready else Color(props.INK.Shrine), active, -112 if touch.enabled else -86)
	transform83(Vector2.ZERO)

func draw_service_prop(index: int):
	var point: Vector2 = SERVICE_POINTS[index]
	var kind: String = services[index]
	var nearby: = player.distance_to(point) <= SERVICE_REACH and not at_portal()
	var action: = nearby
	var title: String = {"Cache": REGION_CACHES[stage][0], "Spring": "회복 샘", "Challenge": "도전 제단", "Reforge": "금단의 재구성"}.get(kind, ko(kind))
	var tip: = ""
	if kind == "Event": title = map_event().name
	if kind in ["Event", "Challenge"]:
		action = nearby and active_encounter_index < 0 and not room_clear
		if active_encounter_index == index:
			title = ("%d/2 · " % challenge_wave if kind == "Challenge" else "") + "%d마리 남음" % event_remaining
		elif action:
			tip = event_preview() if kind == "Event" else "1차 분신 완충 · 2차 12초 내 연속 방출"
	elif nearby:
		match kind:
			"Shop":
				title += " · %d G" % gold
				if altar.vouchers > 0: tip = "무료 교체권 %d장" % altar.vouchers
			"Cache": tip = cache_preview()
			"Spring": tip = spring_preview()
			"Reforge": tip = place_reward_hint(kind)
	upright98(point)
	props.prop(self, kind, point, action)
	if nearby or active_encounter_index == index: props.label(self, point, ("E · " if action and not touch.enabled else "") + title, Color(props.INK[kind]), action, (-124 if kind == "Shop" else -112) if touch.enabled else (-97 if kind == "Shop" else -85), tip)
	transform83(Vector2.ZERO)



func mage_draw_order(point: Vector2, body: Rect2, foreground: float = - INF) -> float:
	if body.has_point(point): foreground = maxf(foreground, body.end.y)
	if foreground < point.y: return point.y
	return foreground + 0.1 + clampf((point.y - foreground) * 0.0001, -0.09, 0.0)

func draw_player_body(crowded: = false):
	collection.rewards.combat.draw(self,collection.rewards)
	if levelup_fx > 0 and state != "upgrade":
		upright98(player)
		LevelRise.behind(self)
		transform83(Vector2.ZERO)
	var aim_left: bool = facing_left
	var cast_pose: = Vector2.ZERO
	if not cast_fx.is_empty() and not room_clear:
		var cast_visual: Dictionary = cast_fx[-1]
		var destination: Vector2 = cast_visual.target
		var aim: = project98(destination) - project98(player)
		if absf(aim.x) > 8.0:
			aim_left = aim.x < 0.0
		var progress: = 1.0 - float(cast_visual.life) / float(cast_visual.duration)
		var thrust: = smoothstep(0.12, 0.4, progress) - smoothstep(0.48, 1.0, progress)
		var direction: = -1.0 if aim_left else 1.0
		cast_pose = Vector2(direction * thrust * 0.045, direction * thrust * 5.0)
	if crowded and hit_flash <= 0:

		var casting: = not cast_fx.is_empty() and not room_clear
		var flip: = aim_left if casting else gait.flipped()
		var rim: = Color(7.5, 8.5, 3.1, 0.88)
		for side in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			upright98(player + LevelRise.offset(self) + Vector2(cast_pose.y, 0) + side * 2.2, cast_pose.x, Vector2(-1 if flip else 1, 1))
			if casting: draw_moon_mage(MAGE_CAST_POSES[mage_cast_frame(cast_fx[-1])], 0, rim)
			else: gait.draw(draw_target, Vector2.ZERO, MAGE_ART_SCALE, rim)
		transform83(Vector2.ZERO)
	draw_actor(player, "mage", 1.75 * MAGE_VISUAL_SCALE, aim_left, hit_flash > 0.0, false, cast_pose)
	if options84.skill_fx and not cast_fx.is_empty() and not room_clear:
		draw_cast_focus(cast_fx[-1], aim_left, cast_pose)
	if levelup_fx > 0:
		upright98(player)
		LevelRise.in_front(self)
		transform83(Vector2.ZERO)

func draw_allied_bolts(actor_bounds: Rect2):
	var dense_volley: = shots.size() > 18
	for shot in shots:
		if not shot.hostile and actor_bounds.has_point(shot.p): draw_spell_projectile(shot, dense_volley)

func draw_allied_orbits():
	var orbits: = 0
	for spell in spells:
		if spell.shape == "Orbit": orbits += 1
	var index: = 0
	for spell in spells:
		if spell.shape != "Orbit" or room_clear: continue

		var count: = 4 if orbits == 1 else 2
		var phase: float = anim_time * 2.6 + index * TAU / (count * orbits)
		var opacity: = 0.36 if seal_locked else (0.76 if orbits > 2 else 0.95)
		evolution.orbit(self, player, spell_radius(spell), spell.element, evolution.tier(spell.power), phase, opacity * boss_link.ally_opacity(self), count)
		index += 1

func spell_alpha() -> float:
	return options84.spell_opacity * 0.01 if options84.skill_fx else 0.0

func begin_world_pass(layer: Node2D):
	draw_target = layer
	draw_offset83 = dungeon_camera_offset()
	world_draw98 = true
	transform83(Vector2.ZERO)

func end_world_pass():
	world_draw98 = false
	draw_offset83 = Vector2.ZERO
	transform83(Vector2.ZERO)
	draw_target = self

func draw_scenery():
	begin_world_pass(dungeon_scenery)
	draw_dungeon()
	region_art.scenery(self)
	if endless_mode and replay_id < 0 and dream.index < 0 and districts.k < 0: tower_echo.draw_floor(self)
	if replay_id < 0 and not cues.teaching(self):
		draw_gimmick83()
		treats.draw(self)
	end_world_pass()

func draw_allied_magic():
	begin_world_pass(spell_layer)
	clone_growth.fx.begin_pass(self)
	pincer.draw(self)
	clone_growth.draw_rifts(self)
	clone_growth.rune.draw_fx(self)
	for visual in spell_visuals:
		if visual.get("player_fx", false) and behind_actors(visual): draw_spell_visual(visual)
	battle_art.magic(self)
	ult_traits.draw(self)
	bloom.draw(self)
	var bounds: = Rect2( - dungeon_view.position / dungeon_view.scale - draw_offset83, Vector2(W, H) / dungeon_view.scale)
	draw_allied_bolts(bounds.grow(180))
	draw_allied_orbits()
	inheritance.draw(self)
	if ult_fx > 0 and ult_last >= 0 and not seal_locked and ult_pulses == 1 and ult_last != 1:
		draw_finisher_cue(ult_last)
	end_world_pass()

func draw_dungeon_world():
	var layers: Array = []
	begin_world_pass(dungeon_world)
	for visual in spell_visuals:
		if not visual.get("player_fx", false) and behind_actors(visual): draw_spell_visual(visual)
	star_lane.ground(self)
	star_loop.draw(self)
	star_loop.imprint.draw(self)
	training.draw_links(self)
	if crown == sovereign: sovereign.terrain(self)


	var raised_floor: = seal_locked or (boss_spawned and not biome_marks82.is_empty())
	if not raised_floor: draw_biome82()
	for i in range(6 if options84.fog else 0):
		var fog_y = 188 + i * 62 + sin(anim_time * 0.5 + i) * 7.0
		draw_target.draw_texture_rect(GLOW_ART, Rect2(116, fog_y - 38, 1048, 105), false, Color(0.72, 0.76, 0.95, 0.035))
	var visible_drops: = Rect2( - dungeon_view.position / dungeon_view.scale - dungeon_camera_offset(), Vector2(W, H) / dungeon_view.scale).grow(65)
	for g in gems:
		var q: Vector2 = g.p
		if not visible_drops.has_point(q): continue
		if g.kind == "xp":
			xp_stars.draw(self, g)
			continue
		if g.kind == "magnet":
			var bob: = Vector2(0, sin(anim_time * 5.0) * 3.0)
			draw_target.draw_texture_rect(GLOW_ART, Rect2(q - Vector2(28, 28), Vector2(56, 56)), false, Color("ebb2fa", 0.46))
			var icon: = UPGRADE_ICON_KEYS.find("magnet")
			var source: = Rect2(icon % 5 * 72, floori(icon / 5.0) * 72, 72, 72)
			draw_target.draw_texture_rect_region(UPGRADE_PIXEL_ICONS, Rect2((q + bob - Vector2(19, 19)).round(), Vector2(38, 38)), source)
			continue
		var size = 6.0 if g.tier == 0 else (12.0 if g.tier == 2 else 16.0)
		var tint: = Color("ffd17c")
		if g.get("magnetized", false):
			var tail = (q - player).normalized() * minf(55.0, g.speed * 0.035)
			draw_target.draw_line(q + tail, q, Color(tint, 0.3), size * 0.8, true)
		draw_target.draw_circle(q, size * 1.6, Color(tint, 0.12))
		draw_target.draw_rect(Rect2(q - Vector2(10, 8), Vector2(20, 16)), Color("62402c"))
		draw_target.draw_rect(Rect2(q - Vector2(10, 8), Vector2(20, 6)), Color("d9a251"))
		draw_target.draw_rect(Rect2(q - Vector2(2, 2), Vector2(4, 5)), Color("fff0b5"))
	for a in afterimages:
		var alpha = clampf(a.life / 0.32, 0.0, 1.0)
		upright98(a.p.round(), 0, Vector2(-1 if a.flip else 1, 1))
		gait.draw(draw_target, Vector2.ZERO, MAGE_ART_SCALE, Color(0.72, 0.55, 1.0, 0.24 * alpha), a.frame, false, a.row)
		transform83(Vector2.ZERO)
		if alpha > 0.1:
			draw_target.draw_arc(a.p + Vector2(0, 8), 14 + (1.0 - alpha) * 10.0, 0, TAU, 24, Color("b68dff", 0.18 * alpha), 1, true)

	var actor_bounds: = visible_drops.grow(115)
	var boss_body: = Rect2()
	var boss_feet: = Vector2.INF
	var front_player: = - INF
	var front_clone: = - INF
	var nearby_foes: = 0
	var visible_foes: = 0
	for e in enemies:
		var q: Vector2 = e.p
		if not e.boss and not actor_bounds.has_point(q): continue
		if e.boss:
			boss_feet = q
			boss_body = seal_view.silhouette(self, q)
			if seal_locked: seal_view.track(self, e)
		else:
			if visible_drops.has_point(q): visible_foes += 1
			if nearby_foes < 4 and near_mages(q, 120):
				nearby_foes += 1
			var overlap: = clampf(float(e.r) + 34, 46, 68)
			if q.y >= player.y and q.y - player.y <= overlap and absf(q.x - player.x) < overlap:
				front_player = maxf(front_player, q.y)
			if double_active and q.y >= double_position.y and q.y - double_position.y <= overlap and absf(q.x - double_position.x) < overlap:
				front_clone = maxf(front_clone, q.y)
		layers.append({"y": q.y, "kind": "enemy", "data": e})
		var radius: float = float(e.r)
		draw_target.draw_texture_rect(SOFT81, Rect2(q - Vector2(radius * 1.8, radius * 0.55), Vector2(radius * 3.6, radius * 1.4)), false, Color(0, 0, 0, 0.42))
	var crowded: = feedback.crowd_mode(nearby_foes, visible_foes)
	var boss_on_field: = boss_body.has_area()
	var crossing: bool = double_active and swap_path.arrived and twin.age < 0.48 and options84.skill_fx
	var raise_mages: = crowded or raised_floor or boss_on_field or crossing
	if double_active:
		collection.draw_link(self)
		layers.append({"y": mage_draw_order(double_position, boss_body, front_clone), "kind": "time_double"})
	if not raised_floor and (double_active or swap_path.aiming): swap_path.path(self)
	if past_mage.remaining > 0:
		layers.append({"y": past_mage.point.y, "kind": "past_mage"})
	if exit_open:
		layers.append({"y": -INF if portal_guide.stairs(self) else exit_position.y, "kind": "exit"})
	layers.append({"y": mage_draw_order(player, boss_body, front_player), "kind": "player"})

	var lesson: bool = cues.teaching(self)
	var show_nearby: bool = cues.lesson.weight <= 0
	for index in range(services.size()):
		if not services[index].is_empty() and ( not lesson or (show_nearby and player.distance_to(SERVICE_POINTS[index]) <= SERVICE_REACH)):
			layers.append({"y": SERVICE_POINTS[index].y, "kind": "service_prop", "data": index})
	if replay_id < 0 and ( not lesson or (show_nearby and near_ultimate_shrine())):
		layers.append({"y": ULT_SHRINE_POSITION.y, "kind": "ult_shrine"})
	pop.draw_falls(self)
	boss_release.draw_fall(self)
	layers.sort_custom( func(a, b): return a.y < b.y)
	for item in layers:
		if item.kind == "player":
			draw_target.draw_texture_rect(SOFT81, Rect2(player - Vector2(43, 21), Vector2(86, 42)), false, Color("b895ff", 0.23))
			if options84.glow:
				transform83(player)
				draw_target.draw_arc(Vector2.ZERO, 29, 0, TAU, 48, Color(0.68, 0.43, 1.0, 0.48), 1.4, true)
				draw_target.draw_arc(Vector2.ZERO, 34, 0, TAU, 48, Color(0.68, 0.43, 1.0, 0.2), 1.0, true)
				for rune95 in range(8):
					var angle95: float = float(rune95) * TAU / 8.0 + anim_time * 0.15
					var dir95: Vector2 = Vector2.from_angle(angle95)
					draw_target.draw_line(dir95 * 29.0, dir95 * 34.0, Color(0.77, 0.57, 1.0, 0.55), 1.2, true)
				if options84.skill_fx and is_intro_cellblock() and not cast_fx.is_empty() and not room_clear:
					var cast_visual: Dictionary = cast_fx[-1]
					var cast_alpha: = sqrt(clampf(float(cast_visual.life) / float(cast_visual.duration), 0.0, 1.0)) * spell_alpha()
					var glyph_color: Color = COLORS[int(cast_visual.element)].lightened(0.38)
					var rotation: float = anim_time * 0.36
					for side in range(6):
						var angle: = float(side) * TAU / 6.0 + rotation
						var next_angle: = angle + TAU / 3.0
						draw_target.draw_line(Vector2.from_angle(angle) * 43, Vector2.from_angle(next_angle) * 43, Color(glyph_color, cast_alpha * 0.64), 1.2, true)
					draw_target.draw_arc(Vector2.ZERO, 46, 0, TAU, 48, Color(glyph_color, cast_alpha * 0.72), 1.5, true)
				transform83(Vector2.ZERO)
			if not raise_mages: draw_player_body()
		elif item.kind == "exit":
			upright98(exit_position, 0, boss_release.portal_scale(self))
			if portal_guide.stairs(self):
				portal_guide.draw_steps(self)
			else:
				feedback.portal(self)
				props.prop(self, "Portal", exit_position, at_portal())
				portal_guide.arch(self)
			transform83(Vector2.ZERO)
		elif item.kind == "past_mage":
			past_mage.draw(self)
		elif item.kind == "time_double":
			if not raise_mages: draw_time_double()
		elif item.kind == "service_prop":
			draw_service_prop(item.data)
		elif item.kind == "ult_shrine":
			draw_ultimate_shrine()
		elif item.kind == "enemy":
			var e = item.data
			if e.get("warden_attack", "") == "slam" and e.get("attack_release", 0.0) > 0.0:
				draw_enemy_impact(e.p, WARDEN_SLAM_RADIUS, 0.0, BIOME_COLORS82[0], e.attack_release / 0.24, true)
			if crown.id < 0 and e.boss and island_region < 0 and stage == 4 and not echo_record.get("spells", []).is_empty():
				var ec = COLORS[clampi(int(echo_record.spells[0].element), 0, ELEMENTS.size() - 1)]
				draw_target.draw_texture_rect(GLOW_ART, Rect2(e.p - Vector2(100, 135), Vector2(200, 200)), false, Color(ec, 0.55))
			var large: bool = e.type in ["Golem", "Knight"]
			var actor_scale: = 3.0 if e.boss else (1.7 if e.elite else (1.65 if large else 1.05))
			if stage == 0 and room == 0 and not (e.boss or e.elite): actor_scale *= 1.14
			if e.boss: region_art.entrance(self, e)
			if e.boss and crown.id >= 0: crown.draw_boss(self, e)
			elif e.boss and island_region >= 0: archipelago.draw_boss(self, e, island_region)
			else: draw_enemy_attack_pose(e, actor_scale)
			if e.boss:
				battle_art.patterns.caster(self, e.p)
				if not seal_locked and boss_release.broken <= 0: boss_release.emblem(self, e.p)
			var priority: bool = e.boss or e.elite or e.get("map_event", false) or (device.chain and e.get("trial83", false))
			var compact: bool = crowded and not priority and (feedback.swarm_left > 0 or near_mages(e.p, 165))
			evolution.marks.status(self, e, compact)
			if not e.boss and not compact and (priority or e.hp < e.max):
				var bw: = 42.0 if e.elite else 29.0
				var by: float = 62.0 * actor_scale * (0.55 if e.type in ["Rat", "Crawler"] else 0.9) + 4.0
				if e.has("familiar"): by = 96 if e.elite else 72
				elif e.type in lantern_mobs.KINDS: by = lantern_mobs.bar_height(e.type, actor_scale, e.elite)
				upright98(e.p)
				if e.get("map_event", false) or (device.chain and e.get("trial83", false)): altar.target_mark(self, e, by)
				var hr: = Rect2(Vector2( - bw / 2.0, - by).round(), Vector2(bw, 5 if e.elite else 3))
				var tint: = Color("e8bd6a") if e.elite else Color("eb6978")
				draw_target.draw_rect(hr.grow(2), Color("181321"))
				draw_target.draw_rect(hr, Color("402537"))
				draw_target.draw_rect(Rect2(hr.position, Vector2(ceilf(hr.size.x * e.hp / e.max), hr.size.y)), tint)
				if e.elite: lantern_mobs.badge(draw_target, hr)
				transform83(Vector2.ZERO)
	if not boss_pending.is_empty():
		battle_art.attack(self, {"pos": boss_pending.p, "radius": boss_pending.radius, "inner": 0.0, "active": false, "warning": boss_pending.time}, battle_art.DANGER)
	for visual in spell_visuals:
		if not visible_spell_fx(visual) or behind_actors(visual):
			continue
		if (crowded or boss_body.has_point(visual.p)) and visual.kind == "impact" and visual.get("player_fx", false) and not visual.get("debut", false) and not visual.get("boss_contact", false):
			if visual.life > visual.duration * 0.55:
				var flash: float = visual.life / visual.duration * spell_alpha()
				evolution.glint(draw_target, visual.p, visual.element, 5 * flash, COLORS[visual.element], flash)
			continue
		draw_spell_visual(visual)
	for s in sparks:
		if seal_locked or ( not options84.skill_fx and s.player_fx): continue
		var spark_alpha: float = s.life / 0.24 * (spell_alpha() if s.player_fx else 1.0)
		if s.player_fx and (boss_body.has_point(s.p) or (crowded and near_mages(s.p, 135))):

			draw_target.draw_rect(Rect2(s.p.round() - Vector2(2, 2), Vector2(4, 4)), Color(s.color, spark_alpha))
			continue
		draw_target.draw_arc(s.p, s.r * (1.0 - s.life * 1.2), 0, TAU, 32, Color(s.color, maxf(0, spark_alpha)), 2.0, true)
		for j in range(5):
			var a = j * TAU / 5 + s.p.x
			draw_target.draw_rect(Rect2((s.p + Vector2.from_angle(a) * s.r * (1.0 - s.life / 0.24)).round(), Vector2(3, 3)), Color(s.color, spark_alpha))
	draw_motes81(crowded)
	pop.draw(self)
	for t in feedback.visible_numbers(self, visible_drops, crowded, boss_feet):
		var cc: = Color("ffda68") if t.crit else Color("f6ecff")
		cc.a = smoothstep(0.0, 0.23, float(t.life))
		var offset: = feedback.number_offset(t)
		var size: = feedback.number_size(t)
		var half_width: = font.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
		upright98(t.p)
		if t.crit and t.get("damage", false):
			var star: = offset - Vector2(half_width + 9, size * 0.38)
			evolution.glint(draw_target, star, 4, 5, cc, cc.a)
		offset.x -= half_width
		for shadow_offset in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, 2)]:
			draw_target.draw_string(font, offset + shadow_offset, t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.04, 0.02, 0.07, cc.a))
		draw_target.draw_string(font, offset, t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, cc)
		transform83(Vector2.ZERO)

	draw_echo_effects()
	draw_ultimate_visual()
	if endless_mode and replay_id < 0: tower_echo.draw_flash(self)
	if raised_floor:
		draw_biome82()
		if double_active or swap_path.aiming: swap_path.path(self)
		if seal_locked and boss_body.has_area(): seal_view.draw_floor(self)
	twin.rush.draw(self, twin)
	if exit_open: portal_guide.flight(self)
	clone_growth.draw_stone(self)
	clone_growth.draw_cues(self)
	if clone_growth.gift >= 0: clone_growth.draw_gift(self)

	if raise_mages:
		if double_active:
			if crowded: draw_target.draw_texture_rect(SOFT81, Rect2(double_position - Vector2(64, 88), Vector2(128, 115)), false, Color("100d26", 0.9))
			draw_time_double(crowded)
		if crowded: draw_target.draw_texture_rect(SOFT81, Rect2(player - Vector2(64, 88), Vector2(128, 115)), false, Color("100d26", 0.84))
		draw_player_body(crowded)
	var pet = collection.rewards.combat
	if options84.skill_fx and pet.pulse>0 and not seal_locked and pet.equipped==pet.current(self) and pet.active(self,collection.rewards):
		pet.draw_trait(self,collection.rewards,pet.equipped-collection.rewards.FIRST,Color(collection.rewards.COLORS[pet.equipped]))
	if boss_release.broken > 0 and not seal_locked:
		var exposed: = mirror.boss(self)
		if not exposed.is_empty(): boss_release.emblem(self, exposed.p)
	if helper.flash > 0 and not seal_locked: helper.badge(self, helper.id, helper.point - Vector2(0, 50 + 30 * (0.85 - helper.flash)), 47)
	if past_mage.duel >= 0: past_mage.draw_guide(self)
	past_mage.draw_inherited(self)
	if past_mage.duel >= 0: past_mage.draw_hazard(self)
	if past_mage.remaining > 0: past_mage.draw_badge(self)
	signal_mail.draw(self)
	rhythm.draw_stars(self)
	star_lane.draw(self)
	if swap_path.linked or swap_path.flank_point.is_finite(): boss_link.draw_thread(self)
	if not seal_locked and boss_link.strike_time > 0: boss_link.draw_strike(self)
	pincer.finale(self)
	swap_path.draw_aim(self)
	swap_path.draw_arrival(self)
	battle_art.draw_flight_hint(self)
	battle_art.draw_volley(self, visible_drops)
	if double_active: swap_path.mark_shots(self)
	clock_echo.draw(self)
	if seal_locked: draw_seal_overlay()
	elif boss_exposure > 0 and boss_link.strike_time <= 0: boss_link.draw_opening(self)
	if boss_spawned:
		seal_pressure.sweeps.draw_heads(self)
		if reef_net.live(self): reef_net.art.foreground(self)
		if clockfall.live(self): clockfall.art.foreground(self, clockfall)
		if dream_lights.live(self): dream_lights.art.foreground(self, dream_lights)
		if upper.dives.live(self): upper.dives.art.foreground(self, upper.dives)
		if upper.strokes.live(self): upper.strokes.art.foreground(self, upper.strokes)
	battle_art.landing_warning(self)
	battle_art.danger_hint(self)
	end_world_pass()

func _draw():
	keyboard.sync(self)
	draw_screen()
	keyboard.draw(self)
	passage.draw(self)

func draw_screen():
	draw_target = self
	world_draw98 = false
	draw_target.draw_set_transform(Vector2.ZERO)
	if state == "shortcut_fee":
		draw_offset83 = Vector2.ZERO
		title_menu.draw_fee(self)
		return
	if state == "memory_lord":
		draw_offset83 = Vector2.ZERO
		memory_lord.View.draw(self, memory_lord)
		return
	if state == "memory_room":
		draw_offset83 = Vector2.ZERO
		past_mage.room.draw(self)
		return
	if state == "first_spell":
		draw_offset83 = Vector2.ZERO
		title_menu.first_spell.draw(self)
		return
	if state == "clone_growth":
		draw_offset83 = Vector2.ZERO
		clone_growth.draw(self)
		return
	if state == "merchant_book":
		draw_offset83 = Vector2.ZERO
		merchant.draw(self)
		return
	if state == "skins":
		draw_offset83 = Vector2.ZERO
		skins.draw(self)
		return
	if state == "upgrade_guides":
		draw_offset83 = Vector2.ZERO
		upgrade_guide.draw(self)
		return
	if state == "climb_collection":
		draw_offset83 = Vector2.ZERO
		collection.draw(self)
		return
	if state == "atelier":
		draw_offset83 = Vector2.ZERO
		atelier.draw(self)
		return
	if state == "journal":
		draw_offset83 = Vector2.ZERO
		draw_journal()
		return
	if state == "field_map":
		draw_offset83 = Vector2.ZERO
		draw_field_map()
		return
	if state == "worldmap86":
		draw_offset83 = Vector2.ZERO
		transform83(Vector2.ZERO)
		draw_world86()
		return
	if state == "settings84":
		draw_offset83 = Vector2.ZERO
		draw_target.draw_set_transform(Vector2.ZERO)
		draw_settings84()
		return
	if state == "lore":
		draw_menu_backdrop()
		MoonUI.heading(self, 62, "잃어버린 시간의 기록")
		cute_button(JOURNAL_BACK, "돌아가기")
		MoonUI.page(self, Rect2(115, 99, 1050, 500))
		for i in range(5):
			var yy = 160 + i * 88
			label_at(Vector2(175, yy), "%02d · %s" % [i + 1, THEMES[i]], 23, Color("d7b675"))
			label_fit(Vector2(175, yy + 33), STORY_LINES[i] if i in meta.story_seen else "아직 발견하지 못한 기록", 930, 19, Color("aeb8c7"))
		return
	if state in ["story", "reforge_slot", "reforge_element", "reforge_shape", "reforge_recipe", "reforge_confirm"]:
		draw_dungeon()
		draw_target.draw_rect(Rect2(0, 0, W, H), Color(0.025, 0.02, 0.04, 0.93))
		if state != "story":
			cute_button(sanctuary.BACK, "Back" if options84.english else "돌아가기", true)
		if state == "story":
			var accent = Color("e2e5ec")
			centered(68, story_title if story_title != "" else "심연의 기록", 34, accent)
			var art = STORY_ART.get(story_art_key, null)
			if art:
				draw_target.draw_texture_rect(art, Rect2(150, 104, 980, 298), false)
				draw_target.draw_rect(Rect2(150, 104, 980, 298), Color(0, 0, 0, 0.14))
				for i in range(2): draw_target.draw_texture_rect(GLOW_ART, Rect2(Vector2(150, 104) - Vector2(80, 80) + Vector2(i * 840, 0), Vector2(160, 160)), false, Color("e7d0a4", 0.08))
			panel(Rect2(110, 428, 1060, 205), Color("9a7bc6"))
			var yy = 468.0
			var body = str(story_pages[story_page]) if story_page < story_pages.size() else story_text
			var body_width: float = 640.0 if story_art_key == "boss" and not echo_record.get("spells", []).is_empty() else 980.0
			for line in wrap_ui(body, body_width, 23):
				label_fit(Vector2(150, yy), line, body_width, 23, Color("d9d0c3"))
				yy += 34
			if story_art_key == "boss" and not echo_record.get("spells", []).is_empty():
				var bx = 820.0
				var by = 448.0
				label_fit(Vector2(bx, by), "계승된 마법", 250, 18, Color("e6c57e"))
				by += 26.0
				for sp in echo_record.get("spells", []).slice(0, 4):
					label_fit(Vector2(bx, by), "• %s · %s · Lv.%d" % [ko(ELEMENTS[int(sp.element)]), ko(sp.shape), int(sp.power)], 300, 15, Color("c8bfd0"))
					by += 20.0
			centered(655, "%d / %d · SPACE / 클릭 다음 · ESC 스킵" % [story_page + 1, story_pages.size()], 18, Color("b7c0ce"))
		else:
			reforge_view.draw(self)
		return
	if state == "general_change":
		general_change.draw(self)
		return
	if state == "grimoire":
		draw_grimoire()
		return
	if state in ["title", "meta", "loadout", "archive", "dead", "win"]:
		draw_menu()
		return
	draw_offset83 = Vector2.ZERO
	if impact_pulse > 0.0 and options84.glow: draw_target.draw_rect(Rect2(0, 0, W, H), Color(0.85, 0.68, 0.4, impact_pulse * 0.055))
	if ultimate_notice > 0.0 and last_unlocked >= 0 and not room_clear and not boss_spawned:
		text_center_fit(Vector2(640, 112), "합성 가능 · " + ULT_NAMES[last_unlocked], 620, 21, Color("e7c985"))
	draw_target.draw_texture_rect(VIGNETTE_ART, Rect2(0, 0, W, H), false)
	if state in ["play", "awakening"]:
		draw_hud()
		signal_mail.hud(self)
		first_climb.draw(self)
		seal_prompt.draw(self)
		if levelup_fx > 0: LevelRise.banner(self)
		if arrival_fx > 0.0:
			draw_target.draw_rect(Rect2(0, 0, W, H), Color(Color("0a0814"), arrival_fx * 1.8))

		return
	draw_target.draw_rect(Rect2(0, 0, W, H), Color(0.025, 0.019, 0.04, 0.73))
	match state:
		"title", "meta", "loadout", "dead", "win":
			draw_menu()
		"upgrade":
			var simple: = not guardian_reward_pending and not upgrade_detail
			var meter: = guidebook.level_recipe(self) if simple else -1
			var plan: = guidebook.goal(self, spells) if not simple and run_slot_cap == 4 and not guardian_reward_pending and ultimate_kind(spells) < 0 else -1
			if guardian_reward_pending:
				centered(104, "수호자 격파 · 인장 선택", 36, Color("fae9ff"))
				centered(150, BRANCH_GUARDIANS[stage - 1].name + "의 보상", 20, Color("83d9bc"))
			else:
				LevelRise.heading(self, 68 if plan >= 0 or meter >= 0 else 130)
				CombatHUD.card_experience(self)
				if not chain_pick.is_empty(): draw_chain_pick()
				cute_button(UPGRADE_DETAIL, ("간단히" if upgrade_detail else "자세히") + ("" if touch.enabled else "   Tab"))
				if plan >= 0: guidebook.banner(self, plan)
				elif meter >= 0: guidebook.level_meter(self, meter)
			for i in range(choices.size()):
				var r = card_rect(i)
				var c = choices[i]
				var target = int(c.get("slot", -1))
				var category: String = ko(c.kind)
				var slot_number: int = target + 1
				var accent = COLORS[int(c.value)] if c.kind == "unlock" else (Color("bda879") if target < 0 else COLORS[int(spells[target].element)])
				if c.kind == "unlock":
					slot_number = spells.size() + 1
					category = "새 마법 · " + ko(c.shape)
				elif target >= 0:
					var spell: Dictionary = spells[target]
					category = "%s · %s · Lv.%d" % [ko(ELEMENTS[int(spell.element)]), ko(spell.shape), int(spell.power)]
				if c.has("color"):
					accent = Color(c.color)
					category = "수호자의 인장" if guardian_reward_pending else ("위험 보상" if c.kind in ["threat", "horde"] else "성장 보상")
				var upgrade_level: = run_upgrade_level(c.kind)
				if upgrade_level >= 0:
					category = "새 공용 강화  ·  %d번째 칸" % (general_slots.size() + 1) if upgrade_level == 0 else "공용 강화  ·  Lv.%d → %d" % [upgrade_level, upgrade_level + 1]
					if upgrade_level + 1 == RUN_UPGRADE_CAP: category += "  MAX"
				if simple:
					var brief_skill: Dictionary = {}
					if target >= 0: brief_skill = spells[target]
					elif c.kind == "unlock": brief_skill = {"element": c.value, "shape": c.shape}
					var caption: = "새 공용 강화" if upgrade_level == 0 else "공용  Lv.%d → %d" % [upgrade_level, upgrade_level + 1]
					if not brief_skill.is_empty():
						caption = "%d번  %s %s" % [slot_number, ko(ELEMENTS[brief_skill.element]), ko(brief_skill.shape)]
					var brief_title: = ko(c.name)
					if c.kind == "unlock":
						caption = ("Slot %d · New spell" if options84.english else "%d번 · 새 마법") % slot_number
						brief_title = ko(ELEMENTS[c.value]) + " " + ko(c.shape)
					var next: int = evolution.preview(brief_skill, c) if target >= 0 else 0
					var ready: = preview_ultimate(c) if run_slot_cap == 4 and ultimate_kind(spells) < 0 else -1
					var brief_text: = combat_notes.brief(self, c)
					draw_card(r, i, caption, brief_title, brief_text, accent, true, 0, "", "", -1 if c.kind == "unlock" else upgrade_icon(c), upgrade_atlas(c), brief_skill, next)
					guidebook.draw_compact_hint(self, r, guidebook.compact_hint(self, c, ready))
					if held_choice == i and rerolls > 0:
						text_center_fit(Vector2(r.end.x - 39, r.position.y + 37), "보관", 55, 15, MOON_GOLD)
					continue
				var description: = combat_notes.preview(self, c)
				if c.kind == "geometry" and target >= 0 and spells[target].power < SPELL_POWER_CAP:
					description = description.replace("숙련도 +1", "마법 Lv. +1")
				var spell_icon: Dictionary = {}
				if c.kind == "unlock":
					spell_icon = {"element": c.value, "shape": c.shape}
					description = ("Lv.%d" % (1 + rank46(23))) + "\n" + atelier.trait_line(self, c.value, c.shape).replace(" · ", "  ")
				elif target >= 0:
					spell_icon = spells[target]
				var card_title: String = ko(c.name)
				var preview_power: = evolution.preview(spell_icon, c) if target >= 0 else 0
				var evolves: = preview_power == SPELL_POWER_CAP
				if evolves:
					var el: = int(spell_icon.element)
					category = "%s · %s · Lv.%d → %d" % [ko(ELEMENTS[el]), card_title, spell_icon.power, SPELL_POWER_CAP]
					card_title = bloom.NAMES[el]
					description = bloom.summary(self, el) + "\n" + description
				elif preview_power > 0:
					category = "%s · %s · Lv.%d → %d" % [ko(ELEMENTS[spell_icon.element]), ko(spell_icon.shape), spell_icon.power, preview_power]
				elif c.kind in ["geometry", "power"] and spell_icon.power < SPELL_POWER_CAP:
					var gain: int = c.value if c.kind == "power" else 1
					category += " → %d" % mini(SPELL_POWER_CAP, spell_icon.power + gain)
				elif not spell_icon.is_empty() and (upgrade_focus == i or upgrade_focus < 0 and r.has_point(ui_cursor.position)):
					var form: = ATTACK_TYPES.find(spell_icon.shape)
					if form >= 0:
						var el: = int(spell_icon.element)
						var tip: String = atelier.CONDITIONS[el][form] + " · 피해 +15%"
						text_center_fit(Vector2(r.get_center().x, 695), tip, 304, 14, MOON_BLUE)
				draw_card(r, i, category, card_title, description, accent, true, slot_number, "", "조건 부족",
					-1 if c.kind == "unlock" else upgrade_icon(c), upgrade_atlas(c), spell_icon, preview_power)
				if preview_power > 0:
					var badge: = Rect2(r.end.x - 72, r.position.y + 16, 58, 27)
					cute_panel(badge, MOON_GOLD if evolves else Color("262446"), MOON_GOLD if evolves else accent, 13, 1)
					text_center_fit(badge.get_center() + Vector2(0, 5), "개화" if evolves else "진화", 52, 14, Color("38213d") if evolves else MOON_TEXT)
				if upgrade_level >= 0:
					var start: = r.get_center().x - 79
					for n in range(RUN_UPGRADE_CAP):
						var tint: Color = MOON_GOLD if n == upgrade_level else accent if n < upgrade_level else Color("505073")
						cute_panel(Rect2(start + 16 * n, r.position.y + 43, 13, 6), tint, Color.TRANSPARENT, 3, 0)
				if held_choice == i and rerolls > 0:
					cute_panel(Rect2(r.position + Vector2(8, 8), Vector2(54, 25)), Color("5b4169"), Color("e6bad9"), 10, 1)
					label_fit(r.position + Vector2(17, 26), "보관", 40, 13, Color("ffe5cf"))
				if plan >= 0: guidebook.badge(self, r, plan, c, preview_ultimate(c))
			if not touch.enabled and upgrade_focus >= 0 and upgrade_focus < choices.size():
				draw_choice_key(card_rect(upgrade_focus))
			if not guardian_reward_pending:
				if not reroll_notice.is_empty(): centered(665, reroll_notice, 15, MOON_GOLD)
				elif rerolls > 0:
					var hold_key: = "길게 누르기" if touch.enabled else "F" if keyboard.active else "우클릭 / F"
					var hint: = hold_key + ("   보관 해제" if held_choice >= 0 else "   한 장 보관")
					if options84.english:
						hint = ("Hold" if touch.enabled else "F" if keyboard.active else "Right-click / F") + (" to release" if held_choice >= 0 else " to keep a card")
					centered(669, hint, 17, Color("ccd3e9"))
				if rerolls > 0: cute_button(UPGRADE_REROLL, reroll_prefix() + "새로고침  %d회" % rerolls)

		"service":
			if is_shop_service():
				draw_shop()
				return
			centered(160, GIMMICK83[stage] if special_offer83 else (ko(services[pending_door]) if pending_door >= 0 and pending_door < services.size() else "운명의 선택"), 38, Color("e2e5ec"))
			var info: = "보유 골드 %d" % gold
			if special_offer83:
				info = "정수 %d · R로 적탄 흡수 · 한 발당 보호막 +3 · 총 5발" % essence83 if stage == 2 else "추가 시전 2회 · 다음 R 두 번은 분신이 모든 주문 복제"
			centered(216, info + "  ·  ESC 나가기", 20, Color("e2e5ec"))
			for i in range(offer.size()):
				var r = card_rect(i)
				var item: Dictionary = offer[i]
				var cost: = int(item.get("essence83", 0))
				var price: = "%d 골드" % item.cost
				var tint: = Color("d7b675")
				var icon: = -1
				if special_offer83:
					price = "정수 %d" % cost if stage == 2 else "무료"
					var key: String = {"book_power": "blast", "book_haste": "haste", "book_life": "study", "blood_heal": "leech", "blood_max": "guard", "blood_power": "power", "device_voucher": "mastery"}[item.id]
					icon = UPGRADE_ICON_KEYS.find(key)
					tint = Color(["ffab99", "93e6df", "d5b6ff"][i])
				draw_card(r, i, price, item.name, item.desc, tint, gold >= item.cost and essence83 >= cost, 0, "", "조건 부족", icon)
		"pause":
			draw_pause84()
		"stats84":
			draw_stats()
		"quit84":
			draw_pause84()
			draw_target.draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.01, 0.02, 0.88))
			MoonUI.page(self, Rect2(280, 210, 720, 300), Color("ffaf96"))
			centered(270, "게임을 종료하시겠습니까?", 32, Color("e2e5ec"))
			var info: = "현재 회차의 진행 및 미정산 보상은 사라집니다."
			if can_retire(): info = "Save this moment and quit" if options84.english else "지금 위치를 저장하고 종료해요"
			if climb_save.failed: info = "Save failed" if options84.english else "저장 실패 · 다시 시도해 주세요"
			centered(325, info, 19)
			cute_button(ABANDON_YES82, "게임 종료", false, true, "Enter", true)
			cute_button(ABANDON_NO82, "취소", false, true, "Esc")
		"abandon82":
			draw_pause84()
			draw_target.draw_rect(Rect2(0, 0, W, H), Color(0.01, 0.01, 0.02, 0.88))
			if can_retire():
				MoonUI.page(self, Rect2(280, 210, 720, 300))
				centered(265, "여기서 등반을 마칠까?", 29, MOON_TEXT)
				var score: = current_score()
				var payout: = run_rewards(score)
				centered(304, "%d층   ·   %d점   ·   정산 후에는 이어할 수 없어" % [tower_floor(), score], 17, MOON_GOLD)
				for i in range(3):
					draw_currency_value(Rect2(400 + 160 * i, 322, 160, 56), [Currency.SHARD, Currency.CORE, Currency.SEAL][i], "+%d" % payout[i], 22)
				cute_button(ABANDON_YES82, "보상 받고 마치기", true, true, "Enter")
				cute_button(ABANDON_NO82, "취소", false, true, "Esc")
			else:
				MoonUI.page(self, Rect2(280, 210, 720, 300), Color("ffaf96"))
				centered(270, "이번 여정을 포기하시겠습니까?", 32, Color("e2e5ec"))
				centered(316, "현재 회차는 종료되며 미정산 보상과 진행은 사라집니다.", 19)
				centered(350, "기존 영구 강화와 이미 저장된 기록은 유지됩니다.", 17, Color("a7b0bf"))
				cute_button(ABANDON_YES82, "포기하고 돌아가기", false, true, "Enter", true)
				cute_button(ABANDON_NO82, "취소", false, true, "Esc")

func panel(r: Rect2, accent: Color):
	frame94(r, accent, false, 0.96)

func frame94(r: Rect2, accent: Color, selected: bool, opacity: float):
	var edge: = accent.lightened(0.22) if selected else Color("51456d").lerp(accent, 0.38)
	var fill: = Color("44355f") if selected else Color("211b39")
	cute_panel(r, Color(fill, opacity), edge)

func draw_skill_icon(center: Vector2, element: int, shape: String, size: float, tint: Color = Color.WHITE):
	var row: = SKILL_ICON_SHAPES.find(shape)
	if row < 0: row = 3
	var source: = Rect2(clampi(element, 0, 3) * 96, row * 96, 96, 96)
	var bounds: = Rect2((center - Vector2.ONE * size * 0.5).round(), Vector2.ONE * size)
	if element >= 4:
		draw_target.draw_texture_rect_region(preload("res://art/reboot100/celestial-icons.png"), bounds, Rect2((element - 4) * 96, row * 96, 96, 96), tint)
	else:
		draw_target.draw_texture_rect_region(SKILL_PIXEL_ICONS, bounds, source, tint)

func text_center_at(p: Vector2, value: String, size: int, color: Color):
	text_center_fit(p, value, 1000, size, color)

func meter(r: Rect2, ratio: float, c: Color):
	draw_target.draw_rect(r.grow(2), Color("74614c"))
	draw_target.draw_rect(r.grow(1), Color("17121d"))
	draw_target.draw_rect(r, Color("30303b"))
	var fill87: float = r.size.x * clampf(ratio, 0.0, 1.0)
	if fill87 > 0.0:
		draw_target.draw_rect(Rect2(r.position, Vector2(fill87, r.size.y)), c)
		if r.size.y >= 5.0: draw_target.draw_rect(Rect2(r.position, Vector2(fill87, 1.0)), c.lightened(0.18))

func pixel_hud_panel(bounds: Rect2, tint: Color, active: bool, opacity: float):
	cute_panel(bounds, Color(MoonUI.INK, opacity), tint.lerp(MOON_GOLD, 0.32) if active else Color("86709e"), 12, 1)

func draw_hud_resource(bounds: Rect2, ratio: float, fill: Color):
	cute_panel(bounds, Color("382e50"), Color.TRANSPARENT, 5, 0)
	var width: = bounds.size.x * clampf(ratio, 0.0, 1.0)
	if width >= 1.0:
		cute_panel(Rect2(bounds.position, Vector2(width, bounds.size.y)), fill, Color.TRANSPARENT, 5, 0)
		if width > 10 and bounds.size.y >= 7:
			draw_target.draw_line(bounds.position + Vector2(4, 2), bounds.position + Vector2(width - 4, 2), Color(Color.WHITE, 0.28), 1)

func draw_ultimate_shrine_hint():
	var offset: = Vector2(0, -285) if touch.enabled else Vector2.ZERO
	var equipped: = ultimate_kind(spells)
	var recipe_id: int = tracked_recipe if tracked_recipe >= 0 else (equipped if equipped >= 0 else guidebook.goal(self, spells))
	var info: = fusion_progress(recipe_id, spells, mastery(spells))
	var bounds: = Rect2(Vector2(20, 553) + offset, Vector2(344, 75))
	pixel_hud_panel(bounds, Color("d7b3fa"), true, 0.94)
	draw_fusion_icon(offset + Vector2(58, 590), recipe_id, 47)
	label_fit(offset + Vector2(95, 584), ULT_NAMES[recipe_id], 250, 20, Color("fff0dd"))
	var guide: = ("장착 중" if touch.enabled else "SPACE · 발동") if equipped == recipe_id else "합성 가능"
	if info.slots > 0: guide = guidebook.next_step(self, recipe_id)
	elif info.levels > 0: guide = "숙련도 " + str(info.levels) + " 부족"
	label_fit(offset + Vector2(95, 611), guide, 252, 16, Color("bcdcca") if equipped >= 0 else Color("e7c696"))

var minimap_outline_key: = Vector2i(-1, -1)
var minimap_floor_strips: Array[Rect2] = []

func arena_floor_strips() -> Array[Rect2]:
	var key: = Vector2i(stage, 42 + districts.k if districts.k >= 0 else 12 + dream.index if dream.index >= 0 else 2 + island_region if island_region >= 0 else int(is_intro_cellblock()))
	if key == minimap_outline_key: return minimap_floor_strips
	minimap_outline_key = key
	minimap_floor_strips.clear()
	var grid: = room_grid()
	for y in range(grid.position.y, grid.end.y):
		var start: = grid.position.x
		for x in range(grid.position.x, grid.end.x + 1):
			if x < grid.end.x and floor_cell(x, y): continue
			if start < x:
				minimap_floor_strips.append(Rect2(Vector2(start - grid.position.x, y - grid.position.y) / Vector2(grid.size), Vector2(x - start, 1) / Vector2(grid.size)))
			start = x + 1
	return minimap_floor_strips

const FIELD_MAP: = Rect2(80, 155, 780, 468)
const FIELD_CLOSE: = Rect2(1030, 24, 210, 48)
const FIELD_MINI: = Rect2(1122, 128, 145, 86)
var destination: = Vector2.INF
var destination_name: = ""

func field_bounds() -> Rect2:
	return INTRO_ROOM_BOUNDS if is_intro_cellblock() else WIDE_ARENA

func map_point(world: Vector2, box: Rect2) -> Vector2:
	var bounds: = field_bounds()
	return box.position + (world - bounds.position) / bounds.size * box.size

func field_places() -> Array:
	var places: = []
	for i in range(services.size()):
		var kind: String = services[i]
		if kind.is_empty(): continue
		var title: String = {"Cache": REGION_CACHES[stage][0], "Spring": "회복 샘", "Challenge": "도전 제단", "Reforge": "금단의 재구성"}.get(kind, ko(kind))
		if kind == "Event": title = map_event().name
		places.append([SERVICE_POINTS[i], title, kind])
	if replay_id < 0: places.append([ULT_SHRINE_POSITION, "합성 제단", "Shrine"])
	if has_region_device() and not gimmick_used83: places.append([gimmick_position83(), device_name(), "Device"])
	if exit_open: places.append([exit_position, "분신 성소" if portal_guide.vault(self) else ("계단" if portal_guide.stairs(self) else "다음 층 포탈"), "Portal"])
	return places

func field_row(i: int) -> Rect2:
	return Rect2(902, 155 + i * 48, 290, 42)

func choose_destination(point: Vector2, title: String):
	destination = point if on_floor(point) else nearest_player_floor(point)
	destination_name = title
	state = "play"

func mark_map_at(point: Vector2):
	var bounds: = field_bounds()
	choose_destination(bounds.position + (point - FIELD_MAP.position) / FIELD_MAP.size * bounds.size, "내 표식")

func field_input(event) -> bool:
	if state == "play" and endless_mode:
		var open_key: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M
		var open_click: bool = event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and FIELD_MINI.has_point(make_input_local(event).position)
		if open_key or open_click:
			state = "field_map"
			return true
	if state != "field_map": return false
	if event is InputEventKey and event.pressed and event.keycode in [KEY_ESCAPE, KEY_M]:
		state = "play"
	elif event is InputEventMouseButton and event.pressed:
		var p: Vector2 = make_input_local(event).position
		if event.button_index == MOUSE_BUTTON_RIGHT: destination = Vector2.INF
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if treats.mark_bar(self, p): return true
			if FIELD_CLOSE.has_point(p):
				state = "play"
				return true
			var places: = field_places()
			for i in range(places.size()):
				if field_row(i).has_point(p) or map_point(places[i][0], FIELD_MAP).distance_to(p) < (22 if touch.enabled else 15):
					choose_destination(places[i][0], places[i][1])
					return true
			if treats.mark(self, p): return true
			if FIELD_MAP.has_point(p):
				mark_map_at(p)
	return true

func draw_field_symbol(kind: String, box: Rect2):
	if kind == "Device" and island_region >= 0:
		helper.badge(self, helper.region(self), box.get_center(), box.size.y * 0.8)
	else: props.symbol(self, kind, box)

func spring_preview() -> String:
	if no_heal: return "Cleanse · Freeze 2s" if options84.english else "정화 · 주변 빙결 2초"
	var amount: = clampf(max_hp - hp, 0, 30)
	var shield: = (30 - amount) * 0.5
	return ("HP +%s · Ward +%s · Ice 2s" if options84.english else "체력 +%s · 보호막 +%s · 빙결 2초") % [combat_notes.number(amount), combat_notes.number(shield)]

func projected_xp(amount: int) -> int:
	return floori(reward_total(xp_fraction, amount * xp_gain_multiplier()))

func cache_preview() -> String:
	var cash: = "%d G · " % projected_gold(12)
	match stage:
		0: return cash + ("Shield +12" if options84.english else "보호막 +12")
		1: return cash + "XP +%d" % projected_xp(10)
		2:
			var amount: = 0.0 if no_heal else clampf(max_hp - hp, 0, 12)
			return cash + ("Cleanse · HP +%s" if options84.english else "정화 · 체력 +%s") % str(snappedf(amount, 0.1))
		3: return cash + ("Ultimate −10s" if options84.english else "궁극기 대기 −10초")
	return cash + ("Clone ready" if options84.english else "분신 완충")

func event_preview() -> String:
	var event: = map_event()
	var line: = "Foes %d · " % event.count if options84.english else "%d마리 · " % event.count
	if event.has("gold"): return line + "%d G" % projected_gold(event.gold)
	if event.has("xp"): return line + "XP +%d" % projected_xp(event.xp)
	if event.has("charge"): return line + ("Burst ×2" if options84.english else "연속 방출 ×2")
	if event.has("reroll"): return line + free_roll_label()
	if event.has("cooldown"): return line + ("Ultimate −15s" if options84.english else "궁극기 대기 −15초")
	return line + ("Shield +25" if options84.english else "보호막 +25")

func place_reward_hint(kind: String) -> String:
	if active_encounter_index >= 0 and services[active_encounter_index] == kind:
		var wave: = "%d/2 · " % challenge_wave if challenge_wave else ""
		return wave + ("%d left" if options84.english else "%d마리 남음") % event_remaining
	match kind:
		"Shop": return "무료 교체권 %d장" % altar.vouchers if altar.vouchers else ("%d G · Reroll %d G" if options84.english else "%d G · 새로고침 %d G") % [gold, shop_reroll_cost()]
		"Challenge": return "Recharge · 12s for burst ×2" if options84.english else "1차 완충 · 2차 12초 내 방출 ×2"
		"Event": return event_preview()
		"Spring": return spring_preview()
		"Reforge": return ("Swap spell · %d G" if options84.english else "주문 교체 · %d G") % reforge_price()
		"Cache": return cache_preview()
		"Shrine":
			if ultimate_kind(spells) >= 0: return ULT_NAMES[ultimate_kind(spells)] + " 장착 중"
			var unlocked: = available_ults(spells)
			return ULT_NAMES[unlocked[0]] + " 합성 가능" if not unlocked.is_empty() else guidebook.next_step(self, guidebook.goal(self, spells))
		"Device": return device_action().trim_prefix("E · ")
		"Portal": return "바닥 전리품 %d개 소멸" % gems.size() if not gems.is_empty() else "전리품 수집 완료"
	return ""

func draw_field_map():
	draw_menu_backdrop()
	MoonUI.heading(self, 64, "%d층 · %s" % [tower_floor(), district_name()], 32)
	cute_panel(FIELD_MAP.grow(6), Color("211a32"), Color("826889"), 18, 2)
	for strip in arena_floor_strips():
		draw_rect(Rect2(FIELD_MAP.position + strip.position * FIELD_MAP.size, strip.size * FIELD_MAP.size), Color("473a58"))
	for i in range(1, 10):
		var x: = FIELD_MAP.position.x + FIELD_MAP.size.x * i / 10
		draw_line(Vector2(x, FIELD_MAP.position.y), Vector2(x, FIELD_MAP.end.y), Color("614c661f"))
	for i in range(1, 6):
		var y: = FIELD_MAP.position.y + FIELD_MAP.size.y * i / 6
		draw_line(Vector2(FIELD_MAP.position.x, y), Vector2(FIELD_MAP.end.x, y), Color("614c661f"))
	var view_origin: = - dungeon_view.position / dungeon_view.scale.x - dungeon_camera_offset()
	var camera_box: = Rect2(map_point(view_origin, FIELD_MAP), Vector2(W, H) / dungeon_view.scale.x / field_bounds().size * FIELD_MAP.size).intersection(FIELD_MAP)
	if camera_box.has_area(): draw_rect(camera_box, Color("bea6cd70"), false, 1.5)
	for e in enemies:
		var point: = map_point(e.p, FIELD_MAP)
		if e.hp <= 0: continue
		if e.boss: compass.diamond(self, point, 14, Color("ffdda0"))
		if e.get("map_event", false): draw_circle(point, 7, Color("edc87f"), false, 2)
		draw_circle(point, 9 if e.boss else (5 if e.elite else 2), Color("ff726e") if e.boss else (Color("ffaa79") if e.elite else Color("997792")))
	treats.draw_map(self)
	var magnets: = 0
	var loose_gold: = 0
	var loose_xp: = 0
	for drop in gems:
		if drop.kind == "magnet":
			magnets += 1
			var point: = map_point(drop.p, FIELD_MAP)
			draw_texture_rect_region(UPGRADE_PIXEL_ICONS, Rect2(point - Vector2(11, 11), Vector2(22, 22)), icon_cell(UPGRADE_ICON_KEYS.find("magnet")))
		elif drop.kind == "loot": loose_gold += int(drop.value)
		else: loose_xp += int(drop.value)
	var places: = field_places()
	for i in range(places.size()):
		var place: Array = places[i]
		var row: = field_row(i)
		var pin: = map_point(place[0], FIELD_MAP)
		var hover: = row.has_point(ui_cursor.position) or pin.distance_to(ui_cursor.position) < (22 if touch.enabled else 15)
		var marked: bool = destination.is_finite() and destination_name == place[1] and destination.distance_to(place[0]) < 52
		cute_panel(row, Color("584465") if hover else Color("33283f"), MOON_GOLD if marked else Color("92749c"), 14, 2 if marked else 1)
		draw_field_symbol(place[2], Rect2(row.position + Vector2(5, 1), Vector2(40, 40)))
		draw_field_symbol(place[2], Rect2(pin - Vector2(15, 17), Vector2(30, 30)))
		var detail: = place_reward_hint(place[2])
		label_fit(row.position + Vector2(54, 27 if detail.is_empty() else 18), place[1], 165, 17, Color("fff0df"))
		if not detail.is_empty(): label_fit(row.position + Vector2(54, 35), detail, 228, 15 if touch.enabled else 14, MOON_BLUE)
		text_center_fit(row.position + Vector2(255, 18), "%d m" % ceili(player.distance_to(place[0]) / 40), 56, 14, MOON_GOLD)
		if hover:
			draw_dashed_line(map_point(player, FIELD_MAP), pin, Color("ffe5b87f"), 2, 6)
			draw_arc(pin, 17, 0, TAU, 24, Color("ffe5b8"), 2)
	var origin: = map_point(player, FIELD_MAP)
	if double_active:
		var ghost: = map_point(double_position, FIELD_MAP)
		draw_dashed_line(origin, ghost, Color("b3adf0"), 1.5, 7)
		draw_circle(ghost, 7, Color("b4b5ff"), false, 2)
	if destination.is_finite():
		var pin: = map_point(destination, FIELD_MAP)
		draw_dashed_line(origin, pin, Color("e6c991"), 2, 7)
		draw_circle(pin, 7, Color("ffe098"), false, 2)
	draw_circle(origin, 7, Color("21192a"))
	draw_circle(origin, 5, Color("99ffda"))
	centered(115, ("Loot   %d G   ·   %d XP" if options84.english else "바닥 전리품   %d G   ·   %d XP") % [loose_gold, loose_xp] + ("   ·   %s ×%d" % ["Magnet" if options84.english else "자석", magnets] if magnets else ""), 19, Color("e9d5ab"))
	if not treats.items.is_empty(): treats.bar(self)
	var controls: = "클릭 · 목적지 표시     우클릭 · 표식 지우기"
	if keyboard.active:
		controls = "Space  Mark     F  Free aim     Del  Clear" if options84.english else "Space  목적지 표시     F  직접 지정     Del  지우기"
		if keyboard.pin.is_finite():
			controls = "Arrows  Move     Space  Mark     Esc  List" if options84.english else "방향키  이동     Space  표식 놓기     Esc  목록"
	text_center_fit(Vector2(470, 704 if not treats.items.is_empty() else 660), controls, 640, 16, Color("dccbe3"))
	cute_button(FIELD_CLOSE, "전투 복귀" if touch.enabled else "전투 복귀 · M")

func icon_cell(index: int) -> Rect2:
	return Rect2(index % 5 * 72, floori(index / 5.0) * 72, 72, 72)

func draw_arena_minimap():
	var box: = FIELD_MINI
	pixel_hud_panel(box, Color("a993c3"), false, 0.68)
	var map: = box.grow(-9.0)
	for strip in arena_floor_strips():
		draw_target.draw_rect(Rect2(map.position + strip.position * map.size, strip.size * map.size), Color(CAMPAIGN_REGION_COLOR[stage], 0.17))
	var arena: Rect2 = INTRO_ROOM_BOUNDS if is_intro_cellblock() else WIDE_ARENA
	var map_scale: = map.size / arena.size
	var view_size: = Vector2(W, H) / dungeon_view.scale.x * map_scale
	var current: Vector2 = map.position + (player - arena.position) * map_scale
	if has_region_device() and not gimmick_used83:
		var device_pin: Vector2 = map.position + (gimmick_position83() - arena.position) * map_scale
		draw_target.draw_rect(Rect2(device_pin.round() - Vector2(3, 3), Vector2(7, 7)), CAMPAIGN_REGION_COLOR[stage], false, 2.0)
	var visible_origin: = - dungeon_view.position / dungeon_view.scale.x - dungeon_camera_offset()
	var view: = Rect2(map.position + (visible_origin - arena.position) * map_scale, view_size).intersection(map)
	draw_target.draw_rect(view, Color("665682"), false, 1.0)
	for index in range(services.size()):
		if services[index].is_empty(): continue
		var point: Vector2 = map.position + (SERVICE_POINTS[index] - arena.position) * map_scale
		if services[index] == "Challenge":
			var marker: = point.round()
			draw_target.draw_colored_polygon(PackedVector2Array([marker + Vector2.UP * 4.0, marker + Vector2.RIGHT * 4.0, marker + Vector2.DOWN * 4.0, marker + Vector2.LEFT * 4.0]), Color("f1a281"))
		else:
			draw_target.draw_rect(Rect2(point.round() - Vector2(2, 2), Vector2(5, 5)), Color(props.INK[services[index]]))
	if replay_id < 0:
		var shrine: = map.position + (ULT_SHRINE_POSITION - arena.position) * map_scale
		if not seal_locked and guidebook.guiding(self) and guidebook.ready_recipe(self) >= 0:
			draw_target.draw_circle(shrine, 7, Color("19152f"))
			draw_target.draw_circle(shrine, 5, MOON_GOLD)
		else:
			draw_target.draw_rect(Rect2(shrine.round() - Vector2(2, 2), Vector2(5, 5)), Color("e4aaff"))
	if not seal_locked and options84.hints:
		for item in treats.items:
			var dot: = map_point(item.p, map).round()
			draw_target.draw_circle(dot, 4, Color("17152d"))
			draw_target.draw_circle(dot, 2.5, Color(treats.TINT[item.kind]))
	for foe in enemies:
		if foe.hp <= 0: continue
		if foe.get("elite", false) and not foe.boss:
			compass.diamond(self, map_point(foe.p, map).round(), 3, Color("ffaa79"))
		if foe.boss:
			var boss_point: Vector2 = map.position + (foe.p - arena.position) * map_scale
			compass.diamond(self, boss_point.round(), 7, compass.INK)
			compass.diamond(self, boss_point.round(), 5, compass.COLORS[0])
	compass.minimap(self, map)
	if exit_open:
		var pin: = (map.position + (exit_position - arena.position) * map_scale).round()
		draw_target.draw_circle(pin, 6.0, Color("9bf6c5"), false, 2.0)
	var ghost: = swap_path.view_point(self)
	if ghost.is_finite():
		var tint: = swap_path.tint(self) if swap_path.aiming or swap_path.danger else Color("b6a7ff")
		draw_target.draw_circle(map_point(ghost, map), 4, tint, false, 2)
	draw_target.draw_rect(Rect2(current.round() - Vector2(2, 2), Vector2(5, 5)), Color.WHITE)

	if endless_mode:
		if destination.is_finite():
			var pin: = map_point(destination, map)
			draw_target.draw_line(current, pin, Color("edd397"), 1.5)
			draw_target.draw_circle(pin, 4, Color("ffdb92"), false, 2)
			text_center_fit(Vector2(1178, 256), "%s · %d m" % [destination_name, ceili(player.distance_to(destination) / 40)], 180, 13, Color("ffdda0"))
		elif FIELD_MINI.has_point(ui_cursor.position):
			draw_hover_rim(box, 14)
			text_center_fit(Vector2(1178, 256), "M · 전장 지도", 164, 14, Color("eee1f2"))

func draw_general_slots(compact: bool):
	var hovered: = -1
	var visible_slots: = general_slots.size() if compact else GENERAL_SLOT_CAP
	for index in range(visible_slots):
		var center: = CombatHUD.general_center(index, visible_slots) if compact else Vector2(640 + (index - 2) * 48, 188)
		var size: = Vector2(22, 36) if compact else Vector2(44, 54)
		var box: = Rect2(center - size * 0.5, size)
		if index >= general_slots.size():
			cute_panel(box, Color("241c32e6"), Color("725e83"), 10, 1)
			text_center_fit(center + Vector2(0, 5), "+", size.x, 15, Color("ac93b9"))
			continue
		var card: = general_slots[index]
		var rank: = run_upgrade_level(card.kind)
		var tint: = Color(card.color)
		var border: = Color("ffe098") if rank == RUN_UPGRADE_CAP else tint
		cute_panel(box, Color("21182f").lerp(tint, 0.12), border, 10, 1)
		var side: = 21 if compact else 34
		var icon: = Rect2(center - Vector2(side * 0.5, side * 0.5 + 6), Vector2(side, side))
		draw_target.draw_texture_rect_region(upgrade_atlas(card), icon, icon_cell(upgrade_icon(card)))
		text_center_fit(center + Vector2(0, 14 if compact else 22), str(rank), size.x, 11 if compact else 14, border.lightened(0.25))
		if compact: evolution_reward.highlight(self, box, card.kind)
		if box.has_point(ui_cursor.position):
			hovered = index
			draw_hover_rim(box, 10)
	if hovered >= 0:
		var card: = general_slots[hovered]
		var tip: = Rect2(650, 541, 303, 65) if compact else Rect2(488, 86, 304, 65)
		pixel_hud_panel(tip, Color(card.color), true, 1.0)
		text_center_fit(tip.get_center() + Vector2(0, -6), "%s   Lv.%d / %d" % [card.name, run_upgrade_level(card.kind), RUN_UPGRADE_CAP], 284, 16, Color(card.color))
		text_center_fit(tip.get_center() + Vector2(0, 17), "레벨당  " + card.desc.get_slice("\n", 0), 284, 13, Color("fff5ee"))

const HUD_MAGIC: = Rect2(744, 651, 115, 59)
const HUD_SWAP: = Rect2(870, 651, 142, 59)
const HUD_RECIPE: = Rect2(1052, 269, 216, 55)
const HUD_READY: = Color("8ff4d8")
const HUD_WAIT: = Color("bebedc")

func open_magic_book():
	grimoire_return = state
	grimoire_at_shrine = state == "play" and near_ultimate_shrine()
	recipe_filter = -1
	reaction_page = false
	ready_recipes_only = false
	guidebook.show_all = false
	state = "grimoire"

func combat_ultimate() -> int:
	if first_climb.borrowed(self): return chest_ult
	if ult_fx > 0 and ult_last >= 0: return ult_last
	return ultimate_kind(spells)

func press_magic():
	if ult_fx > 0: return
	if combat_ultimate() < 0: open_magic_book()
	else: use_ultimate()

func tracker_at(point: Vector2) -> bool:
	return tracked_recipe >= 0 and HUD_RECIPE.has_point(point) and not seal_locked and not boss_link.in_focus(self) and not near_ultimate_shrine() and guidebook.ready_recipe(self) < 0

func combat_click(point: Vector2, _shift: bool) -> bool:
	if state != "play": return false
	if tracker_at(point):
		open_magic_book()
	elif HUD_MAGIC.has_point(point):
		press_magic()
	else: return false
	return true

func cooldown_label(seconds: float) -> String:
	var suffix: = "s" if options84.english else "초"
	if seconds < 3: return "%.1f" % (ceilf(seconds * 10) / 10) + suffix
	return str(ceili(seconds)) + suffix

func ultimate_status(id: int, targets: int) -> String:
	if ult_fx > 0: return "Casting" if options84.english else "발동 중"
	if ult_cooldown > 0: return cooldown_label(ult_cooldown)
	if room_clear: return "Clear" if options84.english else "완료"
	if targets == 0: return ("Ready" if options84.english else "준비") if id == 15 else ("No target" if options84.english else "대상 없음")
	return ("%d foes" if options84.english else "적 %d명") % targets

func draw_hud():
	compass.refresh(self)
	feedback.draw_loss(self)
	seal_prompt.refresh(self)
	cues.draw(self)
	if endless_mode:
		rhythm.hud(self)
		rhythm.charge_badge(self)
	swap_path.hud(self)
	if endless_mode and replay_id < 0 and not room_clear: tower_echo.hud(self)
	inheritance.hud(self)
	if state == "play":
		if compass.goals.is_empty() and (double_active or swap_path.aiming): compass.track_double(self)
		if not compass.pins.is_empty(): compass.draw(self)
	if endless_mode and collection.goals.has(meta.climb_pin):
		var goal: Dictionary = collection.goals[meta.climb_pin]
		var stamp_box: = Rect2(127, 92, 218, 27)
		pixel_hud_panel(stamp_box, Color("c2a6d8"), false, 0.9)
		text_center_fit(stamp_box.get_center() + Vector2(0, 4), "%s   %d/%d" % [goal.get("tracking", goal.title), collection.counts.get(meta.climb_pin, 0), goal.target], 204, 13, Color("eedaf3"))
	if boss_spawned:
		draw_boss_hud()
		seal_pressure.draw_attempts(self)
	var effects: = []
	if recovery_pressure: effects.append(["재생·흡혈 ↓", Color("ffbd92")])
	if revives > 0: effects.append(["부활 ×%d" % revives, Color("ffd49b")])
	for item in [["화상", status_burn, 0], ["둔화", status_slow, 1], ["중독", status_poison, 3]]:
		if item[1] > 0: effects.append(["%s %d초" % [item[0], ceili(item[1])], COLORS[item[2]]])
	var goal_hud: Dictionary = clone_stats.progress(self) if state == "play" else {}
	for i in range(effects.size()):
		var chip: = Rect2(16 + (i % 3) * 83, 125 + floori(i / 3.0) * 28, 79, 25)
		if not goal_hud.is_empty():
			var stride := mini(83, 332 / effects.size())
			chip = Rect2(16 + i*stride, 157, stride-3, 25)
		cute_panel(chip, Color("30263c"), effects[i][1], 11, 1)
		text_center_fit(chip.get_center() + Vector2(0, 5), effects[i][0], chip.size.x-6, 13, effects[i][1])
	CombatHUD.dock(self)
	var gold99: = Color("e6cba6")
	var muted99: = Color("b9b3c7")
	if not room_clear and not touch.enabled:
		var charged: = echo_charge == ECHO_CAPACITY and double_recharge <= 0
		var swap_tint: = MOON_GOLD if charged else HUD_READY if double_recharge <= 0 else HUD_WAIT
		var swap_label: = ("Swap" if options84.english else "교대") if double_active else ("Summon" if options84.english else "소환")
		if double_recharge > 0: swap_label = cooldown_label(double_recharge)
		elif rhythm.stars > 0: swap_label = ("Stars ×%d" if options84.english else "별똥별 ×%d") % rhythm.stars
		if twin.queued:
			swap_label = "Queued" if options84.english else "예약 완료"
			swap_tint = star_lane.SKY if star_lane.armed(self) else twin.GOLD
		elif options84.hints and twin.can_queue(self) and not boss_spawned:
			swap_label = twin.queue_label(self)
			swap_tint = star_lane.SKY if star_lane.armed(self) else twin.GOLD
		var spell: = swap_spell()
		if charged:
			swap_label = "방출 ×2" if altar.extra_echo else ECHO_BURSTS[spell.element]
			if twin.ready(self): swap_label = twin.action_label(self)
		if not swap_path.star_points.is_empty():
			swap_label = twin.action_label(self)
			swap_tint = MOON_GOLD
		var swap_key: = "R"
		if swap_path.strike_aim(self):
			swap_key = "R"
			swap_label = "Queue strike" if options84.english else "협공 예약"
			swap_tint = boss_link.GOLD
		elif swap_path.aiming:
			swap_key = "Q + WASD"
			swap_label = ("Release Q" if options84.english else "Q 놓기")
			if swap_path.danger: swap_label = "Risk" if options84.english else "위험"
			swap_tint = swap_path.tint(self)
		elif options84.hints and reef_net.offer(self):
			swap_key = "Q"
			swap_label = "Cast net" if options84.english else "그물 펼치기"
			swap_tint = boss_link.MINT
		elif clockfall.prompt(self):
			swap_label = "Time stop" if options84.english else "시간 정지"
			swap_tint = clockfall.Art.GOLD
		elif dream_lights.show_place(self):
			swap_key = "Q"
			swap_label = "Reflect" if options84.english else "분신 반사"
			swap_tint = boss_link.MINT
		elif exit_open and options84.hints and portal_guide.offer(self):
			swap_key = "Q"
			swap_label = portal_guide.placement(self)
			swap_tint = portal_guide.MINT
		elif swap_path.strike_ready:
			swap_key = "R"
			swap_label = "Strike" if options84.english else "협공"
			swap_tint = boss_link.MINT
		elif swap_path.flank_point.is_finite():
			swap_key = "Q"
			swap_label = "Flank" if options84.english else "협공 배치"
			swap_tint = boss_link.GOLD
		elif swap_path.danger and double_recharge <= 0:
			swap_label = "Risk" if options84.english else "착지 위험"
			swap_tint = swap_path.DANGER
		elif upper.dives.show_lure(self):
			swap_label = "Lure" if options84.english else "유인"
			swap_tint = boss_link.MINT
		elif upper.strokes.show_cut(self):
			swap_label = "Cut" if options84.english else "선 자르기"
			swap_tint = boss_link.MINT
		elif star_lane.ready(self):
			swap_label = star_lane.label(self)
			swap_tint = star_lane.SKY
		var show_place: bool = summit.live(self) or cues.teaching(self) or (seal_locked and (
			crown == upper or (crown == dream_boss and crown.id == 1)
			or (crown == sovereign and sovereign.key in [0, 1, 2, 3, 4, 9, 19])
			or (crown.id < 0 and island_region in [0, 1, 2, 3])
			or (seal_prompt.action == seal_prompt.PLACE and seal_prompt.reminder(self))))
		if show_place and (seal_prompt.release_ready(self) or (seal_prompt.action == seal_prompt.PLACE and double_recharge <= 0 and not (swap_path.aiming and swap_path.danger))):
			swap_key = "Q"
			if seal_prompt.release_ready(self): swap_label = "Release" if options84.english else "놓기"
			else: swap_label = "Place" if options84.english else "분신 배치"
			swap_tint = seal_prompt.MINT
		elif seal_prompt.highlight_swap(self):
			swap_key = "R"
			swap_label = "Swap" if options84.english else "교대"
			swap_tint = MOON_GOLD if island_region == 3 else seal_prompt.MINT
		elif cues.teaching(self) and seal_prompt.action == seal_prompt.SWAP and double_recharge <= 0:
			swap_key = "R"
			swap_label = "Swap" if options84.english else "교대"
			swap_tint = seal_prompt.MINT
		var buffered: = boss_link.input_label(self)
		if buffered != "" and not swap_path.aiming and not swap_path.strike_ready and not swap_path.flank_point.is_finite():
			swap_key = "R"
			swap_label = buffered
			swap_tint = Color("ff9684") if boss_link.canceled > 0 else boss_link.MINT if boss_link.queued or not boss_link.seal_mask else boss_link.GOLD
		var show_aim: = swap_key == "R" and double_recharge <= 0 and not swap_path.aiming and not swap_path.danger and not charged and not star_lane.ready(self) and rhythm.stars == 0 and swap_path.star_points.is_empty() and not seal_locked and not boss_link.opportunity(self) and not clockfall.prompt(self) and buffered.is_empty()
		CombatHUD.echo(self, spell, swap_key, swap_label, swap_tint, show_aim)
		if HUD_SWAP.has_point(ui_cursor.position):
			var hint: = Rect2(863, 604, 304, 34)
			cute_panel(hint, Color("342941"), Color("997bab"), 13, 1)
			var detail: String = "다음 교대 · " + ECHO_BURSTS[spell.element] if echo_charge == ECHO_CAPACITY else "적을 가로질러 충전   %d / %d" % [echo_charge, ECHO_CAPACITY]
			if exit_open and swap_key == "Q": detail = "Q to place · R to swap · E to enter" if options84.english else "Q 분신 배치   R 교대   E 입장"
			elif star_lane.armed(self): detail = "R · Wider strike, gather XP" if options84.english else "R · 넓게 관통하고 경험치 회수"
			elif star_loop.ready(self): detail = "R · Repeat the trap" if options84.english else "지금 R · 포위한 곳을 다시 공격"
			elif twin.ready(self): detail = "R now · Burst at both ends" if options84.english else "지금 R · 양쪽에서 폭발"
			text_center_fit(hint.get_center() + Vector2(0, 5), detail, 286, 14, Color("fff0df"))
			text_center_fit(Vector2(1015, 598), "Hold Q + move to aim" if options84.english else "Q 누른 채 방향키 · 분신 배치", 332, 13, Color("eddaff"))
	past_mage.hud(self)
	if past_mage.remaining > 0 and past_mage.duel < 0 and state == "play" and not HUD_SWAP.has_point(ui_cursor.position):
		var visitor_box: = Rect2(870, 607, 142, 30)
		pixel_hud_panel(visitor_box, past_mage.GOLD, true, 0.95)
		var upcoming: = past_mage.build[past_mage.volley if past_mage.volley >= 0 else past_mage.next]
		draw_skill_icon(Vector2(886, 622), upcoming.element, upcoming.shape, 23)
		var visitor_name: = "Past self" if options84.english else "과거의 나"
		if past_mage.volley >= 0: visitor_name = "Volley" if options84.english else "합동 마법"
		text_center_fit(Vector2(952, 627), "%s  %d%s" % [visitor_name, ceili(past_mage.remaining), "s" if options84.english else "초"], 108, 13, past_mage.GOLD)
		draw_hud_resource(Rect2(881, 632, 120, 2), past_mage.remaining / past_mage.duration(), past_mage.GOLD)
	CombatHUD.player(self)
	if pop.wallet_time > 0:
		pixel_hud_panel(Rect2(15, 92, 106, 27), gold99, false, 0.9)
		var show_gain: bool = options84.numbers and gold < 10000
		draw_currency_value(Rect2(18, 92, 57 if show_gain else 100, 27), Currency.GOLD, str(int(gold)), 14 if show_gain else 15, gold99)
		if show_gain: pop.wallet(self)
	if active_encounter_index >= 0: altar.hud(self)
	device.hud(self)
	helper.hud(self)
	if not goal_hud.is_empty():
		var hint_y := 157 if effects.is_empty() else 92
		if hint_y == 92 and (pop.wallet_time > 0 or collection.goals.has(meta.climb_pin)): hint_y = -1
		clone_stats.draw_goal(self,goal_hud,hint_y)
	var pause_center: = HUD_PAUSE_BOUNDS.get_center()
	CombatHUD.panel(self, HUD_PAUSE_BOUNDS, gold99, MoonUI.INK, 13)
	if state == "play" and HUD_PAUSE_BOUNDS.has_point(ui_cursor.position): draw_hover_rim(HUD_PAUSE_BOUNDS, 12)
	for x in [-5.0, 5.0]:
		draw_target.draw_rect(Rect2(pause_center + Vector2(x - 1.5, -8), Vector2(3, 16)), gold99)
	CombatHUD.panel(self, Rect2(1017, 11, 190, 65 if endless_mode else 80), Color("c19e79"))
	var journey_name: String = THEMES[stage]
	if replay_id >= 0:
		journey_name = "분신 재도전"
	elif endless_mode:
		journey_name = "%s · %d층" % [district_name(), tower_floor()] if districts.k >= 0 or dream.index >= 0 or island_region >= 0 else "%d층" % tower_floor()

	var floor_size: = CombatHUD.fit_size(self, journey_name, 174, 17)
	if endless_mode and replay_id < 0 and fit_text(journey_name, 174, floor_size) != ui_text(journey_name):
		var suffix: = ui_text(" · %d층" % tower_floor())
		var available: = 174.0 - font.get_string_size(suffix, HORIZONTAL_ALIGNMENT_LEFT, -1, floor_size).x
		journey_name = fit_text(journey_name.get_slice(" · ", 0), available - 2, floor_size) + suffix
	text_center_fit(Vector2(1112, 30 + roundi(floor_size * 0.35)), journey_name, 174, floor_size, MOON_GOLD)
	if endless_mode:
		var count_text: = ("%d kills" if options84.english else "%d 처치") % kills
		var timer: = not exit_open and not boss_spawned and not room_clear
		if timer:
			var seconds: = ceili(maxf(0.0, BOSS_CYCLE_SECONDS - boss_cycle_elapsed - clear_bonus))
			var clock_text: = ("Boss %d:%02d" if options84.english else "보스 %d:%02d") % [floori(seconds / 60.0), seconds % 60]
			text_center_fit(Vector2(1153, 59), clock_text, 90, 14, Color("ffcbac") if seconds <= 10 else MOON_TEXT)
			draw_hud_resource(Rect2(1114, 65, 78, 3), (boss_cycle_elapsed + clear_bonus) / BOSS_CYCLE_SECONDS, MOON_GOLD)
		else:
			var record: = ("Best %dF" if options84.english else "최고 %d층") % best_tower_floor()
			text_center_fit(Vector2(1153, 59), record, 89, 14, muted99)
		text_center_fit(Vector2(1066, 59), count_text, 81, 14, MOON_TEXT)
		MoonUI.glint(self, Vector2(1108, 54), 3, Color("987e92"))
	for i in range(0 if endless_mode else 5):
		var mark: = Vector2(1052 + i * 30, 56)
		var reached: bool = i <= stage
		var tint: = gold99 if reached else Color("595064")
		if i < 4:
			draw_target.draw_line(mark, mark + Vector2(30, 0), Color("595064"), 2)
		draw_target.draw_circle(mark, 5.5 if i == stage else 4.0, tint)
	if replay_id < 0 and not endless_mode:
		text_center_fit(Vector2(1110, 82), "TAB · 여정 지도", 150, 10, muted99)
	if state in ["play", "awakening"]:
		draw_arena_minimap()
	var fusion_id: = guidebook.ready_recipe(self) if state == "play" else -1
	if state == "play" and not seal_locked and not boss_link.in_focus(self):
		if near_ultimate_shrine():
			if fusion_id < 0 and not at_portal(): draw_ultimate_shrine_hint()
		elif fusion_id >= 0:
			if guidebook.guiding(self): guidebook.shrine_marker(self, fusion_id)
		elif tracked_recipe >= 0:
			guidebook.draw_tracker(self, tracked_recipe)
	if not endless_mode and not boss_spawned and not exit_open and not room_clear:
		pixel_hud_panel(Rect2(1086, 94, 183, 30), gold99, true, 0.96)
		text_center_fit(Vector2(1177, 115), "웨이브 %d / %d" % [wave, wave_total], 171, 15, gold99)
	if exit_open: portal_guide.hud(self)
	feedback.hud(self)
	if notice_time83 > 0.0 and not cues.key.begins_with("seal"):
		var trophy_visible: = exit_open and feedback.trophy > 0
		if not trophy_visible or notice83 != "포탈 개방":
			text_center_fit(Vector2(640, 144 if boss_spawned or trophy_visible else 56), notice83, 650, 15, gold99)
	elif floor_intro > 0.0 and not boss_spawned and not exit_open:
		text_center_fit(Vector2(640, 56), district_name() if districts.k >= 0 or dream.index >= 0 or island_region >= 0 else ARENA_IDENTITIES[stage], 490, 17, gold99)
	if state == "play" and island_region >= 0 and options84.hints and ui_cursor.position.y > 176 and ui_cursor.position.y < 610:
		var world: Vector2 = (ui_cursor.position - dungeon_view.position) / dungeon_view.scale.x - dungeon_camera_offset()
		var nearest: = 24.0 * 24.0
		var hovered: Dictionary = {}
		for foe in enemies:
			if not foe.has("familiar") or foe.hp <= 0: continue
			var d: = world.distance_squared_to(Vector2(foe.p) - Vector2(0, 8))
			if d < nearest:
				nearest = d
				hovered = foe
		if not hovered.is_empty():
			var bounds: = Rect2(Vector2(clampf(ui_cursor.position.x + 16, 10, W - 207), ui_cursor.position.y - 36), Vector2(193, 32))
			var data: Array = familiars.profile(hovered.familiar)
			pixel_hud_panel(bounds, Color(data[3]), false, 0.93)
			text_center_fit(bounds.get_center() + Vector2(0, 5), "%s · HP %d/%d" % [data[0], ceili(hovered.hp), ceili(hovered.max)], 181, 14, Color("fff0e9"))
	for index in spells.size():
		var box: = CombatHUD.slot(index, spells.size())
		var spell: Dictionary = spells[index]
		evolution_reward.slot_fx(self, index, box)
		CombatHUD.spell_slot(self, box, index, spell)
		if not evolution_reward.slots.has(index):
			evolution_reward.highlight(self, box, index)
		if state != "play" or touch.enabled or not box.grow_side(SIDE_TOP, 24).has_point(ui_cursor.position): continue
		var supports: = spell_supports(spell)
		if supports.is_empty() and not box.has_point(ui_cursor.position): continue
		var tint: Color = COLORS[spell.element]
		var names: PackedStringArray = []
		for j in supports.size():
			var value: = supports[j]
			names.append(SUPPORT_NAMES[value])
			var center: = Vector2(box.get_center().x + (j - (supports.size() - 1) * 0.5) * 22, 632)
			draw_target.draw_circle(center, 11, tint.darkened(0.28))
			draw_target.draw_circle(center, 10, MoonUI.INK)
			draw_target.draw_texture_rect_region(UPGRADE_PIXEL_ICONS, Rect2(center - Vector2(10, 10), Vector2(20, 20)), icon_cell(UPGRADE_ICON_KEYS.find(value.to_lower())))
		cute_panel(box.grow(3), Color.TRANSPARENT, MOON_GOLD, 14, 2)
		draw_spell_detail(spell, index, box.position.x, names)
	draw_general_slots(true)
	var magic_label: String
	var magic_color: Color
	var ultimate: = combat_ultimate()
	if ultimate >= 0:
		var ready: = clampf(1.0 - ult_cooldown / ultimate_cooldown_duration(ultimate), 0.0, 1.0)
		var ultimate_tint: Color = COLORS[ULT_ELEMENTS[ultimate]]
		var hovered: = not touch.enabled and state == "play" and HUD_MAGIC.has_point(ui_cursor.position)
		var targets: = ultimate_targets(ultimate) if hovered or (ready >= 1 and ult_fx <= 0) else 0
		var usable: = not room_clear and ready >= 1 and ult_fx <= 0 and (ultimate == 15 or targets > 0)
		magic_label = ultimate_status(ultimate, targets)
		if first_climb.borrowed(self): magic_label = "Trial ×1" if options84.english else "체험 1회"
		magic_color = MOON_GOLD if usable else ultimate_tint.lightened(0.3) if ult_fx > 0 else HUD_WAIT
		CombatHUD.action(self, HUD_MAGIC, usable or ult_fx > 0, magic_color, "궁극기" if touch.enabled else "SPACE", magic_label, true)
		draw_fusion_icon(Vector2(769, 678), ultimate, 40)
		CombatHUD.gauge(self, Rect2(754, 698, 95, 5), ult_fx / ULT_DURATION if ult_fx > 0 else ready, magic_color)
		fusion_reward.hud(self, HUD_MAGIC)
		if state == "play" and ult_fx > 0 and not Rect2(744, 612, 115, 98).has_point(ui_cursor.position):
			var wave_box: = Rect2(638, 563, 221, 43)
			pixel_hud_panel(wave_box, ultimate_tint, false, 0.94)
			label_fit(Vector2(650, 581), ULT_NAMES[ult_last], 140, 14, Color("fff2e1"))
			var result: = ("%d blocked" if options84.english else "적탄 %d개 차단") % ult_traits.blocks if ult_last == 15 else "%d명 적중" % ult_wave_hits
			label_fit(Vector2(650, 598), result, 115, 12, MOON_BLUE)
			for beat in range(ULT_WAVES):
				var current: = ULT_WAVES - ult_pulses - 1
				var tone: = MOON_GOLD if beat == ULT_WAVES - 1 else ultimate_tint.lightened(0.25)
				var pos: = Vector2(777 + beat * 20, 585)
				draw_target.draw_circle(pos, 6 if beat == current else 4, tone if beat <= current else Color("5c5472"))
				if beat == current: draw_target.draw_circle(pos, 2, Color.WHITE)
			meter(Rect2(650, 601, 194, 2), ult_fx / ULT_DURATION, ultimate_tint)
		if hovered:
			var box: = Rect2(666, 522, 250, 83)
			pixel_hud_panel(box, ultimate_tint, false, 0.98)
			text_center_fit(Vector2(791, 545), ULT_NAMES[ultimate] + " · 대상 %d명" % targets, 233, 16, Color("fff0df"))
			text_center_fit(Vector2(791, 568), ULT_DETAILS[ultimate], 233, 14, Color("dbcced"))
			text_center_fit(Vector2(791, 590), "이번 등반 %d회 · 한 파동 최다 %d명" % [ult_cast_counts.get(ultimate, 0), ult_peak_hits.get(ultimate, 0)], 233, 14, Color("d0e9d8"))
	else:
		var ready_to_fuse: = not available_ults(spells).is_empty()
		var at_altar: = ready_to_fuse and near_ultimate_shrine()
		magic_color = MOON_GOLD if ready_to_fuse else MOON_BLUE
		magic_label = "합성" if at_altar else ("합성 가능" if ready_to_fuse else "조합")
		if options84.english: magic_label = "Fuse" if at_altar else ("Can fuse" if ready_to_fuse else "Book")
		CombatHUD.action(self, HUD_MAGIC, true, magic_color, "궁극기" if touch.enabled else "G", magic_label, false)
		if fusion_id >= 0: draw_fusion_icon(Vector2(770, 680), fusion_id, 38)
		else: draw_target.draw_texture_rect_region(UPGRADE_PIXEL_ICONS, Rect2(749, 660, 41, 41), icon_cell(UPGRADE_ICON_KEYS.find("study")))
		if not touch.enabled and HUD_MAGIC.has_point(ui_cursor.position):
			var tip: = Rect2(613, 559, 325, 44)
			pixel_hud_panel(tip, MOON_BLUE, true, 0.98)
			text_center_fit(tip.get_center() + Vector2(0, 6), guidebook.next_step(self, guidebook.goal(self, spells)), 306, 17, MOON_TEXT)
	if state == "play": evolution_reward.draw_transfer(self)
	if touch.enabled and state == "play": touch.draw(self, ultimate, magic_label, magic_color)


func draw_spell_detail(sp: Dictionary, index: int, x: float, names: PackedStringArray):
	var el: = int(sp.element)
	var color: Color = COLORS[el].lightened(0.24)
	var box: = Rect2(x - 129, 378, 320, 222)
	CombatHUD.panel(self, box, color)
	var p: = box.position + Vector2(14, 0)
	var width: = box.size.x - 28
	var en: bool = options84.english
	draw_skill_icon(p + Vector2(17, 27), el, sp.shape, 36)
	var heading: = ("Slot %d   %s %s  Lv.%d" if en else "%d번  %s %s  Lv.%d") % [index + 1, ko(ELEMENTS[el]), ko(sp.shape), sp.power]
	label_fit(p + Vector2(42, 33), heading, width - 42, 18, color)
	var damage: = spell_damage(sp) * spell_hit_factor(sp.shape)
	label_fit(p + Vector2(0, 65), ("Damage %.1f   ·   Every %.2fs" if en else "피해 %.1f   ·   %.2f초마다 시전") % [damage, cast_period85(sp.power)], width, 16, MOON_TEXT)
	label_fit(p + Vector2(0, 89), traits.tag(el, sp.shape, en) + "  ·  " + spell_stat_summary(sp), width, 15, MOON_TEXT)
	label_fit(p + Vector2(0, 113), "보조   " + (" · ".join(names) if not names.is_empty() else "없음"), width, 15, MOON_BLUE)
	var form: = ATTACK_TYPES.find(sp.shape)
	if form >= 0:
		label_fit(p + Vector2(0, 138), atelier.CONDITIONS[el][form] + " · 피해 +15%", width, 15, color)
	draw_target.draw_line(p + Vector2(0, 151), p + Vector2(width, 151), Color(color, 0.35))
	var status: = "Bloom at Lv.10" if en else "Lv.10 개화"
	if sp.power >= SPELL_POWER_CAP: status = ("Blooms ×%d" if en else "개화 %d회") % int(sp.get("blooms", 0))
	label_fit(p + Vector2(0, 177), status + "  ·  " + bloom.NAMES[el], width, 15, MOON_GOLD)
	var interval: = ("Every %d casts  ·  " if en else "%d회 시전마다 ") % bloom.INTERVAL
	label_fit(p + Vector2(0, 201), interval + bloom.EFFECTS[el], width, 15, MOON_TEXT)

func draw_card_mascot(p: Vector2, element: int, color: Color):
	var edge: = color.darkened(0.6)
	var top: = p + Vector2(0, -29)
	if element == 1:
		draw_target.draw_colored_polygon(PackedVector2Array([top, p + Vector2(24, -5), p + Vector2(14, 24), p + Vector2(-14, 24), p + Vector2(-24, -5)]), color)
		draw_target.draw_line(top, p + Vector2(8, 19), color.lightened(0.48), 4)
	elif element == 2:
		draw_target.draw_colored_polygon(PackedVector2Array([p + Vector2(-26, 14), p + Vector2(-12, -16), top, p + Vector2(15, -14), p + Vector2(28, 12), p + Vector2(12, 24), p + Vector2(-14, 24)]), color)
		draw_target.draw_line(top, p + Vector2(-8, -8), color.lightened(0.54), 4)
	else:
		draw_target.draw_circle(p + Vector2(0, 5), 24, edge)
		draw_target.draw_circle(p + Vector2(0, 1), 23, color)
		draw_target.draw_circle(p + Vector2(-8, -11), 6, color.lightened(0.48))
		if element == 0:
			draw_target.draw_colored_polygon(PackedVector2Array([p + Vector2(-12, -14), top, p + Vector2(15, -13)]), color)
	for x in [-8, 6]:
		draw_target.draw_rect(Rect2(p + Vector2(x, -1), Vector2(4, 7)), Color("2a2337"))
	draw_target.draw_line(p + Vector2(-2, 10), p + Vector2(3, 10), Color("2a2337"), 2)

const GENERAL_SHOP_ICONS: = {"wind": 9, "fortune": 14, "precision": 11, "shell": 6, "hourglass": 8, "resonance": 10}

func upgrade_atlas(card: Dictionary) -> Texture2D:
	return SHOP_PIXEL_ICONS if GENERAL_SHOP_ICONS.has(card.kind) else UPGRADE_PIXEL_ICONS

func upgrade_icon(card: Dictionary) -> int:
	if GENERAL_SHOP_ICONS.has(card.kind): return GENERAL_SHOP_ICONS[card.kind]
	var key: String = card.kind
	match card.kind:
		"unlock":
			key = str(card.shape).to_lower()
		"geometry":
			if card.value == "attunement": return -1
			match card.value:
				"shot_bonus": key = "shots"
				"pierce_bonus": key = "pierce"
				_: key = str(spells[int(card.slot)].shape).to_lower()
		"effect", "trigger", "modifier":
			key = str(card.value).to_lower()
		"strength", "guardian_power":
			key = "power"
		"guardian_guard":
			key = "guard"
		"guardian_haste":
			key = "haste"
	return UPGRADE_ICON_KEYS.find(key)

func draw_chain_pick():
	var p: = Vector2(77, UPGRADE_DETAIL.get_center().y)
	var mint: = Color("92efcd")
	draw_target.draw_circle(p, 20, Color("173636"))
	draw_target.draw_polyline(PackedVector2Array([p + Vector2(-9, 0), p + Vector2(-3, 6), p + Vector2(10, -7)]), mint, 3, true)
	var slot: = int(chain_pick.get("slot", -1))
	var title: = ko(chain_pick.name)
	if chain_pick.kind == "unlock":
		slot = spells.size() - 1
		title = ko(ELEMENTS[chain_pick.value]) + " " + ko(chain_pick.shape)
	if slot >= 0:
		draw_skill_icon(p + Vector2(46, 0), spells[slot].element, spells[slot].shape, 40)
	else:
		var icon: = upgrade_icon(chain_pick)
		if icon >= 0: draw_target.draw_texture_rect_region(upgrade_atlas(chain_pick), Rect2(p + Vector2(27, -19), Vector2(38, 38)), icon_cell(icon))
	var caption: = "Picked" if options84.english else "선택 완료"
	if slot >= 0: caption = ("Slot %d" if options84.english else "슬롯 %d") % (slot + 1)
	label_fit(p + Vector2(72, -4), caption, 118, 15, mint)
	label_fit(p + Vector2(72, 19), title, 118, 18, MOON_TEXT)

func draw_choice_key(card: Rect2):
	var p: = Vector2(card.get_center().x, card.position.y - 16)
	var box: = Rect2(p - Vector2(80, 14), Vector2(160, 28))
	cute_panel(box, MOON_GOLD, Color("241934"), 14, 1)
	text_center_fit(p + Vector2(0, 5), "SPACE   Pick" if options84.english else "SPACE   선택", 124, 16, BUTTON_INK)
	if choices.size() > 1:
		for side in [-1, 1]: button_arrow(p + Vector2(side * 67, 0), BUTTON_INK, side < 0)

func draw_card(r: Rect2, i: int, category: String, name: String, desc: String, c: Color, enabled: bool, slot_number: int = 0, action: String = "", disabled_text: String = "조건 부족", upgrade_icon_index: int = -1, icon_atlas: Texture2D = UPGRADE_PIXEL_ICONS, skill: Dictionary = {}, preview_power: int = 0):
	var evolves: = preview_power > 0
	var accent: = c.lightened(0.22) if enabled else Color("77717d")
	var hover: = enabled and r.has_point(ui_cursor.position) and (upgrade_focus < 0 if state == "upgrade" else not is_shop_service() or shop_focus < 0)
	var focus: = upgrade_focus == i if state == "upgrade" else (state == "service" and is_shop_service() and shop_focus == i)
	var fill: = MoonUI.INK.lerp(accent, 0.19 if hover or focus else 0.075) if enabled else Color("1b192e")
	var ink: = MOON_TEXT if enabled else Color("b8b6cc")
	cute_panel(Rect2(r.position + Vector2(0, 5), r.size), Color("0c0b20"), Color.TRANSPARENT, 22, 0)
	if preview_power == SPELL_POWER_CAP:
		fill = fill.lerp(Color("69412a"), 0.19)
		cute_panel(r.grow(4), Color.TRANSPARENT, Color(MOON_GOLD, 0.34 + 0.15 * sin(anim_time * 4)), 26, 3)
		ink = MOON_GOLD
	cute_panel(r, fill, MOON_GOLD if preview_power == SPELL_POWER_CAP else accent, 22, 2)
	cute_panel(r.grow(-6), Color.TRANSPARENT, Color(accent, 0.25), 17, 1)
	if hover or focus:
		cute_panel(r.grow(3), Color.TRANSPARENT, MOON_GOLD if enabled else Color("acaabd"), 25, 3)
	var center: = r.get_center().x
	if slot_number > 0:
		var badge: = Rect2(center - 70, r.position.y + 12, 140, 35)
		cute_panel(badge, Color("342947").lerp(accent, 0.15), accent)
		if not skill.is_empty() and upgrade_icon_index >= 0:
			draw_skill_icon(badge.get_center() + Vector2(-41, 0), int(skill.element), str(skill.shape), 28.0)
			text_center_fit(badge.get_center() + Vector2(15, 7), "슬롯 %d" % slot_number, 96, 22, Color("fff4ff"))
		else:
			text_center_fit(badge.get_center() + Vector2(0, 8), "슬롯 %d" % slot_number, 128, 23, Color("fff4ff"))
	var brief: = state == "upgrade" and not upgrade_detail and not guardian_reward_pending
	if brief and not skill.is_empty():
		var slot: int = int(choices[i].get("slot", -1))
		var tag: = ("Slot %d" if options84.english else "슬롯 %d") % (slot + 1) if slot >= 0 else ("New" if options84.english else "새 주문")
		var card: Dictionary = choices[i]
		if card.kind in ["power", "geometry"] and skill.power < SPELL_POWER_CAP:
			var gain: = int(card.value) if card.kind == "power" else 1
			tag += "   Lv.%d → %d" % [skill.power, mini(skill.power + gain, SPELL_POWER_CAP)]
		var width: = 182 if "→" in tag else 106
		var badge: = Rect2(center - width / 2, r.position.y + 15, width, 35)
		cute_panel(badge, Color(accent, 0.1), Color(accent, 0.32), 16, 1)
		draw_skill_icon(badge.position + Vector2(21, 17), skill.element, skill.shape, 32)
		text_center_fit(badge.get_center() + Vector2(16, 6), tag, width - 47, 17, MOON_TEXT)
	else:
		text_center_fit(Vector2(center, r.position.y + (39 if brief else (66 if slot_number > 0 else 29))), category, r.size.x - 24, 18 if touch.enabled or state == "upgrade" else 15, ink)
	var element: = COLORS.find(c)
	for el in range(ELEMENTS.size()):
		if ko(ELEMENTS[el]) in name:
			element = el
	var mascot: = Vector2(center, r.position.y + (110 if brief else 118))
	var comparing: = brief and i < 2 and first_climb.comparing(self)
	if evolves and not comparing:
		evolution_reward.preview(self, mascot, skill, preview_power, hover or focus)
	elif brief and not skill.is_empty() and (choices[i].kind == "power" or (choices[i].kind == "geometry" and choices[i].value in ["size_bonus", "shot_bonus"])):
		evolution_reward.first_preview(self, mascot, skill, choices[i], comparing or hover or focus or touch.enabled)
	elif upgrade_icon_index >= 0 or not skill.is_empty():
		var icon_center: = mascot + Vector2(0, -2 if hover else 0)
		MoonUI.medallion(self, icon_center, 40, accent, hover or focus)
		if upgrade_icon_index >= 0:
			var source: = Rect2(upgrade_icon_index % 5 * 72, floori(upgrade_icon_index / 5.0) * 72, 72, 72)
			var icon_bounds: = Rect2(icon_center - Vector2(36, 36), Vector2(72, 72))
			draw_target.draw_texture_rect_region(icon_atlas, icon_bounds, source)
		else:
			draw_skill_icon(icon_center, int(skill.element), str(skill.shape), 72.0)
	elif state == "upgrade" and guardian_reward_pending:
		draw_journey_decor(draw_target, i + 1, 0, Rect2(mascot - Vector2(28, 28 + (2 if hover else 0)), Vector2(56, 56)))
	else:
		draw_target.draw_circle(mascot, 42, Color(accent, 0.12))
		draw_card_mascot(mascot - Vector2(0, 2 if hover else 0), element, accent)
	text_center_fit(Vector2(center, r.position.y + 184), name, r.size.x - 22, 26 if brief else 23, ink)
	var body_size: = 19 if state == "upgrade" else (18 if touch.enabled else 15)
	desc = ui_text(desc)
	var lines: = wrap_ui(desc, r.size.x - 36, body_size)
	while lines.size() > 3 and body_size > 15:
		body_size -= 1
		lines = wrap_ui(desc, r.size.x - 36, body_size)
	for line in range(mini(3, lines.size())):
		var content: String = lines[line]
		if line == 2 and lines.size() > 3:
			content += "…"
		var ink_line: = Color("d9def6") if enabled else Color("aeafc6")
		if state == "upgrade" and "→" in content:
			var parts: = content.split("→", true, 1)
			if parts[0].strip_edges().rsplit(" ", false, 1)[-1] == parts[1].strip_edges():
				content = parts[0].strip_edges()
				ink_line = Color("aaaaca")
			else:
				ink_line = Color("98f4d8")
		if upgrade_detail and i == line and i < 2 and first_climb.comparing(self):
			ink_line = first_climb.MINT if i == 0 else first_climb.GOLD
			cute_panel(Rect2(center - 112, r.position.y + 198 + line * 19, 224, 20), Color(ink_line, 0.14), Color.TRANSPARENT, 9, 0)
		text_center_fit(Vector2(center, r.position.y + (225 + line * 25 if brief else 213 + line * 19)), content, r.size.x - 36, body_size, ink_line)
	if brief:
		if not touch.enabled:
			var key_pos: = r.position + Vector2(29, 31)
			cute_panel(Rect2(key_pos - Vector2(15, 15), Vector2(30, 30)), Color("17172d"), Color(accent, 0.6), 9, 1)
			text_center_fit(key_pos + Vector2(0, 6), str(i + 1), 28, 16, MOON_TEXT)
		if preview_power == SPELL_POWER_CAP:
			text_center_fit(Vector2(center, r.end.y - 17), bloom.summary(self, skill.element), r.size.x - 34, 16, MOON_GOLD)
		elif evolves:
			var tag: = "진화"
			if skill.shape == "Bolt" and str(choices[i].value) != "shot_bonus":
				var after: = skill.duplicate()
				after.power = preview_power
				var extra: = bolt_count(after) - bolt_count(skill)
				if extra > 0: tag += "  ·  투사체 +%d" % extra
			text_center_fit(Vector2(center, r.end.y - 17), tag, r.size.x - 34, 17, MOON_GOLD)
		return
	var button: = Rect2(r.position + Vector2(18, 286), Vector2(r.size.x - 36, 34))
	if state == "upgrade":
		button.position.y += 4
		button.size.y = 43
	if evolves:
		var tint: = MOON_GOLD if preview_power == SPELL_POWER_CAP else accent
		cute_panel(button, tint if hover or focus else tint.darkened(0.7), tint, 16, 1)
		var verb: = "개화" if preview_power == SPELL_POWER_CAP else "진화"
		text_center_fit(button.get_center() + Vector2(0, 6), "%d · %s" % [i + 1, verb], 180, 17, Color("17142d") if hover or focus else tint)
	else:
		cute_button(button, (action if not action.is_empty() else "%d · 선택" % (i + 1)) if enabled else disabled_text, false, enabled)

func draw_rune(p: Vector2, name: String, c: Color, r: float):
	if name in ["회복", "휴식", "생명의 물약"]:
		draw_target.draw_line(p - Vector2(r, 0), p + Vector2(r, 0), c, 5, true)
		draw_target.draw_line(p - Vector2(0, r), p + Vector2(0, r), c, 5, true)
	elif name in ["연쇄", "번개", "번개 창"]:
		draw_target.draw_polyline(PackedVector2Array([p + Vector2(r * 0.4, - r), p + Vector2( - r * 0.6, 0), p + Vector2(r * 0.4, 0), p + Vector2( - r * 0.4, r)]), c, 4, true)
	elif name in ["회전", "광역", "폭발"]:
		for j in range(3): draw_target.draw_arc(p, r * (0.4 + j * 0.3), anim_time * 0.4 + j, anim_time * 0.4 + j + TAU * 0.75, 36, c, 2, true)
	elif name in ["새 마법 슬롯", "마법 증폭"]:
		draw_target.draw_rect(Rect2(p - Vector2(r, r), Vector2(r * 2, r * 2)), Color(c, 0.16))
		draw_target.draw_rect(Rect2(p - Vector2(r, r), Vector2(r * 2, r * 2)), c, false, 2)
		draw_target.draw_line(p - Vector2(r * 0.5, 0), p + Vector2(r * 0.5, 0), c, 3)
		draw_target.draw_line(p - Vector2(0, r * 0.5), p + Vector2(0, r * 0.5), c, 3)
	elif name == "전투":
		for sign_x in [-1, 1]:
			draw_target.draw_line(p + Vector2( - sign_x * r, - r), p + Vector2(sign_x * r, r), c, 3, true)
			draw_target.draw_line(p + Vector2(sign_x * r * 0.15, r * 0.7), p + Vector2(sign_x * r * 0.7, r * 0.15), c, 2, true)
	elif name == "정예":
		draw_target.draw_circle(p, r * 0.8, c)
		for x in [-1, 1]: draw_target.draw_circle(p + Vector2(x * r * 0.32, - r * 0.1), r * 0.2, Color("111017"))
		draw_target.draw_rect(Rect2(p + Vector2( - r * 0.4, r * 0.5), Vector2(r * 0.8, r * 0.45)), c)
	else:
		draw_target.draw_colored_polygon(PackedVector2Array([p + Vector2(0, - r), p + Vector2(r * 0.65, 0), p + Vector2(0, r), p + Vector2( - r * 0.65, 0)]), c)
		draw_target.draw_line(p + Vector2(0, - r), p + Vector2(0, r), Color("f5e8d5"), 1, true)

func critical_multiplier() -> float:
	return 1.6 + 0.08 * run_upgrade_level("precision") + 0.05 * rank46(7) + rate(27)

func open_stats():
	stats_return = state
	state = "stats84"

func draw_stats():
	MoonUI.heading(self, 64, "캐릭터 상세 능력치")
	centered(104, "레벨 %d  ·  제 %d층" % [level, tower_floor() if endless_mode else stage + 1], 17, Color("a7b0bf"))
	panel(Rect2(70, 135, 540, 450), Color("d7b675"))
	panel(Rect2(630, 135, 580, 450), Color("bba2ed"))
	label_at(Vector2(94, 174), "기본 능력치", 23, Color("e2e5ec"))
	var rows = [["현재 / 최대 체력", "%.1f / %.1f" % [maxf(0, hp), max_hp]], ["공격력 배율", "%.1f%%" % (effective_damage85() * 100)], ["시전 속도 배율", "%.1f%%" % (cast_speed(haste) * 100)], ["이동 속도", "%.1f" % base_walk_speed()], ["적 이동 속도 배율", "%.1f%%" % (enemy_mult * 100)], ["체력 회복", "불가 (계약)" if no_heal else "가능"], ["방어력 / 피해 감소", "%.1f / %.1f%%" % [armor, 100.0 * armor_reduction(armor)]], ["치명타 확률 / 피해", "%.1f%% / %.0f%%" % [minf(crit_chance, 0.75) * 100.0, critical_multiplier() * 100.0]], ["경험치 획득 범위", str(roundi(xp_pickup_range()))], ["처치 / 속성 연계", "%d / %d" % [kills, reaction_count]], ["보유 골드 / 유물", "%d / %d" % [gold, relics.size()]]]
	for i in range(rows.size()):
		var y = 206 + i * 28
		label_fit(Vector2(94, y), rows[i][0], 282, 17, Color("c6c1df"))
		var val = ui_text(str(rows[i][1]))
		var tw = font.get_string_size(val, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		label_at(Vector2(585 - tw, y), val, 17)
		draw_target.draw_line(Vector2(94, y + 12), Vector2(586, y + 12), Color("303747"), 1)
	label_at(Vector2(94, 532), "속성별 주문 피해 보너스", 14, Color("c9b7d8"))
	for el in range(ELEMENTS.size()):
		var point: = Vector2(100 + el * 84, 558)
		draw_skill_icon(point, el, "", 25)
		label_fit(point + Vector2(14, 5), "+%d%%" % element_damage_percent(el), 53, 14, COLORS[el])
	label_at(Vector2(654, 174), "장착 마법", 23, Color("e2e5ec"))
	for i in range(maxi(MAX_SLOTS, spells.size())):
		var y = 184 + i * 53
		var r = Rect2(654, y, 532, 50)
		if i >= spells.size():
			panel(r, Color("41495b"))
			label_at(Vector2(670, y + 39), "%02d  ·  잠긴 슬롯" % [i + 1], 17, Color("757f94"))
			continue
		var sp = spells[i]
		var color = COLORS[int(sp.element)]
		panel(r, color)
		draw_skill_icon(Vector2(684, y + 25), int(sp.element), str(sp.shape), 38)
		label_fit(Vector2(710, y + 20), "%d번 · %s %s · Lv.%d · %s" % [i + 1, ko(ELEMENTS[int(sp.element)]), ko(sp.shape), sp.power, effect_label(sp)], 460, 17, color)
		var hit: = spell_damage(sp) * spell_hit_factor(sp.shape)
		var interval: = cast_period85(int(sp.power))
		label_fit(Vector2(710, y + 43), "피해 %.1f · %.2f초 · %s" % [hit, interval, spell_stat_summary(sp)], 460, 14, Color("bfc7da"))
	var ranking: = spell_hits_damage.keys()
	ranking.sort_custom( func(a, b): return spell_hits_damage[a] > spell_hits_damage[b])
	label_fit(Vector2(654, 420), "직격 피해   ·   분신 %d   /   과거의 나 %d" % [roundi(double_damage), roundi(past_damage)], 510, 16, Color("ffdb94"))
	for i in range(mini(4, ranking.size())):
		var id: int = ranking[i]
		var point: = Vector2(670 + 265 * (i % 2), 445 + 29 * (i / 2))
		draw_skill_icon(point, id / 3, ATTACK_TYPES[id % 3], 25)
		label_fit(point + Vector2(18, 5), "%d. %s   %d" % [i + 1, atelier.NAMES[id / 3][id % 3], roundi(spell_hits_damage[id])], 221, 14, Color("f1ddec"))
	if past_mage.inherited >= 0:
		var data: = past_mage.report()
		cute_panel(Rect2(654, 492, 532, 41), Color("302740"), past_mage.GOLD, 13, 1)
		draw_skill_icon(Vector2(680, 512), data.element, data.shape, 30)
		var fmt: = "F%d · Lv.%d · %d%%   %d casts   %d dmg   %d kills" if options84.english else "%d층 계승 Lv.%d · %d%%   발동 %d회   직격 %d   처치 %d"
		label_fit(Vector2(706, 518), fmt % [data.floor, data.power, data.strength, data.casts, data.damage, data.kills], 466, 16, past_mage.GOLD)
	else:
		label_at(Vector2(654, 522), "최근 획득 효과", 17, Color("e2e5ec"))
	var recent = PackedStringArray()
	for i in range(maxi(0, relics.size() - 3), relics.size()): recent.append(str(relics[i]))
	label_fit(Vector2(654, 563 if past_mage.inherited >= 0 else 552), " · ".join(recent) if not recent.is_empty() else "아직 획득한 효과 없음", 520, 15, Color("a7b0bf"))
	cute_button(sanctuary.BACK, "Back" if options84.english else "돌아가기")


func heal(amount: float):
	if not no_heal:
		var before: float = hp
		hp = minf(max_hp, hp + amount)
		total_healed += maxf(0, hp - before)

func play_cast_sound():

	var mask: = pending_cast_sounds
	pending_cast_sounds = 0
	if mask == 0 or state != "play": return
	for offset in SPELL_SOUNDS.size():
		var i: = (next_cast_sound + offset) % SPELL_SOUNDS.size()
		if (mask & (1 << i)) != 0 and sfx(SPELL_SOUNDS[i]):
			next_cast_sound = (i + 1) % SPELL_SOUNDS.size()
			break

func cue_gain(key: String) -> float:
	if key == "rise": return -11.0
	if key.begins_with("echo_"): return -17.0
	if key.begins_with("learn_"): return -11.0
	if key.begins_with("ascend_"): return -10.0
	if key in MOB_SOUNDS: return -20.0 if key == "mob_slam" else -21.0
	if key == "swap_ready": return -21.0
	if key == "graze": return -18.0
	if key in ["threat", "fracture", "riposte"]: return -13.0
	if key in ["coin", "chain", "ice", "light", "windup"]: return -23.0
	if key in SPELL_SOUNDS or key in ["swing", "snap", "tap", "magnet"]: return -20.0
	if key in ["strike", "critical", "sweep"]: return -19.0
	if key == "unison": return -16.0
	if key in ["ward", "swap", "crossing", "primed", "twin", "star_lane", "unlock", "cast", "reward", "evolve", "coronation", "fusion"]: return -17.0
	if key in ["door", "ultimate", "clear", "hit"]: return -14.0
	if key in ["slam", "hurt", "warning"]: return -11.0
	return -8.0

func repeating_cue(key: String) -> bool:
	return key.begins_with("echo_") or key in SPELL_SOUNDS or key in MOB_SOUNDS or key in ["strike", "critical", "coin", "sweep"]

func cue_muted(key: String) -> bool:
	return options84.sfx == 0 or (repeating_cue(key) and options84.repeat_sfx == 0)

func cue_volume(key: String) -> float:
	var gain: = cue_gain(key) + volume_db84(options84.sfx)
	if key not in FOCUS_CUES and key not in ["hurt", "swap", "twin", "star_lane", "primed", "slam", "clear"]:
		gain -= 6.0 * region_music.focus
	return gain + volume_db84(options84.repeat_sfx) if repeating_cue(key) else gain

func update_audio_focus(now: int):

	var until: int = audio_next.get("focus_until", - FOCUS_RELEASE_MS)
	var amount: = clampf(1.0 + float(until - now) / FOCUS_RELEASE_MS, 0.0, 1.0)
	if region_music.focus == amount: return
	region_music.focus = amount
	for key in audio_tracks:
		var voice: AudioStreamPlayer = audio_tracks[key]
		if voice.playing: voice.volume_db = cue_volume(key)

func damage_sound(heavy: bool):
	if cue_muted("hurt"): return
	var now: = Time.get_ticks_msec()
	var first: = now >= int(audio_next.get("hurt_reset", 0))
	audio_next.hurt_reset = now + 900
	if heavy or first:
		if sfx("hurt"): audio_next.graze_after = now + 480
	elif now >= int(audio_next.get("graze_after", 0)):
		sfx("graze")

func sfx(key: String, pitch: float = 1.0) -> bool:
	if cue_muted(key) or not audio_tracks.has(key): return false
	var now: = Time.get_ticks_msec()
	if now < int(audio_next.get(key, 0)): return false
	if repeating_cue(key) and now < int(audio_next.get("quiet_until", 0)): return false
	var gap: = 130 if key == "tap" else 220
	if key.begins_with("echo_"):
		if now < int(audio_next.get("echo_group", 0)): return false
		audio_next.echo_group = now + 480
		gap = 930
	elif key in MOB_SOUNDS:
		if now < int(audio_next.get("mob_group", 0)): return false
		audio_next.mob_group = now + 335
		gap = 440
	elif key in SPELL_SOUNDS:
		if now < int(audio_next.get("spell_group", 0)): return false
		audio_next.spell_group = now + 270
		gap = 395
	elif key in ["snap", "swing", "strike", "critical"]:
		if now < int(audio_next.get("hit_group", 0)): return false
		audio_next.hit_group = now + 110
		gap = 250 if key in ["strike", "critical"] else 185
	elif key in ["coin", "chain", "sweep"]:
		if now < int(audio_next.get("loot_group", 0)): return false
		audio_next.loot_group = now + 420
		gap = 520
	elif key == "windup": gap = 960
	elif key == "graze": gap = 440
	elif key == "threat": gap = 650
	elif key == "slam": gap = 500
	elif key == "warning": gap = 550
	elif key == "ward": gap = 680
	elif key == "rise": gap = 110

	if key in FOCUS_CUES:
		audio_next.focus_until = now + 275
		update_audio_focus(now)
	if key in FOCUS_CUES or key in ["hurt", "slam", "boss", "ultimate", "clear"]:
		audio_next.quiet_until = now + 300
	elif key == "graze":
		audio_next.quiet_until = maxi(now + 90, audio_next.get("quiet_until", 0))
	elif key in ["primed", "twin", "star_lane", "unison", "swap", "crossing", "evolve", "fusion", "coronation"]:
		audio_next.quiet_until = maxi(now + 160, audio_next.get("quiet_until", 0))
	audio_next[key] = now + gap
	var voice: AudioStreamPlayer = audio_tracks[key]
	voice.volume_db = cue_volume(key)
	voice.pitch_scale = pitch
	if key in SPELL_SOUNDS or key in ["tap", "hit", "swing", "snap", "reward", "mob_snap", "mob_swing"]:
		voice.pitch_scale = 1.0 + 0.022 * sin(float(now) * 0.037)
	if key in ["swing", "mob_swing"]: voice.pitch_scale *= 0.83
	if key in ["coin", "chain", "sweep"]: voice.pitch_scale = minf(voice.pitch_scale, 1.08)
	voice.play()
	return true

func is_shop_service() -> bool:
	return pending_door >= 0 and pending_door < services.size() and services[pending_door] == "Shop"

func shop_markup(extra_purchases: = 0) -> float:
	return 1.0 + (shop_purchases + extra_purchases) * SHOP_MARKUP_PER_PURCHASE / 100.0

func shop_reroll_cost() -> int:
	return 0 if altar.vouchers > 0 else shop_price(8 + 4 * (shop_rerolls - altar.used_vouchers))

func migrate_reforge_station():

	if services.size() == SERVICE_POINTS.size() - 1: services.append("Reforge")
	replace_stale_stock(true)

func replace_stale_stock(migrating: = false):

	for i in shop_stock.size():
		var old: = shop_stock[i]
		if not (migrating and old.id == "reforge"):
			if old.id != "reroll" or old.sold or held_product == i or not rolls_full(): continue
		for product in SHOP_CATALOG:
			if shop_stock.any( func(item): return item.id == product[0]): continue
			var replacement: = {"id": product[0], "name": product[1], "desc": product[2], "base": product[3], "value": product[4], "sold": old.sold}
			if not shop_block_reason(replacement).is_empty(): continue
			shop_stock[i] = replacement
			if held_product == i: held_product = -1
			break

func stock_shop(exclude_current: bool = false):
	var candidates: = []
	for product in SHOP_CATALOG:
		if exclude_current and shop_stock.any( func(item): return item.id == product[0]): continue
		var item: = {"id": product[0], "name": product[1], "desc": product[2],
			"base": product[3], "value": product[4], "sold": false}
		if shop_block_reason(item).is_empty() or item.id in ["heal"]:
			candidates.append(item)
	for element in range(ELEMENTS.size()):
		var id: = "rune_" + str(ELEMENTS[element]).to_lower()
		if exclude_current and shop_stock.any( func(item): return item.id == id): continue
		candidates.append({"id": id, "name": ko(ELEMENTS[element]) + " 결정", "desc": "", "base": 32, "value": element, "sold": false})
	for index in range(candidates.size() - 1, 0, -1):
		var pick: = rng.randi_range(0, index)
		var candidate = candidates[index]
		candidates[index] = candidates[pick]
		candidates[pick] = candidate

	for index in range(candidates.size()):
		var item: Dictionary = candidates[index]
		if str(item.id).begins_with("rune_") and spells.any( func(sp): return sp.element == item.value):
			candidates.remove_at(index)
			candidates.push_front(item)
			break
	shop_stock.assign(candidates.slice(0, 4))

func current_product_price(_id: String, base: int, extra_purchases: = 0) -> int:
	return roundi(shop_price(base) * shop_markup(extra_purchases))

func show_shop_stock():
	replace_stale_stock()
	offer.assign(shop_stock)
	for item in shop_stock:
		if item.id.begins_with("rune_"):
			var current: = element_damage_percent(int(item.value))
			item.desc = "이번 등반 · %s 주문 피해\n+%d%% → +%d%%" % [ko(ELEMENTS[item.value]), current, current + RUNE_DAMAGE_PERCENT] if not item.sold else "이번 등반 · %s 주문 피해 +%d%%p" % [ko(ELEMENTS[item.value]), RUNE_DAMAGE_PERCENT]
		item.cost = current_product_price(item.id, int(item.base))

func toggle_product_hold(index: int):
	if index < 0 or index >= shop_stock.size() or shop_stock[index].sold: return
	held_product = -1 if held_product == index else index
	sfx("tap")

func reroll_shop():
	if state != "service" or not is_shop_service() or gold < shop_reroll_cost(): return
	var cost: = shop_reroll_cost()
	if altar.vouchers > 0:
		altar.vouchers -= 1
		altar.used_vouchers += 1
		shop_receipt = "무료 교체권 사용 · 남은 %d장" % altar.vouchers
	else:
		shop_receipt = "진열 교체   −%d G" % cost
		merchant.reroll_spent += cost
		gold -= cost
	shop_rerolls += 1
	collection.record(self, "reroll")
	var keep: = shop_stock[held_product] if held_product >= 0 else {}
	stock_shop(true)
	if not keep.is_empty():

		shop_stock.pop_back()
		shop_stock.insert(held_product, keep)
	show_shop_stock()

func shop_block_reason(item: Dictionary) -> String:
	if mirror.tools_owned.has(item.id): return "이번 등반에서 보유 중"
	match item.id:
		"reroll":
			if rolls_full(): return "Rerolls full" if options84.english else "새로고침 한도 도달"
		"heal":
			if no_heal: return "회복 불가"
		"shield", "shield_large":
			if room_clear: return "전투 종료"
		"haste", "haste_large":
			if haste >= 2.5: return "시전 속도 최대"
		"armor", "armor_large":
			if armor_reduction(armor) >= 0.65: return "피해 감소 최대"
		"crit":
			if crit_chance >= 0.75: return "치명타 확률 최대"
		"enemy_slow":
			if enemy_mult <= 0.4: return "둔화 최대"
		"leech":
			if no_heal: return "회복 불가"
			if 0.001 * rank46(13) + shop_leech_bonus >= PASSIVE_LEECH_CAP: return "흡혈 최대"
		"shots", "pierce", "orbit", "field":
			if not spells.any( func(spell): return spell.shape == item.value):
				return "%s 주문 필요" % ko(item.value)
		"mastery_fire", "mastery_frost", "mastery_storm", "mastery_poison", "mastery_light", "mastery_dark":
			if not spells.any( func(spell): return int(spell.element) == item.value):
				return "%s 주문 필요" % ko(ELEMENTS[item.value])
	return ""

func buy_shop_item(index: int):
	var item: = shop_stock[index]
	if item.sold or gold < item.cost or not shop_block_reason(item).is_empty(): return
	var value = item.value
	gold -= item.cost
	if item.id.begins_with("mirror_"): mirror.tools_owned[item.id] = true
	if item.id.begins_with("rune_"):
		shop_rune_stacks[int(value)] += 1
		collection.record(self, "rune%d" % int(value))
	match item.id:
		"heal": heal(value)
		"max_hp", "max_hp_large":
			max_hp += value
			heal(value)
		"shield", "shield_large": shield_hp += value
		"armor", "armor_large": armor += value
		"damage", "damage_large": damage_mult += value
		"haste", "haste_large": haste += value
		"move": speed_mult += value
		"enemy_slow": enemy_mult = maxf(0.4, enemy_mult - value)
		"crit": crit_chance = minf(0.75, crit_chance + value)
		"leech": shop_leech_bonus += value
		"xp": run_xp_bonus += value
		"xp_now": settle_xp(value)
		"pickup": pickup_bonus += value
		"gold_gain": shop_gold_bonus += value
		"reroll": rerolls += value
		"revive": revives += value
		"shots", "pierce", "orbit", "field":
			var key: String = {"shots": "shot_bonus", "pierce": "pierce_bonus", "orbit": "size_bonus", "field": "size_bonus"}[item.id]
			for spell in spells:
				if spell.shape == value: spell[key] = int(spell.get(key, 0)) + 1
		"mastery_fire", "mastery_frost", "mastery_storm", "mastery_poison", "mastery_light", "mastery_dark":
			for spell in spells:
				if int(spell.element) == value:
					spell["mastery_bonus"] = int(spell.get("mastery_bonus", 0)) + 1
					break
	finish_shop_purchase(index)

func finish_shop_purchase(index: int):
	if held_product == index: held_product = -1
	var id: String = shop_stock[index].id
	bought_counts[id] = int(bought_counts.get(id, 0)) + 1
	merchant.record(shop_stock[index])
	shop_receipt = "%s   −%d G" % [shop_stock[index].name, shop_stock[index].cost]
	relics.append(shop_stock[index].name)
	shop_stock[index].sold = true
	shop_purchases += 1
	collection.record(self, "buy")
	if shop_stock.all( func(item): return item.sold):
		stock_shop(true)
		shop_receipt += "   ·   새 진열"
		shop_focus = -1
	show_shop_stock()
	state = "service"
	sfx("reward")

func purchase_preview(item: Dictionary) -> String:
	var id: String = item.id
	if id.begins_with("mastery_"):
		var el: int = item.value
		var current: int = mastery(spells)[el]
		return "%s 숙련도 %d → %d" % [ko(ELEMENTS[el]), current, current + 1]
	if id in ["shots", "pierce", "orbit", "field"]:
		var matching: = PackedStringArray()
		for i in range(spells.size()):
			if spells[i].shape == item.value: matching.append(str(i + 1))
		return "적용 슬롯  " + ", ".join(matching) if not matching.is_empty() else ""
	if typeof(item.value) not in [TYPE_INT, TYPE_FLOAT]: return ""
	var v: float = item.value
	var before: float
	var after: float
	var unit: = ""
	match id:
		"heal":
			if hp >= max_hp: return "체력 최대 · 구매 시 즉시 소모"
			before = hp;after = minf(max_hp, hp + v)
		"max_hp", "max_hp_large": before = max_hp;after = max_hp + v
		"shield", "shield_large": before = shield_hp;after = shield_hp + v
		"armor", "armor_large":
			before = 100 * armor_reduction(armor);after = 100 * armor_reduction(armor + v);unit = "% 경감"
		"damage", "damage_large":
			before = 100 * effective_damage85();after = 100 * effective_damage85(damage_mult + v);unit = "%"
		"haste", "haste_large":
			var level_for_preview: int = spells[0].power
			before = cast_period85(level_for_preview);after = cast_period85(level_for_preview, haste + v);unit = "초 · 슬롯 1"
		"move": before = base_walk_speed();after = base_walk_speed(v);unit = "/초"
		"enemy_slow": before = 100 * enemy_mult;after = 100 * maxf(0.4, enemy_mult - v);unit = "%"
		"crit": before = 100 * minf(0.75, crit_chance);after = 100 * minf(0.75, crit_chance + v);unit = "%"
		"leech":
			before = 100 * minf(PASSIVE_LEECH_CAP, rank46(13) * 0.001 + shop_leech_bonus)
			after = minf(PASSIVE_LEECH_CAP * 100, before + v * 100);unit = "%"
		"xp": before = xp_gain_multiplier() * 100;after = xp_gain_multiplier(v) * 100;unit = "%"
		"xp_now": before = xp_progress();after = before + v;unit = " XP"
		"pickup": before = xp_pickup_range();after = before + v
		"gold_gain":
			before = gold_reward(100)
			after = gold_reward(100, v);unit = "%"
		"reroll": before = rerolls;after = before + v;unit = "회"
		"revive": before = revives;after = before + v;unit = "회"
		_: return ""
	return "%s → %s%s" % [combat_notes.number(before), combat_notes.number(after), unit]

func draw_shop():
	cute_button(merchant.ENTRY, "상점 수첩" if touch.enabled else "상점 수첩   B")
	cute_button(SERVICE_CLOSE, "닫기" if touch.enabled else "닫기 · ESC")
	MoonUI.heading(self, 64, "여행 상점")
	var balance: = Rect2(43, 96, 225, 49)
	cute_panel(balance, Color("272441"), Color("72628c"), 19, 1)
	draw_currency_value(balance, Currency.GOLD, str(int(gold)), 25, MOON_GOLD)
	var view_label: = "간단히" if merchant.details else "자세히"
	if options84.english: view_label = "Simple" if merchant.details else "Details"
	cute_button(merchant.DETAIL, view_label + ("" if touch.enabled else "   Tab"))
	var tip: = "구매할 때마다 남은 상품 가격 상승"
	if options84.english: tip = "Remaining items cost more after each purchase"
	if merchant.details:
		tip = ("After one more purchase · +%d%% → +%d%%" if options84.english else "한 번 더 구매하면  ·  기본가 대비 +%d%% → +%d%%") % [shop_purchases * SHOP_MARKUP_PER_PURCHASE, (shop_purchases + 1) * SHOP_MARKUP_PER_PURCHASE]
	if merchant.details or shop_purchases == 0: centered(128, tip, 18, Color("e3dbef"))
	var remaining: = shop_stock.filter( func(item): return not item.sold).size()
	for i in shop_stock.size(): merchant.product(self, i, shop_stock[i], remaining)
	var cost: = shop_reroll_cost()
	var key: = reroll_prefix()
	var reroll_text: = key + "상품 교체    %d G" % cost
	if altar.vouchers > 0: reroll_text = key + "무료 교체    ×%d" % altar.vouchers
	cute_button(SHOP_REROLL_RECT, reroll_text, false, gold >= cost)
	var note: = shop_receipt
	if keyboard.active and note.is_empty() and held_product < 0 and not merchant.details and remaining > 1:
		note = "Space  Buy     F  Lock" if options84.english else "Space  구매     F  상품 고정"
	if held_product >= 0 and note.is_empty(): note = ("%s locked · Only other items refresh" if options84.english else "%s 고정 · 다른 상품만 교체돼요") % shop_stock[held_product].name
	if gold < cost and touch.enabled: note = "%d G 부족" % (cost - gold)
	elif SHOP_REROLL_RECT.has_point(ui_cursor.position):
		note = "교체 후 %d G" % (gold - cost) if gold >= cost else "%d G 부족" % (cost - gold)
	elif note.is_empty() and (merchant.details or remaining == 1): note = "Buy all four to restock" if options84.english else "네 상품을 모두 사면 새 상품이 들어와요"
	text_center_fit(Vector2(640, 677), note, 820, 18, Color("c3dfef"))

func map_event() -> Dictionary:
	var index: = floori((endless_round - 1) / 3.0) if endless_mode else int(stage + room)
	return MAP_EVENTS[posmod(index, MAP_EVENTS.size())]

func start_map_event(index: int):
	if room_clear or active_encounter_index >= 0 or index < 0 or index >= services.size() or services[index] != "Event": return
	altar.reset_encounter()
	double_recharge = 0
	active_encounter_index = index
	var encounter: = map_event()
	var origin: Vector2 = SERVICE_POINTS[index]
	event_remaining = encounter.count
	for i in range(event_remaining):
		spawn_enemy(false, true)
		var enemy: Dictionary = enemies[-1]
		enemy["map_event"] = true
		if encounter.has("form"):
			enemy.erase("familiar")
			enemy.type = encounter.form
			enemy.r = 17 if encounter.form == "Golem" else 11
		enemy.max *= encounter.health
		enemy.hp = enemy.max
		enemy.speed *= encounter.speed
		var spawn_offset: = Vector2(155.0, (i - (event_remaining - 1) * 0.5) * 96.0)
		enemy.p = safe_spawn(origin + spawn_offset)
		burst(enemy.p, 32, Color("d3ace9"))
	announce83(encounter.name)

func start_challenge(index: int):
	if room_clear or active_encounter_index >= 0 or index < 0 or index >= services.size() or services[index] != "Challenge": return
	altar.reset_encounter()
	active_encounter_index = index
	challenge_wave = 1
	spawn_challenge_wave()

func spawn_challenge_wave():
	event_remaining = (3 if challenge_wave == 1 else 5) + stage
	if endless_mode:
		event_remaining += mini(12, floori((endless_round - 1) / 5.0))
	for i in range(event_remaining):
		var side: = (i % 2) if challenge_wave == 1 else (i % 4)
		spawn_enemy(false, true, side, i)
		var enemy: Dictionary = enemies[-1]
		enemy["map_event"] = true
		var locator: Vector2 = player + Vector2.from_angle(side * TAU / (2.0 if challenge_wave == 1 else 4.0)) * 220.0
		locator += Vector2(0, (posmod(i, 5) - 2) * 25.0)
		var arena: Rect2 = (INTRO_ROOM_BOUNDS if is_intro_cellblock() else WIDE_ARENA).grow(-40.0)
		locator = safe_spawn(locator.clamp(arena.position, arena.end))
		if locator.distance_squared_to(player) >= 100.0 * 100.0:
			enemy.p = locator
		if challenge_wave == 2:
			enemy.speed *= 1.2
		spawn_motes81(enemy.p, Color("f1a281"), 6, false)

func claim_map_event():
	if active_encounter_index < 0 or event_remaining > 0 or challenge_wave == 1: return
	var encounter: = map_event()
	var result: = ""
	var before: int = gold
	if challenge_wave == 2:
		gain_gold(24 + stage * 4)
		var earned: = receive_xp(8 + stage * 2)
		result = "+%d G · 경험치 +%d" % [gold - before, earned]
		loot_count += 1
		if altar.time_left > 0:
			altar.charge(self, true)
			result += " · R 연속 방출 ×2"
	elif encounter.has("charge"):
		altar.charge(self, true)
		result = "R 연속 방출 ×2"
	elif encounter.has("reroll"):
		result = give_free_roll()
	elif encounter.has("cooldown"):
		result = altar.shorten(self, encounter.cooldown)
	elif encounter.has("gold"):
		gain_gold(encounter.gold)
		result = "골드 +%d" % (gold - before)
	elif encounter.has("xp"):
		result = "경험치 +%d" % receive_xp(encounter.xp)
	elif encounter.has("shield"):
		shield_hp += float(encounter.shield)
		result = "보호막 +%d" % encounter.shield
	if challenge_wave == 0 and altar.crossed:
		result += " · " + altar.grant(self)
	services[active_encounter_index] = ""
	active_encounter_index = -1
	challenge_wave = 0
	altar.reset_encounter()
	announce83(result)
	sfx("reward")

func open_service(kind: String):
	if kind == "Reforge":
		book_reforge = false
		pending_door = -1
		state = "reforge_slot"
		return
	if kind == "Event":
		var index: = services.find(kind)
		if index >= 0: start_map_event(index)
		return
	special_offer83 = false
	pending_door = services.find(kind)
	offer.clear()
	match kind:
		"Shop":
			shop_receipt = ""
			first_climb.done(self, "shop")
			shop_focus = -1
			if shop_stock.is_empty(): stock_shop()
			show_shop_stock()
		"Contract":
			offer = [{"name": "피의 계약", "desc": "공격 +45%p(중복 +12%p) · 분신 탄막 강화", "cost": 0, "id": "blood"}, {"name": "시간의 균열", "desc": "시전 +30%p(중복 +8%p) · 분신 가속", "cost": 0, "id": "time"}, {"name": "공허의 서약", "desc": "공격 +35%p(중복 +12%p) · 분신 체력 강화", "cost": 0, "id": "hollow"}]
		"Rest":
			offer = [{"name": "휴식", "desc": "체력 35 회복", "cost": 0, "id": "rest"}, {"name": "명상", "desc": "모든 마법 레벨 +1", "cost": 0, "id": "rune"}, {"name": "탐색", "desc": "골드 15 획득", "cost": 0, "id": "search"}]
	state = "service"

func select_service(i: int):
	if state != "service" or i < 0 or i >= offer.size(): return
	var item = offer[i]
	if is_shop_service():
		buy_shop_item(i)
		return
	if gold < item.cost or essence83 < int(item.get("essence83", 0)): return
	gold -= item.cost
	match item.id:
		"book_power":
			damage_mult += 0.3
			enemy_mult += 0.12
		"book_haste":
			haste += 0.28
			damage_mult = maxf(0.5, damage_mult - 0.12)
		"book_life":
			max_hp = maxf(20.0, max_hp * 0.85)
			hp = minf(hp, max_hp)
			for slot in range(spells.size()):
				if spells[slot].power < SPELL_POWER_CAP: device.upgrade(self, slot)
		"device_voucher":
			essence83 -= int(item.get("essence83", 0))
			device.upgrade(self, -1)
		"blood_heal":
			essence83 -= 8
			heal(30.0)
		"blood_max":
			essence83 -= 14
			max_hp += 10.0
			hp += 10.0
		"blood_power":
			essence83 -= 10
			hp = maxf(1.0, hp - 20.0)
			device.upgrade(self, device.weakest(self))
		"blood":
			damage_mult += 0.12 if "blood" in contracts else 0.45
			contracts.append("blood")
		"time":
			haste += 0.08 if "time" in contracts else 0.3
			contracts.append("time")
		"hollow":
			damage_mult += 0.12 if "hollow" in contracts else 0.35
			contracts.append("hollow")
		"rune":
			for spell in spells: spell.power = mini(SPELL_POWER_CAP, spell.power + 1)
		"rest": heal(35.0 * (1.0 + 0.06 * rank46(34)))
		"search": gain_gold(15)
	relics.append(item.name)
	if special_offer83:
		helper.start(self)
		gimmick_used83 = true
		special_offer83 = false
		if stage == 1:
			device.copies = 2
			device_pulses = 2
			device_clock = 0.0
		elif stage == 2:
			device.ward = device.WARD_CAP
			shield_hp += 20.0
			var origin: = gimmick_position83()
			for enemy in enemies:
				if enemy.p.distance_squared_to(origin) < 310.0 * 310.0:
					damage_with_leech(enemy, enemy.max * (0.1 if enemy.boss else 0.3), 0.0)
			add_spell_visual(origin, 0, "field", 310.0, 0.65)
	if pending_door >= 0 and pending_door < services.size(): services[pending_door] = ""
	pending_door = -1
	offer.clear()
	state = "play"
	sfx("reward")

var meta_catalog_order: Array = ELEMENT_RANK_IDS.duplicate()

func read_meta_snapshot(path: String) -> Dictionary:
	return climb_save.read(path)

func saved_ids(values, limit: int) -> Array:

	var result: = []
	if values is Array:
		for value in values:
			if typeof(value) not in [TYPE_INT, TYPE_FLOAT]: continue
			var id: = int(value)
			if value == id and id >= 0 and id < limit and id not in result: result.append(id)
	return result

func load_meta():
	meta_catalog_order = ELEMENT_RANK_IDS.duplicate()
	for index in range(META_NAMES.size()):
		if index not in ELEMENT_RANK_IDS: meta_catalog_order.append(index)
	climb_save.initialize()
	var signed_files: = FileAccess.file_exists(META_SAVE) or FileAccess.file_exists(META_SAVE + ".bak")
	var source: String = META_SAVE if signed_files or FileAccess.file_exists(climb_save.KEY) else climb_save.LEGACY
	var loaded: = false
	var converted_goals: = false
	for path in [source, source + ".bak", META_SAVE + ".tmp"]:
		var parsed: = read_meta_snapshot(path)
		if parsed.is_empty(): continue
		for key in meta:
			if parsed.has(key): meta[key] = parsed[key]
		converted_goals = collection.retire_pairs(self, parsed)
		climb_save.recovered = path != source
		loaded = true
		break
	climb_save.blocked = not loaded and (signed_files or FileAccess.file_exists(climb_save.KEY) or FileAccess.file_exists(source) or FileAccess.file_exists(source + ".bak"))
	climb_save.failed = climb_save.blocked

	for currency in ["shards", "cores", "sanctuary_gold"]:
		meta[currency] = int(meta[currency])
	climb_save.floor_no = climb_save.unpack(self).get("floor", 0)
	collection.rewards.normalize(self)
	meta.viewed_homecomings = saved_ids(meta.viewed_homecomings,8)
	meta.perks46 = saved_ids(meta.perks46, PERK_NAMES.size())
	if not meta.lessons is Dictionary: meta.lessons = {}

	if loaded and meta.lessons.is_empty() and meta.endless_journal.size() >= 3:
		for key in ["walk", "shop", "compare", "summon", "swap", "merge", "cast", "result"]: meta.lessons[key] = true
	if not meta.seen_cues is Dictionary: meta.seen_cues = {}
	forge.normalize(self)
	meta.equipped46 = saved_ids(meta.equipped46, PERK_NAMES.size())
	meta.used_ults = saved_ids(meta.used_ults, ULT_NAMES.size())
	if int(meta.endless_best_floor) > 2 * TOWER_SPAN or int(meta.endless_best_round) >= 2 * TOWER_SPAN or int(meta.archipelago_best) > TOWER_SPAN: meta.spire_unlocked = true
	if int(meta.endless_best_floor) > 3 * TOWER_SPAN or int(meta.endless_best_round) >= 3 * TOWER_SPAN or int(meta.archipelago_best) > 2 * TOWER_SPAN or int(meta.spire_best) > TOWER_SPAN: meta.tower_crowned = true
	if int(meta.endless_best_floor) > TOWER_SPAN or int(meta.endless_best_round) >= TOWER_SPAN: meta.archipelago_unlocked = true
	if int(meta.endless_best_round) > 0:
		meta.endless_best_floor = maxi(int(meta.endless_best_floor), int(meta.endless_best_round) + 1)
	if not meta.royal_claims is Dictionary: meta.royal_claims = {}
	if not meta.high_best is Array or meta.high_best.size() != 2: meta.high_best = [0, 0]
	if meta.royal_claims.has("5"): meta.ink_crowned = true
	skins.normalize(self)
	if meta.ink_crowned or meta.royal_claims.has("4") or int(meta.high_best[1]) > 0: meta.sky_crowned = true
	if meta.sky_crowned or meta.royal_claims.has("3") or int(meta.high_best[0]) > 0: meta.dream_crowned = true
	if meta.dream_crowned or meta.royal_claims.has("2") or int(meta.dream_best) > 0: meta.tower_crowned = true
	if meta.tower_crowned: meta.spire_unlocked = true
	if meta.spire_unlocked: meta.archipelago_unlocked = true
	skins.staff.restore(meta)
	if not meta.heard_signals is Dictionary: meta.heard_signals = {}
	if not meta.restored_days is Dictionary: meta.restored_days = {}
	if not meta.clone_stats is Dictionary: meta.clone_stats = {}
	if not meta.endless_journal is Array: meta.endless_journal = []
	memory_lord.restore(self)
	meta.climb_percent = clampi(int(meta.climb_percent), 75, 200) if typeof(meta.climb_percent) in [TYPE_INT, TYPE_FLOAT] else 100
	for entry in meta.endless_journal:
		if entry is Dictionary and entry.get("build") is Array:
			for icon in entry.build:
				if icon is Array and icon.size() >= 3 and typeof(icon[2]) in [TYPE_FLOAT, TYPE_INT]:
					meta.highest_spell = maxi(int(meta.highest_spell), int(icon[2]))
	var selected: Array[int] = []
	var candidates: Array = meta.starter_selection.duplicate() if meta.starter_selection is Array else []
	for candidate in candidates:
		if typeof(candidate) not in [TYPE_INT, TYPE_FLOAT]: continue
		var index: = int(candidate)
		if index >= 0 and index < START_NAMES.size():
			selected.append(index)
			if selected.size() == 4: break
	for fallback in [int(meta.start)] + range(START_NAMES.size()):
		if selected.size() == 4: break
		if fallback >= 0 and fallback < START_NAMES.size() and fallback not in selected: selected.append(fallback)
	meta.starter_selection = selected
	if not meta.kit_attack_types is Array: meta.kit_attack_types = []
	meta.kit_attack_types.resize(4)
	for slot in range(4):
		if meta.kit_attack_types[slot] not in ATTACK_TYPES: meta.kit_attack_types[slot] = ""
	if meta.solo_attack_type not in ATTACK_TYPES: meta.solo_attack_type = ""
	while meta.unlocked.size() < START_NAMES.size(): meta.unlocked.append(false)
	meta.sanctuary_gold = maxi(0, int(meta.sanctuary_gold))
	if meta.starter_kit_unlocked:
		meta.unlocked.resize(START_NAMES.size())
		meta.unlocked.fill(true)
	else:
		meta.starter_kit_active = false
	if not meta.mirror_medals is Array: meta.mirror_medals = []
	if not meta.mirror_drills is Dictionary: meta.mirror_drills = {}
	if not meta.mirror_unlocks is Array: meta.mirror_unlocks = []
	var normalized: Array[int] = []
	for saved in meta.mirror_unlocks:
		if typeof(saved) in [TYPE_INT, TYPE_FLOAT] and int(saved) >= 0 and int(saved) < mirror.CHARMS.size() and int(saved) not in normalized: normalized.append(int(saved))
	meta.mirror_unlocks = normalized
	meta.mirror_charm = int(meta.mirror_charm) if typeof(meta.mirror_charm) in [TYPE_INT, TYPE_FLOAT] and int(meta.mirror_charm) in normalized else -1
	if not meta.history is Array: meta.history = []
	if not meta.endings is Array: meta.endings = []
	for rec in meta.history:
		var ending: String = rec.get("ending", "")
		if not ending.is_empty() and ending not in meta.endings:
			meta.endings.append(ending)
	while meta.ranks.size() < META_NAMES.size(): meta.ranks.append(0)
	for i in range(META_NAMES.size()): meta.ranks[i] = clampi(int(meta.ranks[i]), 0, META_CAP[i])
	if not meta.migration46:
		for old in range(1, 4):
			var new_id = [0, 17, 8, 18][old]
			if meta.perks[old] and not new_id in meta.perks46: meta.perks46.append(new_id)
			if int(meta.perk) == old: meta.equipped46 = [new_id]
		for rec in meta.history:
			if rec.get("won", false):
				meta.wins += 1
				if int(rec.get("difficulty", 0)) == 2: meta.hard_wins += 1
			var converted = rec.duplicate(true)
			migrate_ults(converted)
			for u in converted.get("ultimates", []):
				if not u in meta.used_ults: meta.used_ults.append(u)
			for sp in rec.get("spells", []): meta.highest_spell = maxi(int(meta.highest_spell), int(sp.get("power", 1)))
		meta.migration46 = true
		for i in [8, 9, 17, 18]:
			if not i in meta.perks46: meta.perks46.append(i)
		save_meta()
	elif converted_goals or not signed_files or climb_save.recovered:
		save_meta()

func save_meta():
	climb_save.failed = true
	var encoded: = climb_save.encode(meta)
	if encoded.is_empty(): return

	var temp: = META_SAVE + ".tmp"
	var file: = FileAccess.open(temp, FileAccess.WRITE)
	if not file or not file.store_string(encoded):
		push_warning("등반 기록을 저장하지 못했습니다")
		return
	file.flush()
	var error: = file.get_error()
	file.close()
	if error != OK or read_meta_snapshot(temp).is_empty():
		push_warning("등반 기록을 확인하지 못했습니다")
		return
	var dir: = DirAccess.open("user://")
	if not read_meta_snapshot(META_SAVE).is_empty():
		if dir.rename(META_SAVE, META_SAVE + ".bak") != OK:
			push_warning("등반 기록을 백업하지 못했습니다")
			return
	if dir.rename(temp, META_SAVE) != OK:
		push_warning("등반 기록을 교체하지 못했습니다")
		return
	climb_save.failed = false
	collection.bests_dirty = false

func menu_button(r: Rect2, title: String, detail: String, active: bool = true):
	cute_button(r, title, false, active, detail)

func draw_menu_backdrop():
	draw_target.draw_set_transform(Vector2.ZERO)
	MoonUI.backdrop(self)

var rounded_ui: = StyleBoxFlat.new()

func cute_panel(r: Rect2, fill: Color, border: Color, radius: int = 18, stroke: int = 2):
	rounded_ui.set_corner_radius_all(mini(radius, floori(minf(r.size.x, r.size.y) * 0.5)))
	rounded_ui.corner_detail = 6
	rounded_ui.set_border_width_all(stroke)
	rounded_ui.bg_color = fill
	rounded_ui.border_color = border
	draw_target.draw_style_box(rounded_ui, r)

func draw_hover_rim(r: Rect2, radius: int, available: bool = true):
	var edge: = Color("ffe5a8") if available else Color("ab99b8")
	cute_panel(r.grow(2), Color.TRANSPARENT, Color("402745"), radius + 2, 2)
	cute_panel(r, Color.TRANSPARENT, edge, radius, 3)
	if available:
		var tip: = Vector2(r.position.x + 5, r.get_center().y)
		draw_target.draw_colored_polygon(PackedVector2Array([tip - Vector2(3, 6), tip + Vector2(4, 0), tip + Vector2(-3, 6)]), edge)

const MOON_GOLD: = Color("ffda8d")
const MOON_TEXT: = Color("fff3d6")
const MOON_BLUE: = Color("93ddff")

const BUTTON_INK: = Color("3d2334")
const BUTTON_TEXT: = Color("faf7ff")

func button_hot(r: Rect2) -> bool:
	if touch.enabled: return touch.menu >= 0 and not touch.scrolling and r.has_point(touch.down) and r.has_point(touch.last)
	return r.has_point(ui_cursor.position)


func button_face(r: Rect2, primary: bool, hot: bool, enabled: = true, danger: = false) -> Rect2:
	hot = hot and enabled
	var down: = hot and (touch.enabled or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))
	var radius: = clampi(roundi(r.size.y * 0.36), 12, 24)
	var face: = r
	face.position.y += 2 if down else (-2 if hot else 0)
	var fill: = Color("ffce7e") if primary else Color("332a53")
	var edge: = Color("fff4c9") if primary else Color("8672a9")
	if hot:
		fill = Color("ffe6a6") if primary else Color("514172")
		edge = Color("ffffed") if primary else MOON_GOLD
	if danger:
		fill = Color("593d49") if hot else Color("352940")
		edge = Color("ffc48b") if hot else Color("86616a")
	if hot:
		cute_panel(face.grow(4), Color(edge, 0.16), Color.TRANSPARENT, radius + 4, 0)
	if not enabled:
		cute_panel(r, Color("2a2840"), Color("45405d"), radius, 1)
		return r
	if not down:
		cute_panel(Rect2(r.position + Vector2(0, 4), r.size), Color("100e26c4"), Color.TRANSPARENT, radius, 0)
		cute_panel(Rect2(r.position + Vector2(0, 2), r.size), Color("a96543") if primary else Color("211636"), Color.TRANSPARENT, radius, 0)
	cute_panel(face, fill, edge, radius, 2 if hot or primary else 1)
	if face.size.y >= 45:
		var y: = face.position.y + 4
		draw_target.draw_line(Vector2(face.position.x + radius, y), Vector2(face.end.x - radius, y), Color(edge, 0.65 if primary else 0.27), 1)
	return face


func moon_frame(r: Rect2, active: bool, hot: bool, enabled: bool = true, depth: int = 3):
	hot = hot and enabled and ( not touch.enabled or button_hot(r))
	var fill: = Color("533854") if active else Color("2b2548")
	var edge: = MOON_GOLD if active else Color("645489")
	if hot:
		fill = fill.lightened(0.11)
		edge = MOON_BLUE
	if depth > 0 and enabled: cute_panel(Rect2(r.position + Vector2(0, depth), r.size), Color("100f25"), Color.TRANSPARENT, 16, 0)
	cute_panel(r, fill if enabled else Color("201e33"), edge if enabled else Color("454359"), 16, 2 if active or hot else 1)

func button_arrow(pos: Vector2, ink: Color, left: = false):
	var side: float = -1 if left else 1
	draw_target.draw_polyline(PackedVector2Array([pos + Vector2(-4 * side, -7), pos + Vector2(3 * side, 0), pos + Vector2(-4 * side, 7)]), ink, 2.6, true)

func cute_button(r: Rect2, title: String, featured: bool = false, enabled: bool = true, detail: String = "", danger: = false):
	if touch.enabled: title = title.trim_suffix(" · ESC").trim_suffix(" · Esc")
	var back: = title in ["성소로 돌아가기", "마법 편성으로", "돌아가기", "돌아가기 · ESC", "상점으로 · Esc", "상점으로", "Back", "닫기", "닫기 · ESC", "닫기 · Esc"]
	if back and r.position.y < 90 and r.size.x >= 130:
		var hot: = button_hot(r) and enabled
		var tint: = MOON_GOLD if hot else Color("ded3f9")
		cute_panel(r, Color("443556") if hot else Color("201b3bcc"), tint if hot else Color("6c5b88"), 14, 2 if hot else 1)
		button_arrow(Vector2(r.position.x + 21, r.get_center().y), tint, true)
		text_center_fit(r.get_center() + Vector2(10, 6), title, r.size.x - 46, 17, tint)
		return
	var primary: = featured and not back
	var face: = button_face(r, primary, button_hot(r), enabled, danger)
	var ink: = Color("ffd3aa") if danger else BUTTON_INK if primary else BUTTON_TEXT
	if not enabled: ink = Color("a7a1bd")
	var size: = 20 if primary and r.size.y >= 50 else 17
	var center: = face.get_center()
	var key: = detail in ["Esc", "ESC", "Enter", "Tab", "Q", "F5"]
	if back:
		button_arrow(Vector2(face.position.x + 23, center.y), ink, true)
		center.x += 10
	var width: = r.size.x - (48 if back else 24)
	if key and not touch.enabled:
		var w: = 60 if detail == "Enter" else 44
		var shift: = 24 if r.size.x < 330 else 0
		center.x -= shift
		width = r.size.x - 2 * (w + 24 - shift)
		var badge: = Rect2(face.end.x - w - 14, center.y - 13, w, 26)
		cute_panel(badge, Color(ink, 0.12), Color.TRANSPARENT, 9, 0)
		text_center_fit(badge.get_center() + Vector2(0, 5), detail, w - 4, 14, ink)
	var sub: = not detail.is_empty() and not key
	text_center_fit(center + Vector2(0, -4 if sub else roundf(size * 0.35)), title, maxf(width, 44), size, ink)
	if sub:
		text_center_fit(center + Vector2(0, 18), detail, r.size.x - 26, 14, ink if primary else Color("d2c9eb"))

func draw_pixel_title():
	title_menu.draw(self)
	if title_more_open:
		draw_target.draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.046, 0.09, 0.78))
		MoonUI.page(self, Rect2(413, 193, 454, 338))
		MoonUI.heading(self, 239, "더 보기", 25, 212)
		cute_button(TITLE_ARCHIVE, "등반 일지")
		cute_button(TITLE_GRIMOIRE, "마도서")
		cute_button(TITLE_QUIT, "게임 종료", false, true, "", true)
		cute_button(TITLE_BACK, "돌아가기")

func draw_menu():
	var items: = sanctuary.ids(self) if state in ["meta", "loadout"] else []
	if state == "title":
		draw_pixel_title()
		return
	draw_menu_backdrop()
	if state == "loadout" and sanctuary.choosing:
		sanctuary.draw_recipes(self)
		return
	if state in ["meta", "loadout"]:
		sanctuary.header(self, items)
	elif state != "archive" and not (endless_mode and state == "dead"):
		draw_target.draw_texture_rect(WORDMARK, Rect2(525, 0, 230, 77), false)
		draw_wallet()
	if endless_mode and state == "dead":
		var en: bool = options84.english
		var chest: = chest_retry_available()
		var reunion: bool = not retired and not spells.is_empty() and not meta.endless_journal.is_empty() and not meta.endless_journal[0].get("won", false)
		MoonUI.page(self, Rect2(138, 54, 1004, 639))
		if reunion:
			past_mage.draw_invitation(self)
		else:
			MoonUI.heading(self, 137, "등반 정산 완료" if retired else "등반 결과", 34)
		var detail: = ("Best streak  %d" if en else "최고 연속 처치  %d") % rhythm.peak
		if echo_best_line >= 2:
			detail = ("Pierced %d in one swap" if en else "교대 한 번에 %d마리 관통") % echo_best_line
		for foe in enemies:
			if foe.boss and foe.hp > 0:
				var name_tag: String = boss_title()
				detail += "    ·    %s  HP %d%% 남음" % [name_tag, ceili(100.0 * foe.hp / foe.max)]
				break
		var recap: = cues.recap(elapsed) if not retired else ""
		if not recap.is_empty():
			text_center_fit(Vector2(640, 181), detail, 700, 14, Color("a7f6cf"))
			text_center_fit(Vector2(640, 207), recap, 700, 17, Color("ffb6ac"))
		else: centered(198, detail, 18, Color("a7f6cf"))
		var stats: = [["도달 층", "%d층" % tower_floor()], ["처치", str(kills)], ["최고 기록", "%d층" % best_tower_floor()]]
		if show_score_parts:
			var breakdown: = score_parts()
			for i in range(breakdown.size()):
				var part: Array = breakdown[i]
				var tile: = Rect2(286 + (i % 3) * 242, 220 + floori(i / 3.0) * 58, 224, 54)
				cute_panel(tile, Color("302740"), Color("806c91"), 14)
				label_fit(tile.position + Vector2(12, 33), part[0], 94, 16, Color("ddcbe5"))
				text_center_fit(tile.position + Vector2(158, 34), "+%d" % part[1], 100, 19, Color("ffdeb1"))
		var with_legacy: = past_mage.inherited >= 0 and not show_score_parts
		if with_legacy: past_mage.draw_report(self, Rect2(862, 222, 235, 124), past_mage.report())
		for i in range(0 if show_score_parts else stats.size()):
			var bounds: = Rect2(183 + 226 * i, 222, 206, 124) if with_legacy else Rect2(286 + 242 * i, 222, 224, 124)
			cute_panel(bounds, Color("2c2346") if i != 0 else Color("382844"), Color("755b91") if i != 0 else Color("ba9260"), 18, 1)
			var middle: = bounds.get_center() - Vector2(0, 7)
			draw_target.draw_line(middle - Vector2(72, 0), middle + Vector2(72, 0), Color("655079"), 1)
			MoonUI.glint(self, middle, 4, MOON_GOLD)
			text_center_fit(bounds.get_center() + Vector2(0, -21), stats[i][0], 190, 18, Color("d1bbdc"))
			text_center_fit(bounds.get_center() + Vector2(0, 39), stats[i][1], 190, 38, Color("ffdfac"))
		centered(378, ("점수 %d점 · 보상 %d%%" % [run_score, roundi(run_difficulty * 100)]) if show_score_parts else "%d점" % run_score, 22, Color("e6cdea"))
		cute_button(RESULT_SCORE, "기록 보기" if show_score_parts else "점수 내역")
		draw_run_rewards(420)
		var record_label: = "최고 점수 %d점" % meta.endless_best_score
		if run_score > previous_best_score:
			record_label = "첫 점수 기록" if previous_best_score == 0 else "최고 점수 경신 · +%d점" % (run_score - previous_best_score)
		if show_score_parts and meta.endless_journal.size() > 1:
			var prior: Dictionary = meta.endless_journal[1]
			record_label += "   ·   직전 등반 대비 %+d점" % (run_score - int(prior.score))
		if show_score_parts or run_score > previous_best_score: centered(457, record_label, 17, Color("ffdfaa"))
		cute_button(RESULT_STATS, "최종 빌드")
		var retry_label := ("Retry · %d shards" if en else "재도전 · 파편 %d개") % title_menu.ENTRY_COSTS[start_region()]
		if chest:
			var upper_start := start_region() > 0
			cute_button(RESULT_CHEST, ("Change ultimate" if en else "궁극기 변경") if upper_start else ("Choose a chest" if en else "다른 상자 고르기"))
			cute_button(RESULT_RETRY, retry_label if upper_start else ("Retry · Same chest" if en else "같은 상자로 재도전"), true, true, "Enter")
			draw_fusion_icon(RESULT_RETRY.get_center() - Vector2(159, 0), chest_ult, 40)
			cute_button(RESULT_EDIT, "마법 편성")
			cute_button(RESULT_LOG, "등반 일지")
		else:
			cute_button(RESULT_KIT, "마법 편성")
			cute_button(RESULT_RETRY, retry_label if start_region() > 0 else "다시 등반", true, true, "Enter")
			cute_button(JOURNAL_OPEN, "등반 일지")
		first_climb.draw_result(self)
		if show_score_parts: tower_echo.results(self)
		else: collection.rewards.result(self)
		if reunion and not show_score_parts:
			cues.draw_retry_tip(self)
			return
		var memory_box: = Rect2(864, 556, 235, 113)
		cute_panel(memory_box, Color("32263d"), Color("ca9f78"), 18, 1)
		text_center_fit(Vector2(981, 581), "다음 등반 · 과거의 나", 215, 16, Color("ffda92"))
		for i in range(spells.size()):
			draw_skill_icon(Vector2(981 + (i - (spells.size() - 1) * 0.5) * 45, 610), int(spells[i].element), spells[i].shape, 34)
		var preview: = "첫 분신 소환과 보스전에 합류"
		if not retired and not meta.endless_journal.is_empty() and not meta.endless_journal[0].get("won", false):
			preview = ("F%d · Memory Room" if options84.english else "%d층 기억의 방 · 결투 또는 협력") % tower_floor()
		text_center_fit(Vector2(981, 651), preview, 217, 14, Color("f2deef"))
		return
	if state == "archive":
		MoonUI.heading(self, 62, "기억의 회랑")
		cute_button(JOURNAL_BACK, "돌아가기")
		cute_button(ARCHIVE_LORE, "연구 기록" if touch.enabled else "연구 기록   F")
		if meta.history.is_empty():
			MoonUI.medallion(self, Vector2(640, 264), 63, MOON_GOLD)
			title_menu.icon(self, Vector2(640, 264), UPGRADE_PIXEL_ICONS, UPGRADE_ICON_KEYS.find("study"), 84)
			centered(388, "아직 기록된 여정이 없습니다", 22, MOON_TEXT)
		else:
			archive_index = clampi(archive_index, 0, meta.history.size() - 1)
			var rec = meta.history[archive_index]
			var ss = rec.get("spells", [])
			MoonUI.page(self, Rect2(260, 151, 760, 384))
			var record_title: String = rec.get("ending", "격파 완료" if rec.get("defeated", false) else "미격파")
			centered(225, "제 %d대 분신  ·  %s" % [int(rec.id), record_title], 25, Color("e2e5ec"))
			centered(260, "레벨 %d · 점수 %d · 계약 %d개 · %.0f초" % [int(rec.level), int(rec.score), rec.get("contracts", []).size(), float(rec.get("seconds", 0.0))], 18)
			for i in range(ss.size()):
				var sp = ss[i]
				var yy = 298 + i * 42
				draw_skill_icon(Vector2(305, yy - 8), int(sp.element), str(sp.shape), 36.0)
				label_fit(Vector2(340, yy), "%s · %s · %s / 위력 %d" % [ko(sp.shape), ko(ELEMENTS[int(sp.element)]), ko(sp.effect), int(sp.power)], 650, 19, Color.WHITE)
			cute_button(Rect2(95, 325, 140, 60), "이전", false, archive_index > 0)
			cute_button(Rect2(1045, 325, 140, 60), "다음", false, archive_index < meta.history.size() - 1)
	elif state == "meta":
		cute_button(skins.OPEN, "Crystals" if options84.english else "보석 상점")
		cute_button(upgrade_guide.OPEN, "추천 강화" if upgrade_guide.selected < 0 else upgrade_guide.BUILDS[upgrade_guide.selected][0])
		for j in range(catalog_rows() * 2):
			var pos: = meta_top_row * 2 + j
			if pos >= items.size(): break
			var i: = int(items[pos])
			var rank: = rank46(i)
			var cost: = meta_price(i)
			var price: = "최대 강화" if rank >= META_CAP[i] else str(cost)
			var element: = ELEMENT_RANK_IDS.find(i)
			var detail: = permanent_bonus_preview(i, rank)
			if i == 23 and rank < META_CAP[i]:
				var first: Dictionary = starting_spells(meta.starter_kit_unlocked and meta.starter_kit_active, meta.equipped46)[0]
				detail = "첫 주문 Lv.%d → %d" % [first.power, first.power + 1]
			var r: = meta_rect(j)
			draw_sanctuary_item(r, META_NAMES[i], detail, price, META_ICONS[i], rank < META_CAP[i] and meta.shards >= cost, Currency.NONE if rank >= META_CAP[i] else Currency.SHARD, cost - int(meta.shards), element)
			draw_rank_gauge(r.position + Vector2(96, 105), rank, META_CAP[i])
			if upgrade_guide.selected >= 0 and i in upgrade_guide.path_ids(upgrade_guide.selected):
				cute_panel(r, Color.TRANSPARENT, Color("f9cc8f"), 18, 2)
			if not sanctuary.filtering and r.has_point(ui_cursor.position) and menu_notice.is_empty():
				var hint: String = upgrade_guide.HINTS[i]
				var bulk: = upgrade_quote(i, true)
				if not touch.enabled and bulk.x > 1:
					hint += "    ·    Shift+%s  %d단계 강화  %d 파편" % ["Space" if keyboard.active else "클릭", bulk.x, bulk.y]
				centered(684, hint, 18, Color("e8dfff"))
		draw_catalog_end()
	elif state == "loadout":
		if sanctuary.expanded:
			sanctuary.chip(self, forge.EXPAND, "장착  %d / %d점    ·    %s" % [perk_points(), perk_budget(), "한도 확장 +" if meta.legacy_capacity < 2 else "확장 완료"], false)
			for j in range(8):
				var pos: = perk_top_row * 2 + j
				if pos >= items.size(): break
				forge.card(self, perk_rect(j), int(items[pos]))
			draw_catalog_end()
		else:
			sanctuary.loadout(self)
			if meta.starter_kit_active:
				cute_button(KIT_MODE_RECT, "마법 1개로 전환")
				sanctuary.slots(self)
	else:
		var accent = Color("9ad9bd") if state == "win" else Color("d78a9e")
		var story_complete: bool = state == "win" and bool(legacy.get("won", false)) and legacy.get("journey", "") == "스토리" and not practice_result
		centered(151, STORY_ENDING if story_complete else ("과거의 나를 쓰러뜨렸다" if state == "win" else "여정이 끝났다"), 34, accent)
		if story_complete:
			centered(630, STORY_ENDING_TEXT, 18, Color("e8d5ed"))
		panel(Rect2(250, 178, 780, 118), accent)
		centered(210, "최종 점수", 17, Color("aeb8c7"))
		centered(270, str(run_score), 52, Color("f3dfb7"))
		var stats: = [["처치", kills], ["정예", elite_kills], ["보스", bosses_killed], ["도달 전투", rooms_cleared + (0 if state == "win" else 1)], ["전투 완료", rooms_cleared], ["속성 연계", reaction_count]]
		for i in range(stats.size()):
			var r = Rect2(250 + (i % 3) * 264, 310 + floori(i / 3.0) * 66, 252, 58)
			panel(r, accent)
			label_fit(r.position + Vector2(15, 24), stats[i][0], 120, 15, Color("aeb8c7"))
			text_center_fit(r.position + Vector2(185, 37), str(stats[i][1]), 112, 25, Color("f3dfb7"))
		draw_run_rewards(454)
		label_fit(Vector2(934, 454), "전리품 %d" % loot_count, 120, 16, Color("d3c6da"))
		if not endless_mode: centered(585, "전투 %.0f초 · 받은 피해 %.0f · 궁극기 %d회" % [elapsed, damage_taken, ult_uses], 18, Color("d7b675"))
		menu_button(Rect2(430, 480, 420, 70), "성소로 귀환", "Enter  ·  획득 재화 저장 완료")
	if menu_notice != "": centered(685, menu_notice, 17, Color("d8b77a"))
	if state == "loadout" and forge.selected != -1: forge.draw(self)
	if state == "meta" and sanctuary.filtering: sanctuary.filters(self)

const KIT_MODE_RECT: = Rect2(71, 110, 178, 72)

func kit_slot_rect(slot: int) -> Rect2:
	return Rect2(262 + slot * 240, 110, 228, 72)

func menu_click(p: Vector2, bulk: bool = false):
	if state == "loadout":
		if forge.selected != -1:
			forge.click(self, p)
			return
		if sanctuary.expanded and forge.EXPAND.has_point(p):
			forge.selected = forge.CAPACITY
			return
		if sanctuary.expanded:
			var perks: = sanctuary.ids(self)
			for j in range(8):
				var pos: = perk_top_row * 2 + j
				if pos >= perks.size(): break
				var i: = int(perks[pos])
				if perk_rect(j).has_point(p):
					forge.selected = i
					return
			return
	var items: = sanctuary.ids(self) if state in ["meta", "loadout"] else []
	menu_notice = ""
	if state == "title":
		if title_more_open:
			if TITLE_BACK.has_point(p):
				title_more_open = false
			elif TITLE_ARCHIVE.has_point(p):
				title_more_open = false
				open_journal("title")
			elif TITLE_GRIMOIRE.has_point(p):
				title_more_open = false
				grimoire_return = "title"
				grimoire_at_shrine = false
				recipe_filter = -1
				reaction_page = false
				state = "grimoire"
			elif TITLE_QUIT.has_point(p):
				get_tree().quit()
			return
		if climb_save.floor_no > 0 and title_menu.NEW.has_point(p): title_menu.new_run(self)
		elif title_menu.START.has_point(p) and (climb_save.floor_no == 0 or p.x < 1004): title_menu.start(self)
		elif title_menu.BUILD.has_point(p):
			sanctuary.expanded = false
			sanctuary.editing = false
			state = "loadout"
		elif title_menu.LEGACIES.has_point(p): sanctuary.open_legacies(self, true)
		elif title_menu.UPGRADES.has_point(p): state = "meta"
		elif title_menu.SETTINGS.has_point(p): open_settings84("title")
		elif title_menu.MORE.has_point(p): title_more_open = true
	elif state == "archive":
		if Rect2(95, 325, 140, 60).has_point(p): archive_index = maxi(0, archive_index - 1)
		if Rect2(1045, 325, 140, 60).has_point(p): archive_index = mini(maxi(0, meta.history.size() - 1), archive_index + 1)
		if ARCHIVE_LORE.has_point(p): state = "lore"
		if JOURNAL_BACK.has_point(p): state = "journal"
	elif state == "meta":
		if sanctuary.BACK.has_point(p): state = "title";return
		for j in range(catalog_rows() * 2):
			var pos: = meta_top_row * 2 + j
			if pos >= items.size(): break
			var i: = int(items[pos])
			if not meta_rect(j).has_point(p): continue
			var quote: = upgrade_quote(i, bulk)
			if rank46(i) >= META_CAP[i]: menu_notice = "이미 최대 강화입니다"
			elif quote.x == 0: menu_notice = "%d 파편 부족" % (meta_price(i) - int(meta.shards))
			else:
				var previous: = rank46(i)
				meta.shards -= quote.y
				meta.ranks[i] = previous + quote.x
				if upgrade_guide.selected >= 0 and rank46(i) == META_CAP[i]:
					var path: = upgrade_guide.priority(self, upgrade_guide.selected)
					for id in path: meta_catalog_order.erase(id)
					meta_catalog_order = path + meta_catalog_order
				save_meta()
				set_catalog_row(meta_top_row)
				menu_notice = "%s · Lv.%d → %d · 파편 −%d" % [META_NAMES[i], previous, previous + quote.x, quote.y]
			return
	elif state == "loadout":
		if sanctuary.BACK.has_point(p): state = "title";return
		for index in range(ATTACK_TYPES.size()):
			if sanctuary.editor_visible(self) and attack_type_rect(index).has_point(p):
				if meta.starter_kit_active: meta.kit_attack_types[kit_swap_slot] = ATTACK_TYPES[index]
				else: meta.solo_attack_type = ATTACK_TYPES[index]
				save_meta()
				return
		if meta.starter_kit_active:
			for slot in range(4):
				if kit_slot_rect(slot).has_point(p):
					kit_swap_slot = slot
					sanctuary.editing = true
					return
		var mode_button: = KIT_MODE_RECT if meta.starter_kit_active else START_KIT_BUTTON
		if mode_button.has_point(p) and (meta.starter_kit_active or not sanctuary.editing):
			if not meta.starter_kit_unlocked:
				if int(meta.sanctuary_gold) < START_KIT_PRICE:
					menu_notice = "성소 인장이 %d개 더 필요합니다" % (START_KIT_PRICE - int(meta.sanctuary_gold))
					return
				meta.sanctuary_gold -= START_KIT_PRICE
				meta.starter_kit_unlocked = true
				meta.unlocked.resize(START_NAMES.size())
				meta.unlocked.fill(true)
				meta.starter_kit_active = true
				menu_notice = "여섯 속성과 주문 슬롯 4개를 열었어요"
			else:
				meta.starter_kit_active = not meta.starter_kit_active
			kit_swap_slot = 0
			sanctuary.editing = false
			save_meta()
			return
		for i in range(START_NAMES.size()):
			if sanctuary.editor_visible(self) and sanctuary.element_rect(i).has_point(p):
				if meta.starter_kit_active:
					meta.starter_selection[kit_swap_slot] = i
					save_meta()
					return
				if not meta.unlocked[i]:
					if int(meta.cores) < i + 1: menu_notice = "비전 핵 %d개 부족" % (i + 1 - int(meta.cores));return
					meta.cores -= i + 1
					meta.unlocked[i] = true
				meta.start = i
				meta.starter_kit_active = false
				save_meta()
				return
	elif endless_mode and state == "dead":
		var chest: = chest_retry_available()
		if RESULT_RETRY.has_point(p):
			retry_result()
		elif chest and RESULT_CHEST.has_point(p):
			replay_id = -1
			retry_climb()
		elif (RESULT_LOG if chest else JOURNAL_OPEN).has_point(p): open_journal("dead")
		elif first_climb.open_upgrades(self, p): return
		elif RESULT_HOME.has_point(p): state = "title"
		elif RESULT_STATS.has_point(p): open_stats()
		elif (RESULT_EDIT if chest else RESULT_KIT).has_point(p):
			sanctuary.editing = false
			state = "loadout"
		elif RESULT_SCORE.has_point(p): show_score_parts = not show_score_parts
	elif state in ["dead", "win"] and Rect2(430, 480, 420, 70).has_point(p): state = "title"

func build_echo():
	echo_sources.clear()
	var history: Array = meta.history
	if replay_id >= 0:
		for rec in history:
			if int(rec.get("id", -1)) == replay_id:
				echo_record = rec.duplicate(true)
				migrate_ults(echo_record)
				echo_sources.append(replay_id)
				return
	if history.is_empty(): return
	echo_record = history[-1].duplicate(true)
	migrate_ults(echo_record)
	echo_sources.append(int(echo_record.get("id", -1)))
	var merged: Array = echo_record.get("spells", []).duplicate(true)
	var inherited: Array = echo_record.get("contracts", []).duplicate()
	for idx in range(history.size() - 2, maxi(-1, history.size() - 4), -1):
		var rec = history[idx]
		var old: Array = rec.get("spells", [])
		if old.is_empty(): continue
		var strongest: Dictionary = old[0]
		for sp in old:
			if int(sp.get("power", 1)) > int(strongest.get("power", 1)): strongest = sp
		if merged.size() < 6:
			merged.append(strongest.duplicate(true))
			echo_sources.append(int(rec.get("id", -1)))
		for contract in rec.get("contracts", []):
			if not contract in inherited: inherited.append(contract)
	echo_record["spells"] = merged
	echo_record["contracts"] = inherited
	var inherited_ults: Array = echo_record.get("ultimates", []).duplicate()
	for idx in range(history.size() - 2, maxi(-1, history.size() - 4), -1):
		var old_record: Dictionary = history[idx].duplicate(true)
		migrate_ults(old_record)
		for u in old_record.get("ultimates", []):
			if not u in inherited_ults: inherited_ults.append(u)
	echo_record["ultimates"] = inherited_ults

func abandon_run82():
	if can_retire():
		retired = true
		finish(false)
		return

	settled = true
	replay_id = -1
	biome_marks82.clear()
	echo_hazards.clear()
	shots.clear()
	enemies.clear()
	gems.clear()
	save_meta()
	state = "title"

func add_biome_mark82(pos82: Vector2, radius82: float, warning82: float, duration82: float, rect82: Rect2 = Rect2(), damage: float = -1.0, inner: float = 0.0):
	biome_marks82.append({"pos": pos82, "radius": radius82, "warning": warning82, "duration": duration82, "art_span": duration82, "active": false, "tick": 0.0, "rect": rect82, "damage": damage, "inner": inner})

func prepare_clone_seal(boss: Dictionary):
	duels.reset()
	seal_charge = 0
	seal_relay = 0
	if island_region < 0 and stage == 1:
		book_turn = 0
		aim_flying_book(boss)
		return
	if island_region < 0 and stage == 2:
		spawn_ember(boss)
		boss_link.reserve_ember_lane(self, boss)
		seal_right = boss.p
		seal_charge = 0.6
		return
	if stage == 3:
		var pads: = seal_view.pair(self, boss, Vector2.RIGHT if boss_phase == 1 else Vector2.DOWN)
		seal_left = pads[0]
		seal_right = pads[1]
		seal_spirit = seal_left
	elif stage == 4:


		var center: Vector2 = boss.p if boss_phase == 1 else player
		var offset: = Vector2(148, 0) if boss_phase == 1 else Vector2(0, 104)
		for i in 140:
			if on_floor(center - offset, 25) and on_floor(center + offset, 25) and on_floor(center, 25): break
			center = center.move_toward(Vector2(640, 390), 24)
		seal_left = center - offset
		seal_right = center + offset
		seal_spirit = center
		if boss_phase == 1:
			boss.p = center
		else:
			duels.reserve_mirror(self, boss)

func spawn_ember(boss: Dictionary):
	var away: = Vector2(boss.p).direction_to(player)
	if away.is_zero_approx(): away = Vector2.RIGHT
	seal_spirit = safe_spawn(player + away * 105)
	for i in 16:
		var point: Vector2 = player + away.rotated(ceilf(i * 0.5) * PI / 8 * (1 if i % 2 else -1)) * 105
		if not on_floor(point, 14): continue
		seal_spirit = point
		if seal_view.gap(seal_view.silhouette(self, boss.p), point) >= 48: break
	seal_view.reserve(self, boss, seal_view.zone([seal_spirit], 48))
	seal_right = boss.p

func aim_flying_book(boss: Dictionary):
	var dir: = Vector2(boss.p).direction_to(player)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	if book_turn % 2 == 1: dir = dir.orthogonal()

	var body: = seal_view.silhouette(self, boss.p)
	var route: = Rect2()
	for i in 16:
		var axis: = dir.rotated(ceilf(i * 0.5) * PI / 8 * (1 if i % 2 else -1))
		if not on_floor(player - axis * 152, 14) or not on_floor(player - axis * 82, 13): continue

		if route.has_area() and (absf(dir.x) > absf(dir.y)) != (absf(axis.x) > absf(axis.y)): continue
		var area: = seal_view.zone([player - axis * 152, player + axis * 152], 48)
		if not route.has_area() or not area.intersects(body, true):
			paper_direction = axis
			route = area
		if not area.intersects(body, true): break
	if not route.has_area():
		paper_direction = Vector2(640, 390).direction_to(player)
		route = seal_view.zone([player - paper_direction * 152, player + paper_direction * 152], 48)
	seal_view.reserve(self, boss, route)
	seal_spirit = player - paper_direction * 152
	paper_distance = 0.0
	paper_hit = false
	seal_charge = book_windup()

func book_windup() -> float:
	return 0.85 if book_turn == 0 or cues.teaching(self) else 0.68


func book_contact(point: Vector2, radius: float) -> float:
	var delta: = point - seal_spirit
	var side: = delta.cross(paper_direction)
	if absf(side) > radius: return INF
	var along: = delta.dot(paper_direction)
	var half: = sqrt(maxf(0, radius * radius - side * side))
	if along + half < 0: return INF
	return maxf(0, along - half)

func book_block_distance() -> float:
	return book_block_at(double_position)

func book_block_at(pos: Vector2) -> float:
	if paper_hit or not double_active: return INF
	var block: = book_contact(pos, 30)
	if block >= book_contact(player, 23) or player.distance_to(pos) < 35: return INF
	return block

func book_guarded() -> bool:
	return book_block_distance() <= 304 - paper_distance

func book_guard_point() -> Vector2:
	if seal_charge <= 0 or paper_hit: return Vector2.INF
	for along in [70, 42, 104, 16]:
		var p: Vector2 = seal_spirit + paper_direction * along
		if p.distance_to(player) > swap_path.RANGE or not on_floor(p, 13): continue
		if book_block_at(p) <= 304 - paper_distance: return p
	return Vector2.INF

func update_first_tower_seal(boss: Dictionary, dt: float):
	if seal_charge > 0:
		seal_charge = maxf(0, seal_charge - dt)
		if seal_charge == 0 and stage == 1: sfx("swing")
		return
	if stage == 1:
		var travel: = minf(dt * 470, 304.0 - paper_distance)
		var block: = book_block_distance()
		if block <= travel:

			complete_clone_seal(seal_spirit + paper_direction * block)
			return
		if not paper_hit and book_contact(player, 23) <= travel:
			paper_hit = true
			seal_pressure.miss(self, 12.0)
		seal_spirit += paper_direction * travel
		paper_distance += travel
		if paper_distance >= 303.99:

			book_turn += 1
			aim_flying_book(boss)
	else:
		if boss_link.ember > 0 and double_active:
			boss_link.ember = maxf(0, boss_link.ember - dt)
			seal_spirit = double_position
			if seal_spirit.distance_to(boss.p) <= float(boss.r) + 14:
				complete_clone_seal(seal_spirit + Vector2.UP * boss_link.EMBER_HEIGHT)
			return
		var chasing: = boss_link.lure > 0 and double_active
		boss_link.lure = maxf(0, boss_link.lure - dt)
		seal_spirit = seal_spirit.move_toward(double_position if chasing else player, (240 if chasing else 142) * dt)
		if chasing and seal_spirit.distance_to(boss.p) <= float(boss.r) + 14:
			complete_clone_seal(seal_spirit)
		elif chasing and seal_spirit.distance_to(double_position) < 12:
			boss_link.lure = 0
			boss_link.ember_span = 4.0 if cues.teaching(self) else 3.0
			boss_link.ember = boss_link.ember_span
			seal_relay = 1
			if cues.key == "seal2": cues.key = ""
			double_recharge = 0
			sfx("snap")
		elif not chasing and seal_spirit.distance_to(player) < 15:
			seal_pressure.miss(self, 10.0)
			spawn_ember(boss)
			seal_charge = 0.65

func draw_first_tower_seal():
	var pos: Vector2 = swap_path.seal_target(self)
	if stage == 2:
		seal_art.ember(self, pos)
	else:
		seal_art.book(self, book_block_at(pos) <= 304 - paper_distance, pos)

const RELAY_HOLD: = 0.45

func relay_position() -> Vector2:
	return seal_left if seal_relay == 0 else seal_right

func relay_connected() -> bool:
	return relay_at(double_position)

func relay_at(pos: Vector2) -> bool:
	var node: = relay_position()
	if seal_relay == 0 and player.distance_to(node) <= 48: return true
	if not double_active: return false
	if seal_relay == 0 and pos.distance_to(node) <= 48: return true
	if seal_relay > 0 and pads.fits(player, pos, seal_left, seal_right, 48, 48): return true
	return boss_link.spans(player, pos, node, 31, 40)

func update_clone_seal(dt: float) -> bool:
	if stage == 4 and boss_phase == 2:
		var held: = duels.matched(self)
		seal_charge = clampf(seal_charge + (dt if held else - dt * 0.6), 0, boss_link.HOLD)
		if seal_charge < boss_link.HOLD: return false
		complete_clone_seal(seal_spirit)
		return true
	if stage != 3 or boss_phase == 2: return false
	var node: = relay_position()
	seal_charge = seal_charge + dt if relay_connected() else maxf(0, seal_charge - dt * 0.55)
	if seal_charge < RELAY_HOLD: return false
	seal_relay += 1
	seal_charge = 0
	if seal_relay < 2:
		duels.energized_at = anim_time
		sfx("snap")
		return false
	complete_clone_seal(node)
	return true

func end_seal_grace(return_from: Vector2 = Vector2.INF):
	seal_pressure.clear_link()
	boss_link.clear_input()
	boss_release.unlock(self, return_from)
	clock_echo.clear()
	if tower_floor() > 3: boss_link.opening = BOSS_EXPOSURE_DURATION
	biome_marks82 = biome_marks82.filter( func(m): return not m.get("seal_pressure", false))
	if crown == sovereign: sovereign.strike_clock = 7.0 - boss_phase
	boss_hit_grace = 0.55


	var held_bells: = crown.id < 0 and island_region == 1 and island_seal.progress == 2
	seal_mob_grace = boss_hit_grace if held_bells else 0.0
	double_recharge = 0.0
	shots = shots.filter( func(shot): return not shot.get("boss_shot", false))

func complete_clone_seal(return_from: Vector2 = Vector2.INF):
	cues.learned(self)
	collection.record(self, "seal%d" % stage)
	seal_locked = false
	mirror.bait = 0
	mirror.feedback = "봉인 해제"
	mirror.close_call = false
	mirror.feedback_time = 1.6
	biome_marks82 = biome_marks82.filter( func(mark): return not mark.get("signature", false) and not mark.get("dream_strike", false))
	boss_counter_regions.clear()
	endless_variation_active = false
	end_seal_grace(return_from)
	if island_region < 0 and stage not in [1, 2] and not return_from.is_finite():
		add_spell_visual(double_position, mirror.REGION_ELEMENT[stage], "reflection", 1, 0.36, player - double_position)
	expose_boss()

func draw_clone_seal():
	if stage == 3 and boss_phase == 2:
		duels.draw_slam(self)
		return
	if stage == 4:
		if boss_phase == 1: boss_link.draw_shards(self)
		else: duels.draw_mirror(self)
		return
	if double_active:
		var pos: Vector2 = swap_path.seal_target(self)
		seal_art.thread(self, player, pos, swap_path.seal_color(relay_at(pos), Color("91dfff")))
	seal_art.electrodes(self, true)

func teaching_seal() -> bool:
	return stage == 0 and cues.teaching(self)

const HAMMER_WINDUP: = 2.1

func start_hammer_lesson():
	seal_view.reserve(self, mirror.boss(self), seal_view.zone([player], 80))
	first_climb.hammer(self)
	cues.seal(self)
	var first: = biome_marks82.size()
	add_biome_mark82(player, 68.0, HAMMER_WINDUP, 0.32, Rect2(), 0.0)
	register_boss_marks(first, 0)
	var mark: Dictionary = boss_counter_regions[0]
	mark["lesson"] = true
	mark["major"] = true
	endless_variation_active = true
	boss_pattern_hit = false
	double_recharge = 0

	var boss: = mirror.boss(self)
	var best: = - INF
	for offset in [Vector2(182, -42), Vector2(-182, -42), Vector2(170, 78), Vector2(-170, 78), Vector2(0, 154), Vector2(0, -154)]:
		var candidate: Vector2 = player + offset
		if not on_floor(candidate, 13): continue
		var score: float = - absf(offset.y) * 0.6
		if not boss.is_empty(): score += minf(385, candidate.distance_to(boss.p))
		if score > best:
			best = score
			double_position = candidate
	double_faces_left = double_position.x > player.x

func hammer_hint() -> String:
	if boss_counter_regions.is_empty(): return "Let your clone take the hit" if options84.english else "망치는 분신에게 맡겨!"
	var mark: Dictionary = boss_counter_regions[0]
	if mark.active: return "Next swing!" if options84.english else "다음 망치에 다시!"
	if mirror.inside(mark, double_position) and mirror.bait > mark.warning:
		if mirror.inside(mark, player): return "Get out of the mark" if options84.english else "너는 표식 밖으로 나가!"
		return "Your clone is ready" if options84.english else "분신이 받아칠 거야!"
	return "Leave your clone under the hammer" if options84.english else "망치 밑에 분신을 남겨!"

func biome_tick_interval() -> float:
	return 0.65 if stage == 2 or stage == 3 else 10.0

func update_biome82(dt: float):
	if room_clear:
		biome_marks82.clear()
		return
	if sequences.memory.active(self):
		var lead: Dictionary = boss_counter_regions[0]
		lead.read_left = maxf(0, lead.read_left - dt)
	if seal_locked: seal_pressure.tick(self, dt)
	elif crown == sovereign:
		sovereign.terrain_tick(self, dt)
		sovereign.follow_up(self, dt)
	elif crown.id >= 0: crown.follow_up(self, dt)
	biome_clock82 -= dt
	if biome_clock82 <= 0.0 and not seal_locked and not guardian_started and not is_campaign_finale() and (room != LAST_ZONE83 or boss_spawned):
		var before_marks: = biome_marks82.size()
		biome_turn82 += 1
		biome_clock82 = [6.5, 7.5, 10.0, 8.0, 8.5][stage] + (2.0 if room == LAST_ZONE83 else 4.0)
		if island_region >= 0:
			archipelago.environment_wave(self, island_region)
		else:
			match stage:
				0:
					add_biome_mark82(player, 64.0, 1.15, 0.38)
					add_biome_mark82(safe_spawn(player + Vector2(140.0 if biome_turn82 % 2 == 0 else -140.0, 0)), 52.0, 1.35, 0.38)
				1:
					var band82 = Rect2(WIDE_ARENA.position.x, clampf(player.y - 38.0, WIDE_ARENA.position.y, WIDE_ARENA.end.y - 76.0), WIDE_ARENA.size.x, 76.0)
					add_biome_mark82(player, 0.0, 1.45, 0.45, band82)
				2:
					add_biome_mark82(player, 88.0, 1.25, 3.8)
				3:
					var wire82 = Rect2(clampf(player.x - 42.0, WIDE_ARENA.position.x, WIDE_ARENA.end.x - 84.0), WIDE_ARENA.position.y, 84.0, WIDE_ARENA.size.y) if biome_turn82 % 2 == 0 else Rect2(WIDE_ARENA.position.x, clampf(player.y - 42.0, WIDE_ARENA.position.y, WIDE_ARENA.end.y - 84.0), WIDE_ARENA.size.x, 84.0)
					add_biome_mark82(player, 0.0, 1.25, 1.8, wire82)
				4:
					add_biome_mark82(player, 76.0, 1.25, 0.5)
					add_biome_mark82(safe_spawn(player + Vector2(0, 110.0 if biome_turn82 % 2 == 0 else -110.0)), 72.0, 2.3, 0.5)
		if biome_marks82.size() > before_marks:
			for i in range(before_marks, biome_marks82.size()):
				biome_marks82[i].terrain_span = biome_marks82[i].warning
			cues.terrain(self, biome_marks82[before_marks])
	var hammer_broken: = false
	var formation_moved: = false
	for mark82 in biome_marks82:
		if mark82.has("shoal"):
			reef_net.advance(self, mark82, dt)
			continue
		if mark82.has("clockwork"):
			clockfall.advance(self, mark82, dt)
			continue
		if mark82.has("prism"):
			dream_lights.advance(self, mark82, dt)
			continue
		if mark82.has("dive"):
			upper.dives.advance(self, mark82, dt)
			continue
		if mark82.has("stroke"):
			upper.strokes.advance(self, mark82, dt)
			continue
		if mark82.has("royal"):
			if not formation_moved:
				royal.advance(self, dt)
				formation_moved = true
			continue
		if mark82.has("sweep"):
			seal_pressure.sweeps.advance(self, mark82, dt)
			continue
		if hammer_broken and mark82.get("seal", false): continue
		if not mark82.active:
			mark82.warning -= dt
			if mark82.warning > 0.0: continue
			mark82.active = true
			if mark82.has("surge") and seal_locked:
				island_seal.surge_impact(self, mark82)
			if mark82.get("leap", false):
				for foe in enemies:
					if foe.boss and foe.hp > 0:
						foe.p = mark82.pos
						break
			if mark82.has("imprint"): star_loop.imprint.fire(self, mark82)
			if mark82.get("major", false):
				impact_pulse = maxf(impact_pulse, 0.75)
				if not mark82.get("seal", false): sfx("hit")
			if mark82.radius > 0.0 and mark82.inner == 0.0 and not mark82.get("seal", false):
				burst(mark82.pos, mark82.radius, BIOME_COLORS82[stage])
		mark82.duration -= dt
		mark82.tick -= dt
		if mark82.tick <= 0.0:
			mark82.tick = biome_tick_interval()
			var distance: float = player.distance_to(mark82.pos)
			var inside82: bool = mark82.rect.has_point(player) if mark82.radius <= 0.0 else distance >= mark82.inner and distance < mark82.radius
			if not inside82 and mark82.get("signature", false) and not mark82.has("surge") and mirror.bait > 0 and mirror.inside(mark82, double_position):
				if mirror.resolve(self, double_position, int(mark82.element), mark82.get("seal", false), int(mark82.get("mirror_pattern", -1))):
					if mark82.get("seal", false):
						hammer_broken = true
						if options84.skill_fx: burst(double_position, mark82.radius, seal_art.MINT, true)
					mark82.duration = 0
					continue
			if mark82.get("seal", false):
				sfx("hit")
				burst(mark82.pos, mark82.radius, BIOME_COLORS82[stage])
			if inside82 and not mark82.get("linked_surge", false):
				if mark82.get("signature", false): boss_pattern_hit = true
				if not mark82.get("lesson", false):
					var amount: float = mark82.damage if mark82.damage >= 0.0 else [9.0, 13.0, 4.0, 6.0, 17.0][stage]
					if mark82.get("signature", false) or mark82.get("dream_strike", false) or mark82.get("seal_pressure", false): take_boss_hit(amount)
					else: take_damage(amount, -1, false, "바닥 함정")
				if stage == 3 and island_region < 0 and mark82.damage < 0.0: status_slow = maxf(status_slow, 1.1)
			if stage == 2 and island_region < 0 and mark82.damage < 0.0:
				for foe82 in enemies:
					if foe82.hp > 0.0 and not foe82.boss and foe82.p.distance_to(mark82.pos) < mark82.radius:
						foe82.hp = minf(foe82.max, foe82.hp + foe82.max * 0.035)
	if hammer_broken:

		biome_marks82 = biome_marks82.filter( func(m): return not m.get("seal", false))
		boss_counter_regions.clear()
		endless_variation_active = false
	biome_marks82 = biome_marks82.filter( func(entry82): return not entry82.active or entry82.duration > 0.0)
	if not boss_counter_regions.is_empty() and not biome_marks82.any( func(mark): return mark.get("signature", false)):
		if sequences.advance(self): return
		if seal_locked and island_region < 0 and crown.id < 0 and stage == 0:
			seal_pressure.miss(self)
		if seal_locked and island_region == 1:
			if island_seal.progress == 2:
				complete_clone_seal(boss_counter_regions[1].pos)
			else:
				seal_pressure.miss(self)
				seal_retry = 1.4
		elif boss_exposure <= 0 and not boss_pattern_hit and (guardian_started or endless_variation_active or landed_in_counter_position()):
			expose_boss()
		boss_counter_regions.clear()
		endless_variation_active = false

const BIOME_COLORS82 = [Color("ed665a"), Color("e6ba62"), Color("c92f63"), Color("58d8ef"), Color("bd8aff")]
func draw_enemy_impact(center: Vector2, outer: float, inner: float, tint: Color, energy: float, active: bool):

	var tone: = Color(tint.lightened(0.35), 0.28 + 0.62 * energy)
	if inner <= 0.0:
		draw_target.draw_polyline(PackedVector2Array([
			center + Vector2(-11, 9), center + Vector2(1, 2),
			center + Vector2(-2, -1), center + Vector2(11, -12)
		]), tone, 2.0 + energy, true)
		draw_target.draw_line(center + Vector2(1, 2), center + Vector2(12, 7), tone, 2.0, true)
	for i in range(10 if active or inner > 0.0 else 4):
		var direction: = Vector2.from_angle(i * 2.39996)
		var spread: = lerpf(inner, outer, 0.22 + fmod(i * 0.37 + (anim_time * 1.3 if active else 0.0), 0.74))
		var point: = center + direction * spread
		draw_target.draw_line(point - direction * 4.0, point + direction * (7.0 + 8.0 * energy), tone, 1.5 + energy, true)

func draw_seal_overlay():
	if summit.live(self):
		summit.overlay(self)
		return
	if crown.id >= 0:
		for boss in enemies:
			if boss.boss:
				crown.draw_seal(self, boss)
				crown.trace.draw(self, crown)
		return
	if island_region >= 0:
		for boss in enemies:
			if boss.boss:
				island_seal.draw(self, boss)
				break
	elif stage in [1, 2]: draw_first_tower_seal()
	elif stage > 0: draw_clone_seal()
	else:
		for mark in biome_marks82:
			if mark.get("seal", false): seal_art.hammer(self, mark)

func draw_biome82():
	if room_clear: return
	var tint: Color = Color(archipelago.ACCENT[island_region]) if island_region >= 0 else BIOME_COLORS82[stage]
	if not boss_counter_regions.is_empty() and boss_counter_regions[0].has("royal"):
		royal.art.predict(self)

	for i in range(biome_marks82.size() - 1, -1, -1):
		var mark: Dictionary = biome_marks82[i]
		if not mark.active: battle_art.attack(self, mark, tint)
	for mark in biome_marks82:
		if mark.active: battle_art.attack(self, mark, tint)

func update_echo_hazards(dt):
	if crown.id >= 0 or room_clear or seal_locked or island_region >= 0 or stage != 4 or room != LAST_ZONE83 or echo_record.get("spells", []).is_empty():
		echo_hazards.clear()
		return
	hazard_clock -= dt
	if hazard_clock <= 0.0 and not is_campaign_finale():
		hazard_clock = 7.0 if stage == 2 else 5.5
		var element = int(echo_record.spells[(room + stage) % echo_record.spells.size()].element)
		echo_hazards.append({"p": player, "life": 1.0, "element": element, "radius": 54.0 + stage * 5.0})
	for h in echo_hazards:
		h.life -= dt
		if h.life <= 0.0:
			if player.distance_to(h.p) < h.radius: take_boss_hit(8.0 + stage * 2.0)
			elif mirror.bait > 0 and double_position.distance_to(h.p) < h.radius:
				mirror.resolve(self, double_position, int(h.element))
			burst(h.p, h.radius, COLORS[h.element])
	echo_hazards = echo_hazards.filter( func(h): return h.life > 0.0)


const SEAL_NAMES: = ["도토리 망치", "책장의 질주", "길 잃은 혼불", "공명 회로", "뒤집힌 거울"]

func seal_caption() -> String:
	if summit.live(self): return summit.caption(self)
	if teaching_seal(): return hammer_hint()
	if crown.id >= 0: return crown.seal_caption()
	if island_region == 6: return island_seal.fold.caption(self, island_seal)
	if island_region == 1: return island_seal.tide_caption(self)
	if island_region == 2 and boss_phase > 1: return "Pull the thread" if options84.english else "별실 당기기"
	if island_region >= 0: return island_seal.seal_caption(island_region)
	if stage == 4:
		if boss_phase == 2: return "Mirror symmetry" if options84.english else "거울 대칭"
		return ("Mirror shards" if options84.english else "거울 파편") + "  %d/2" % seal_relay
	if stage == 2 and boss_link.ember > 0: return "Ember caught" if options84.english else "혼불 포획"
	if stage == 3 and boss_phase == 2:
		return ("Core smash  %d/2" if options84.english else "전극 파괴  %d/2") % seal_relay
	var progress: = "  %d/2" % seal_relay if stage == 3 else ""
	return SEAL_NAMES[stage] + progress

func draw_boss_hud():
	for e in enemies:
		if not e.boss or e.hp <= 0: continue
		var thresholds: = boss_thresholds()
		var health: = clampf(float(e.hp) / e.max, 0, 1)
		var percent: = roundi(thresholds[boss_phase - 1] * 100.0) if seal_locked else ceili(health * 100)
		var title: String = BRANCH_GUARDIANS[stage - 1].name if guardian_started else boss_title()
		var accent: = Color("f6c584") if boss_exposure > 0 else Color("ff997b")
		if seal_locked: accent = Color("a9e4ff")
		var caption: = ""
		if seal_locked and not cues.teaching(self):
			caption = seal_caption()
			SealClues.draw(self)
		elif boss_exposure > 0 and mirror.feedback_time > 0 and mirror.feedback.begins_with("봉인 해제"):
			var bonus: = roundi((BOSS_EXPOSURE_MULTIPLIER - 1) * 100)
			caption = ("Seal broken  ·  +%d%% damage" if options84.english else "봉인 해제  ·  주는 피해 +%d%%") % bonus
		elif mirror.feedback_time > 0: caption = ("아슬아슬!  " if mirror.close_call else "") + mirror.feedback
		elif mirror.bait > 0 and boss_exposure <= 0: caption = "미끼  %.1f초" % mirror.bait
		elif phase_guard > 0: caption = ""
		elif boss_exposure > 0: caption = ("Opening  %.1fs" if options84.english else "공격 기회  %.1f초") % boss_exposure
		elif e.get("major_casting", false) and not boss_counter_regions.is_empty(): caption = mirror.PATTERNS[mirror.armed_cast][0] if mirror.armed_cast >= 0 else (archipelago.SIGNATURES[island_region] if island_region >= 0 else MAJOR_NAMES[stage])
		if not seal_locked and boss_exposure <= 0 and crown.id >= 0 and e.get("major_casting", false): caption = upper.BOOK.DATA[upper.k][4] if crown == upper else sovereign.MOVES[sovereign.key] if crown == sovereign else crown.SIGNATURES[crown.id]
		if sequences.live(self) and boss_exposure <= 0:
			caption = sequences.caption(self)
			sequences.preview(self)
		elif not seal_locked and not boss_counter_regions.is_empty() and boss_counter_regions[0].has("royal"):
			var kind: int = boss_counter_regions[0].royal
			caption = royal.ENGLISH[kind] if options84.english else royal.TITLES[kind]
		elif reef_net.live(self):
			caption = reef_net.caption(self)
			if boss_counter_regions[0].caught > 0: accent = reef_net.Art.MINT
		elif clockfall.live(self):
			caption = clockfall.caption(self)
			if boss_counter_regions[0].frozen > 0: accent = clockfall.Art.ICE
			elif clockfall.prompt(self): accent = clockfall.Art.GOLD
		elif dream_lights.live(self):
			caption = dream_lights.caption(self)
		elif upper.dives.live(self):
			caption = upper.dives.caption(self)
		elif e.get("dive_stun", false) and boss_exposure > 0:
			caption = ("Lured!  %.1fs" if options84.english else "유인 성공  %.1f초") % boss_exposure
		elif upper.strokes.live(self):
			var stroke_id: int = boss_counter_regions[0].stroke
			caption = upper.strokes.ENGLISH[stroke_id] if options84.english else upper.strokes.NAMES[stroke_id]
		var el: int = upper.element() if crown == upper else sovereign.element() if crown == sovereign else crown.ELEMENT[crown.id] if crown.id >= 0 else archipelago.ELEMENT[island_region] if island_region >= 0 else mirror.REGION_ELEMENT[stage]
		if mirror.feedback_time > 0 and not seal_locked and mirror.feedback != "봉인 해제": el = mirror.element
		if mirror.feedback_time <= 0 and not boss_counter_regions.is_empty(): el = int(boss_counter_regions[0].element)
		if region_art.entering(self) and not e.get("major_casting", false) and e.get("attack_release", 0.0) <= 0:
			accent = region_art.ACCENTS[region_art.route(tower_floor())]
		CombatHUD.boss(self, title, el, thresholds, health, percent, accent)
		if cues.teaching(self):
			cues.lesson.banner(self)
			break
		if boss_link.reporting(self):
			CombatHUD.strike(self)
			break
		if seal_locked and endless_mode and options84.hints:
			var sign: = posmod(tower_floor() - 1, 180) / 3
			cute_panel(Rect2(446, 82, 40, 40), Color("191e38"), accent, 13, 1)
			cues.glyphs.draw(self, sign, Vector2(466, 102), 1.0, anim_time)
		if not caption.is_empty():
			cute_panel(Rect2(490, 85, 300, 34), MoonUI.INK.lerp(accent, 0.12), accent, 13, 1)
			text_center_fit(Vector2(640, 108), caption, 282, CombatHUD.fit_size(self, ui_text(caption), 282, 19 if touch.enabled else 17), accent)
			var fraction: = 0.0
			if seal_locked:
				if summit.live(self): fraction = summit.meter(self)
				elif crown.id >= 0: fraction = crown.meter()
				elif island_region >= 0: fraction = island_seal.meter(self)
				elif stage == 4: fraction = seal_relay * 0.5 if boss_phase == 1 else seal_charge / boss_link.HOLD
				elif stage == 3: fraction = (seal_relay + seal_charge / RELAY_HOLD) * 0.5
			elif boss_exposure > 0: fraction = boss_exposure / maxf(boss_release.exposure_peak, boss_exposure)
			if fraction > 0: draw_hud_resource(Rect2(526, 114, 228, 4), fraction, accent)
		break

func draw_echo_effects():
	for h in echo_hazards:
		var c = COLORS[int(h.element)]
		draw_enemy_impact(h.p, h.radius, 0.0, c, 1.0 - clampf(h.life, 0.0, 1.0), false)
	if options84.skill_fx and not cast_fx.is_empty():
		var fx: Dictionary = cast_fx.back()
		var a = clampf(fx.life / 0.3, 0, 1) * (0.3 if seal_locked else 1.0) * spell_alpha()
		var c = COLORS[int(fx.element)]
		var p0: Vector2 = fx.p - Vector2(0, 22)
		if options84.glow: draw_target.draw_texture_rect(GLOW_ART, Rect2(p0 - Vector2(38, 38), Vector2(76, 76)), false, Color(c, a * 0.24))
		if options84.glow: draw_target.draw_texture_rect(SOFT81, Rect2(fx.p - Vector2(112, 82), Vector2(224, 164)), false, Color(c, a * 0.18))
		for j in range(6):
			var angle = j * TAU / 6 + anim_time * 3
			var v = Vector2.from_angle(angle) * (12 + (1 - a) * 34)
			draw_target.draw_line(p0 + v, p0 + v * 1.3, Color(c, a), 2, true)

func wrap_ui(value: String, width: float, size: int) -> Array:
	var lines: Array = []
	var line = ""
	for i in range(value.length()):
		var ch = value.substr(i, 1)
		if ch == "\n":
			lines.append(line.strip_edges())
			line = ""
			continue
		if font.get_string_size(line + ch, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width and not line.is_empty():
			lines.append(line.strip_edges())
			line = ""
		line += ch
	if not line.is_empty(): lines.append(line.strip_edges())
	return lines

func echo_title() -> String:
	var ss: Array = echo_record.get("spells", [])
	if ss.is_empty(): return "최초의 분신"
	var primary = clampi(int(ss[0].element), 0, ELEMENTS.size() - 1)
	return ["화염의 폭군", "영겁의 빙결자", "천둥의 지배자", "맹독의 군주", "여명의 사도", "그믐의 주인"][primary] + (" · 복합 계승" if echo_sources.size() > 1 else "")

const SPELL_SPIRITS: = preload("res://art/reboot100/spell-spirits.png")
const IMPACT_ATLAS = preload("res://art/impact44.png")


func visible_spell_fx(v: Dictionary) -> bool:
	return options84.skill_fx or not v.get("player_fx", false)

func add_player_visual(p: Vector2, element: int, kind: String, radius: float, duration: float, direction: = Vector2.RIGHT, power: = 0, companion: = false):
	add_spell_visual(p, element, kind, radius, duration, direction, power, companion)
	spell_visuals.back().player_fx = true

func add_spell_visual(p: Vector2, element: int, kind: String, radius: float, duration: float, direction: Vector2 = Vector2.RIGHT, power: int = 0, companion: bool = false):
	if spell_visuals.size() >= 96: spell_visuals.pop_front()
	spell_visuals.append({"p": p, "element": element, "kind": kind, "radius": radius, "life": duration, "duration": duration, "direction": direction, "power": power, "companion": companion})

func draw_spell_spirit(p: Vector2, element: int, size: float, frame: int, alpha: float):
	var side: = Vector2.ONE * size
	draw_target.draw_texture_rect_region(SPELL_SPIRITS, Rect2((p - side * 0.5).round(), side), Rect2(element * 96, frame * 96, 96, 96), Color(1, 1, 1, alpha))

func draw_spell_projectile(shot: Dictionary, dense: = false):
	var p: Vector2 = shot.p
	var d: Vector2 = shot.v.normalized()
	if shot.get("woven", false):
		twin.draw_star_shot(self, p, d)
		return
	var element: int = shot.element
	var size: = clampf(22.0 + float(shot.r) * 0.8, 23.0, 54.0)
	var power: int = shot.get("spell", {}).get("power", 1)
	var alpha: = 0.6 if seal_locked else (0.68 if dense else 1.0)
	alpha *= boss_link.ally_opacity(self)
	if near_mages(p, 62):
		alpha *= 0.55
	if dense: size *= 0.85

	clone_growth.fx.bolt(self, shot, d, size, alpha, dense)
	if shot.get("wingman", false):
		evolution.comet(self, p, d, element, 2, size * 0.69, alpha * 0.93)
	else:
		evolution.comet(self, p, d, element, evolution.tier(power), size, alpha)

func fx50(atlas: Texture2D, p: Vector2, element: int, size: float, t: float, alpha: float):
	if element >= 4:
		draw_skill_icon(p, element, "Field" if atlas == FIELD50 else "Orbit", size * 0.42, Color(1, 1, 1, alpha))
		return
	var frame = clampi(int(t * 8.0), 0, 7)
	draw_target.draw_texture_rect_region(atlas, Rect2(p - Vector2.ONE * size / 2, Vector2.ONE * size), Rect2(frame * 128, element * 128, 128, 128), Color(1, 1, 1, alpha))

func impact_sprite(p: Vector2, element: int, size: float, t: float, alpha: float, angle: float = 0.0):
	if element >= 4:
		draw_skill_icon(p, element, "", size * (0.19 + 0.15 * t), Color(1, 1, 1, alpha))
		return
	transform83(p, angle, Vector2.ONE)
	var frame = clampi(int(t * 8.0), 0, 7)
	draw_target.draw_texture_rect_region(IMPACT_ATLAS, Rect2( - Vector2.ONE * size / 2, Vector2.ONE * size), Rect2(frame * 128, clampi(element, 0, 3) * 128, 128, 128), Color(1, 1, 1, alpha))
	transform83(Vector2.ZERO)

func draw_bolt_branch(p: Vector2, q: Vector2, c: Color, fade: float, width: float):
	var delta = q - p
	var pts = PackedVector2Array([p])
	for j in range(1, 9):
		var f = float(j) / 9.0
		pts.append(p + delta * f + delta.normalized().orthogonal() * sin(j * 17.3 + floor(anim_time * 28.0) * 2.7) * minf(19.0, delta.length() * 0.17) * sin(f * PI))
	pts.append(q)
	draw_target.draw_polyline(pts, Color(c, fade * 0.2), width * 4.0, true)
	draw_target.draw_polyline(pts, Color(c, fade * 0.8), width * 1.5, true)
	draw_target.draw_polyline(pts, Color(1, 0.97, 0.85, fade), width * 0.55, true)
	for j in [2, 5, 7]:
		var start = pts[j]
		var end = start + delta.normalized().rotated(0.75 if j % 2 == 0 else -0.75) * minf(42.0, delta.length() * 0.23)
		draw_target.draw_polyline(PackedVector2Array([start, start.lerp(end, 0.55) + Vector2(4, -6), end]), Color(c, fade * 0.7), 1.8, true)

func storm_envelope(phase: float) -> float:
	return smoothstep(0.0, 0.08, phase) * (1.0 - smoothstep(0.67, 1.0, phase))

func draw_storm_field(center: Vector2, radius: float, phase: float):
	var strength: = storm_envelope(phase)
	var extent: = minf(radius * 0.62, 80.0)
	var violet: = Color(0.74, 0.42, 1.0, strength * 0.84)
	draw_target.draw_circle(center, extent, Color(0.48, 0.22, 0.73, strength * 0.12), true)
	for side in range(6):
		var angle: = side * TAU / 6.0 + phase * 1.5
		draw_target.draw_arc(center, extent, angle, angle + 0.57, 8, violet, 2.0)
		var inner: = center + Vector2.from_angle(angle) * extent * 0.48
		var outer: = center + Vector2.from_angle(angle + 0.34) * extent * 0.76
		draw_target.draw_line(inner, outer, violet, 2.0)
	draw_target.draw_arc(center, extent * 0.4, 0, TAU, 20, violet.lightened(0.22), 2.0)

func behind_actors(v: Dictionary) -> bool:
	if v.get("player_fx", false) and v.kind in ["first_volley", "field", "orbit"]: return true
	if v.kind in ["flare", "frost_wave", "surge_bloom"] or v.get("ultimate_echo", false): return true
	if v.kind == "field" and v.element == 2 and is_intro_cellblock(): return true
	return v.kind in ["field", "orbit"] and v.get("power", 0) > 0

func draw_spell_visual(v: Dictionary):
	var p: Vector2 = v.p
	var element = int(v.element)
	var c: Color = COLORS[element]
	var t = clampf(1.0 - float(v.life) / float(v.duration), 0.0, 1.0)
	var fade = pow(1.0 - t, 0.65) * (0.32 if seal_locked else 1.0)
	if v.get("player_fx", false):
		fade *= boss_link.ally_opacity(self)
		if draw_target != spell_layer: fade *= spell_alpha()
	var r = float(v.radius)
	if v.kind in ["arc", "flare", "shatter", "sunbeam", "drag", "spore", "frost_wave"]:
		evolution.marks.impact(self, v, t, fade)
		return
	if v.kind in ["surge_flight", "surge_bloom"]:
		pure_surge.draw(self, v, t, fade)
		return
	if v.kind == "first_volley":
		first_climb.draw_volley(self, v, t)
		return
	if v.get("debut", false) and not seal_locked:
		evolution_reward.first_cast(self, v, t, fade)
	if v.get("power", 0) > 0 and v.kind in ["orbit", "field"]:
		evolution.area(self, v, t, fade)
		if draw_target == spell_layer and v.get("player_fx", false) and v.get("echo_style", not v.get("companion", false)):
			clone_growth.fx.area(self, v, t, fade)
		return
	if v.kind == "inherit_line":
		inheritance.draw_line_fx(self, v, t, fade)
		return
	if v.kind == "reflection":
		var path: Vector2 = v.direction
		var head: = p + path * ease(t, 0.55)
		var tail: = p + path * ease(maxf(0.0, t - 0.24), 0.55)
		draw_target.draw_line(tail, head, Color(c, fade * 0.85), 4)
		draw_spell_spirit(head, element, 32.0, 1, fade)
		return
	if v.kind == "link":
		draw_bolt_branch(p, p + Vector2(v.direction), c, fade, 4.0)
		return
	if v.kind == "cast":
		var ring86: float = 15.0 + t * 24.0
		draw_target.draw_arc(p, ring86, anim_time * 1.6, anim_time * 1.6 + TAU * 0.8, 40, Color(c.lightened(0.3), fade * 0.65), 1.5, true)
		for rune86 in range(6):
			var ray86: Vector2 = Vector2.from_angle(float(rune86) * TAU / 6.0 + anim_time * 1.6)
			draw_target.draw_line(p + ray86 * (ring86 - 3.0), p + ray86 * (ring86 + 3.0), Color(c, fade * 0.75), 1.5, true)
		draw_target.draw_texture_rect(GLOW_ART, Rect2(p - Vector2(56, 56), Vector2(112, 112)), false, Color(c, fade * 0.25))
		fx50(CAST50, p, element, 78.0, t, fade)
		return
	if v.kind == "impact":
		if v.has("boss_contact"):
			clone_growth.fx.impact(self, v, t, fade)
			pop.draw_contact(self, v, t, fade)
			return
		if v.get("power", 0) > 0:
			evolution.hit_sparks(self, p, element, evolution.tier(v.power), t, fade, r)
			return
		draw_spell_spirit(p, element, clampf(r * 1.6, 24.0, 69.0) * (0.78 + 0.52 * t), 2 if t < 0.5 else 3, fade)
		return
	if v.kind == "field" and element == 2:
		draw_spell_spirit(p, element, 29.0, 2 if t < 0.5 else 3, fade)
		draw_storm_field(p, r, t)
		return
	var area = v.kind in ["field", "orbit"]
	if not area: return
	draw_target.draw_texture_rect(GLOW_ART, Rect2(p - Vector2.ONE * r * 1.12, Vector2.ONE * r * 2.24), false, Color(c, fade * 0.28))
	for ring in range(2):
		draw_target.draw_arc(p, r * (1.0 + 0.08 * ring), 0, TAU, 64, Color(c, fade * (0.28 - ring * 0.08)), 1.5 + ring, true)
	var count = 8 if v.kind == "orbit" else 7
	for j in range(count):
		var a = TAU * float(j) / float(count) + t * (2.8 if v.kind == "orbit" else 0.35)
		var q = p + Vector2.from_angle(a) * r * (0.82 if v.kind == "orbit" else 0.35 + 0.55 * t)
		draw_spell_spirit(q, element, 26.0 if v.kind == "field" else 19.0, 2 if t < 0.5 else 3, fade)
	if v.kind == "field":
		for j in range(3):
			draw_target.draw_arc(p, r * (0.44 + j * 0.22 + t * 0.08), 0, TAU, 42, Color(c, fade * (0.18 - j * 0.04)), 1.2, true)
		fx50(FIELD50, p, element, r * 2.0, t, fade)
		if element == 0:
			for arm99 in range(3):
				var trail99: PackedVector2Array = PackedVector2Array()
				for seg99 in range(32):
					var f99: float = float(seg99) / 31.0
					var angle99: float = float(arm99) * TAU / 3.0 + f99 * TAU * 0.83 + anim_time * 3.0
					trail99.append(p + Vector2.from_angle(angle99) * r * (0.14 + f99 * 0.82))
				draw_target.draw_polyline(trail99, Color(c, fade * 0.13), 8.0, true)
				draw_target.draw_polyline(trail99, Color(c.lightened(0.45), fade * 0.68), 2.0, true)


func mastery(build: Array) -> Array:
	var counts = [0, 0, 0, 0, 0, 0]
	for sp in build:
		counts[clampi(int(sp.get("element", 0)), 0, ELEMENTS.size() - 1)] += int(sp.get("power", 1)) + int(sp.get("mastery_bonus", 0))
	if perk(5) and not build.is_empty(): counts[int(build[0].element)] += bonus(5)
	if perk(6):
		for i in range(ELEMENTS.size()): counts[i] += bonus(6)
	return counts


const ULT_DURATION: = 4.5
const ULT_WAVES: = 4
var ult_cast_counts: Dictionary = {}
var ult_peak_hits: Dictionary = {}
var ult_wave_hits: = 0

func ultimate_radius(id: int) -> float:
	var recipe: Array = ULT_RECIPES[id]
	return (1000.0 if 1 in recipe or recipe.size() == 4 else 350.0) * (1.0 + 0.04 * rank46(30))

func ultimate_copy_ratio(id: int) -> float:
	if not double_active: return 0.0
	var recipe: Array = ULT_RECIPES[id]
	var ratio: = 0.0
	if recipe.size() == 1 and mono_element(spells) == recipe[0]:
		ratio = MONO_COPY / 100.0
	if clone_growth.ranks.has(clone_growth.COPY):
		ratio += 0.4 + 0.1 * clone_growth.ranks[clone_growth.COPY]
	return ratio

func ultimate_targets(id: int) -> int:
	var radius_sq: = pow(ultimate_radius(id), 2)
	var include_clone: = ultimate_copy_ratio(id) > 0
	var count: = 0
	for foe in enemies:
		if foe.hp <= 0: continue
		if player.distance_squared_to(foe.p) > radius_sq and ( not include_clone or double_position.distance_squared_to(foe.p) > radius_sq): continue
		if boss_damage_scale(foe) > 0: count += 1
	return count

var ult_pulses: = 0
var ult_elements: Array = []
var ult_damage: = 0.0

func recipe_shape(id: int) -> Array:
	var copies: = int(4 / ULT_RECIPES[id].size())
	var shape: = []
	for el in ULT_RECIPES[id]: shape.append(copies)
	return shape

func recipe_rule(id: int) -> String:
	var parts: = PackedStringArray()
	var copies: int = recipe_shape(id)[0]
	for el in ULT_RECIPES[id]:
		parts.append(ko(ELEMENTS[el]) + (" ×%d" % copies if copies > 1 else ""))
	return " + ".join(parts)

func mastery_need(slots: int) -> int:
	return [0, 2, 5, 9, 10][slots]

func fusion_progress(id: int, build: Array, levels: Array) -> Dictionary:
	var slots: = [0, 0, 0, 0, 0, 0]
	for spell in build: slots[int(spell.element)] += 1
	var shape: = recipe_shape(id)
	var elements: Array = ULT_RECIPES[id]
	var slot_gap: = 0
	var level_gap: = 0
	var total: = 0
	for i in range(shape.size()):
		var el: int = elements[i]
		slot_gap += maxi(0, shape[i] - slots[el])
		var need: = mastery_need(shape[i])
		level_gap += maxi(0, need - levels[el])
		total += need
	return {"elements": elements, "slots": slot_gap, "levels": level_gap, "total": total}

func available_ults(build: Array) -> Array:
	if build.size() != 4: return []
	var levels: = mastery(build)
	for id in ACTIVE_ULTIMATES:
		var progress: = fusion_progress(id, build, levels)
		if progress.slots == 0 and progress.levels == 0: return [id]
	return []

func awaken_ultimate(id: int):
	fused_ults.append(id)
	if destination == ULT_SHRINE_POSITION: destination = Vector2.INF
	first_climb.done(self, "merge")
	if id not in known_ults: known_ults.append(id)
	ultimate_notice = 0
	fusion_reward.begin(self, id)

func select_ultimate(id: int):
	if state != "grimoire" or grimoire_return == "title": return
	if id not in available_ults(spells): return
	if replay_id < 0 and id not in fused_ults:
		if not grimoire_at_shrine or not near_ultimate_shrine(): return
		awaken_ultimate(id)
	elif equipped_ult != id:
		sfx("reward")
	equipped_ult = id
	if tracked_recipe == id: tracked_recipe = -1

func ultimate_kind(build: Array) -> int:
	var options: Array = available_ults(build)
	if replay_id < 0:
		options = options.filter( func(id): return id in fused_ults)
	if equipped_ult in options: return equipped_ult
	return -1 if options.is_empty() else int(options[0])

func migrate_ults(record: Dictionary):
	if int(record.get("ultimate_version", 1)) >= 2: return
	var mapping = [4, 1, 3, 9, 14]
	var converted: Array = []
	for u in record.get("ultimates", []):
		if int(u) >= 0 and int(u) < 5: converted.append(mapping[int(u)])
	record["ultimates"] = converted
	record["ultimate_version"] = 2

func ultimate_cooldown_duration(u: int) -> float:
	return ULT_CD[u] * (1.0+pal_bonus(16)/100.0) * (1.0 - 0.02 * run_upgrade_level("hourglass")) * maxf(0.35, 1.0 - 0.024 * rank46(29) - rate(28))

func use_ultimate():
	var loan := first_climb.borrowed(self)
	var u := combat_ultimate()
	if u < 0 or ult_cooldown > 0.0 or ult_fx > 0 or room_clear: return
	if u != 15 and ultimate_targets(u) == 0:
		announce83("범위 안에 공격할 적이 없어요")
		return
	first_climb.done(self, "borrow" if loan else "cast")
	ult_uses += 1
	ult_cooldown = 0.0 if loan else ultimate_cooldown_duration(u)
	altar.spend_time(self)
	ult_last = u
	ult_fx = ULT_DURATION
	ult_pulses = ULT_WAVES - 1
	ult_cast_counts[u] = int(ult_cast_counts.get(u, 0)) + 1
	if options84.skill_fx: impact_pulse = spell_alpha()
	hit_pause81 = 0.065
	hit_pause_cd81 = 0.5
	spawn_motes81(player, COLORS[ULT_ELEMENTS[u]], 24, true, true)
	if not u in ult_history: ult_history.append(u)
	var counts = mastery(spells)
	ult_elements = ULT_RECIPES[u]
	var recipe: = ult_elements
	var power = 0.0
	for el in recipe: power += float(counts[el])
	var damage = (70.0 + power * 7.0) * effective_damage85() * [0.95, 1.2, 1.55, 1.9][recipe.size() - 1]
	damage *= (1.0 + 0.03 * rank46(28) + (rate(7) if recipe.size() > 1 else 0.0) + rate(31))
	damage *= 1.0+collection.rewards.growth.ultimate_bonus(self,u)/100.0
	ult_damage = damage
	ult_traits.start(self)
	ultimate_pulse(u, recipe, damage * 0.6, true)
	sfx("ultimate")

const FINISHER_TEXT: = {
	0: "화상 중인 적에게 추가 폭발", 1: "빙결된 적을 밀쳐냄",
	3: "체력이 가장 높은 적에게 집중 낙뢰", 7: "중독된 적의 독 3중첩 추가",
	15: "마지막 종소리에 보호막 +8", 16: "본체와 분신 사이의 적을 끌어당김",
	2: "본체 가까이에서 증기 폭발", 11: "독 중첩에 비례해 추가 감전",
	17: "분신 위치에 일식 폭발", 14: "본체와 분신을 잇는 균열"
}

func ultimate_finisher(id: int, damage: float, radius: float):
	var pals = collection.rewards
	var pet: int = pals.growth.specialist(id)
	var new_friend: bool = pet>=0 and not pals.unlocked(self,pet)
	collection.record(self, "ult%d" % id)
	if new_friend and pals.unlocked(self,pet):
		if pals.combat.guest==pet and int(meta.climb_pal)<0:
			meta.climb_pal=pet
			pals.combat.guest=-1
			save_meta()
		pals.celebrate(self)
		announce83(pals.name_for(self,pet)+(" joined · Ultimate damage +2%" if options84.english else " 합류 · 궁극기 피해 +2%"))
		notice_time83 = 2.8
	var clone: Vector2 = double_position if double_active else player
	var marked: Dictionary = ult_traits.storm_target(self) if id == 3 else {}
	var el: int = ULT_ELEMENTS[id]
	var center: Vector2 = clone if id == 17 else player
	add_player_visual(center, el, "cast", 65, 0.6)
	var mission_key: = "finish%d" % id
	var hits: = 0
	if id == 15:
		collection.record(self, mission_key)
		shield_hp += 8
		return
	for foe in enemies:
		if foe.hp <= 0 or foe.p.distance_to(center) > radius: continue
		var amount: = 0.0
		match id:
			0:
				if foe.burn > 0: amount = damage * 0.18
			1:
				if foe.get("freeze", 0) > 0 and not foe.boss:
					hits += 1
					var from: Vector2 = foe.p
					foe.p = move_actor(foe.p, player.direction_to(foe.p) * 52, foe.r)
					if hits <= 24 and options84.skill_fx and not seal_locked:
						add_player_visual(from, 1, "frost_wave", 32, 0.48, foe.p - from)
			3:
				if is_same(foe, marked):
					amount = damage * 0.55
					add_player_visual(player, 2, "link", 1, 0.5, foe.p - player)
			7:
				if foe.poison > 0:
					hits += 1
					foe["venom"] = mini(10, int(foe.get("venom", 0)) + 3)
					foe["poison_power"] = maxf(foe.get("poison_power", 0), damage * 0.05)
			16, 14:
				var contact: Vector2 = player if player.is_equal_approx(clone) else Geometry2D.get_closest_point_to_segment(foe.p, player, clone)
				if contact.distance_to(foe.p) > 65: continue
				if id == 14: amount = damage * 0.34
				elif not foe.boss:
					var before: Vector2 = foe.p
					traits.gather(self, foe, contact, 54)
					if double_active and before.distance_to(foe.p) > 0.1: hits += 1
			2:
				if player.distance_to(foe.p) <= 150: amount = damage * 0.32
			11: amount = damage * 0.035 * mini(10, int(foe.get("venom", 0)))
			17:
				if clone.distance_to(foe.p) <= 135: amount = damage * 0.36
		if amount > 0:
			var eligible: bool = (id not in [14, 17] or double_active) and (id != 11 or foe.get("venom", 0) >= 3)
			if eligible and boss_damage_scale(foe) > 0: hits += 1
			damage_with_leech(foe, amount, 0)
			add_player_visual(foe.p, el, "impact", 52, 0.45)
	collection.record(self, mission_key, hits)
	if id in [14, 16] and double_active: add_player_visual(player, el, "link", 1, 0.55, clone - player)

func ultimate_pulse(u: int, recipe: Array, damage: float, opening: bool, mimic: = false):
	UltimateWave.pulse(self, u, recipe, damage, opening, mimic)
	if not mimic and ult_fx > 0 and ult_last == u: ult_traits.beat(self)

func update_ultimate_echo(dt):
	if crown.id >= 0 or stage != 4 or island_region >= 0 or seal_locked or room_clear or not boss_spawned or boss_phase == 0 or phase_guard > 0.0: return
	var inherited: Array = echo_record.get("ultimates", [])
	if inherited.is_empty(): return
	if echo_ult_warning > 0.0:
		echo_ult_warning -= dt
		if echo_ult_warning <= 0.0:
			if player.distance_to(echo_ult_pos) < 180.0: take_boss_hit(28.0)
			for el in ULT_RECIPES[echo_ult_kind]:
				add_spell_visual(echo_ult_pos, el, "field", 180.0, 0.85)
		return
	echo_ult_timer -= dt
	if echo_ult_timer <= 0.0:
		echo_ult_timer = 16.0
		echo_ult_kind = clampi(int(inherited[int(elapsed) % inherited.size()]), 0, ULT_NAMES.size() - 1)
		echo_ult_pos = player
		echo_ult_warning = 1.4

func draw_finisher_cue(id: int):
	var clone: Vector2 = double_position if double_active else player
	var tint: Color = COLORS[ULT_ELEMENTS[id]].lightened(0.35)
	var width: = 2.0
	if id in [0, 7, 11]:
		var radius_sq: = pow(ultimate_radius(id), 2)
		for foe in enemies:
			if foe.hp <= 0 or player.distance_squared_to(foe.p) > radius_sq: continue
			var marked: bool = (id == 0 and foe.burn > 0) or (id == 7 and foe.poison > 0) or (id == 11 and foe.get("venom", 0) > 0)
			if marked: draw_target.draw_rect(Rect2(Vector2(foe.p) - Vector2(3, 21), Vector2(6, 6)), tint, false, 2)
		return
	if id in [14, 16]:
		draw_target.draw_dashed_line(player, clone, tint, width, 8.0)
		return
	var center: Vector2 = clone if id == 17 else player
	if id == 3:
		var enemy: Dictionary = ult_traits.storm_target(self)
		if enemy.is_empty() or player.distance_to(enemy.p) > ultimate_radius(id): return
		center = enemy.p
	var extent: = 135.0 if id == 17 else (150.0 if id == 2 else 24.0)
	for side in range(4):
		var angle: = side * PI / 2
		draw_target.draw_arc(center, extent, angle - 0.24, angle + 0.24, 8, tint, width)

func draw_ultimate_visual():
	if echo_ult_warning > 0.0:
		var c = COLORS[ULT_ELEMENTS[echo_ult_kind]]
		battle_art.attack(self, {"pos": echo_ult_pos, "radius": 180.0, "inner": 0.0, "active": false, "warning": echo_ult_warning}, c)
		text_center_fit(echo_ult_pos - Vector2(0, 28), ULT_NAMES[echo_ult_kind], 240, 20, c)

const GRIMOIRE_CLOSE: = Rect2(1030, 24, 210, 48)
var recipe_filter: = -1
var guidebook: = preload("res://fusion_guide.gd").new()
var tracked_recipe: = -1
var ready_recipes_only: = false
const READY_FILTER: = Rect2(45, 635, 195, 42)

func track_recipe_input(event) -> bool:
	if state != "grimoire" or grimoire_return == "title": return false
	if event is InputEventMouseButton and event.pressed:
		var point: Vector2 = make_input_local(event).position
		if event.button_index == MOUSE_BUTTON_LEFT and general_change.available(self) and general_change.ENTRY.has_point(point):
			general_change.open(self)
			return true
		if event.button_index == MOUSE_BUTTON_LEFT and can_change_spell() and CHANGE_SPELL.has_point(point):
			book_reforge = true
			state = "reforge_slot"
			return true
		if event.button_index == MOUSE_BUTTON_LEFT and guidebook.ALL.has_point(point):
			guidebook.show_all = not guidebook.show_all
			recipe_filter = -1
			ready_recipes_only = false
			return true
		if event.button_index == MOUSE_BUTTON_LEFT and READY_FILTER.has_point(point):
			ready_recipes_only = not ready_recipes_only
			return true
		if event.button_index == MOUSE_BUTTON_RIGHT:
			var recipes: = visible_recipes()
			for i in range(recipes.size()):
				if grimoire_rect(i, recipes.size()).has_point(point):
					tracked_recipe = -1 if tracked_recipe == recipes[i] else int(recipes[i])
					return true
	return false

func visible_recipes() -> Array:
	var recipes: Array = []
	var build: Array = [] if grimoire_return == "title" else spells
	var levels: = mastery(build)
	var scores: = {}
	var shortlist: = grimoire_return != "title" and not guidebook.show_all and recipe_filter < 0
	var preferred: = guidebook.goal(self, build)
	for id in ACTIVE_ULTIMATES:
		var info: = fusion_progress(id, build, levels)
		if recipe_filter >= 0 and recipe_filter not in ULT_RECIPES[id]: continue
		if grimoire_return != "title" and ready_recipes_only and (info.slots > 0 or info.levels > 0): continue
		if shortlist and info.slots + build.size() > 4 and id != preferred: continue
		scores[id] = -1 if id == preferred else (ACTIVE_ULTIMATES.find(id) if shortlist else info.slots * 100 + info.levels)
		recipes.append(id)
	if grimoire_return != "title": recipes.sort_custom( func(a, b): return scores[a] < scores[b] or (scores[a] == scores[b] and a < b))
	return recipes.slice(0, 3) if shortlist else recipes

func element_filter_rect(el: int) -> Rect2:
	return Rect2(148 + el * 166, 86, 151, 44)

func grimoire_rect(index: int, total: int = -1) -> Rect2:
	if total < 0: total = visible_recipes().size()
	if total <= 3 and grimoire_return != "title": return Rect2(455 + (index - (total - 1) * 0.5) * 391, 174, 370, 416)
	if total <= 5: return Rect2(524 + (index - (total - 1) * 0.5) * 246, 241, 232, 222)
	var column: = index % 5
	var y: = 171 if index < 5 else 399
	return Rect2(40 + column * 242, y, 232, 222)

func draw_fusion_icon(center: Vector2, id: int, size: float):
	if id in ACTIVE_ULTIMATES:
		var tone: = Color(battle_art.ART[id][0])
		draw_target.draw_circle(center, size * 0.53, Color("151632"))
		draw_target.draw_arc(center, size * 0.51, 0, TAU, 40, Color(tone, 0.85), 2, true)
		battle_art.stamp(self, id, center, size, 1)
		return
	var recipe: Array = ULT_RECIPES[id]
	var tint: Color = COLORS[ULT_ELEMENTS[id]]
	draw_target.draw_circle(center, size * 0.51, Color("21192e"), true, -1, true)
	draw_target.draw_arc(center, size * 0.49, 0, TAU, 40, Color(tint, 0.72), 2, true)
	if id in [15, 16]:
		var side: = Vector2.ONE * size * 0.85
		draw_target.draw_texture_rect_region(preload("res://art/reboot100/celestial-ultimates.png"), Rect2(center - side * 0.5, side), Rect2((id - 15) * 96, 0, 96, 96))
	elif recipe.size() == 1:
		draw_skill_icon(center, recipe[0], "Field" if id in [7, 16] else ("Orbit" if id in [1, 15] else "Bolt"), size * 0.88)
	else:
		for i in range(recipe.size()):
			var offset: = Vector2.from_angle( - PI * 0.75 + i * TAU / recipe.size()) * size * 0.22
			draw_skill_icon(center + offset, recipe[i], "", size * (0.58 if recipe.size() == 2 else 0.46))

func draw_grimoire():
	draw_menu_backdrop()
	if reaction_page:
		draw_reaction_book()
		return
	cute_button(REACTION_TAB, "원소 연계")
	if not fusion_reward.header(self): MoonUI.heading(self, 63, "궁극기 합성")
	var from_title: bool = grimoire_return == "title"
	var at_shrine: = grimoire_at_shrine and near_ultimate_shrine() and not from_title
	var counts: = mastery([] if from_title else spells)
	for el in range(ELEMENTS.size() if from_title or guidebook.show_all or recipe_filter >= 0 else 0):
		var badge: = element_filter_rect(el)
		cute_panel(badge, Color("252344"), Color(COLORS[el], 0.55), 14, 1)
		if recipe_filter == el or badge.has_point(ui_cursor.position): draw_hover_rim(badge, 14)
		draw_skill_icon(badge.position + Vector2(29, 22), el, "", 33)
		label_fit(badge.position + Vector2(54, 28), ko(ELEMENTS[el]) if from_title else "%s  %d" % [ko(ELEMENTS[el]), counts[el]], 91, 17, COLORS[el])
	var unlocked: = [] if from_title else available_ults(spells)
	var selected: = -1 if from_title else ultimate_kind(spells)
	var recipes: = visible_recipes()
	var inspected: = -1
	var plan: = guidebook.goal(self, spells) if not from_title else -1
	if not from_title:
		cute_button(guidebook.ALL, "내 조합" if guidebook.show_all else "전체 도감")

	for index in range(recipes.size()):
		var id: int = recipes[index]
		var r: = grimoire_rect(index, recipes.size())
		var info: = fusion_progress(id, [] if from_title else spells, counts)
		var recipe: Array = info.elements
		var shape: = recipe_shape(id)
		var tint: Color = COLORS[ULT_ELEMENTS[id]]
		var ready: = id in unlocked
		var tracked: bool = not from_title and plan == id
		if not from_title and recipes.size() <= 3:
			guidebook.recipe_card(self, r, id, counts, tracked, ready, selected == id, at_shrine)
			continue
		cute_panel(r, Color("20203e").lerp(tint, 0.15 if ready else 0.035), MOON_GOLD if selected == id else MOON_BLUE if tracked else Color("666591"), 19, 2 if selected == id or tracked else 1)
		if r.has_point(ui_cursor.position):
			inspected = id
			draw_hover_rim(r, 19, ready)
		var cx: = r.get_center().x
		label_fit(r.position + Vector2(12, 23), "%d초" % ceili(ULT_CD[id] if from_title else ultimate_cooldown_duration(id)), 58, 15, Color("d7c5db"))
		draw_fusion_icon(Vector2(cx, r.position.y + 39), id, 59)
		text_center_fit(Vector2(cx, r.position.y + 92), ULT_NAMES[id], 216, 20, Color("fff0e5"))
		text_center_fit(Vector2(cx, r.position.y + (121 if from_title else 114)), recipe_rule(id), 218, 16 if from_title or touch.enabled else 14, Color("dccbe1"))
		var gap: = minf(62, 216.0 / recipe.size())
		for j in range(recipe.size()):
			var el: int = recipe[j]
			var need: = mastery_need(shape[j])
			var pos: = Vector2(cx - 3 + (j - (recipe.size() - 1) * 0.5) * gap, r.position.y + (153 if from_title else 137))
			if tracked and first_climb.eligible(self) and not meta.lessons.has("merge") and (counts[el] < need or el in guidebook.gaps(self, id, spells)):
				draw_arc(pos - Vector2(9, 0), 15, 0, TAU, 24, Color(MOON_GOLD, 0.7 + 0.26 * sin(anim_time * 5)), 2)
			draw_skill_icon(pos - Vector2(9, 0), el, "", 24)
			text_center_fit(pos + Vector2(16, 5), str(need) if from_title else "%d/%d" % [mini(counts[el], need), need], 32, 14, COLORS[el])
		var specialty: String = ULT_DETAILS[id]
		if from_title:
			text_center_fit(Vector2(cx, r.position.y + 196), specialty, 212, 16, MOON_BLUE)
			continue
		text_center_fit(Vector2(cx, r.position.y + 178), specialty, 216, 15, MOON_BLUE)
		var missing: int = info.levels
		var track: = Rect2(cx - 70, r.position.y + 152, 140, 5)
		var progress: float = 1.0 - float(missing + info.slots) / (info.total + 4)
		cute_panel(track, Color("4c3f55"), Color.TRANSPARENT, 2, 0)
		if progress > 0: cute_panel(Rect2(track.position, Vector2(140 * progress, 5)), tint, Color.TRANSPARENT, 2, 0)
		if tracked and selected != id: label_fit(r.position + Vector2(159, 23), "추적 중" if tracked_recipe == id else ("Possible" if options84.english else "후보"), 65, 13, MOON_BLUE)
		var tag: = "장착 중" if id == selected else ("장착" if id in fused_ults or replay_id >= 0 else ("합성" if at_shrine else "제단에서 합성")) if ready else "숙련도 %d 부족" % missing
		if not ready:
			if run_slot_cap < 4: tag = "2칸 제한 중"
			elif info.slots + spells.size() > 4: tag = "주문 교체 필요"
			elif info.slots: tag = ko(ELEMENTS[guidebook.gaps(self, id, spells)[0]]) + " 주문 배우기"
		var can_fuse: bool = ready and at_shrine and id not in fused_ults
		if can_fuse: tag = "합성" if touch.enabled else "합성 · Enter"
		var button_tint: = MOON_GOLD if can_fuse else (Color("45407a") if ready else Color("333153"))
		cute_panel(Rect2(cx - 73, r.end.y - 36, 146, 26), button_tint, Color.TRANSPARENT, 12, 0)
		text_center_fit(Vector2(cx, r.end.y - 18), tag, 134, 16 if touch.enabled else 14, Color("241633") if can_fuse else (Color("ffdfa6") if ready else Color("c8b7ce")))
	if not from_title:
		cute_button(READY_FILTER, "준비된 조합만" if not ready_recipes_only else "준비된 조합만 ✓", ready_recipes_only)
		if recipes.is_empty(): centered(363, "조건에 맞는 조합이 없어요", 23, Color("decde2"))
		var focus: = inspected if inspected >= 0 else (plan if plan in recipes or recipes.is_empty() else int(recipes[0]))
		if can_change_spell():
			cute_button(CHANGE_SPELL, ("Swap spell  " if options84.english else "주문 교체  ") + "%d G" % reforge_price(), true)
		if general_change.available(self):
			cute_button(general_change.ENTRY, "Swap perk" if options84.english else "공용 강화 교체")
		if focus in recipes and recipes.size() > 3:
			text_center_fit(Vector2(606, 664), guidebook.next_step(self, focus), 344, 18, MOON_BLUE)
	elif inspected >= 0:
		text_center_fit(Vector2(640, 665), FINISHER_TEXT[inspected] + " · 반경 %d · %.1f초 동안 %d파동" % [roundi(ultimate_radius(inspected)), ULT_DURATION, ULT_WAVES], 1120, 17, MOON_GOLD)
	else:
		centered(665, "Numbers next to elements show required mastery" if options84.english else "속성 옆 숫자는 필요한 숙련도예요", 17, Color("c6bedf"))
	cute_button(GRIMOIRE_CLOSE, "닫기" if touch.enabled else "닫기 · ESC")

func closest_recipe() -> Array:
	var best = [0, 0, 0]
	var best_score: = 9999
	var levels: = mastery(spells)
	for id in ACTIVE_ULTIMATES:
		var info: = fusion_progress(id, spells, levels)
		var score: int = info.slots * 100 + info.levels
		if score < best_score:
			best_score = score
			best = [id, info.total - info.levels, info.total]
	return best


func can_change_spell() -> bool:
	return not reaction_page and replay_id < 0 and not spells.is_empty() and (grimoire_return == "play" or (grimoire_return == "pause" and pause_return == "play"))

func reforge_back():
	match state:
		"reforge_confirm": state = "reforge_recipe"
		"reforge_recipe":
			reforge_cache.clear()
			state = "reforge_slot"
		"reforge_shape": state = "reforge_element"
		"reforge_element": state = "reforge_slot"
		"reforge_slot":
			state = "grimoire" if book_reforge else "play"
			book_reforge = false

func reforge_price(offset: = 0) -> int:
	var n: int = reforge_count + offset
	if perk(32) and n == 0: return 0
	var price: = shop_price([150, 225, 350, 500, 750][mini(n, 4)])
	return roundi(price * (1.0 - 0.05 * rank46(36)))

func prepare_reforge(i: int):
	reforge_slot = i
	reforge_element_choice = -1
	state = "reforge_element"

func choose_reforge_element(el: int):
	if reforge_slot < 0 or reforge_slot >= spells.size(): return
	reforge_element_choice = el
	state = "reforge_shape"

func inherited_power(previous: Dictionary) -> int:
	return clampi(floori(float(previous.power) * (0.75 + 0.05 * rank46(37))), 1, SPELL_POWER_CAP)

func reforged_spell(previous: Dictionary, element: int, shape: String) -> Dictionary:
	var inherited_level: = inherited_power(previous)
	var inherited_mastery: = floori(float(previous.get("mastery_bonus", 0)) * (0.75 + 0.05 * rank46(37)))
	var result: = {"element": element, "shape": shape, "power": inherited_level, "mastery_bonus": inherited_mastery, "clock": 0.0, "effect": "None"}
	if perk(33):
		for effect in ["Blast", "Chain", "Leech"]:
			if has_trait(previous, "effect", effect):
				add_trait(result, "effect", effect)
				break
	return result



func reconcile_training(slot: int):
	var spell: Dictionary = spells[slot]
	slot_training[slot] = mini(slot_training[slot], maxi(0, int(spell.power) - 1))
	support_training[slot] = mini(support_training[slot], spell_supports(spell).size())

func commit_reforge_shape(shape: String):
	if state != "reforge_shape" or shape not in ATTACK_TYPES: return
	if reforge_slot < 0 or reforge_slot >= spells.size() or gold < reforge_price() or reforge_element_choice < 0: return
	var previous = spells[reforge_slot]
	if int(previous.element) == reforge_element_choice and str(previous.shape) == shape: return
	var paid: = reforge_price()
	spells[reforge_slot] = reforged_spell(previous, reforge_element_choice, shape)
	reconcile_training(reforge_slot)
	finish_reforge(paid, 1)

func finish_reforge(paid: int, count: int):
	gold -= paid
	reforge_count += count
	reforge_cache.clear()
	var viable: Array = guidebook.viable(self, spells)
	if tracked_recipe not in viable: tracked_recipe = -1
	if reforge_target not in viable: reforge_target = -1
	equipped_ult = ultimate_kind(spells)
	known_ults = available_ults(spells)
	pending_door = -1
	last_pick_frame = Engine.get_process_frames()
	state = "grimoire" if book_reforge else "play"
	book_reforge = false
	sfx("reward")

func rank46(i: int) -> int:

	return int(meta.ranks[i]) if i < meta.ranks.size() else 0

func perk(i: int) -> bool:
	return i in active_perks

func gold_reward(amount: int, extra := 0.0) -> float:
	return run_difficulty * amount * (1.0 + 0.05 * rank46(18) + shop_gold_bonus + extra + rate(29)) * (1.0+pal_bonus(18)/100.0)

func projected_gold(amount: int) -> int:
	return floori(reward_total(gold_fraction, gold_reward(amount)))

func gain_gold(amount: int) -> int:
	gold_fraction = reward_total(gold_fraction, gold_reward(amount))
	var whole = floori(gold_fraction)
	gold += whole
	total_gold += whole
	collection.record(self, "gold", whole)
	gold_fraction -= whole
	return whole

func shop_price(amount: int) -> int:
	return roundi(amount * (1.0 - 0.04 * rank46(33) - rate(33) + (0.3 if perk(29) else 0.0)))

func permanent_bonus_preview(id: int, rank: int) -> String:
	var bonus: Array = META_BONUSES[id]
	var cap: int = META_CAP[id]
	var unit: String = bonus[2]
	var current: = str(snappedf(rank * float(bonus[1]), 0.01)).trim_suffix(".0") + unit if rank else "0" + unit
	var limit: = str(snappedf(cap * float(bonus[1]), 0.01)).trim_suffix(".0") + unit
	if rank >= cap: return "%s %s · 최대" % [bonus[0], limit]
	var after: = str(snappedf((rank + 1) * float(bonus[1]), 0.01)).trim_suffix(".0") + unit
	return "%s %s → %s" % [bonus[0], current, after]

func meta_price(i: int) -> int:
	return meta_rank_price(i, rank46(i))

func upgrade_quote(id: int, bulk: bool) -> Vector2i:
	var rank: = rank46(id)
	var total: = 0
	var levels: = 0
	for next_rank in range(rank, META_CAP[id]):
		var cost: = meta_rank_price(id, next_rank)
		if total + cost > int(meta.shards): break
		total += cost
		levels += 1
		if not bulk: break
	return Vector2i(levels, total)

func meta_rank_price(i: int, rank: int) -> int:
	var base = 30 if i < 6 else (90 if META_CAP[i] <= 2 else 45)
	return roundi(base * [1.0, 1.6, 2.6, 4.2, 6.8][mini(rank, 4)])

enum Currency{NONE, SHARD, CORE, SEAL, GOLD}

func draw_currency_icon(center: Vector2, kind: Currency):
	if kind == Currency.GOLD:
		draw_target.draw_circle(center, 8, Color("b77942"))
		draw_target.draw_circle(center - Vector2(0, 1), 6, Color("ffdb8f"))
		draw_target.draw_rect(Rect2(center + Vector2(-1, -4), Vector2(2, 6)), Color("d48a46"))
	elif kind == Currency.SEAL:
		for side in [-1, 1]:
			draw_target.draw_rect(Rect2(center + Vector2(side * 3 - 2, 3), Vector2(4, 7)), Color("e5a3bd"))
		draw_target.draw_circle(center - Vector2(0, 2), 7, Color("e7bb76"))
		draw_target.draw_circle(center - Vector2(0, 2), 5, Color("946093"))
		draw_target.draw_rect(Rect2(center - Vector2(2, 4), Vector2(4, 4)), Color("ffdfad"))
	elif kind == Currency.SHARD:
		var top: = center + Vector2(2, -10)
		var left: = center + Vector2(-7, 0)
		var bottom: = center + Vector2(-2, 10)
		var right: = center + Vector2(7, -2)
		var facet: = center + Vector2(0, 1)
		draw_target.draw_colored_polygon(PackedVector2Array([top, right, bottom, left]), Color("5faad3"))
		draw_target.draw_colored_polygon(PackedVector2Array([top, left, facet]), Color("c8fffc"))
		draw_target.draw_colored_polygon(PackedVector2Array([top, facet, right]), Color("8de7f2"))
		draw_target.draw_colored_polygon(PackedVector2Array([left, bottom, facet]), Color("81c4e6"))
	else:
		draw_target.draw_circle(center, 8, Color("e6b68c"), true, -1, true)
		draw_target.draw_circle(center, 6, Color("9764c1"), true, -1, true)
		draw_target.draw_circle(center + Vector2(1, -1), 4, Color("e1a8ef"), true, -1, true)
		draw_target.draw_circle(center + Vector2(-1, -3), 2, Color("fff0d6"), true, -1, true)
		draw_target.draw_line(center + Vector2(-9, 5), center + Vector2(8, -5), Color("f4cc98"), 1.6, true)

func draw_currency_value(bounds: Rect2, kind: Currency, value: String, size: int, tint: Color = Color.WHITE):
	value = fit_text(value, bounds.size.x - 24, size)
	var width: = font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var left: = bounds.get_center().x - (width + 24.0) * 0.5
	draw_currency_icon(Vector2(left + 9, bounds.get_center().y), kind)
	label_fit(Vector2(left + 24, bounds.get_center().y + size * 0.35), value, bounds.size.x - 24, size, tint)

func draw_wallet():
	var balances: = [meta.shards, meta.cores, meta.sanctuary_gold]
	var names: = ["마력 파편", "비전 핵", "성소 인장"]
	for i in range(3):
		var bounds: = Rect2(470 + i * 117, 76, 108, 29)
		cute_panel(bounds, Color("222441"), Color("565886"), 14, 1)
		draw_currency_value(bounds, [Currency.SHARD, Currency.CORE, Currency.SEAL][i], str(int(balances[i])), 16)
		if bounds.has_point(ui_cursor.position):
			draw_hover_rim(bounds, 14)
			text_center_fit(bounds.get_center() + Vector2(0, 28), names[i], 105, 12, Color("e4cfe9"))

func draw_run_rewards(y: float):
	var amounts: = [earned_shards, earned_cores, earned_seals]
	for i in 3:
		draw_currency_value(Rect2(430 + i * 140, y - 24, 140, 32), [Currency.SHARD, Currency.CORE, Currency.SEAL][i], "+%d" % amounts[i], 20, MOON_GOLD if i == 2 else Color.WHITE)

func draw_sanctuary_item(r: Rect2, title: String, detail: String, price: String, icon_key: String, available: bool, currency: Currency = Currency.NONE, shortfall: int = 0, element: int = -1):
	var upgrade: bool = state == "meta"
	var hot: = available and button_hot(r) and not sanctuary.filtering
	var fill: = Color("282040", 0.97) if available else Color("1c1934", 0.94)
	var edge: = MOON_GOLD if hot else Color("74608e") if available else Color("48405e")
	cute_panel(r, fill.lightened(0.1) if hot else fill, edge, 18 if upgrade else 12, 2 if hot else 1)
	var badge: = Vector2(r.position.x + (48 if upgrade else 37), r.get_center().y)
	var size: = 56 if upgrade else 42
	var tone: Color = COLORS[element] if element >= 0 else MOON_GOLD if hot else Color("bf9eff")
	MoonUI.medallion(self, badge, 32 if upgrade else 25, tone, hot)
	if element >= 0:
		draw_skill_icon(badge, element, "", size)
	else:
		var cell: = UPGRADE_ICON_KEYS.find(icon_key)
		draw_target.draw_texture_rect_region(UPGRADE_PIXEL_ICONS, Rect2(badge - Vector2.ONE * size * 0.5, Vector2.ONE * size), Rect2(cell % 5 * 72, floori(cell / 5.0) * 72, 72, 72))
	if upgrade:
		label_fit(r.position + Vector2(96, 46), title, 286, 24, sanctuary.WHITE)
		label_fit(r.position + Vector2(96, 81), detail, 292, 19, Color("cfcee9"))
		var buy: = Rect2(r.end.x - 137, r.get_center().y - 25, 116, 50)
		if currency == Currency.NONE:
			text_center_fit(buy.get_center() + Vector2(0, 6), price, 116, 17, MOON_GOLD)
		elif available:
			var face: = button_face(buy, hot, hot)
			draw_currency_value(face, currency, price + "  +", 19, BUTTON_INK if hot else MOON_TEXT)
		else:
			draw_currency_value(buy, currency, "%d 부족" % shortfall if r.has_point(ui_cursor.position) else price, 17, Color("d6bed4"))
		return
	label_fit(r.position + Vector2(82, 40), title, r.size.x - 240, 23, sanctuary.WHITE)
	label_fit(r.position + Vector2(82, 73), detail, r.size.x - 230, 16 if options84.english else 18, Color("ccbcd8"))
	var chip: = Rect2(r.end.x - 158, r.position.y + 23, 143, 36)
	if currency != Currency.NONE:
		var missing: = shortfall > 0
		cute_panel(chip, Color("403345") if missing else Color("344451"), Color.TRANSPARENT, 11, 0)
		var amount: = "%d 부족" % shortfall if missing and r.has_point(ui_cursor.position) else price
		draw_currency_value(chip, currency, amount, 18, Color("ffd598") if missing else Color("e2f6ff"))
	else:
		cute_panel(chip, Color("38375f"), Color.TRANSPARENT, 11, 0)
		text_center_fit(chip.get_center() + Vector2(0, 5), price, 134, 14 if options84.english else 16, Color("fff1e6"))

func draw_rank_gauge(start: Vector2, rank: int, cap: int):
	for n in range(cap):
		var filled: = n < rank
		cute_panel(Rect2(start + Vector2(31 * n, 0), Vector2(26, 8)), MOON_GOLD if filled else Color("343451"), Color("c79859") if filled else Color("616087"), 4, 1)

func catalog_rows() -> int:
	return 3 if state == "meta" else 4

func catalog_max_row() -> int:
	var count: = sanctuary.ids(self).size()
	return maxi(0, ceili(count / 2.0) - catalog_rows())

func catalog_track() -> Rect2:
	return Rect2(1208, 182, 12, 454) if state == "meta" else Rect2(1208, 182, 14, 448)

func set_catalog_row(row: int):
	if state == "meta": meta_top_row = clampi(row, 0, catalog_max_row())
	else: perk_top_row = clampi(row, 0, catalog_max_row())

func catalog_thumb() -> Rect2:
	var track: = catalog_track()
	var row: = meta_top_row if state == "meta" else perk_top_row
	var maximum: = catalog_max_row()
	var height: = track.size.y * catalog_rows() / (maximum + catalog_rows())
	var offset: = (track.size.y - height) * row / float(maxi(1, maximum))
	return Rect2(track.position + Vector2(2, offset), Vector2(10, height))

func scroll_catalog_to(y: float):
	if catalog_max_row() == 0: return
	var track: = catalog_track()
	set_catalog_row(roundi((y - track.position.y - catalog_grab_offset) / (track.size.y - catalog_thumb().size.y) * catalog_max_row()))

func draw_catalog_end():
	if catalog_max_row() == 0: return
	cute_panel(catalog_track(), Color("2e2b4b"), Color.TRANSPARENT, 7, 0)
	cute_panel(catalog_thumb(), Color("ceb7f1"), Color.TRANSPARENT, 5, 0)
	if state == "meta": return
	var row: = perk_top_row
	var total: = sanctuary.ids(self).size()
	text_center_fit(Vector2(640, 660), "%d–%d / %d" % [mini(total, row * 2 + 1), mini(row * 2 + 8, total), total], 200, 13, Color("e3d2e6"))


func meta_rect(i: int) -> Rect2:
	return Rect2(88 + (i % 2) * 560, 182 + floori(i / 2.0) * 158, 542, 138)

func perk_rect(i: int) -> Rect2:
	return Rect2(88 + (i % 2) * 560, 182 + floori(i / 2.0) * 116, 542, 100)

func advanced_story_unlock() -> bool:
	return int(meta.wins) >= 3 or meta.endings.size() >= 3 or int(meta.hard_wins) > 0

func perk_budget() -> int:
	return int(meta.legacy_capacity) + (6 if advanced_story_unlock() or meta.spire_unlocked else (4 if int(meta.wins) > 0 or meta.archipelago_unlocked else 3))

func perk_points() -> int:
	var n = 0
	for i in meta.equipped46: n += PERK_COST[int(i)]
	return n

func perk_price(i: int) -> int:
	return PERK_COST[i] + 1

func perk_requirement(i: int) -> String:
	match i:
		0, 1, 2, 3, 34, 35:
			if not [0, 1, 3, 7, 15, 16][forge.ELEMENT_IDS.find(i)] in meta.used_ults: return "해당 궁극기 사용"
		7:
			if not meta.four_element_win: return "4속성 보스 격파"
		15:
			if not advanced_story_unlock() and not meta.spire_unlocked: return "60층 돌파"
		16:
			if not meta.low_hp_win: return "체력 10%↓ 보스 격파"
		28:
			if not ACTIVE_ULTIMATES.all( func(id): return id in meta.used_ults): return "궁극기 %d종 사용" % ACTIVE_ULTIMATES.size()
		30:
			if int(meta.highest_spell) < SPELL_POWER_CAP: return "마법 Lv.%d 달성" % SPELL_POWER_CAP
		31:
			if not meta.paradox_win: return "역설 후 보스 격파"
	return ""

func perk_block(i: int) -> String:
	if i in forge.ELEMENT_IDS and meta.equipped46.any( func(x): return x in forge.ELEMENT_IDS):
		return "속성 유산 해제 필요"
	var missing: int = perk_points() + PERK_COST[i] - perk_budget()
	return "장착 포인트 %d점 부족" % missing if missing > 0 else ""

func toggle_perk(i: int):
	if i in meta.equipped46:
		meta.equipped46.erase(i)
		menu_notice = PERK_NAMES[i] + " 해제"
		save_meta()
		return
	var owned: bool = i in meta.perks46
	if not owned:
		var requirement: = perk_requirement(i)
		if requirement != "": menu_notice = requirement;return
		if int(meta.cores) < perk_price(i):
			menu_notice = "비전 핵 %d개 부족" % (perk_price(i) - int(meta.cores))
			return
	if perk_block(i) != "":
		menu_notice = perk_block(i)
		return
	if not owned:
		meta.cores -= perk_price(i)
		meta.perks46.append(i)
	meta.equipped46.append(i)
	menu_notice = PERK_NAMES[i] + (" 장착" if owned else " 해금 · 장착")
	save_meta()


func transform83(pos: Vector2, angle: float = 0.0, scaling: Vector2 = Vector2.ONE):
	if world_draw98:
		var local98: Transform2D = Transform2D(angle, scaling, 0.0, pos)
		var ground98: = Transform2D(0, project98(Vector2.ZERO))
		draw_target.draw_set_transform_matrix(ground98 * local98)
	else:
		draw_target.draw_set_transform(pos + draw_offset83, angle, scaling)

func announce83(message: String):
	notice83 = message
	notice_time83 = 1.65

func gimmick_position83() -> Vector2:
	return [Vector2(640, 390), Vector2(570, 145), Vector2(875, 630), Vector2(445, 680), Vector2(970, 260)][stage]

func has_region_device() -> bool:
	if replay_id >= 0: return false
	if not endless_mode: return room != LAST_ZONE83
	return not exit_open and not (boss_spawned and island_region < 0 and stage in [0, 4] and not gimmick_used83)

func device_name() -> String:
	return helper.NAMES[helper.region(self)] if island_region >= 0 else GIMMICK83[stage]

func device_action() -> String:
	return "E · " + helper.TIPS[helper.region(self)] if island_region >= 0 else DEVICE_ACTIONS[stage]

func update_region_device(dt: float):
	device.haste_left = maxf(0, device.haste_left - dt)
	if device_pulses <= 0 or room_clear: return
	device_clock -= dt
	if device_clock > 0.0: return
	device_pulses -= 1
	device_clock = 0.72
	if stage in [1, 4]:
		for spell in spells:
			cast(spell)
		return
	var radius: = 370.0 - 70.0 * device_pulses
	var centers: Array[Vector2] = [player]
	if double_active:
		centers.append(double_position)
		add_spell_visual(player, 2, "link", 1, 0.4, double_position - player)
	for center in centers:
		add_spell_visual(center, 2, "field", radius, 0.66, Vector2.RIGHT, 5)

	for enemy in enemies:
		if enemy.p.distance_squared_to(player) > radius * radius and ( not double_active or enemy.p.distance_squared_to(double_position) > radius * radius): continue
		damage_with_leech(enemy, enemy.max * (0.035 if enemy.boss else (0.16 if enemy.elite else 0.33)), 0.0)
		if not enemy.boss: enemy.slow = maxf(enemy.get("slow", 0.0), 1.4)
		spawn_motes81(enemy.p, COLORS[2], 4, false)
	sfx("boss")

const REGION_CACHES: = [
	["소풍 도시락", "골드 12 · 보호막 +12", "shield"],
	["서고의 책갈피", "골드 12 · 경험치 +10", "xp"],
	["성소의 약초", "골드 12 · 상태 정화 · 체력 +12", "heal"],
	["예비 축전지", "골드 12 · 궁극기 대기 −10초", "haste"],
	["거울 조각함", "골드 12 · 분신 완충", "reforge"]]

func fill_echo():
	echo_charge = ECHO_CAPACITY
	charged_slot = posmod(echo_slot, spells.size())

func collect_cache(index: int):
	var before: int = gold
	var detail: = ""
	gain_gold(12)
	match stage:
		0: shield_hp += 12
		1: receive_xp(10)
		2:
			status_burn = 0
			status_poison = 0
			status_slow = 0
			heal(12)
		3: detail = " · " + altar.shorten(self, 10)
		4: altar.charge(self, false)
	services[index] = ""
	sfx("reward")
	announce83("%s · +%d G" % [REGION_CACHES[stage][0], gold - before] + detail)

func use_spring(index: int):
	var missing: = clampf(max_hp - hp, 0, 30)
	var shield: = minf(15, (30 - missing) * 0.5)
	var cleanse: bool = status_burn > 0 or status_poison > 0 or status_slow > 0
	var frozen: = 0
	for enemy in enemies:
		if enemy.boss or enemy.hp <= 0 or player.distance_squared_to(enemy.p) > SPRING_RADIUS * SPRING_RADIUS: continue
		enemy["freeze"] = maxf(2, enemy.get("freeze", 0.0))
		spawn_motes81(enemy.p, Color("93edff"), 5, false)
		frozen += 1
	if no_heal:
		if not cleanse and frozen == 0:
			announce83("계약으로 회복 불가")
			return
		shield = 0
	if frozen > 0: add_spell_visual(player, 1, "field", SPRING_RADIUS, 0.62, Vector2.RIGHT, 5)
	heal(missing)
	shield_hp += shield
	status_burn = 0
	status_poison = 0
	status_slow = 0
	services[index] = ""
	sfx("reward")
	announce83("회복 샘 · %d마리 빙결" % frozen if frozen > 0 else ("정화의 샘" if cleanse else ("보호막 +%d" % roundi(shield) if missing == 0 else "회복 샘")))

func interact83():
	if at_portal():
		if portal_guide.stairs(self) and player.distance_to(exit_position) > 10:
			portal_guide.walking = true
			return
		if portal_guide.stairs(self): passage.begin(self,false)
		else: enter_exit()
		return
	for index in range(services.size()):
		if not services[index].is_empty() and player.distance_to(SERVICE_POINTS[index]) <= SERVICE_REACH:
			match services[index]:
				"Cache": collect_cache(index)
				"Challenge": start_challenge(index)
				"Spring": use_spring(index)
				_: open_service(services[index])
			return
	if near_ultimate_shrine():
		var recipe: = guidebook.ready_recipe(self)
		open_magic_book()
		if recipe >= 0: select_ultimate(recipe)
		return
	if not has_region_device(): return
	if player.distance_to(gimmick_position83()) > 95.0 or seal_locked: return
	if gimmick_used83:
		announce83(helper.TIPS[helper.id] if helper.id >= 0 else "결투 중")
		return
	if room_clear: return
	if island_region >= 0:
		gimmick_used83 = true
		helper.start(self)
		return
	match stage:
		0, 4:
			if boss_spawned: return
			spawn_enemy(false, true)
			var foe83: Dictionary = enemies[-1]
			foe83.p = safe_spawn(gimmick_position83() + Vector2(0, -110))
			if not foe83.elite:
				foe83.hp *= crowd.ELITE_HP
				foe83.max = foe83.hp
				crowd.promote(self, foe83)
			foe83.elite = true
			foe83["trial83"] = true
			if stage == 4:
				foe83.type = "Echo"
				foe83.erase("familiar")
				device_pulses = 2
				device_clock = 0.45
			else:
				device.chain = true
				double_recharge = 0.0
				for side in [-1, 1]:
					spawn_enemy(false, true)
					enemies[-1]["escort83"] = true
					enemies[-1].p = safe_spawn(gimmick_position83() + Vector2(155 * side, -66))
			gimmick_used83 = true
			announce83("정령과 결투 시작" if stage == 0 else "호수의 분신 출현")
		1:
			pending_door = -1
			special_offer83 = true
			offer = [{"name": "파멸의 금서", "desc": "공격 +30%p / 적 이동 배율 +12%p", "cost": 0, "id": "book_power"}, {"name": "시간의 금서", "desc": "시전 +28%p / 공격 -12%p", "cost": 0, "id": "book_haste"}, {"name": "희생의 금서", "desc": "모든 마법 레벨 +1 / 최대 체력 -15%", "cost": 0, "id": "book_life"}]
			if device.weakest(self) < 0:
				offer[2] = {"name": "교환의 금서", "desc": altar.reward_label(self), "cost": 0, "id": "device_voucher"}
			state = "service"
		2:
			pending_door = -1
			special_offer83 = true
			offer = [{"name": "꽃꿀 한 모금", "desc": "체력 30 회복 · 보호막 +20", "cost": 0, "essence83": 8, "id": "blood_heal"}, {"name": "생명의 꽃", "desc": "최대 체력 +10 · 보호막 +20", "cost": 0, "essence83": 14, "id": "blood_max"}, {"name": "노을꽃 제단", "desc": "", "cost": 0, "essence83": 10, "id": "blood_power"}]
			var slot: = device.weakest(self)
			if slot < 0:
				offer[2] = {"name": "교환의 의식", "desc": altar.reward_label(self) + " · 보호막 +20", "cost": 0, "essence83": 10, "id": "device_voucher"}
			else:
				offer[2].desc = "체력 -20 · 슬롯 %d Lv.+1 · 보호막 +20" % (slot + 1)
			state = "service"
		3:
			helper.start(self)
			device.generator(self)
			gimmick_used83 = true

func draw_gimmick83():
	if not has_region_device(): return
	var point: = gimmick_position83()
	var kind: String = props.DEVICES[stage]
	var active: = player.distance_to(point) <= 95 and not near_ultimate_shrine() and not at_portal()
	var available: = not gimmick_used83 and not room_clear and not seal_locked
	var index: = helper.region(self)
	var tint: = Color(archipelago.ACCENT[island_region]) if island_region >= 0 else Color(props.INK[kind])
	var title: = device_name()
	var tip: = ""
	var primed: = helper.primed(self)
	var linked: = primed and double_recharge <= 0 and helper.spans(self, player, double_position) and not swap_path.danger
	if gimmick_used83:
		title = "가동 중" if helper.id >= 0 else "결투 중"
		if primed and options84.hints:
			tint = Color("99ffe3")
			title = "장치를 가로질러 교대" if not linked else ("교대로 발동" if touch.enabled else "R · 즉시 발동")
		elif helper.id >= 0 and active: tip = helper.TIPS[index]
	elif not available: title = "봉인 중"
	else:
		title = "E · 의식 · 정수 %d" % essence83 if island_region < 0 and stage == 2 else device_action()
		if touch.enabled: title = title.trim_prefix("E · ").replace("R ", "교대 ")
		tip = "10마리마다 · " + helper.TIPS[index] if island_region < 0 else "10마리마다 재발동 · 보스 등장 시 충전"
	upright98(point)
	if not seal_locked: helper.platform(self, index, tint, active)
	if island_region >= 0: helper.pedestal(self, index, active and available)
	else: props.prop(self, kind, point, active and available, gimmick_used83)
	if not seal_locked and (active or (linked and options84.hints)):
		props.label(self, point, title, tint if available or primed else Color("b5aabc"), active and available, -137 if touch.enabled else -124, tip)
	transform83(Vector2.ZERO)

func volume_db84(value84: int) -> float:
	return -80.0 if value84 <= 0 else linear_to_db(float(value84) / 100.0)

func load_settings84():
	var cfg84: ConfigFile = ConfigFile.new()
	if cfg84.load(SETTINGS84) == OK:
		for key84 in options84.keys():
			var stored84 = cfg84.get_value("options", key84, options84[key84])
			if typeof(stored84) == typeof(options84[key84]): options84[key84] = stored84

		if not cfg84.has_section_key("options", "spell_opacity"):
			options84.spell_opacity = 100 if options84.skill_fx else 0
	sync_spell_opacity()
	options84.resolution = clampi(int(options84.resolution), 0, RES84.size() - 1)
	options84.mode = clampi(int(options84.mode), 0, 2)
	options84.particles = clampi(int(options84.particles), 0, 2)
	for key84 in ["master", "music", "sfx", "repeat_sfx"]: options84[key84] = clampi(int(options84[key84]), 0, 100)
	applied_display842 = Vector2i(int(options84.resolution), int(options84.mode))
	apply_display84.call_deferred()

func sync_spell_opacity():
	options84.spell_opacity = clampi(options84.spell_opacity, 0, 100)
	options84.skill_fx = options84.spell_opacity > 0

func save_settings84():
	var cfg84: ConfigFile = ConfigFile.new()
	for key84 in options84.keys():
		var value842 = options84[key84]
		if key84 == "resolution": value842 = applied_display842.x
		elif key84 == "mode": value842 = applied_display842.y
		cfg84.set_value("options", key84, value842)
	if cfg84.save(SETTINGS84) != OK:
		settings_notice84 = "설정을 저장하지 못했습니다"
	else: settings_notice84 = "설정 저장 완료"
	settings_clock84 = 2.5

func apply_audio84():
	AudioServer.set_bus_volume_db(0, volume_db84(int(options84.master)))
	AudioServer.set_bus_mute(0, int(options84.master) == 0)
	if options84.sfx == 0:
		audio_next.clear()
		update_audio_focus(Time.get_ticks_msec())
	region_music.set_volume(int(options84.music))
	for key in audio_tracks:
		var voice: AudioStreamPlayer = audio_tracks[key]
		voice.volume_db = cue_volume(key)
		if cue_muted(key): voice.stop()

func apply_display84():
	if touch.enabled:
		Engine.max_fps = 30 if options84.battery else 60

		var window: = get_window()
		var limit: bool = options84.mobile_720p and window.size.x > W and window.size.y > H
		window.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT if limit else Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
		return
	var win84: Window = get_window()
	if win84 == null: return
	if int(options84.mode) == 1:
		win84.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
	elif int(options84.mode) == 2:
		win84.mode = Window.MODE_FULLSCREEN
	else:
		win84.mode = Window.MODE_WINDOWED
		var area84: Rect2i = DisplayServer.screen_get_usable_rect(win84.current_screen)
		var requested84: Vector2i = RES84[int(options84.resolution)]
		var scale84: float = minf(1.0, minf(float(maxi(320, area84.size.x - 24)) / float(requested84.x), float(maxi(180, area84.size.y - 60)) / float(requested84.y)))
		var actual84: Vector2i = Vector2i(Vector2(requested84) * scale84)
		win84.size = actual84
		win84.position = area84.position + Vector2i(Vector2(area84.size - actual84) * 0.5)

func open_settings84(back84: String):
	settings_return84 = back84
	settings_tab84 = 0
	settings_focus842 = 0
	settings_notice84 = ""
	settings_clock84 = 0.0
	state = "settings84"

func pause_count() -> int:
	return 6 if can_retire() else 5

func pause_rect84(index84: int) -> Rect2:
	if can_retire(): return Rect2(488, 183 + index84 * 66, 304, 58)
	return Rect2(488, 183 + index84 * 81, 304, 65)

func draw_pause84():
	sanctuary.pause(self)
	clone_growth.rune.pause(self)
	clone_stats.pause_goal(self)
	clone_growth.pause_row(self)

func setting_rows84() -> Array:
	if touch.enabled and settings_tab84 == 0:
		return [["english", "언어 / Language", "한국어 · English"], ["vibration", "진동", "분신 · 궁극기 · 상호작용"], ["battery", "절전 모드", "30 FPS / 60 FPS"], ["mobile_720p", "성능 우선", "고해상도 화면에서 720p로 그려요"]]
	match settings_tab84:
		0: return [["mode", "화면 모드", "창모드 / 독점 전체화면 / 테두리 없는 전체화면"], ["resolution", "창모드 해상도", "화면 크기에 맞게 자동 축소될 수 있습니다"], ["english", "언어 / Language", "한국어 · English"]]
		1: return [["particles", "전투 입자 수", "명중 및 궁극기 입자 밀도"], ["fog", "환경 안개", "던전 내부의 부드러운 안개"], ["glow", "추가 발광 / 섬광", "명중 화면 섬광과 상호작용 오브젝트 발광"], ["spell_opacity", "내 스킬 이펙트", "0%면 내 주문과 궁극기가 숨겨져요. 적 공격은 그대로 보여요."]]
		2: return [["master", "전체 볼륨", "전체 사운드 크기"], ["music", "배경음악", "던전 배경음악"], ["sfx", "효과음", "모든 효과음"], ["repeat_sfx", "반복 효과음", "일반 공격 · 명중 · 동전 · 분신 진화 발동"]]
		_: return [["numbers", "피해 숫자 표시", "전투 중 피해 및 획득 숫자"], ["hitstop", "히트스톱", "교대 적중과 궁극기 등의 순간 감속"], ["hints", "전투 단서", "전투 중 조작과 위험 표시"], ["tutorial", "등반 튜토리얼", "첫 등반 안내와 매 등반 3·6·9층 봉인 감속·확대"], ["shake", "화면 흔들림", "교대 적중과 궁극기 등의 화면 흔들림"]]

func setting_value84(key84: String) -> String:
	match key84:
		"english": return "English" if options84.english else "한국어"
		"mode": return ["창모드", "전체화면", "테두리 없는 전체화면"][int(options84.mode)]
		"resolution":
			var res84: Vector2i = RES84[int(options84.resolution)]
			return "%d × %d" % [res84.x, res84.y]
		"particles": return ["낮음", "보통", "높음"][int(options84.particles)]
		"master", "music", "sfx", "repeat_sfx", "spell_opacity": return "%d%%" % int(options84[key84])
		_: return "켜짐" if bool(options84[key84]) else "꺼짐"

func settings_row84(index84: int) -> Rect2:
	if settings_tab84 == 3: return Rect2(150, 197 + index84 * 71, 980, 65)
	return Rect2(150, 202 + index84 * 81, 980, 73) if settings_tab84 == 0 else Rect2(150, 202 + index84 * 88, 980, 78)

func settings_tab_rect84(index84: int) -> Rect2:
	return Rect2(150 + index84 * 250, 132, 230, 56)

var volume_drag: = -1
var previous_volume: = {}
const COMFORT_BUTTON: = Rect2(490, 610, 300, 62)
const RESET_SETTINGS: = Rect2(150, 610, 300, 62)

func setting_arrow(row: Rect2, step: int) -> Rect2:
	return Rect2(870 + step * 180, row.get_center().y - 24, 60, 48)

func volume_track(i: int) -> Rect2:
	return Rect2(770, settings_row84(i).position.y + 54, 260, 10)

func has_slider(i: int) -> bool:
	return settings_tab84 == 2 or (settings_tab84 == 1 and i == 3)

func set_volume_at(i: int, x: float):
	var track: = volume_track(i)
	var key: String = setting_rows84()[i][0]
	options84[key] = roundi(clampf((x - track.position.x) / track.size.x, 0, 1) * 100)
	settings_focus842 = i
	if key == "spell_opacity": sync_spell_opacity()
	else: apply_audio84()

func toggle_volume(i: int):
	var key: String = setting_rows84()[i][0]
	if options84[key] > 0:
		previous_volume[key] = options84[key]
		options84[key] = 0
	else: options84[key] = previous_volume.get(key, 100 if key == "spell_opacity" else 80)
	if key == "spell_opacity": sync_spell_opacity()
	else: apply_audio84()
	save_settings84()

func settings_pointer(event) -> bool:
	if state != "settings84": return false
	if volume_drag >= 0 and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		set_volume_at(volume_drag, make_input_local(event).position.x)
		return true
	if volume_drag >= 0 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if volume_drag == 2: sfx("cast")
		if settings_tab84 == 2 and volume_drag == 3: sfx("fire")
		volume_drag = -1
		save_settings84()
		return true
	if event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var p: Vector2 = make_input_local(event).position
		for i in range(setting_rows84().size()):
			if settings_row84(i).has_point(p):
				change_setting842(i, 1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
				return true
	return false

func draw_settings84():
	draw_menu_backdrop()
	MoonUI.heading(self, 62, "설정")
	cute_button(sanctuary.BACK, "돌아가기")
	var tabs84: Array = ["디스플레이", "그래픽", "오디오", "게임플레이"]
	for i84 in range(4):
		var tab84: Rect2 = settings_tab_rect84(i84)
		var chosen: = settings_tab84 == i84
		moon_frame(tab84, chosen, button_hot(tab84), true, 0)
		text_center_fit(tab84.get_center() + Vector2(0, 7), tabs84[i84], 210, 20, MOON_GOLD if chosen else BUTTON_TEXT)
	var rows84: Array = setting_rows84()
	for i84 in range(rows84.size()):
		var row84: Rect2 = settings_row84(i84)
		var key84: String = str(rows84[i84][0])
		var selected: = settings_focus842 == i84
		var hot: = button_hot(row84)
		cute_panel(row84, Color("32284e") if hot else Color("211b3b"), MOON_GOLD if selected else Color("645881"), 17, 1)
		if selected: MoonUI.glint(self, row84.position + Vector2(17, row84.size.y / 2), 5, MOON_GOLD)
		var shift: = 6 if settings_tab84 == 3 else 0
		label_fit(row84.position + Vector2(35, 30 - shift), str(rows84[i84][1]), 485, 21, MOON_TEXT)
		label_fit(row84.position + Vector2(35, 57 - shift), str(rows84[i84][2]), 485, 16, Color("c7bce0"))
		for step in [-1, 1]:
			var box: = setting_arrow(row84, step)
			var face: = button_face(box, false, button_hot(box))
			button_arrow(face.get_center(), MOON_TEXT, step < 0)
		if has_slider(i84):
			var track: = volume_track(i84)
			var fraction: = float(options84[key84]) / 100.0
			cute_panel(track, Color("4d435b"), Color.TRANSPARENT, 5, 0)
			if fraction > 0: cute_panel(Rect2(track.position, Vector2(track.size.x * fraction, 10)), MOON_GOLD, Color.TRANSPARENT, 5, 0)
			draw_circle(track.position + Vector2(track.size.x * fraction, 5), 7, Color("ffe8d2"))
			text_center_fit(Vector2(900, row84.position.y + 36), "음소거" if fraction == 0 and settings_tab84 == 2 else setting_value84(key84), 250, 18, Color("ffe5db"))
		else:
			var val: = setting_value84(key84)
			text_center_fit(Vector2(900, row84.get_center().y + 7), val, 280, 20, Color("9ce4c0") if val == "켜짐" else (Color("aaa1b3") if val == "꺼짐" else Color("e6e0d8")))
	if settings_tab84 == 1: cute_button(COMFORT_BUTTON, "섬광 · 흔들림 줄이기" + ("" if touch.enabled else "   F"))
	if settings_tab84 == 2 and settings_clock84 <= 0: centered(568, "볼륨을 끌어 조절 · 숫자를 눌러 음소거", 15, Color("decce4"))
	if settings_tab84 == 0 and not touch.enabled: centered(462, "현재 창: %d × %d  ·  전체화면은 모니터 기본 해상도를 사용합니다." % [get_window().size.x, get_window().size.y], 15, Color("a7b0bf"))
	if settings_tab84 == 0 and not touch.enabled:
		cute_button(Rect2(490, 480, 300, 54), "화면 설정 적용", true, display_pending842, "Enter")
	if settings_clock84 > 0.0: centered(560, settings_notice84, 16, Color("83d9bc"))
	centered(590, "변경 사항 자동 저장" if touch.enabled else "Tab: 탭 이동 · ↑↓: 항목 선택 · ←→: 값 변경", 14, Color("a7b0bf"))
	cute_button(RESET_SETTINGS, "기본값 복원" + ("" if touch.enabled else "   Home"), false, true, "현재 탭 설정 초기화")

func close_settings842():
	if volume_drag >= 0: save_settings84()
	volume_drag = -1
	options84.resolution = applied_display842.x
	options84.mode = applied_display842.y
	display_pending842 = false
	state = settings_return84

func apply_pending842():
	if not display_pending842: return
	applied_display842 = Vector2i(int(options84.resolution), int(options84.mode))
	display_pending842 = false
	apply_display84.call_deferred()
	save_settings84()

func change_setting842(index842: int, delta842: int):
	var rows842: Array = setting_rows84()
	if index842 < 0 or index842 >= rows842.size(): return
	var key842: String = str(rows842[index842][0])
	match key842:
		"mode": options84.mode = posmod(int(options84.mode) + delta842, 3)
		"resolution": options84.resolution = posmod(int(options84.resolution) + delta842, RES84.size())
		"particles": options84.particles = posmod(int(options84.particles) + delta842, 3)
		"master", "music", "sfx", "repeat_sfx", "spell_opacity": options84[key842] = clampi(int(options84[key842]) + delta842 * 10, 0, 100)
		_: options84[key842] = not bool(options84[key842])
	if key842 == "spell_opacity": sync_spell_opacity()
	settings_focus842 = index842
	if key842 in ["english", "battery", "vibration", "mobile_720p"]:
		if touch.enabled: apply_display84()
		if key842 == "vibration": touch.buzz(self)
		save_settings84()
		return
	if settings_tab84 == 0:
		display_pending842 = Vector2i(int(options84.resolution), int(options84.mode)) != applied_display842
		settings_notice84 = "화면 설정 적용 버튼을 눌러주세요" if display_pending842 else "변경 사항 없음"
		settings_clock84 = 2.5
	else:
		if settings_tab84 == 2:
			apply_audio84()
			if key842 == "repeat_sfx": sfx("fire")
		save_settings84()

func click_settings84(mouse84: Vector2):
	for i84 in range(4):
		if settings_tab_rect84(i84).grow(4).has_point(mouse84):
			if volume_drag >= 0: save_settings84()
			volume_drag = -1
			settings_tab84 = i84
			settings_focus842 = 0
			return
	if sanctuary.BACK.grow(5).has_point(mouse84):
		close_settings842()
		return
	if settings_tab84 == 1 and COMFORT_BUTTON.has_point(mouse84):
		options84.glow = false
		options84.shake = false
		options84.hitstop = false
		options84.particles = 0
		save_settings84()
		return
	if not touch.enabled and settings_tab84 == 0 and Rect2(490, 480, 300, 54).grow(5).has_point(mouse84):
		apply_pending842()
		return
	if RESET_SETTINGS.grow(5).has_point(mouse84):
		for reset_row84 in setting_rows84(): options84[reset_row84[0]] = DEFAULT_OPTIONS84[reset_row84[0]]
		if settings_tab84 == 1: sync_spell_opacity()
		if touch.enabled and settings_tab84 == 0:
			apply_display84()
			save_settings84()
			return
		if settings_tab84 == 0: save_settings84()
		if settings_tab84 == 0:
			display_pending842 = Vector2i(int(options84.resolution), int(options84.mode)) != applied_display842
			settings_notice84 = "화면 설정 적용 버튼을 눌러주세요"
			settings_clock84 = 2.5
		else:
			if settings_tab84 == 2: apply_audio84()
			save_settings84()
		return
	var rows84: Array = setting_rows84()
	for i84 in range(rows84.size()):
		var row84: Rect2 = settings_row84(i84)
		if not row84.grow(4).has_point(mouse84): continue
		settings_focus842 = i84
		if setting_arrow(row84, -1).grow(5).has_point(mouse84):
			change_setting842(i84, -1)
		elif setting_arrow(row84, 1).grow(5).has_point(mouse84):
			change_setting842(i84, 1)
		elif has_slider(i84) and volume_track(i84).grow(7).has_point(mouse84):
			volume_drag = i84
			set_volume_at(i84, mouse84.x)
		elif has_slider(i84):
			toggle_volume(i84)
		else: change_setting842(i84, 1)
		return

func effective_damage85(value: float = -1.0) -> float:
	if value < 0: value = damage_mult
	return value if value <= 1.5 else 1.5 + 0.55 * log(1.0 + value - 1.5)

func cast_speed(value: float) -> float:
	var capped: = clampf(value, 0.3, 2.5)
	return capped if capped <= 1.4 else 1.4 + 0.45 * log(1.0 + capped - 1.4)

func cast_period85(power85: int, value: float = -1.0) -> float:
	return (0.77 - float(mini(power85, SPELL_POWER_CAP)) * 0.022) / cast_speed(haste if value < 0 else value)

func draw_world86():
	draw_target.draw_rect(Rect2(0, 0, W, H), Color("171326"))
	centered(63, "스토리 여정", 36, Color("f3dfc1"))
	for region in range(THEMES.size()):
		var y: = 149.0 + region * 108.0
		var current: bool = region == stage
		var cleared: bool = region < stage
		var tint: Color = CAMPAIGN_REGION_COLOR[region]
		var bounds: = Rect2(328, y - 38, 655, 76)
		if region < THEMES.size() - 1:
			draw_target.draw_line(Vector2(302, y), Vector2(302, y + 108), Color(tint, 0.4), 3.0)
		draw_target.draw_circle(Vector2(302, y), 7.0, tint if current or cleared else Color("51415d"))
		cute_panel(bounds, Color("382c4b") if current else Color("251f34"), tint if current else tint.darkened(0.4))
		draw_journey_decor(draw_target, region, 0, Rect2(347, y - 26, 52, 52))
		label_fit(Vector2(414, y - 5), THEMES[region], 240, 21, tint)
		var status: = "진행 중" if current else ("클리어" if cleared else "다음 지역")
		var detail: String = status + (" · " + BRANCH_GUARDIANS[region - 1].name if region > 0 else "")
		label_fit(Vector2(414, y + 20), detail, 240, 15, Color("cbbbd7"))
		draw_target.draw_texture_rect(moon_guardians.texture(region, 0), Rect2(683, y - 32, 78, 67), false)
		label_fit(Vector2(765, y + 6), STORY_BOSS_NAMES[region], 195, 20, tint)
	centered(682, "TAB / ESC · 전투로 돌아가기", 16, Color("cbbbd7"))
