extends RefCounted
# One authored map. Columns start at zero. T wood, R reeds, S fresh water.
const ROWS = ["~~T..TR","~R....T","~..S.R.","~~T..T.","~~~.R.T"]
const WEATHER = ["晴","雨","冷","雨","冷"]
const COST = {"hut":[3,2], "catch":[2,3], "fire":[3,0], "feed":[2,0]}
const ACTIONS = ["take","hut","catch","fire","feed"]
const NAMES = {"take":"采集","hut":"草棚","catch":"集雨器","fire":"火堆","feed":"添柴","~":"河水","T":"漂木","R":"芦草","S":"泉眼",".":"空地","":"尚未选格"}
const YIELDS = {"T":"木料 +2    行动 −1","R":"芦草 +2    行动 −1","S":"淡水最多 +2    行动 −1"}
const HEADINGS = {"night":"一夜过去","lost":"体力耗尽","missed":"错过救援","won":"余火引来渡船"}
