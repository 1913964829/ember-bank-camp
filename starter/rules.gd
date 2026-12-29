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
    message = "样例营地。选一格，查看行动接口。"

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
    return "待实现  /  "+Data.NAMES.get(action,action)+"  "+str(k)

func act(action,k=-1):
    message=refuse(action,k)
    return false

func last():
    return []
