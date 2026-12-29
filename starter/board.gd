extends "res://paper.gd"
# All art is drawn into the same 1280 x 800 image used by the main scene.
const D=preload("res://data.gd")
const DEEP="1D303A"
const NAVY="2D4652"
const POP="EC643A"
const SUN="F3B556"
const HAZE="F9EDCB"
const BARK="92442B"
const EARTH="C78042"
const GRASS="749E69"
const MOSS="3B6751"
const SAND="E4BB7E"
const RIVER="468997"
const FOAM="A4DDD2"
const WARM="FFF8E6"
const TEXT="203F42"
const SLATE="567272"
var buttons={}
var hover=""
var g
var k=-1
var operation=""
var demo=false

func button(key,x,y,w,h,title,base,fg,size=19):
    var over=hover==key
    var drop=4 if h>42 else 3
    box(x,y+drop,w,h,Color(base).darkened(.21),min(14,h/3))
    box(x,y-(2 if over else 0),w,h,Color(base).lightened(.09) if over else base,min(14,h/3))
    text(x+w/2.,y+(h-size)*.5-(3 if over else 1),title,size,fg,true,1,w-12)
    buttons[key]=Rect2i(x,y,w,h+drop)

func which(xy):
    for key in buttons:
        if buttons[key].has_point(Vector2i(xy)):
            return key
    return ""

func leaf_cluster(x,y,t):
    for j in range(5):
        var b=j-2
        var dx=b*t*.35
        var dy=-t*(.62+.15*((j*3)%4))
        line(x,y,x+dx,y+dy,maxf(1,t*.12),MOSS)
        oval(x+dx,y+dy,t*.29,t*.44,"A5BC65" if j%2==0 else "629653")

func driftwood(x,y,t):
    for j in [0,1,2]:
        var a=x+t*(.3 if j==0 else (-.6 if j==1 else -.22))
        var b=y+t*(.04 if j==0 else (.06 if j==1 else -.33))
        line(a-t*.43,b+t*.5,a+t*.53,b-t*.19,t*.51,BARK)
        line(a-t*.43,b+t*.39,a+t*.53,b-t*.28,t*.16,EARTH)
        dot(a-t*.43,b+t*.5,t*.24,"FADB94")
        dot(a-t*.43,b+t*.5,t*.126,"BE7738")
        dot(a-t*.43,b+t*.5,t*.06,SAND)

func water_drop(x,y,t):
    poly([[x,y-t],[x+t*.54,y-t*.07],[x-t*.54,y-t*.07]],"27889B")
    dot(x,y+t*.12,t*.57,"27889B")
    dot(x-t*.2,y+t*.14,t*.159,FOAM)

func bundle(x,y,t):
    for j in 7:
        var d=j-3
        var dx=t*d*.226
        var end=y-t*(.71+(j*13)%3*.147)
        line(x-t*.044*d,y+t*.55,x+dx,end,t*.098,MOSS)
        oval(x+dx,end,t*.23,t*.476,"FAE196" if j%2 else "D8883F")
    box(x-t*.29,y+t*.11,t*.58,t*.2,POP,4)

func heart(x,y,r):
    dot(x-r*.396,y-r*.288,r*.55,POP)
    dot(x+r*.396,y-r*.288,r*.55,POP)
    poly([[x-r*.87,y],[x+r*.87,y],[x,y+r*.965]],POP)

func flame(x,y,t,on=true):
    line(x-.69*t,y+.5*t,x+.67*t,y+.16*t,.228*t,BARK)
    line(x-.72*t,y+.13*t,x+.6*t,y+.55*t,.239*t,EARTH)
    if on:
        poly([[x-.54*t,y+.08*t],[x-.28*t,y-.63*t],[x-.15*t,y-.41*t],[x+.184*t,y-1.19*t],[x+.64*t,y-.09*t],[x+.359*t,y+.237*t],[x-.165*t,y+.39*t]],POP)
        poly([[x-.26*t,y+.19*t],[x+.074*t,y-.653*t],[x+.29*t,y+.215*t],[x+.04*t,y+.342*t]],"FFDD65")
        dot(x-.55*t,y-t,.097*t,SUN)
        dot(x+.64*t,y-t*.59,.072*t,POP)
    else:
        for j in range(3):
            dot(x+t*.11*j,y-t*(.16+.24*j),t*.114,SLATE)

func hut(x,y,t):
    poly([[x-t*.99,y+t*.54],[x-t*.32,y-t*.83],[x+t*.43,y-t*.82],[x+t,y+t*.41],[x+t*.296,y+t*.58]],"844632")
    poly([[x-.323*t,y-.795*t],[x+.35*t,y+.56*t],[x+.998*t,y+.409*t],[x+.41*t,y-.797*t]],SUN)
    for i in 4:
        var dx=t*(i*.17-.25)
        line(x+dx,y-t*.735,x+dx+t*.637,y+t*(.535-.047*i),.047*t,"CC7137")
    poly([[x-.81*t,y+.53*t],[x-.32*t,y-.494*t],[x+.17*t,y+.57*t]],DEEP)
    line(x-t*.91,y+t*.6,x-t*.27,y-t*.941,.108*t,SAND)
    line(x-t*.367,y-t*.94,x+t*.36,y+t*.611,.098*t,SAND)
    line(x-t*.33,y-t*.84,x+t*.45,y-t*.84,.108*t,BARK)
    dot(x+t*.428,y-t*.84,t*.069,POP)

func collector(x,y,t):
    for side in [-1,1]:
        line(x+side*t*.42,y+t*.61,x+side*t*.54,y-.406*t,.14*t,BARK)
    poly([[x-t*.83,y-t*.729],[x+t*.83,y-t*.729],[x,y-t*.018]],FOAM)
    line(x-t*.83,y-t*.729,x,y-.12*t,.093*t,SLATE)
    line(x+t*.83,y-t*.729,x,y-.12*t,.093*t,SLATE)
    box(x-t*.338,y+t*.168,t*.684,t*.528,RIVER,4)
    oval(x,y+t*.168,.716*t,.19*t,FOAM)
    dot(x,y,t*.073,FOAM)

func icon(t,x,y,r):
    match t:
        "T":driftwood(x,y,r)
        "R":bundle(x,y,r)
        "S":water_drop(x,y,r)
        "hut":hut(x,y,r)
        "catch":collector(x,y,r)
        "fire":flame(x,y,r,g.fuel>0)
        "hp":heart(x,y,r)
        "fuel":flame(x,y,r)

func ridge():
    im.fill(Color("FFC473"))
    for i in range(17):
        strip(0,i*29,1280,29,Color("D76548").lerp(Color("FFD778"),float(i)/16))
    dot(886,273,139,"FFE9AE")
    for i in range(4):
        strip(659+i*37,212+15*i,170+72*(i%2),5,"FCBB71")
    for j in range(6):
        var x=672+j*100+(j%2)*37
        var y=94+(j*63)%109
        line(x,y,x+13,y+6,3,BARK)
        line(x+13,y+6,x+25,y-1,3,BARK)
    poly([[0,395],[511,325],[675,261],[750,309],[814,327],[956,260],[1043,325],[1183,242],[1280,294],[1280,425],[0,425]],"BE6749")
    poly([[0,378],[565,280],[762,379],[868,376],[1044,299],[1174,341],[1280,290],[1280,455],[0,455]],"513F42")
    strip(0,426,1280,374,"305969")
    for j in range(69):
        var y=429+j*5
        strip(598+(j*47)%652,y,12+(j*37)%76,3,"5E8A8D")
        if j<26:
            strip(814+(j*73)%72,y,57+23*sin(j*3.0),4,"F9B361")
    poly([[435,703],[728,580],[985,532],[1210,470],[1280,473],[1280,800],[0,800],[0,736]],"102E37")
    poly([[599,714],[725,598],[1001,548],[1184,503],[1280,497],[1280,728],[1132,706],[764,774]],"E09D54")
    oval(872,624,409,71,"B16140")
    hut(819,525,148)
    for j in range(9):
        leaf_cluster(1185+(j*19)%113,490+(j*48)%163,44+(j*13)%26)
    oval(994,676,212,35,"AB5232")
    flame(994,631,80)
    driftwood(744,706,42)

func title():
    ridge()
    box(62,75,517,646,DEEP,34)
    text(109,132,"E M B E R   B A N K    /    0 5",18,SUN,true)
    text(103,202,"余火浅滩",85,HAZE,true,0,432)
    text(111,344,"搭一处营地，点一把信号火。",22,WARM,true)
    text(111,387,"五个夜晚后，渡船会来。",22,WARM,true)
    text(111,467,"采集   /   建造   /   分配余火",18,"A0CEC1")
    button("start",109,544,266,67,"查看样例营地" if demo else "走到河滩",POP,WARM,25)
    button("guide",390,544,134,67,"手册",NAVY,HAZE,21)
    text(109,658,"起始工程  ·  补全行动接口" if demo else "鼠标操作   ·   离线单人",16,SAND)

func tile(i):
    var x=54+(i%7)*107
    var y=207+floori(float(i)/7)*94
    var t=g.kind_at(i)
    var focus=k==i
    var key="cell/"+str(i)
    var mark=hover==key
    var bg0="498C98" if t=="~" else ("C6C684" if i in [5,6,12,13,19,20,25,26,27,32,33,34] else "E3BC80")
    box(x,y+4,103,88,DEEP,13)
    box(x,y,103,88,SUN if focus else (WARM if mark else NAVY),13)
    box(x+3,y+3,97,82,Color(bg0).lightened(.12) if mark else bg0,10)
    var cx=x+51
    var cy=y+42
    if t=="~":
        for j in 3:
            var base0=x+13+(i*23+j*17)%34
            for u in 2:
                line(base0+18*u,y+19+22*j,base0+8+18*u,y+23+22*j,2,FOAM)
                line(base0+8+18*u,y+23+22*j,base0+17+18*u,y+19+22*j,2,FOAM)
    elif t==".":
        for j in range(5):
            dot(x+14+(i*j*7+17*j)%71,y+13+(29*j+i)%55,1.8,"AC925C")
        if i%3!=1:
            leaf_cluster(x+73,y+58,14)
        if focus:
            line(cx-9,cy,cx+9,cy,2,TEXT)
            line(cx,cy-9,cx,cy+9,2,TEXT)
    else:
        oval(cx,y+64,63,10,"B08858")
        icon(t,cx,cy+7,29)
        if t in ["R","T","S"]:
            label(x+71,y+5,25,22,str(g.stock[i]),14,DEEP,WARM)
    text(x+10,y+8,str(i+1),12,WARM if t=="~" else TEXT,true)
    buttons[key]=Rect2i(x,y,103,88)

func counters():
    var stats=[["hp","体力",str(g.hp)+" / 5"],["T","木料",str(g.wood)],["R","芦草",str(g.reed)],["S","淡水",str(g.water)+" / 6"],["fuel","燃料",str(g.fuel)+" / 8"]]
    for j in stats.size():
        var x=41+157*j
        box(x,104,147,66,NAVY,13)
        icon(stats[j][0],x+33,138,20)
        text(x+69,112,stats[j][1],14,FOAM,true)
        text(x+69,133,stats[j][2],21,HAZE,true)
    box(848,104,394,66,NAVY,13)
    text(872,126,"行动",17,FOAM,true)
    for j in range(6):
        dot(959+34*j,137,10,SUN if j<g.moves else DEEP)
    text(1218,122,str(g.moves)+" / 6",20,HAZE,true,2)

func menu():
    box(848,188,394,510,WARM,20)
    var t=g.kind_at(k)
    text(872,211,D.NAMES[t],27,TEXT,true)
    text(1216,220,"#%02d"%(k+1) if k>=0 else "请点左侧地图",16,SLATE,false,2)
    var items=[["take","采集","选一格物资"],["hut","草棚","木 3   草 2"],["catch","集雨器","木 2   草 3"],["fire","火堆","木 3   火 +1"],["feed","添柴","木 2   最多火 +3"]]
    for j in items.size():
        var a=items[j]
        var y=263+j*54
        var pressed=operation==a[0]
        var key="do/"+a[0]
        box(870,y,348,47,SAND if pressed else ("ECDDBB" if hover==key else "EFE9D6"),10)
        if a[0]!="take":
            icon(a[0] if j<3 else "fuel",901,y+24,17)
        else:
            bundle(901,y+26,17)
        text(934,y+11,a[1],18,TEXT,true)
        text(1201,y+14,a[2],15,TEXT,false,2)
        buttons[key]=Rect2i(870,y,348,48)
    text(873,553,g.estimate(operation,k),17,SLATE,true,0,345)
    var status=g.refuse(operation,k) if operation!="" else "选择动作查看消耗"
    text(873,586,status if status!="" else "可以执行",16,BARK if status!="" else MOSS,false,0,340)
    button("commit",871,625,346,48,"确认操作",POP if status=="" else NAVY,WARM,19)

func camp():
    text(42,28,"余火浅滩",34,HAZE,true)
    text(242,38,"第 %d 天   /   5"%(g.day),19,WARM,true)
    for j in range(5):
        var x=446+j*72
        label(x,32,64,37,D.WEATHER[j],17,SUN if j==g.day-1 else NAVY,DEEP if j==g.day-1 else FOAM)
    text(851,38,"今夜  "+D.WEATHER[g.day-1],20,SUN,true)
    button("guide",1111,28,131,46,"手册",NAVY,WARM)
    counters()
    box(40,188,774,505,NAVY,21)
    for i in range(35):
        tile(i)
    menu()
    box(40,716,774,59,NAVY,15)
    dot(66,745,6,SUN)
    text(87,733,g.message,18,WARM,true,0,705)
    button("finish",848,716,394,55,"提前收工    /    进入夜晚",SUN,DEEP,19)

func guide():
    box(112,58,1056,686,WARM,30)
    text(162,97,"河畔手册",40,TEXT,true)
    button("back",977,93,136,48,"返回",MOSS,WARM)
    var lines=[
        ["过河","活过第五夜，还要留下至少 1 点燃料。只有这样渡船才能看见营地。"],
        ["操作","先选左侧地格，再选右侧动作，确认才执行。每天 6 次，也能提前收工。"],
        ["采集","漂木或芦草每次得 2 份。泉眼还能取水 3 次，每次加 2，水壶上限 6。"],
        ["建造","只能在空地建造。每种建筑最多一座。木草采完留下空地，泉眼始终禁建。"],
        ["雨夜","有集雨器先收 2 水。随后每夜喝 1 水，没水扣 2 体力。雨夜和冷夜缺棚再扣 1。"],
        ["火堆","建好有 1 燃料，选火堆添柴每次加 3，上限 8。晴雨各烧 1，冷夜烧 2。"],
        ["结算","燃料不够时烧完，按当夜需求扣体力。体力归零立即失败。结算页可以重开。"]]
    for i in lines.size():
        var y=203+i*69
        strip(164,y-17,951,1,"DAD7C4")
        text(169,y,lines[i][0],19,BARK,true)
        text(266,y,lines[i][1],18,TEXT,false,0,849)
    text(168,689,"五夜的天气固定       晴    /    雨    /    冷    /    雨    /    冷",17,MOSS,true)

func night():
    var q=g.last()
    box(77,64,1126,669,NAVY,32)
    var last=g.stage!="night"
    text(134,115,"第 %d 夜    /    %s    /    行动 %d 次"%[q[0],D.WEATHER[q[0]-1],q[1]],21,FOAM,true)
    text(130,180,D.HEADINGS[g.stage],50,HAZE,true,0,484)
    var info={"night":"天亮后行动恢复到 6 次。","won":"渡船看到火光，已在岸边停稳。","missed":"还活着，但最后的火已经熄灭。","lost":"体力已归零，营地没能撑到最后。"}
    text(135,274,info[g.stage],20,WARM,false,0,460)
    oval(356,500,376,75,DEEP)
    if g.has("hut"):
        hut(278,442,82)
    else:
        bundle(259,465,45)
    flame(426,474,60,q[11]>0)
    if g.stage=="won":
        poly([[417,366],[553,366],[532,390],[442,390]],SAND)
        line(475,368,475,305,4,HAZE)
        poly([[481,307],[535,356],[481,356]],WARM)
    elif D.WEATHER[q[0]-1]=="雨":
        for j in range(19):
            var x=182+(j*57)%319
            var y=321+(j*37)%104
            line(x,y,x-6,y+17,2,FOAM)
    var data=[
        ["集雨入壶",("+%d"%q[2]) if q[2]>0 else "0"],
        ["饮水",("−%d"%q[3]) if q[3]>0 else "0"],
        ["口渴损耗",("−%d  体力"%q[4]) if q[4]>0 else "0  体力"],
        ["露宿损耗",("−%d  体力"%q[5]) if q[5]>0 else "0  体力"],
        ["实际燃烧","%d / %d"%[q[7],q[6]]],
        ["失温损耗",("−%d  体力"%q[8]) if q[8]>0 else "0  体力"],
        ["剩余体力","%d / 5"%q[9]],
        ["淡水","%d / 6"%q[10]],
        ["余火","%d / 8"%q[11]]]
    for i in data.size():
        var y=132+i*57
        strip(649,y-13,491,1,"52737B")
        text(654,y,data[i][0],20,FOAM,true)
        text(1133,y,data[i][1],20,SUN if i>5 else WARM,true,2)
    text(654,656,"木料 %d      芦草 %d"%[q[12],q[13]],18,HAZE,true)
    button("restart" if last else "next",134,585,277,63,"重新开局" if last else "迎接下一天",SUN,DEEP,22)
    button("guide",428,585,132,63,"手册",DEEP,WARM,18)

func make(game,mode,cell,act,focused,practice):
    reset()
    g=game
    k=cell
    operation=act
    hover=focused
    demo=practice
    buttons.clear()
    im.fill(Color(DEEP))
    if mode=="title":
        title()
    elif mode=="guide":
        guide()
    elif g.stage=="play":
        camp()
    else:
        night()
