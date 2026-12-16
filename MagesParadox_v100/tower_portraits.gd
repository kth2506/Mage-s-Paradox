extends "res://boss_pixels.gd"

# 0–19 follow the sovereign index, 20–24 are the five dream guardians.
func compose(k: int):
	var y := 23-lift/2
	match k:
		0: # Field captain, wheat standard and curled tail
			for i in 22:
				var a := i*0.19
				oval(12+8*cos(a),31+10*sin(a+lift*0.12),1,1,ROSE)
			gem(24,34,11,9,body)
			for s in [-1,1]:
				gem(24+s*10,y-10,7,7,body)
				oval(24+s*10,y-11,4,4,ROSE)
				gem(24+s*6,41,4,3,MILK)
			gem(24,y,13,12,body)
			oval(24,y+3,10,6,MILK)
			eyes(24,y-2,5)
			oval(24,y+1,2,1,INK)
			stroke(15,32,33,32,ROSE,2)
			blade(17,32,4,29-lift,4,ROSE)
			stroke(36,40,41,11-lift,dark,1)
			for j in 4:
				blade(41,17+j*2-lift,36+j*2,9+j*2-lift,2,GOLD)
			gem(36,31-lift,3,4,MILK)
			gem(24,33,3,3,GOLD)
			for s in [-1,1]:
				for i in 2: stroke(24+s*7,y+3+i,24+s*13,y+1+i*4,MILK)
		1: # Two floating tablets pivot away from the rune core.
			gem(24,24,12,15,dark)
			blade(24,10,24,38,8,body)
			blade(24,18,24,31,4,lit)
			for s in [-1,1]:
				var x: int = 24+s*(12-lift)
				for j in 27:
					var a: int = x+s*(j-13)*lift/19
					var w := 4 if j in [0,26] else 5
					stroke(a-w,j+10,a+w,j+10,body if j<22 else dark)
					dot(a-w,j+10,trim)
					if j in [7,11,15,17]: stroke(a-2,j+10,a+1,j+10,lit)
				gem(x,10,5,3,Color("68b889"))
				blade(x,9,x+s*4,3,2,Color("b3ef78"))
			crown(12)
		2: # Hot spring crocodile
			for i in 4: blade(19+i*4,31,22+i*5,14-lift,4,trim)
			gem(28,32,14,11,body)
			oval(28,33,8,7,MILK)
			var jaw := maxi(0, -lift*2)
			stroke(9,24+jaw,24,24,body,4)
			stroke(8,21+jaw,23,22,dark,2)
			stroke(8,18,24,18,body,5)
			for i in 4: blade(7+i*4,22,7+i*4,26,2,WHITE)
			for i in 2:
				gem(15+i*9,14,5,6,body)
				oval(14+i*9,13,1,2,INK)
				dot(6+i*4,16,dark)
			gem(32,10-lift,5,5,GOLD)
			blade(32,6-lift,38,4-lift,2,Color("8ad665"))
			gem(33,38-lift,5,4,body)
		3: # Seamstress, folded sleeves and threaded needles
			for s in [-1,1]:
				var h: int = 10-lift*s
				stroke(24+s*11,38,24+s*18,h,MILK,1)
				oval(24+s*18,h,2,3,GOLD)
				dot(24+s*18,h,INK)
				for j in 15: dot(24+s*(18-j),h+roundi(sin(j*0.32)*5),ROSE)
				blade(24,26,24+s*14,43,8,body)
				gem(24+s*12,27-lift*s,5,6,trim)
			gem(24,18,11,12,BLUE)
			oval(24,19,8,6,INK)
			eyes(24,18,4,lit)
			blade(24,24,24,44,6,SHADE)
			gem(24,29,4,4,GOLD)
			blade(17,11,30,4,4,trim)
		4: # Floodgate keeper
			for s in [-1,1]:
				stroke(24+s*7,34,24+s*8,41,dark,4)
				for i in 5: gem(24+s*(9+2*i),21+i*2-lift,2,3,trim)
				gem(24+s*16,31-lift*2,6,7,body)
			gem(24,27,12,12,body)
			for j in 8:
				var w := 14-j
				stroke(24-w,10+j,24+w,10+j,dark if j>1 else GOLD)
			for s in [-1,1]:
				blade(24+s*16,25-lift*2,24+s*16,36-lift*2,4,trim)
				stroke(24+s*11,28-lift*2,24+s*21,28-lift*2,GOLD)
				gem(24+s*16,30-lift*2,2,3,lit)
				stroke(24+s*11,11,24+s*8,15,body)
			gem(24,12,3,3,GOLD)
			oval(24,21,9,5,INK)
			eyes(24,21,5,lit)
			blade(24,26,24,40,7,GOLD)
			oval(24,31,2,3,INK)
			stroke(24,31,24,36,INK,1)
		9: # Whale queen
			for s in [-1,1]:
				blade(24,33,24+s*22,34-lift*2,6,body)
				blade(24,12,24+s*16,6+lift,5,trim)
			gem(24,27,17,14,body)
			for s in [-1,1]:
				for i in 3: oval(24+s*(6+i*3),17+i,1,1,trim)
				stroke(24+s*13,33,24+s*20,34-lift*2,trim)
			oval(24,32,14,7,MILK)
			for i in 7: stroke(15+3*i,32,16+3*i,37,trim.darkened(0.2))
			eyes(24,y+1,10)
			stroke(15,30,33,30,dark)
			for s in [-1,1]: oval(24+s*13,28,2,1,ROSE)
			crown(14)
		14: # Pendulum duke
			gem(24,23,17,17,body)
			for j in 12:
				var rim := Vector2.from_angle(j*TAU/12+lift*0.07)*16
				oval(24+rim.x,23+rim.y,2,2,GOLD)
			oval(24,22,13,13,INK)
			for j in 12:
				var ray := Vector2.from_angle(j*TAU/12)
				oval(24+11*ray.x,22+11*ray.y,1,1,trim)
			eyes(24,23,5,lit)
			stroke(24,21,24+lift,14,GOLD,1)
			stroke(24,21,32,18+lift,MILK)
			stroke(24,29,24+2*lift,39,GOLD)
			gem(24+2*lift,40,4,5,trim)
			for s in [-1,1]: blade(24+s*11,28,24+s*21,13-lift,5,body)
			crown(10)
		15: # Maple raccoon
			for j in 9:
				gem(12-j,35-j*2-lift,4,4,body if j%3 else dark)
			gem(27,34,11,10,body)
			for s in [-1,1]: gem(27+s*9,y-9,5,6,dark)
			gem(27,y,13,11,body)
			oval(27,y+4,9,5,MILK)
			for s in [-1,1]: oval(27+s*6,y,5,4,INK)
			eyes(27,y-1,6,lit)
			oval(27,y+3,2,1,INK)
			for j in range(-2,3): blade(27,y-8,27+5*j,y-18+absi(j)*3,3,ROSE)
			blade(18,34,36,34,4,trim)
			gem(27,34,3,3,GOLD)
			for s in [-1,1]: gem(27+s*9,35-lift,3,4,dark)
		16: # Fox priestess
			for s in [-1,1]:
				for j in 3: blade(24,38,24+s*(20-j*3),9+j*10-lift,5,body if j%2 else MILK)
				blade(24+s*6,21,24+s*10,3,5,MILK)
				blade(24,26,24+s*11,44,7,ROSE)
				blade(24+s*16,30,24+s*18,12-lift,4,trim)
				oval(24+s*16,25-lift,2,3,lit)
			gem(24,20,10,10,MILK)
			eyes(24,19,5)
			for s in [-1,1]: stroke(24+s*4,23,24+s*7,21,ROSE)
			blade(24,11,24,18,3,ROSE)
			blade(24,26,24,41,4,MILK)
			gem(24,32,4,4,GOLD)
		17,22: # Blooming kirin and crescent stag
			var bloom := k == 17
			for s in [-1,1]:
				for j in 3:
					var x: int = 24+s*(7+j*5)
					var h := 11+j*2-lift
					stroke(24+s*6,21,x,h,trim,1)
					stroke(x,h,x+s*2,h-5,GOLD,1)
					if bloom: gem(x,h-4,3,3,body)
				blade(24+s*6,23,24+s*20,18-lift,4,body)
				gem(24+s*5,39,3,5,dark)
			gem(24,33,9,9,body)
			gem(24,y+2,10,11,MILK)
			eyes(24,y+1,5)
			oval(24,y+6,3,2,dark)
			if bloom: blade(24,14,24,24,4,body)
			else:
				oval(24,14,5,5,GOLD)
				oval(25,12,4,4,body)
		18: # Crystal yeti
			for s in [-1,1]:
				for i in 3: blade(24+s*9,24,24+s*(9+i*5),4+i*4-lift/2,5,trim)
				gem(24+s*7,39,5,5,dark)
			gem(24,27,15,14,MILK)
			for j in range(-2,3):
				blade(24+j*4,27,24+j*5,39-absi(j)*2,3,body.lightened(0.45))
			blade(24,26,24,38,4,BLUE)
			gem(24,31,2,3,lit)
			oval(24,20,9,7,BLUE)
			eyes(24,18,4,lit)
			for s in [-1,1]:
				blade(24+s*5,28,24+s*7,19,3,WHITE)
				gem(24+s*15,30-lift*2,6,7,body)
				blade(24+s*15,24-lift*2,24+s*15,34-lift*2,3,trim)
		19: # Mirror moon rabbit
			oval(24,25,19,18,GOLD)
			oval(24,25,17,16,dark)
			for s in [-1,1]:
				blade(24+s*4,23,24+s*(9-lift),2,5,MILK)
				blade(24+s*4,20,24+s*(9-lift),5,2,ROSE)
				blade(24,28,24+s*15,43,8,body)
				gem(24+s*15,30-lift*2,5,5,trim)
				oval(24+s*15,29-lift*2,3,3,CYAN)
				stroke(22+s*15,29-lift*2,25+s*15,26-lift*2,WHITE)
				stroke(24+s*3,32,24+s*10,41,trim)
			gem(24,23,10,9,MILK)
			eyes(24,23,5)
			oval(24,26,1,1,ROSE)
			blade(24,14,24,21,3,GOLD)
			gem(24,34,5,5,GOLD)
		20: # Chestnut boar
			for j in 11:
				var v := Vector2.from_angle(PI+j*PI/10)
				blade(24,26,24+v.x*21,26+v.y*(20+lift/2),5,dark if j%2 else body)
			for s in [-1,1]: gem(24+s*9,39-lift,4,5,dark)
			gem(24,y+4,15,13,body)
			eyes(24,y+2,7)
			for s in [-1,1]: blade(24+s*8,y+15,24+s*14,y+2,4,MILK)
			gem(24,y+10,7,5,ROSE)
			for s in [-1,1]: oval(24+s*3,y+9,1,2,dark)
		21: # Lantern cat
			for s in [-1,1]:
				blade(24+s*6,21,24+s*11,5,6,body)
				var x: int = 24+s*(15-lift/2)
				stroke(x,14-lift,x,35-lift,GOLD)
				gem(x,28-lift,5,7,ROSE)
				stroke(x,24-lift,x,30-lift,lit,1)
			gem(24,34,9,9,ROSE)
			gem(24,21,11,10,body)
			for s in [-1,1]:
				oval(24+s*4,23,4,3,MILK)
				stroke(24+s*8,23,24+s*12,22,ROSE)
				stroke(24+s*4,12,24+s*3,15,ROSE)
			blade(24,10,24,17,2,ROSE)
			eyes(24,20,5)
			oval(24,24,2,1,ROSE)
			blade(24,29,24,40,4,GOLD)
		23: # Snow penguin
			for s in [-1,1]:
				blade(24,31,24+s*21,24-lift*2,5,body)
				gem(24+s*7,40,6,3,GOLD)
			gem(24,26,13,16,BLUE)
			oval(24,31,9,9,MILK)
			for s in [-1,1]: oval(24+s*5,21,6,7,WHITE)
			eyes(24,20,5)
			blade(19,25,29,25,4,GOLD)
			stroke(13,29,35,29,body,2)
			for j in 3:
				var v := Vector2.from_angle(j*PI/3+lift*0.08)*7
				stroke(24-v.x,10-v.y,24+v.x,10+v.y,lit,1)
		24: # Dream prince
			for s in [-1,1]:
				for i in 3: blade(24+s*5,33,24+s*(21-i),10+i*8-lift,6,body if i%2 else dark)
				blade(24+s*7,18,24+s*14,4,4,trim)
				gem(24+s*7,40,4,4,body)
			gem(24,32,10,11,body)
			oval(24,34,6,6,MILK)
			gem(24,y-2,11,10,body)
			eyes(24,y-3,5)
			gem(24,y+2,6,4,MILK)
			for s in [-1,1]:
				dot(24+s*3,y+1,dark)
				gem(24+s*8,33-lift,3,4,body)
				stroke(24+s*2,30,24+s*4,34,GOLD)
			gem(24,34,2,3,lit)
			crown(12)
