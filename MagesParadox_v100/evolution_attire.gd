extends RefCounted

# Each motif is drawn from its outer tip towards the shoulder.
# Ink, shadow, midtone, light, core, trim. The echo keeps its icy outline.
const ART := {
	"Twin Shades": ["4ff4d9", "116c96", "ffe198", """
...........+
...+.....+**
......++**+.
...++***+=..
.+***++=...+
**++==..++*+
.==...+**+=.
...++**+==-.
.+**++==--..
**+=...++=..
....++*+==..
..+**+=--...
.+*+=-......
.+..........
"""],
	"Glacial Rift": ["81dbff", "4654bc", "f5faff", """
...*
...*+
...*++....*
...*++=..*+
....*++=.*+=
....*++==*+=
.*..*++=-*=-
.*+.=*+=--=-
..*+=*+=--=-
..*++=+=--=-
...*++==-==-
....*+=-=+=-
.*+..=--+*=-
..*++--++=-
...*+=--=-
....*+=--
......=-
"""],
	"Star Armor": ["ffcf54", "ad4a31", "fff5be", """
.....o
....o*o
...o*+*oooo
..o**+++==o
.o*+====--o
o*+=----=-o
o+=---*---o
o+=--+*+--o
o+=+*****+o
.o+=-+*+-o
.o+=--*--o
..o+=---o
...o+==o
....o+o
.....o
"""],
	"Mirror Choir": ["ee91ff", "7546bf", "ffc766", """
.....o
....o*o
...o*++o
..o*+++=o
.o*++==-=o
o*++==--=-o
o*+==--=+-o
o+==--=++-o
o==--=++=-o
o=--=++=--o
.o-=++=--o
..o++=--o
...o+--o
....o-o
.....o
"""],
	"Blood Pact": ["ff507c", "862244", "ffaf87", """
..o
..o+........+
...o+=....++
...o++=..+=
....o++=+=-
...++**++=--
..++=---+=--
.++=----=+--
.+--...--=+-
+=-.....--=+
+-.......--=
-......+..--
......+*+..-
......++=...
.......=....
"""],
	"Lockdown": ["c38aff", "5534ac", "f7ccff", """
..oo.....o
.o*+o...o+o
o*+=-o..o=o
o+=-.o..o-o
o=--.o..o-o
.o--o..+o-o
..oo..+++o
..o--o+*+
..o+==o+o
...o+=--o
....ooo-o
......o-o
.....o+=-o
....o+==--o
....o=-.o-o
.....o--oo
......oo
"""],
	"Backdraft": ["ff823f", "b72942", "ffe868", """
.........+
...+....+*
...++..+*+
.+..++++*=
..++=++*+=
..=*+=+*=..+
...+*+*+..++
....+**+++*+
.+..+*oo**+-
.+++*ooo*+=-
..+*oo*o+=-
...+oo*+==-
..+++o+=-..
.+..++=-...
...++-.....
...+.......
"""],
	"Echo Legion": ["6dfbb7", "157080", "ffdd8d", """
.....o
....o*o
.....o
.ooooooooo
o*+++++++=o
.o=-----=o
.o=-ooo-=o
.o=-o*o-=o
.o=-ooo-=o
.o=--o--=o
.o===o===o
.o++=o=++o
.o+=ooo=+o
.o=o...o=o
.o.......o
"""],
	"Rift Reflux": ["be7bff", "5b309a", "ff935c", """
...........o
.......oooo
.....oo*+o
....o*++o...+
...o*+=o..++*
..o*+=o..+*+
.o*+=o..+*+
.o*+=o.+*+..o
o*+=o..+*+oo
o*+=o...+oo
o*+=o..oo
o++=o.o*+
.o+=o.+*++.
.o+=o..++*++
..o+=o..++*++
...o+=o...++*
....o+=o....+
.....o+=oo
.......ooo
"""],
	"Frost Pursuit": ["79faff", "3858c0", "e8fcff", """
*
**........o
.*++......*+
.*o*++....*+=
..*o**++..*+=
..*+o***++*+=-
...*+oo***++=-
.*..*++oo**+=-
.**++*+++oo*+-
..*o**++===o*+
...*+oo**++=o+
....*++oo**+=o
..*++*++==oo++
...*oo***++=o=
....*++oo**+==
......*+==oo+-
.....**++====-
.......*oo++=-
.........*++=-
...........*+-
"""],
	"Vital Star": ["ff678b", "a32664", "ffdf76", """
..o.......o
..oo.....oo
..o*o...o*o
...o*o.o*o
....o*o*o
.o...ooo...o
..oo..o..oo
....oo*oo
...++o*o++
..+**+o+**+
..+*++=++*+
...++===++
....+=-=+
...o.+-+.o
..o...+...o
.o....o....o
......o
.....o*o
......o
"""],
	"Legion Choir": ["68fec1", "4b45b3", "ffda85", """
......o
.....o*o
......o
.o...o*o...o
.oo.o*+*o.oo
.o*o*+++*o*o
..o+++++++o
..ooooooooo
...-+---+-
...-++-++-
..o--+++--o
..oo--*--oo
..o+o---o+o
..o=+ooo+=o
...o=+++=o
....o===o
.....o=o
......o
.....o*o
......o
"""]
}
# Split crests leave room for the equipped skin charm and the seal marker.
const CRESTS := {
	"Rift Reflux": [".....o", "...oo", "..o+.", ".o+..", ".o+..", "..o+.", "...oo"],
	"Frost Pursuit": ["*......", "**....*", ".*+..*+", "..*+.*+", "..*o++=", "...*o+=", "....*+="],
	"Vital Star": ["...o...", "...o...", "..o*o..", "oo***oo", "..o*o..", "...o...", "...o..."],
	"Legion Choir": ["o.....o", "oo...oo", "o*o.o*o", ".o+o+o.", ".o+*+o.", "..ooo.."]
}
var cache := {}

# Acquisition order survives save/resume. A completed link outranks a later single evolution.
func current(c, pending := -1) -> String:
	if c.ranks.is_empty(): return ""
	var seen := {}
	var evolved := {}
	var latest := ""
	var linked := ""
	var ids: Array = c.ranks.keys()
	if pending >= 0 and not c.ranks.has(pending): ids.append(pending)
	for id in ids:
		var pair: Array = c.recipe(id)
		if pair.is_empty(): continue
		if seen.has(pair[0]):
			latest = pair[3]
			evolved[pair[0]] = true
			var link: Array = c.link_for(id)
			if not link.is_empty() and evolved.has(c.companion(id)): linked = link[3]
		seen[pair[0]] = true
	return latest if linked.is_empty() else linked

func texture(key: String, echo: bool, crest := false) -> Texture2D:
	var slot := key + ("*" if echo else "") + ("^" if crest else "")
	if cache.has(slot): return cache[slot]
	var art: Array = ART[key]
	var light := Color(art[0])
	var dark := Color(art[1])
	var trim := Color(art[2])
	if echo:
		dark = dark.lerp(Color("176fa8"), 0.34)
		light = light.lerp(Color("bfffff"), 0.21)
	var colors := {"-": dark, "=": dark.lerp(light, 0.5), "+": light, "*": light.lerp(Color.WHITE, 0.84), "o": trim}
	var rows: PackedStringArray = PackedStringArray(CRESTS[key]) if crest else art[3].strip_edges().split("\n")
	var img := Image.create_empty(9 if crest else 16, rows.size()+2, false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == ".": continue
			for v in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var p: Vector2i = Vector2i(x+1, y+1) + v
				if img.get_pixelv(p).a == 0: img.set_pixelv(p, Color("182341" if echo else "21132e"))
			img.set_pixel(x+1, y+1, colors[rows[y][x]])
	cache[slot] = ImageTexture.create_from_image(img)
	return cache[slot]

func behind(g, key: String, echo: bool, feet := Vector2.ZERO, scale := 1.0, alpha := 1.0):
	if key.is_empty(): return
	var d = g.draw_target
	var tex := texture(key, echo)
	var linked := CRESTS.has(key)
	var t: float = g.anim_time * 3.6 if g.options84.skill_fx else 0.0
	var pulse: float = g.clone_growth.cues.get(key, {}).get("age", 1.0)
	var flare := 1.0 - smoothstep(0, 0.48, pulse)
	var size := tex.get_size() * (2.5 if linked else 2.2) * scale
	var light := Color(ART[key][0])
	var bob := sin(t + (PI if echo else 0.0))
	var span := (54 if linked else 47) + 2 * bob + flare * 6
	for sign_x in [-1, 1]:
		if linked:
			var crest := texture(key, echo, true)
			var width := 18 * scale
			var tip := feet + Vector2(sign_x * (23 + flare * 5), -67 - bob * 2 - flare * 4) * scale
			var box := Rect2((tip - Vector2.ONE * width * 0.5).round(), Vector2.ONE * roundf(width))
			if sign_x > 0: box.size.x *= -1
			d.draw_texture_rect(crest, box, false, Color(Color.WHITE, alpha))
		var h := -39.0 + bob * 2 - flare * 4
		var edge := feet + Vector2(span * sign_x, h) * scale
		var r := Rect2((edge - Vector2(0 if sign_x < 0 else size.x, size.y * 0.5)).round(), size.round())
		if sign_x > 0: r.size.x *= -1
		if g.options84.glow and g.options84.skill_fx and linked:
			d.draw_texture_rect(g.GLOW_ART, Rect2(edge - Vector2.ONE * 31 * scale, Vector2.ONE * 62 * scale), false, Color(light, alpha * (0.24 + flare * 0.4)))
		d.draw_texture_rect(tex, r, false, Color(1+flare, 1+flare, 1+flare, alpha))

# Palette swap only cloth, scarf and staff crystal. Keep skin tones and pose pivots.
const Stride := preload("res://mage_stride.gd")
const Echo := preload("res://echo_art.gd")
const SCALE := 0.25
var source: Image
var fabrics := {}

func recolor(img: Image, palette: Dictionary) -> Texture2D:
	var out := img.duplicate() as Image
	for y in out.get_height():
		for x in out.get_width():
			var pixel := out.get_pixel(x, y)
			if pixel.a == 0: continue
			var rgb := pixel.to_rgba32() >> 8
			if palette.has(rgb): out.set_pixel(x, y, palette[rgb])
	var tex := CanvasTexture.new()
	tex.diffuse_texture = ImageTexture.create_from_image(out)
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return tex

func fabric(g, key: String, echo := false) -> Dictionary:
	if key.is_empty(): return {}
	var slot := key + ("*" if echo else "")
	if fabrics.has(slot): return fabrics[slot]
	var art: Array = ART[key]
	var light := Color(art[0])
	var dark := Color(art[1])
	var trim := Color(art[2])
	if echo:
		dark = Color("244f91").lerp(dark, 0.28)
		light = Color("66ecff").lerp(light, 0.36)
		trim = Color(art[0]).lerp(Color.WHITE, 0.33)
	var ink := Color("241a35") if not echo else Color("18234c")
	var palette := {
		0x392443: ink.lerp(dark, 0.3), 0x4c305f: ink.lerp(dark, 0.72),
		0x633c86: dark.lerp(light, 0.27), 0x8857a7: dark.lerp(light, 0.78),
		0x954979: trim.lerp(dark, 0.45), 0xd16c96: trim,
		0xad80be: light, 0xe2b4dc: light.lerp(Color.WHITE, 0.7)
	}
	var result := {}
	if echo:
		if not g.echo_art.atlas: return {}
		var colors := {}
		for rgb in palette: colors[Echo.PALETTE[rgb].to_rgba32() >> 8] = palette[rgb]
		result.sheet = recolor(g.echo_art.atlas.get_image(), colors)
	else:
		if not source:
			source = Stride.SHEET.get_image()
			if source.is_compressed() and source.decompress() != OK:
				source = null
				return {}
			source.resize(roundi(source.get_width()*SCALE), roundi(source.get_height()*SCALE), Image.INTERPOLATE_NEAREST)
		result.sheet = recolor(source, palette)
		result.front = recolor(Stride.Front.sheet().diffuse_texture.get_image(), palette)
		result.scale = SCALE
	fabrics[slot] = result
	return result

# Show the same silhouettes as combat without changing the player's loadout.
func preview(g, choice: int, y: float, offset: float):
	var c = g.clone_growth
	if c.ranks.has(choice) or c.evolution(choice).is_empty(): return
	var key := current(c, choice)
	if key.is_empty() or key == current(c): return
	for sign_x in [-1, 1]:
		var p := Vector2(640 + sign_x * offset, y)
		g.draw_texture_rect(g.SOFT81, Rect2(p - Vector2(40, 8), Vector2(80, 16)), false, Color("090623ee"))
		g.draw_set_transform(p, 0, Vector2(-sign_x, 1))
		behind(g, key, sign_x > 0)
		if sign_x > 0:
			g.draw_echo_pose(0, 0, Color.WHITE, key)
		else:
			g.draw_moon_mage(0, 0, g.skins.tint(g), fabric(g, key))
			g.skins.charm(g, Vector2.ZERO, g.MAGE_ART_SCALE, g.meta.skin)
		g.draw_set_transform(Vector2.ZERO)
