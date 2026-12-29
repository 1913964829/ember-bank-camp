extends SceneTree
# Inject real mouse presses through the root Viewport in logical canvas coordinates.
const Main=preload("res://main.tscn")
var screen
var taps=0
var checks=0
var failures=0
var outdir=""
var recorded=0

func expect(good,label):
    checks+=1
    if not good:
        failures+=1
        if failures<8:printerr("FAIL R5 ",label," day ",screen.game.day," moves ",screen.game.moves," got ",screen.game.message)

func snap(label):
    if outdir=="":return
    var filename=outdir.path_join(label+".png")
    expect(not FileAccess.file_exists(filename) and screen.board.im.save_png(filename)==OK,"capture "+label)
    recorded+=1
func rendered(needle):
    for line in screen.board.lines:
        if str(line[0]).contains(needle):return true
    return false
func click(key):
    var board=screen.board
    if not board.buttons.has(key):
        expect(false,"no button "+key+" "+screen.mode+" "+screen.game.stage);return
    var box=board.buttons[key];var target=Vector2(box.get_center())
    var before=screen.renders
    for down in [true,false]:
        var evt=InputEventMouseButton.new()
        evt.position=target;evt.global_position=target
        evt.button_index=MOUSE_BUTTON_LEFT;evt.pressed=down
        root.push_input(evt,true)
    taps+=1
    expect(screen.renders==before+1,"one transition per click "+key)
    expect(board.clipped.is_empty(),"layout "+str(board.clipped))
func rejected(op,cell,needle,photo):
    var s=screen.game
    var before=s.snapshot()
    if cell>=0:
        click("cell/"+str(cell))
    click("do/"+op)
    expect(rendered(needle),"preview "+needle)
    click("commit")
    expect(rendered(needle) and s.message.contains(needle) and before==s.snapshot(),"reject "+needle)
    snap(photo)

func go(op,cell):
    var s=screen.game
    var before=s.snapshot()
    click("cell/"+str(cell))
    click("do/"+op)
    expect(rendered("可以执行") and before==s.snapshot(),"preview no cost "+op)
    click("commit")
    expect(before!=s.snapshot(),"accepted "+op)

func retry():
    click("restart")
    expect(screen.game.day==1 and screen.game.moves==6 and screen.game.report.size()==0 and screen.selected==-1 and screen.action=="","reset all")

func _initialize():
    call_deferred("play")
func play():
    var args=OS.get_cmdline_user_args()
    if args.size():
        if args.size()!=2 or args[0]!="--capture" or not args[1].is_absolute_path() or DirAccess.dir_exists_absolute(args[1]):
            printerr("Use -- --capture NEW_ABSOLUTE_FOLDER");quit(2);return
        outdir=args[1]
        if DirAccess.make_dir_recursive_absolute(outdir)!=OK:quit(2);return
    screen=Main.instantiate();root.add_child(screen)
    var s=screen.game
    var routes=JSON.parse_string(FileAccess.get_file_as_string("res://tests/routes.json"))
    expect(rendered("余火浅滩") and screen.board.clipped.is_empty(),"title")
    snap("01-arrival")
    click("guide")
    expect(rendered("河畔手册"),"manual")
    snap("17-manual")
    click("back")
    click("start")
    var initial=s.snapshot()
    expect(screen.board.buttons.size()>=43,"play surface")
    snap("02-bank")
    rejected("take",-1,"请先选择","03-no-cell")
    rejected("fire",0,"水面","04-water")
    rejected("fire",2,"还有物资","05-uncleared")
    rejected("take",10,"没有可采集","06-empty")
    rejected("feed",10,"已经搭好","07-no-fire")
    rejected("catch",10,"芦草不足","08-reeds")
    click("cell/10")
    click("do/hut")
    expect(rendered("木料 −3") and rendered("芦草 −2") and s.snapshot()==initial,"preview payment")
    expect(not rendered("芦草不足") and rendered("正在预览"),"clear stale status")
    snap("09-preview")
    click("guide")
    click("back")
    expect(screen.action=="hut" and screen.selected==10 and initial==s.snapshot(),"manual retains preview")
    click("commit")
    expect(s.moves==5 and s.wood==0 and s.reed==0 and s.buildings[10]=="hut","first building")
    snap("15-shelter")
    rejected("fire",10,"已有建筑","10-occupied")
    rejected("hut",11,"已经有","11-duplicate")
    rejected("fire",11,"木料不足","12-wood")
    go("take",17)
    go("take",17)
    rejected("take",17,"水壶已满","13-full-bottle")
    for j in 5:
        click("finish")
        if s.stage!="night":
            break
        click("next")
    retry()
    # Build up to the fire cap using only on-screen actions.
    for step in [["fire",11],["take",2],["take",2],["feed",11],["feed",11],["take",5]]:
        go(step[0],step[1])
    click("next")
    go("feed",11)
    rejected("feed",11,"燃料已满","14-full-fire")
    for j in 4:
        click("finish")
        if s.stage!="night":
            break
        click("next")
    retry()
    for route in routes:
        for plan in route.days:
            if s.stage=="night":
                click("next")
            for pair in plan.actions:
                go(str(pair[0]),int(pair[1]))
            if str(route.end)=="won" and s.day==3:
                expect(s.has("hut") and s.has("catch") and s.has("fire") and s.fuel==8,"three structures")
                snap("16-built")
            if str(route.end)=="won" and s.day==5:
                expect(s.moves==6 and s.fuel==5 and s.hp==5,"weather and final fuel before cold")
                snap("18-ready")
            if plan.early:
                click("finish")
            expect(rendered("失温损耗") and rendered("余火") and rendered("集雨入壶"),"night ledger")
            expect(s.stage==str(plan.report[14]) and s.hp==int(plan.report[9]) and s.fuel==int(plan.report[11]) and s.water==int(plan.report[10]),"night totals")
            snap("night-%s-%02d"%[str(route.end),s.day])
        expect(s.stage==str(route.end) and rendered({"won":"余火引来渡船","lost":"体力耗尽","missed":"错过救援"}[s.stage]),"ending")
        retry()
        expect(s.snapshot()==initial,"restart route "+str(route.end))
    expect(taps==188 and (outdir=="" or recorded==31),"expected full tour and capture count")
    if failures>0:
        printerr("FAIL R5 ",failures," of ",checks)
        quit(1)
    else:
        print("PASS R5 ",checks," assertions, ",taps," viewport clicks, ",recorded," captures")
        quit(0)
