extends Node2D
const Rules=preload("res://rules.gd")
const Board=preload("res://board.gd")
const STARTER=false
var game=Rules.new()
var board=Board.new()
var mode="title"
var previous="title"
var selected=-1
var action=""
var hover=""
var screen_image:ImageTexture
var renders=0

func _ready():
    refresh()

func refresh():
    board.make(game,mode,selected,action,hover,STARTER)
    if DisplayServer.get_name()!="headless":
        if screen_image==null:
            screen_image=ImageTexture.create_from_image(board.im)
        else:
            screen_image.update(board.im)
        queue_redraw()
    renders+=1

func _draw():
    if screen_image!=null:
        draw_texture(screen_image,Vector2.ZERO)

func choose(key):
    if not board.buttons.has(key):
        return
    if key=="guide":
        previous=mode
        mode="guide"
    elif key=="back":
        mode=previous
    elif key=="start" or key=="restart":
        game.restart()
        mode="game"
        selected=-1
        action=""
    elif key=="finish" or key=="next":
        if game.act(key):
            action=""
            selected=-1
    elif key=="commit":
        if game.act(action,selected):
            action=""
            if game.stage!="play":
                selected=-1
    elif key.begins_with("cell/"):
        selected=int(key.get_slice("/",1))
        action=""
        game.message="已选 %02d 号格。再选操作，查看需要的材料。"%(selected+1)
    elif key.begins_with("do/"):
        action=key.get_slice("/",1)
        game.message="正在预览。核对右侧说明后，点确认执行。" if selected>=0 else "请先选格，再选操作。"
    hover=""
    refresh()

func _input(event):
    if event is InputEventMouseMotion:
        var key=board.which(event.position)
        if key!=hover:
            hover=key
            Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if key!="" else Input.CURSOR_ARROW)
            refresh()
    elif event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
        choose(board.which(event.position))
    elif event is InputEventKey and event.pressed and not event.echo:
        if event.keycode==KEY_ESCAPE and mode=="guide":
            choose("back")
        elif event.keycode==KEY_ENTER and mode=="title":
            choose("start")
