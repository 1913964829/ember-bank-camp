extends RefCounted
# UI-free state. Empty actions only replace the most recent explanation.
const Data = preload("res://data.gd")
var day = 1
var moves = 6
var hp = 5
var wood = 3
var reed = 2
var water = 2
var fuel = 0
var ground = []
var stock = []
var buildings = {}
var report = []
var stage = "play"
var message = ""

func _init():
    restart()

func restart():
    day = 1
    moves = 6
    hp = 5
    wood = 3
    reed = 2
    water = 2
    fuel = 0
    ground.clear()
    stock.clear()
    buildings.clear()
    report.clear()
    for row in Data.ROWS:
        for i in row.length():
            var t = row[i]
            ground.append(t)
            stock.append(3 if t=="S" else (2 if t in ["T","R"] else 0))
    stage = "play"
    message = "先选一格，再选操作。确认前不会消耗行动。"

func snapshot():
    return [day,moves,hp,wood,reed,water,fuel,ground,stock,buildings,report,stage].duplicate(true)

func has(kind):
    return kind in buildings.values()

func kind_at(k):
    return buildings.get(k,ground[k]) if k>=0 and k<ground.size() else ""

func estimate(action,k):
    if k<0 or k>=ground.size():
        return "请先在河滩上选好一格。"
    if action=="take":
        var t=ground[k]
        return Data.YIELDS.get(t,"采集需要木堆、芦草或泉眼。")
    if Data.COST.has(action):
        var q=Data.COST[action]
        return "木料 −%d   芦草 −%d   行动 −1" % [q[0],q[1]]
    return "请从上方选择操作。"

func refuse(action,k):
    if stage!="play" or moves<=0:
        return "现在不能执行白天的行动。"
    if k<0 or k>=ground.size():
        return "请先选择地图上的格子。"
    if not Data.COST.has(action) and action!="take":
        return "这个动作不存在。"
    var t=ground[k]
    if action=="take":
        if stock[k]==0 or buildings.has(k):
            return "这里没有可采集的资源。"
        if t=="S" and water>=6:
            return "水壶已满，不会浪费泉水。"
        return ""
    if action=="feed":
        if buildings.get(k,"")!="fire":
            return "请选中已经搭好的火堆。"
        if fuel==8:
            return "燃料已满，无需添柴。"
    else:
        if t=="~" or t=="S":
            return "水面与泉眼都不能建造。"
        if buildings.has(k):
            return "这格已有建筑，换个位置。"
        if stock[k]>0:
            return "这里还有物资，先采完再搭建。"
        if has(action):
            return "营地里已经有这座建筑。"
    var price=Data.COST[action]
    if wood<price[0]:
        return "木料不足，还差 %d 份。" % (price[0]-wood)
    if reed<price[1]:
        return "芦草不足，还差 %d 份。" % (price[1]-reed)
    return ""

func act(action,k=-1):
    if stage=="night" and action=="next":
        day+=1
        moves=6
        stage="play"
        message="清晨到了。看看今晚的天气。"
        return true
    if stage!="play":
        return false
    if action=="finish":
        settle()
        return true
    var why=refuse(action,k)
    if why!="":
        message=why
        return false
    if action=="take":
        var t=ground[k]
        stock[k]-=1
        if t=="T":
            wood+=2
            message="拾到 2 份木料。"
        elif t=="R":
            reed+=2
            message="收好 2 份芦草。"
        else:
            var extra=mini(2,6-water)
            water+=extra
            message="泉眼补水 +%d。" % extra
        if stock[k]==0 and t!="S":
            ground[k]="."
    else:
        wood-=Data.COST[action][0]
        reed-=Data.COST[action][1]
        if action=="feed":
            var gain=mini(3,8-fuel)
            fuel+=gain
            message="添柴完成，燃料 +%d。" % gain
        else:
            buildings[k]=action
            if action=="fire":
                fuel=1
            message=Data.NAMES[action]+"已经搭好。"
    moves-=1
    if moves==0:
        settle()
    return true

func settle():
    var sky=Data.WEATHER[day-1]
    var rain=mini(2,6-water) if sky=="雨" and has("catch") else 0
    water+=rain
    var drink=mini(1,water)
    water-=drink
    var thirst=0 if drink else mini(hp,2)
    hp-=thirst
    var exposed=mini(1,hp) if sky!="晴" and not has("hut") else 0
    hp-=exposed
    var needed=2 if sky=="冷" else 1
    var burned=mini(fuel,needed) if hp>0 else 0
    fuel-=burned
    var chill=mini(hp,needed) if burned<needed else 0
    hp-=chill
    var result="night"
    if hp<=0:
        result="lost"
    elif day==5:
        result="won" if fuel>0 and has("fire") else "missed"
    report.append([day,6-moves,rain,drink,thirst,exposed,needed,burned,chill,hp,water,fuel,wood,reed,result])
    moves=0
    stage=result
    message=Data.HEADINGS[result]

func last():
    return report[-1] if report.size()>0 else []
