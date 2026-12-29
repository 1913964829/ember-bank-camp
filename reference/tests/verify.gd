extends SceneTree
# Pure state and transition checks. Mutated samples live in this process only.
const Bank=preload("res://rules.gd")
var g=Bank.new()
var checks=0
var failures=0

func same(actual,want,label):
    checks+=1
    if actual!=want:
        failures+=1
        if failures<10:
            printerr("FAIL ",label," day ",g.day," action ",6-g.moves," expected ",want," got ",actual)

func rejected(action,k,needle):
    var before=g.snapshot()
    same(g.act(action,k),false,"R2 reject "+action+" "+str(k))
    same(g.snapshot(),before,"R2 state "+action)
    same(g.message.contains(needle),true,"R2 reason "+needle)

func inventory():
    g.restart()
    same([g.ground.size(),g.day,g.moves,g.hp,g.wood,g.reed,g.water,g.fuel],[35,1,6,5,3,2,2,0],"R1 start")
    rejected("take",-1,"先选择")
    rejected("other",10,"不存在")
    rejected("take",10,"没有可采集")
    same(g.act("take",2),true,"R1 wood")
    same([g.moves,g.wood,g.stock[2],g.ground[2]],[5,5,1,"T"],"R1 exact deduction")
    g.act("take",2)
    same([g.moves,g.wood,g.stock[2],g.ground[2]],[4,7,0,"."],"R1 exhausted cell")
    rejected("take",2,"没有可采集")
    same(g.act("hut",2),true,"R2 cleared plot")
    same([g.moves,g.wood,g.reed,g.buildings[2]],[3,4,0,"hut"],"R2 payment")
    same(g.act("take",8),true,"R1 reeds")
    same([g.moves,g.reed,g.stock[8]],[2,2,1],"R1 reeds quantity")
    g.restart()
    g.water=5
    g.act("take",17)
    same([g.water,g.stock[17]],[6,2],"R1 bottle cap")
    rejected("take",17,"已满")
    for j in 2:
        g.water=0
        g.act("take",17)
    same([g.stock[17],g.ground[17]],[0,"S"],"R1 spring")
    rejected("take",17,"没有可采集")
    rejected("hut",17,"水面")
    rejected("fire",2,"还有物资")
    g.restart()
    rejected("hut",0,"水面")
    rejected("catch",10,"芦草不足")
    rejected("feed",10,"火堆")
    g.act("hut",10)
    same([g.wood,g.reed,g.moves,g.buildings.size()],[0,0,5,1],"R2 exact budget")
    rejected("fire",10,"已有建筑")
    rejected("hut",11,"已经有")
    rejected("fire",11,"木料不足")
    g.restart()
    g.wood=12
    g.act("fire",11)
    same(g.fuel,1,"R2 first ember")
    g.fuel=7
    same(g.act("feed",11),true,"R2 last slot")
    same([g.fuel,g.wood],[8,7],"R2 fuel cap")
    rejected("feed",11,"已满")
    g.wood=1
    g.fuel=3
    rejected("feed",11,"木料不足")

func climate():
    for collector in [false,true]:
        for bottle in [0,1,2,4,5,6]:
            g.restart()
            g.day=2
            g.water=bottle
            g.buildings[10]="hut"
            if collector:
                g.buildings[12]="catch"
            g.act("finish")
            var gathered=mini(2,6-bottle) if collector else 0
            same(g.last()[2],gathered,"R3 rain")
            same(g.water,maxi(0,bottle+gathered-1),"R3 water after drinking")
            same(g.last()[4],2 if bottle+gathered==0 else 0,"R3 thirst")
            same([g.last()[5],g.last()[8]],[0,1],"R3 shelter and no fuel")
    for amount in range(9):
        for sheltered in [true,false]:
            g.restart()
            g.day=3
            g.buildings[11]="fire"
            if sheltered:
                g.buildings[10]="hut"
            g.fuel=amount
            g.act("finish")
            same(g.last()[7],mini(amount,2),"R3 cold burn")
            same(g.fuel,maxi(0,amount-2),"R3 cold fuel")
            same(g.hp,5-(0 if sheltered else 1)-(2 if amount<2 else 0),"R3 warmth")
    g.restart()
    g.day=5
    g.hp=1
    g.fuel=4
    g.water=0
    g.buildings[11]="fire"
    g.act("finish")
    same([g.hp,g.stage,g.fuel,g.last()[4],g.last()[5],g.last()[8]],[0,"lost",4,1,0,0],"R3 death pre-empts rescue")
    g.restart()
    g.day=3
    g.hp=1
    g.fuel=1
    g.buildings[10]="hut"
    g.buildings[11]="fire"
    g.act("finish")
    same([g.hp,g.stage,g.fuel,g.last()[8]],[0,"lost",0,1],"R3 last hp")

func replay():
    var routes=JSON.parse_string(FileAccess.get_file_as_string("res://tests/routes.json"))
    same(routes.size(),3,"R4 route count")
    for route in routes:
        g.restart()
        var first=g.snapshot()
        for step in route.days:
            if g.stage=="night":
                same(g.act("next"),true,"R4 next day")
                same(g.moves,6,"R4 reset actions")
            for cmd in step.actions:
                same(g.act(str(cmd[0]),int(cmd[1])),true,"R4 input "+str(cmd))
            if step.early:
                same(g.act("finish"),true,"R4 early night")
            same(g.last().size(),15,"R4 record width")
            for j in 15:
                var predicted=str(step.report[j]) if j==14 else int(step.report[j])
                same(g.last()[j],predicted,"R4 row "+str(j))
            print("NIGHT ",route.end," ",g.last())
        same(g.stage,str(route.end),"R4 final")
        var last=g.snapshot()
        for command in ["finish","next","take","feed","fire"]:
            same(g.act(command,2),false,"R4 freeze")
            same(g.snapshot(),last,"R4 unchanged")
        g.restart()
        same(g.snapshot(),first,"R4 restart")

func _initialize():
    inventory()
    climate()
    replay()
    if failures>0:
        printerr("FAIL ",failures," of ",checks)
        quit(1)
    else:
        print("PASS R1-R4 ",checks," checks, 3 routes and 13 nights")
        quit(0)
