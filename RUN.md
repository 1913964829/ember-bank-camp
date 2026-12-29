# Windows 实测记录

使用 Windows x64、Godot 4.5.1 Standard 官方构建和本机中文字体。在空目录中分别启动两个主场景，各运行 8 帧后退出，再运行规则和鼠标测试。使用独立可写的用户和临时目录，四个进程退出码均为 0。

下方记录四条命令与对应的引擎日志原文。命令中的 $Log 表示事先建好的可写日志目录，$Shots 表示还不存在的图像输出目录，两者均用绝对路径。引擎可执行文件按文件名列出，本机目录不写入交付物。

使用无窗口模式。鼠标测试将按下和松开事件发送到真实的根视口，检查界面与局面。31 张 PNG 来自游戏的绘图缓冲，和有窗口模式上传到纹理的图像共用同一份数据。未测试显卡驱动、物理鼠标或操作系统窗口合成。

~~~text
Godot_v4.5.1-stable_win64.exe --headless --path starter --log-file "$Log/starter.log" --quit-after 8
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

Godot_v4.5.1-stable_win64.exe --headless --path reference --log-file "$Log/launch.log" --quit-after 8
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

Godot_v4.5.1-stable_win64.exe --headless --path reference --log-file "$Log/verify.log" --script tests/verify.gd
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

NIGHT won [1, 6, 0, 1, 0, 0, 1, 1, 0, 5, 1, 3, 1, 0, "night"]
NIGHT won [2, 6, 2, 1, 0, 0, 1, 1, 0, 5, 2, 5, 1, 1, "night"]
NIGHT won [3, 2, 0, 1, 0, 0, 2, 2, 0, 5, 1, 6, 1, 1, "night"]
NIGHT won [4, 0, 2, 1, 0, 0, 1, 1, 0, 5, 2, 5, 1, 1, "night"]
NIGHT won [5, 0, 0, 1, 0, 0, 2, 2, 0, 5, 1, 3, 1, 1, "won"]
NIGHT lost [1, 1, 0, 1, 0, 0, 1, 0, 1, 4, 3, 0, 3, 2, "night"]
NIGHT lost [2, 0, 0, 1, 0, 1, 1, 0, 1, 2, 2, 0, 3, 2, "night"]
NIGHT lost [3, 0, 0, 1, 0, 1, 2, 0, 1, 0, 1, 0, 3, 2, "lost"]
NIGHT missed [1, 6, 0, 1, 0, 0, 1, 1, 0, 5, 1, 3, 1, 0, "night"]
NIGHT missed [2, 6, 2, 1, 0, 0, 1, 1, 0, 5, 2, 5, 1, 1, "night"]
NIGHT missed [3, 1, 0, 1, 0, 0, 2, 2, 0, 5, 1, 3, 3, 1, "night"]
NIGHT missed [4, 0, 2, 1, 0, 0, 1, 1, 0, 5, 2, 2, 3, 1, "night"]
NIGHT missed [5, 0, 0, 1, 0, 0, 2, 2, 0, 5, 1, 0, 3, 1, "missed"]
PASS R1-R4 468 checks, 3 routes and 13 nights

Godot_v4.5.1-stable_win64.exe --headless --path reference --log-file "$Log/ui.log" --script tests/ui.gd -- --capture "$Shots"
Godot Engine v4.5.1.stable.official.f62fdbde1 - https://godotengine.org

PASS R5 550 assertions, 188 viewport clicks, 31 captures
~~~
