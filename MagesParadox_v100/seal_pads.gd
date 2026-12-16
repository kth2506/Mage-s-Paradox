extends RefCounted



const IDLE: = Color("d5baff")
const LIT: = Color("86ffcf")

func occupied(g, at: Vector2, r: float) -> bool:
	return g.player.distance_to(at) <= r or (g.double_active and g.double_position.distance_to(at) <= r)

func fits(p: Vector2, q: Vector2, a: Vector2, b: Vector2, ra: float, rb: float) -> bool:
	return (p.distance_to(a) <= ra and q.distance_to(b) <= rb) or (q.distance_to(a) <= ra and p.distance_to(b) <= rb)

func pair(g, a: Vector2, b: Vector2, ra: float, rb: float) -> bool:
	return g.double_active and fits(g.player, g.double_position, a, b, ra, rb)

func nearer(g, at: Vector2) -> Vector2:
	if g.double_active and g.double_position.distance_squared_to(at) < g.player.distance_squared_to(at): return g.double_position
	return g.player

func other(g, at: Vector2) -> Vector2:
	if not g.double_active or g.double_position.distance_squared_to(at) < g.player.distance_squared_to(at): return g.player
	return g.double_position

func tint(lit: bool) -> Color:
	return LIT if lit else IDLE
