extends RefCounted

# Presentation only. Sample the existing combat clocks, never the gameplay RNG.
const LIFE := 0.48
const INK := Color("16132e")
const ICE := Color("8feeff")
const WHITE := Color("fffbe7")
var form := ""
var bolts_left := 0
var areas_left := 0

func visible(g) -> bool:
	return g.options84.skill_fx and g.options84.spell_opacity > 0 and not g.seal_locked and g.phase_guard <= 0 and g.boss_link.strike_time <= 0 and g.boss_release.broken <= 0

func begin_pass(g):
	var c = g.clone_growth
	form = c.attire.current(c) if visible(g) else ""
	bolts_left = 12
	areas_left = 4
	if form.is_empty(): return
	var twin = g.twin
	if twin.rush.styled and twin.age < LIFE and g.double_active:
		swap(g, form, twin.start, twin.end, twin.age / LIFE)
	for cue in c.cues.values():
		if cue.has("link") and cue.age < 0.42:
			resonance(g, cue.link[3], cue.point, cue.age / 0.42)

func tint(g, key: String, echo: bool, alpha: float) -> Color:
	var art: Array = g.clone_growth.attire.ART[key]
	var color := Color(art[0])
	if echo: color = Color(art[2]).lerp(ICE, 0.38)
	return Color(color, alpha)

func shard(d, p: Vector2, axis: Vector2, width: float, color: Color):
	var side := axis.normalized().orthogonal() * width
	d.draw_colored_polygon(PackedVector2Array([p-axis, p+side, p+axis, p-side]), color)
	d.draw_line(p-axis*0.45, p+axis*0.93, Color(WHITE, color.a), 1.6)

# Local forward/side axes keep each shape readable at any firing angle.
func glyph(g, key: String, p: Vector2, dir: Vector2, size: float, color: Color, phase: float):
	var d = g.draw_target
	var f := dir * size
	var n := f.orthogonal()
	var white := Color(WHITE, color.a)
	var edge := Color(INK, color.a * 0.87)
	var gold := Color(g.clone_growth.attire.ART[key][2], color.a)
	var angle := dir.angle()
	match key:
		"Twin Shades":
			for s in [-1, 1]:
				var tip: Vector2 = p + n * (s * (0.56 + 0.22*sin(phase)))
				shard(d, tip, f * 0.96, size * 0.28, color)
		"Glacial Rift":
			shard(d, p, f * 1.25, size * 0.47, color)
			for s in [-1,1]: shard(d, p-f*0.55+n*s*0.55, f.rotated(-0.42*s)*0.55, 2, white)
		"Star Armor":
			d.draw_arc(p, size, angle-1.55, angle+1.55, 12, edge, 6)
			d.draw_arc(p, size, angle-1.55, angle+1.55, 12, color, 3)
			g.twin.star(d, p, size*0.74, gold)
		"Mirror Choir":
			for s in [-1,1]:
				var axis := f.rotated(phase*0.45) * 0.85
				var at: Vector2 = p + f * s*0.48
				d.draw_polyline(PackedVector2Array([at+axis, at+axis.orthogonal(), at-axis, at-axis.orthogonal(), at+axis]), color if s > 0 else gold, 2)
		"Blood Pact":
			for s in [-1,1]:
				var at: Vector2 = p+n*s*0.86
				d.draw_arc(at, size, angle+s*0.14, angle+s*1.85, 10, color, 3)
			d.draw_circle(p-f*0.52, size*0.29, gold)
		"Lockdown":
			for s in [-1,1]:
				var at: Vector2 = p + f*s*0.53
				d.draw_arc(at, size*0.64, angle-1.2, angle+4.65, 12, edge, 5)
				d.draw_arc(at, size*0.64, angle-1.2, angle+4.65, 12, color, 2.5)
			d.draw_line(p-f*0.52, p+f*0.52, white, 2)
		"Backdraft":
			for s in [-1,1]:
				shard(d, p-f*0.3+n*s*0.36, f.rotated(s*0.42)*(0.9+0.2*sin(phase+s)), size*0.42, color)
			shard(d, p, f*1.24, size*0.46, gold)
		"Echo Legion":
			for j in 3:
				var at: Vector2 = p+f*(0.8-j*0.76)
				d.draw_polyline(PackedVector2Array([at-f*0.58+n*0.62,at,at-f*0.58-n*0.62]), gold if j==0 else color, 3)
		"Rift Reflux":
			for s in [-1,1]:
				var a: float = phase*0.65 + PI*0.5*s
				d.draw_arc(p, size, a, a+2.48, 14, color if s>0 else gold, 4)
				shard(d, p+Vector2.from_angle(a)*size, Vector2.from_angle(a-PI/2)*size*0.54, 3, white)
		"Frost Pursuit":
			for s in [-1,1]:
				for j in 3:
					var feather := f.rotated(s*0.86)*(1.0-0.18*j)
					shard(d, p+feather*0.6-f*j*0.5, feather*0.7, size*0.22, color if j%2==0 else white)
		"Vital Star":
			for j in 4:
				var ray := Vector2.from_angle(phase*0.4+j*PI/2)*size
				shard(d, p+ray*0.74, ray*0.55, size*0.32, color)
			g.twin.star(d, p, size*0.65, gold)
		"Legion Choir":
			for j in [-1,0,1]:
				var at: Vector2 = p+n*j*0.74
				shard(d, at, f*(0.7 if j else 1.12), size*0.27, gold if j else color)
			d.draw_line(p-f*0.4-n, p-f*0.4+n, gold, 2)

# Travel fraction and transverse displacement differ for every build.
func track(key: String, u: float, side: float) -> Vector2:
	var wave := sin(PI*u)
	match key:
		"Twin Shades": return Vector2(u, side*sin(TAU*u)*0.68)
		"Glacial Rift": return Vector2(u, wave*absf(sin(PI*u*4))*0.85)
		"Star Armor": return Vector2(u, wave)
		"Mirror Choir": return Vector2(u, sin(TAU*u*1.5)*0.75)
		"Blood Pact": return Vector2(u, wave*(1-2*absf(2*u-1)))
		"Lockdown": return Vector2(u, wave*0.45)
		"Backdraft": return Vector2(u*u, sin(PI*u*u)*0.5)
		"Echo Legion": return Vector2(u, minf(1, wave*4)*0.72)
		"Rift Reflux": return Vector2(u, side*sin(TAU*u*2)*wave)
		"Frost Pursuit": return Vector2(u, wave*(1.08+side*0.14))
		"Vital Star": return Vector2(u, wave*(0.45+0.65*cos(TAU*u)))
		"Legion Choir": return Vector2(u, wave*(0.78+0.28*sin(TAU*u*3)))
	return Vector2(u, 0)

func swap(g, key: String, start: Vector2, end: Vector2, t: float):
	var d = g.draw_target
	var a := start - Vector2(0, 19)
	var b := end - Vector2(0, 19)
	var dir := a.direction_to(b)
	if dir.is_zero_approx(): return
	var normal := dir.orthogonal()*clampf(a.distance_to(b)*0.14, 10, 46)
	var fade := (1.0-smoothstep(0.53, 1, t))*float(g.boss_link.ally_opacity(g))
	var travel := 0.66
	match key:
		"Twin Shades", "Echo Legion": travel = 0.57
		"Star Armor", "Lockdown": travel = 0.75
		"Backdraft": travel = 0.60
	var head := smoothstep(0.0, travel, t)
	var tail := smoothstep(travel-0.42, 1.0, t)
	if head-tail < 0.002: return
	for s in [1.0, -1.0]:
		var color := tint(g, key, s < 0, fade)
		var path := PackedVector2Array()
		for j in 25:
			var u := lerpf(tail, head, j/24.0)
			var pos := track(key, u, s)
			path.append(a.lerp(b, pos.x if s>0 else 1-pos.x) + normal*pos.y*s)
		d.draw_polyline(path, Color(INK, fade*0.7), 8)
		if g.options84.glow: d.draw_polyline(path, Color(color, fade*0.21), 16)
		d.draw_polyline(path, color, 5)
		d.draw_polyline(path, Color(WHITE, fade*0.86), 1.8)
		if g.options84.particles > 0 and head-tail > 0.24:
			for j in [5, 12, 19]:
				glyph(g, key, path[j], dir*s, 4+j*0.22, Color(color, fade*j/24.0), t*9+j)
		glyph(g, key, path[-1], dir*s, 12+sin(PI*head)*5, color, t*10)

func bolt(g, shot: Dictionary, dir: Vector2, size: float, alpha: float, dense: bool):
	if form.is_empty() or bolts_left <= 0 or dir.is_zero_approx() or shot.get("hostile", false): return
	var spell: Dictionary = shot.get("spell", {})
	if spell.is_empty() or spell.get("past", false) or spell.get("inherited", false): return
	bolts_left -= 1
	var color := tint(g, form, spell.get("double", false), alpha)
	var phase: float = g.anim_time*9
	var at: Vector2 = shot.p-dir*size*1.1
	if not dense and g.options84.particles > 0:
		var sway := track(form, fposmod(phase*0.18, 1), 1)
		var tail := at-dir*size*1.04 + dir.orthogonal()*size*sway.y*0.46
		g.draw_target.draw_line(tail, shot.p, Color(color, 0.48*alpha), 3)
		glyph(g, form, tail, dir, size*0.19, Color(color, 0.53*alpha), phase-1)
	glyph(g, form, at, dir, size*0.42, color, phase)

func area(g, v: Dictionary, t: float, fade: float):
	if form.is_empty() or areas_left <= 0 or fade < 0.14: return
	areas_left -= 1
	var echo: bool = v.get("companion", false)
	var count := 4 if g.options84.particles == 0 else 6
	var r: float = v.radius * (0.65+0.34*sin(PI*t)) if v.kind == "orbit" else v.radius*smoothstep(0, 0.38, t)
	if r < 6: return
	var color := tint(g, form, echo, fade)
	for i in count:
		var dir := Vector2.from_angle(TAU*i/count + t*(2.2 if echo else -2.2))
		var p: Vector2 = v.p + dir*r
		glyph(g, form, p, dir.orthogonal() if v.kind=="orbit" else dir, clampf(r*0.14, 4, 11), color, t*8)

func resonance(g, key: String, p: Vector2, t: float):
	var radius: float = 18+58*(1-pow(1-t, 3))
	var fade := (1.0-smoothstep(0.34,1,t))*float(g.boss_link.ally_opacity(g))
	for j in 6:
		var u := t*1.5 + j*TAU/6
		var dir := Vector2.from_angle(u)
		var at: Vector2 = p + dir*radius
		if key == "Vital Star": at = p + dir*(96-radius)
		if key == "Frost Pursuit": at = p + Vector2((j-2.5)*22, 22-radius)
		if key == "Legion Choir": at = p + Vector2((j-2.5)*19, -radius + absf(j-2.5)*10)
		glyph(g, key, at, Vector2.UP if key=="Legion Choir" else dir, 11, tint(g,key,j%2==0,fade), t*9)

func impact(g, v: Dictionary, t: float, fade: float):
	if form.is_empty() or not visible(g) or not v.has("echo_style") or t > 0.84: return
	if g.options84.particles == 0 and not v.critical: return
	var color := tint(g, form, v.echo_style, fade)
	var reach := float(v.radius) * (0.44 + 0.66 * smoothstep(0, 0.75, t))
	for s in [-1, 1]:
		var axis: Vector2 = v.direction.rotated(s * (0.62 + t * 0.74))
		glyph(g, form, v.p + axis * reach, axis, 9 if v.critical else 6, color, t*6)
