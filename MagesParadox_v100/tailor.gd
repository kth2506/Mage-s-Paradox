extends RefCounted

const NAMES := [
	["원래 옷","Original"], ["별깃 케이프","Star cape"], ["갈래 예복","Split coat"],
	["시계 허리띠","Clock sash"], ["깃털 모자","Plumed hat"], ["구름 망토","Cloud train"], ["반월 대례복","Lunar regalia"]
]
const FLAGS := ["archipelago_unlocked","spire_unlocked","tower_crowned","dream_crowned","sky_crowned","ink_crowned"]
const COLORS := {"#":"241936","d":"352044","v":"503064","m":"795099","p":"ba79ad","r":"a24269","s":"ed8099","w":"fff0ca","g":"f5bc68","b":"995461","a":"81ecee","t":"38829c"}
const CAPE := [
	".....####........",
	"...##sggg#.......",
	"..#psrrbbbg##....",
	".#smrrrdrswwg##..",
	"#pmrrddrpgatgb#..",
	"#mrrdbggbbgb##...",
	"#dbggbd###b#.....",
	"#gb###...........",
	"##..............."]
const COAT := [
	".....#dmmvdd#...",
	"....#vmppmdv#...",
	"...#vmmvmdgv#...",
	"..#vmvvmdgwmv#..",
	".#vmmvmdgwmvm#..",
	"#pmvvmdgwmvdmp#.",
	"#gmmmdgwmmvdvgg#",
	".#ggdgwmvddgg##.",
	"..#bgwvddgg##...",
	"...#gvvgb##.....",
	"....#gb#........"]
# Different hems remain visible below the earned shoulder and waist pieces.
const PETAL := [
	".......#ssppsm#.....",
	"......#ssprsmv#.....",
	".....#ssprrsmmv#....",
	"....#sprrrsmmvvr#...",
	"...#srrpsrsmvrpsm#..",
	"..#prpssrpsmrpssm#..",
	".#prpssrmpsmrpssrm#.",
	"#pmpwsrmpwsmmpwssm#.",
	"#mswsrmpswsmrpswsr#.",
	"#sssm##pswsmr##pss#.",
	".###...#smrm#..###..",
	"........####........"]
const FROST := [
	".....#wwwpwppp#..",
	"....#wpppwpmmp#..",
	"...#tammmtavvt#..",
	"..#atmvvdtaavt#..",
	".#atmvvdtaavvta#.",
	"#atmvvdtaavvvtw#.",
	"#amvvdtaatvvtaw#.",
	"#wvvdtaatvvtaw#..",
	"#wvdtaatvvtaw#...",
	"#wdtaatvvta##....",
	"#wta##vvtaw#.....",
	"#wa#.#vtaw#......",
	".##..#taw#.......",
	"......###........"]
const KNIGHT := [
	".......#gggwwg#...",
	".....##bgggggb#...",
	"....#gvvvvvggv#...",
	"...#ggggggggggg#..",
	"..#rrmggbbgvvvg#..",
	".#rrmrggddgmmmg#..",
	"#rrmrggdddgvmvg#..",
	"#rmmggddvvgvgvg#..",
	"#mmggddvvmgvwvg#..",
	"#gggddvvmvggggg#..",
	"#gb##vvvvd#ggg#...",
	"##...#####.#g#....",
	"............#....."]
const SASH := [
	"......#rr#",
	".....#ssr#",
	"...##srr#.",
	"###ssrm#..",
	"#ssrmm#...",
	".#rrmg#...",
	".#mmg#....",
	"#ggg#.....",
	"####......"]
const BELT := [
	"..#bbbbbgggb#",
	".#ddddbgwwag#",
	"#bgggbdbgatb#",
	"#gwbgb##bgb#.",
	"#brsb#..#s#..",
	"#brrb#..#rs#.",
	".#bb#...#g#..",
	"..##.....#..."]
const PLUME := [
	".######.......",
	"..#waww##.....",
	"###waaaaw#....",
	".#wattawaa#...",
	"..##atttwat#..",
	"....###ttwa#..",
	".......##tgg#.",
	"........#gwag#",
	".........#gg#.",
	"..........##.."]
const TRAIN := [
	".............###",
	"..........###ps#",
	"........##pssrm#",
	"......##psrrrmv#",
	"..####psrrrmvvd#",
	"##ppssrrrmvvdd#.",
	"#ssrrrmmvvddg#..",
	".#rrmmvvddgg#...",
	"..#mvvdgggb#....",
	".#vvdggb###.....",
	"#ddggbd#........",
	"#ggb###.........",
	"####............"]
const COLLAR := [
	"##...............",
	"#wg##............",
	"#wwww##..........",
	".#wwpww##.....##.",
	"#wwpppwww#####wg#",
	".#ppwwwgwgwwwpp#.",
	"..#wwpgwaagpp##..",
	"...##pgtatg##....",
	".....##ggg#......",
	".......#g#......."]
const CROWN := [
	"......#......",
	".#...#w#...#.",
	"#w#..#a#..#w#",
	"#gg##gag##gg#",
	".#gwwgggwwg#.",
	".#gbggaggbg#.",
	"..#ggwwwgg#..",
	"...#######..."]

var cache := {}

func unlocked(meta: Dictionary) -> int:
	for i in range(5,-1,-1):
		if meta[FLAGS[i]] or int(meta.apprentice_pages)>i or int(meta.endless_best_floor)>30*(i+1): return i+1
	return 0

func current(meta: Dictionary) -> int:
	var limit := unlocked(meta)
	var choice := int(meta.outfit)
	return choice if choice>=0 and choice<=limit else limit

# One texel per original 12-pixel mage block. Leave face, hands and boots transparent.
func stamp(img: Image, rows: Array, x: int, y: int, accent: Color):
	for j in rows.size():
		for i in rows[j].length():
			var k: String = rows[j][i]
			if k==".": continue
			var color := Color(COLORS[k])
			if k in ["p","m","v","r","s"]: color = color.lerp(accent*Color(color.v,color.v,color.v),0.48)
			img.set_pixel(24+x+i,36+y+j,color)

func cloth(stage: int, front: bool, id: int, accent: Color) -> CanvasTexture:
	var key := Vector3i(stage,int(front),id)
	if cache.has(key): return cache[key]
	var img := Image.create(44,38,false,Image.FORMAT_RGBA8)
	if stage>=5: stamp(img,TRAIN,-21,-15,accent)
	var center := 2 if front else 0
	match id:
		1,7,10: stamp(img,PETAL,center-13,-13,accent)
		2,6,11: stamp(img,FROST,center-12,-13,accent)
		3,5,9,12: stamp(img,KNIGHT,center-12,-13,accent)
		_:
			if stage>=2 or id!=0: stamp(img,COAT,center-11,-13,accent)
	if id!=0 and stage>=2:
		stamp(img,["#gvm#","#gvvm#","#bgvvm#",".#bgvvm#","..#bgggb#","...#####."],center-6,-13,accent)
	if stage>=3: stamp(img,SASH,center-15,-10,accent)
	if stage>=3: stamp(img,BELT,-7 if front else -9,-10,accent)
	if stage>=1: stamp(img,CAPE,center-11,-13 if front else -16,accent)
	if stage>=4: stamp(img,PLUME,-16,-32 if front else -33,accent)
	if stage>=6:
		stamp(img,COLLAR,-9 if front else -11,-15 if front else -18,accent)
		stamp(img,CROWN,-7,-32,accent)
	var tex := CanvasTexture.new()
	tex.diffuse_texture = ImageTexture.create_from_image(img)
	tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cache[key] = tex
	return tex

func draw(g, feet: Vector2, scale: float, id: int, gait = null, local := false, cast := 0, flip := false, stage := -1):
	if stage<0: stage = current(g.meta)
	if stage==0 and id==0: return
	var front: bool = gait!=null and gait.row==gait.FRONT
	var pivot := Vector2(24,36)
	if gait!=null:
		flip = not local and gait.flipped()
		if front:
			pivot += Vector2(-0.5,0.7 if gait.frame%4!=2 else 1.7)
		elif gait.frame!=gait.IDLE and gait.frame%4>=2: pivot.y+=1
	elif cast==2: pivot.x+=1
	elif cast==3: pivot.x-=2
	var tex := cloth(stage,front,id,g.skins.COLORS[id])
	var size := tex.get_size()
	if flip: pivot.x = size.x-pivot.x
	var unit := 12.0*scale
	var box := Rect2(feet-pivot*unit,size*unit)
	if flip: box.size.x *= -1
	g.draw_target.draw_texture_rect(tex,box,false)
