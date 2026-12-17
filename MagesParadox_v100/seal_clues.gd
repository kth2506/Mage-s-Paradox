extends RefCounted

# One observation per guardian, paired with its English localization. Index by the
# physical floor so the second path can reuse the clue for each native seal.
const CLUES := [
	["망치가 노린 자리에 분신만 남겨 봐", "Let the hammer hit your clone alone"],
	["책이 너한테 닿기 전에 분신이 막아야 해", "Put the clone between you and the book"],
	["혼불을 분신에게 넘긴 뒤 보스를 사이에 둬", "Lure the ember, then flank the boss"],
	["두 전극을 차례로 너와 분신 사이에 둬", "Put each electrode between you and your clone"],
	["두 파편을 각각 교대 경로로 잘라 봐", "Cut both shards with your swaps"],
	["치즈 위엔 분신만 남겨야 덫에 걸려", "Leave only the clone on the cheese"],
	["서판을 찢을 때마다 힘을 줄 방향이 달라져", "The tablet tears along a different axis each time"],
	["한쪽을 잡으면 다른 온천의 회전이 느려져", "Stand in one spring to slow the other"],
	["바늘이 날아올 길에 분신과 실을 팽팽히 쳐", "Stretch your thread across the needle’s path"],
	["사슬을 양쪽에서 가로지르는 교대가 필요해", "Swap across the chain from opposite sides"],

	["분신이 혀를 막으면 교대해서 당겨 봐", "Let the clone catch the tongue, then swap"],
	["첫 파도엔 안쪽과 고리, 다음엔 고리와 바깥쪽", "First split core and ring, then ring and outside"],
	["두 사람 사이로 움직이는 별을 걸어 봐", "Catch the moving star between you"],
	["거리를 벌리고 진주가 줄 가운데 올 때 교대해", "Spread out and swap as the pearl reaches halfway"],
	["불이 켜진 해파리와 어두운 해파리를 이어 봐", "Join a lit jellyfish to an unlit one"],
	["진주가 든 조개가 자리를 바꾸는 걸 따라가", "Follow the shell that showed the pearl"],
	["산호에 분신을 두고 돌진 경로에서 벗어나", "Bait the charge into coral, then step aside"],
	["줄을 길게 늘여 양쪽 전류가 만나면 교대해", "Stretch the wire and swap as the sparks meet"],
	["빛이 멈춘 자리에 분신만 남겨 봐", "Leave the clone alone where the light stops"],
	["파도에 옆으로 맞지 않도록 앞뒤로 나란히 서", "Line up in the direction the wave moves"],

	["열린 태엽을 교대의 잔상이 지나게 해", "Send the swap echo through the open gear"],
	["두 점을 교대로 고정하고 불씨를 삼각형 안에 둬", "Pin two points, then enclose the ember in a triangle"],
	["멀어지면 깃털이 뜨고 가까워지면 내려와", "Spread out to lift the feather, close in to lower it"],
	["달이 가릴 때 너와 분신이 함께 그림자에 있어야 해", "Both of you need to be in shadow at the eclipse"],
	["퍼지는 종소리를 안팎에서 가로질러 교대해", "Swap across the moving ring of sound"],
	["움직여 태엽을 감고 멈춘 자리를 지켜", "Move to wind the spring, then hold the marked spot"],
	["화로와 불씨를 한 줄에 놓고 교대해", "Line up the ember with the furnace, then swap"],
	["중앙에 한 명을 두고 화살표 방향으로 반 바퀴 돌아", "Anchor one at the center and walk a half turn"],
	["움직이는 톱니를 가르는 선으로 교대해", "Swap across the moving gear"],
	["모래시계의 진행 방향 양쪽을 분신과 막아 봐", "Catch the hourglass between you and the clone"],

	["돌진 경로를 벗어나고 마지막 표식엔 분신을 남겨", "Dodge the charge and leave a clone on the final mark"],
	["반딧불이 분신과 너를 잇는 줄에 닿게 해", "Sweep your thread through the fireflies"],
	["사슴을 관통해 교대한 뒤 그 선에서 벗어나", "Swap through the deer, then step off the line"],
	["걸어서 눈덩이를 키우고 다 자랐을 때 교대해", "Walk to roll a snowball, then swap to throw it"],
	["눈을 감으면 걷고 눈을 뜨기 전에 멈춰", "Walk while the dragon sleeps, stop before it wakes"],
	["낙엽이 빛난 순서를 따라가 봐", "Step on the leaves in the order they lit up"],
	["두 불을 모두 모은 뒤 분신에게 돌아가", "Collect both flames and swap back to your clone"],
	["출발한 사람이 꽃길을 벗어나지 않고 끝까지 가야 해", "Follow the petals with the same mage from end to end"],
	["빙정을 한 명이 지키고 다른 한 명은 멀리 떨어져", "Keep one on the crystal and move the other away"],
	["달이 떨어질 지점을 사이에 두고 교대해", "Swap across the moon’s landing spot"],

	["양 뒤에 분신과 줄을 쳐서 울타리로 몰아 봐", "Use the thread behind the sheep to guide it home"],
	["금빛 날개를 붙잡으면 다음 날개는 직각에 있어", "The second blade is a quarter turn from the first"],
	["편지를 집고 우편함을 지나도록 교대해", "Pick up the letter and swap across the mailbox"],
	["빗줄기보다 먼저 병아리 머리 위로 지붕을 만들어", "Stretch a roof above the chick before the rain"],
	["두 사람 사이 거리가 압력계의 눈금을 바꿔", "Your distance controls the pressure gauge"],
	["꽃가루를 묻힌 뒤 줄로 움직이는 꽃을 스쳐", "Collect pollen and thread the moving flower"],
	["한 명은 중심에, 다른 한 명은 움직이는 그림자에 서", "Hold the center and the moving shadow together"],
	["한 명은 피뢰침에, 한 명은 멀리 두고 충전 후 교대해", "Leave one on the rod and swap once it charges"],
	["프리즘 중심을 지나도록 두 빛의 방향을 맞춰", "Match the light’s angle through the prism center"],
	["배와 닻 사이의 밧줄을 교대 경로로 잘라", "Swap across each rope between ship and anchor"],

	["분신과 거리를 벌리고 줄로 얼룩을 닦아", "Stretch the thread and sweep it over the ink"],
	["종이를 접었을 때 겹칠 두 지점에서 교대해", "Swap between points that meet when folded"],
	["불씨를 지키며 줄로 움직이는 심지를 밝혀", "Keep one at the flame and touch the wick with your line"],
	["첫 획과 직각이 되도록 중심을 다시 가로질러", "Cross the center at right angles to the first stroke"],
	["진주 양옆에서 그물을 팽팽하게 펼쳐", "Stretch the net across the pearl’s path"],
	["중심에 분신을 고정하고 두 말뚝 사이를 걸어", "Anchor the clone and walk between the pegs"],
	["중앙과 같은 글자를 골라 두 발판 사이에서 교대해", "Swap between the center and the matching rune"],
	["책갈피에 한 명만 두고 눈이 감기면 교대해", "Leave one at the bookmark and swap when the eye shuts"],
	["모래가 돌아올 때 첫 교대와 같은 축으로 다시 교대해", "Use the same axis when the sand returns"],
	["빛나는 별 두 개를 한 선으로 꿰어 교대해", "Thread the two bright stars in one swap"]
]

static func line(g) -> String:
	var en: bool = g.options84.english
	if g.summit.live(g): return g.summit.hint(g)
	var floor_id: int = posmod(g.tower_floor() - 1, 180) + 1
	if g.boss_phase > 1:
		match floor_id:
			12: return "Bait a slam onto the clone at the electrode" if en else "전극에 분신만 남기면 골렘이 직접 내려찍어"
			15: return "Stand at equal distances on opposite sides of the mirror" if en else "거울을 중심으로 서로 반대편에 같은 거리로 서"
			39: return "Stretch the thread after catching the star" if en else "별을 건 다음 양쪽에서 실을 당겨 봐"
	return CLUES[(floor_id - 1) / 3][int(en)]

static func draw(g):
	if not g.options84.hints or g.cues.teaching(g) or g.phase_guard > 0 or g.state != "play": return
	var pressure = g.seal_pressure
	var detail: bool = g.summit.live(g) and g.summit.returning
	if not detail and pressure.elapsed < pressure.HINT_AFTER and pressure.misses == 0: return
	var text := line(g)
	if text.is_empty(): return
	var width := clampf(g.font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 40, 280, 526)
	g.cute_panel(Rect2(640 - width / 2, 124, width, 34), Color("18162ef2"), Color("ad98ec"), 10, 1)
	g.text_center_fit(Vector2(640, 147), text, width - 22, g.CombatHUD.fit_size(g, text, width - 22, 17), Color("fff3df"))
