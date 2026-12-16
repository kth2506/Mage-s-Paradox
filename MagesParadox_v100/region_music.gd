extends RefCounted


const SONGS: = [
	"cell", "library", "sanctum", "lab", "citadel",
	"pond", "coral", "stars", "pearl", "shell",
	"gear", "forge", "aurora", "eclipse", "zenith",
	"acorn", "lantern", "willow", "floe", "lullaby",
	"briar", "festival", "antler", "glacier", "coronation",
	"keyking", "highwater", "meridian", "mirrormoon",
	"updraft", "windmill", "postbird", "cumulus", "turbine", "skyvine", "sundial", "tempest", "rainbow", "skyhold", "inkshore", "papyrus", "waxlight", "quill", "aquarium", "sigil", "typeset", "eclipsebook", "palimpsest", "lastpage", "skyregent", "inkregent"
]
const TITLE: = -1
const FADE_SECONDS: = 1.6
var region: = -2
var current: Array[AudioStreamPlayer] = []
var outgoing: Array[AudioStreamPlayer] = []
var fade: = 1.0
var battle_mix: = 0.0
var focus: = 0.0
var volume: = 0.8

func setup(host: Node, percent: int):
	for pair in [current, outgoing]:
		for i in range(2):
			var player: = AudioStreamPlayer.new()
			host.add_child(player)
			pair.append(player)
	volume = percent / 100.0
	select(TITLE)

func select(index: int):
	if region == index: return
	var paths: = ["res://audio/moon/moonwalk.ogg", "res://audio/moon/clockwork.ogg"]
	if index != TITLE:
		var prefix: = "res://audio/regions/" + str(SONGS[index])
		paths = [prefix + ".ogg", prefix + "_beat.ogg"]
	var previous: = current
	current = outgoing
	outgoing = previous
	region = index
	fade = 0.0 if outgoing[0].stream != null else 1.0
	for i in range(2):
		current[i].stop()
		current[i].stream = load(paths[i])
		current[i].volume_db = -80.0
	for player in current:
		player.play()
	set_volume(roundi(volume * 100))

func set_volume(percent: int):
	volume = percent / 100.0
	for player in current + outgoing:
		if player.stream: player.stream_paused = percent == 0
	mix()

func update(dt: float, intensity: float):
	battle_mix = move_toward(battle_mix, intensity, dt * 0.75)
	if fade < 1.0:
		fade = minf(1.0, fade + dt / FADE_SECONDS)
		if fade >= 1.0:
			for player in outgoing:
				player.stop()
				player.stream = null
	mix()

func mix():
	set_gain(current, sin(fade * PI * 0.5))
	if fade < 1.0: set_gain(outgoing, cos(fade * PI * 0.5))

func set_gain(pair: Array[AudioStreamPlayer], gain: float):
	pair[0].volume_db = -10.0 - 1.5 * focus + linear_to_db(maxf(0.0001, volume * gain))
	pair[1].volume_db = -13.0 - 5.0 * focus + linear_to_db(maxf(0.0001, volume * gain * battle_mix))
