extends RefCounted



const DYES: = {
	"x": "21152f", "k": "382046", "d": "4e316d", "v": "7747ae", "p": "ae77e8", "l": "e0acff",
	"s": "454167", "u": "69699d", "i": "a39cdc", "j": "dedfff", "w": "fffbea", "c": "ffdfad",
	"b": "d89878", "a": "a65a59", "m": "703955", "h": "ffada2", "r": "fc627e", "R": "c2305a",
	"g": "ffd255", "G": "d68031", "o": "ff8937", "O": "da4527", "y": "b6fff6", "f": "44dad5",
	"t": "328bc0", "n": "255782", "z": "b2ee67", "e": "45ac84", "P": "d453b3", "L": "ff93d5"
}
const WINDUP: = 4
const STRIKE: = 5
const COUNT: = 6
var image: = Image.create(40, 35, false, Image.FORMAT_RGBA8)
var stride: int
var lift: int
var wind: int
var hit: int

func paint(kind: String, frame: int, keep: bool) -> Image:

	stride = [0, 1, 0, -1, 0, 0][frame]
	lift = [0, 1, 2, 1, 0, 0][frame]
	wind = int(frame == WINDUP)
	hit = int(frame == STRIKE)
	match kind:
		"Rat": mouse(keep)
		"Skeleton":
			if keep: chipmunk()
			else: bunny()
		"Tome":
			if keep: tablet()
			else: grimoire()
		"Scribe":
			if keep: inkling()
			else: owl()
		"Cultist":
			if keep: ember()
			else: lantern_bat()
		"Hound":
			if keep: croc()
			else: fox()
		"Golem":
			if keep: plush()
			else: garden()
		"Drone":
			if keep: moth()
			else: bee()
		"Echo":
			if keep: dew_spirit()
			else: wisp()
		"Knight":
			if keep: turtle()
			else: snail()
	return image

func stamp(x: int, y: int, pattern: String, flip: = false):
	var rows: = pattern.split(" ")
	for row in rows:
		for j in row.length():
			var ink: = row[j]
			if ink == ".": continue
			image.set_pixel(x + ( - j if flip else j), y, Color(DYES[ink]))
		y += 1

func boots(x: int, pattern: String):
	var reach: = stride * 2 + hit
	stamp(x - 6 - reach, 29 - int(stride < 0), pattern)
	stamp(x + 3 + reach, 29 - int(stride > 0), pattern)

func wing(x: int, y: int, flip: bool):
	if stride == 1 or wind:
		stamp(x, y - 7, "....ww ...wyw ..wyyj .wyyj ijyjj.w ijijjwj .iijjj ..ii", flip)
	elif stride == -1 or hit:
		stamp(x, y, "wwwwwwww ijjjyyw .iijjjww ...iijj ....ii", flip)
	else:
		stamp(x, y - 4, "......ww ...wwwyw .wwyyyj wyyyjjww .jjijjj ...iii", flip)

func mouse(cheese: bool):
	var x: = 8 + 2 * hit - wind
	var y: = 11 - lift + wind
	stamp(2, 19 + 2 * stride - 3 * wind, ".hhh h...h h..rr r..R rr..r .rh..r ..rhhhhrr ....rrrR")
	boots(18, ".ms. .hhb hrrr")
	stamp(x, y + 7, ".....iiiii ...ijjjiiii ..ijiiiuuuuu .ijiiuuuiiuuu .iiiuuiiuiuusu iuiuuiiuuuuusss iuuuuuuuussssss usuusuussssssk .ussuusskkkkk ..kkkkkkkk")
	if cheese:
		stamp(x + 5, y + 4, ".bbbbb bccchbb bcchhrb .bhhrb ..bba")
		stamp(x + 4, y + 3, ".......bb........bb .....bcwwccbb..bcchb ....bcwwwwcccbccchrb ...bcwwwwwwwwccbabb ..bcwbbwwwccwwwccb .bcccbbcccccbwwwwcb .bcccbbcccccbwwwwcb .bccxxxccccxxxwwccb .bcbxwxccccxwxwccbb .bbbxxxccccxxxcccbb ..ahhhcccxxcccchhhb ..bbbhcwwrrwwwchhb ...abccwwwwwwwwcb ....aabbcccccbbb .....nnfffffffnt ....tnnnyffynnt")
		stamp(x - 1, y + 3, "...bbb ..bcwcb .bchhhcb bchhrrhb bbhrrrhb .bbrhhb ..bbbb")
		stamp(x + 5, y - 4 + wind, "......ggg ....ggwwgg ..ggwwggggg .gcggggGGggg ggggGggGGgggg goGggggggggGg oooogggGGgggo .GOooooooooG")
	else:
		stamp(x + 16, y + 1, "..iii .ijjji ijhhhhj ihhrrhi uhhrrii .uiiiu")
		stamp(x + 5, y + 3, "......jjjjj ....jjwwjjjji ...ijjjjjiiiii ..ijjjjjiiiiiii ..ijiiiiiiiiiiii .iiiiiixxxiiiixx .iuuiiixwxiiiiwxu .iuuiiixxxiiiijji .uiiihhhjjjjjwwwwxx .uuurhhjjwwwwwwwrrr ..uuuiijwwwwwwwwwb ...uuiijjwwwwwwcb ....suuiijjjjjbb ...kRRrrrrrrRRR ..RRrrhhrrrRRR .RrrRRRRGggG")
		stamp(x + 1, y - 1, "...jjjj ..jwwwji .jhhhhhjui ihhrrrrhji ihrRRRrhii ihrrRRrhiu .ihrrrhhu ..uiiiuu ...uuu")
		stamp(x + 8, y - 4 + stride, "........zzz .zzz...zzee .zzeee.zzze ..ezezezee ....eee.. ...wwwe. ..wwgww ...www")
		stamp(x + 11, y + 14, ".eee ezzze .ezze ..ee")
		stamp(x + 5, y + 14 - stride, ".Rrrrhrrr rrhhrrRR RrrRR ...Rr")
	if wind: stamp(x + 10, y + 8, "x..xx......x .xxx......xx")
	if hit:
		stamp(x + 11 if cheese else x + 15, y + 13, ".xxxx. xwxxwx .xhhx")


func bunny():
	var x: = 10 + hit * 3 - wind * 2
	var y: = 12 - lift + wind
	boots(20, ".cb. cwwc bccb")
	stamp(x - 4, 21 + stride, ".ccc cwwwc cwwww bcccb .bbb")
	stamp(x, y + 6, ".....ccccccc ...ccwwwwwwwc ..cwwwwwccccc .cwwwwwcwwwwwc .cwwwccwwwwwwc cwwccwwwwwwwwc cwwccwwwwwwwwc cccccccwwwwwwc .bccccccwwwwc ..bbbccccccb ....bbbbbb")
	for i in [2, 12]:
		if wind or hit:
			stamp(x + i - 6, y - 3 - i / 6, "..ccccc .cwwwwwcc cwwhhhhwwc .cwwhhhwwwc ..ccccccccc")
		else:
			stamp(x + i, y - 8 + stride * (1 - i / 6), ".ccc cwwwc cwhwc cwrhwc cwrhwc cwrhwc .chhwc .cwhwc ..cwwc ...cc")
	stamp(x, y, ".....cccccccc ...ccwwwwwwwwcc ..cwwwwwwwwwwwwc .cwwwwwwwwwwwwwwc .cwwwwwwwwwwwwwwwc cwwwwwwwwwwwwwwwwc cwwwwxxxwwwwwxxxwc cwwwwxwxwwwwwxwxwc cwwwcxxxwwwwwxxxwc cwwhhhwwwmmmwwwhhh .cwwhhwwwwrwwwwhhc ..ccwwwwwwwwwwwcc ...ebbccccccccbe ...zzzeeeeeeeezze ..zzezzezzzzeeee ..eee..eeze")
	stamp(x - 1, y + 1, "..zz.e .zeze. eewww. .wwggw .wgggw ..www")
	stamp(x + 3, y + 14 + stride, ".cc cwwc cwwc .bb")
	stamp(x + 12 + hit, y + 14 - stride - wind * 2, ".ccc cwwwc .ccc")
	if wind: stamp(x + 5, y + 6, "www.....www mm......mm www.....www")

func chipmunk():
	var x: = 12 + 2 * hit - 2 * wind
	var y: = 10 - lift + wind
	boots(21, ".ab. bccb abba")

	stamp(2, 11 + stride + wind, "...bbbbbb ..bcccccbb .bccaaaaacb bccaabbbaab bcaabcccbaa bcaabc..bba bcaabb...a bcaaabb bccaabb .bccaabb ..bccaaabb ...bccaaaab ....bccaaaab .....bbcccaab .......bbbcbb .........bbb")
	stamp(x, 23 - lift, "....bbbbb ..bbcccccb .bcbbbcwwcb bcbaabccwwcb bbaaabccwwcb bbaabccwwwcbb abbaccwwwwcb .abccwwwwcb ..abbbcccbb ...aaaaaaa")
	stamp(x, y, "..aaa........aaa .accca......accca .arhcbccccccbchra .abccbaabbaabccba .bcbbbaaacaaabbcb .bcbbbaabcbaabbcb bcbbbbbbbcbbbbbbbb bbbbbbcccwwcccbbbb bbbbxxxccwwccxxxbb bbbcxwxwwwwwwxwxbb bccwxxxwwwwwwxxxwc bwwhhwwwxxxwwwhhww bbwccwwwwrwwwwcccw .abccwwwwwwwwwccb ...abbcccccccbb .....aaaaaa")
	stamp(x + 1, 24 + stride, ".bb. bccb .bb")
	stamp(x + 13, 22 - 2 * wind - stride, ".bbb bccb .aa")
	stamp(x + 8, 20 - 3 * wind, "..aaa .abbba aaaaaaa GggcggG .GgcgG ..GGG ...G")
	stamp(x - 2, y - 3, "....gg .gg.gw ggGggG .GgcgG ..GgGg ..ggGgg ...Ggg ...G")
	if hit: stamp(x + 8, y + 12, "xxx xrx .x")

func grimoire():
	var y: = 9 - lift - 2 * wind + hit
	for side: int in [-1, 1]:
		wing(20 + side * 8, y + 9, side < 0)
	stamp(14, y + 18 + stride, "..rrrh ..rhr ..rh .rR R")
	stamp(9, y + 2, ".gww.............wwg .gwwwcc.......ccwwwg .gwwwwwccc.cccwwwwwg gcwwwbbwwwwwwwbbwwwcg gwbbbbcwwcgccwcbbbbwg gccccbbbcgwgcbbbccccg GggggcccbgggbcccggggG GppppgggggGgggggppppG GplppppvvvGvvvpppplpG GppvvvkkkdddkkkvvvppG GpvkkkxxxxxxxxxkkkvpG GvvxxxyyxxxxxyyxxxvvG GvvxxxyfxxxxxyfxxxvvG GvvxhhxxxrrrxxxhhxvvG GgvvddxxxgggxxxddvvgG gggggppvvvgvvvppggggg .GGGGgggggwgggggGGGG .........ggg")
	stamp(16, y - 2 - stride, "zzz....zzz .eze..eze ..eeezee ...gwe ....g")
	if wind or hit: stamp(17, y + 13, "..g .gwg gwwwg .gwg ..g")

func owl():
	var y: = 6 - lift - wind
	boots(20, ".G.. bgGb GGGG")
	stamp(12, 20 - lift, "..ttfffffft .tffttttttft tffttcwwctfft ttttccwwccttt ntntccggcctnt nntttcwwctttn nnnnttggttuunn nnntnntttnnnttn .nnnnttggttnnn")
	stamp(10, y + 3, "cc..............cc cwc............cwc .cwccccccccccccwc .bcwwwccwwccwwwcb bcwcwwwwccwwwwcwwb bcggggggccggggggcb bgGwwwgggggwwwgGgb bgwwwxxgggwwwxxwgb bgwwwxxgogwwwxxwgb bcgwwwggogggwwwgc .bbgggcwoocggggb .bchhhcwwwwchhhcb ..bbccwwwwwwccbb ....abbccccbba")
	stamp(11, y + 8, ".GGGGG..GGGGG GwwwwwGGwwwwwG GwxxxwggwxxxwG GwxxwwoowxxwwG .GwwwGoogwwwG ..GGG.oo.GGG")
	stamp(7, y + 1, "......nfffffff ....nffyyyyyffff ...nffyfffftttttt ..nfffttttgggttttt ..nttttggggwgggggtt .nttgggggttgttttggggg nttttnnttttttttttttn ..nnnnnnnnnnnnnnnn")
	stamp(6, y - 2 + stride, "www. cwww. .cwww. .bcww ..bcwc ...bcw ....bwc .....b")
	stamp(19 + hit * 2, 22 - wind * 4 + stride, ".gg.........gg gwcc.......ccwg gwwwcc...ccwwwg GgbwwwccgwwwbgG .ggbbwwggwwbbg .ttgggggggggnt ..nntttgtttnn ...nnnngnnnn")

func lantern_bat():
	var y: = 9 - lift + wind
	for side: int in [-1, 1]:
		var dx: = 20 + side * 6
		stamp(dx, y + 8 + stride * 4 - 3 * wind, ".......oo .....oogc ..ooogggo .oggggGGo oggoGGGo ogGOO.Oo GGoO..o GO.O .o", side < 0)
	stamp(15, 25 - lift, "mm........mm mm........mm mm........mm mm........mm")
	boots(20, ".mm. .Gb. ggg")
	stamp(12, y + 8, "....RRRRRR ..RrooooorrR .RoggggggggoR .RoggwwwwggoR RrggwwwwwwggR RogggwwwwgggoR RrggggggggggrR .RorooooooorR ..RRroooorRR ....RRRRRR")
	stamp(10, y + 1, ".o................o .ogo............ogo .oggo...oooo...oggo .ogrroooggggooorrog .orhroggggggggorhro ..orroggccccggorro ...oooocwwwwcoooo ..oocccwwwwwwcccoo .ooccxxwwwwwwxxccoo .oocxxxwwwwwwxxxcoo .oocxwxwwwwwwxwxcoo .OohhhwwxxxxwwhhhoO ..OohhwwwrrwwwhhoO ...OocwwwwwwwwcoO .....OOooooooOO")
	stamp(16, y - 3 + stride, "..rr .rhrr ..rrh .rrhhr rrhgggr rrggwgr .rgggr ..rrr")
	if wind or hit: stamp(16, y + 16, "...w ..www .wwwww ..www ...w")

func fox():
	var x: = 10 + hit * 2 - wind
	var y: = 10 - lift + wind
	stamp(3, 13 + stride * 2 + wind * 2, "wwwww cwwwwww .ccwwwooo .gggoooooo ..oooOOooo ..ooOOOOOO ...OOOOhhOO ....OOorrrr ......OOrrr")
	boots(18, ".ma. .ma. abb.")
	stamp(12, 26, "aa........a aa........aa am.......ma")
	stamp(9, y + 8, "....ggggoo ..oggooooooo .ogoOOOoooOOo .ooOooccccOOo ooOOoocwwccOOo ooOoooccwwwcOo oOooooccwwwcoo OOOooobcwwbbba .Oaaaabbcccba ...aaaaaaaa")
	stamp(x + 2, y + 1, "o...............o go.............go ggo..........oggO oggooooggggooggcO ogbcgggggggggbccO ogbbgoooogogoccbO .oggoooogccgooooO ..oooogccwwcgoooO ..oooxxxcwwcxxxoO .ooocxwxcwwcxwxcOo .oocwxxxwwwwxxxwco .ccchhhwwwxxwwhhcc cwwwccwwwwxxwwwwww .cwwwwcwwwwwwwwwc ...ccwwwwwwwwwcc ...tfffffyffftt ..tnnttfyyfttn ....tttgggtt .......gwg")
	stamp(6, y + 14 - stride, ".ff...ffffff tffftffyyyyy .tfffffnnt ...tttn")
	if wind: stamp(x + 6, y + 8, "xx.......xx ..x.....x")
	if hit: stamp(x + 9, y + 13, ".axxxxxa xwxxrrxw .xrrrrrx ..bwwbb")

func garden():
	var y: = 7 - lift - 2 * wind
	boots(20, "eeene tnnnt nnnnn")
	stamp(12, 20 - lift, ".eeeeeeeeeee .nttzzzzzzttn tnneegwwgeennn tnnngwyfwgnnnn ntnngffyygnntn nnntngffgntnnn .nnnntggtnnnn .GggGGGGggggG ..nnnnnnnnnn")
	stamp(11, y + 3, "...zzzzzzzzzz ..zyyyyyyyzzzee .zyyzzzeeezzzzze zyyzeeeeeeeeeezee zzeeeeeeeeeeeeeee eetttgtttttgtttee enttnnnnnnnnnttne ennxxxxxxxxxxxnne nnkxxxyyxxxyyxknn nnkxxxffxxxffxknn nntxxxxxxxxxxxtnn .ntttnnnnnnntttn ..tnnnnntnnnnnn ...gggggwggggg")
	stamp(12, y + 1 + stride, ".hh.h hhhrhh .hggw. .rhgr .h.h")
	stamp(16, y - 1 + stride, "zzzz....zzz .ezzz..zyyz ..eez.ezze ...eeeee .....e")
	for side: int in [-1, 1]:
		var x: = 16 + side * (9 + hit * 3)
		var h: = 17 - side * stride - 5 * wind + 4 * hit
		stamp(x, h, "..zzzz .zyyzze zyzzeeee zeeeeete eetggtte etgwwgtt ettggnne GggggggG tnnnnnnt .ttnnnt .nnnnnn")

func bee():
	var y: = 9 - lift - 2 * wind
	for side: int in [-1, 1]:
		wing(20 + side * 8, y + 9, side < 0)
	stamp(10, y + 2, "..gg..........gg .gwgg........ggwg ..GGG..ggggg.GGG ....GggwwwwwggG ...ggggggggggggg ..ggggGgggggGgggg ..ggGkkkkkkkkkGgg .gGkkxxxxxxxxxkkGg .ggkxxyyxxxxyyxkgg .GGkxxfyxxxxfyxkGG ..GkkhhxxxxxxhhkG ..ggGkkkkkkkkkGgg ...ogggggggggggo ....mmmmmmmmmmm .....ogggggggo ......GGGGGGG ........kk .........g")
	stamp(15, y + 14, ".GggggggG .OGggggGO ..GGkkGG ...gwwg ...gcgg ....gG")
	if wind or hit: stamp(14, y + 12, "....g ...gwg ..gwywg .gwyyywg ..gwywg ...gwg ....g")

func wisp():
	var y: = 6 - lift - wind
	stamp(11, y + 14, ".....jjjjjjjj ...jlllljlllllj ..jlppppggpppplj ..lppvvggggvvppj ..lpvppgwgpppvppl .lpvvpplglpppvvpl .lpvvppplppppvvpl .pvvvppplppppvvvp plpplppplppplppll p..llpplllppl..lp ...l..lp.lp....p ......l")
	stamp(11, y + 9, "...llllllllll ..lljwwwwwwwwjl .pljwwwwwwwwwwjl .plwwwkkwwwwkkwj ppjwwwkxwwwwkxwwl ppjwwwkxwwwwkxwwl .pjwLLwwwwwwwLLj .pljwwwwwwwwwwwj ..plljwwwwwwwjl ...vvpplllllpv")
	stamp(7, y + 3, ".......zzzzzzzz ....zzzzeeeeeezzzz ..zzeeeefffyeeeeeezz .zeeettttfffee..eeeezz eeeettteeeeeeee....eeeeez ttttteeeeeeeeeeeeeeettttt ..ttttttttttttttttttt")
	stamp(12, y - 1, ".l....l ..ll.lll..ll ..plljwjl.ll .lpljwwwjlpl .plllljllllp ..pplggglpp ...pppppp")
	stamp(16, y + 20, ".pppgppp ..vgwgpp ..ppgpp")
	stamp(7, y + 15 + stride * 2, ".ll .jw jjw .lj")
	stamp(28 + hit, y + 15 - 3 * wind - stride, ".jll jwwl jwl .l")


func snail():
	var y: = 11 - lift + wind
	var x: = 20 + 3 * hit - 3 * wind
	stamp(5 - stride, 26, "........yyyyyyyyyyyyyyyyy ..yyy..yfffffffyyyyyyyyyyf yffffyyfffffffyyyyyyyyyyyy .ttffffffffffttffffffffftt ...tttttttttt..ttttttttt")
	stamp(6, y - 1, "......llllll ....lljjjjjll ...ljjppppppll ..ljppvvvvvppll .ljppvpllllvvpl .ljpvpljjjlpvpll .lpvpljpppjlpvpl lpvvljpvvpljpvpl lpvpljpvlpljpvpl lpvpljpppljpvvpl pvvpplllljppvvpl pvvpppppppvvvvp .pvvvvvvvvvvvp ..pvvvvvvvvvp ...ddvvvvvvd .....dddddd")
	stamp(x, y + 2, ".yy........yy ywwy......ywwy .ff........ff ..ff......ff ...yyyyyyyy ..ywwwwwwwwy .ywwwwwwwwwwy ywwwwwwwwwwwwy ywwxxwwwwxxwwy ywwxxwwwwxxwwy ywhhwwxxwwhhwy fwwwwwwwwwwwwf .ffwwwwwwwwff ..fffffffff")
	stamp(9 + stride, y - 5, ".ll..w..ll .ppljwjlp .lpjwwwjp ..lpgggpl .eepppppee ezeeeezee")
	if hit: stamp(x + 6, y + 12, ".x. xrx .x")

func turtle():
	var y: = 11 - lift + wind
	var x: = 21 + hit * 2 - wind * 4
	stamp(4, 22 + stride, "zz zzee .zeee ..eeee")
	for i in [-1, 1]: stamp(16 + i * (6 + stride * 2), 26, ".eeeee ezzeee zzzze. .ezee ..ee")
	stamp(6, y + 3, ".......zzzzzz .....zzzzzzzze ...zzeeezzeeeeze ..zeeettzzttteeez .zeetttzeezttttte zzetttzzeeezttttee zezzzzeeeeeezzeeze ezeeeezzeeezeezzze eeeetttzzzzttteeee ffffffffffffffffff ggggcggggggggcgggg .GggggggggggggggG ...GGGGGGGGGGGG")
	stamp(x, y + 6, "....zzzzzz ..zzwwzzzzz .zwwwzzzzzzze zwwzzzzzzzzzzz zzzzzzzzzzzzzze zzzxxxzzzzzxxxe ezzxwxzzzzzxwxe ezexxxzzzzzxxxe eyhhyyyyyyyhhye .eyyyccxcyyyye ..eeeyyyyyyee ....eeeeeee")
	stamp(4 + stride, y, ".....eeeeeeeeee ..eezzzzzzzzzzzze .ezzzzzeeeeeeeeeezze eeeeeeeeeeee.....eee .tteeetttttteeettt ....tttttttttttt")
	stamp(9, y - 6, ".....l ...llwl..l .l.lwwl.ll .llljwjllp .pllljllpl ..pppLLpp ...PPPPP")
	if hit: stamp(x + 5, y + 14, "..xxx .wxxxw")

func tablet():
	var y: = 6 - lift + hit
	var spread: = wind + hit * 2
	stamp(10 - spread, y + 2, "....jjjjjjj ...jiijjjii ..jiuuiiiiu .jiuuppgpp .juuvvgwgv .iuudvvgvd .iuudkkkdk .iuudxxxx .iuudxxxkd .iuudxxxxx .iuudxxxxx .iuudxxxx .iuudxxxkd .iuudxxxkd .iuudxxkd .iuudkkd .iuuuvvvv .jiiupplll .uuuuvvvv .ukkksss ..sssss")
	stamp(19 + spread, y + 2, ".jjjjjjj .jijiuiij .iiiuiuuij .pppguuuii ..pgwgvuui ..vvgvvuui ...ddkduui ..kkxxduui .kxxxxduui .xxxxxduui .xxxxxduui ..kxxxduui ...kxxduui ...kxxduui ..kxxxduui ..kkkkduui .vvvvvuuui .plllpuuii vvvvvvuuuu sssssskkk ..ssssss")
	stamp(15 - spread, y + 10, "ffy fyy fft")
	stamp(22 + spread, y + 10, "ffy fyy fft")
	stamp(17, y + 13 - hit, "...y ..yfy .yftfy ..yfy ...y")
	for side: int in [-1, 1]:
		stamp(17 + side * (13 + hit), y + 10 + stride * side - 3 * wind, ".pppp pggggp pgyygp vgyygv vggggv .vvvv ..gg ..y")
	stamp(13, y - 2, "zzz........ee .zeez...zzzze ..eeez.ezee ...eeezzee eee..eee....ee zzzeeeeeezeeze eeeee..ee..ee")


func inkling():
	var y: = 7 - lift - wind
	for i in 4:
		var wave: = stride * (1 if i % 2 else -1)
		stamp(9 + 5 * i + wave, 23 - lift + wave, ".pvvp .vddv .pdv .llv .ppp pv.p vp")
	stamp(8, y + 3, "......ggggggggg .....gwwwwwwwwwg .....bcccccccccb .....spppplppppv .....gggggwggggg ....gnnnnttttnnng ...njyyyjjjjjyjjjn ..njwytttttjjttjjjn .njwttvppplllllptjjn .nwtlppvddvvvvvpptjn .nytppdxxxxxxxxdvtyn .nftvxxxyyxxxyyxxvfn .nftvxxxyfxxxyfxxvtn .ntyvxLLxxxgxxxLLvtn .ntttvvvvvgwgvvvdvtn ..ntttpppvvvpppvvtn ...nnntttttttttnnn ....nnnnnnnnnnnnn")
	stamp(7 + wind * 2, y - 2 + stride, "....ww ...www ..wwcc .wwwc .wwcc wwcc. wccw. ccc.. cb. b. b.")
	stamp(12, y + 2, "..ccccccc .cbbbbbbbb .gbaaaaaaG gggggwwggggg")
	stamp(25 + hit * 2, y + 9 - 3 * wind, "......p .....lp .....lp ....plp ....pv ....vv ..pvvp lppvv ppvv")


func ember():
	var y: = 7 - lift + wind
	boots(20, ".Oo. .og. ooo")
	stamp(9, 20 - lift, ".jui.......iii....i. .usui..j..iusu...ju. .sssuuiuiiussuu.iuu. .uussuusuuuuuuusus. .suusssuuuooosuuus. .ssssssoooggossuss. .sssooogggOOGssuss. ..sOooggOssssooss. ..ossoossssssOoo. ...ssskkkssskks. ....kkkkkkkkkk")
	stamp(10, y + 4, "....goo......ogo ...oggggooooggggo .gooogggggggooooggo .gggggcwwcccggggggg .ogggccwwwwwccggggo .oogccwwwwwwwccggoo oooogwxxxwwwxxxwgooo ooggcwxyxwwwxyxcggoo .ogccwxxxwwwxxxwccgo .ogchhhwwwxxwwwhhhgo ..oocccwwwwwwwwccoo ...oooooggggggoo ....ssusogggosss")
	stamp(16, y - 3 - stride, "....o ...go ...ggo .oogwo .ogwwgo ooggwggg .oggggo ..oooo")
	for side: int in [-1, 1]:
		stamp(20 + side * 8, y + 6 - 3 * wind + stride * side, "..giij .oguj gggu oggs ooooi .ouiu", side < 0)
		stamp(17 + side * (8 + 2 * hit), 21 - stride * side - 3 * wind, ".cgg. coggo gooOo .ooo")

func croc():
	var y: = 12 - lift + 2 * wind
	boots(18, ".sk. .kk. ogg")
	stamp(3, y - 1 + stride, ".g .go .go.g .gooGo .ooogg .OsooOOog .ssussoogo ..usuusssu")
	stamp(12, 26, ".ss.......s sss......sss ss.......sss")
	stamp(8, y + 2, ".....o .....go..g .g..ogg.ogo .goOussOsso..o ooosuussuuuooog .ussuussuuuuuuss uiiiiuuiiiiiuuuu uuuggussuuuuuuuuu ussooOGuusssuusss suusssOOssoooooss .sssuuusoooggggoos ..skksussssoooOss ....ksssssssskkk")
	var x: = 16 + hit - wind
	stamp(x, y + 4, "...jjjjj...jjj ..iiijjii.iiiji .iuggguuiiugggiu ugwgxxguuugwxggiu ugggxxgussggxggsu usgggguussugggusu ssuusssuuiuussuuui ssuoooouuuuuuuuuuuu sssOOrriiiiuiigiuig sssuoouuussuusssuss .ssuuuuwxxxxwxxwxxx ..ssgggccgggggcggg ...OOoooooooooooO")
	if hit:
		stamp(x + 3, y + 13, ".xwwxxxxwwxxxxwx .xwxxxxxxrxxxxxx ..xrrrrrrrrrrrrx ..ggggggggggggg ...OoooooooooO")


func plush():
	var y: = 8 - lift - 2 * wind
	boots(20, "aabb bccb bbbb")
	stamp(12, 20 - lift, ".bbbbaaaaabbbb bccbcbbbbbcbbc bbbbccwwwccbbb abbccrrwrrccbb abbcrhhrrhrcbb abbcrrrrrrrcbb aabccrrrrrccba aabcccrrrccbba .bbbbbbrbbbba ..aaaaabaaaa")
	for side: int in [-1, 1]:
		stamp(17 + side * 8, y, ".bbbb. bccccc bchhhcb bchrrcb bbhrhbb .bbbbb")
	stamp(10, y + 2, "......cccccccc ....ccwwcwwwwccb ...ccwwwcwwwccccb ..ccwwwwcwwccccccb .bcwwwawcaccccbbbbb .bcwwcccaacccbbbbbb .bcwccccaacccbbauub .bccxxxcccccbbulllub .bccxwxcccccbbullplb .bccxxxccwwccbuplpub .bchhhcwwxxwwccuuubb .bbbhhcwwmmwwchhhbb ..bbbbccwccwcchhbbb ...aaabbbbbbbbbbaa ....ttffffffffff ....nntttfyyfttn")
	stamp(24, y + 9, ".iii iwxwi ixxxi iwxwi .iii")
	for side: int in [-1, 1]:
		var h: = 20 - stride * side - 5 * wind + 3 * hit
		stamp(16 + side * (9 + hit * 2), h, "..ccccc .ccwwwcb ccwwccbb cchhhchb bchhhrbb bbhrrrbb .bbrrbb ..bbbb")

func moth():
	var y: = 9 - lift - 2 * wind
	for side: int in [-1, 1]:
		var wing_y: = y + stride * 3 + hit * 3
		stamp(20 + side * 4, wing_y, ".........ll .......llwwl .....llwwwwl ...llwwLLwwp ..lwwLPPPLlp .lwLLPvvPLlp lwLLPvllPLpp wLLPvllvPlp lwLLPvvPLp .lwLLPPplp ..lwwwllp ...llllp ..ppllllp .plwrrLlp .pllLLlp ..pppp", side < 0)
	stamp(14, y + 1, "pp........pp .ll......ll ..lp....pl ...pgwwgp. ..gwwwwwwg .gwccccccwg .gcxxxxxxcg .gcxyyxyyxg .gcxyfxyfxg .gcxhxxxhxg ..gccccccg .ggggwwgggg ..rLLLrrrR ..RrrrhhrR ..rhhrRrrR ..Rrrrhhrr .ggggwwgggg ...GGGGGG ...r...r ..r")
	if wind or hit: stamp(16, y + 10, "....w ...wcw ..wcgcw .wcgwgcw ..wcgcw ...wcw ....w")

func dew_spirit():
	var y: = 6 - lift - wind
	for side: int in [-1, 1]:
		wing(20 + side * 8, y + 12, side < 0)
	stamp(11, y + 5, ".......yyy .......ywy ......ywyyf .....ywwyyff ....ywwyyyyff ...ywwyyyyyyff ..ywwyyyyyyyyff .fwwyyyyyyyyyyff fwwyyyyyyyyyyyyff fwyyyyyyyyyyyyyyf fyyyxxxxyyyyxxxxyf fyyyxyxxyyyyxyxxyf tfyyxxxxyyyyxxxxyf tfyyyhhyyrsyyhhfyf .tfffyyyyyyyyffft ..ttfffyyyyffftt ....tttffffttt .......tttt")
	stamp(16 + stride, y, ".....g g...gwg...g gg.gwcwg.gg .ggggpgggg .GggplpggG ..GGGpGGG")
	if wind or hit: stamp(17, y + 16, "...y ..yfy .yftfy ..yfy ...y")
