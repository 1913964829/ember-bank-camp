# 起始工程

导入本文件所在目录的 project.godot，按 F5，点“查看样例营地”。地图、库存、预览与操作按钮已接入。点确认时会显示接口名，等待补全规则。

- data.gd 是固定地图、天气、配方和名称表。
- main.gd 负责鼠标命中、选格、操作预览、手册返回和重开。完成后把 STARTER 改成 false。
- board.gd 与 paper.gd 绘制所有图形和文字。窗口逻辑尺寸为 1280 × 800。
- rules.gd 初始化游戏，提供 snapshot、estimate 与 kind_at。在该文件完成 refuse、act、夜间结算和 last。act 返回动作是否已接受，refuse 返回失败提示，动作合法时返回空字符串。
- act 的动作名包括 take、hut、catch、fire、feed、finish 和 next。脚本格号为屏幕编号减 1。白天 stage 为 play，普通夜报为 night，结局为 won、missed、lost。

last 返回最后一张夜报。一行共 15 项，依次为天数、已用行动、集雨、饮水、口渴损耗、露宿损耗、需求燃料、实际燃烧、失温损耗、体力、水、燃料、木料、芦草、状态。损耗项使用正数，界面自行显示减号。

玩法规则见包根目录的 BRIEF.md。可将本目录单独交给答题者。
