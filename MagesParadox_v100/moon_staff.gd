extends RefCounted

const MAX_RANK := 12
const FLAGS := ["archipelago_unlocked","spire_unlocked","tower_crowned","dream_crowned","sky_crowned","ink_crowned"]
var heads := {}

func restore(meta: Dictionary):
	var earned := maxi(int(meta.apprentice_pages),int(maxi(0,int(meta.endless_best_floor)-1)/30))
	for i in FLAGS.size():
		if meta[FLAGS[i]]: earned = maxi(earned,i+1)
	if not meta.viewed_homecomings.is_empty(): earned = MAX_RANK
	var saved: Variant = meta.get("staff_rank",0)
	if typeof(saved) in [TYPE_INT,TYPE_FLOAT]: earned = maxi(earned,int(saved))
	meta.staff_rank = clampi(earned,0,MAX_RANK)

func award(g, floor_no: int) -> bool:
	if not g.endless_mode or g.replay_id>=0 or floor_no<=0 or floor_no%g.TOWER_SPAN!=0: return false
	var rank := mini(MAX_RANK,int(floor_no/g.TOWER_SPAN))
	if rank<=int(g.meta.staff_rank): return false
	g.meta.staff_rank = rank
	return true

func label(g) -> String:
	var rank := int(g.meta.staff_rank)
	return ("Staff +%d · Spell damage +%d%%" if g.options84.english else "지팡이 +%d · 주문 피해 +%d%%") % [rank,rank]

# Pixel patterns share the crystal centre. The socket overlaps the old wooden grip.
const JEWEL := [
	"...#...",
	"..#w#..",
	".#wla#.",
	"#wlacd#",
	"#lacdd#",
	".#cdd#.",
	"..#b#.."]
const SOCKET := [
	"#.....#",
	"#g...g#",
	".#gwg#.",
	"..#b#..",
	"..#g#..",
	"..#b#.."]
const RIM := [
	".....###.....",
	"...##wwg##...",
	"..#wg###bg#..",
	".#wg#...#bb#.",
	".#g#.....#g#.",
	"#wg#.....#bg#",
	"#gb#.....#bg#",
	"#gb#.....#gg#",
	".#bg#...#gw#.",
	".#bg#####wg#.",
	"..#bgwwwgg#..",
	"...##bgb##...",
	".....###....."]
const PALETTE := {"#":"281a38","b":"9a5160","g":"e7a45e","w":"fff1c7"}

func paint(img: Image, rows: Array, offset: Vector2i, palette: Dictionary, rank := -1):
	for y in rows.size():
		for x in rows[y].length():
			var k: String = rows[y][x]
			if k==".": continue
			if rank>=0:
				# Grow each branch from the socket, leaving a crescent until the last region.
				var depth := 12-y
				if depth > (rank+3 if x<6 else rank-1) and rank<MAX_RANK: continue
				if x==6 and y<3 and rank<MAX_RANK: continue
			var p := offset + Vector2i(x,y)
			img.set_pixelv(p,palette[k] if k in palette else Color(PALETTE[k]))

func head(rank: int,id: int,gem: Color,angle: int) -> CanvasTexture:
	var key := Vector3i(rank,id,angle)
	if heads.has(key): return heads[key]
	var img := Image.create(21,21,false,Image.FORMAT_RGBA8)
	var colors := {"l":gem.lightened(0.55),"a":gem,"c":gem.darkened(0.26),"d":gem.darkened(0.55)}
	if rank>=1: paint(img,SOCKET,Vector2i(7,11),colors)
	if rank>=2: paint(img,RIM,Vector2i(4,4),colors,rank)
	if rank>=6: paint(img,[".#.","#w#",".#."],Vector2i(3,9),colors)
	if rank>=9: paint(img,[".#.","#w#",".#."],Vector2i(15,9),colors)
	if rank==MAX_RANK: paint(img,["..#..",".#w#.","#waw#",".#g#."],Vector2i(8,1),colors)
	if angle:
		var rotated := Image.create(21,21,false,Image.FORMAT_RGBA8)
		for y in 21:
			for x in 21:
				var p := Vector2i(Vector2(x-10,y-10).rotated(deg_to_rad(-angle)).round())+Vector2i(10,10)
				if Rect2i(0,0,21,21).has_point(p): rotated.set_pixel(x,y,img.get_pixelv(p))
		img = rotated
	paint(img,JEWEL,Vector2i(7,7),colors)
	var tex := CanvasTexture.new()
	tex.diffuse_texture = ImageTexture.create_from_image(img)
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	heads[key] = tex
	return tex

func draw(g, feet: Vector2, scale: float, id: int, pose := 0, flip := false, gait = null, alpha := 1.0):
	var rank := int(g.meta.staff_rank)
	if rank==0 and id==0: return
	var tip: Vector2 = g.MAGE_ORBS[pose]-g.MAGE_FEET[pose]
	var angle := 43 if pose==3 else 0
	if gait!=null:
		if gait.row==gait.FRONT:
			tip = Vector2(11,-23.2+int(gait.frame in [5,6,7])-int(gait.frame%4==2))*12
		elif gait.frame!=gait.IDLE:
			tip = g.MAGE_ORBS[1]-g.MAGE_FEET[1]
			if gait.frame%4>=2: tip.y-=12
	if flip: tip.x *= -1
	var tex := head(rank,id,g.skins.COLORS[id],angle)
	var size := tex.get_size()*12*scale
	var box := Rect2(feet+tip*scale-size*0.5,size)
	if flip: box.size.x *= -1
	g.draw_target.draw_texture_rect(tex,box,false,Color(Color.WHITE,alpha))
