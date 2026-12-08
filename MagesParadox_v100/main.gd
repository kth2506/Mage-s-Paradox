extends Node2D

const SETTINGS84 = "user://display_settings_v84.cfg"
const RES84 = [Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440),Vector2i(3840,2160)]
var options84: Dictionary = {"resolution":2,"mode":0,"master":100,"music":80,"sfx":80,"particles":1,"fog":true,"glow":true,"hitstop":true,"numbers":true,"hints":true,"shake":true}
var settings_return84: String = "pause"
var settings_tab84: int = 0
var settings_focus842: int = 0
var display_pending842: bool = false
var applied_display842: Vector2i = Vector2i(2,0)
var settings_notice84: String = ""
var settings_clock84: float = 0.0
const W = 1280.0
const H = 720.0
const SAVE = "user://paradox_v08.json"
const META_SAVE = "user://paradox_meta_v1.json"
const META_NAMES = ["생명력", "마력 증폭", "마법 가속", "강철 피부", "깨달음", "마력 흡수", "치명적 주문", "파괴의 의지", "마력 확산", "마력 가속", "다중 영창", "관통의 지혜", "재생의 축복", "영혼 흡수", "그림자 걸음", "불굴의 의지", "마력 보호막", "죽음의 저항", "황금의 손", "기억 수집가", "행운의 별", "현자의 선택", "금단의 선택", "마도서 연구", "화염의 이해", "냉기의 이해", "번개의 이해", "맹독의 이해", "초월의 힘", "금단의 영창", "심연의 공명", "마력 응축", "바람의 축복", "상인의 신뢰", "안식의 축복", "정예 사냥꾼", "연금술사의 지혜", "완전한 계승"]
const META_DESC = ["체력 +5", "공격 +4%p", "시전 +3%p", "방어 +2.7", "경험치 +4%p", "흡수 반경 +10", "치명타 확률 +2%p", "치명타 피해 +6%p", "공격 범위 +4%p", "투사체 속도 +6%p", "추가 투사체 확률 +2.4%p", "추가 관통 +1", "초당 회복 +0.2", "피해 흡혈 +0.4%p", "회피 확률 +2%p", "상태이상 지속시간 -6%p", "방마다 보호막 +4", "여정당 부활 1회", "골드 획득 +5%p", "파편 획득 +4%p", "희귀 강화 확률 +5%p", "강화 새로고침 +1회", "강화 카드 +1장", "신규 마법 초기 레벨 +1", "화염 피해 +4%p", "냉기 피해 +4%p", "번개 피해 +4%p", "독 피해 +4%p", "궁극기 피해 +4%p", "궁극기 쿨타임 -2.4%p", "궁극기 범위 +4%p", "궁극기 상태이상 지속 +4%p", "이동 +2.4%p", "상점 가격 -4%p", "휴식 회복 +6%p", "정예 피해 +4%p", "재구성 비용 -5%p", "재구성 계승률 +5%p"]
const META_CAP = [5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 2, 5, 5, 5, 5, 5, 1, 5, 5, 5, 3, 1, 1, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5]
const START_NAMES = ["화염탄", "냉기 고리", "독성 장판", "번개 창"]
const START_SHAPES = ["Bolt", "Orbit", "Field", "Bolt"]
const START_ELEMENTS = [0, 1, 3, 2]
const PERK_NAMES = ["지옥의 계승자", "영원의 겨울", "폭풍의 사도", "역병의 군주", "원소술사", "순혈 마법사", "금단의 지식", "원소의 조화", "전장의 마법사", "광기의 영창", "파멸의 주문", "연쇄의 저주", "피의 계약", "거인의 마력", "암살자의 본능", "금단의 폭주", "불멸의 영혼", "수호자의 맹세", "그림자 방랑자", "고대의 보호", "천재 마법사", "부유한 여행자", "운명의 총아", "금서의 발견", "유리 대포", "피의 마법사", "심연의 거래", "죽음의 유혹", "시간의 역행", "탐욕의 저주", "고독한 현자", "역설의 계약", "운명의 재작성", "금단의 연금술사"]
const PERK_DESC = ["화염 Lv.2 시작", "냉기 Lv.2 시작", "번개 Lv.2 시작", "독 Lv.2 시작", "다른 속성 마법 2개 시작", "첫 속성 숙련도 +2", "모든 숙련도 +1", "복합 궁극기 피해 +15%", "공격 +12%", "시전 +15%", "첫 마법 폭발", "첫 마법 연쇄", "첫 마법 흡혈", "공격 범위 +20%", "치명타 확률 +10%p", "체력 30% 이하 공격 +35%", "부활 +1회", "체력 +20%", "이동 +15%", "매 방 보호막 +25", "경험치 +20%", "시작 골드 +150", "강화 새로고침 +5회", "레벨 3 시작 · 위력 +2", "공격 +60% / 체력 -50%", "시전 +40% / 자연 회복 불가", "시작 마법 +1 / 적 체력 +25%", "치명타 피해 +80% / 피격 +25%", "궁극기 쿨 -35% / 일반 피해 -20%", "골드 +100% / 상점 가격 +30%", "첫 마법 피해 +80% / 슬롯 2개", "궁극기 피해 +80% / 최종 보스 피해 +50%", "첫 재구성 무료", "재구성 특수 효과 1개 계승"]
const PERK_COST = [2, 2, 2, 2, 3, 2, 3, 2, 1, 1, 2, 2, 2, 2, 2, 3, 3, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 2]
var meta_page = 0
var perk_page = 0
var active_perks: Array = []
var shield_hp = 0.0
var revives = 0
var rerolls = 0
var status_slow = 0.0
var status_burn = 0.0
var status_poison = 0.0
var gold_fraction = 0.0
var xp_fraction = 0.0
var reforge_cache: Dictionary = {}
var run_slot_cap = 4

var meta: Dictionary = {"story_seen":[],"perks46":[],"equipped46":[],"migration46":false,"wins":0,"hard_wins":0,"used_ults":[],"highest_spell":0,"low_hp_win":false,"four_element_win":false,"paradox_win":false,"shards":0,"cores":0,"ranks":[0,0,0,0,0,0],"unlocked":[true,false,false,false],"start":0,"perks":[true,false,false,false],"perk":0,"best":0,"runs":0,"difficulty":1,"history":[]}
const DIFF_NAMES = ["탐험", "도전", "악몽"]
const DIFF_HP = [0.75,1.0,1.65]
const DIFF_HIT = [0.65,1.0,1.3]
const DIFF_REWARD = [0.8,1.0,2.0]
var difficulty = 1
var echo_record: Dictionary = {}
var contracts: Array = []
var archive_index = 0
var echo_cursor = 0
var replay_id = -1
var echo_sources: Array = []
var echo_hazards: Array = []
var hazard_clock = 0.0
var cast_fx: Array = []
var spell_visuals: Array = []
var clear_banner = 0.0
const ULT_NAMES = ["지옥의 심판", "절대영도", "열역학적 붕괴", "천벌", "태양의 분노", "영겁의 폭풍", "천지의 격변", "죽음의 정원", "역병의 불길", "죽음의 서리", "멸망의 연금술", "재앙의 전류", "악신의 심판", "영혼의 침식", "마법사의 역설"]
const ULT_CD = [25.0, 25.0, 30.0, 25.0, 30.0, 30.0, 40.0, 25.0, 30.0, 30.0, 40.0, 30.0, 40.0, 40.0, 50.0]
const ULT_ELEMENTS = [0, 1, 0, 2, 0, 1, 0, 3, 0, 1, 0, 2, 0, 1, 0]
var ult_cooldown = 0.0
var ult_fx = 0.0
var ult_last = -1
var ult_history: Array = []
var echo_ult_timer = 12.0
var echo_ult_warning = 0.0
var echo_ult_pos = Vector2.ZERO
var echo_ult_kind = -1
var bosses_killed = 0
var rooms_cleared = 0
var run_score = 0
var earned_shards = 0
var earned_cores = 0
var settled = false
var menu_notice = ""
var gold = 0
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
var boss_phase = 0
var boss_pending: Dictionary = {}
var music: AudioStreamPlayer
var sound: AudioStreamPlayer
var audio_tracks: Dictionary = {}
var sound_clock = 0.0
var anim_time = 0.0
var walk_time = 0.0
var facing_left = false
var moving = false
var damage_texts: Array = []
var hit_flash = 0.0
var hit_pause81: float = 0.0
var hit_pause_cd81: float = 0.0
var motes81: Array = []
const SOFT81 = preload("res://art/soft_mask81.png")
var levelup_fx = 0.0
var gate_fx = 0.0
var gate_target = -1
var gate_active = false
var gate_origin = Vector2.ZERO
const PANEL50 = preload("res://art/external/panel_iron_dark.png")
const BUTTON50 = preload("res://art/external/btn_primary_normal.png")
const HOVER50 = preload("res://art/external/btn_primary_hover.png")
const DISABLED50 = preload("res://art/external/btn_primary_disabled.png")
const DOOR_OPEN50 = preload("res://art/external/doors_leaf_open.png")
const DOOR_CLOSED50 = preload("res://art/external/doors_leaf_closed.png")
const CAST50 = preload("res://art/cast50.png")
const FIELD50 = preload("res://art/field50.png")
const ULT50 = preload("res://art/ult50.png")
var panel_style50: StyleBoxTexture
const UI_FRAME = preload("res://art/ui/frame.png")
const UI_ICONS = {"fire":preload("res://art/ui/fire.png"), "frost":preload("res://art/ui/frost.png"), "storm":preload("res://art/ui/storm.png"), "poison":preload("res://art/ui/poison.png"), "bolt":preload("res://art/ui/bolt.png"), "orbit":preload("res://art/ui/orbit.png"), "field":preload("res://art/ui/field.png"), "blast":preload("res://art/ui/blast.png"), "chain":preload("res://art/ui/chain.png"), "leech":preload("res://art/ui/leech.png"), "heal":preload("res://art/ui/heal.png"), "unlock":preload("res://art/ui/unlock.png"), "power":preload("res://art/ui/power.png"), "generic":preload("res://art/ui/generic.png")}
const ELITE_ART = {"Rat":preload("res://art/elite_Rat.png"), "Skeleton":preload("res://art/elite_Skeleton.png"), "Tome":preload("res://art/elite_Tome.png"), "Scribe":preload("res://art/elite_Scribe.png"), "Cultist":preload("res://art/elite_Cultist.png"), "Hound":preload("res://art/elite_Hound.png"), "Golem":preload("res://art/elite_Golem.png"), "Drone":preload("res://art/elite_Drone.png"), "Echo":preload("res://art/elite_Echo.png"), "Knight":preload("res://art/elite_Knight.png")}
const ART90_ARCANE = preload("res://art/reboot90/arcane.jpg")
const ART90_EASY = preload("res://art/reboot90/easy.jpg")
const ART90_FIRE = preload("res://art/reboot90/fire.jpg")
const ART90_FROST = preload("res://art/reboot90/frost.jpg")
const ART90_HALL = preload("res://art/reboot90/hall.jpg")
const ART90_NIGHTMARE = preload("res://art/reboot90/nightmare.jpg")
const ART90_NORMAL = preload("res://art/reboot90/normal.jpg")
const ART90_POISON = preload("res://art/reboot90/poison.jpg")
const ART90_PORTRAIT = preload("res://art/reboot90/portrait.jpg")
const ART90_STORM = preload("res://art/reboot90/storm.jpg")
const WORDMARK94 = preload("res://art/reboot94/wordmark.png")
const ART90_TITLE = preload("res://art/reboot90/title.jpg")
const SANCTUARY_ART = preload("res://art/sanctuary.png")
const VIGNETTE_ART = preload("res://art/vignette.png")
const GLOW_ART = preload("res://art/glow.png")
const ACTOR91 = {"mage":preload("res://art/reboot91/mage.png"), "Skeleton":preload("res://art/reboot91/Skeleton.png"), "Knight":preload("res://art/reboot91/Knight.png"), "Cultist":preload("res://art/reboot91/Cultist.png"), "Hound":preload("res://art/reboot91/Hound.png"), "Golem":preload("res://art/reboot91/Golem.png"), "Tome":preload("res://art/reboot91/Tome.png"), "Rat":preload("res://art/reboot91/Rat.png"), "Drone":preload("res://art/reboot91/Drone.png"), "Mirror":preload("res://art/reboot91/Mirror.png"), "Scribe":preload("res://art/reboot91/Scribe.png"), "Warden":preload("res://art/reboot91/Warden.png"), "Crawler":preload("res://art/reboot91/Rat.png"), "Wraith":preload("res://art/reboot91/Cultist.png"), "Brute":preload("res://art/reboot91/Warden.png"), "Archer":preload("res://art/reboot91/Skeleton.png"), "Boss":preload("res://art/reboot91/Warden.png"), "Echo":preload("res://art/reboot91/mage.png"), "Archivist":preload("res://art/reboot91/Scribe.png"), "Hierophant":preload("res://art/reboot91/Cultist.png"), "Construct":preload("res://art/reboot91/Golem.png")}
const ACTOR93 = {"mage":preload("res://art/reboot93/mage.png"), "Skeleton":preload("res://art/reboot93/Skeleton.png"), "Knight":preload("res://art/reboot93/Knight.png"), "Cultist":preload("res://art/reboot93/Cultist.png"), "Hound":preload("res://art/reboot93/Hound.png"), "Golem":preload("res://art/reboot93/Golem.png"), "Tome":preload("res://art/reboot93/Tome.png"), "Rat":preload("res://art/reboot93/Rat.png"), "Drone":preload("res://art/reboot93/Drone.png"), "Mirror":preload("res://art/reboot93/Mirror.png"), "Scribe":preload("res://art/reboot93/Scribe.png"), "Warden":preload("res://art/reboot93/Warden.png"), "Crawler":preload("res://art/reboot93/Rat.png"), "Wraith":preload("res://art/reboot93/Cultist.png"), "Brute":preload("res://art/reboot93/Warden.png"), "Archer":preload("res://art/reboot93/Skeleton.png"), "Boss":preload("res://art/reboot93/Warden.png"), "Echo":preload("res://art/reboot93/mage.png"), "Archivist":preload("res://art/reboot93/Scribe.png"), "Hierophant":preload("res://art/reboot93/Cultist.png"), "Construct":preload("res://art/reboot93/Golem.png")}
const PILLAR92 = preload("res://art/reboot92/pillar.png")
const MENU_FADE92 = preload("res://art/reboot92/menu_fade.png")
const BOLTS92 = [preload("res://art/reboot92/bolt0.png"),preload("res://art/reboot92/bolt1.png"),preload("res://art/reboot92/bolt2.png"),preload("res://art/reboot92/bolt3.png")]
const FLOOR_ART = preload("res://art/reboot100/floor_atlas.jpg")
const BRAZIER95 = preload("res://art/reboot95/brazier.png")
const PROPS96 = {"cage":preload("res://art/reboot96/cage.png"), "rubble":preload("res://art/reboot96/rubble.png"), "banner":preload("res://art/reboot96/banner.png"), "bookcase":preload("res://art/reboot96/bookcase.png"), "lectern":preload("res://art/reboot96/lectern.png"), "altar":preload("res://art/reboot96/altar.png"), "statue":preload("res://art/reboot96/statue.png"), "alchemy":preload("res://art/reboot96/alchemy.png"), "generator":preload("res://art/reboot96/generator.png"), "mirror":preload("res://art/reboot96/mirror.png"), "crystal":preload("res://art/reboot96/crystal.png"), "chest":preload("res://art/reboot96/chest.png")}
const ACTOR_ART = {"mage":preload("res://art/mage.png"), "Crawler":preload("res://art/Crawler.png"), "Wraith":preload("res://art/Wraith.png"), "Brute":preload("res://art/Brute.png"), "Archer":preload("res://art/Archer.png"), "Boss":preload("res://art/Boss.png")}
const BIOME_ART = {"Rat":preload("res://art/Rat.png"), "Skeleton":preload("res://art/Skeleton.png"), "Tome":preload("res://art/Tome.png"), "Scribe":preload("res://art/Scribe.png"), "Cultist":preload("res://art/Cultist.png"), "Hound":preload("res://art/Hound.png"), "Golem":preload("res://art/Golem.png"), "Drone":preload("res://art/Drone.png"), "Echo":preload("res://art/Echo.png"), "Knight":preload("res://art/Knight.png"), "Warden":preload("res://art/Warden.png"), "Archivist":preload("res://art/Archivist.png"), "Hierophant":preload("res://art/Hierophant.png"), "Construct":preload("res://art/Construct.png"), "Mirror":preload("res://art/Mirror.png")}
const BIOME_MOBS = [["Rat","Skeleton"],["Tome","Scribe"],["Cultist","Hound"],["Golem","Drone"],["Echo","Knight"]]
const BIOME_BOSSES = ["Warden","Archivist","Hierophant","Construct","Mirror"]
const BIOME_HINTS = ["빠른 쥐와 해골 간수", "마법서의 탄막과 원거리 서기관", "돌진하는 혈견과 광신도", "장갑 골렘과 연사 드론", "분신과 암흑 기사"]
var floor_intro = 0.0
var awakening = 0.0
var arrival_fx = 0.0
var afterimages: Array = []
var trail_clock = 0.0

var layout_id = 0
var enemy_variants = ["Crawler", "Wraith", "Brute", "Archer"]
const ELEMENTS = ["Fire", "Frost", "Storm", "Poison"]
const COLORS = [Color("ff8a46"), Color("70dfff"), Color("ffe26b"), Color("a4ed65")]
var rng = RandomNumberGenerator.new()
var player = Vector2(640, 360)
var hp = 100.0
var elapsed = 0.0
var spawn_clock = 0.0
var cast_clock = 0.0
var spells: Array = []
var selected_slot = 0
var grimoire_return = "title"
var impact_pulse = 0.0
var ultimate_notice = 0.0
var last_unlocked = -1
var equipped_ult = -1
var known_ults: Array = []
const EVOLUTION = ["기본","강화","각성","진화","초월"]
const ULT_RECIPES = [[0], [1], [0, 1], [2], [0, 2], [1, 2], [0, 1, 2], [3], [0, 3], [1, 3], [0, 1, 3], [2, 3], [0, 2, 3], [1, 2, 3], [0, 1, 2, 3]]
const ULT_DETAILS = ["운석과 화염 폭발", "광역 빙결", "열충격 폭발", "연쇄 낙뢰", "초고열 낙뢰", "빙결과 감전", "삼중 원소 폭발", "맹독 지대", "전염성 화염", "빙결과 부식", "부식성 열충격", "감전과 맹독", "화염 독성 낙뢰", "영혼 침식", "공간 붕괴"]
var slot_choices: Dictionary = {}
const MAX_SLOTS = 4
var reaction_count = 0
var boss_clock = 0.0
var level = 1
var xp = 0
var kills = 0
var enemies: Array = []
var gems: Array = []
var shots: Array = []
var sparks: Array = []
var choices: Array = []
var state = "title"
var boss_spawned = false
var legacy: Dictionary = {}
const ARENA = Rect2(100,150,1080,480)
const CELLBLOCK_3D_BUTTON = Rect2(650, 578, 440, 45)
const CELLBLOCK_3D_SCENE = "res://cellblock_3d.tscn"
const CELLBLOCK_ENTRY = Vector2(578, 466)
const CELLBLOCK_CAGE = Vector2(640, 330)
const CELLBLOCK_PROPS_LAYOUT = [
	{ "footprint": Rect2(459, 463, 36, 32), "art": "rubble" },
	{ "footprint": Rect2(748, 211, 44, 44), "art": "cage" },
	{ "footprint": Rect2(926, 400, 44, 44), "art": "cage" },
]
const CELLBLOCK_SPAWNS = [
	Vector2(744, 403), Vector2(447, 299), Vector2(854, 388),
	Vector2(388, 425), Vector2(848, 268), Vector2(855, 515), Vector2(728, 286),
]
const CELLBLOCK_WAVE_ONE = ["Skeleton", "Rat", "Skeleton", "Rat", "Skeleton", "Skeleton"]
const CELLBLOCK_WAVE_TWO = ["Skeleton", "Rat", "Skeleton", "Skeleton", "Rat", "Skeleton", "Knight"]
const THEMES = ["버려진 지하감옥", "저주받은 도서관", "피의 성소", "금단의 실험실", "과거의 성채"]
const FLOOR = [Color("353747"),Color("40354b"),Color("493039"),Color("263e40"),Color("34304e")]
const WALL = [Color("55596a"),Color("665371"),Color("76505b"),Color("527473"),Color("69628e")]
var stage = 0
var room = 0
const LAST_ZONE83 = 4
const ZONE_WIDTH83 = 1280.0
var cleared83: Dictionary = {}
var seals86: Array[int] = []
var visited86: Array[int] = []
var world86: Array[Vector2i] = []
var links86: Array[Vector2i] = []
var camera83: float = 0.0
var camera_y85: float = 0.0
var map85: Array[Vector2i] = [Vector2i(0,0),Vector2i(1,0),Vector2i(0,1),Vector2i(1,1),Vector2i(2,1)]
const DIR85 = [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]
var draw_offset83: Vector2 = Vector2.ZERO
# Ground projection: world X points down-right, world Y down-left.
const ISO_X98 = Vector2(0.82,0.34)
const ISO_Y98 = Vector2(-0.68,0.52)
const ISO_CENTER98 = Vector2(640,390)
const ISO_SCREEN98 = Vector2(640,375)
var world_draw98: bool = false
func basis98() -> Transform2D:
	return Transform2D(ISO_X98,ISO_Y98,Vector2.ZERO)
func project98(p: Vector2) -> Vector2:
	return ISO_SCREEN98 + basis98().basis_xform(p + draw_offset83 - ISO_CENTER98)
func upright98(p: Vector2, angle: float = 0.0, scaling: Vector2 = Vector2.ONE):
	draw_target.draw_set_transform(project98(p) if world_draw98 else p,angle,scaling)
func depth98(p: Vector2) -> float:
	return p.dot(Vector2(ISO_X98.y,ISO_Y98.y))

var gimmick_used83: bool = false
var essence83: int = 0
var special_offer83: bool = false
var notice83: String = ""
var notice_time83: float = 0.0
const GIMMICK83 = ["봉인된 죄수", "금지된 지식", "희생의 의식", "속성 발전기", "과거의 분신"]
const RULE83 = ["E · 봉인을 풀어 정예에 도전", "E · 금서의 힘과 저주를 선택", "E · 피의 정수를 제단에 바치기", "E · 발전기로 주변 적 공격", "E · 기억의 분신에 도전"]
var room_time = 0.0
var wave = 0
var wave_total = 2
var wave_quota = 0
var wave_spawned = 0
var room_kill_start = 0
var phase_guard = 0.0
var phase_notice = 0.0
var story_text = ""
var story_return = "play"
var story_pages: Array = []
var story_page = 0
var story_title = ""
var story_art_key = ""
var reforge_count = 0
var reforge_slot = -1
var reforge_options: Array = []
var reforge_element_choice = -1
var damage_taken = 0.0
var ult_uses = 0
const STORY_LINES = ["다시 돌아온다면, 절대 아래로 내려가지 마라.","첫 번째 시간 역행 실험은 성공했다. 대가는 아직 알 수 없다.","당신은 우리를 구하겠다고 약속했잖아요.","죽은 것은 내가 아니었다. 내가 버린 세계였다.","심연의 끝에서 기다리는 것은 버려진 나 자신이었다."]
const STORY_HEADER = {"prologue":"프롤로그 · 죽음을 거부한 자","stage0":"제1장 · 잊혀진 지하감옥","stage1":"제2장 · 금서의 도서관","stage2":"제3장 · 피의 성소","stage3":"제4장 · 붕괴된 실험실","stage4":"제5장 · 망각의 성채","boss":"최종장 · 버려진 자신"}
const STORY_EVENTS = {
	"prologue":[
		"모든 인간에게 죽음은 공평했다. 그러나 한 마법사는 그 공평함을 받아들이지 못했다. 그는 누군가를 구하기 위해 시간을 되돌렸고, 다시 한 번 실수를 바로잡기 위해 같은 금단을 반복했다.",
		"되돌아간 세계는 사라지지 않았다. 실패한 시간선의 기억, 버려진 마력, 죽음 직전의 후회가 모두 심연에 가라앉았다. 그리고 그곳에서 나를 닮은 무언가가 눈을 떴다.",
		"나는 차가운 지하감옥에서 깨어난다. 벽에는 피로 쓴 경고가 남아 있다. ‘이번이 마지막이어야 한다. 다시 돌아온다면, 절대 아래로 내려가지 마라.’ 필체는 분명 나의 것이다."
	],
	"stage0":[
		"감옥의 철창은 이미 오래전에 부서졌지만, 공기 속의 침묵은 아직 나를 붙잡는다. 바닥에는 마력의 흔적이 원형으로 남아 있고, 그것은 수백 번 반복된 탈출 의식의 잔재처럼 보인다.",
		"벽을 더듬자 닳아버린 문장이 드러난다. ‘기억을 잃더라도 아래로 내려가지 마라.’ 누군가는 나 자신에게 계속 같은 말을 남기고 있었다. 그만큼 아래에 있는 진실이 위험하다는 뜻이다."
	],
	"stage1":[
		"금서의 도서관에는 먼지보다 기록이 더 많이 쌓여 있다. 봉인된 장서들은 모두 같은 이름을 적고 있다. 저자는 나, 그러나 시기는 제각각이다. 어떤 일지는 아직 오지 않은 미래의 것이고, 어떤 기록은 이미 버려진 과거의 것이다.",
		"연구 기록 제137호. ‘시간 역행에 성공했다. 하지만 어제 죽었던 조수가 다시 나를 찾아왔다. 그는 자신이 죽었던 순간을 기억하고 있었다.’ 나는 무엇을 되돌린 것인가. 사람의 시간을? 아니면 단지 나의 실패만을 덮어버린 것인가."
	],
	"stage2":[
		"피의 성소에 도달하자 향이 아니라 비명 같은 기도가 나를 감싼다. 희생된 영혼들은 나를 보며 서로 다른 이름으로 부른다. 스승, 구원자, 사형집행인. 그 모든 호칭이 어째서인지 틀리지 않은 것처럼 들린다.",
		"‘당신은 우리를 구하겠다고 약속했잖아요.’ 영혼의 울음은 칼보다 날카롭다. 나는 죽음을 되돌린 것이 아니었다. 단지 견딜 수 없는 세계를 버리고 다음 시간선으로 도망쳤을 뿐이었다."
	],
	"stage3":[
		"붕괴된 실험실의 거울은 하나같이 다른 나를 비춘다. 화염에 타버린 나, 얼어붙은 나, 독으로 문드러진 나, 번개에 찢겨버린 나. 그들은 모두 내가 포기한 가능성이다.",
		"‘우리는 네가 버린 시간선이다. 네가 강해질 때마다 우리도 강해졌다.’ 거울 속 분신들이 말한다. 내가 얻은 성장과 승리는 심연 반대편에서 또 다른 재앙의 연료가 되고 있었다."
	],
	"stage4":[
		"망각의 성채는 왕국이라기보다 장례식장에 가깝다. 깨진 거울 조각이 벽을 장식하고, 바닥에는 내가 지나온 수많은 여정의 흔적이 깔려 있다. 던전의 끝이 가까워질수록, 이 모든 공간이 나를 기다리기 위해 만들어졌다는 확신이 짙어진다.",
		"왕좌를 향해 걸을수록 심연이 속삭인다. ‘너는 아직도 자신이 진짜라고 믿는군.’ 이제 남은 것은 단 하나. 내가 버린 모든 시간선의 총합, 버려진 나 자신과 마주하는 일뿐이다."
	],
	"boss":[
		"왕좌 위의 존재는 나와 똑같은 얼굴을 하고 있지만, 훨씬 더 많은 패배와 승리를 기억하고 있다. ‘또 돌아왔군. 이번에는 어떤 힘을 훔쳐 왔지?’ 그의 목소리는 조롱이 아니라 확신으로 가득 차 있다.",
		"‘네가 버린 모든 삶을 나는 기억한다. 네가 얻은 힘은 모두 나의 것이기도 하다.’ 분신은 내 과거의 빌드를 그대로 흉내 내며 손을 든다. 이번 싸움은 단순한 결투가 아니라, 내가 외면해 온 모든 여정과의 정산이다."
	]
}
const STORY_ART = {"prologue":preload("res://art/story_prologue.png"),"stage0":preload("res://art/story_stage0.png"),"stage1":preload("res://art/story_stage1.png"),"stage2":preload("res://art/story_stage2.png"),"stage3":preload("res://art/story_stage3.png"),"stage4":preload("res://art/story_stage4.png"),"boss":preload("res://art/story_boss.png")}
var room_kind = 0
var room_clear = false
var collecting = false
var collect_time = 0.0
var elite_kills = 0
var loot_count = 0
var room_spawns = 0
const WALL_ART = preload("res://art/reboot100/wall_atlas.jpg")
const GRATE86 = preload("res://art/prison_grate86.png")
var obstacles: Array[Rect2] = []
var tiles: Array[Color] = []
var doors: Array[int] = []
var route: Array[int] = []
var font: Font = ThemeDB.fallback_font
var pause_return = "play"
var biome_clock82: float = 5.0
var biome_marks82: Array = []
var biome_turn82: int = 0
const BIOME_NAMES82 = ["철창의 함정", "금서의 마력 파동", "피의 제단", "불안정한 전력망", "과거의 잔상"]
const BIOME_RULES82 = ["붉은 원에서 가시가 솟습니다", "금빛 띠를 벗어나 마력 파동을 피하세요", "핏빛 장판은 적을 회복시킵니다", "전기 띠에 닿으면 이동이 둔화됩니다", "기록된 위치에 두 차례 역설이 폭발합니다"]
const PAUSE_RESUME82 = Rect2(320,600,300,76)
const PAUSE_TITLE82 = Rect2(660,600,300,76)
const ABANDON_YES82 = Rect2(330,410,290,76)
const ABANDON_NO82 = Rect2(660,410,290,76)
const KO = {"Bolt":"투사체", "Orbit":"회전", "Field":"광역", "Fire":"화염", "Frost":"냉기", "Storm":"번개", "Poison":"독", "None":"효과 없음", "Blast":"폭발", "Chain":"연쇄", "Leech":"흡혈", "Shop":"상점", "Contract":"금단의 제단", "Event":"이벤트", "Rest":"휴식", "power":"위력 강화", "heal":"회복", "shape":"형태 변경", "element":"속성 변경", "effect":"특수 효과", "unlock":"슬롯 해금", "trigger":"발동 각인","modifier":"보조 룬"}

func ko(value: String) -> String:
	return "보조 룬" if value=="modifier" else str(KO.get(value,value))

func begin_story(key: String, return_state: String = "play"):
	story_art_key = key
	story_title = str(STORY_HEADER.get(key, "심연의 기록"))
	story_pages = (STORY_EVENTS.get(key, [story_text]) as Array).duplicate()
	if story_pages.is_empty(): story_pages = [story_text]
	story_page = 0
	story_return = return_state
	state = "story"

func advance_story():
	if story_page < story_pages.size()-1:
		story_page += 1
	else:
		state = story_return

func level_growth():
	max_hp += 2.0
	armor += 0.35
	crit_chance = minf(0.45,crit_chance+0.0012)
	heal(2.0)
	damage_mult += 0.006
	haste += 0.0036
	speed_mult += 0.002


func _ready():
	setup_dungeon_lighting()
	rng.randomize()
	panel_style50 = StyleBoxTexture.new()
	panel_style50.texture = PANEL50
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: panel_style50.set_texture_margin(side, 24.0)
	load_meta()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var system_font = SystemFont.new()
	system_font.font_names = PackedStringArray(["Malgun Gothic", "맑은 고딕", "Noto Sans CJK KR", "Noto Sans KR", "Apple SD Gothic Neo", "NanumGothic"])
	if system_font.has_char(0xD55C):
		font = system_font
	sound = AudioStreamPlayer.new()
	add_child(sound)
	music = AudioStreamPlayer.new()
	add_child(music)
	music.stream = load("res://audio/ambient.wav")
	music.volume_db = -23.0
	music.finished.connect(func(): music.play())
	music.play()
	load_settings84()
	for key in ["cast","hit","reward","boss","door","magnet"]:
		var stream = load("res://audio/"+key+".wav")
		audio_tracks[key] = stream
	if FileAccess.file_exists(SAVE):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if parsed is Dictionary:
			legacy = parsed

func restart():
	reforge_count = 0
	gold_fraction = 0.0
	xp_fraction = 0.0
	active_perks = meta.equipped46.duplicate()
	run_slot_cap = 2 if perk(30) else 4
	shield_hp = 0.0
	status_slow = 0.0
	status_burn = 0.0
	status_poison = 0.0
	revives = rank46(17)+(1 if perk(16) else 0)
	rerolls = rank46(21)+(5 if perk(22) else 0)
	damage_taken = 0.0
	ult_uses = 0
	ult_cooldown = 0.0
	ult_history.clear()
	equipped_ult = -1
	known_ults.clear()
	last_unlocked = -1
	ultimate_notice = 0.0
	impact_pulse = 0.0
	ult_last = -1
	difficulty = clampi(int(meta.difficulty),0,2)
	contracts.clear()
	echo_cursor = 0
	echo_record = legacy.duplicate(true)
	migrate_ults(echo_record)
	build_echo()
	echo_hazards.clear()
	cast_fx.clear()
	spell_visuals.clear()
	player = Vector2(640,360)
	hp = 100.0
	max_hp = 100.0
	armor = 0.0
	crit_chance = 0.08
	gold = 0
	bosses_killed = 0
	rooms_cleared = 0
	settled = false
	damage_mult = 1.0
	haste = 1.0
	speed_mult = 1.0
	enemy_mult = 1.0
	no_heal = false
	relics.clear()
	services.clear()
	elapsed = 0.0
	spawn_clock = 0.0
	cast_clock = 0.0
	boss_clock = 0.0
	level = 1
	xp = 0
	kills = 0
	elite_kills = 0
	loot_count = 0
	var starter = clampi(int(meta.start),0,3)
	spells = [{"shape":START_SHAPES[starter],"element":START_ELEMENTS[starter],"effect":"None","power":1,"clock":0.0}]
	max_hp += 5.0*rank46(0)
	damage_mult += 0.04*rank46(1)
	haste += 0.03*rank46(2)
	armor += 2.7*rank46(3)
	crit_chance += 0.02*rank46(6)
	speed_mult += 0.024*rank46(32)
	for el in range(4):
		if perk(el):
			spells[0].element = el
			spells[0].power = 2
	if perk(4) or perk(26):
		spells.append({"shape":"Bolt","element":(int(spells[0].element)+1)%4,"effect":"None","power":1,"clock":0.0})
	if perk(8): damage_mult += 0.12
	if perk(9): haste += 0.15
	if perk(10): add_trait(spells[0],"effect","Blast")
	if perk(11): add_trait(spells[0],"effect","Chain")
	if perk(12): add_trait(spells[0],"effect","Leech")
	if perk(14): crit_chance += 0.10
	if perk(17): max_hp *= 1.2
	if perk(18): speed_mult += 0.15
	if perk(21): gold += 150
	if perk(23):
		level = 3
		spells[0].power += 2
	if perk(24):
		damage_mult += 0.60
		max_hp *= 0.5
	if perk(25): haste += 0.40
	enemy_mult = [0.95,1.0,1.15][difficulty]
	hp = max_hp
	selected_slot = 0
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
	hit_flash = 0.0
	levelup_fx = 0.0
	gate_fx = 0.0
	gate_target = -1
	gate_active = false
	gate_origin = Vector2.ZERO
	afterimages.clear()
	trail_clock = 0.0
	choices.clear()
	boss_spawned = false
	stage = 0
	room = 0
	route.clear()
	cleared83.clear()
	seals86.clear()
	visited86.assign([0])
	essence83 = 0
	camera83 = 0.0
	camera_y85 = 0.0
	generate_map85()
	enter_room(0)
	if replay_id<0 and int(meta.runs)==0:
		begin_story("prologue")

func enter_room(kind: int):
	gimmick_used83 = false
	special_offer83 = false
	notice_time83 = 0.0
	biome_clock82 = 5.0
	biome_turn82 = 0
	biome_marks82.clear()
	ult_fx = 0.0
	echo_ult_timer = 12.0
	echo_ult_warning = 0.0
	echo_hazards.clear()
	cast_fx.clear()
	spell_visuals.clear()
	hazard_clock = 6.0
	clear_banner = 0.0
	arrival_fx = 0.5
	if room == 0: floor_intro = 2.6
	room_kind = kind
	layout_id = (stage+room)%4
	boss_phase = 0
	boss_pending.clear()
	services.clear()
	route.append(kind)
	sfx("door")
	room_time = 0.0
	wave = 1
	wave_spawned = 0
	wave_quota = quota_for_wave()
	room_kill_start = kills
	phase_guard = 0.0
	phase_notice = 0.0
	reforge_cache.clear()
	status_slow = 0.0
	status_burn = 0.0
	status_poison = 0.0
	shield_hp = 4.0*rank46(16)+(25.0 if perk(19) else 0.0)
	room_clear = false
	collecting = false
	collect_time = 0.0
	room_spawns = 0
	boss_spawned = false
	spawn_clock = 0.0
	cast_clock = 0.0
	for spell in spells: spell.clock = 0.0
	boss_clock = 0.0
	player = CELLBLOCK_ENTRY if is_intro_cellblock() else Vector2(640,490)
	enemies.clear()
	shots.clear()
	gems.clear()
	sparks.clear()
	motes81.clear()
	hit_pause81 = 0.0
	hit_pause_cd81 = 0.0
	damage_texts.clear()
	hit_flash = 0.0
	gate_fx = 0.0
	gate_target = -1
	gate_active = false
	gate_origin = Vector2.ZERO
	afterimages.clear()
	trail_clock = 0.0
	obstacles.clear()
	tiles.clear()
	doors.clear()
	if is_intro_cellblock():
		for landmark in CELLBLOCK_PROPS_LAYOUT:
			obstacles.append(landmark.footprint)
	else:
		var spots = [Vector2(350,290),Vector2(640,290),Vector2(930,290),Vector2(350,480),Vector2(930,480),Vector2(640,400)]
		if stage == 1:
			spots = [Vector2(280,300),Vector2(480,300),Vector2(800,300),Vector2(1000,300),Vector2(480,460),Vector2(800,460)]
		elif stage == 2:
			spots = [Vector2(300,260),Vector2(980,260),Vector2(300,510),Vector2(980,510),Vector2(640,350)]
		elif stage == 3:
			spots = [Vector2(300,250),Vector2(980,250),Vector2(420,410),Vector2(860,410),Vector2(640,300)]
		elif stage == 4:
			spots = [Vector2(250,260),Vector2(1030,260),Vector2(350,460),Vector2(930,460),Vector2(640,340)]
		if layout_id == 1:
			spots = [Vector2(300,250),Vector2(500,400),Vector2(780,400),Vector2(980,250),Vector2(300,480),Vector2(980,480)]
		elif layout_id == 2:
			spots = [Vector2(250,330),Vector2(430,230),Vector2(850,230),Vector2(1030,330),Vector2(640,420)]
		spots.shuffle()
		for i in range(rng.randi_range(2,4) if stage != 1 else rng.randi_range(3,5)):
			var sz = [Vector2(44,44),Vector2(52,100),Vector2(70,60),Vector2(64,44),Vector2(42,80)][stage]
			if on_floor(spots[i],maxf(sz.x,sz.y)/2) and spots[i].distance_to(Vector2(640,390))>100: obstacles.append(Rect2(spots[i]-sz/2,sz))
	for i in range(27*12):
		tiles.append(FLOOR[stage].lerp(Color.WHITE if rng.randf()<0.5 else Color.BLACK,rng.randf_range(0.0,0.09)))
	if room == LAST_ZONE83:
		spawn_enemy(true)
		boss_spawned = true
	state = "play"
	if replay_id<0 and room==0 and not stage in meta.story_seen:
		meta.story_seen.append(stage)
		save_meta()
		begin_story("stage"+str(stage))
	if stage==4 and room == LAST_ZONE83:
		begin_story("boss")

func quota_for_wave() -> int:
	if stage==0 and room==0: return 6 if wave==1 else 7
	return roundi((8+seals86.size()*2+room+wave*3+(3 if room_kind==1 else 0))*[1.0,1.15,1.3][difficulty])

func clear_room():
	biome_marks82.clear()
	shots.clear()
	boss_pending.clear()
	room_clear = true
	collecting = true
	collect_time = 0.0
	sfx("magnet")

func finish_collection():
	collecting = false
	clear_banner = 2.5
	rooms_cleared += 1
	heal(8.0)
	gain_gold(18 + stage*6 + (12 if room_kind==1 else 0))
	sfx("reward")
	if room == LAST_ZONE83:
		if not stage in seals86: seals86.append(stage)
		if stage == THEMES.size()-1:
			finish(true)
			return
		doors = []
		services = ["Shop", "Rest"]
		announce83("봉인 해제 %d / 4 · 연결 통로 개방"%seals86.size())
	else:
		doors = []
		services = ["Shop", "Contract" if room==0 else ["Contract","Event","Rest"][rng.randi_range(0,2)]]
	for service_index84 in range(services.size()):
		var service_pos84: Vector2 = door_pos(service_index84+3)
		for obstacle_index84 in range(obstacles.size()-1,-1,-1):
			if obstacles[obstacle_index84].grow(85.0).has_point(service_pos84): obstacles.remove_at(obstacle_index84)
	state = "play"

func begin_gate_transition(kind: int):
	if gate_active or collecting: return
	gate_active = true
	gate_fx = 0.0
	gate_target = kind
	gate_origin = door_pos(kind)
	shots.clear()
	boss_pending.clear()
	sfx("door")

func next_room(kind: int):
	if kind >= 3 and kind-3 < services.size():
		open_service(services[kind-3])
		pending_door = kind-3

func generate_map85():
	# Global grid. Each region contains five local combat cells.
	world86.assign([Vector2i(0,4),Vector2i(-1,4),Vector2i(0,3),Vector2i(-1,3),Vector2i(0,2),Vector2i(-1,2),Vector2i(-2,2),Vector2i(-1,1),Vector2i(-2,1),Vector2i(-2,0),Vector2i(1,2),Vector2i(2,2),Vector2i(1,3),Vector2i(2,3),Vector2i(2,4),Vector2i(0,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,-1),Vector2i(0,-2),Vector2i(-1,-2),Vector2i(0,-3),Vector2i(-1,-3),Vector2i(0,-4)])
	links86.clear()
	for a in range(world86.size()):
		for b in range(a+1,world86.size()):
			var delta86: Vector2i = world86[a]-world86[b]
			if absi(delta86.x)+absi(delta86.y)!=1: continue
			if region86(a)==region86(b): links86.append(Vector2i(a,b))
	links86.append(Vector2i(4,5))
	links86.append(Vector2i(4,10))
	links86.append(Vector2i(4,15))
	links86.append(Vector2i(19,20))
	# Optional rotation keeps the topology and all passages consistent.
	var turns86: int = rng.randi_range(0,3)
	for i in range(world86.size()):
		for turn in range(turns86): world86[i] = Vector2i(-world86[i].y,world86[i].x)
	map85.assign(world86)

func node86() -> int:
	return stage*5+room

func region86(index86: int) -> int:
	return floori(float(index86)/5.0)

func connected86(a86: int,b86: int) -> bool:
	return Vector2i(mini(a86,b86),maxi(a86,b86)) in links86

func unlocked86(a86: int,b86: int) -> bool:
	if region86(a86)==region86(b86): return true
	if maxi(a86,b86)>=20: return seals86.size()>=4
	return 0 in seals86

func neighbor85(direction85: Vector2i) -> int:
	if replay_id>=0 or world86.is_empty(): return -1
	var here86: int = node86()
	var adjacent86: int = world86.find(world86[here86]+direction85)
	if adjacent86<0 or not connected86(here86,adjacent86) or not unlocked86(here86,adjacent86): return -1
	return adjacent86

func passage83(y: int) -> bool:
	return y in [3,4,7,8]

func vertical_passage85(x: int) -> bool:
	return x in [7,8,9,17,18,19]

func is_intro_cellblock() -> bool:
	return stage == 0 and room == 0

func intro_cellblock_floor(x: int, y: int) -> bool:
	# The side passages stay aligned with the shared room transition coordinates.
	if x < 3 or x > 23:
		var direction := Vector2i.LEFT if x < 3 else Vector2i.RIGHT
		return passage83(y) and neighbor85(direction) >= 0
	if y == 0 or y == 11:
		var direction := Vector2i.UP if y == 0 else Vector2i.DOWN
		if vertical_passage85(x) and neighbor85(direction) >= 0:
			return true
		return x >= 5 and x <= 21
	if y == 1 or y == 10:
		return x >= 4 and x <= 22
	return true

func floor_cell(x: int, y: int) -> bool:
	if y<0 or y>=12:
		return vertical_passage85(x) and neighbor85(Vector2i.UP if y<0 else Vector2i.DOWN)>=0
	if x<0 or x>=27:
		return passage83(y) and neighbor85(Vector2i.LEFT if x<0 else Vector2i.RIGHT)>=0
	if is_intro_cellblock(): return intro_cellblock_floor(x, y)
	var edge: int = mini(x,26-x)
	var depth: int = mini(y,11-y)
	if passage83(y): return true
	if vertical_passage85(x) and (y==0 or y==11): return true
	match stage:
		0: return edge+depth>=2
		1: return edge+depth>=3 and not (x in [5,6,20,21] and y in [0,11])
		2: return edge+depth>=2 and not (edge<2 and y in [5,6])
		3: return edge+depth>=3 and not (x in [8,18] and y in [0,11])
		_: return edge+depth>=4 or (x in [12,13,14] and y in [0,11])

func on_floor(p: Vector2, radius: float = 0.0) -> bool:
	for offset in [Vector2.ZERO,Vector2(-radius,-radius),Vector2(radius,-radius),Vector2(-radius,radius),Vector2(radius,radius)]:
		var q: Vector2 = (p+offset-ARENA.position)/40.0
		if not floor_cell(floori(q.x),floori(q.y)): return false
	return true

func cache_zone83():
	cleared83[node86()] = {"kind":room_kind,"layout":layout_id,"obstacles":obstacles.duplicate(),"tiles":tiles.duplicate(),"services":services.duplicate(),"used":gimmick_used83,"doors":doors.duplicate()}

func walk_zone83(direction85: Vector2i):
	var destination85: int = neighbor85(direction85)
	if destination85<0: return
	var old85: Vector2 = player
	var kind85: int = 1 if (old85.y>390.0 if direction85.x!=0 else old85.x>640.0) else 0
	cache_zone83()
	stage = region86(destination85)
	room = destination85%5
	if not destination85 in visited86: visited86.append(destination85)
	if cleared83.has(destination85):
		var saved: Dictionary = cleared83[destination85]
		room_kind = int(saved.kind)
		layout_id = int(saved.layout)
		obstacles.assign(saved.obstacles)
		tiles.assign(saved.tiles)
		services.assign(saved.services)
		gimmick_used83 = bool(saved.used)
		room_clear = true
		collecting = false
		clear_banner = 0.0
		arrival_fx = 0.0
		floor_intro = 0.0
		notice_time83 = 0.0
		boss_spawned = false
		doors.assign(saved.doors)
	else:
		enter_room(kind85 if room!=LAST_ZONE83 else 0)
		arrival_fx = 0.0
	player = old85
	if direction85.x!=0: player.x = 0.0 if direction85.x>0 else 1280.0
	if direction85.y!=0: player.y = 0.0 if direction85.y>0 else 720.0
	camera83 = (player.x - ISO_CENTER98.x) * 0.86
	camera_y85 = (player.y - ISO_CENTER98.y) * 0.86
	afterimages.clear()
	shots.clear()
	sparks.clear()
	motes81.clear()
	damage_texts.clear()
	spell_visuals.clear()
	cast_fx.clear()
	echo_hazards.clear()
	biome_marks82.clear()
	gate_active = false

func safe_spawn(p: Vector2) -> Vector2:
	for i in range(30):
		if on_floor(p,14.0): return p
		p = p.move_toward(Vector2(640,390),20.0)
	return Vector2(640,390)

func move_actor(p: Vector2, delta: Vector2, radius: float) -> Vector2:
	var free85: bool = room_clear and not collecting and replay_id<0
	var bounds85: Rect2 = Rect2(0,0,1280,720) if free85 else ARENA.grow(-radius)
	var q85: Vector2 = p
	for axis85 in [0,1]:
		var candidate85: Vector2 = q85
		candidate85[axis85] += delta[axis85]
		if q85[axis85]<bounds85.position[axis85]:
			candidate85[axis85] = maxf(q85[axis85],candidate85[axis85])
		elif q85[axis85]>bounds85.end[axis85]:
			candidate85[axis85] = minf(q85[axis85],candidate85[axis85])
		else:
			candidate85[axis85] = clampf(candidate85[axis85],bounds85.position[axis85],bounds85.end[axis85])
		var blocked85: bool = not on_floor(candidate85,radius)
		for ob85 in obstacles:
			if ob85.grow(radius).has_point(candidate85):
				blocked85 = true
				break
		if not blocked85: q85 = candidate85
	if free85:
		var exit85: Vector2i = Vector2i.ZERO
		if q85.x>=1280.0 and delta.x>0.0: exit85 = Vector2i.RIGHT
		elif q85.x<=0.0 and delta.x<0.0: exit85 = Vector2i.LEFT
		elif q85.y<=0.0 and delta.y<0.0: exit85 = Vector2i.UP
		elif q85.y>=720.0 and delta.y>0.0: exit85 = Vector2i.DOWN
		if exit85!=Vector2i.ZERO and neighbor85(exit85)>=0:
			player = q85
			walk_zone83(exit85)
			return player
	return q85

func move_enemy(p: Vector2, motion: Vector2) -> Vector2:
	var q = p+motion
	if on_floor(q,6): return q
	var x = p+Vector2(motion.x,0)
	if on_floor(x,6): return x
	var y = p+Vector2(0,motion.y)
	if on_floor(y,6): return y
	return p.move_toward(Vector2(640,390),motion.length())

func door_pos(kind: int) -> Vector2:
	if kind == 3: return Vector2(1010,235)
	if kind == 4: return Vector2(1010,565)
	return Vector2(640,170) if kind == 2 else Vector2(400 if kind == 0 else 880,170)

func _process(dt):
	anim_time += dt
	settings_clock84 = maxf(0.0,settings_clock84-dt)
	if state == "play":
		var desired: float = (player.x - ISO_CENTER98.x) * 0.86
		var desired_y85: float = (player.y - ISO_CENTER98.y) * 0.86
		camera83 = lerpf(camera83,desired,minf(1.0,dt*9.0))
		camera_y85 = lerpf(camera_y85,desired_y85,minf(1.0,dt*9.0))
		notice_time83 = maxf(0.0,notice_time83-dt)
	hit_pause_cd81 = maxf(0.0,hit_pause_cd81-dt)
	hit_pause81 = maxf(0.0,hit_pause81-dt)
	if state == "play": update_motes81(minf(dt,0.05))
	sound_clock = maxf(0.0,sound_clock-dt)
	if state == "awakening":
		awakening -= dt
		levelup_fx = maxf(0.0,levelup_fx-dt)
		if awakening <= 0.0: state = "upgrade"
	elif state == "play":
		arrival_fx = maxf(0.0,arrival_fx-dt)
		floor_intro = maxf(0.0,floor_intro-dt)
		step(minf(dt, 0.05)*(0.20 if hit_pause81>0.0 and options84.hitstop else 1.0))
	update_dungeon_lighting()
	queue_redraw()

func _unhandled_input(event):
	if state == "title" and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_B:
		get_tree().change_scene_to_file(CELLBLOCK_3D_SCENE)
		return
	if state=="title" and event is InputEventKey and event.pressed and event.keycode==KEY_F9:
		get_tree().change_scene_to_file("res://art_lab.tscn")
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if state == "settings84":
			match event.keycode:
				KEY_ESCAPE: close_settings842()
				KEY_TAB:
					settings_tab84 = posmod(settings_tab84+(-1 if event.shift_pressed else 1),4)
					settings_focus842 = 0
				KEY_UP: settings_focus842 = posmod(settings_focus842-1,setting_rows84().size())
				KEY_DOWN: settings_focus842 = posmod(settings_focus842+1,setting_rows84().size())
				KEY_LEFT: change_setting842(settings_focus842,-1)
				KEY_RIGHT: change_setting842(settings_focus842,1)
				KEY_ENTER:
					if display_pending842: apply_pending842()
			return
		if state == "worldmap86":
			if event.keycode in [KEY_TAB,KEY_ESCAPE]: state = "play"
			return
		if state == "play" and event.keycode==KEY_TAB and replay_id<0:
			state = "worldmap86"
			return
		if state == "stats84":
			if event.keycode == KEY_ESCAPE: state = "pause"
			return
		if state == "quit84":
			if event.keycode == KEY_ESCAPE: state = "pause"
			elif event.keycode == KEY_ENTER: get_tree().quit()
			return
		if state == "lore":
			if event.keycode in [KEY_SPACE,KEY_ENTER,KEY_ESCAPE,KEY_F]: state = "archive"
			return
		if state == "archive" and event.keycode==KEY_F:
			state = "lore"
			return
		if state == "story":
			if event.keycode in [KEY_SPACE,KEY_ENTER]: advance_story()
			elif event.keycode == KEY_ESCAPE: state = story_return
			return
		if state in ["reforge_slot","reforge_element","reforge_shape"]:
			if event.keycode == KEY_ESCAPE:
				if state=="reforge_shape": state = "reforge_element"
				elif state=="reforge_element": state = "reforge_slot"
				else: state = "service"
			elif event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]:
				var index = event.keycode-KEY_1
				if state=="reforge_slot" and index<spells.size(): prepare_reforge(index)
				elif state=="reforge_element" and index<4: choose_reforge_element(index)
				elif state=="reforge_shape" and index<3: commit_reforge_shape(["Bolt","Orbit","Field"][index])
			return
		if event.keycode == KEY_G:
			if state == "grimoire": state = grimoire_return
			elif state in ["title","play","upgrade","pause"]:
				grimoire_return = state
				state = "grimoire"
			return
		if state == "grimoire":
			if event.keycode == KEY_ESCAPE: state = grimoire_return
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
		if state == "pause" and event.keycode == KEY_Q:
			state = "abandon82"
			return
		if event.keycode == KEY_ESCAPE:
			if state in ["meta", "loadout", "difficulty", "archive"]:
				state = "title"
				return
			if state in ["play", "upgrade", "awakening"]:
				pause_return = state
				state = "pause"
				return
			elif state == "pause":
				state = pause_return
				return
		if event.keycode == KEY_ENTER:
			if state == "title":
				replay_id = -1
				state = "difficulty"
			elif state == "difficulty": restart()
			elif state in ["dead", "win"]: state = "title"
		if state == "service":
			if event.keycode == KEY_ESCAPE:
				state = "play"
				special_offer83 = false
			elif event.keycode in [KEY_1,KEY_2,KEY_3,KEY_4]: select_service(event.keycode-KEY_1)
		if state == "upgrade":
			if event.keycode == KEY_1: select_upgrade(0)
			elif event.keycode == KEY_2: select_upgrade(1)
			elif event.keycode == KEY_3: select_upgrade(2)
			if event.keycode == KEY_4: select_upgrade(3)
			if event.keycode == KEY_R and rerolls>0:
				rerolls -= 1
				make_choices()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var click87: Vector2 = make_input_local(event).position
		if state == "settings84":
			click_settings84(click87)
			get_viewport().set_input_as_handled()
		elif state == "stats84":
			if Rect2(440,612,400,54).has_point(click87): state = "pause"
		elif state == "quit84":
			if ABANDON_YES82.has_point(click87): get_tree().quit()
			elif ABANDON_NO82.has_point(click87): state = "pause"
		elif state == "lore":
			state = "archive"
		elif state == "story":
			advance_story()
		elif state == "reforge_slot":
			for i in range(spells.size()):
				if Rect2(150+i*250,260,230,180).has_point(click87): prepare_reforge(i); break
		elif state == "reforge_element":
			for i in range(4):
				if Rect2(120+i*260,260,220,180).has_point(click87): choose_reforge_element(i); break
		elif state == "reforge_shape":
			for i in range(3):
				if Rect2(175+i*310,280,260,190).has_point(click87): commit_reforge_shape(["Bolt","Orbit","Field"][i]); break
		elif state == "grimoire":
			if grimoire_return != "title":
				for i in range(15):
					if grimoire_rect(i).has_point(click87) and i in available_ults(spells):
						equipped_ult = i
						sfx("reward")
						break
		elif state == "pause":
			for pause_index84 in range(5):
				if pause_rect84(pause_index84).has_point(click87):
					match pause_index84:
						0: state = pause_return
						1: state = "stats84"
						2: open_settings84("pause")
						3: state = "abandon82"
						4: state = "quit84"
					break
		elif state == "abandon82":
			if ABANDON_YES82.has_point(click87): abandon_run82()
			elif ABANDON_NO82.has_point(click87): state = "pause"
		elif state == "upgrade":
			for i in range(choices.size()):
				if card_rect(i).has_point(click87): select_upgrade(i); break
		elif state == "service":
			for i in range(offer.size()):
				if card_rect(i).has_point(click87): select_service(i); break
		elif state in ["title", "meta", "loadout", "difficulty", "archive", "dead", "win"]: menu_click(click87)

func step(dt):
	phase_guard = maxf(0.0,phase_guard-dt)
	phase_notice = maxf(0.0,phase_notice-dt)
	ult_cooldown = maxf(0.0,ult_cooldown-dt)
	ult_fx = maxf(0.0,ult_fx-dt)
	update_ultimate_echo(dt)
	impact_pulse = maxf(0.0,impact_pulse-dt*5.0)
	ultimate_notice = maxf(0.0,ultimate_notice-dt)
	for u in available_ults(spells):
		if not u in known_ults:
			known_ults.append(u)
			last_unlocked = u
			ultimate_notice = 2.8
			sfx("reward")
	if equipped_ult < 0: equipped_ult = ultimate_kind(spells)
	clear_banner = maxf(0.0,clear_banner-dt)
	for visual in spell_visuals: visual.life -= dt
	spell_visuals = spell_visuals.filter(func(visual): return visual.life > 0.0)
	for fx in cast_fx: fx.life -= dt
	cast_fx = cast_fx.filter(func(fx): return fx.life>0.0)
	update_echo_hazards(dt)
	# Old mandatory hazards are replaced by optional interactions.
	if room == LAST_ZONE83: update_biome82(dt)
	elapsed += dt
	if not room_clear and not gate_active:
		if not perk(25): heal(0.2*rank46(12)*dt)
		if status_burn>0.0:
			hp -= 2.0*dt
			damage_taken += 2.0*dt
		if status_poison>0.0:
			hp -= 3.0*dt
			damage_taken += 3.0*dt
	status_slow = maxf(0.0,status_slow-dt)
	status_burn = maxf(0.0,status_burn-dt)
	status_poison = maxf(0.0,status_poison-dt)
	var dir = Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_action_pressed("ui_left")), float(Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"))-float(Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up")))
	moving = dir.length_squared()>0.0
	if moving: walk_time += dt
	if dir.x != 0.0: facing_left = dir.x < 0.0
	if moving: dir = basis98().affine_inverse().basis_xform(dir).normalized()
	hit_flash = maxf(0.0,hit_flash-dt)
	levelup_fx = maxf(0.0,levelup_fx-dt*0.95)
	trail_clock -= dt
	for a in afterimages: a.life -= dt
	afterimages = afterimages.filter(func(a): return a.life > 0.0)
	if moving and not gate_active and trail_clock <= 0.0:
		afterimages.append({"p":player,"life":0.32,"frame":int(walk_time*14)%8,"flip":facing_left})
		if afterimages.size() > 8: afterimages.pop_front()
		trail_clock = 0.045
	if gate_active:
		gate_fx += dt
		player = player.move_toward(gate_origin + Vector2(0,24), dt * 520.0)
		if gate_fx >= 0.46:
			gate_active = false
			var target_kind = gate_target
			gate_target = -1
			next_room(target_kind)
		return
	for t in damage_texts:
		t.life -= dt
		if not t.get("damage", false): t.p.y -= 30.0*dt
	damage_texts = damage_texts.filter(func(t): return t.life>0.0)
	if not gate_active:
		var previous_zone83: int = node86()
		player = move_actor(player,dir.normalized()*245.0*speed_mult*dt*(0.75 if status_slow>0 else 1.0),13.0)
		if previous_zone83!=node86(): return
	if collecting:
		collect_time += dt
	elif room_clear:
		var exits = doors.duplicate()
		
		for d in exits:
			if player.distance_to(door_pos(d)) < 40 and not gate_active:
				begin_gate_transition(d)
				return
	else:
		room_time += dt
		spawn_clock -= dt
		if room != LAST_ZONE83 and spawn_clock <= 0.0 and wave_spawned < wave_quota:
			spawn_clock = 0.22
			spawn_enemy(false)
			wave_spawned += 1
	if not gate_active and not room_clear:
		for spell in spells:
			spell.clock -= dt
			if spell.clock <= 0.0:
				spell.clock = cast_period85(int(spell.power))
				cast(spell)
	boss_clock -= dt
	if not boss_pending.is_empty():
		boss_pending.time -= dt
		if boss_pending.time <= 0:
			if player.distance_to(boss_pending.p)<boss_pending.radius: take_damage(boss_pending.damage)
			burst(boss_pending.p,boss_pending.radius,Color("ff556e"))
			boss_pending.clear()
	for e in enemies:
		if e.hp <= 0: continue
		e["freeze"] = maxf(0.0,float(e.get("freeze",0.0))-dt)
		e.flash = maxf(0.0,float(e.get("flash",0.0))-dt)
		e.slow = maxf(0.0,e.slow-dt)
		e.poison = maxf(0.0,e.poison-dt)
		e.burn = maxf(0.0,e.burn-dt)
		if e.burn > 0: e.hp -= 5.0*dt
		e["reaction_cd"] = maxf(0.0,float(e.get("reaction_cd",0.0))-dt)
		if e.poison > 0: e.hp -= (8.0+float(e.get("poison_power",0.0))*int(e.get("venom",0)))*dt
		else: e["venom"] = 0
		if e.burn<=0: e["heat"] = 0
		if e.slow<=0: e["chill"] = 0
		if e.freeze > 0.0 and not e.boss: continue
		var delta = player-e.p
		var speed = float(e.speed)*(0.48 if e.slow>0 else 1.0)*(1.25 if e.type=="Hound" and sin(elapsed*3.0+e.p.x*0.02)>0.75 else 1.0)
		if not e.boss and e.type in ["Tome","Scribe","Drone","Echo"] and delta.length() < 300:
			e.clock -= dt
			if e.clock <= 0:
				e.clock = 1.65 if e.type=="Drone" else 2.8
				shots.append({"p":e.p,"v":delta.normalized()*(245 if e.type=="Drone" else 180),"life":3.0,"r":6.0,"damage":5.0,"color":COLORS[clampi(int(echo_record.spells[0].element),0,3)] if stage==4 and not echo_record.get("spells",[]).is_empty() else Color("e6a475"),"hostile":true,"shape":"Bolt","element":0})
		if e.get("trial83",false) and stage==4 and not echo_record.get("spells",[]).is_empty():
			e["trial_cd83"] = float(e.get("trial_cd83",0.0))-dt
			if e.trial_cd83<=0.0:
				e.trial_cd83 = 2.6
				var past83: Dictionary = echo_record.spells[int(elapsed)%echo_record.spells.size()]
				var el83: int = clampi(int(past83.element),0,3)
				var count83: int = 1 if str(past83.shape)=="Bolt" else 5
				for k83 in range(count83):
					var aim83: Vector2 = delta.normalized().rotated((float(k83)-float(count83-1)*0.5)*0.23)
					shots.append({"p":e.p,"v":aim83*210.0,"life":3.0,"r":7.0,"damage":8.0+minf(8.0,float(past83.power)),"color":COLORS[el83],"hostile":true,"shape":"Bolt","element":el83})
		if not e.boss and seals86.size()>=1:
			e["skill85"] = float(e.get("skill85",3.0))-dt
			if e.type=="Cultist" and e.skill85<=0.0:
				e.skill85 = 4.5
				for ally85 in enemies:
					if ally85!=e and ally85.hp>0 and not ally85.boss and ally85.p.distance_to(e.p)<145.0:
						ally85.hp = minf(ally85.max,ally85.hp+ally85.max*0.04)
				burst(e.p,145.0,Color("77c9a1"))
			elif e.type=="Golem":
				if float(e.get("windup85",0.0))>0.0:
					e.windup85 = maxf(0.0,float(e.windup85)-dt)
					if e.windup85<=0.0:
						if player.distance_to(e.p)<100.0: take_damage(18.0+stage*3.0)
						burst(e.p,100.0,Color("dc9a75"))
					continue
				elif e.skill85<=0.0 and delta.length()<135.0:
					e.skill85 = 5.0
					e["windup85"] = 0.85
					continue
			elif e.type=="Hound" and e.skill85<=0.0 and delta.length()<240.0:
				e.skill85 = 4.0
				e["rush85"] = 0.55
			e["rush85"] = maxf(0.0,float(e.get("rush85",0.0))-dt)
			if e.rush85>0.0: speed *= 1.85
		var steering = delta.normalized()
		if not e.boss:
			var separation = Vector2.ZERO
			for other in enemies:
				if other == e or other.hp <= 0: continue
				var gap: Vector2 = e.p-other.p
				var distance = gap.length()
				if distance > 0.01 and distance < 36.0:
					separation += gap.normalized()*(1.0-distance/36.0)
			steering = (steering+separation.limit_length(1.0)*0.8).limit_length(1.0)
		e.p = move_enemy(e.p,steering*speed*enemy_mult*dt)
		if e.hp>0 and delta.length() < e.r+13: take_damage((24.0 if e.boss else (25.0 if e.elite else 10.0))*pow(1.2,seals86.size() if replay_id<0 else 4)*dt)
		if e.boss and boss_clock <= 0 and phase_guard<=0.0:
			boss_clock = (2.1-boss_phase*0.35)*(0.8 if stage==4 and "time" in echo_record.get("contracts",[]) else 1.0)
			boss_cast(e)
			if (boss_phase > 0 or stage > 0) and boss_pending.is_empty():
				boss_pending = {"p":player,"time":0.85,"radius":65.0+stage*7,"damage":(12.0+stage*2)*2.0}
				sfx("boss")
	for s in shots:
		s.p += s.v*dt
		s.life -= dt
		if s.hostile:
			if s.p.distance_to(player)<s.r+12:
				take_damage(s.damage,int(s.get("element",-1)))
				s.life = 0.0
		else:
			for e in enemies:
				if e.hp>0 and e!=s.get("last_hit",{}) and s.p.distance_to(e.p)<s.r+e.r:
					hit(e,s.damage,s.spell)
					if int(s.get("pierce",0))>0:
						s.pierce -= 1
						s["last_hit"] = e
					else: s.life = 0.0
					break
	shots = shots.filter(func(s): return s.life>0)
	for e in enemies:
		if e.boss:
			var thresholds = [0.7,0.3] if stage==4 else [0.5]
			if phase_guard<=0.0 and boss_phase < thresholds.size() and e.hp <= e.max*thresholds[boss_phase]:
				e.hp = e.max*thresholds[boss_phase]
				boss_phase += 1
				phase_guard = 1.2
				phase_notice = 2.5
				boss_clock = 0.8
				shots = shots.filter(func(sh): return not sh.hostile)
				boss_pending.clear()
				echo_ult_warning = 0.0
				burst(e.p,120.0,Color("e4c18a"))
			elif phase_guard>0.0:
				var floor_hp = e.max*thresholds[boss_phase-1] if boss_phase>0 else e.max
				e.hp = maxf(e.hp,floor_hp)
	for i in range(enemies.size()-1,-1,-1):
		var e = enemies[i]
		if e.hp<=0:
			kills += 1
			if stage==2: essence83 += 1
			if e.get("trial83",false):
				if stage==4 and not echo_record.get("spells",[]).is_empty():
					var inherited83: Dictionary = echo_record.spells[0]
					var matched83: bool = false
					for sp83 in spells:
						if int(sp83.element)==int(inherited83.element):
							sp83.power += 1
							matched83 = true
							break
					if not matched83: spells[selected_slot].power += 1
				else: spells[selected_slot].power += 1
				announce83("도전 성공 · 마법 위력 +1")
			if e.burn>0 or e.poison>0:
				for other in enemies:
					if other!=e and other.hp>0 and other.p.distance_to(e.p)<75:
						if e.burn>0: other.burn = maxf(other.burn,2.0)
						if e.poison>0: other.poison = maxf(other.poison,2.0)
				add_spell_visual(e.p,0 if e.burn>0 else 3,"field",75.0,0.6)
			if e.boss:
				bosses_killed += 1
				gems.append({"p":e.p,"value":25+stage*5,"tier":3,"kind":"xp","speed":0.0})
				gems.append({"p":e.p+Vector2(20,0),"value":30,"tier":3,"kind":"loot","speed":0.0})
			elif e.elite:
				elite_kills += 1
				gems.append({"p":e.p,"value":roundi((6+stage*2)*(1.5 if room_kind==1 else 1)),"tier":2,"kind":"xp","speed":0.0})
				if true:
					gems.append({"p":e.p+Vector2(18,0),"value":8+stage*3,"tier":2,"kind":"loot","speed":0.0})
			else:
				if rng.randf()<0.28: gain_gold(1)
				gems.append({"p":e.p,"value":2 if room_kind==1 else 1,"tier":0,"kind":"xp","speed":0.0})
			add_spell_visual(e.p,int(e.get("last_element",2)),"death",42.0 if e.elite else 27.0,0.65)
			if e.boss:
				boss_spawned = false
				boss_pending.clear()
			enemies.remove_at(i)
	for i in range(gems.size()-1,-1,-1):
		var g = gems[i]
		var d = player-g.p
		if (collecting and collect_time>=minf(0.22,d.length()/5000.0)) or d.length()<105+10*int(meta.ranks[5]) or g.speed>0.0:
			g.speed = minf(1700.0 if collecting else 600.0,g.speed+dt*(2300.0 if collecting else 1500.0))
			g.p = g.p.move_toward(player,g.speed*dt)
		if g.p.distance_to(player)<17:
			if g.kind == "loot":
				gain_gold(g.value)
				loot_count += 1
				damage_texts.append({"p":player-Vector2(0,55),"text":"+%d 골드"%g.value,"life":0.9,"crit":true})
				sfx("reward")
			else:
				xp_fraction += float(g.value)*(1.0+0.04*rank46(4)+(0.20 if perk(20) else 0.0))
				var whole_xp = floori(xp_fraction)
				xp += whole_xp
				xp_fraction -= whole_xp
				if g.tier>=2: burst(player,36,Color("e3b7ff"))
			gems.remove_at(i)
	for s in sparks: s.life -= dt
	sparks = sparks.filter(func(s): return s.life>0)
	if hp<=0:
		if revives>0:
			revives -= 1
			hp = max_hp*0.5
			status_burn = 0.0
			status_poison = 0.0
			shots = shots.filter(func(sh): return not sh.hostile)
			burst(player,90,Color("e2e5ec"))
		else: finish(false); return
	if not room_clear and enemies.is_empty():
		if room == LAST_ZONE83 or replay_id>=0:
			clear_room()
		elif wave_spawned>=wave_quota:
			if wave>=wave_total: clear_room()
			else:
				wave += 1
				wave_spawned = 0
				wave_quota = quota_for_wave()
				spawn_clock = 0.9
	if xp>=needed() and (not collecting or gems.is_empty()):
		xp -= needed()
		level += 1
		level_growth()
		levelup_fx = 1.0
		burst(player,110,Color("f0d18a"))
		sfx("reward")
		slot_choices.clear()
		make_choices()
		awakening = 0.48
		state = "awakening"
		return
	if collecting and gems.is_empty() and collect_time>=0.85:
		finish_collection()

func needed(): return 3 if level==1 else (6 if level==2 else 5+level*3)

func spawn_enemy(boss):
	var p = Vector2.ZERO
	match rng.randi_range(0,3):
		0: p = Vector2(125,rng.randf_range(180,600))
		1: p = Vector2(1155,rng.randf_range(180,600))
		2: p = Vector2(rng.randf_range(130,1150),180)
		3: p = Vector2(rng.randf_range(130,1150),600)
	if boss: p = Vector2(640,190)
	if is_intro_cellblock() and not boss:
		var spawn_index := posmod(wave_spawned + (2 if wave > 1 else 0), CELLBLOCK_SPAWNS.size())
		p = CELLBLOCK_SPAWNS[spawn_index]
	p = safe_spawn(p)
	var depth86: int = seals86.size() if replay_id<0 else 4
	var health = (240.0+depth86*180.0) if boss else (22.0+depth86*12.0+room*5.0+(10.0 if room_kind==1 else 0.0))
	var variant = BIOME_BOSSES[stage] if boss else BIOME_MOBS[stage][0 if wave==1 else (1 if wave==wave_total and rng.randf()<0.7 else rng.randi_range(0,1))]
	if is_intro_cellblock() and not boss:
		var lineup := CELLBLOCK_WAVE_ONE if wave == 1 else CELLBLOCK_WAVE_TWO
		variant = lineup[mini(wave_spawned, lineup.size() - 1)]
	if variant in ["Golem","Knight"]: health *= 2.0
	var elite = false
	if not boss:
		room_spawns += 1
		elite = (wave==wave_total and wave_spawned==wave_quota-1) if stage==0 and room==0 else (room_spawns % maxi(7,(11 if room_kind==1 else 18)-difficulty*2) == 0 or (wave==wave_total and wave_spawned==wave_quota-1))
		if elite: health *= 3.0 if stage==0 and room==0 else 4.8
		else: health *= 1.65 if stage==0 and room==0 else 2.35
	if boss: health *= 11.0 + depth86*6.0
	else: health *= pow(1.65,depth86)*(1.0+0.10*room)
	health *= (minf(1.2,DIFF_HP[difficulty]) if stage==0 and room==0 else DIFF_HP[difficulty])*(1.25 if perk(26) else 1.0)
	if boss and stage==4: health *= 1.0+minf(0.30,float(echo_record.get("level",1))*0.008)+(0.2 if "hollow" in echo_record.get("contracts",[]) else 0.0)
	enemies.append({"type":variant,"clock":rng.randf_range(0.5,2.0),"p":p,"hp":health,"max":health,"speed":50.0 if boss else rng.randf_range(48,76)+depth86*6+(18 if variant in ["Rat","Hound"] else (-17 if variant in ["Golem","Knight"] else 0)),"r":28.0 if boss else (17.0 if variant in ["Golem","Knight"] else 11.0),"boss":boss,"elite":elite,"slow":0.0,"poison":0.0,"burn":0.0})

func cast(spell: Dictionary):
	var power = int(spell.power)
	var shape = str(spell.shape)
	var damage = (27.0+power*3.35)*effective_damage85()*(1.0+0.03*rank46(24+int(spell.element)))*(0.8 if perk(28) else 1.0)*(1.25 if perk(15) and hp<max_hp*0.3 else 1.0)*(1.55 if perk(30) and spell==spells[0] else 1.0) * (1.18 if has_trait(spell,"modifier","focus") else 1.0)
	var color = COLORS[int(spell.element)]
	var reach = minf(2.0,(1.25 if has_trait(spell,"modifier","wide") else 1.0)*(1.0+0.10*clampi(int(spell.power)-2,0,3)+0.04*rank46(8)+(0.2 if perk(13) else 0.0)))
	if enemies.is_empty(): return
	var target: Dictionary = nearest(player) if shape != "Orbit" else {}
	if shape != "Orbit" and target.is_empty(): return
	sfx("cast")
	cast_fx.append({"p":player,"life":0.30,"element":int(spell.element),"shape":shape,"target":target.get("p", player)})
	if cast_fx.size()>24: cast_fx.pop_front()
	if shape=="Bolt":
		var angle = (target.p-player).angle()
		add_spell_visual(player-Vector2(0,20),int(spell.element),"cast",38.0,0.32,Vector2.from_angle(angle))
		for i in range(mini(3,1+floori(float(power)/5.0))+(1 if rng.randf()<rank46(10)*0.024 else 0)):
			var a = angle+float(i)*0.15-0.075*float(mini(3,1+floori(float(power)/5.0))-1)
			shots.append({"p":player,"v":Vector2.from_angle(a)*460*(1.0+0.06*rank46(9)),"pierce":rank46(11),"life":1.7,"r":7.0*reach,"damage":damage,"color":color,"hostile":false,"spell":spell.duplicate(),"element":spell.element,"shape":shape})
	elif shape=="Orbit":
		add_spell_visual(player,int(spell.element),"orbit",105.0*reach,0.48)
		burst(player,95*reach,color)
		for k in range(5):
			var ang = anim_time*5.5 + TAU*float(k)/5.0
			sparks.append({"p":player+Vector2.from_angle(ang)*32.0,"r":18.0+k*6.0,"color":color.lightened(0.15),"life":0.20})
		for e in enemies:
			if e.hp>0 and e.p.distance_to(player)<105*reach: hit(e,damage*0.85,spell)
	else:
		var p = target.p
		add_spell_visual(p,int(spell.element),"field",85.0*reach,0.65)
		if int(spell.element) != 2:
			burst(p,80*reach,color)
			for k in range(4):
				sparks.append({"p":p,"r":28.0+k*12.0,"color":color.lightened(0.2),"life":0.22})
		for e in enemies:
			if e.hp>0 and e.p.distance_to(p)<85*reach: hit(e,damage*0.75,spell)

func nearest(p):
	var best: Dictionary = {}
	var dist = INF
	for e in enemies:
		if e.hp>0 and e.p.distance_squared_to(p)<dist:
			dist = e.p.distance_squared_to(p)
			best = e
	return best

func hit(e,damage,spell: Dictionary):
	var element = int(spell.element)
	var critical = rng.randf() < minf(crit_chance,0.75)
	damage *= [1.0,0.85,0.95,0.72][element]
	damage *= 1.0+0.025*int(e.get("venom",0))
	if critical:
		damage *= 1.6+0.05*rank46(7)+(0.55 if perk(27) else 0.0)
		impact_pulse = maxf(impact_pulse,0.6)
		if hit_pause_cd81<=0.0:
			hit_pause81 = 0.045
			hit_pause_cd81 = 0.35
	if e.elite: damage *= 1.0+0.04*rank46(35)
	e.hp -= damage
	heal(damage*minf(0.1,0.004*rank46(13)))
	e.flash = 0.14
	var impact_color: Color = Color("bc83ff") if element == 2 else COLORS[element]
	spawn_motes81(e.p-Vector2(0,14),impact_color,12 if critical else 5,critical)
	e["last_element"] = element
	add_spell_visual(e.p-Vector2(0,12),element,"impact",32.0 if critical else 22.0,0.34)
	if (has_trait(spell,"trigger","critical") and critical) or (has_trait(spell,"trigger","kill") and e.hp<=0):
		burst(e.p,58,COLORS[element])
		for victim in enemies:
			if victim!=e and victim.hp>0 and victim.p.distance_to(e.p)<58: victim.hp -= damage*0.35
	if damage_texts.size()<100: damage_texts.append({"p":e.p-Vector2(0,e.r*2+10),"text":str(roundi(damage)),"life":0.65,"crit":critical,"damage":true,"drift":-1.0 if damage_texts.size() % 2 == 0 else 1.0})
	sfx("hit")
	burst(e.p,13,impact_color)
	if float(e.get("freeze",0.0))>0.0 and element!=1:
		e.hp -= damage*0.24
		e["freeze"] = 0.0
		add_spell_visual(e.p,1,"impact",50.0,0.45)
	var previous = int(e.get("affinity",-1))
	if previous>=0 and previous!=element and float(e.get("reaction_cd",0.0))<=0.0:
		var pair = (1<<previous)|(1<<element)
		e["reaction_cd"] = 1.0
		reaction_count += 1
		match pair:
			3: # thermal shock
				e.hp -= damage*0.45
				e["freeze"] = 0.0
			5: # overload
				for other in enemies:
					if other.hp>0 and other.p.distance_to(e.p)<85: other.hp -= damage*0.28
			9: # toxic combustion
				e.hp -= damage*(0.22+0.08*int(e.get("venom",0)))
				e["venom"] = 0
			6: # superconduct
				for other in enemies:
					if other!=e and other.hp>0 and other.p.distance_to(e.p)<135:
						other.hp -= damage*0.24
						add_spell_visual(e.p,2,"link",1.0,0.3,other.p-e.p)
			10: # necrosis
				e.slow = 3.0
				e["venom"] = mini(10,int(e.get("venom",0))+2)
			12: # infectious current
				for other in enemies:
					if other.hp>0 and other.p.distance_to(e.p)<105:
						other.poison = 3.0
						other["venom"] = mini(10,int(other.get("venom",0))+1)
		add_spell_visual(e.p,element,"impact",55.0,0.5)
	e["affinity"] = element
	match element:
		0:
			e.burn = 3.5
			e["heat"] = int(e.get("heat",0))+1
			if e.heat>=5:
				e.heat = 0
				for other in enemies:
					if other.hp>0 and other.p.distance_to(e.p)<90: other.hp -= damage*0.42
				add_spell_visual(e.p,0,"field",90.0,0.6)
		1:
			e.slow = 2.0
			e["chill"] = int(e.get("chill",0))+1
			if e.chill>=4:
				e.chill = 0
				if not e.boss: e["freeze"] = 1.2
				else: e.hp -= damage*0.24
		2:
			e["charge"] = int(e.get("charge",0))+1
			if e.charge>=4 or critical:
				e.charge = 0
				e.hp -= damage*0.42
				add_spell_visual(e.p,2,"impact",60.0,0.45)
		3:
			e.poison = 5.0
			e["venom"] = mini(10,int(e.get("venom",0))+1)
			e["poison_power"] = maxf(float(e.get("poison_power",0.0)),damage*0.18)
	if int(spell.power)>=4 and element==0 and e.hp<=0:
		add_spell_visual(e.p,0,"field",75.0,0.55)
		for victim in enemies:
			if victim!=e and victim.hp>0 and victim.p.distance_to(e.p)<75: victim.hp -= damage*0.35
	if element==2 or has_trait(spell,"effect","Chain"):
		var count = 0
		for other in enemies:
			if other!=e and other.hp>0 and other.p.distance_to(e.p)<100:
				other.hp -= damage*0.24
				add_spell_visual(e.p-Vector2(0,12),2,"link",1.0,0.24,other.p-e.p)
				burst(other.p,17,COLORS[element])
				count+=1
				if count>=2+(1 if int(spell.power)>=5 and element==2 else 0): break
	if has_trait(spell,"effect","Blast") and e.hp<=0:
		add_spell_visual(e.p,element,"field",65.0,0.48)
		burst(e.p,65,COLORS[element])
		for other in enemies:
			if other!=e and other.hp>0 and other.p.distance_to(e.p)<65: other.hp -= damage*0.30
	if has_trait(spell,"effect","Leech") and e.hp<=0: heal(2.0)

func boss_cast(e):
	var old = {"shape":"Bolt","element":2} if stage==4 else {"shape":["Bolt","Field","Orbit","Field"][stage],"element":stage%4}
	var old_spells = echo_record.get("spells",[])
	if stage == THEMES.size()-1 and old_spells is Array and not old_spells.is_empty():
		old = old_spells[echo_cursor%old_spells.size()]
		echo_cursor += 1
	var old_shape = str(old.get("shape","Bolt"))
	var old_element = clampi(int(old.get("element",2)),0,3)
	var n = 10 if old_shape=="Orbit" else (6 if old_shape=="Field" else 3)
	n += boss_phase*2
	if stage==4:
		if has_trait(old,"modifier","wide"): n += 2
		n += mini(3,floori(float(old.get("power",1))/3.0))
		if "blood" in echo_record.get("contracts",[]): n += 2
		if has_trait(old,"effect","Blast"): boss_pending = {"p":player,"time":0.85,"radius":75.0,"damage":22.0}
		if has_trait(old,"effect","Chain"): n += 2
		if has_trait(old,"trigger","critical") and echo_cursor%3==0: n += 2
		if has_trait(old,"trigger","kill") and echo_cursor%3==0: boss_pending = {"p":player,"time":0.85,"radius":90.0,"damage":22.0}
		if has_trait(old,"effect","Leech") and echo_cursor%3==0: e.hp = minf(e.max,e.hp+e.max*0.004)
	if boss_phase>0 and stage==4 and echo_cursor%2==0:
		old_shape = "Orbit"
	if boss_phase==2 and stage==4:
		for j in range(3):
			var q = player+Vector2.from_angle(j*TAU/3.0+elapsed)*100.0
			if on_floor(q): echo_hazards.append({"p":q,"life":1.2,"element":old_element,"radius":58.0})
	n = mini(n,18)
	var a = (player-e.p).angle()
	for i in range(n):
		var theta = a+TAU*float(i)/n if old_shape!="Bolt" else a+(i-float(n-1)/2)*0.23
		shots.append({"p":e.p,"v":Vector2.from_angle(theta)*205,"life":4.0,"r":9.0,"damage":(18.0+stage*3.0)*(1.12 if has_trait(old,"modifier","focus") else 1.0),"color":COLORS[old_element],"hostile":true,"shape":old_shape,"element":old_element})

func spawn_motes81(p: Vector2, c: Color, count: int, strong: bool):
	for j in range(count if int(options84.particles)==1 else (maxi(1, floori(float(count)/2.0)) if int(options84.particles)==0 else count*2)):
		if motes81.size()>=[90,180,300][int(options84.particles)]: break
		var angle: float = TAU*float(j)/float(count)+anim_time*7.0
		var speed: float = (100.0 if strong else 65.0)+float(j%4)*22.0
		var life: float = 0.24+float(j%4)*0.055
		motes81.append({"p":p,"v":Vector2.from_angle(angle)*speed,"life":life,"max":life,"c":c,"size":3.0 if strong else 1.6})

func update_motes81(dt: float):
	for m in motes81:
		m.life -= dt
		m.p += m.v*dt
		m.v *= exp(-3.4*dt)
		m.v.y += 72.0*dt
	motes81 = motes81.filter(func(m): return m.life>0.0)

func draw_motes81():
	for m in motes81:
		var a: float = clampf(float(m.life)/float(m.max),0.0,1.0)
		var q: Vector2 = m.p
		var v: Vector2 = m.v
		var c: Color = m.c
		var tail: Vector2 = v*0.055
		draw_target.draw_line(q-tail,q,Color(c,a*0.32),float(m.size)*2.5,true)
		draw_target.draw_line(q-tail*0.55,q,Color(c.lightened(0.65),a),float(m.size),true)

func burst(p,r,c):
	if sparks.size()<350: sparks.append({"p":p,"r":r,"color":c,"life":0.24})

func make_choices():
	var pool: Array = []
	for slot in range(spells.size()):
		var spell = spells[slot]
		var next_stage = EVOLUTION[clampi(int(spell.power),0,4)]
		var local_pool = [{"kind":"power","value":1,"name":"마법 증폭","desc":"위력 %d → %d · %s"%[spell.power,spell.power+1,next_stage]}]
		for effect in ["Blast","Chain","Leech"]:
			if not has_trait(spell,"effect",effect): local_pool.append({"kind":"effect","value":effect,"name":effect,"desc":"%s 추가 · 위력 +1"%ko(effect)})
		for mod in ["focus","wide"]:
			if not has_trait(spell,"modifier",mod): local_pool.append({"kind":"modifier","value":mod,"name":"집중 룬" if mod=="focus" else "확장 룬","desc":"피해 +25% · 위력 +1" if mod=="focus" else "범위 +25% · 위력 +1"})
		for trigger in ["critical","kill"]:
			if not has_trait(spell,"trigger",trigger): local_pool.append({"kind":"trigger","value":trigger,"name":"치명 각인" if trigger=="critical" else "처형 각인","desc":"추가 폭발 · 위력 +1"})
		for option in local_pool:
			option["slot"] = slot
			pool.append(option)
	pool.append({"kind":"heal","value":25,"name":"응급 회복","desc":"체력 25 회복","slot":-1})
	pool.shuffle()
	choices = pool.slice(0,3+rank46(22))
	if rng.randf()<rank46(20)*0.05:
		choices[-1] = {"kind":"power","value":2,"name":"희귀 마력 증폭","desc":"위력 +2","slot":rng.randi_range(0,spells.size()-1)}
	if spells.size()<run_slot_cap and level >= spells.size()*3:
		var new_pool: Array = []
		for el in range(4):
			for shape in ["Bolt","Orbit","Field"]:
				new_pool.append({"kind":"unlock","value":el,"shape":shape,"name":ELEMENTS[el],"desc":"%s · %s · Lv.%d"%[ko(ELEMENTS[el]),ko(shape),1+rank46(23)],"slot":-1})
		new_pool.shuffle()
		choices[0] = new_pool[0]
		choices[1] = new_pool[1]

func has_trait(sp: Dictionary, key: String, value: String) -> bool:
	return value in sp.get(key+"s",[]) or sp.get(key,"")==value

func add_trait(sp: Dictionary,key: String,value: String):
	var values: Array = sp.get(key+"s",[]).duplicate()
	var old = sp.get(key,"")
	if old not in ["","None"] and not old in values: values.append(old)
	if not value in values: values.append(value)
	sp[key+"s"] = values
	sp[key] = value

func effect_label(sp: Dictionary) -> String:
	var labels: PackedStringArray = []
	for e in ["Blast","Chain","Leech"]:
		if has_trait(sp,"effect",e): labels.append(ko(e))
	return "효과 없음" if labels.is_empty() else "+".join(labels)

func preview_ultimate(c: Dictionary) -> int:
	var build = spells.duplicate(true)
	if c.kind == "unlock": build.append({"element":c.value,"power":1+rank46(23)})
	elif c.kind != "heal": build[int(c.slot)].power += int(c.value) if c.kind=="power" else 1
	else: return -1
	var before = available_ults(spells)
	var after = available_ults(build)
	var best = -1
	for i in after:
		if not i in before and (best<0 or ULT_RECIPES[i].size()>ULT_RECIPES[best].size()): best = i
	if best>=0: return best
	return -1

func select_upgrade(i):
	if state!="upgrade" or i<0 or i>=choices.size(): return
	var c = choices[i]
	var spell = spells[clampi(int(c.get("slot",0)),0,spells.size()-1)]
	match c.kind:
		"heal": heal(25.0)
		"unlock":
			spells.append({"shape":c.shape,"element":c.value,"effect":"None","power":1+rank46(23),"clock":0.0})
		"power": spell.power += int(c.value)
		"effect", "trigger", "modifier":
			add_trait(spell,c.kind,c.value)
			spell.power += 1
	choices.clear()
	state = "play"

func finish(won):
	if settled: return
	settled = true
	run_score = kills*10 + elite_kills*100 + bosses_killed*750 + rooms_cleared*150 + reaction_count*3 + loot_count*25
	earned_shards = int(run_score/100.0) + rooms_cleared*5
	earned_cores = bosses_killed + int(elite_kills/5.0)
	earned_shards = roundi(earned_shards*DIFF_REWARD[difficulty]*(1.0+0.04*rank46(19)))
	if won: earned_shards += 15*mini(3,echo_record.get("contracts",[]).size())
	var record = {"seconds":elapsed,"damage_taken":damage_taken,"ult_uses":ult_uses,"spells":spells.duplicate(true),"relics":relics.duplicate(),"contracts":contracts.duplicate(),"stage":stage+1,"level":level,"score":run_score,"won":won,"difficulty":difficulty,"id":int(meta.runs)+1,"defeated":false,"sources":echo_sources.duplicate(),"seed":rng.randi(),"reactions":reaction_count,"ultimate_version":2,"ultimates":ult_history.duplicate()}
	if won:
		for rec in meta.history:
			if int(rec.get("id",-1)) in echo_sources: rec["defeated"] = true
	if replay_id>=0:
		earned_shards = 0
		earned_cores = 0
		if won:
			for rec in meta.history:
				if int(rec.get("id",-1))==replay_id: rec["defeated"] = true
		save_meta()
		state = "win" if won else "dead"
		replay_id = -1
		return
	for u in ult_history:
		if not u in meta.used_ults: meta.used_ults.append(u)
	for sp in spells: meta.highest_spell = maxi(int(meta.highest_spell),int(sp.power))
	if won:
		meta.wins += 1
		if difficulty==2: meta.hard_wins += 1
		if hp/max_hp<=0.10: meta.low_hp_win = true
		var elements_used: Array = []
		for sp in spells:
			if not sp.element in elements_used: elements_used.append(sp.element)
		if elements_used.size()==4: meta.four_element_win = true
		if 14 in ult_history: meta.paradox_win = true
	meta.history.append(record)
	if meta.history.size()>30: meta.history.pop_front()
	meta.shards += earned_shards
	meta.cores += earned_cores
	meta.best = maxi(int(meta.best),run_score)
	meta.runs += 1
	save_meta()
	state = "win" if won else "dead"
	legacy = record
	var f = FileAccess.open(SAVE,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(legacy))

func label_at(p,t,size=20,c=Color.WHITE):
	if world_draw98:
		upright98(p)
		draw_target.draw_string(font,Vector2.ZERO,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
		transform83(Vector2.ZERO)
	else:
		draw_target.draw_string(font,p,t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func centered(y,t,size=28,c=Color.WHITE):
	var tw = font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	label_at(Vector2((W-tw)/2,y),t,size,c)

func fit_text(t: String, max_width: float, size: int) -> String:
	if font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x <= max_width:
		return t
	var ell = "…"
	var out = t
	while out.length() > 1 and font.get_string_size(out + ell,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > max_width:
		out = out.substr(0,out.length()-1)
	return out + ell

func label_fit(p: Vector2, t: String, width: float, size := 20, c := Color.WHITE):
	draw_target.draw_string(font,p,fit_text(t,width,size),HORIZONTAL_ALIGNMENT_LEFT,width,size,c)

func text_center_fit(p: Vector2, value: String, width: float, size: int, color: Color):
	var clipped = fit_text(value,width,size)
	var tw = font.get_string_size(clipped,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	if world_draw98:
		upright98(p)
		draw_target.draw_string(font,Vector2(-tw/2,0),clipped,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
		transform83(Vector2.ZERO)
	else:
		label_at(p-Vector2(tw/2,0),clipped,size,color)

func card_rect(i):
	if (state=="upgrade" and choices.size()>3) or (state=="service" and offer.size()>3): return Rect2(44+i*301,232,288,336)
	return Rect2(155+i*323,232,300,336)

func stone_block(r: Rect2, height: float, c: Color):
	draw_target.draw_texture_rect(SOFT81,Rect2(r.position+Vector2(-8,0),r.size+Vector2(24,18)),false,Color(0,0,0,0.62))
	var top93: Rect2 = Rect2(r.position-Vector2(0,height),r.size)
	var tile93: int = posmod(int(r.position.x/20.0)+int(r.position.y/20.0),8)
	draw_target.draw_texture_rect_region(FLOOR_ART,top93,Rect2(tile93*320,stage*320,320,320),Color.WHITE.lerp(c,0.26))
	draw_target.draw_texture_rect_region(WALL_ART,Rect2(Vector2(r.position.x,r.end.y-height),Vector2(r.size.x,height)),Rect2((tile93%4)*320,stage*496+248,320,248),Color(0.68,0.66,0.76))
	draw_target.draw_line(top93.position,top93.position+Vector2(top93.size.x,0),Color(0.72,0.70,0.75,0.30),1.0,true)

const DECOR42 = preload("res://art/decor42.png")

func torch_points93() -> Array[Vector2]:
	var points93: Array[Vector2] = []
	var columns := [300, 478, 822, 998] if is_intro_cellblock() else [180, 480, 800, 1100]
	for x93 in columns:
		var row93: int = 0
		while row93<11 and not floor_cell(floori((x93-100)/40.0),row93): row93 += 1
		points93.append(Vector2(x93, (169 if is_intro_cellblock() else 118) + row93 * 40))
	if is_intro_cellblock():
		for column in [5, 21]:
			points93.append(Vector2(120 + column * 40, 594))
	return points93

const HUD_FRAME_ART = preload("res://art/reboot100/combat-hud-frames.png")
const HUD_FRAME_REGIONS = [Rect2(203, 67, 427, 414), Rect2(878, 32, 486, 476), Rect2(70, 688, 696, 130), Rect2(897, 517, 457, 460)]
const CELLBLOCK_ENEMIES = preload("res://art/reboot100/cellblock-enemies.png")
const CELLBLOCK_ENEMY_CELLS = {"Skeleton": Vector2i(0, 0), "Knight": Vector2i(1, 0), "Hound": Vector2i(0, 1), "Tome": Vector2i(1, 1)}
const MAGE_POSES = preload("res://art/reboot100/mage-poses.png")
const CELLBLOCK_PROPS = preload("res://art/reboot100/cellblock-props.png")
const STORM_EFFECTS = preload("res://art/reboot100/storm-effects.png")
const CELLBLOCK_IRONWORK = preload("res://art/reboot100/cellblock-ironwork.png")
const CELLBLOCK_RAIL_REGION = Rect2(16, 166, 604, 298)
const CELLBLOCK_PIER_REGION = Rect2(784, 18, 314, 601)
const CELLBLOCK_ARCH_REGION = Rect2(40, 632, 552, 604)
const CELLBLOCK_PLINTH_REGION = Rect2(731, 775, 412, 370)
const CELLBLOCK_LANTERNS = [
	{"p": Vector2(446, 550), "crystal": true},
	{"p": Vector2(644, 548), "crystal": false},
	{"p": Vector2(978, 553), "crystal": true},
	{"p": Vector2(527, 196), "crystal": false},
]
const CELLBLOCK_WALLS = preload("res://art/reboot100/cellblock-walls.png")
const CELLBLOCK_PAVING = preload("res://art/reboot100/cellblock-paving.png")
const CELLBLOCK_WALL_NORMAL = preload("res://art/reboot100/cellblock-walls-normal.png")
const CELLBLOCK_FLOOR_NORMAL = preload("res://art/reboot100/cellblock-paving-normal.png")
const DUNGEON_LIGHT = preload("res://art/reboot100/light.png")
const DUNGEON_LIGHT_MASK = 2
const TORCH_COLORS = [Color("ffae68"), Color("a69aff"), Color("de5366"), Color("79cce0"), Color("b08ae3")]
var draw_target: Node2D = self
var dungeon_view: Node2D
var dungeon_world: Node2D
var cellblock_floor_material: CanvasTexture
var cellblock_wall_material: CanvasTexture
var dungeon_backdrop: Node2D
var dungeon_ground: Node2D
var dungeon_occluders: Node2D
var shadow_obstacles: Array = []
var torch_lights: Array[PointLight2D] = []
var lantern_lights: Array[PointLight2D] = []
var spell_lights: Array[PointLight2D] = []
var mage_light: PointLight2D
var storm_light: PointLight2D

func stone_surface(diffuse: Texture2D, normal: Texture2D, shine: float) -> CanvasTexture:
	var surface := CanvasTexture.new()
	surface.diffuse_texture = diffuse
	surface.normal_texture = normal
	surface.specular_color = Color(0.67, 0.61, 0.76)
	surface.specular_shininess = shine
	return surface

func setup_dungeon_lighting():
	cellblock_floor_material = stone_surface(CELLBLOCK_PAVING, CELLBLOCK_FLOOR_NORMAL, 0.18)
	cellblock_wall_material = stone_surface(CELLBLOCK_WALLS, CELLBLOCK_WALL_NORMAL, 0.10)
	dungeon_backdrop = Node2D.new()
	dungeon_backdrop.z_index = -2
	dungeon_backdrop.draw.connect(draw_dungeon_backdrop)
	add_child(dungeon_backdrop)
	dungeon_view = Node2D.new()
	add_child(dungeon_view)
	dungeon_ground = Node2D.new()
	dungeon_ground.z_index = -1
	dungeon_ground.light_mask = DUNGEON_LIGHT_MASK
	dungeon_ground.draw.connect(draw_dungeon_floor.bind(dungeon_ground, true))
	dungeon_view.add_child(dungeon_ground)
	dungeon_world = Node2D.new()
	dungeon_world.z_index = -1
	dungeon_world.light_mask = DUNGEON_LIGHT_MASK
	dungeon_world.draw.connect(draw_dungeon_world)
	dungeon_view.add_child(dungeon_world)
	dungeon_occluders = Node2D.new()
	dungeon_view.add_child(dungeon_occluders)
	for i in range(4):
		torch_lights.append(make_dungeon_light(360.0, true))
		spell_lights.append(make_dungeon_light(144.0, false))
	for i in range(2):
		torch_lights.append(make_dungeon_light(305.0, true))
	for lantern in CELLBLOCK_LANTERNS:
		var light := make_dungeon_light(150.0 if lantern.crystal else 118.0, false)
		light.color = Color("9774ff") if lantern.crystal else Color("ffa264")
		lantern_lights.append(light)
	mage_light = make_dungeon_light(240.0, true)
	mage_light.color = Color("ba98ff")
	storm_light = make_dungeon_light(380.0, true)
	storm_light.color = Color("a568ff")
	update_dungeon_lighting()

func draw_dungeon_backdrop():
	dungeon_backdrop.draw_rect(Rect2(0, 0, W, H), Color("101018"))
	dungeon_backdrop.draw_texture_rect(SOFT81, Rect2(-170, 250, 1620, 840), false, Color("473b68", 0.56))
	if stage == 0 and room == 0:
		dungeon_backdrop.draw_texture_rect(SOFT81, Rect2(-290, 434, 970, 480), false, Color("624c9b", 0.41))
		dungeon_backdrop.draw_texture_rect(SOFT81, Rect2(830, 280, 840, 620), false, Color("514581", 0.36))

func make_dungeon_light(diameter: float, casts_shadow: bool) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = DUNGEON_LIGHT
	light.height = 32.0 if casts_shadow else 13.0
	light.texture_scale = diameter / DUNGEON_LIGHT.get_width()
	light.range_item_cull_mask = DUNGEON_LIGHT_MASK
	light.range_z_min = -1
	light.range_z_max = -1
	light.shadow_enabled = casts_shadow
	light.shadow_item_cull_mask = DUNGEON_LIGHT_MASK
	light.shadow_filter = Light2D.SHADOW_FILTER_PCF5
	dungeon_view.add_child(light)
	return light

func dungeon_camera_offset() -> Vector2:
	var offset := Vector2(-camera83, -camera_y85)
	if options84.shake and state == "play" and impact_pulse > 0.0:
		offset += Vector2(sin(anim_time * 91.0), cos(anim_time * 73.0)) * impact_pulse * 3.5
	return offset

func project_ground(point: Vector2) -> Vector2:
	return ISO_SCREEN98 + basis98().basis_xform(point + dungeon_camera_offset() - ISO_CENTER98)

func update_dungeon_lighting():
	var show_ground: bool = state not in ["worldmap86", "settings84", "lore", "story", "reforge_slot", "reforge_element", "reforge_shape", "grimoire", "title", "meta", "loadout", "difficulty", "archive", "dead", "win"]
	dungeon_backdrop.visible = show_ground
	var zoom := 1.56
	var frame_anchor := Vector2(640, 374)
	dungeon_view.scale = Vector2.ONE * zoom
	dungeon_view.position = frame_anchor * (1.0 - zoom) + Vector2(-32, 64) if is_intro_cellblock() else frame_anchor * (1.0 - zoom) + Vector2(0, 36)
	dungeon_ground.visible = show_ground
	dungeon_world.visible = show_ground
	if show_ground:
		dungeon_backdrop.queue_redraw()
		dungeon_ground.queue_redraw()
		dungeon_world.queue_redraw()
	var enabled: bool = show_ground and options84.glow
	dungeon_occluders.visible = enabled
	mage_light.enabled = enabled
	for light in lantern_lights:
		light.enabled = false
	storm_light.enabled = false
	for light in torch_lights:
		light.enabled = false
	for i in range(spell_lights.size()):
		spell_lights[i].enabled = enabled and i < shots.size()
	if not enabled:
		return
	if shadow_obstacles != obstacles:
		for child in dungeon_occluders.get_children():
			dungeon_occluders.remove_child(child)
			child.queue_free()
		for rect: Rect2 in obstacles:
			var shadow := LightOccluder2D.new()
			var outline := OccluderPolygon2D.new()
			outline.polygon = PackedVector2Array([
				Vector2.ZERO, basis98().basis_xform(Vector2(rect.size.x, 0)),
				basis98().basis_xform(rect.size), basis98().basis_xform(Vector2(0, rect.size.y)),
			])
			shadow.occluder = outline
			shadow.occluder_light_mask = DUNGEON_LIGHT_MASK
			shadow.position = basis98().basis_xform(rect.position)
			dungeon_occluders.add_child(shadow)
		shadow_obstacles = obstacles.duplicate()
	dungeon_occluders.position = project_ground(Vector2.ZERO)
	mage_light.position = project_ground(player)
	mage_light.energy = 0.82 if stage == 0 else 0.58
	if is_intro_cellblock():
		for i in range(CELLBLOCK_LANTERNS.size()):
			var lantern: Dictionary = CELLBLOCK_LANTERNS[i]
			var light := lantern_lights[i]
			light.enabled = true
			light.position = project_ground(lantern.p) - Vector2(0, 31 if lantern.crystal else 27)
			light.energy = (0.56 if lantern.crystal else 0.52) + 0.08 * sin(anim_time * (3.0 if lantern.crystal else 8.0) + i * 1.9)
	var torches := torch_points93()
	for i in range(torches.size()):
		var torch := torch_lights[i]
		torch.enabled = true
		torch.position = project_ground(torches[i]) - Vector2(0, 63 if stage == 0 and room == 0 else 22)
		torch.color = TORCH_COLORS[stage]
		torch.energy = (1.52 if stage == 0 else 1.16) + 0.12 * sin(anim_time * 8.0 + i * 2.0)
	for i in range(mini(shots.size(), spell_lights.size())):
		var light := spell_lights[i]
		light.position = project_ground(shots[i].p)
		light.color = Color("a876ff") if int(shots[i].get("element", 0)) == 2 and not shots[i].hostile else shots[i].color
		light.energy = 0.44

	for i in range(spell_visuals.size() - 1, -1, -1):
		var visual: Dictionary = spell_visuals[i]
		if visual.kind != "field" or visual.element != 2:
			continue
		var phase := 1.0 - float(visual.life) / float(visual.duration)
		storm_light.enabled = true
		storm_light.position = project_ground(visual.p) - Vector2(0, 15)
		var surge := exp(-pow((phase - 0.50) / 0.11, 2.0))
		storm_light.energy = (1.5 + surge * 1.30) * storm_envelope(phase)
		if not cast_fx.is_empty() and cast_fx[-1].element == 2:
			mage_light.energy += float(cast_fx[-1].life) * 2.0
		break

func draw_dungeon_floor(target: Node2D, projected: bool):
	if projected:
		target.draw_set_transform_matrix(Transform2D(ISO_X98, ISO_Y98, project_ground(Vector2.ZERO)))
	var f = FLOOR[stage]
	var ambient := Color(0.76, 0.78, 0.89) if projected and options84.glow else Color.WHITE
	for y in range(12):
		for x in range(27):
			if not floor_cell(x,y): continue
			var r = Rect2(100+x*40,150+y*40,40,40)
			var c = tiles[y*27+x] if tiles.size()==324 else f
			if stage == 0:
				var damp := 0.5 + 0.5 * sin(x * 0.63 + cos(y * 0.84) * 1.6)
				c = c.lerp(Color("212338"), damp * 0.58)
			if stage == 1 and x in [12,13,14]: c = c.lerp(Color("65435a"),0.6)
			if stage == 2 and (x+y)%2==0: c = c.darkened(0.12)
			if stage == 3 and (x%6==0 or y%5==0): c = c.lerp(Color("4c7770"),0.35)
			if stage == 4 and abs(x-13)+abs(y-5)<5: c = c.lerp(Color("79649b"),0.35)
			if stage == 0 and room == 0:
				var sample_size := CELLBLOCK_PAVING.get_size() / 5.0
				var sample_origin := Vector2(posmod(x, 5), posmod(y, 5)) * sample_size
				target.draw_texture_rect_region(cellblock_floor_material, r, Rect2(sample_origin, sample_size), ambient * Color.WHITE.lerp(c, 0.10), false, false)
			else:
				target.draw_texture_rect_region(FLOOR_ART,r,Rect2(((x*13+y*7+layout_id*3)%8)*320,stage*320,320,320),ambient * Color.WHITE.lerp(c,0.14+0.10*float((x*17+y*11)%7)/6.0))
			if stage == 1 and x in [12,13,14]: target.draw_rect(r,Color(0.45,0.13,0.22,0.22))

func draw_dungeon():
	var torches93: Array[Vector2] = torch_points93()
	var masonry_tint := Color(0.76, 0.78, 0.89) if options84.glow and world_draw98 else Color.WHITE
	# Background already drawn in screen coordinates.
	
	if not world_draw98:
		draw_dungeon_floor(self, false)
	if world_draw98 and is_intro_cellblock():
		var inlay := Color("897689", 0.35)
		draw_target.draw_arc(CELLBLOCK_CAGE, 44, 0, TAU, 48, inlay, 1.5, true)
		draw_target.draw_arc(CELLBLOCK_CAGE, 50, 0, TAU, 48, inlay.darkened(0.2), 1.0, true)
		for marker in range(8):
			var ray := Vector2.from_angle(marker * TAU / 8.0 + PI * 0.125)
			draw_target.draw_line(CELLBLOCK_CAGE + ray * 39, CELLBLOCK_CAGE + ray * 55, inlay, 1.5, true)
	# Ambient occlusion on the walkable side of exposed masonry.
	for y in range(12):
		for x in range(27):
			if not floor_cell(x,y): continue
			var p: Vector2 = Vector2(100+x*40,150+y*40)
			if not floor_cell(x,y-1) and not north_gate_cell(x,y):
				for j in range(5):
					draw_target.draw_rect(Rect2(p+Vector2(0,j*6),Vector2(40,6)),Color(0.02,0.015,0.03,0.30*(1.0-float(j)/5.0)))
			if not floor_cell(x-1,y):
				for j in range(4): draw_target.draw_rect(Rect2(p+Vector2(j*5,0),Vector2(5,40)),Color(0,0,0,0.23*(1.0-float(j)/4.0)))
			if not floor_cell(x+1,y):
				for j in range(4): draw_target.draw_rect(Rect2(p+Vector2(35-j*5,0),Vector2(5,40)),Color(0,0,0,0.23*(1.0-float(j)/4.0)))
	# Small debris placed only on valid floor, outside the center gimmick and traversal lanes.
	for i96 in range(4):
		var q96: Vector2 = Vector2(155+(i96*239+layout_id*37)%960,195+(i96*101+stage*29)%350)
		if not on_floor(q96,18) or q96.distance_to(Vector2(640,390))<115.0: continue
		var tex96: Texture2D = PROPS96[["rubble","lectern","altar","crystal","crystal"][stage]]
		var sz96: Vector2 = tex96.get_size()*minf(30.0/float(tex96.get_width()),24.0/float(tex96.get_height()))
		upright98(q96)
		draw_target.draw_texture_rect(tex96,Rect2(Vector2(-sz96.x/2,-sz96.y),sz96),false,Color(0.72,0.72,0.80,0.75))
		transform83(Vector2.ZERO)
	if stage>=2 and not echo_record.get("spells",[]).is_empty():
		var ec = COLORS[clampi(int(echo_record.spells[0].element),0,3)]
		for i in range(8):
			var q = Vector2(250+i*110,390+sin(i*2.0)*120)
			if on_floor(q,18): draw_target.draw_texture_rect(GLOW_ART,Rect2(q-Vector2(70,70),Vector2(140,140)),false,Color(ec,0.28))
	for i in range(18):
		var q = Vector2(110 + fmod(i*119.0 + anim_time*(6.0 + float(i%5)),1080.0), 170 + fmod(i*77.0 + anim_time*(4.0 + float(i%4))*0.6, 450.0))
		if on_floor(q,12):
			draw_target.draw_circle(q,1.5+float(i%3)*0.5,Color(0.8,0.84,1.0,0.05))
			if i%8==0: draw_target.draw_texture_rect(GLOW_ART,Rect2(q-Vector2(14,14),Vector2(28,28)),false,Color("c3b4ff",0.03))
	var w = WALL[stage]
	# Rear masonry is rendered before actors. Foreground walls join the depth queue.
	for y in range(12):
		for x in range(27):
			if not floor_cell(x,y): continue
			var p: Vector2 = Vector2(100+x*40,150+y*40)
			if not floor_cell(x,y-1) and not north_gate_cell(x,y):
				wall97(p,0,x,masonry_tint,1.0)
				if stage == 0 and room == 0 and x % 6 == 4:
					draw_cellblock_banner(p + Vector2(20, 1))
			if not floor_cell(x-1,y):
				wall97(p,1,y,masonry_tint,wall_alpha97(p+Vector2(0,20)))

	# Broken paving, inlaid channels and scattered stone fragments.
	for i in range(12):
		var p = Vector2(112+(i*137+layout_id*67)%1056,162+(i*83+stage*39)%456)
		if on_floor(p,8):
			draw_target.draw_line(p,p+Vector2(5,2),Color(0.07,0.06,0.09,0.5),2)
			draw_target.draw_rect(Rect2(p+Vector2(1,-2),Vector2(4,2)),Color(w,0.55))
	if stage >= 2 and on_floor(Vector2(640,390),155):
		draw_target.draw_arc(Vector2(640,390),155,0,TAU,80,Color(0.55,0.32,0.48,0.22),1.5,true)
	for p in torches93:
		var x: float = p.x
		var glow: Color = TORCH_COLORS[stage]
		var flicker: float = 0.82+0.12*sin(anim_time*8.0+x)+0.06*sin(anim_time*19.0+x*0.3)
		draw_target.draw_texture_rect(SOFT81,Rect2(p-Vector2(155,65),Vector2(310,260)),false,Color(glow,0.30*flicker))
		draw_target.draw_texture_rect(GLOW_ART,Rect2(p-Vector2(52,44),Vector2(104,104)),false,Color(glow,0.48*flicker))
		draw_target.draw_texture_rect(SOFT81,Rect2(p-Vector2(27,-17),Vector2(54,17)),false,Color(0,0,0,0.65))
		upright98(p)
		if stage == 0 and room == 0:
			draw_atlas_cell(CELLBLOCK_PROPS, Vector2i.ZERO, Rect2(-33, -79, 66, 79))
		else:
			draw_target.draw_texture_rect(BRAZIER95,Rect2(-22,-43,44,57),false,Color.WHITE.lerp(glow,0.12))
		transform83(Vector2.ZERO)
		for j in range([2,4,6][int(options84.particles)]):
			var ember_phase: float = fmod(anim_time*(0.75+float(j)*0.12)+float(j)*0.27,1.0)
			var q: Vector2 = p+Vector2(sin(ember_phase*6.0+j)*7.0,-ember_phase*36.0)
			draw_target.draw_circle(q,1.5*(1.0-ember_phase),Color(glow.lightened(0.35),(1.0-ember_phase)*0.75))
	for i in range(services.size()):
		if services[i] != "": draw_shrine(door_pos(i+3),services[i])
	for d in doors:
		var p = door_pos(d)+Vector2(0,4)
		draw_portal(p,Color("d7ad61") if d==1 else (Color("bc93e7") if d==2 else Color("70c9b4")),"II" if d==1 else ("↑" if d==2 else "I"),room_clear and not collecting)

func draw_atlas_cell(texture: Texture2D, cell: Vector2i, destination: Rect2, tint: Color = Color.WHITE):
	var cell_size := texture.get_size() * 0.5
	draw_target.draw_texture_rect_region(texture, destination, Rect2(Vector2(cell) * cell_size, cell_size), tint)

func draw_cellblock_banner(foot: Vector2):
	upright98(foot)
	draw_atlas_cell(CELLBLOCK_PROPS, Vector2i(1, 0), Rect2(-38, -129, 76, 103))
	transform83(Vector2.ZERO)

func wall_alpha97(foot: Vector2) -> float:
	var wall_screen98: Vector2 = project98(foot)
	var player_screen98: Vector2 = project98(player)
	if player_screen98.y<=wall_screen98.y+12.0 and player_screen98.y>=wall_screen98.y-145.0 and absf(player_screen98.x-wall_screen98.x)<65.0: return 0.24
	for e in enemies:
		var q: Vector2 = project98(e.p)
		if q.y<=wall_screen98.y+8.0 and q.y>=wall_screen98.y-138.0 and absf(q.x-wall_screen98.x)<42.0: return 0.48
	return 1.0

func draw_foreground_masonry(foot: Vector2, side: int, index: int):
	var opacity := wall_alpha97(foot + Vector2(20, 0))
	var stone: Color = Color.WHITE.lerp(WALL[stage], 0.22)
	if stage == 0 and room == 0:
		var axis := Vector2(40, 0) if side == 3 else Vector2(0, 40)
		var a := project98(foot)
		var b := project98(foot + axis)
		var first := float(posmod(index, 4)) * 0.25
		var points := PackedVector2Array([a, b])
		var uv := PackedVector2Array([Vector2(960, 0), Vector2(1280, 0)])
		var colors := PackedColorArray([Color("4d465c"), Color("4d465c")])
		for sample in range(8, -1, -1):
			var weight := float(sample) / 8.0
			var curve := pow(maxf(0.0, sin((first + weight * 0.25) * PI)), 0.65)
			var height := 90.0 - 46.0 * curve
			points.append(a.lerp(b, weight) + Vector2(0, height))
			uv.append(Vector2(960 + weight * 320, height / 90.0 * 496.0))
			colors.append(Color("252030"))
		for i in range(uv.size()):
			uv[i] /= WALL_ART.get_size()
		draw_target.draw_set_transform(Vector2.ZERO)
		draw_target.draw_polygon(points, colors, uv, WALL_ART)
		wall97(foot, side, index, stone, opacity)
		draw_target.draw_set_transform(Vector2.ZERO)
		var third := CELLBLOCK_RAIL_REGION.size.x / 3.0
		var rail_region := Rect2(CELLBLOCK_RAIL_REGION.position + Vector2(posmod(index, 3) * third, 0), Vector2(third, CELLBLOCK_RAIL_REGION.size.y))
		draw_ironwork_face(a - Vector2(0, 36), b - Vector2(0, 36), 34.0, rail_region, Color(0.77, 0.74, 0.81, opacity))
		transform83(Vector2.ZERO)
		return
	wall97(foot, side, index, stone, opacity)

func draw_ironwork_face(a: Vector2, b: Vector2, height: float, region: Rect2, tint: Color):
	var top := Vector2(0, height)
	var uv := PackedVector2Array([
		Vector2(region.position.x, region.end.y), region.end,
		Vector2(region.end.x, region.position.y), region.position,
	])
	for i in range(uv.size()):
		uv[i] /= CELLBLOCK_IRONWORK.get_size()
	draw_target.draw_polygon(PackedVector2Array([a, b, b - top, a - top]), PackedColorArray([tint]), uv, CELLBLOCK_IRONWORK)

func cellblock_arch_fits(foot: Vector2, side: int, index: int) -> bool:
	var cell := Vector2i((foot - ARENA.position) / 40.0)
	var axis := Vector2i.RIGHT if side == 0 else Vector2i.DOWN
	var outside := Vector2i.UP if side == 0 else Vector2i.LEFT
	var first := cell - posmod(index, 4) * axis
	for step in range(4):
		var bay := first + step * axis
		if not floor_cell(bay.x, bay.y) or floor_cell(bay.x + outside.x, bay.y + outside.y):
			return false
		if side == 0 and north_gate_cell(bay.x, bay.y):
			return false
	return true

func wall97(p: Vector2, side: int, index: int, tint: Color, opacity: float, pier: bool = false):
	var h: float = 66.0 if pier else (138.0 if side==0 or side==1 else 38.0)
	var span: float = 24.0 if pier else 40.0
	var axis: Vector2 = Vector2(span,0) if side==0 or side==3 else Vector2(0,span)
	var a: Vector2 = project98(p)
	var b: Vector2 = project98(p+axis)
	var top_a: Vector2 = a-Vector2(0,h)
	var top_b: Vector2 = b-Vector2(0,h)
	var module100: int = 1 if stage==0 and posmod(floori(float(index)/3.0),3)==1 else 0
	var src: Rect2 = Rect2(module100*320+posmod(index,3)*320.0/3.0,stage*496,320.0/3.0,496) if side in [0,1] else Rect2(960,stage*496,320,496)
	var uv: PackedVector2Array = PackedVector2Array([Vector2(src.position.x,src.end.y),src.end,Vector2(src.end.x,src.position.y),src.position])
	for k in range(uv.size()): uv[k] /= WALL_ART.get_size()
	var c: Color = Color(tint,opacity)
	if side==1 or side==2: c = c.darkened(0.24)
	draw_target.draw_set_transform(Vector2.ZERO)
	var face_texture: Texture2D = WALL_ART
	var face_uv := uv
	if stage == 0 and room == 0 and side < 2 and not pier:
		face_texture = cellblock_wall_material
		var arch := posmod(floori(index / 4.0), 2) == 1 and cellblock_arch_fits(p, side, index)
		var u := (0.5 if arch else 0.0) + posmod(index, 4) * 0.125
		var lo := u + (0.0007 if index % 4 == 0 else 0.0)
		var hi := u + 0.125 - (0.0007 if index % 4 == 3 else 0.0)
		face_uv = PackedVector2Array([Vector2(lo, 1), Vector2(hi, 1), Vector2(hi, 0), Vector2(lo, 0)])
	draw_target.draw_polygon(PackedVector2Array([a,b,top_b,top_a]),PackedColorArray([c]),face_uv,face_texture)
	var outward: Vector2 = [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN][side]
	var cap: Vector2 = basis98().basis_xform(-outward*24.0 if pier else outward*12.0)
	draw_target.draw_polygon(PackedVector2Array([top_a,top_b,top_b+cap,top_a+cap]),PackedColorArray([Color(tint.lightened(0.20),opacity)]),uv,WALL_ART)
	draw_target.draw_line(top_a,top_b,Color(0.75,0.70,0.79,0.44*opacity),1.2,true)
	transform83(Vector2.ZERO)

func take_damage(amount: float, element: int = -1):
	if amount>=1.0 and rng.randf()<minf(0.35,0.02*rank46(14)): return
	var actual = amount*DIFF_HIT[difficulty]*maxf(0.35,100.0/(100.0+armor))*(1.25 if perk(27) else 1.0)*(1.5 if perk(31) and stage==4 and room == LAST_ZONE83 else 1.0)
	var absorbed = minf(shield_hp,actual)
	shield_hp -= absorbed
	actual -= absorbed
	hp -= actual
	damage_taken += actual
	if actual>0.0:
		var duration = 1.5*(1.0-0.06*rank46(15))
		if element==0: status_burn = duration
		if element==1: status_slow = duration
		if element==3: status_poison = duration
	hit_flash = 0.09

func draw_actor(pos: Vector2, kind: String, scale_factor: float, flip: bool, flash: bool, elite: bool = false, pose: Vector2 = Vector2.ZERO):
	draw_target.draw_texture_rect(SOFT81,Rect2(pos+Vector2(-19,-7)*scale_factor,Vector2(38,17)*scale_factor),false,Color(0,0,0,0.75))
	draw_target.draw_texture_rect(SOFT81,Rect2(pos+Vector2(-8,-4)*scale_factor,Vector2(16,8)*scale_factor),false,Color(0,0,0,0.65))
	var mage := kind == "mage"
	var stride: bool = mage and moving and state == "play"
	var phase: float = walk_time * 14.0 if stride else anim_time * (2.5 if mage else 8.0) + pos.x * 0.025
	var bounce := -absf(sin(phase)) * (3.0 if stride else (0.7 if mage else 1.8))
	var stretch := sin(phase) * (0.045 if stride else 0.018)
	var lean := pose.x + ((-0.075 if flip else 0.075) if stride else 0.0)
	var screen_anchor := project98(pos) + Vector2(pose.y, 0)
	draw_target.draw_set_transform(screen_anchor, lean, Vector2(-1 if flip else 1, 1))
	var size_px := Vector2(40 * (1.0 - stretch), 45 * (1.0 + stretch)) * scale_factor
	var texture91: Texture2D = ACTOR93.get(kind, ACTOR93["Boss"])
	var frame93 := posmod(floori(phase * 1.27), 8)
	var tint91: Color = Color(1.45,1.25,1.25) if flash else Color.WHITE
	if elite and not flash: tint91 = Color("f6dfbc")
	if kind=="Mirror" and not echo_record.get("spells",[]).is_empty() and not flash:
		tint91 = Color.WHITE.lerp(COLORS[clampi(int(echo_record.spells[0].element),0,3)],0.25)
	if mage:
		var cell := Vector2i.ZERO
		if state == "play" and not cast_fx.is_empty() and not room_clear:
			cell = Vector2i.ONE
		elif stride:
			cell = Vector2i(1, 0) if sin(phase) >= 0.0 else Vector2i(0, 1)
		var mage_size := Vector2(99, 104) * (scale_factor / 1.75)
		draw_atlas_cell(MAGE_POSES, cell, Rect2(Vector2(-mage_size.x * 0.5, -mage_size.y + 7.0 + bounce), mage_size), tint91)
	elif CELLBLOCK_ENEMY_CELLS.has(kind):
		var sprite_size := Vector2(53, 55) * scale_factor
		var hover := sin(anim_time * 5.0 + pos.x) * 4.5 - 8.0 if kind == "Tome" else 0.0
		var direction := 1.0 if flip else -1.0
		draw_target.draw_set_transform(screen_anchor, lean, Vector2(direction, 1))
		draw_atlas_cell(CELLBLOCK_ENEMIES, CELLBLOCK_ENEMY_CELLS[kind], Rect2(Vector2(-sprite_size.x * 0.5, -sprite_size.y + 4.0 + bounce + hover), sprite_size), tint91)
	else:
		draw_target.draw_texture_rect_region(texture91,Rect2(Vector2(-size_px.x/2,-size_px.y+2+bounce),size_px),Rect2(frame93*256,0,256,288),tint91)
	transform83(Vector2.ZERO)

func draw_cast_focus(visual: Dictionary, left: bool, pose: Vector2):
	var strength := clampf(float(visual.life) / 0.30, 0.0, 1.0)
	var staff := Vector2(-42 if left else 42, -85).rotated(pose.x) + Vector2(pose.y, 0)
	var tint: Color = Color("b477ff") if visual.element == 2 else COLORS[visual.element]
	upright98(player)
	draw_target.draw_texture_rect(GLOW_ART, Rect2(staff - Vector2(21, 21), Vector2(42, 42)), false, Color(tint, strength * 0.76))
	draw_target.draw_circle(staff, 2.0 + strength * 2.5, Color(tint.lightened(0.67), strength), true, -1.0, true)
	if visual.shape == "Field" and visual.element == 2:
		var destination := project98(visual.target) - project98(player) - Vector2(0, 19)
		var path := PackedVector2Array()
		for i in range(15):
			var t := float(i) / 14.0
			path.append(staff.lerp(destination, t) + Vector2(0, sin(t * TAU * 1.3 + anim_time * 23.0) * sin(t * PI) * 11.0))
		draw_target.draw_polyline(path, Color(tint, strength * 0.35), 6.0, true)
		draw_target.draw_polyline(path, Color(tint.lightened(0.6), strength * 0.68), 1.2, true)
	transform83(Vector2.ZERO)

func draw_prop96(key: String, foot: Vector2, width: float, height: float, tint: Color = Color.WHITE):
	var tex96: Texture2D = PROPS96[key]
	var scale96: float = minf(width/float(tex96.get_width()),height/float(tex96.get_height()))
	var size96: Vector2 = tex96.get_size()*scale96
	draw_target.draw_texture_rect(SOFT81,Rect2(foot-Vector2(width*0.58,12),Vector2(width*1.16,25)),false,Color(0,0,0,0.72))
	upright98(foot)
	draw_target.draw_texture_rect(tex96,Rect2(Vector2(-size96.x*0.5,-size96.y),size96),false,tint)
	transform83(Vector2.ZERO)

func draw_obstacle(o: Rect2):
	var variants96: Array = [["cage","rubble","banner"],["bookcase","lectern"],["altar","statue"],["alchemy","generator"],["mirror","crystal"]][stage]
	var idx96: int = posmod(int(o.position.x/19.0)+int(o.position.y/23.0),variants96.size())
	var foot96: Vector2 = Vector2(o.get_center().x,o.end.y)
	var art: String = variants96[idx96]
	if is_intro_cellblock():
		for landmark in CELLBLOCK_PROPS_LAYOUT:
			if landmark.footprint == o:
				art = landmark.art
				break
	draw_prop96(art, foot96, o.size.x + 28.0, o.size.y + 66.0, Color.WHITE.lerp(WALL[stage], 0.12))

func draw_dungeon_world():
	var layers: Array = []
	draw_target = dungeon_world
	draw_offset83 = dungeon_camera_offset()
	world_draw98 = true
	transform83(Vector2.ZERO)
	draw_dungeon()
	if replay_id<0:
		draw_connections83(layers)
		draw_gimmick83()
	draw_biome82()
	if gate_active:
		var fade = clampf(gate_fx/0.46,0.0,1.0)
		draw_target.draw_rect(Rect2(0,0,W,H), Color(0.05,0.07,0.11, 0.18 + fade*0.20))
		for i in range(3):
			draw_target.draw_arc(gate_origin, 26 + fade*80 + i*18, 0, TAU, 48, Color("9fe8ff", 0.34 - i*0.08), 2, true)
		for i in range(7):
			var a = anim_time*5.0 + i*TAU/7.0
			var p = gate_origin + Vector2.from_angle(a) * (24 + fade*42 + i*2)
			draw_target.draw_rect(Rect2(p, Vector2(3,3)), Color("dff6ff",0.75))
	if levelup_fx > 0.0:
		var t = 1.0 - levelup_fx
		for i in range(4):
			draw_target.draw_arc(player, 24 + t*170 + i*16, 0, TAU, 64, Color("f2d489", (0.55 - i*0.1) * levelup_fx), 2, true)
		draw_target.draw_rect(Rect2(player + Vector2(-18,-120), Vector2(36,160)), Color(0.98,0.88,0.56,0.12*levelup_fx))
		var msg = "레벨 상승!"
		var tw = font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
		label_at(player + Vector2(-tw/2,-86), msg, 20, Color(1.0,0.92,0.72, levelup_fx))
	for i in range(6 if options84.fog else 0):
		var fog_y = 188 + i*62 + sin(anim_time*0.5 + i)*7.0
		draw_target.draw_texture_rect(GLOW_ART,Rect2(116,fog_y-38,1048,105),false,Color(0.72,0.76,0.95,0.035))
	for g in gems:
		var q: Vector2 = g.p
		var tint = Color("78f2ca") if g.tier==0 else (Color("c68cff") if g.tier==2 else Color("ffcf6b"))
		var size = 6.0 if g.tier==0 else (12.0 if g.tier==2 else 16.0)
		if g.kind=="loot": tint = Color("ffd17c")
		if collecting:
			var tail = (q-player).normalized()*minf(55.0,g.speed*0.035)
			draw_target.draw_line(q+tail,q,Color(tint,0.3),size*0.8,true)
		draw_target.draw_circle(q,size*1.6,Color(tint,0.12))
		if g.kind=="loot":
			draw_target.draw_rect(Rect2(q-Vector2(10,8),Vector2(20,16)),Color("62402c"))
			draw_target.draw_rect(Rect2(q-Vector2(10,8),Vector2(20,6)),Color("d9a251"))
			draw_target.draw_rect(Rect2(q-Vector2(2,2),Vector2(4,5)),Color("fff0b5"))
		else:
			draw_target.draw_colored_polygon(PackedVector2Array([q+Vector2(0,-size),q+Vector2(size*0.65,0),q+Vector2(0,size),q+Vector2(-size*0.65,0)]),tint.darkened(0.25))
			draw_target.draw_colored_polygon(PackedVector2Array([q+Vector2(0,-size),q+Vector2(0,size*0.3),q+Vector2(-size*0.65,0)]),tint.lightened(0.4))
			draw_target.draw_line(q+Vector2(0,-size),q+Vector2(0,size*0.3),Color.WHITE,1)
	for a in afterimages:
		var alpha = clampf(a.life/0.32,0.0,1.0)
		upright98(a.p.round(),0,Vector2(-1 if a.flip else 1,1))
		var trail_cell := Vector2i(1, 0) if int(a.frame) < 4 else Vector2i(0, 1)
		draw_atlas_cell(MAGE_POSES, trail_cell, Rect2(-49.5, -97, 99, 104), Color(0.72, 0.55, 1.0, 0.24 * alpha))
		transform83(Vector2.ZERO)
		if alpha > 0.1:
			draw_target.draw_arc(a.p+Vector2(0,8), 14 + (1.0-alpha)*10.0, 0, TAU, 24, Color("b68dff",0.18*alpha), 1, true)
	for e in enemies:
		var q: Vector2 = e.p
		var radius: float = float(e.r)
		draw_target.draw_texture_rect(SOFT81,Rect2(q-Vector2(radius*1.8,radius*0.55),Vector2(radius*3.6,radius*1.4)),false,Color(0,0,0,0.42))
	layers.append({"y":depth98(player),"kind":"player"})
	for e in enemies: layers.append({"y":depth98(e.p),"kind":"enemy","data":e})
	for o in obstacles: layers.append({"y":depth98(Vector2(o.get_center().x,o.end.y)),"kind":"obstacle","data":o})
	for wy97 in range(12):
		for wx97 in range(27):
			if floor_cell(wx97,wy97) and not floor_cell(wx97,wy97+1):
				var wp97: Vector2 = Vector2(100+wx97*40,190+wy97*40)
				layers.append({"y":depth98(wp97+Vector2(20,0)),"kind":"wall97","data":wp97,"index":wx97,"side":3})
				if stage == 0 and wx97 % 6 == 2:
					var pier := wp97 + Vector2(20, 8)
					layers.append({"y": depth98(pier), "kind": "pier", "data": pier})
			if floor_cell(wx97,wy97) and not floor_cell(wx97+1,wy97):
				var ep98: Vector2 = Vector2(140+wx97*40,150+wy97*40)
				layers.append({"y":depth98(ep98+Vector2(0,20)),"kind":"wall97","data":ep98,"index":wy97,"side":2})
	if is_intro_cellblock():
		for lantern in CELLBLOCK_LANTERNS:
			layers.append({"y": depth98(lantern.p), "kind": "cellblock_prop", "data": lantern.p, "crystal": lantern.crystal})
	layers.sort_custom(func(a,b): return a.y < b.y)
	for item in layers:
		if item.kind == "player":
			draw_target.draw_texture_rect(SOFT81,Rect2(player-Vector2(43,21),Vector2(86,42)),false,Color("b895ff",0.23))
			if options84.glow:
				transform83(player)
				draw_target.draw_arc(Vector2.ZERO,29,0,TAU,48,Color(0.68,0.43,1.0,0.48),1.4,true)
				draw_target.draw_arc(Vector2.ZERO,34,0,TAU,48,Color(0.68,0.43,1.0,0.20),1.0,true)
				for rune95 in range(8):
					var angle95: float = float(rune95)*TAU/8.0+anim_time*0.15
					var dir95: Vector2 = Vector2.from_angle(angle95)
					draw_target.draw_line(dir95*29.0,dir95*34.0,Color(0.77,0.57,1.0,0.55),1.2,true)
				transform83(Vector2.ZERO)
			var aim_left: bool = facing_left
			var cast_pose := Vector2.ZERO
			if not cast_fx.is_empty() and not room_clear:
				var cast_visual: Dictionary = cast_fx[-1]
				var destination: Vector2 = cast_visual.target
				var aim := project98(destination) - project98(player)
				if absf(aim.x) > 8.0:
					aim_left = aim.x < 0.0
				var progress := 1.0 - float(cast_visual.life) / 0.30
				var force := sin(PI * clampf(progress, 0.0, 1.0))
				cast_pose = Vector2(-0.17 if aim_left else 0.17, -3.0 if aim_left else 3.0) * force
			draw_actor(player, "mage", 1.75, aim_left, hit_flash > 0.0, false, cast_pose)
			if not cast_fx.is_empty() and not room_clear:
				draw_cast_focus(cast_fx[-1], aim_left, cast_pose)
		elif item.kind == "enemy":
			var e = item.data
			if float(e.get("windup85",0.0))>0.0:
				draw_target.draw_circle(e.p,100,Color(0.9,0.25,0.13,0.12))
				draw_target.draw_arc(e.p,100,0,TAU,48,Color("df946f"),2,true)
			if e.elite:
				transform83(e.p)
				draw_target.draw_circle(Vector2.ZERO,25,Color(0.93,0.66,0.2,0.12))
				draw_target.draw_arc(Vector2.ZERO,25,0,TAU,32,Color("e8bd6a"),2,true)
				transform83(Vector2.ZERO)
			if e.boss and stage==4 and not echo_record.get("spells",[]).is_empty():
				var ec = COLORS[clampi(int(echo_record.spells[0].element),0,3)]
				draw_target.draw_texture_rect(GLOW_ART,Rect2(e.p-Vector2(100,135),Vector2(200,200)),false,Color(ec,0.55))
			var large: bool = e.type in ["Golem", "Knight"]
			var actor_scale := 2.4 if e.boss else (1.7 if e.elite else (1.65 if large else 1.05))
			if stage == 0 and room == 0 and not (e.boss or e.elite): actor_scale *= 1.14
			var faces_left: bool = project98(player).x < project98(e.p).x
			var recoil := clampf(float(e.get("flash", 0.0)) / 0.14, 0.0, 1.0)
			var away := 1.0 if faces_left else -1.0
			draw_actor(e.p, e.type, actor_scale, faces_left, recoil > 0.52, e.elite, Vector2(away * 0.09, away * 5.0) * recoil)
			if e.burn>0 or e.poison>0 or e.slow>0:
				var st_color = COLORS[0] if e.burn>0 else (COLORS[3] if e.poison>0 else COLORS[1])
				draw_target.draw_texture_rect(GLOW_ART,Rect2(e.p-Vector2(27,42),Vector2(54,54)),false,Color(st_color,0.30))
				var stacks = [int(e.get("heat",0)),int(e.get("chill",0)),int(e.get("charge",0)),int(e.get("venom",0))]
				var xx = e.p.x-18.0
				for el in range(4):
					if stacks[el]>0:
						draw_target.draw_rect(Rect2(xx,e.p.y+6,7,3),COLORS[el])
						xx += 9.0
			if e.boss or e.elite or e.hp<e.max or (stage == 0 and room == 0 and e.p.distance_squared_to(player) < 320.0 * 320.0):
				var bw = 84.0 if e.boss else (44.0 if e.elite else 31.0)
				var by = 112.0 if e.boss else (82.0 if e.elite else (actor_scale * (58.0 if CELLBLOCK_ENEMY_CELLS.has(e.type) else 52.0)))
				upright98(e.p)
				var hr = Rect2(Vector2(-bw/2,-by),Vector2(bw,7 if e.elite else 4))
				if e.elite: draw_target.draw_texture_rect(GLOW_ART,Rect2(hr.position-Vector2(10,6),hr.size+Vector2(20,12)),false,Color("e8bd6a",0.10))
				meter(hr,e.hp/e.max,Color("e8bd6a") if e.elite else Color("d76583"))
				transform83(Vector2.ZERO)
		elif item.kind == "wall97":
			var foot97: Vector2 = item.data
			var side: int = item.side
			draw_foreground_masonry(foot97, side, int(item.index))
		elif item.kind == "cellblock_gate":
			draw_cellblock_gate(item.data, item.axis, item.half_width)
		elif item.kind == "cellblock_prop":
			var base: Vector2 = item.data
			draw_target.draw_texture_rect(SOFT81, Rect2(base - Vector2(22, 15), Vector2(44, 30)), false, Color(0, 0, 0.02, 0.69))
			upright98(item.data)
			draw_target.draw_texture_rect_region(CELLBLOCK_IRONWORK, Rect2(-19, -15, 38, 21), CELLBLOCK_PLINTH_REGION)
			if item.crystal:
				draw_atlas_cell(CELLBLOCK_PROPS, Vector2i(0, 1), Rect2(-19, -51, 38, 44))
			else:
				draw_atlas_cell(CELLBLOCK_PROPS, Vector2i(1, 1), Rect2(-14, -40, 28, 33))
			if options84.glow and options84.particles > 0:
				var tint := Color("bd9bff") if item.crystal else Color("ffbf7f")
				for mote in range(3):
					var age := fposmod(anim_time * 0.70 + mote * 0.33 + base.x * 0.038, 1.0)
					var position := Vector2(sin(age * 6.0 + mote) * 12.0, -32.0 - age * 24.0)
					draw_target.draw_circle(position, 1.2 - age * 0.5, Color(tint, (1.0 - age) * 0.56), true, -1.0, true)
			transform83(Vector2.ZERO)
		elif item.kind == "pier":
			var pier: Vector2 = item.data
			if is_intro_cellblock():
				upright98(pier)
				var opacity := lerpf(0.5, 1.0, wall_alpha97(pier))
				draw_target.draw_texture_rect_region(CELLBLOCK_IRONWORK, Rect2(-23, -83, 46, 87), CELLBLOCK_PIER_REGION, Color(0.90, 0.88, 0.94, opacity))
				transform83(Vector2.ZERO)
			else:
				var stone := Color(0.84, 0.84, 0.90)
				wall97(pier + Vector2(12, -24), 2, 0, stone, 1.0, true)
				wall97(pier - Vector2(12, 0), 3, 0, stone, 1.0, true)
		else: draw_obstacle(item.data)
	if not boss_pending.is_empty():
		draw_target.draw_circle(boss_pending.p,boss_pending.radius,Color(1,0.1,0.2,0.14))
		draw_target.draw_arc(boss_pending.p,boss_pending.radius,0,TAU,64,Color("ff667c"),3,true)
		draw_target.draw_arc(boss_pending.p,boss_pending.radius*clampf(boss_pending.time/0.85,0,1),0,TAU,48,Color("ffb0bc"),2,true)
	for shot in shots:
		var light_pos: Vector2 = shot.p
		draw_target.draw_texture_rect(GLOW_ART,Rect2(light_pos-Vector2(90,65),Vector2(180,130)),false,Color(shot.color,0.17))
		draw_spell_projectile(shot)
	for visual in spell_visuals: draw_spell_visual(visual)
	for s in sparks:
		draw_target.draw_arc(s.p,s.r*(1.0-s.life*1.2),0,TAU,32,Color(s.color,maxf(0,s.life/0.24)),2.0,true)
		for j in range(5):
			var a = j*TAU/5+s.p.x
			draw_target.draw_rect(Rect2((s.p+Vector2.from_angle(a)*s.r*(1.0-s.life/0.24)).round(),Vector2(3,3)),Color(s.color,s.life/0.24))
	draw_motes81()
	for t in damage_texts:
		if not options84.numbers: continue
		var cc := Color("ffdb99") if t.crit else Color("f9eee1")
		cc.a = smoothstep(0.0, 0.23, float(t.life))
		var rise := 1.0 - clampf(float(t.life) / 0.65, 0.0, 1.0)
		var offset := Vector2(float(t.get("drift", 0.0)) * rise * 12.0, -rise * 31.0)
		var size := (25 if t.crit else 19) + roundi(5.0 * maxf(0.0, 1.0 - rise * 4.0))
		upright98(t.p)
		offset.x -= font.get_string_size(t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x * 0.5
		for shadow_offset in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, 2)]:
			draw_target.draw_string(font, offset + shadow_offset, t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0.04, 0.02, 0.07, cc.a))
		draw_target.draw_string(font, offset, t.text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, cc)
		transform83(Vector2.ZERO)
	for spell in spells:
		if spell.shape=="Orbit" and not room_clear:
			var reach = (1.25 if has_trait(spell,"modifier","wide") else 1.0)*(1.0+0.10*clampi(int(spell.power)-2,0,3))
			var radius = 105.0*reach
			var element = int(spell.element)
			var color = COLORS[element]
			draw_target.draw_arc(player,radius,0,TAU,64,Color(color,0.19),1,true)
			for j in range(4):
				var angle = anim_time*2.6+j*TAU/4.0+element*0.3
				var orb = player+Vector2.from_angle(angle)*radius
				draw_target.draw_arc(player,radius,angle-0.48,angle,20,Color(color,0.48),5,true)
				draw_element_sprite(orb,element,38.0,angle+PI/2.0,0.9)
	if collecting:
		var pulse = 35.0+sin(anim_time*9.0)*8.0
		draw_target.draw_arc(player,pulse,0,TAU,48,Color(0.65,0.95,1.0,0.65),2,true)

	draw_echo_effects()
	draw_ultimate_visual()
	world_draw98 = false
	draw_offset83 = Vector2.ZERO
	transform83(Vector2.ZERO)
	draw_target = self

func _draw():
	draw_target = self
	world_draw98 = false
	draw_target.draw_set_transform(Vector2.ZERO)
	if state=="worldmap86":
		draw_offset83 = Vector2.ZERO
		transform83(Vector2.ZERO)
		draw_world86()
		return
	if state=="settings84":
		draw_offset83 = Vector2.ZERO
		draw_target.draw_set_transform(Vector2.ZERO)
		draw_settings84()
		return
	if state=="lore":
		draw_menu_backdrop()
		centered(95,"잃어버린 시간의 기록",34,Color("e2e5ec"))
		for i in range(5):
			var yy = 160+i*88
			label_at(Vector2(175,yy),"%02d · %s"%[i+1,THEMES[i]],23,Color("d7b675"))
			label_fit(Vector2(175,yy+33),STORY_LINES[i] if i in meta.story_seen else "아직 발견하지 못한 기록",930,19,Color("aeb8c7"))
		centered(660,"ESC / 클릭 · 기억의 회랑",18)
		return
	if state in ["story","reforge_slot","reforge_element","reforge_shape"]:
		draw_dungeon()
		draw_target.draw_rect(Rect2(0,0,W,H),Color(0.025,0.02,0.04,0.93))
		if state=="story":
			var accent = Color("e2e5ec")
			centered(68,story_title if story_title!="" else "심연의 기록",34,accent)
			var art = STORY_ART.get(story_art_key,null)
			if art:
				draw_target.draw_texture_rect(art,Rect2(150,104,980,298),false)
				draw_target.draw_rect(Rect2(150,104,980,298),Color(0,0,0,0.14))
				for i in range(2): draw_target.draw_texture_rect(GLOW_ART,Rect2(Vector2(150,104)-Vector2(80,80)+Vector2(i*840,0),Vector2(160,160)),false,Color("e7d0a4",0.08))
			panel(Rect2(110,428,1060,205),Color("9a7bc6"))
			var yy = 468.0
			var body = str(story_pages[story_page]) if story_page<story_pages.size() else story_text
			var body_width: float = 640.0 if story_art_key=="boss" and not echo_record.get("spells",[]).is_empty() else 980.0
			for line in wrap_ui(body,body_width,23):
				label_fit(Vector2(150,yy),line,body_width,23,Color("d9d0c3"))
				yy += 34
			if story_art_key=="boss" and not echo_record.get("spells",[]).is_empty():
				var bx = 820.0
				var by = 448.0
				label_fit(Vector2(bx,by),"계승된 마법",250,18,Color("e6c57e"))
				by += 26.0
				for sp in echo_record.get("spells",[]).slice(0,4):
					label_fit(Vector2(bx,by),"• %s · %s · Lv.%d"%[ko(ELEMENTS[int(sp.element)]),ko(sp.shape),int(sp.power)],300,15,Color("c8bfd0"))
					by += 20.0
			centered(655,"%d / %d · SPACE / 클릭 다음 · ESC 스킵"%[story_page+1,story_pages.size()],18,Color("b7c0ce"))
		elif state=="reforge_slot":
			centered(140,"금단의 재구성 · 슬롯 선택",32,Color("e2e5ec"))
			centered(176,"재구성할 마법을 먼저 고르세요",18,Color("cfc4b0"))
			for i in range(spells.size()):
				var sp = spells[i]
				menu_button(Rect2(150+i*250,260,230,180),"슬롯 %d · Lv.%d"%[i+1,int(sp.power)],ko(ELEMENTS[int(sp.element)])+" / "+ko(sp.shape)+" · 효과 초기화")
			centered(600,"ESC 취소 · %d 골드"%reforge_price(),20)
		elif state=="reforge_element":
			centered(132,"금단의 재구성 · 속성 선택",32,Color("e2e5ec"))
			centered(168,"원하는 속성을 직접 선택합니다",18,Color("cfc4b0"))
			for i in range(4):
				menu_button(Rect2(120+i*260,260,220,180),ko(ELEMENTS[i]),"선택 · "+str(i+1))
			centered(620,"ESC 이전 단계 · 구매 전에는 골드가 차감되지 않습니다",17)
		else:
			centered(132,"금단의 재구성 · 형태 선택",32,Color("e2e5ec"))
			centered(168,"%s 속성에 어울리는 형태를 고르세요"%ko(ELEMENTS[reforge_element_choice]),18,Color("cfc4b0"))
			var shapes = ["Bolt","Orbit","Field"]
			var descs = ["전방 투사체 · 단일 화력","주위를 도는 마력체 · 안정성","지점 폭발 · 광역 제어"]
			for i in range(3):
				var same88: bool = int(spells[reforge_slot].element)==reforge_element_choice and str(spells[reforge_slot].shape)==shapes[i]
				menu_button(Rect2(175+i*310,280,260,190),ko(shapes[i]),"현재 마법과 동일" if same88 else "Lv.%d 계승 · %d G"%[maxi(1,floori(float(spells[reforge_slot].power)*(0.75+0.05*rank46(37)))),reforge_price()],gold>=reforge_price() and not same88)
			centered(620,"ESC 이전 단계 · 효과/룬 초기화 · 궁극기 조건 재계산",17)
		return
	if state == "grimoire":
		draw_grimoire()
		return
	if state in ["title","meta","loadout","difficulty","archive","dead","win"]:
		draw_menu()
		return
	draw_offset83 = Vector2.ZERO
	if collecting:
		text_center_fit(Vector2(640,111),"전투 완료  ·  마력 결정 흡수",580,19,Color("a9f0e1"))
	if impact_pulse>0.0 and options84.glow: draw_target.draw_rect(Rect2(0,0,W,H),Color(0.85,0.68,0.40,impact_pulse*0.055))
	if ultimate_notice>0.0 and last_unlocked>=0 and not room_clear:
		text_center_fit(Vector2(640,112),"금단의 마법 해금 · "+ULT_NAMES[last_unlocked],620,21,Color("e7c985"))
	draw_target.draw_texture_rect(VIGNETTE_ART,Rect2(0,0,W,H),false)
	draw_hud()
	if phase_notice>0.0 and boss_spawned:
		centered(600,["기억의 재현","심연의 각성","역설의 붕괴"][boss_phase],24,Color("e2e5ec"))
		if stage==4: centered(625,"그 힘조차 내가 기억하고 있다." if boss_phase==1 else "우리 중 누가 진짜인지 아직도 확신하나?",17,Color("c3a9a0"))
	if state in ["play","awakening"]:
		if arrival_fx>0.0: draw_target.draw_rect(Rect2(0,0,W,H),Color(0.04,0.03,0.08,arrival_fx*1.8))
		if gate_active: draw_target.draw_rect(Rect2(0,0,W,H),Color(0.04,0.03,0.08,clampf(gate_fx/0.46,0,1)*0.95))
		if floor_intro>0.0 and not gate_active:
			var alpha = minf(1.0,floor_intro*2.0)
			draw_target.draw_rect(Rect2(320,104,640,82),Color(0.04,0.03,0.07,alpha*0.88))
			centered(138,"지역 %d · %s"%[stage+1,THEMES[stage]],27,Color(0.93,0.82,0.61,alpha))
			centered(170,GIMMICK83[stage]+" · "+RULE83[stage],17,Color(0.79,0.75,0.86,alpha))
		return
	draw_target.draw_rect(Rect2(0,0,W,H),Color(0.025,0.019,0.04,0.73))
	match state:
		"title", "meta", "loadout", "dead", "win":
			draw_menu()
		"upgrade":
			centered(104,"마력의 각성  ·  Lv. %d"%level,38,Color("e2e5ec"))
			centered(142,"체력 +2 / 공격 +0.6%p / 시전 +0.36%p / 이동 +0.2%p / 방어 +0.35 / 치명타 +0.12%p",17,Color("83d9bc"))
			centered(184,"운명이 제시한 %d가지 강화"%choices.size(),23,Color("d4c6aa"))
			centered(211,"대상 슬롯은 무작위로 결정됩니다",15,Color("a7b0bf"))
			for i in range(choices.size()):
				var r = card_rect(i)
				var c = choices[i]
				var target = int(c.get("slot",-1))
				var category = ko(c.kind) if target<0 else "슬롯 %d · %s"%[target+1,ko(c.kind)]
				var accent = COLORS[int(c.value)] if c.kind=="unlock" else (Color("bda879") if target<0 else COLORS[int(spells[target].element)])
				if c.kind=="unlock": category = "신규 · 슬롯 %d"%(spells.size()+1)
				draw_card(r,i,category,ko(c.name),c.desc,accent,true)
				if target>=0:
					text_center_fit(Vector2(r.get_center().x,r.position.y+54),ko(spells[target].shape)+" / "+ko(ELEMENTS[int(spells[target].element)]),248,12,Color("d4c6aa"))
				var u = preview_ultimate(c)
				if u>=0: text_center_fit(Vector2(r.get_center().x,r.position.y+276),"해금: "+ULT_NAMES[u],250,12,Color("e6c57e"))
			centered(600,"숫자 키 선택 · R 새로고침 %d회 · G 마도서 · ESC 능력치"%rerolls,17,Color("a7b0bf"))
		"service":
			centered(160,GIMMICK83[stage] if special_offer83 else (ko(services[pending_door]) if pending_door>=0 and pending_door<services.size() else "운명의 선택"),38,Color("e2e5ec"))
			centered(216,("피의 정수 %d"%essence83 if special_offer83 and stage==2 else "보유 골드 %d"%gold)+"  ·  ESC 나가기",20,Color("e2e5ec"))
			for i in range(offer.size()):
				var r = card_rect(i)
				draw_card(r,i,"정수 %d"%int(offer[i].get("essence83",0)) if special_offer83 and stage==2 else "%d 골드"%offer[i].cost,offer[i].name,offer[i].desc,Color("d7b675"),gold>=offer[i].cost and essence83>=int(offer[i].get("essence83",0)))
		"pause":
			draw_pause84()
		"stats84":
			draw_stats()
		"quit84":
			draw_pause84()
			draw_target.draw_rect(Rect2(0,0,W,H),Color(0.01,0.01,0.02,0.88))
			panel(Rect2(280,210,720,300),Color("d97583"))
			centered(270,"게임을 종료하시겠습니까?",32,Color("e2e5ec"))
			centered(325,"현재 회차의 진행 및 미정산 보상은 사라집니다.",19)
			menu_button(ABANDON_YES82,"종료","ENTER · 게임 종료")
			menu_button(ABANDON_NO82,"취소","ESC · 일시정지")
		"abandon82":
			draw_pause84()
			draw_target.draw_rect(Rect2(0,0,W,H),Color(0.01,0.01,0.02,0.88))
			panel(Rect2(280,210,720,300),Color("d97583"))
			centered(270,"이번 여정을 포기하시겠습니까?",32,Color("e2e5ec"))
			centered(316,"현재 회차는 종료되며 미정산 보상과 진행은 사라집니다.",19)
			centered(350,"기존 영구 강화와 이미 저장된 기록은 유지됩니다.",17,Color("a7b0bf"))
			menu_button(ABANDON_YES82,"포기하고 돌아가기","ENTER · 메인 메뉴")
			menu_button(ABANDON_NO82,"취소","ESC · 일시정지")

func panel(r: Rect2, accent: Color):
	frame94(r,accent,false,0.96)

func frame94(r: Rect2, accent: Color, selected: bool, opacity: float):
	var cut: float = minf(10.0,minf(r.size.x,r.size.y)*0.18)
	var a: Vector2 = r.position
	var z: Vector2 = r.end
	var pts := PackedVector2Array([a+Vector2(cut,0),Vector2(z.x-cut,a.y),Vector2(z.x,a.y+cut),z-Vector2(0,cut),z-Vector2(cut,0),Vector2(a.x+cut,z.y),Vector2(a.x,z.y-cut),a+Vector2(0,cut)])
	var edge: Color = accent.lightened(0.25) if selected else Color("78664f")
	if selected:
		var glow_rect: Rect2 = r.grow(8)
		draw_target.draw_texture_rect(GLOW_ART,glow_rect,false,Color(accent,0.12))
	draw_target.draw_colored_polygon(pts,Color(0.065,0.052,0.085,opacity))
	var outline: PackedVector2Array = pts.duplicate()
	outline.append(pts[0])
	draw_target.draw_polyline(outline,edge,2.0 if selected else 1.0,true)
	if r.size.x>45 and r.size.y>22:
		for side in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			var corner: Vector2 = r.get_center()+side*(r.size/2-Vector2(5,5))
			draw_target.draw_polyline(PackedVector2Array([corner-Vector2(side.x*11,0),corner-Vector2(side.x*3,0),corner-Vector2(0,side.y*3),corner-Vector2(0,side.y*11)]),Color(edge,0.8),1.3,true)
		var mid: Vector2 = Vector2(r.get_center().x,r.position.y)
		if r.size.x>100:
			draw_target.draw_colored_polygon(PackedVector2Array([mid+Vector2(-5,0),mid+Vector2(0,-4),mid+Vector2(5,0),mid+Vector2(0,4)]),edge)

func ui_icon(p: Vector2, name: String, size: float):
	var key = {"화염":"fire","냉기":"frost","번개":"storm","독":"poison","투사체":"bolt","회전":"orbit","광역":"field","폭발":"blast","연쇄":"chain","흡혈":"leech","응급 회복":"heal","휴식":"heal","생명의 물약":"heal","새 마법 슬롯":"unlock","마법 증폭":"power","치명 각인":"blast","처형 각인":"chain"}.get(name,"generic")
	draw_target.draw_texture_rect(UI_ICONS[key],Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),false)

func text_center_at(p: Vector2, value: String, size: int, color: Color):
	text_center_fit(p,value,1000,size,color)

func meter(r: Rect2, ratio: float, c: Color):
	draw_target.draw_rect(r.grow(2),Color("74614c"))
	draw_target.draw_rect(r.grow(1),Color("17121d"))
	draw_target.draw_rect(r,Color("30303b"))
	var fill87: float = r.size.x*clampf(ratio,0.0,1.0)
	if fill87>0.0:
		draw_target.draw_rect(Rect2(r.position,Vector2(fill87,r.size.y)),c)
		if r.size.y>=5.0: draw_target.draw_rect(Rect2(r.position,Vector2(fill87,1.0)),c.lightened(0.18))

func draw_hud_frame(index: int, bounds: Rect2, tint: Color = Color.WHITE):
	draw_target.draw_texture_rect_region(HUD_FRAME_ART, bounds, HUD_FRAME_REGIONS[index], tint)

func draw_hud():
	var gold99: Color = Color("d9c39b")
	var muted99: Color = Color("b8b0c2")
	var portrait99: Vector2 = Vector2(48,45)
	var diamond99: PackedVector2Array = PackedVector2Array([portrait99+Vector2(0,-40),portrait99+Vector2(40,0),portrait99+Vector2(0,40),portrait99+Vector2(-40,0)])
	draw_target.draw_colored_polygon(diamond99,Color("221b2c"))
	var portrait_uv99: PackedVector2Array = PackedVector2Array([Vector2(0.5,0),Vector2(1,0.5),Vector2(0.5,1),Vector2(0,0.5)])
	draw_target.draw_polygon(diamond99,PackedColorArray([Color.WHITE]),portrait_uv99,ART90_PORTRAIT)
	diamond99.append(diamond99[0])
	draw_hud_frame(3, Rect2(portrait99 - Vector2(45, 45), Vector2(90, 90)))
	frame94(Rect2(91,13,275,25),gold99,false,0.88)
	meter(Rect2(99,20,259,12),hp/max_hp,Color("b63d55"))
	draw_hud_frame(2, Rect2(84, 10, 290, 31))
	text_center_fit(Vector2(228,30),"%d / %d"%[maxi(0,int(hp)),int(max_hp)],250,14,Color.WHITE)
	frame94(Rect2(91,42,275,19),gold99,false,0.84)
	meter(Rect2(99,48,259,6),float(xp)/needed(),Color("9d75dc"))
	text_center_fit(Vector2(48,91),"Lv.%d"%level,80,14,gold99)
	label_fit(Vector2(96,76),"보호 %d · XP %d / %d"%[ceili(shield_hp),xp,needed()],270,13,muted99)
	for i99 in range(spells.size()):
		var el99: int = int(spells[i99].element)
		var r99: Rect2 = Rect2(95+i99*32,82,28,28)
		frame94(r99,COLORS[el99],false,0.93)
		draw_target.draw_texture_rect([ART90_FIRE,ART90_FROST,ART90_STORM,ART90_POISON][el99],r99.grow(-3),false)
	text_center_fit(Vector2(640,28),THEMES[stage]+" · %d구역"%(room+1),400,21,gold99)
	draw_target.draw_line(Vector2(475,39),Vector2(805,39),Color("8c765d"),1,true)
	text_center_fit(Vector2(640,59),"봉인 %d / 4 · %s"%[mini(4,seals86.size()),DIFF_NAMES[difficulty]],400,14,muted99)
	frame94(Rect2(976,10,140,29),gold99,false,0.89)
	frame94(Rect2(1123,10,145,29),gold99,false,0.89)
	text_center_fit(Vector2(1046,30),"골드 %d"%gold,130,16,gold99)
	text_center_fit(Vector2(1195,30),"유물 %d"%relics.size(),135,16,Color("d9b4fc"))
	frame94(Rect2(1105,48,163,152),gold99,false,0.83)
	if replay_id<0 and not world86.is_empty():
		var origin99: Vector2 = Vector2(1186,123)
		for edge99 in links86:
			var a99: int = edge99.x
			var b99: int = edge99.y
			if not a99 in visited86 and not b99 in visited86: continue
			var pa99: Vector2 = origin99+Vector2(world86[a99])*15.0
			var pb99: Vector2 = origin99+Vector2(world86[b99])*15.0
			draw_target.draw_line(pa99,pb99,Color("91819e") if unlocked86(a99,b99) else Color("844450"),3,true)
		for n99 in range(world86.size()):
			var known99: bool = n99 in visited86
			for seen99 in visited86:
				if connected86(n99,seen99): known99 = true
			if not known99: continue
			var q99: Vector2 = origin99+Vector2(world86[n99])*15.0
			var col99: Color = Color("a7a0b5") if n99 in visited86 else Color("57515f")
			if cleared83.has(n99): col99 = Color("82ad9b")
			draw_target.draw_rect(Rect2(q99-Vector2(5,5),Vector2(10,10)),col99)
			if n99%5==4: draw_target.draw_circle(q99,3,Color("e7b76f"))
			if n99==node86():
				draw_target.draw_texture_rect(GLOW_ART, Rect2(q99 - Vector2(17, 17), Vector2(34, 34)), false, Color("c18cff", 0.9))
				draw_target.draw_colored_polygon(PackedVector2Array([q99 + Vector2(0,-8), q99 + Vector2(6,6), q99 + Vector2(0,3), q99 + Vector2(-6,6)]), Color("f1d9ff"))
	text_center_fit(Vector2(1186,194),"TAB · 전체 지도",150,11,muted99)
	frame94(Rect2(1051,211,217,92),gold99,false,0.72)
	label_fit(Vector2(1063,230),"여정 목표",190,15,gold99)
	var objective99: String = "웨이브 %d / %d"%[wave,wave_total]
	if collecting: objective99 = "마력 결정 흡수"
	elif room_clear: objective99 = "다음 구역 탐험"
	elif boss_spawned: objective99 = "지역 보스 처치"
	label_fit(Vector2(1063,250),objective99,193,13,Color.WHITE)
	label_fit(Vector2(1063,269),"봉인 해제 %d / 4"%mini(4,seals86.size()),193,13,muted99)
	label_fit(Vector2(1063,288),"처치 %d · 정예 %d"%[kills,elite_kills],193,13,muted99)
	if notice_time83>0.0: text_center_fit(Vector2(640,139),notice83,780,18,gold99)
	if options84.hints and not room_clear and not gate_active and not boss_spawned:
		text_center_fit(Vector2(640,99),GIMMICK83[stage]+" · "+RULE83[stage],700,13,BIOME_COLORS82[stage])
	frame94(Rect2(417,625,446,80),gold99,false,0.84)
	var inlay := Color("b49668")
	for x in [422.0, 858.0]:
		draw_target.draw_colored_polygon(PackedVector2Array([Vector2(x - 9, 665), Vector2(x, 652), Vector2(x + 9, 665), Vector2(x, 678)]), Color("483650"))
		draw_target.draw_polyline(PackedVector2Array([Vector2(x - 9, 665), Vector2(x, 652), Vector2(x + 9, 665), Vector2(x, 678), Vector2(x - 9, 665)]), inlay, 1.6, true)
	draw_target.draw_line(Vector2(437, 629), Vector2(843, 629), inlay, 1.2, true)
	draw_target.draw_line(Vector2(437, 701), Vector2(843, 701), inlay.darkened(0.36), 1.2, true)
	for k99 in range(MAX_SLOTS):
		var slot99: Rect2 = Rect2(435+k99*76,634,66,62)
		if k99>=spells.size():
			frame94(slot99,Color("55515e"),false,0.86)
			draw_hud_frame(0, slot99.grow(1), Color(0.64, 0.61, 0.72, 0.58))
			text_center_fit(slot99.get_center()+Vector2(0,4),"잠김",60,12,muted99)
			continue
		var sp99: Dictionary = spells[k99]
		var el99: int = int(sp99.element)
		var c99: Color = COLORS[el99]
		frame94(slot99,c99,true,0.91)
		draw_target.draw_texture_rect([ART90_FIRE,ART90_FROST,ART90_STORM,ART90_POISON][el99],Rect2(slot99.position+Vector2(5,4),Vector2(56,46)),false)
		draw_hud_frame(0, slot99.grow(1))
		text_center_fit(slot99.position+Vector2(33,60),"%d · Lv.%d"%[k99+1,sp99.power],62,11,Color.WHITE)
		meter(Rect2(slot99.position+Vector2(6,49),Vector2(54,2)),1.0-float(sp99.clock)/cast_period85(int(sp99.power)),c99)
		if slot99.has_point(get_local_mouse_position()):
			frame94(Rect2(420+k99*76,568,180,49),c99,false,0.98)
			label_fit(Vector2(429+k99*76,588),"%s · %s"%[ko(ELEMENTS[el99]),ko(sp99.shape)],162,13,c99)
			label_fit(Vector2(429+k99*76,605),effect_label(sp99),162,11,muted99)
	var ult99: int = ultimate_kind(spells)
	var orb99: Vector2 = Vector2(800,661)
	var ratio99: float = 0.0
	if ult99>=0: ratio99 = clampf(1.0-ult_cooldown/ULT_CD[ult99],0.0,1.0)
	draw_target.draw_circle(orb99,34,Color("17121f"))
	draw_target.draw_texture_rect(ART90_ARCANE,Rect2(orb99-Vector2(22,22),Vector2(44,44)),false,Color(1,1,1,0.45+ratio99*0.55))
	draw_hud_frame(1, Rect2(orb99 - Vector2(39, 39), Vector2(78, 78)))
	draw_target.draw_arc(orb99,28,-PI/2,-PI/2+TAU*ratio99,64,Color("c588ff"),4,true)
	text_center_fit(orb99+Vector2(0,4),"%d%%"%int(ratio99*100) if ult99>=0 else "잠김",64,14,Color.WHITE)
	text_center_fit(Vector2(800,701),"SPACE" if ult99>=0 else "G · 마도서",100,11,gold99)
	meter(Rect2(422,714,436,3),float(xp)/needed(),Color("ad85e5"))

func draw_card(r: Rect2, i: int, category: String, name: String, desc: String, c: Color, enabled: bool):
	var accent90: Color = c if enabled else Color("77717d")
	var hover90: bool = enabled and r.has_point(get_local_mouse_position())
	frame94(r,accent90,hover90,0.96)
	var picture90: Texture2D = ART90_ARCANE
	if c==COLORS[0] or "화염" in name: picture90 = ART90_FIRE
	elif c==COLORS[1] or "냉기" in name: picture90 = ART90_FROST
	elif c==COLORS[2] or "번개" in name: picture90 = ART90_STORM
	elif c==COLORS[3] or "독" in name: picture90 = ART90_POISON
	draw_target.draw_texture_rect(picture90,Rect2(r.position+Vector2(6,60),Vector2(r.size.x-12,105)),false,Color.WHITE if enabled else Color(0.45,0.45,0.45))
	var mid90: float = r.get_center().x
	text_center_fit(Vector2(mid90,r.position.y+29),category,r.size.x-24,15,accent90)
	if hover90:
		if options84.glow: draw_target.draw_texture_rect(GLOW_ART,Rect2(r.position+Vector2(r.size.x/2-40,-32),Vector2(80,80)),false,Color(accent90,0.32))
	text_center_fit(Vector2(mid90,r.position.y+190),name,r.size.x-24,23,Color("f2e4d2") if enabled else Color("9ba1ad"))
	draw_target.draw_line(Vector2(r.position.x+20,r.position.y+201),Vector2(r.end.x-20,r.position.y+201),Color("77614c"),1)
	var lines90: Array = wrap_ui(desc,r.size.x-36,15)
	for j90 in range(mini(3,lines90.size())):
		var line90: String = str(lines90[j90])
		if j90==2 and lines90.size()>3: line90 += "…"
		text_center_fit(Vector2(mid90,r.position.y+220+j90*19),line90,r.size.x-36,15,Color("d0c5ce"))
	var button90 := Rect2(r.position+Vector2(18,286),Vector2(r.size.x-36,34))
	menu_button(button90,"%d  ·  선택"%(i+1) if enabled else "조건 부족","",enabled)

func draw_rune(p: Vector2, name: String, c: Color, r: float):
	if name in ["회복","응급 회복","휴식","생명의 물약"]:
		draw_target.draw_line(p-Vector2(r,0),p+Vector2(r,0),c,5,true)
		draw_target.draw_line(p-Vector2(0,r),p+Vector2(0,r),c,5,true)
	elif name in ["연쇄","번개","번개 창"]:
		draw_target.draw_polyline(PackedVector2Array([p+Vector2(r*0.4,-r),p+Vector2(-r*0.6,0),p+Vector2(r*0.4,0),p+Vector2(-r*0.4,r)]),c,4,true)
	elif name in ["회전","광역","폭발"]:
		for j in range(3): draw_target.draw_arc(p,r*(0.4+j*0.3),anim_time*0.4+j,anim_time*0.4+j+TAU*0.75,36,c,2,true)
	elif name in ["새 마법 슬롯","마법 증폭"]:
		draw_target.draw_rect(Rect2(p-Vector2(r,r),Vector2(r*2,r*2)),Color(c,0.16))
		draw_target.draw_rect(Rect2(p-Vector2(r,r),Vector2(r*2,r*2)),c,false,2)
		draw_target.draw_line(p-Vector2(r*0.5,0),p+Vector2(r*0.5,0),c,3)
		draw_target.draw_line(p-Vector2(0,r*0.5),p+Vector2(0,r*0.5),c,3)
	elif name=="전투":
		for sign_x in [-1,1]:
			draw_target.draw_line(p+Vector2(-sign_x*r,-r),p+Vector2(sign_x*r,r),c,3,true)
			draw_target.draw_line(p+Vector2(sign_x*r*0.15,r*0.7),p+Vector2(sign_x*r*0.7,r*0.15),c,2,true)
	elif name=="정예":
		draw_target.draw_circle(p,r*0.8,c)
		for x in [-1,1]: draw_target.draw_circle(p+Vector2(x*r*0.32,-r*0.1),r*0.2,Color("111017"))
		draw_target.draw_rect(Rect2(p+Vector2(-r*0.4,r*0.5),Vector2(r*0.8,r*0.45)),c)
	else:
		draw_target.draw_colored_polygon(PackedVector2Array([p+Vector2(0,-r),p+Vector2(r*0.65,0),p+Vector2(0,r),p+Vector2(-r*0.65,0)]),c)
		draw_target.draw_line(p+Vector2(0,-r),p+Vector2(0,r),Color("f5e8d5"),1,true)

func draw_stats():
	centered(72,"캐릭터 상세 능력치",36,Color("e2e5ec"))
	centered(104,"일시정지  ·  레벨 %d  ·  제 %d층"%[level,stage+1],17,Color("a7b0bf"))
	panel(Rect2(70,135,540,450),Color("d7b675"))
	panel(Rect2(630,135,580,450),Color("bba2ed"))
	label_at(Vector2(94,174),"기본 능력치",23,Color("e2e5ec"))
	var rows = [["현재 / 최대 체력","%.1f / %.1f"%[maxf(0,hp),max_hp]],["공격력 배율","%.1f%%"%(effective_damage85()*100)],["시전 속도 배율","%.1f%%"%(minf(haste,2.5)*100)],["이동 속도","%.1f"%(245.0*speed_mult)],["적 이동 속도 배율","%.1f%%"%(enemy_mult*100)],["체력 회복","불가 (계약)" if no_heal else "가능"],["방어력 / 피해 감소","%.1f / %.1f%%"%[armor,100.0*armor/(100.0+armor)]],["치명타 확률 / 피해","%.1f%% / %.0f%%"%[minf(crit_chance,0.75)*100.0,175.0+6.0*rank46(7)+(80.0 if perk(27) else 0.0)]],["경험치 획득 범위",str(105+10*int(meta.ranks[5]))],["처치 / 속성 연계","%d / %d"%[kills,reaction_count]],["보유 골드 / 유물","%d / %d"%[gold,relics.size()]]]
	for i in range(rows.size()):
		var y = 207+i*29
		label_at(Vector2(94,y),rows[i][0],17,Color("a7b0bf"))
		var val = str(rows[i][1])
		var tw = font.get_string_size(val,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		label_at(Vector2(585-tw,y),val,17)
		draw_target.draw_line(Vector2(94,y+12),Vector2(586,y+12),Color("303747"),1)
	label_at(Vector2(94,558),"레벨당 방어력 +0.35 / 치명타 확률 +0.12%p",15,Color("83d9bc"))
	label_at(Vector2(654,174),"장착 마법",23,Color("e2e5ec"))
	for i in range(MAX_SLOTS):
		var y = 191+i*76
		var r = Rect2(654,y,532,66)
		if i>=spells.size():
			panel(r,Color("41495b"))
			label_at(Vector2(670,y+39),"%02d  ·  잠긴 슬롯"%[i+1],17,Color("757f94"))
			continue
		var sp = spells[i]
		var color = COLORS[int(sp.element)]
		panel(r,color)
		label_at(Vector2(670,y+25),"%02d  %s · %s · %s"%[i+1,ko(sp.shape),ko(ELEMENTS[int(sp.element)]),effect_label(sp)],18,color)
		var factor = 1.0 if sp.shape=="Bolt" else (0.85 if sp.shape=="Orbit" else 0.75)
		var dmg = (22.0+float(sp.power)*3.85)*effective_damage85()*factor*(1.25 if has_trait(sp,"modifier","focus") else 1.0)
		var interval = cast_period85(int(sp.power))
		label_at(Vector2(670,y+49),"위력 %d   ·   기본 피해 %.1f   ·   발동 간격 %.2f초"%[sp.power,dmg,interval],15,Color("bfc7da"))
	label_at(Vector2(654,522),"최근 획득 효과",17,Color("e2e5ec"))
	var recent = PackedStringArray()
	for i in range(maxi(0,relics.size()-3),relics.size()): recent.append(str(relics[i]))
	label_fit(Vector2(654,552)," · ".join(recent) if not recent.is_empty() else "아직 획득한 효과 없음",520,15,Color("a7b0bf"))
	menu_button(Rect2(440,612,400,54),"일시정지 메뉴로 돌아가기","")


func heal(amount: float):
	if not no_heal: hp = minf(max_hp,hp+amount)

func sfx(key: String):
	if sound == null or sound_clock > 0.0 or int(options84.sfx)==0: return
	if audio_tracks.has(key) and audio_tracks[key] != null:
		sound.stream = audio_tracks[key]
		sound.volume_db = (-14.0 if key == "cast" else -8.0)+volume_db84(int(options84.sfx))
		sound.play()
		sound_clock = 0.12

func open_service(kind: String):
	special_offer83 = false
	pending_door = services.find(kind)
	offer.clear()
	match kind:
		"Shop":
			offer = [{"name":"화염 렌즈","desc":"공격력 25% 증가","cost":25,"id":"damage"},{"name":"은빛 시계","desc":"시전 속도 25% 증가","cost":30,"id":"haste"},{"name":"금단의 재구성","desc":"마법 1개 교체 · 레벨 %d%% 계승"%(75+5*rank46(37)),"cost":reforge_price(),"id":"reforge"},{"name":"생명의 물약","desc":"체력 40 회복","cost":15,"id":"heal"}]
			for item in offer:
				if item.id!="reforge": item.cost = shop_price(int(item.cost))
		"Contract":
			offer = [{"name":"피의 계약","desc":"공격 +45%p(중복 +12%p) · 분신 탄막 강화","cost":0,"id":"blood"},{"name":"시간의 균열","desc":"시전 +30%p(중복 +8%p) · 분신 가속","cost":0,"id":"time"},{"name":"공허의 서약","desc":"공격 +35%p(중복 +12%p) · 분신 체력 강화","cost":0,"id":"hollow"}]
		"Event":
			offer = [{"name":"잃어버린 주머니","desc":"골드 +20 / 체력 -15","cost":0,"id":"purse"},{"name":"고대 룬","desc":"모든 마법 위력 +1","cost":0,"id":"rune"},{"name":"질풍의 장화","desc":"이동 속도 15% 증가","cost":0,"id":"boots"}]
		"Rest":
			offer = [{"name":"휴식","desc":"체력 35 회복","cost":0,"id":"rest"},{"name":"명상","desc":"모든 마법 위력 +1","cost":0,"id":"rune"},{"name":"탐색","desc":"골드 15 획득","cost":0,"id":"search"}]
	state = "service"

func select_service(i: int):
	if state != "service" or i < 0 or i >= offer.size(): return
	var item = offer[i]
	if item.id=="reforge":
		if gold>=reforge_price(): state = "reforge_slot"
		return
	if gold < item.cost or essence83<int(item.get("essence83",0)): return
	gold -= item.cost
	match item.id:
		"book_power":
			damage_mult += 0.30
			enemy_mult += 0.12
		"book_haste":
			haste += 0.28
			damage_mult = maxf(0.5,damage_mult-0.12)
		"book_life":
			max_hp = maxf(20.0,max_hp*0.85)
			hp = minf(hp,max_hp)
			for sp83 in spells: sp83.power += 1
		"blood_heal":
			essence83 -= 8
			heal(30.0)
		"blood_max":
			essence83 -= 14
			max_hp += 10.0
			hp += 10.0
		"blood_power":
			essence83 -= 10
			hp = maxf(1.0,hp-20.0)
			spells[selected_slot].power += 1
		"damage": damage_mult += 0.25
		"haste": haste += 0.25
		"heal": heal(40.0)
		"blood":
			damage_mult += 0.12 if "blood" in contracts else 0.45
			contracts.append("blood")
		"time":
			haste += 0.08 if "time" in contracts else 0.30
			contracts.append("time")
		"hollow":
			damage_mult += 0.12 if "hollow" in contracts else 0.35
			contracts.append("hollow")
		"purse":
			gain_gold(20)
			hp = maxf(1.0,hp-15)
		"rune":
			for spell in spells: spell.power += 1
		"boots": speed_mult *= 1.15
		"rest": heal(35.0*(1.0+0.06*rank46(34)))
		"search": gain_gold(15)
	relics.append(item.name)
	if special_offer83:
		gimmick_used83 = true
		special_offer83 = false
	if pending_door >= 0 and pending_door < services.size(): services[pending_door] = ""
	pending_door = -1
	offer.clear()
	state = "play"
	sfx("reward")

func load_meta():
	if FileAccess.file_exists(META_SAVE):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(META_SAVE))
		if parsed is Dictionary:
			for key in meta:
				if parsed.has(key): meta[key] = parsed[key]
	meta.difficulty = clampi(int(meta.difficulty),0,2)
	if not meta.history is Array: meta.history = []
	while meta.ranks.size()<META_NAMES.size(): meta.ranks.append(0)
	for i in range(META_NAMES.size()): meta.ranks[i] = clampi(int(meta.ranks[i]),0,META_CAP[i])
	if not meta.migration46:
		for old in range(1,4):
			var new_id = [0,17,8,18][old]
			if meta.perks[old] and not new_id in meta.perks46: meta.perks46.append(new_id)
			if int(meta.perk)==old: meta.equipped46 = [new_id]
		for rec in meta.history:
			if rec.get("won",false):
				meta.wins += 1
				if int(rec.get("difficulty",0))==2: meta.hard_wins += 1
			var converted = rec.duplicate(true)
			migrate_ults(converted)
			for u in converted.get("ultimates",[]):
				if not u in meta.used_ults: meta.used_ults.append(u)
			for sp in rec.get("spells",[]): meta.highest_spell = maxi(int(meta.highest_spell),int(sp.get("power",1)))
		meta.migration46 = true
		for i in [8,9,17,18]:
			if not i in meta.perks46: meta.perks46.append(i)
		save_meta()

func save_meta():
	var f = FileAccess.open(META_SAVE,FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(meta))

func menu_button(r: Rect2, title: String, detail: String, active: bool = true):
	var hover90: bool = active and r.has_point(get_local_mouse_position())
	var c90: Color = Color("f3e6d0") if active else Color("817b86")
	var featured94: bool = active and (state=="title" or state=="difficulty") and title=="여정 시작"
	var accent94: Color = Color("ba8bf1") if active else Color("5e5862")
	frame94(r,accent94,hover90 or featured94,0.86 if state=="title" else 0.95)
	var mid90: float = r.get_center().y
	if state=="title" or state=="difficulty":
		text_center_fit(Vector2(r.get_center().x,mid90+7 if detail=="" else mid90-3),title,r.size.x-42,23,c90)
		if detail!="": text_center_fit(Vector2(r.get_center().x,mid90+19),detail,r.size.x-38,13,Color("b6a6b4"))
	else:
		label_fit(Vector2(r.position.x+18,mid90+6 if detail=="" else mid90-5),title,r.size.x-46,20,c90)
		if detail!="": label_fit(Vector2(r.position.x+18,mid90+17),detail,r.size.x-44,13,Color("b6a6b4"))
	if active:
		var end90: Vector2 = Vector2(r.end.x-15,mid90)
		draw_target.draw_polyline(PackedVector2Array([end90-Vector2(5,5),end90,end90-Vector2(5,-5)]),Color("e3c69c") if hover90 else Color("8f7b65"),1.4,true)

func draw_menu_backdrop():
	draw_target.draw_set_transform(Vector2.ZERO)
	draw_target.draw_texture_rect(ART90_TITLE if state=="title" else ART90_HALL,Rect2(0,0,W,H),false)
	if state!="title": draw_target.draw_rect(Rect2(0,0,W,H),Color(0.025,0.019,0.04,0.48))
	draw_target.draw_texture_rect(VIGNETTE_ART,Rect2(0,0,W,H),false)

func draw_menu():
	draw_menu_backdrop()
	label_at(Vector2(28,35),"v10.0",15,Color("c4b4a7"))
	if state == "title":
		draw_target.draw_texture_rect(MENU_FADE92,Rect2(0,0,W,H),false)
		draw_target.draw_texture_rect(WORDMARK94,Rect2(610,8,520,104),false)
		text_center_fit(Vector2(870,117),"과거의 자신을 초월하라",530,20,Color("e1d5ed"))
		text_center_fit(Vector2(870,140),"마력 파편 %d    ·    비전 핵 %d"%[int(meta.shards),int(meta.cores)],530,16,Color("c0b0bb"))
		menu_button(Rect2(650,160,440,72),"여정 시작","난이도 선택 · Enter")
		menu_button(Rect2(650,244,440,72),"영구 강화","마력 파편으로 성장")
		menu_button(Rect2(650,328,440,72),"시작 마법 및 특전","시작 빌드 구성")
		menu_button(Rect2(650,412,440,72),"기억의 회랑","과거의 분신 기록")
		menu_button(Rect2(650,496,210,72),"설정","")
		menu_button(Rect2(880,496,210,72),"게임 종료","")
		menu_button(CELLBLOCK_3D_BUTTON, "3D 지하감옥 전투  [B]", "")
		text_center_fit(Vector2(870,644),"G · 금단의 마도서 / 궁극기 조합",510,16,Color("cbb994"))
		text_center_fit(Vector2(870,674),"최고 점수 %d  ·  여정 %d회"%[int(meta.best),int(meta.runs)],510,16,Color("c0b0bb"))
	else:
		centered(62,"MAGE'S PARADOX",36,Color("e7cda4"))
		centered(98,"마법사의 성소  /  마력 파편 %d    비전 핵 %d"%[int(meta.shards),int(meta.cores)],17,Color("b8a9ba"))
	if state == "title":
		return
	elif state == "difficulty":
		centered(160,"여정의 난이도",32,Color("f0e4d3"))
		for i in range(3):
			var r := Rect2(155+i*323,205,300,260)
			var selected: bool = int(meta.difficulty)==i
			var accent: Color = [Color("80bba6"),Color("d4b58e"),Color("e77c6a")][i]
			frame94(r,accent,selected or r.has_point(get_local_mouse_position()),0.94)
			var picture90: Texture2D = [ART90_EASY,ART90_NORMAL,ART90_NIGHTMARE][i]
			draw_target.draw_texture_rect(picture90,Rect2(r.position+Vector2(6,6),Vector2(288,133)),false)
			draw_target.draw_line(r.position+Vector2(9,141),Vector2(r.end.x-9,r.position.y+141),Color(accent,0.7),1.5,true)
			text_center_fit(Vector2(r.get_center().x,370),DIFF_NAMES[i],250,25,Color("f0e4d3"))
			text_center_fit(Vector2(r.get_center().x,399),"적 체력 %d%% · 피해 %d%%"%[roundi(DIFF_HP[i]*100),roundi(DIFF_HIT[i]*100)],260,16,Color.WHITE)
			text_center_fit(Vector2(r.get_center().x,424),"파편 보상 %d%%"%roundi(DIFF_REWARD[i]*100),260,15,Color("b8a9ba"))
			if selected: text_center_fit(Vector2(r.get_center().x,452),"선택됨",120,14,accent)
		menu_button(Rect2(430,510,420,72),"여정 시작","Enter · "+DIFF_NAMES[int(meta.difficulty)])
		centered(640,"ESC  성소로 돌아가기",17)
	elif state == "archive":
		centered(150,"기억의 회랑",32,Color("e2e5ec"))
		centered(665,"F · 수집한 연구 기록 열기",17,Color("d7b675"))
		if meta.history.is_empty(): centered(330,"아직 기록된 여정이 없습니다",23)
		else:
			archive_index = clampi(archive_index,0,meta.history.size()-1)
			var rec = meta.history[archive_index]
			var ss = rec.get("spells",[])
			panel(Rect2(260,185,760,350),Color("a9b8cb"))
			centered(225,"제 %d대 분신  ·  %s"%[int(rec.id),"격파 완료" if rec.get("defeated",false) else "미격파"],25,Color("e2e5ec"))
			centered(260,"레벨 %d · 점수 %d · 계약 %d개 · %.0f초"%[int(rec.level),int(rec.score),rec.get("contracts",[]).size(),float(rec.get("seconds",0.0))],18)
			for i in range(ss.size()):
				var sp = ss[i]
				var yy = 305+i*48
				ui_icon(Vector2(305,yy-8),ko(ELEMENTS[int(sp.element)]),38)
				label_fit(Vector2(340,yy),"%s · %s · %s / 위력 %d"%[ko(sp.shape),ko(ELEMENTS[int(sp.element)]),ko(sp.effect),int(sp.power)],650,19,Color.WHITE)
			menu_button(Rect2(95,325,140,60),"이전","")
			menu_button(Rect2(1045,325,140,60),"다음","")
		if not meta.history.is_empty():
			menu_button(Rect2(660,565,350,65),"분신 재도전","보상 없는 연습 전투")
		menu_button(Rect2(270,565,350,65),"성소로 돌아가기","ESC")
	elif state == "meta":
		centered(149,"잃어버린 지식 · 영구 강화 %d종 (%d/%d)"%[META_NAMES.size(),meta_page+1,ceili(META_NAMES.size()/8.0)],27)
		for j in range(8):
			var i = meta_page*8+j
			if i>=META_NAMES.size(): break
			var rank = rank46(i)
			var cost = meta_price(i)
			var r = meta_rect(j)
			menu_button(r,"%s   %d/%d"%[META_NAMES[i],rank,META_CAP[i]],META_DESC[i]+(" · 최대" if rank>=META_CAP[i] else " · %d 파편"%cost),rank<META_CAP[i] and int(meta.shards)>=cost)
		menu_button(Rect2(130,588,240,65),"이전 페이지","")
		menu_button(Rect2(430,588,420,65),"성소로 돌아가기","ESC")
		menu_button(Rect2(910,588,240,65),"다음 페이지","")
	elif state == "loadout":
		centered(144,"시작 마법",25)
		for i in range(4):
			var detail = "장착 중" if int(meta.start)==i else ("클릭하여 장착" if meta.unlocked[i] else "해금 %d 비전 핵"%(i+1))
			menu_button(Rect2(120+i*260,162,250,65),START_NAMES[i],detail,meta.unlocked[i] or int(meta.cores)>=i+1)
		centered(260,"계승된 유산 · 장착 %d/%d점 · 페이지 %d/%d"%[perk_points(),perk_budget(),perk_page+1,ceili(PERK_NAMES.size()/8.0)],22)
		for j in range(8):
			var i = perk_page*8+j
			if i>=PERK_NAMES.size(): break
			var unlocked = i in meta.perks46
			var equipped = i in meta.equipped46
			var tag = "장착 중" if equipped else ("장착 %d점"%PERK_COST[i] if unlocked else ("해금 %d핵"%perk_price(i) if perk_requirement(i)=="" else perk_requirement(i)))
			menu_button(perk_rect(j),PERK_NAMES[i]+" · "+tag,PERK_DESC[i],equipped or unlocked or (perk_requirement(i)=="" and int(meta.cores)>=perk_price(i)))
		menu_button(Rect2(130,588,240,65),"이전 페이지","")
		menu_button(Rect2(430,588,420,65),"성소로 돌아가기","ESC")
		menu_button(Rect2(910,588,240,65),"다음 페이지","")
	else:
		var accent = Color("9ad9bd") if state=="win" else Color("d78a9e")
		centered(151,"과거의 나를 쓰러뜨렸다" if state=="win" else "여정이 끝났다",34,accent)
		panel(Rect2(250,178,780,118),accent)
		centered(210,"최종 점수",17,Color("aeb8c7"))
		centered(270,str(run_score),52,Color("f3dfb7"))
		var stats = [["처치",kills],["정예",elite_kills],["보스",bosses_killed],["도달 층",stage+1],["전투 완료",rooms_cleared],["속성 연계",reaction_count]]
		for i in range(stats.size()):
			var r = Rect2(250+(i%3)*264,310+floori(i/3.0)*66,252,58)
			panel(r,accent)
			label_fit(r.position+Vector2(15,24),stats[i][0],120,15,Color("aeb8c7"))
			text_center_fit(r.position+Vector2(185,37),str(stats[i][1]),112,25,Color("f3dfb7"))
		centered(454,"마력 파편 +%d    비전 핵 +%d    전리품 %d"%[earned_shards,earned_cores,loot_count],19,Color("a9b8cb"))
		centered(585,"전투 %.0f초 · 받은 피해 %.0f · 궁극기 %d회"%[elapsed,damage_taken,ult_uses],18,Color("d7b675"))
		menu_button(Rect2(430,480,420,70),"성소로 귀환", "Enter  ·  획득 재화 저장 완료")
	if menu_notice!="": centered(685,menu_notice,17,Color("d8b77a"))

func menu_click(p: Vector2):
	menu_notice = ""
	if state == "title":
		if Rect2(650,160,440,72).has_point(p):
			replay_id = -1
			state = "difficulty"
		elif Rect2(650,244,440,72).has_point(p): state = "meta"
		elif Rect2(650,328,440,72).has_point(p): state = "loadout"
		elif Rect2(650,412,440,72).has_point(p): archive_index = maxi(0,meta.history.size()-1); state = "archive"
		elif Rect2(650,496,210,72).has_point(p): open_settings84("title")
		elif Rect2(880,496,210,72).has_point(p): get_tree().quit()
		elif CELLBLOCK_3D_BUTTON.has_point(p): get_tree().change_scene_to_file(CELLBLOCK_3D_SCENE)
	elif state == "difficulty":
		for i in range(3):
			if Rect2(155+i*323,205,300,260).has_point(p): meta.difficulty = i; save_meta()
		if Rect2(430,510,420,72).has_point(p): restart()
	elif state == "archive":
		if Rect2(95,325,140,60).has_point(p): archive_index = maxi(0,archive_index-1)
		if Rect2(1045,325,140,60).has_point(p): archive_index = mini(maxi(0,meta.history.size()-1),archive_index+1)
		if Rect2(270,565,350,65).has_point(p): state = "title"
		if Rect2(660,565,350,65).has_point(p) and not meta.history.is_empty():
			replay_id = int(meta.history[archive_index].id)
			restart()
			stage = 4
			room = LAST_ZONE83
			camera83 = 0.0
			camera_y85 = 0.0
			spells = echo_record.get("spells",spells).slice(0,MAX_SLOTS).duplicate(true)
			for sp in spells: sp.clock = 0.0
			max_hp = 220.0
			hp = max_hp
			damage_mult = 2.5
			enter_room(0)
	elif state == "meta":
		if Rect2(430,588,420,65).has_point(p): state = "title"; return
		if Rect2(130,588,240,65).has_point(p): meta_page = maxi(0,meta_page-1); return
		if Rect2(910,588,240,65).has_point(p): meta_page = mini(ceili(META_NAMES.size()/8.0)-1,meta_page+1); return
		for j in range(8):
			var i = meta_page*8+j
			if i>=META_NAMES.size() or not meta_rect(j).has_point(p): continue
			var cost = meta_price(i)
			if rank46(i)>=META_CAP[i]: menu_notice = "이미 최대 강화입니다"
			elif int(meta.shards)<cost: menu_notice = "마력 파편이 부족합니다"
			else:
				meta.shards -= cost
				meta.ranks[i] = rank46(i)+1
				save_meta()
				menu_notice = "영구 강화 완료"
	elif state == "loadout":
		if Rect2(430,588,420,65).has_point(p): state = "title"; return
		if Rect2(130,588,240,65).has_point(p): perk_page = maxi(0,perk_page-1); return
		if Rect2(910,588,240,65).has_point(p): perk_page = mini(ceili(PERK_NAMES.size()/8.0)-1,perk_page+1); return
		for i in range(4):
			if Rect2(120+i*260,162,250,65).has_point(p):
				if not meta.unlocked[i]:
					if int(meta.cores)<i+1: menu_notice = "비전 핵이 부족합니다"; return
					meta.cores -= i+1
					meta.unlocked[i] = true
				meta.start = i
				save_meta()
				return
		for j in range(8):
			var i = perk_page*8+j
			if i<PERK_NAMES.size() and perk_rect(j).has_point(p): toggle_perk(i); return
	elif state in ["dead","win"] and Rect2(430,480,420,70).has_point(p): state = "title"

func draw_portal(p: Vector2, c: Color, symbol: String, opened: bool):
	var r = Rect2(p-Vector2(45,76),Vector2(90,90))
	draw_target.draw_texture_rect(DOOR_OPEN50 if opened else DOOR_CLOSED50,r,false)
	if opened:
		draw_target.draw_texture_rect(GLOW_ART,r.grow(20),false,Color(c,0.33))
		var title = "정예 전투" if symbol=="II" else ("일반 전투" if symbol=="I" else "다음 층")
		var tag = Rect2(p+Vector2(-65,17),Vector2(130,28))
		panel(tag,c)
		text_center_fit(tag.get_center()+Vector2(0,5),title,120,15,c)

func draw_shrine(p: Vector2, kind: String):
	var c84: Color = Color("d0ad6a") if kind=="Shop" else (Color("79c7ac") if kind=="Rest" else Color("b496d9"))
	if options84.glow: draw_target.draw_texture_rect(GLOW_ART,Rect2(p-Vector2(65,80),Vector2(130,130)),false,Color(c84,0.22))
	var key96: String = "chest" if kind=="Shop" else ("statue" if kind=="Rest" else "crystal")
	draw_prop96(key96,p+Vector2(0,14),88.0,94.0)
	if player.distance_to(p)<150.0: text_center_fit(p+Vector2(0,34),ko(kind),124,15,c84)
	if player.distance_to(p)<65.0: text_center_fit(p+Vector2(0,53),"[E] 이용",124,13,Color("e1e4eb"))

func portal_hint(title: String, detail: String):
	var r = Rect2(368,540,544,90)
	panel(r,Color("d8b77a"))
	text_center_fit(Vector2(r.get_center().x,575),title,470,22,Color("edd9af"))
	text_center_fit(Vector2(r.get_center().x,606),detail,470,15,Color("d5d0de"))


func build_echo():
	echo_sources.clear()
	var history: Array = meta.history
	if replay_id>=0:
		for rec in history:
			if int(rec.get("id",-1))==replay_id:
				echo_record = rec.duplicate(true)
				migrate_ults(echo_record)
				echo_sources.append(replay_id)
				return
	if history.is_empty(): return
	echo_record = history[-1].duplicate(true)
	migrate_ults(echo_record)
	echo_sources.append(int(echo_record.get("id",-1)))
	var merged: Array = echo_record.get("spells",[]).duplicate(true)
	var inherited: Array = echo_record.get("contracts",[]).duplicate()
	for idx in range(history.size()-2,maxi(-1,history.size()-4),-1):
		var rec = history[idx]
		var old: Array = rec.get("spells",[])
		if old.is_empty(): continue
		var strongest: Dictionary = old[0]
		for sp in old:
			if int(sp.get("power",1))>int(strongest.get("power",1)): strongest = sp
		if merged.size()<6:
			merged.append(strongest.duplicate(true))
			echo_sources.append(int(rec.get("id",-1)))
		for contract in rec.get("contracts",[]):
			if not contract in inherited: inherited.append(contract)
	echo_record["spells"] = merged
	echo_record["contracts"] = inherited
	var inherited_ults: Array = echo_record.get("ultimates",[]).duplicate()
	for idx in range(history.size()-2,maxi(-1,history.size()-4),-1):
		var old_record: Dictionary = history[idx].duplicate(true)
		migrate_ults(old_record)
		for u in old_record.get("ultimates",[]):
			if not u in inherited_ults: inherited_ults.append(u)
	echo_record["ultimates"] = inherited_ults

func abandon_run82():
	# Abandon is not a defeat: no rewards, no new echo record.
	settled = true
	replay_id = -1
	gate_active = false
	biome_marks82.clear()
	echo_hazards.clear()
	shots.clear()
	enemies.clear()
	gems.clear()
	save_meta()
	state = "title"

func add_biome_mark82(pos82: Vector2, radius82: float, warning82: float, duration82: float, rect82: Rect2 = Rect2()):
	biome_marks82.append({"pos":pos82,"radius":radius82,"warning":warning82,"duration":duration82,"active":false,"tick":0.0,"rect":rect82})

func update_biome82(dt: float):
	if room_clear or gate_active:
		biome_marks82.clear()
		return
	biome_clock82 -= dt
	if biome_clock82<=0.0:
		biome_turn82 += 1
		biome_clock82 = [6.5,7.5,10.0,8.0,8.5][stage] + (2.0 if room == LAST_ZONE83 else 0.0)
		match stage:
			0:
				add_biome_mark82(player,64.0,1.15,0.38)
				add_biome_mark82(safe_spawn(player+Vector2(140.0 if biome_turn82%2==0 else -140.0,0)),52.0,1.35,0.38)
			1:
				var band82 = Rect2(ARENA.position.x,clampf(player.y-38.0,ARENA.position.y,ARENA.end.y-76.0),ARENA.size.x,76.0)
				add_biome_mark82(player,0.0,1.45,0.45,band82)
			2:
				add_biome_mark82(player,88.0,1.25,3.8)
			3:
				var wire82 = Rect2(clampf(player.x-42.0,ARENA.position.x,ARENA.end.x-84.0),ARENA.position.y,84.0,ARENA.size.y) if biome_turn82%2==0 else Rect2(ARENA.position.x,clampf(player.y-42.0,ARENA.position.y,ARENA.end.y-84.0),ARENA.size.x,84.0)
				add_biome_mark82(player,0.0,1.25,1.8,wire82)
			4:
				add_biome_mark82(player,76.0,1.25,0.5)
				add_biome_mark82(safe_spawn(player+Vector2(0,110.0 if biome_turn82%2==0 else -110.0)),72.0,2.3,0.5)
	for mark82 in biome_marks82:
		if not mark82.active:
			mark82.warning -= dt
			if mark82.warning>0.0: continue
			mark82.active = true
			if mark82.radius>0.0: burst(mark82.pos,mark82.radius,BIOME_COLORS82[stage])
		mark82.duration -= dt
		mark82.tick -= dt
		if mark82.tick<=0.0:
			mark82.tick = 0.65 if stage==2 or stage==3 else 10.0
			var inside82: bool = mark82.rect.has_point(player) if mark82.radius<=0.0 else player.distance_to(mark82.pos)<mark82.radius
			if inside82:
				take_damage([9.0,13.0,4.0,6.0,17.0][stage])
				if stage==3: status_slow = maxf(status_slow,1.1)
			if stage==2:
				for foe82 in enemies:
					if foe82.hp>0.0 and not foe82.boss and foe82.p.distance_to(mark82.pos)<mark82.radius:
						foe82.hp = minf(foe82.max,foe82.hp+foe82.max*0.035)
	biome_marks82 = biome_marks82.filter(func(entry82): return not entry82.active or entry82.duration>0.0)

const BIOME_COLORS82 = [Color("ed665a"),Color("e6ba62"),Color("c92f63"),Color("58d8ef"),Color("bd8aff")]
func draw_biome82():
	if room_clear or gate_active: return
	var tint82: Color = BIOME_COLORS82[stage]
	for mark82 in biome_marks82:
		var active82: bool = mark82.active
		var alpha82: float = 0.34 if active82 else 0.12+0.08*sin(anim_time*12.0)
		if mark82.radius>0.0:
			var center82: Vector2 = mark82.pos
			var size82: float = mark82.radius
			draw_target.draw_circle(center82,size82,Color(tint82,alpha82))
			draw_target.draw_arc(center82,size82,0,TAU,64,Color(tint82,0.95),3.0,true)
			for ray82 in range(8):
				var axis82 = Vector2.from_angle(ray82*TAU/8.0+anim_time*(0.5 if stage==4 else 0.0))
				draw_target.draw_line(center82+axis82*(size82-15.0),center82+axis82*size82,Color(tint82,0.9),3.0,true)
			if active82 and stage==0:
				for spike82 in range(9):
					var base82 = center82+Vector2.from_angle(spike82*TAU/9.0)*size82*0.65
					draw_target.draw_colored_polygon(PackedVector2Array([base82+Vector2(-6,5),base82+Vector2(7,5),base82+Vector2(0,-29)]),Color("d4c3ac"))
			if not active82: text_center_fit(center82+Vector2(0,5),"%.1f"%maxf(0.0,mark82.warning),80,18,Color.WHITE)
		else:
			var band82: Rect2 = mark82.rect
			draw_target.draw_rect(band82,Color(tint82,alpha82))
			draw_target.draw_rect(band82,Color(tint82,0.9),false,3.0)
			if active82:
				var along82: bool = band82.size.x>band82.size.y
				for line82 in range(12):
					var shift82: float = float(line82)/11.0
					var start82 = band82.position+Vector2(band82.size.x*shift82,0) if along82 else band82.position+Vector2(0,band82.size.y*shift82)
					var end82 = start82+Vector2(0,band82.size.y) if along82 else start82+Vector2(band82.size.x,0)
					draw_target.draw_line(start82,end82,Color(tint82,0.65),2.0,true)
			else: text_center_fit(band82.get_center(),"위험 · %.1f"%maxf(0.0,mark82.warning),150,18,Color.WHITE)

func update_echo_hazards(dt):
	if room_clear or gate_active or stage!=4 or room != LAST_ZONE83 or echo_record.get("spells",[]).is_empty():
		echo_hazards.clear()
		return
	hazard_clock -= dt
	if hazard_clock<=0.0:
		hazard_clock = 7.0 if stage==2 else 5.5
		var element = int(echo_record.spells[(room+stage)%echo_record.spells.size()].element)
		echo_hazards.append({"p":player,"life":1.0,"element":element,"radius":54.0+stage*5.0})
	for h in echo_hazards:
		h.life -= dt
		if h.life<=0.0:
			if player.distance_to(h.p)<h.radius: take_damage(8.0+stage*2.0)
			burst(h.p,h.radius,COLORS[h.element])
	echo_hazards = echo_hazards.filter(func(h): return h.life>0.0)

func draw_echo_effects():
	for e in enemies:
		if e.boss and e.hp>0:
			world_draw98 = false
			draw_target.draw_set_transform(Vector2.ZERO)
			var bar = Rect2(420,91,440,42)
			panel(bar,Color("d97583"))
			var title = ["지하감옥의 간수","금서의 수호자","피의 대사제","마도 병기","버려진 자신 · "+echo_title()][stage]
			text_center_fit(Vector2(640,109),title,390,15,Color("eed4c6"))
			meter(Rect2(440,116,400,7),e.hp/e.max,Color("d97583"))
			for threshold in ([0.3,0.7] if stage==4 else [0.5]): draw_target.draw_line(Vector2(440+400*threshold,115),Vector2(440+400*threshold,125),Color("f2d5a1"),2)
			world_draw98 = true
			transform83(Vector2.ZERO)
			break
	for h in echo_hazards:
		var c = COLORS[int(h.element)]
		draw_target.draw_circle(h.p,h.radius,Color(c,0.12))
		draw_target.draw_arc(h.p,h.radius,0,TAU,48,Color("ff7885"),2,true)
		draw_target.draw_arc(h.p,h.radius*clampf(h.life,0,1),0,TAU,48,c,2,true)
	for fx in cast_fx:
		var a = clampf(fx.life/0.30,0,1)
		var c = COLORS[int(fx.element)]
		var p0: Vector2 = fx.p-Vector2(0,22)
		draw_target.draw_texture_rect(GLOW_ART,Rect2(p0-Vector2(38,38),Vector2(76,76)),false,Color(c,a*0.5))
		if options84.glow: draw_target.draw_texture_rect(SOFT81,Rect2(fx.p-Vector2(112,82),Vector2(224,164)),false,Color(c,a*0.18))
		for j in range(6):
			var angle = j*TAU/6+anim_time*3
			var v = Vector2.from_angle(angle)*(12+(1-a)*34)
			draw_target.draw_line(p0+v,p0+v*1.3,Color(c,a),2,true)

func wrap_ui(value: String, width: float, size: int) -> Array:
	var lines: Array = []
	var line = ""
	for i in range(value.length()):
		var ch = value.substr(i,1)
		if font.get_string_size(line+ch,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>width and not line.is_empty():
			lines.append(line.strip_edges())
			line = ""
		line += ch
	if not line.is_empty(): lines.append(line.strip_edges())
	return lines

func echo_title() -> String:
	var ss: Array = echo_record.get("spells",[])
	if ss.is_empty(): return "최초의 분신"
	var primary = clampi(int(ss[0].element),0,3)
	return ["화염의 폭군","영겁의 빙결자","천둥의 지배자","맹독의 군주"][primary]+(" · 복합 계승" if echo_sources.size()>1 else "")

func north_gate_cell(x: int, y: int) -> bool:
	if y != 0 or room!=LAST_ZONE83 or not 2 in doors: return false
	var center_x = 120+x*40
	if room == LAST_ZONE83: return abs(center_x-640)<61
	return abs(center_x-400)<61 or abs(center_x-880)<61


const SPELL_ATLAS = preload("res://art/projectile44.png")
const IMPACT_ATLAS = preload("res://art/impact44.png")

func add_spell_visual(p: Vector2, element: int, kind: String, radius: float, duration: float, direction: Vector2 = Vector2.RIGHT):
	if spell_visuals.size() >= 96: spell_visuals.pop_front()
	spell_visuals.append({"p":p,"element":element,"kind":kind,"radius":radius,"life":duration,"duration":duration,"direction":direction})

func draw_element_sprite(p: Vector2, element: int, size: float, angle: float, alpha: float):
	transform83(p,angle,Vector2.ONE)
	var frame = int(anim_time*20.0)%8
	draw_target.draw_texture_rect_region(SPELL_ATLAS,Rect2(Vector2(-size/2,-size/2),Vector2(size,size)),Rect2(frame*128,clampi(element,0,3)*128,128,128),Color(1,1,1,alpha))
	transform83(Vector2.ZERO)

func draw_spell_projectile(shot: Dictionary):
	var p: Vector2 = shot.p
	var d: Vector2 = shot.v.normalized()
	var element = clampi(int(shot.get("element",0)),0,3)
	var color: Color = shot.color
	var spell: Dictionary = shot.get("spell",{})
	var power = int(spell.get("power",1))
	var size = clampf(62.0+power*4.0+8.0*clampi(power-2,0,3),62.0,132.0) if not shot.hostile else 46.0
	if element == 2 and not shot.hostile:
		var direction := basis98().basis_xform(d).normalized()
		var rotation := direction.angle() - Vector2(-0.64, 0.77).angle()
		var spear_size := Vector2(size * 0.88, size * 1.35)
		var cast_height := lerpf(62.0, 12.0, smoothstep(0.0, 0.17, 1.7 - float(shot.life)))
		draw_target.draw_set_transform(project98(p) - Vector2(0, cast_height), rotation)
		draw_atlas_cell(STORM_EFFECTS, Vector2i(1, 0), Rect2(-spear_size * Vector2(0.14, 0.90), spear_size), Color(1, 1, 1, 0.93))
		transform83(Vector2.ZERO)
		return
	var length = size*1.15
	for j in range(3,0,-1):
		var t = float(j)/3.0
		var tp = p-d*length*t
		draw_target.draw_texture_rect(GLOW_ART,Rect2(tp-Vector2.ONE*size*(0.16+0.05*j),Vector2.ONE*size*(0.32+0.10*j)),false,Color(color,0.10*(1.0-t)))
		draw_element_sprite(tp,element,size*(0.78-t*0.38),d.angle(),0.24*(1.0-t))
	draw_target.draw_texture_rect(GLOW_ART,Rect2(p-Vector2.ONE*size*0.72,Vector2.ONE*size*1.44),false,Color(color,0.32))
	draw_element_sprite(p,element,size*0.72,d.angle(),0.85)
	if not shot.hostile:
		transform83(p-d*size*0.23,d.angle(),Vector2.ONE)
		draw_target.draw_texture_rect(BOLTS92[element],Rect2(Vector2(-size*0.77,-size*0.36),Vector2(size*1.54,size*0.72)),false)
		transform83(Vector2.ZERO)
	if element==2:
		draw_bolt_branch(p-d*110.0,p,color,0.35,3.0)
	elif element==0:
		impact_sprite(p,element,size*0.95,0.18,0.38,d.angle())
	elif element==1:
		draw_target.draw_arc(p,size*0.34,0,TAU,28,Color(color,0.55),1.3,true)
	else:
		for i in range(3):
			var a = anim_time*2.5 + i*TAU/3.0
			draw_target.draw_circle(p+Vector2.from_angle(a)*(size*0.12),3.0+i,Color(color,0.22))
	if shot.hostile:
		draw_target.draw_arc(p,float(shot.r)+5.0,0,TAU,24,Color("ff7788"),2.0,true)
		draw_target.draw_circle(p,3.0,Color("ffe4dd"))

func fx50(atlas: Texture2D,p: Vector2,element: int,size: float,t: float,alpha: float):
	var frame = clampi(int(t*8.0),0,7)
	draw_target.draw_texture_rect_region(atlas,Rect2(p-Vector2.ONE*size/2,Vector2.ONE*size),Rect2(frame*128,element*128,128,128),Color(1,1,1,alpha))

func impact_sprite(p: Vector2, element: int, size: float, t: float, alpha: float, angle: float=0.0):
	transform83(p,angle,Vector2.ONE)
	var frame = clampi(int(t*8.0),0,7)
	draw_target.draw_texture_rect_region(IMPACT_ATLAS,Rect2(-Vector2.ONE*size/2,Vector2.ONE*size),Rect2(frame*128,clampi(element,0,3)*128,128,128),Color(1,1,1,alpha))
	transform83(Vector2.ZERO)

func draw_bolt_branch(p: Vector2, q: Vector2, c: Color, fade: float, width: float):
	var delta = q-p
	var pts = PackedVector2Array([p])
	for j in range(1,9):
		var f = float(j)/9.0
		pts.append(p+delta*f+delta.normalized().orthogonal()*sin(j*17.3+floor(anim_time*28.0)*2.7)*minf(19.0,delta.length()*0.17)*sin(f*PI))
	pts.append(q)
	draw_target.draw_polyline(pts,Color(c,fade*0.20),width*4.0,true)
	draw_target.draw_polyline(pts,Color(c,fade*0.8),width*1.5,true)
	draw_target.draw_polyline(pts,Color(1,0.97,0.85,fade),width*0.55,true)
	for j in [2,5,7]:
		var start = pts[j]
		var end = start+delta.normalized().rotated(0.75 if j%2==0 else -0.75)*minf(42.0,delta.length()*0.23)
		draw_target.draw_polyline(PackedVector2Array([start,start.lerp(end,0.55)+Vector2(4,-6),end]),Color(c,fade*0.7),1.8,true)

func storm_envelope(phase: float) -> float:
	return smoothstep(0.0, 0.12, phase) * (1.0 - smoothstep(0.44, 1.0, phase))

func draw_storm_field(center: Vector2, radius: float, phase: float):
	var strength := storm_envelope(phase)
	var violet := Color("a55aff")
	var hot := Color("f4dcff")
	var extent := minf(radius, 185.0)
	var spin := phase * TAU
	draw_target.draw_texture_rect(GLOW_ART, Rect2(center - Vector2.ONE * extent * 1.75, Vector2.ONE * extent * 3.5), false, Color(violet, strength * 0.56))
	for sector in range(8):
		var angle := sector * TAU / 8.0 + spin * 0.08
		draw_target.draw_arc(center, radius, angle + 0.10, angle + 0.64, 9, Color(violet, strength * 0.62), 1.5, true)
		var direction := Vector2.from_angle(angle)
		var glyph := center + direction * radius
		draw_target.draw_line(glyph - direction * 5.0, glyph + direction * 4.0, Color(hot, strength * 0.65), 1.4, true)
	draw_target.draw_arc(center, radius * (0.72 + phase * 0.28), 0, TAU, 48, Color(hot, strength * 0.33), 1.2, true)
	var eye := Vector2(0, -extent * 0.25)
	var pulse := 0.86 + 0.14 * sin(phase * PI)
	var diameter := extent * 1.40 * pulse
	var crescent_size := Vector2(extent * 2.05, extent * 1.04)
	for arm in range(2):
		var rotation := spin * 0.45 + arm * PI
		upright98(center, rotation, Vector2(1.0, 0.62))
		draw_atlas_cell(STORM_EFFECTS, Vector2i(1, 1), Rect2(-crescent_size * 0.5, crescent_size), Color(1, 1, 1, strength * 0.52))
	upright98(center, -spin * 0.23, Vector2(1.0, 0.85))
	var core_center := eye.rotated(spin * 0.23)
	var core_size := Vector2.ONE * diameter
	draw_atlas_cell(STORM_EFFECTS, Vector2i.ZERO, Rect2(core_center - core_size * 0.5, core_size), Color(1, 1, 1, strength))
	upright98(center)
	for strike in range(3):
		var flight := clampf((phase - 0.06 - strike * 0.10) / 0.42, 0.0, 1.0)
		var motion := sin(flight * PI) * strength
		var landing := Vector2((strike - 1) * extent * 0.65, (strike % 2) * extent * 0.27)
		var impact := clampf((flight - 0.76) / 0.24, 0.0, 1.0)
		if impact > 0.0:
			var cloud_size := Vector2(58, 44) * (0.65 + impact * 0.75)
			draw_atlas_cell(STORM_EFFECTS, Vector2i(0, 1), Rect2(landing - cloud_size * 0.5, cloud_size), Color(1, 1, 1, strength * (1.0 - impact)))
		if motion <= 0.01:
			continue
		var head := landing + Vector2(128, -245) * pow(1.0 - flight, 1.7)
		var bolt_size := Vector2(77, 137) * (0.82 + flight * 0.24)
		draw_atlas_cell(STORM_EFFECTS, Vector2i(1, 0), Rect2(head - bolt_size * Vector2(0.14, 0.9), bolt_size), Color(1, 1, 1, motion))
	var particle_count: int = [8, 16, 26][int(options84.particles)]
	for i in range(particle_count):
		var angle := i * 2.39996 - spin
		var drift := fposmod(phase * 1.56 + i * 0.173, 1.0)
		var offset := Vector2.from_angle(angle) * Vector2(1.0, 0.52) * extent * (0.31 + drift * 0.97)
		var spark := eye + offset - Vector2(0, drift * drift * 23.0)
		draw_target.draw_line(spark, spark - offset.normalized() * (3.0 + drift * 7.0), Color(hot, strength * (1.0 - drift)), 1.4, true)
	transform83(Vector2.ZERO)

func draw_spell_visual(v: Dictionary):
	var p: Vector2 = v.p
	var element = int(v.element)
	var c: Color = COLORS[element]
	var t = clampf(1.0-float(v.life)/float(v.duration),0.0,1.0)
	var fade = pow(1.0-t,0.65)
	var r = float(v.radius)
	if v.kind=="link":
		draw_bolt_branch(p,p+Vector2(v.direction),c,fade,4.0)
		return
	if v.kind=="cast":
		var ring86: float = 15.0+t*24.0
		draw_target.draw_arc(p,ring86,anim_time*1.6,anim_time*1.6+TAU*0.8,40,Color(c.lightened(0.3),fade*0.65),1.5,true)
		for rune86 in range(6):
			var ray86: Vector2 = Vector2.from_angle(float(rune86)*TAU/6.0+anim_time*1.6)
			draw_target.draw_line(p+ray86*(ring86-3.0),p+ray86*(ring86+3.0),Color(c,fade*0.75),1.5,true)
		draw_target.draw_texture_rect(GLOW_ART,Rect2(p-Vector2(56,56),Vector2(112,112)),false,Color(c,fade*0.25))
		fx50(CAST50,p,element,78.0,t,fade)
		return
	if v.kind in ["impact","death"]:
		draw_target.draw_texture_rect(GLOW_ART,Rect2(p-Vector2.ONE*r*1.1,Vector2.ONE*r*2.2),false,Color(c,fade*0.16))
		if element == 2 and v.kind == "impact":
			upright98(p)
			var shock_size: Vector2 = Vector2.ONE * r * (1.5 + t * 2.1)
			draw_atlas_cell(STORM_EFFECTS, Vector2i(0, 1), Rect2(-shock_size * 0.5, shock_size), Color(1, 1, 1, fade))
			transform83(Vector2.ZERO)
		else:
			impact_sprite(p,element,r*3.4,t,fade)
		for j96 in range(8 if options84.particles>0 else 4):
			var a96: float = float(j96)*TAU/8.0+p.x*0.01
			var d96: Vector2 = Vector2.from_angle(a96)
			var q96: Vector2 = p+d96*r*(0.35+t*1.5)
			match element:
				0: draw_target.draw_line(q96-d96*(8.0+12.0*fade),q96,Color(c.lightened(0.4),fade*0.75),2.0,true)
				1:
					var side96: Vector2 = d96.orthogonal()*3.0
					draw_target.draw_colored_polygon(PackedVector2Array([q96+d96*9.0,q96+side96,q96-d96*5.0,q96-side96]),Color(c.lightened(0.35),fade*0.75))
				2:
					if j96%2==0: draw_bolt_branch(p,q96,c,fade*0.65,2.0)
				3: draw_target.draw_texture_rect(SOFT81,Rect2(q96-Vector2.ONE*10.0,Vector2.ONE*20.0),false,Color(c,fade*0.35))
		if t<0.65:
			var shock: float = t/0.65
			draw_target.draw_arc(p,r*(0.45+shock*1.5),0,TAU,36,Color(c.lightened(0.45),(1.0-shock)*0.64),2.0,true)
		return
	if v.kind == "field" and element == 2:
		draw_storm_field(p, r, t)
		return
	var area = v.kind in ["field","orbit"]
	if not area: return
	draw_target.draw_texture_rect(GLOW_ART,Rect2(p-Vector2.ONE*r*1.12,Vector2.ONE*r*2.24),false,Color(c,fade*0.28))
	for ring in range(2):
		draw_target.draw_arc(p,r*(1.0+0.08*ring),0,TAU,64,Color(c,fade*(0.28-ring*0.08)),1.5+ring,true)
	var count = 8 if v.kind=="orbit" else 7
	for j in range(count):
		var a = TAU*float(j)/float(count)+t*(2.8 if v.kind=="orbit" else 0.35)
		var q = p+Vector2.from_angle(a)*r*(0.82 if v.kind=="orbit" else 0.35+0.55*t)
		impact_sprite(q,element,76.0 if v.kind=="field" else 58.0,t,fade,a)
	if v.kind=="field":
		for j in range(3):
			draw_target.draw_arc(p,r*(0.44+j*0.22+t*0.08),0,TAU,42,Color(c,fade*(0.18-j*0.04)),1.2,true)
		fx50(FIELD50,p,element,r*2.0,t,fade)
		if element==0:
			for arm99 in range(3):
				var trail99: PackedVector2Array = PackedVector2Array()
				for seg99 in range(32):
					var f99: float = float(seg99)/31.0
					var angle99: float = float(arm99)*TAU/3.0+f99*TAU*0.83+anim_time*3.0
					trail99.append(p+Vector2.from_angle(angle99)*r*(0.14+f99*0.82))
				draw_target.draw_polyline(trail99,Color(c,fade*0.13),8.0,true)
				draw_target.draw_polyline(trail99,Color(c.lightened(0.45),fade*0.68),2.0,true)


func mastery(build: Array) -> Array:
	var counts = [0,0,0,0]
	for sp in build:
		counts[clampi(int(sp.get("element",0)),0,3)] += int(sp.get("power",1))
	if perk(5) and not build.is_empty(): counts[int(build[0].element)] += 2
	if perk(6):
		for i in range(4): counts[i] += 1
	return counts

func available_ults(build: Array) -> Array:
	var counts = mastery(build)
	var result: Array = []
	for i in range(15):
		var recipe = ULT_RECIPES[i]
		var req = 5 if recipe.size()==1 else 3
		var ok = true
		for el in recipe:
			if counts[el]<req: ok = false
		if ok: result.append(i)
	return result

func ultimate_kind(build: Array) -> int:
	var options = available_ults(build)
	if equipped_ult in options: return equipped_ult
	return -1 if options.is_empty() else int(options[0])

func migrate_ults(record: Dictionary):
	if int(record.get("ultimate_version",1))>=2: return
	var mapping = [4,1,3,9,14]
	var converted: Array = []
	for u in record.get("ultimates",[]):
		if int(u)>=0 and int(u)<5: converted.append(mapping[int(u)])
	record["ultimates"] = converted
	record["ultimate_version"] = 2

func use_ultimate():
	var u = ultimate_kind(spells)
	if u<0 or ult_cooldown>0.0 or room_clear or gate_active or enemies.is_empty(): return
	ult_uses += 1
	ult_cooldown = ULT_CD[u]*maxf(0.5,1.0-0.024*rank46(29)-(0.35 if perk(28) else 0.0))
	ult_last = u
	ult_fx = 1.25
	impact_pulse = 1.0
	hit_pause81 = 0.065
	hit_pause_cd81 = 0.5
	spawn_motes81(player,COLORS[ULT_ELEMENTS[u]],24,true)
	if not u in ult_history: ult_history.append(u)
	var recipe: Array = ULT_RECIPES[u]
	var counts = mastery(spells)
	var power = 0.0
	for el in recipe: power += float(counts[el])
	var damage = (70.0+power*7.0)*effective_damage85()*[0.95,1.20,1.55,1.90][recipe.size()-1]
	damage *= (1.0+0.03*rank46(28)+(0.12 if perk(7) and recipe.size()>1 else 0.0)+(0.55 if perk(31) else 0.0))
	var radius = (1000.0 if 1 in recipe or recipe.size()==4 else 350.0)*(1.0+0.04*rank46(30))
	var duration_mult = 1.0+0.04*rank46(31)
	for e in enemies:
		if e.hp<=0 or e.p.distance_to(player)>radius: continue
		e.hp -= damage*(0.55 if e.boss else 1.0)
		e.flash = 0.20
		if 1 in recipe and not e.boss: e["freeze"] = 3.0*duration_mult
		if 3 in recipe: e.poison = 5.0*duration_mult; e.slow = 4.0*duration_mult
		if 0 in recipe: e.burn = 4.0*duration_mult
		for el in recipe:
			add_spell_visual(e.p,el,"impact",42.0,0.65)
		if 2 in recipe: add_spell_visual(player,2,"link",1.0,0.55,e.p-player)
		if recipe.size()>1:
			for other in enemies:
				if other!=e and other.hp>0 and other.p.distance_to(e.p)<65: other.hp -= damage*0.08
	for i in range(12):
		var q = player+Vector2.from_angle(i*TAU/12.0)*minf(radius,230.0)*0.75
		if on_floor(q): add_spell_visual(q,recipe[i%recipe.size()],"field",85.0,1.0)
	sfx("boss")

func update_ultimate_echo(dt):
	if stage!=4 or room_clear or gate_active or not boss_spawned or boss_phase==0 or phase_guard>0.0: return
	var inherited: Array = echo_record.get("ultimates",[])
	if inherited.is_empty(): return
	if echo_ult_warning>0.0:
		echo_ult_warning -= dt
		if echo_ult_warning<=0.0:
			if player.distance_to(echo_ult_pos)<180.0: take_damage(28.0)
			for el in ULT_RECIPES[echo_ult_kind]:
				add_spell_visual(echo_ult_pos,el,"field",180.0,0.85)
		return
	echo_ult_timer -= dt
	if echo_ult_timer<=0.0:
		echo_ult_timer = 16.0
		echo_ult_kind = clampi(int(inherited[int(elapsed)%inherited.size()]),0,14)
		echo_ult_pos = player
		echo_ult_warning = 1.4

func draw_ultimate_visual():
	if echo_ult_warning>0.0:
		var c = COLORS[ULT_ELEMENTS[echo_ult_kind]]
		draw_target.draw_circle(echo_ult_pos,180.0,Color(c,0.12))
		draw_target.draw_arc(echo_ult_pos,180.0,0,TAU,96,Color("ff8295"),3,true)
		draw_target.draw_arc(echo_ult_pos,180.0*echo_ult_warning/1.4,0,TAU,96,c,4,true)
		text_center_fit(echo_ult_pos-Vector2(0,28),ULT_NAMES[echo_ult_kind],240,20,c)
	if ult_fx<=0.0 or ult_last<0: return
	var t = 1.0-ult_fx/1.25
	var tint = Color("d7a6ff") if ult_last==14 else COLORS[ULT_ELEMENTS[ult_last]]
	for i in range(4):
		var radius = 36.0+t*220.0+i*12.0
		draw_target.draw_arc(player,radius,anim_time+i,anim_time+i+TAU*0.86,80,Color(tint,(1.0-t)*0.7),3,true)
	for i in range(12):
		var angle = i*TAU/12.0+anim_time*2.0
		var q = player+Vector2.from_angle(angle)*(60.0+t*180.0)
		fx50(ULT50,q,ULT_RECIPES[ult_last][i%ULT_RECIPES[ult_last].size()],156.0,t,1.0-t)
		if 2 in ULT_RECIPES[ult_last]: draw_bolt_branch(q-Vector2(0,210),q,tint,1.0-t,5.0)
	world_draw98 = false
	draw_target.draw_set_transform(Vector2.ZERO)
	text_center_fit(Vector2(640,605),ULT_NAMES[ult_last],480,30,Color(tint,1.0-t*0.6))
	world_draw98 = true
	transform83(Vector2.ZERO)


func grimoire_rect(i: int) -> Rect2:
	return Rect2(35+(i%3)*410,154+floori(float(i)/3.0)*98,390,90)

func draw_grimoire():
	draw_menu_backdrop()
	centered(52,"금단의 마도서 · 15가지 궁극기",34,Color("e2e5ec"))
	centered(82,"단일 속성 5 / 복합 속성 각각 3 · 클릭 장착 · SPACE 발동",18,Color("bcb5ad"))
	var counts = mastery(spells) if grimoire_return!="title" else [0,0,0,0]
	for el in range(4):
		var q = Vector2(270+el*245,117)
		ui_icon(q,ko(ELEMENTS[el]),30)
		label_at(q+Vector2(23,6),"%s %d"%[ko(ELEMENTS[el]),counts[el]],18,COLORS[el])
	var unlocked = available_ults(spells) if grimoire_return!="title" else []
	for i in range(15):
		var r = grimoire_rect(i)
		var recipe = ULT_RECIPES[i]
		var req = 5 if recipe.size()==1 else 3
		var col = COLORS[recipe[0]]
		panel(r,col if i in unlocked or grimoire_return=="title" else Color("615e65"))
		label_fit(r.position+Vector2(12,25),ULT_NAMES[i],260,19,col)
		label_fit(r.position+Vector2(12,47),ULT_DETAILS[i],240,13,Color("c6b898"))
		var parts: PackedStringArray = []
		for el in recipe: parts.append("%s %d/%d"%[ko(ELEMENTS[el]),mini(counts[el],req),req])
		label_fit(r.position+Vector2(12,73),"  ".join(parts),365,14,Color("d5c9b7"))
		var status = "%d초"%int(ULT_CD[i])
		if grimoire_return!="title": status += " · "+("장착" if i==ultimate_kind(spells) else ("선택" if i in unlocked else "잠김"))
		label_fit(r.position+Vector2(268,25),status,110,13,Color("e2e5ec"))
	centered(676,"G / ESC · 돌아가기   |   재사용 대기시간은 교체해도 유지",18,Color("d5c6a5"))

func closest_recipe() -> Array:
	var best = [0,0,5]
	var missing = 999
	var counts = mastery(spells)
	for i in range(15):
		var recipe = ULT_RECIPES[i]
		var req = 5 if recipe.size()==1 else 3
		var matched = 0
		for el in recipe: matched += mini(counts[el],req)
		var total = recipe.size()*req
		if total-matched<missing:
			missing = total-matched
			best = [i,matched,total]
	return best


func reforge_price() -> int:
	if perk(32) and reforge_count==0: return 0
	return roundi(shop_price([150,225,350,500,750][mini(reforge_count,4)])*(1.0-0.05*rank46(36)))

func prepare_reforge(i: int):
	reforge_slot = i
	reforge_element_choice = -1
	state = "reforge_element"

func choose_reforge_element(el: int):
	if reforge_slot<0 or reforge_slot>=spells.size(): return
	reforge_element_choice = el
	state = "reforge_shape"

func commit_reforge_shape(shape: String):
	if reforge_slot<0 or reforge_slot>=spells.size() or gold<reforge_price() or reforge_element_choice<0: return
	var previous = spells[reforge_slot]
	if int(previous.element)==reforge_element_choice and str(previous.shape)==shape: return
	gold -= reforge_price()
	reforge_count += 1
	var inherited_level = maxi(1,floori(float(previous.power)*(0.75+0.05*rank46(37))))
	spells[reforge_slot] = {"element":reforge_element_choice,"shape":shape,"power":inherited_level,"clock":0.0,"effect":"None"}
	if perk(33):
		for effect in ["Blast","Chain","Leech"]:
			if has_trait(previous,"effect",effect):
				add_trait(spells[reforge_slot],"effect",effect)
				break
	equipped_ult = ultimate_kind(spells)
	known_ults = available_ults(spells)
	if pending_door>=0 and pending_door<services.size(): services[pending_door] = ""
	pending_door = -1
	state = "play"
	sfx("reward")

func rank46(i: int) -> int:

	return int(meta.ranks[i]) if i<meta.ranks.size() else 0

func perk(i: int) -> bool:
	return i in active_perks

func gain_gold(amount: int):
	gold_fraction += amount*(1.0+0.05*rank46(18)+(1.0 if perk(29) else 0.0))
	var whole = floori(gold_fraction)
	gold += whole
	gold_fraction -= whole

func shop_price(amount: int) -> int:
	return roundi(amount*(1.0-0.04*rank46(33)+(0.30 if perk(29) else 0.0)))

func meta_price(i: int) -> int:
	var base = 30 if i<6 else (90 if META_CAP[i]<=2 else 45)
	return roundi(base*[1.0,1.6,2.6,4.2,6.8][mini(rank46(i),4)])

func meta_rect(i: int) -> Rect2:
	return Rect2(170+(i%2)*475,177+floori(i/2.0)*96,465,83)

func perk_rect(i: int) -> Rect2:
	return Rect2(120+(i%2)*525,275+floori(i/2.0)*74,515,66)

func perk_budget() -> int:
	return 6 if int(meta.hard_wins)>0 else (4 if int(meta.wins)>0 else 3)

func perk_points() -> int:
	var n = 0
	for i in meta.equipped46: n += PERK_COST[int(i)]
	return n

func perk_price(i: int) -> int:
	return PERK_COST[i]+1

func perk_requirement(i: int) -> String:
	match i:
		0,1,2,3:
			if not [0,1,3,7][i] in meta.used_ults: return "해당 궁극기 사용"
		7:
			if not meta.four_element_win: return "4속성 클리어"
		15:
			if int(meta.hard_wins)==0: return "악몽 클리어"
		16:
			if not meta.low_hp_win: return "체력 10% 이하 승리"
		28:
			if meta.used_ults.size()<15: return "궁극기 15종 사용"
		30:
			if int(meta.highest_spell)<15: return "마법 Lv.15 달성"
		31:
			if not meta.paradox_win: return "역설 사용 후 승리"
	return ""

func toggle_perk(i: int):
	if i in meta.equipped46:
		meta.equipped46.erase(i)
		save_meta()
		return
	if not i in meta.perks46:
		var requirement = perk_requirement(i)
		if requirement!="": menu_notice = requirement; return
		if int(meta.cores)<perk_price(i): menu_notice = "비전 핵 부족"; return
		meta.cores -= perk_price(i)
		meta.perks46.append(i)
		menu_notice = "특전 해금 완료"
	if i<4 and meta.equipped46.any(func(x): return int(x)<4):
		menu_notice = "속성 계승 특전은 하나만 장착 가능"
	elif perk_points()+PERK_COST[i]>perk_budget():
		menu_notice = "장착 포인트 부족 · 다른 특전을 해제하세요"
	else:
		meta.equipped46.append(i)
		menu_notice = "특전 장착 완료"
	save_meta()


func transform83(pos: Vector2, angle: float = 0.0, scaling: Vector2 = Vector2.ONE):
	if world_draw98:
		var local98: Transform2D = Transform2D(angle,scaling,0.0,pos)
		var ground98: Transform2D = Transform2D(ISO_X98,ISO_Y98,project98(Vector2.ZERO))
		draw_target.draw_set_transform_matrix(ground98*local98)
	else:
		draw_target.draw_set_transform(pos+draw_offset83,angle,scaling)

func announce83(message: String):
	notice83 = message
	notice_time83 = 3.0

func gimmick_position83() -> Vector2:
	return Vector2(640,390)

func interact83():
	if collecting or gate_active: return
	if room_clear:
		for i83 in range(services.size()):
			if services[i83]!="" and player.distance_to(door_pos(i83+3))<65.0:
				open_service(services[i83])
				return
	if replay_id>=0 or room==LAST_ZONE83 or (room%2!=0 and stage!=3): return
	if player.distance_to(gimmick_position83())>95.0: return
	if gimmick_used83:
		announce83("이미 사용한 장치입니다")
		return
	if stage in [0,3,4] and room_clear:
		announce83("전투 중에만 작동할 수 있습니다")
		return
	if stage in [1,2] and not room_clear:
		announce83("주변 적을 먼저 섬멸하세요")
		return
	match stage:
		0,4:
			spawn_enemy(false)
			var foe83: Dictionary = enemies[-1]
			foe83.p = CELLBLOCK_CAGE if is_intro_cellblock() else Vector2(640,330)
			if not foe83.elite: foe83.hp *= 2.8
			foe83.max = foe83.hp
			foe83.elite = true
			foe83["trial83"] = true
			if stage==4: foe83.type = "Echo"
			gimmick_used83 = true
			announce83("봉인 해제 · 정예 도전" if stage==0 else "기억의 분신 출현")
		1:
			pending_door = -1
			special_offer83 = true
			offer = [{"name":"파멸의 금서","desc":"공격 +30%p / 적 이동 배율 +12%p","cost":0,"id":"book_power"},{"name":"시간의 금서","desc":"시전 +28%p / 공격 -12%p","cost":0,"id":"book_haste"},{"name":"희생의 금서","desc":"모든 마법 위력 +1 / 최대 체력 -15%","cost":0,"id":"book_life"}]
			state = "service"
		2:
			pending_door = -1
			special_offer83 = true
			offer = [{"name":"피의 회복","desc":"체력 30 회복","cost":0,"essence83":8,"id":"blood_heal"},{"name":"생명의 의식","desc":"이번 회차 최대 체력 +10","cost":0,"essence83":14,"id":"blood_max"},{"name":"희생의 의식","desc":"현재 체력 -20 / 선택 마법 위력 +1","cost":0,"essence83":10,"id":"blood_power"}]
			state = "service"
		3:
			var el83: int = room%4
			var center83: Vector2 = gimmick_position83()
			for foe83 in enemies:
				if foe83.p.distance_to(center83)<260.0:
					foe83.hp -= foe83.max*(0.18 if foe83.elite else 0.60)
					if el83==1: foe83["freeze"] = 2.0
					if el83==3: foe83.poison = 4.0
					if el83==0: foe83.burn = 3.0
					if el83==2:
						foe83.hp -= foe83.max*0.08
						add_spell_visual(foe83.p,2,"hit",50.0,0.35)
			add_spell_visual(center83,el83,"field",260.0,1.0)
			gimmick_used83 = true
			announce83(ko(ELEMENTS[el83])+" 발전기 작동")

func draw_gimmick83():
	if room==LAST_ZONE83 or (room%2!=0 and stage!=3): return
	var p83: Vector2 = gimmick_position83()
	var c83: Color = BIOME_COLORS82[stage] if not gimmick_used83 else Color("77737d")
	draw_target.draw_texture_rect(GLOW_ART,Rect2(p83-Vector2(55,55),Vector2(110,110)),false,Color(c83,0.26))
	draw_prop96(["cage","lectern","altar","generator","mirror"][stage],p83+Vector2(0,14),88.0,100.0,Color.WHITE if not gimmick_used83 else Color(0.48,0.48,0.55))
	draw_target.draw_arc(p83,32,0,TAU,48,c83,2,true)
	draw_target.draw_arc(p83,24,anim_time,anim_time+PI,32,c83,2,true)
	if player.distance_to(p83)<150.0: text_center_fit(p83+Vector2(0,-90),ko(ELEMENTS[room%4])+" 발전기" if stage==3 else GIMMICK83[stage],190,15,c83)
	if player.distance_to(p83)<95.0:
		text_center_fit(p83+Vector2(0,52),"사용 완료" if gimmick_used83 else ("E · 상호작용 / 정수 %d"%essence83 if stage==2 else "E · 상호작용"),220,15,c83)

func draw_cellblock_gate(center: Vector2, axis: Vector2, half_width: float):
	var start := project98(center - axis * half_width)
	var finish := project98(center + axis * half_width)
	draw_target.draw_set_transform(Vector2.ZERO)
	draw_ironwork_face(start, finish, 64.0, CELLBLOCK_RAIL_REGION, Color(0.87, 0.81, 0.86))
	var shoulder := (finish - start).normalized() * 14.0
	var proximity := smoothstep(22.0, 112.0, player.distance_to(center))
	draw_ironwork_face(start - shoulder, finish + shoulder, 103.0, CELLBLOCK_ARCH_REGION, Color(0.83, 0.82, 0.91, lerpf(0.52, 1.0, proximity)))
	var lock := start.lerp(finish, 0.5) - Vector2(0, 25)
	draw_target.draw_texture_rect(GLOW_ART, Rect2(lock - Vector2(18, 18), Vector2(36, 36)), false, Color("d276b6", 0.48))
	draw_target.draw_colored_polygon(PackedVector2Array([lock + Vector2(0, -6), lock + Vector2(5, 0), lock + Vector2(0, 6), lock + Vector2(-5, 0)]), Color("c17b9d"))
	transform83(Vector2.ZERO)

func draw_connections83(layers: Array):
	if replay_id<0 and room_clear and not collecting:
		for edge86 in links86:
			var here86: int = node86()
			if here86!=edge86.x and here86!=edge86.y: continue
			var target86: int = edge86.y if here86==edge86.x else edge86.x
			if unlocked86(here86,target86): continue
			var dir86: Vector2 = Vector2(world86[target86]-world86[here86])
			var seal_pos86: Vector2 = Vector2(640,390)+dir86*Vector2(495,200)
			draw_target.draw_arc(seal_pos86,22,0,TAU,32,Color("c46b79"),2,true)
			text_center_fit(seal_pos86-Vector2(0,30),"봉인 %d / 4"%mini(4,seals86.size()),160,14,Color("c46b79"))
	for direction85 in DIR85:
		var adjacent85: int = neighbor85(direction85)
		if adjacent85<0: continue
		var passage_open: bool = room_clear and not collecting
		for lane85 in range(2):
			var horizontal85: bool = direction85.x!=0
			var start85: Vector2
			var size85: Vector2
			var gate85: Vector2
			if horizontal85:
				var y85: float = 270.0+float(lane85)*160.0
				start85 = Vector2(1180 if direction85.x>0 else -100,y85)
				size85 = Vector2(200,80)
				gate85 = Vector2(1180 if direction85.x>0 else 100,y85+40)
			else:
				var x85: float = 380.0+float(lane85)*400.0
				start85 = Vector2(x85,630 if direction85.y>0 else -90)
				size85 = Vector2(120,240)
				gate85 = Vector2(x85+60,630 if direction85.y>0 else 150)
			if not passage_open:
				# Keep a visible threshold without revealing the neighboring chamber.
				var near_size := Vector2(40, 80) if horizontal85 else Vector2(120, 40)
				if direction85.x < 0: start85.x += size85.x - near_size.x
				if direction85.y < 0: start85.y += size85.y - near_size.y
				size85 = near_size
			for ix85 in range(ceili(size85.x/40.0)):
				for iy85 in range(ceili(size85.y/40.0)):
					draw_target.draw_texture_rect_region(FLOOR_ART,Rect2(start85+Vector2(ix85*40,iy85*40),Vector2(40,40)),Rect2(((ix85+iy85)%8)*320,stage*320,320,320))
			var side85: Vector2 = Vector2(-direction85.y,direction85.x)
			if not room_clear or collecting:
				if stage == 0 and room == 0:
					layers.append({"y": depth98(gate85), "kind": "cellblock_gate", "data": gate85, "axis": side85, "half_width": 40.0 if horizontal85 else 60.0})
				else:
					draw_target.draw_line(gate85-side85*(40.0 if horizontal85 else 60.0),gate85+side85*(40.0 if horizontal85 else 60.0),Color("c45a60"),4,true)
			else:
				var entry85: Vector2 = gate85-Vector2(direction85)*34.0
				var c85: Color = Color("72cbb2") if lane85==0 else Color("e1bc70")
				var label85: String = THEMES[region86(adjacent85)] if region86(adjacent85)!=stage else ("보스" if adjacent85%5==LAST_ZONE83 else ("탐험 완료" if cleared83.has(adjacent85) else ("일반" if lane85==0 else "정예")))
				var arrow85: Vector2 = Vector2(direction85)*12.0
				draw_target.draw_polyline(PackedVector2Array([entry85-arrow85+side85*8,entry85,entry85-arrow85-side85*8]),c85,2,true)
				if player.distance_to(entry85)<200.0: text_center_fit(entry85-Vector2(0,24),label85,140,14,c85)

func volume_db84(value84: int) -> float:
	return -80.0 if value84<=0 else linear_to_db(float(value84)/100.0)

func load_settings84():
	var cfg84: ConfigFile = ConfigFile.new()
	if cfg84.load(SETTINGS84)==OK:
		for key84 in options84.keys():
			var stored84 = cfg84.get_value("options",key84,options84[key84])
			if typeof(stored84)==typeof(options84[key84]): options84[key84] = stored84
	options84.resolution = clampi(int(options84.resolution),0,RES84.size()-1)
	options84.mode = clampi(int(options84.mode),0,2)
	options84.particles = clampi(int(options84.particles),0,2)
	for key84 in ["master","music","sfx"]: options84[key84] = clampi(int(options84[key84]),0,100)
	applied_display842 = Vector2i(int(options84.resolution),int(options84.mode))
	apply_audio84()
	apply_display84.call_deferred()

func save_settings84():
	var cfg84: ConfigFile = ConfigFile.new()
	for key84 in options84.keys():
		var value842 = options84[key84]
		if key84=="resolution": value842 = applied_display842.x
		elif key84=="mode": value842 = applied_display842.y
		cfg84.set_value("options",key84,value842)
	if cfg84.save(SETTINGS84)!=OK:
		settings_notice84 = "설정을 저장하지 못했습니다"
	else: settings_notice84 = "설정 저장 완료"
	settings_clock84 = 2.5

func apply_audio84():
	AudioServer.set_bus_volume_db(0,volume_db84(int(options84.master)))
	AudioServer.set_bus_mute(0,int(options84.master)==0)
	if music!=null:
		music.volume_db = -23.0+volume_db84(int(options84.music))
		music.stream_paused = int(options84.music)==0
	if sound!=null and int(options84.sfx)==0: sound.stop()

func apply_display84():
	var win84: Window = get_window()
	if win84==null: return
	if int(options84.mode)==1:
		win84.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
	elif int(options84.mode)==2:
		win84.mode = Window.MODE_FULLSCREEN
	else:
		win84.mode = Window.MODE_WINDOWED
		var area84: Rect2i = DisplayServer.screen_get_usable_rect(win84.current_screen)
		var requested84: Vector2i = RES84[int(options84.resolution)]
		var scale84: float = minf(1.0,minf(float(maxi(320,area84.size.x-24))/float(requested84.x),float(maxi(180,area84.size.y-60))/float(requested84.y)))
		var actual84: Vector2i = Vector2i(Vector2(requested84)*scale84)
		win84.size = actual84
		win84.position = area84.position+Vector2i(Vector2(area84.size-actual84)*0.5)

func open_settings84(back84: String):
	settings_return84 = back84
	settings_tab84 = 0
	settings_focus842 = 0
	settings_notice84 = ""
	settings_clock84 = 0.0
	state = "settings84"

func pause_rect84(index84: int) -> Rect2:
	return Rect2(420,180+index84*81,440,64)

func draw_pause84():
	centered(100,"일시정지",40,Color("e2e5ec"))
	centered(135,"제 %d층 · %s · Lv.%d"%[stage+1,THEMES[stage],level],16,Color("a7b0bf"))
	var titles84: Array = ["게임 계속하기","능력치 보기","설정","메인 메뉴로 돌아가기","게임 종료"]
	var details84: Array = ["ESC · 전투 복귀","능력치 / 마법 / 유물","화면 / 그래픽 / 소리 / 게임플레이","Q · 회차 포기 확인","종료 확인"]
	for i84 in range(5): menu_button(pause_rect84(i84),titles84[i84],details84[i84])

func setting_rows84() -> Array:
	match settings_tab84:
		0: return [["mode","화면 모드","창모드 / 독점 전체화면 / 테두리 없는 전체화면"],["resolution","창모드 해상도","화면 크기에 맞게 자동 축소될 수 있습니다"]]
		1: return [["particles","전투 입자 수","명중 및 궁극기 입자 밀도"],["fog","환경 안개","던전 내부의 부드러운 안개"],["glow","추가 발광 / 섬광","명중 화면 섬광과 상호작용 오브젝트 발광"]]
		2: return [["master","전체 볼륨","전체 사운드 크기"],["music","배경음악","던전 배경음악"],["sfx","효과음","공격 / 보상 / 관문 효과음"]]
		_: return [["numbers","피해 숫자 표시","전투 중 피해 및 획득 숫자"],["hitstop","히트스톱","치명타와 궁극기의 순간 감속"],["hints","기믹 안내","전투 중 지역별 기믹 설명"],["shake","화면 흔들림","치명타 및 궁극기 카메라 흔들림"]]

func setting_value84(key84: String) -> String:
	match key84:
		"mode": return ["창모드","전체화면","테두리 없는 전체화면"][int(options84.mode)]
		"resolution":
			var res84: Vector2i = RES84[int(options84.resolution)]
			return "%d × %d"%[res84.x,res84.y]
		"particles": return ["낮음","보통","높음"][int(options84.particles)]
		"master","music","sfx": return "%d%%"%int(options84[key84])
		_: return "켜짐" if bool(options84[key84]) else "꺼짐"

func settings_row84(index84: int) -> Rect2:
	return Rect2(150,202+index84*88,980,78)

func settings_tab_rect84(index84: int) -> Rect2:
	return Rect2(150+index84*250,132,230,56)

func draw_settings84():
	draw_target.draw_rect(Rect2(0,0,W,H),Color("10151d"))
	centered(78,"설정",38,Color("e2e5ec"))
	var tabs84: Array = ["디스플레이","그래픽","오디오","게임플레이"]
	for i84 in range(4):
		var tab84: Rect2 = settings_tab_rect84(i84)
		panel(tab84,Color("91b5aa") if settings_tab84==i84 or tab84.has_point(get_local_mouse_position()) else Color("595d6c"))
		if settings_tab84==i84: draw_target.draw_rect(Rect2(tab84.position+Vector2(0,tab84.size.y-3),Vector2(tab84.size.x,3)),Color("91b5aa"))
		text_center_fit(tab84.get_center()+Vector2(0,7),tabs84[i84],210,20,Color("e2e8ee") if settings_tab84==i84 else Color("a7b0bf"))
	var rows84: Array = setting_rows84()
	for i84 in range(rows84.size()):
		var row84: Rect2 = settings_row84(i84)
		var key84: String = str(rows84[i84][0])
		panel(row84,Color("a38b65") if settings_focus842==i84 else Color("5a5660"))
		label_fit(row84.position+Vector2(20,30),str(rows84[i84][1]),470,21,Color("e2e5ec"))
		label_fit(row84.position+Vector2(20,57),str(rows84[i84][2]),475,14,Color("9fa5b5"))
		var prev84: Rect2 = Rect2(690,row84.position.y+17,60,48)
		var next84: Rect2 = Rect2(1050,row84.position.y+17,60,48)
		panel(prev84,Color("a9d3c4") if prev84.has_point(get_local_mouse_position()) else Color("5d7180"))
		panel(next84,Color("a9d3c4") if next84.has_point(get_local_mouse_position()) else Color("5d7180"))
		text_center_fit(prev84.get_center()+Vector2(0,7),"‹",48,28,Color("e2e5ec"))
		text_center_fit(next84.get_center()+Vector2(0,7),"›",48,28,Color("e2e5ec"))
		text_center_fit(Vector2(900,row84.position.y+48),setting_value84(key84),280,20,Color("e6e0d8"))
	if settings_tab84==0: centered(459,"현재 창: %d × %d  ·  전체화면은 모니터 기본 해상도를 사용합니다."%[get_window().size.x,get_window().size.y],15,Color("a7b0bf"))
	if settings_tab84==0:
		menu_button(Rect2(490,480,300,54),"화면 설정 적용","Enter · 창 크기 / 화면 모드",display_pending842)
	if settings_clock84>0.0: centered(560,settings_notice84,16,Color("83d9bc"))
	centered(590,"Tab: 탭 이동 · ↑↓: 항목 선택 · ←→: 값 변경",14,Color("a7b0bf"))
	menu_button(Rect2(150,610,300,62),"기본값 복원","현재 탭 설정 초기화")
	menu_button(Rect2(830,610,300,62),"돌아가기","ESC · 변경 사항 자동 저장")

func close_settings842():
	options84.resolution = applied_display842.x
	options84.mode = applied_display842.y
	display_pending842 = false
	state = settings_return84

func apply_pending842():
	if not display_pending842: return
	applied_display842 = Vector2i(int(options84.resolution),int(options84.mode))
	display_pending842 = false
	apply_display84.call_deferred()
	save_settings84()

func change_setting842(index842: int, delta842: int):
	var rows842: Array = setting_rows84()
	if index842<0 or index842>=rows842.size(): return
	var key842: String = str(rows842[index842][0])
	match key842:
		"mode": options84.mode = posmod(int(options84.mode)+delta842,3)
		"resolution": options84.resolution = posmod(int(options84.resolution)+delta842,RES84.size())
		"particles": options84.particles = posmod(int(options84.particles)+delta842,3)
		"master","music","sfx": options84[key842] = clampi(int(options84[key842])+delta842*10,0,100)
		_: options84[key842] = not bool(options84[key842])
	settings_focus842 = index842
	if settings_tab84==0:
		display_pending842 = Vector2i(int(options84.resolution),int(options84.mode)) != applied_display842
		settings_notice84 = "화면 설정 적용 버튼을 눌러주세요" if display_pending842 else "변경 사항 없음"
		settings_clock84 = 2.5
	else:
		if settings_tab84==2: apply_audio84()
		save_settings84()

func click_settings84(mouse84: Vector2):
	for i84 in range(4):
		if settings_tab_rect84(i84).grow(4).has_point(mouse84):
			settings_tab84 = i84
			settings_focus842 = 0
			return
	if Rect2(830,610,300,62).grow(5).has_point(mouse84):
		close_settings842()
		return
	if settings_tab84==0 and Rect2(490,480,300,54).grow(5).has_point(mouse84):
		apply_pending842()
		return
	if Rect2(150,610,300,62).grow(5).has_point(mouse84):
		var defaults84: Dictionary = {"resolution":2,"mode":0,"master":100,"music":80,"sfx":80,"particles":1,"fog":true,"glow":true,"hitstop":true,"numbers":true,"hints":true,"shake":true}
		for reset_row84 in setting_rows84(): options84[reset_row84[0]] = defaults84[reset_row84[0]]
		if settings_tab84==0:
			display_pending842 = Vector2i(int(options84.resolution),int(options84.mode)) != applied_display842
			settings_notice84 = "화면 설정 적용 버튼을 눌러주세요"
			settings_clock84 = 2.5
		else:
			if settings_tab84==2: apply_audio84()
			save_settings84()
		return
	var rows84: Array = setting_rows84()
	for i84 in range(rows84.size()):
		var row84: Rect2 = settings_row84(i84)
		if not row84.grow(4).has_point(mouse84): continue
		settings_focus842 = i84
		if Rect2(690,row84.position.y+17,60,48).grow(5).has_point(mouse84):
			change_setting842(i84,-1)
		elif Rect2(1050,row84.position.y+17,60,48).grow(5).has_point(mouse84):
			change_setting842(i84,1)
		return

func effective_damage85() -> float:
	return damage_mult if damage_mult<=1.5 else 1.5+0.55*log(1.0+damage_mult-1.5)

func cast_period85(power85: int) -> float:
	var speed85: float = haste if haste<=1.4 else 1.4+0.45*log(1.0+haste-1.4)
	return maxf(0.42,(0.77-float(mini(power85,12))*0.022)/maxf(0.3,minf(speed85,1.9)))

func draw_world86():
	draw_target.draw_rect(Rect2(0,0,W,H),Color("10151d"))
	centered(54,"역설의 지하 세계",34,Color("e2e5ec"))
	centered(88,"봉인 %d / 4 · TAB / ESC 돌아가기"%mini(4,seals86.size()),18,Color("a7a9b5"))
	panel(Rect2(30,120,330,520),Color("65768a"))
	panel(Rect2(380,120,870,520),Color("65768a"))
	label_fit(Vector2(50,151),"지역 및 봉인",290,21,Color("e2e5ec"))
	var scale86: float = 54.0
	var origin86: Vector2 = Vector2(815,380)
	var colors86: Array[Color] = [Color("9a9ca5"),Color("c6ac79"),Color("c76b79"),Color("78a9ce"),Color("b19ad4")]
	for edge86 in links86:
		var a86: int = edge86.x
		var b86: int = edge86.y
		if not a86 in visited86 and not b86 in visited86: continue
		var p86: Vector2 = origin86+Vector2(world86[a86])*scale86
		var q86: Vector2 = origin86+Vector2(world86[b86])*scale86
		draw_target.draw_line(p86,q86,Color("625e69") if unlocked86(a86,b86) else Color("743b46"),5,true)
	for i86 in range(world86.size()):
		var known86: bool = i86 in visited86
		for j86 in visited86:
			if connected86(i86,j86): known86 = true
		if not known86: continue
		var pos86: Vector2 = origin86+Vector2(world86[i86])*scale86
		var col86: Color = colors86[region86(i86)]
		var rect86: Rect2 = Rect2(pos86-Vector2(20,16),Vector2(40,32))
		draw_target.draw_rect(rect86,Color("292832"))
		draw_target.draw_rect(rect86,col86 if i86 in visited86 else col86.darkened(0.5),false,2)
		if i86%5==4: draw_target.draw_circle(pos86,7,col86)
		if cleared83.has(i86) or (i86==node86() and room_clear):
			draw_target.draw_line(pos86+Vector2(-5,0),pos86+Vector2(0,5),Color("9de0be"),3,true)
			draw_target.draw_line(pos86+Vector2(0,5),pos86+Vector2(8,-6),Color("9de0be"),3,true)
		if i86==node86():
			draw_target.draw_circle(pos86,5,Color("fff0b4"))
			draw_target.draw_arc(pos86,25,0,TAU,40,Color("fff0b4"),2,true)
	for i86 in range(5):
		var line88: float = 192.0+i86*64.0
		draw_target.draw_circle(Vector2(54,line88-5),5,colors86[i86])
		label_fit(Vector2(70,line88),THEMES[i86],270,17,colors86[i86])
		label_fit(Vector2(70,line88+23),"봉인 해제" if i86 in seals86 else ("현재 지역" if i86==stage else "미해제"),270,13,Color("a7b0bf"))
	label_fit(Vector2(50,572),"현재 위치 · "+THEMES[stage],290,16,Color("e2e5ec"))
	label_fit(Vector2(50,599),"구역 %d / 5"%(room+1),290,15,Color("a7b0bf"))
	centered(679,"금색 점: 현재 위치  ·  원형 문양: 보스  ·  붉은 통로: 봉인",16,Color("aaa4b2"))
