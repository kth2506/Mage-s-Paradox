extends RefCounted

# The art is indexed by journal kind. Each form shares its expressions with
# the younger pet, but the eyes are positioned for its new proportions.

# Moon hare · streaming ears and a crescent cradle
const BUNNY := [
	"..ll.................ll..",
	".lwwl...............lwwl.",
	"lwhhww.............wwhhwl",
	"lwwrhhww.........wwhhrwwl",
	".lwwrhwww.......wwwhrwwl.",
	"...llwwwwww...wwwwwwll...",
	"......wwwwwgggwwwww......",
	"...w.wwwwgwawawgwwww.w...",
	".g..wwwwwwwwwwwwwwwww..g.",
	"gw..wwwwkkwwwwwkkwwww..wg",
	"gww.lwwkfkwwwwwkfkwwl.wwg",
	".gw.lwwwsdwwwwwdswwwl.wg.",
	".gw.wwhhwwwkwkwwwhhww.wg.",
	".gww.lwwwwwkdkwwwwwl.wwg.",
	"..agw.lwwwwwwwwwwwl.wga..",
	"...agwllrrwwgwwrrllwga...",
	"..agwwwlwhawgwahwlwwwga..",
	"....aaggwwwwwwwwwggaa....",
	".......aagggggggaa.......",
	"..........aaaaa.........."]

# Mirror cat · twin glass tails
const KITTEN := [
	"l......v.............v......l",
	".vm....vll.........llv....mv.",
	".vmb..vlhlv.......vlhlv..bmv.",
	".pmbv.vhhlvvvl.lvvvlhhv.vbmp.",
	"vmbv.vvlpplvvlvlvvlpplvv.vbmv",
	"vbtv.plpppbmbmbmbmbppplp.vtbv",
	"...vbt.pvkkkpppppkkkvp.tbv...",
	"...lbt.ppkfmpppppmfkpp.tbl...",
	"..pmtb.ppptmwwwwwmtppp.btmp..",
	".vpmtv.vhhplwkhkwlphhv.vtmpv.",
	"...vbtv.pvlwwwkwwwlvp.vtbv...",
	"....vbtv.pvlwwwwwlvp.vtbv....",
	"....vpbtvvbmmgmgmmbvvtbpv....",
	".....pmbvlwgtmgmtgwlvbmp.....",
	"......vmpplwbgtgbwlppmv......",
	".......ppplvwpppwvlppp.......",
	"........vplll...lllpv........",
	"........ppl.......lpp........"]

# Lantern spirit · star hat and ribbons
const WISP := [
	".............g.............",
	"...........gwgwg...........",
	"...........gagag...........",
	".........vvlvvvlvv.........",
	"........pvlvpvpvlvp........",
	".......pvlvvvpvvvlvp.......",
	"...g..pvvgggggggggvvp..g...",
	"...pgagawgwawgwawgwagagp...",
	".ppvvvvvvvvpppppvvvvvvvvpp.",
	"........bwwwwwwwwwb........",
	"..g...mwkkwwwwwwwkkwm...g..",
	"..wg..mwkfkwwwwwkfkwm..gw..",
	"gmb..tmmkbtwwwwwtbkmmt..bmg",
	".bmmt.mhhwwwkwkwwwhhm.tmmb.",
	"..btt.mbmmwwwkwwwmmbm.ttb..",
	"...bmmmttbbmmmmmbbttmmmb...",
	".....bttmmbggwggbmmttb.....",
	"......tbttmtgggtmttbt......",
	".........tbtbtbtbt.........",
	"...........tt.tt..........."]

# Maple kitsune · layered autumn tails
const FOX := [
	".w......o.............o......w.",
	"..ww....ag...........ga....ww..",
	"..wlw...awga.......agwa...wlw..",
	"..wwwa..ahwagggagggawha..awww..",
	"wwggwa.awgaagargragaagwa.awggww",
	"agggwa.aagwwarrgrrawwgaa.awggga",
	"..agggo.wgaaaaawaaaaagw.oggga..",
	".w.oaao.wwakkaawaakkaww.oaao.w.",
	"wwwaoo.waakaawwwwwaakaaw.ooawww",
	"wgggaga.whhwwwkwkwwwhhw.agagggw",
	"..waaagaaowwwwwkwwwwwoaagaaaw..",
	"....waaagaoowwwwwwwooagaaaw....",
	"...w.aaaaoaarhgaghraaoaaaa.w...",
	"....wwgooootmwwgwwmtoooogww....",
	".....wwaggrrrawwwarrrggaww.....",
	"......waaorrgawwwagrroaaw......",
	".......ooooaawwwwwaaoooo.......",
	"........oo..oo...oo..oo........"]

# Glacier penguin · emperor crest and long flippers
const PENGUIN := [
	"....b.............b....",
	"....mb...b...b...bm....",
	".....mbb.bwbwb.bbm.....",
	".....bwbmbwbwbmbwb.....",
	".....bbbtbtbtbtbbb.....",
	".....btttttttttttb.....",
	"....bttwwtttttwwttb....",
	".....twwwwtttwwwwt.....",
	".b..twwkkwwwwwkkwwt..b.",
	".mb..tkfkwwwwwkfkt..bm.",
	".bwt.tkkwwgggwwkkt.twb.",
	"bwt.twhhwwagawwhhwt.twb",
	"bwtttsrrrrrrrrrrrstttwb",
	"bbtttrrhssrrrsshrrtttbb",
	".btttbtwwwwwwwwwtbtttb.",
	"..bttptwwwwwwwwwtpttb..",
	"...bwpblwwwwwwwlbpwb...",
	".....oggwwgggwwggo.....",
	"..bwwwwwwwwwwwwwwwwwb..",
	"...btbmbbbbtbbbbmbtb..."]

# Flower jelly · a double bloom and broad leaves
const JELLY := [
	".............hhh.............",
	"..........rhhhrhhhr..........",
	".......hrhrwwrhrwwrhrh.......",
	"......rhwwhrrgrgrrhwwhr......",
	"......rhrrgggwgwgggrrhr......",
	".......rhwhrrgrgrrhwhr.......",
	".........rrhhrrrhhrr.........",
	"........tmmtttttttmmt........",
	"........mwwmmmmmmmwwm........",
	"......tmwwmmmmmmmmmwwmt......",
	"..t....mmmmmmmmmmmmmmm....t..",
	".mmt...mmmkkmmmmmkkmmm...tmm.",
	"tmwmt..mmkmmmmmmmmmkmm..tmwmt",
	".ttmmmtmmhhmmkmkmmhhmmtmmmtt.",
	"..mmtbtmmmmmmsrsmmmmmmtbtmm..",
	".tmwwmmttmmmggmggmmmttmmwwmt.",
	"...tttmmmmttmmgmmttmmmmttt...",
	"......tbbttmmtttmmttbbt......",
	".........ttttttttttt........."]

# Library owl · sweeping wings and living book
const OWL := [
	"........o.............o........",
	"........owg.........gwo........",
	".......aowga..aga..agwoa.......",
	".......aggaggggaggggagga.......",
	"....g..aggowwwogowwwogga..g....",
	"...gw..aowkkkwodowkkkwoa..wg...",
	"..gwwa.gowkfgwoaowgfkwog.awwg..",
	".awgag.aowokowogowokowoa.gagwa.",
	"g.aagogoagowwogagowwogaogogaa.g",
	".gaaagoooahhwwwgwwwhhaooogaaag.",
	"..oggaaooogwwwwawwwwgoooaaggo..",
	"...ogagaoopplllvlllppooagago...",
	".....oagooppvwwgwwvppoogao.....",
	".......ovppgg..g..ggppvo.......",
	"......vggwwwwwpgpwwwwwggv......",
	"......vwwaaaaawwwaaaaawwv......",
	"......vwwwwwwwwwwwwwwwwwv......",
	"......ppvvvvvvgrgvvvvvvpp......",
	".........pppppprpppppp.........",
	"...............r..............."]

# Star dragon · horns and spread wings
const DRAGON := [
	".........g.........g.........",
	"........gg...g.g...gg........",
	"........gmg..ggg..gmg........",
	"...b....tgggmgggmgggt....b...",
	"..bwt...tmgggggggggmt...twb..",
	"bwwmt.wttmmgmmmmmgmmttw.tmwwb",
	"bmmvvmtbtmmmbmbmbmmmtbtmvvmmb",
	"bmvpvlttmmkkmmmmmkkmmttlvpvmb",
	".bppvvlbmkfkmmmmmkfkmblvvppb.",
	"tbpvvlttmbtkwwwwwktbmttlvvpbt",
	"tbppvpmmhhwwwkwkwwwhhmmpvppbt",
	"..tbpppptwwwwwwwwwwwtppppbt..",
	"...tpptpttmwgggggwmttptppt...",
	"....tp.p.tmwwgwgwwmt.p.pt....",
	"......t..ttmbgggbmtt..t......",
	".........bmwmmwmmwmb.........",
	".........ttmwgtgwmtt.........",
	".........tgg.....ggt........."]

# Raccoon · travelling merchant with a striped pack
const RACCOON := [
	"....ooo...........ooo....",
	"....owwogggggggggowwo....",
	"....owhaagggggggaahwo....",
	".w....oaaagwwwgaaao....w.",
	".ago.oaoooowwwooooao.oga.",
	"oaog.aokfkoowookfkoa.goao",
	"oagwaoakkkoowookkkaoawgao",
	"aaooawwokoowwwookowwaooaa",
	"oaggawwhhwwdddwwhhwwaggao",
	"oagga.wwwwwodowwwww.aggao",
	"oaaaaooaggwwwwwggaooaaaao",
	".oaoooaoawwgagwwaoaoooao.",
	".waagowwaaawwwaaawwogaaw.",
	"..aggoagggagggagggaogga..",
	"...oggaogwwwgwwwgoaggo...",
	"....aaooaagggggaaooaa....",
	"....oo...oo...oo...oo...."]

# Prism beetle · split jewel carapace
const BEETLE := [
	"...........m...........",
	".........bwbwb.........",
	"........tbmtmbt........",
	"....t..tbwtttwbt..t....",
	"...mb..ttmtttmtt..bm...",
	".bwb..tbmmbmbmmbt..bwb.",
	"..bmmmtmmbwmwbmmtmmmb..",
	"tbmwmtmdddmmmdddmtmwmbt",
	"tbmmbtbdmdbbbdmdbtbmmbt",
	"pbbttbmdtdmmmdtdmbttbbp",
	"pbbtmthhmmmdmmmhhtmtbbp",
	".vpptbtttgggggtttbtppv.",
	"..pvptbmmwgggwmmbtpvp..",
	"...pvptwbbwwwbbwtpvp...",
	"....pvptmttbttmtpvp....",
	".....ptt.tt.tt.ttp....."]

# Phoenix chick · fan of flame
const CHICK := [
	".............r.............",
	"...........ragar...........",
	".........ragagagar.........",
	".........rgwwawwgr.........",
	".......rgwwggrggwwgr.......",
	"..r...aggggggagggggga...r..",
	".ag..agggwwgggggwwggga..ga.",
	"ragga.aggggggggggggga.aggar",
	".rahwgagggggggggggggagwhar.",
	"aggwaargggkkgagkkgggraawgga",
	"ragggagggkggaoaggkgggagggar",
	"aarggaaahhhgaoaghhhaaaggraa",
	"rragrraagwwwgagwwwgaarrgarr",
	".raaggagwwwwwwwwwwwgaggaar.",
	"..ragaaagwwwwwwwwwgaaagar..",
	"...oaaaaagggggggggaaaaao...",
	".....aogaaaggaggaaagoa.....",
	"......oa.aaa...aaa.ao......"]

# Snow seal · thick ruff, ice fans and tail
const SEAL := [
	"..............b..............",
	"............bwbwb............",
	".........bbwwbbbwwbb.........",
	"........bwwwwbbbwwwwb........",
	"....b..bwwwwwwwwwwwwwb..b....",
	"...bb..bwwwwwwwwwwwwwb..bb...",
	"..bwb..bwkfkwwwwwkfkwb..bwb..",
	"..bbmb.bwkkkwwwwwkkkwb.bmbb..",
	".bwbmb.bwpkpwdddwpkpwb.bmbwb.",
	".mbbwmbblhhwwpdpwwhhlbbmwbbm.",
	"bwmwwwbwwwwwwpppwwwwwwbwwwmwb",
	".bbwwlwwbbbbwwwwwbbbbwwlwwbb.",
	"..blbwllwwwwwwgwwwwwwllwblb..",
	"...bwblblbbmbgwgbmbblblbwb...",
	"....bwlbbwwwwgbgwwwwbblwb....",
	".....bbbwllwwwwwwwllwbbb.....",
	"........bbbbblllbbbbb........",
	".........bll.....llb........."]

# Thunder squirrel · forked thunderbolt tail
const SQUIRREL := [
	".g.........a.......a.........g.",
	".wg.......aga.....aga.......gw.",
	"..ggg.....awagagagawa.....ggg..",
	"..agwg...aaggawwwaggaa...gwga..",
	".aaagwg.aagggaawaagggaa.gwgaaa.",
	"..aagggaaggkkagwgakkggaagggaa..",
	"..oagggawakfkggwggkfkawagggao..",
	"..oaaagawwgkoggwggokgwwagaaao..",
	"oagggagwwhhwwwwowwwwhhwwgagggao",
	"aggggoa.wwwwwwodowwwwww.aogggga",
	".oagwgao.aawwwwfwwwwaa.oagwgao.",
	".oagaggg.oawgggggggwao.gggagao.",
	"....agggowwgawgwgwagwwoggga....",
	".....oaaagaaawgagwaaagaaao.....",
	"......aaaaaoaaaaaaaoaaaaa......",
	"......oo....oo...oo....oo......"]

# Nightcap sprite · spotted canopy and bells
const SPORE := [
	"..........srrsrrs..........",
	"......srhwwrrrrrwwhrs......",
	"....srwhrrrggrggrrrhwrs....",
	"...rwwrrgwwrgrgrwwgrrwwr...",
	"..srhrrrwwwrrrrrwwwrrrhrs..",
	".srwwrrrrgrrrwrrrgrrrrwwrs.",
	"srrhwwwrrrrwwrwwrrrrwwwhrrs",
	"sssssssrsssssssssssrsssssss",
	"..g.rssrsssssssssssrssr.g..",
	"...a.r..wwwwwwwwwww..r.a...",
	"....gw..wwwwwwwwwww..wg....",
	"...gaw..wkwwwwwwwkw..wag...",
	"...r.g..wwkkwhwkkww..g.r...",
	"...sgmmmlhhwwwwwhhlmmmgs...",
	"...mtttmmgwmmgmmwgmmtttm...",
	".....ttttmmmmmmmmmtttt.....",
	".......tt.tt...tt.tt......."]

# Sunrise fawn · flowering antlers
const FAWN := [
	"g.....g...........g.....g",
	"gg...ag...g...g...ga...gg",
	".ggg.ag..ag...ga..ga.ggg.",
	"gaawggggag.....gaggggwaag",
	"gwwggaaaga.....agaaaggwwg",
	"aaagggggg.......ggggggaaa",
	"awaaagagagwwwwwgagagaaawa",
	".ahagagagawwwwwagagagaha.",
	"..aaawaaaagwgwgaaaawaaa..",
	"......akkkagwgakkka......",
	".....aaafkgwgwgkfaaa.....",
	".....aaaokwwwwwkoaaa.....",
	"......whhwwwowwwhhw......",
	".......awwwodowwwa.......",
	"......awgwwwgwwwgwa......",
	"......oaargggggraao......",
	".......oawwawawwao.......",
	".......oaaawwwaaao.......",
	"........oo.....oo........"]

# Dusk bat · moon ears, vampire wings
const BAT := [
	"......p...............p......",
	".....pvp.............pvp.....",
	".....plvp...........pvlp.....",
	".....pvlvpvvvvpvvvvpvlvp.....",
	"...p..........g..........p...",
	"pl.....ppvvmgggggmvvpp.....lp",
	"pvlv....pvvvvvvvvvvvp....vlvp",
	"pvvpl..pvkkkvvvvvkkkvp..lpvvp",
	"ppvvlvppvvgvvvvvvvgvvppvlvvpp",
	".ppvlvvvphhvdddddvhhpvvvlvpp.",
	"..pvpvvsspvwdrdrdwvpssvvpvp..",
	"..pvpppsrrppvwrwvpprrspppvp..",
	"....ppvpsrpppvgvppprspvpp....",
	".....ppssppppvvvppppsspp.....",
	"....p..p.p.p.ppp.p.p.p..p....",
	"........p...p...p...p........"]

# Spring koi · flowing fins and cloud foam
const KOI := [
	"..........a...a..........",
	".........awagawa.........",
	".......aawwawawwaa.......",
	"......awwwwrrrwwwwa......",
	".w...awwwwrrrrrwwwwa...w.",
	".wwa..awwkkwrwkkwwa..aww.",
	"bwlaagawkfkwwwkfkwagaalwb",
	"bwlaaagwwokwwwkowwgaaalwb",
	"bwlrrrowhhwwawwhhworrrlwb",
	"bwwwraawwwworowwwwaarwwwb",
	"mbbbawaarrwwwwwrraawabbbm",
	".bmmwwwawrrwrwrrwawwwmmb.",
	".bmwwwaaawrrrrrwaaawwwmb.",
	"...bbmaagwwwawwwgaambb...",
	".....bmwawww.wwwawmb.....",
	"......awww.....wwwa......",
	"......aa.........aa......"]

# Volt crab · giant charged claws
const CRAB := [
	"g.....g.............g.....g",
	"ag....ga...........ag....ga",
	".agg.a..ag.......ga..a.gga.",
	"..gggag...m.....m...gaggg..",
	"....gwmga..mwmwm..agmwg....",
	"....agmgao..m.m..oagmga....",
	"...agggaaagggggggaaaggga...",
	"..oaaaagkkggaaaggkkgaaaao..",
	"...ooa.akfkgggggkfka.aoo...",
	".....oagkkgggggggkkgao.....",
	"....aaghhhggggggghhhgaa....",
	"....o.aaagggdodgggaaa.o....",
	".....aaooagwwgwwgaooaa.....",
	".....agaoagggggggaoaga.....",
	"......aa.aoooooooa.aa......",
	".......a...a...a...a......."]

# Twin ray · trailing twin stars and comet fins
const RAY := [
	".............b.............",
	".............m.............",
	"...........bmwmb...........",
	"b.........bmbbbmb.........b",
	"bmb......bbwwbwwbb......bmb",
	".bwmmbb..bbwwgwwbb..bbmmwb.",
	"..bmwmmmbbwwwwwwwbbmmmwmb..",
	"..bmmwmbbwwwwwwwwwbbmwmmb..",
	"..bbmmmmbwkkwwwkkwbmmmmbb..",
	"...tbbmbbkwwwwwwwkbbmbbt...",
	"...mbbmbbhhwdwdwhhbbmbbm...",
	"....m.tbbwwwdwdwwwbbt.m....",
	"......m..bbwwbwwbb..m......",
	".......g...btmtb...g.......",
	".......gwg..t.t..gwg.......",
	"........g..b...b..g........",
	"..........t.....t.........."]

# Chrono snail · brass clockwork shell
const SNAIL := [
	"......gg.........gg......",
	"......aggagggggagga......",
	"....ggggwwgggggwwgggg....",
	"...gagwwawwaaawwawwgag...",
	"...gwggawwawwwawwaggwg...",
	"...wggaaggawgwaggaaggw...",
	"wg....awgwwgwgwwgwa....gw",
	"gwg....aggggggggga....gwg",
	"..a..gaaaaaaaaaaaaag..a..",
	"...aagwwwwwwwwwwwwwgaa...",
	"...aggwwwwwwwwwwwwwgga...",
	"...aggwkkkwwwwwkkkwgga...",
	"...oagwwpkwwwwwkpwwgao...",
	"...aaghhwwwowowwwhhgaa...",
	"...ogawwwwwwwwwwwwwago...",
	"...o.agbtmgggggmtbga.o...",
	"...aobmmwmmmmmmmwmmboa...",
	".....bbtbbmmmmmbbtbb.....",
	".......ttttttttttt......."]

const ART := [
	BUNNY, KITTEN, WISP, FOX, PENGUIN,
	JELLY, OWL, DRAGON, RACCOON, BEETLE,
	CHICK, SEAL, SQUIRREL, SPORE, FAWN,
	BAT, KOI, CRAB, RAY, SNAIL,
]
const EYES := [
	[9, 7, 15], [6, 9, 17], [10, 8, 16], [6, 10, 18], [8, 6, 14],
	[10, 9, 17], [5, 10, 18], [7, 9, 17], [5, 7, 15], [7, 7, 13],
	[8, 9, 15], [6, 9, 17], [5, 10, 18], [10, 9, 15], [9, 7, 15],
	[6, 9, 17], [5, 8, 14], [7, 8, 16], [7, 9, 15], [10, 7, 15],
]
