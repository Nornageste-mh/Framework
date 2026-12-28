# GameMaker：侦察

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理；案例中的运行时与工具版本只作历史依据。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 数据布局与关键分流

Windows 常为 data.win，其他平台可能为 game.unx／game.ios／game.droid；FORM、长度与 GEN8 为格式线索。options.ini、audiogroup*.dat、松散音频与扩展 DLL 只能辅助。没有 Unity／Godot／Unreal 文件不是充分证明。

旧 YYC 可能将数据嵌入程序资源；GameMaker 8 等更老版本需单独路线。只在副本上运行 UndertaleModCli info，记录 Is GMS2、Is YYC、字节码、General Info 和真实 PE 架构。

VM 的 CODE 含可解析字节码；YYC 逻辑编入原生程序，仍可能读取对象／房间／字符串，但不能按 VM 修改代码。原资料记录字节码 13～16 为 Studio 1.x，17 覆盖多个 Studio 2／年度运行时；细版本不能只凭一个字节码值确定。GMRT 在原版为**支持未知**，其发布日期不作为当前事实保证。

旧 Studio 常为 x86，2.3.1 后可能 x64；最终以 PE 为准。

## 工具与案例

[UndertaleModTool](https://github.com/UnderminersTeam/UndertaleModTool)（GPL 3，原版记录 0.9.2.0）；[YYToolkit](https://github.com/AurieFramework/YYToolkit)＋[Aurie](https://github.com/AurieFramework/Aurie)（原版标 AGPL 3）；[OpenGMK](https://github.com/OpenGMK)（GPL 2，老 GM8，无原资料无障碍案例）；[ReturnOfModding](https://github.com/return-of-modding/ReturnOfModding)（MIT）。已有社区加载器优先；“YYToolkit 唯一入口”的原表述改为原资料已知候选，不能排除其他合法接口。

[Undertale NVDA Access](https://github.com/liliancoghlan1-tech/undertale-nvda-access)（自身代码 MIT）：1.08、字节码 16、VM x86、指纹安装链、桥接库、网格与输入。
[Bad Dream: Coma Access](https://github.com/president-lion/bdc_access)（自身 MIT，定制 Prism MPL 2、UTMT GPL 3）：字节码 15、VM x86、离线分类、图片菜单、补丁后检查。
[早期 Undertale 项目](https://github.com/smokeypath/undertale-access-mod-text-)（未见许可）：只能研究文件转发思路；原版指出其上传游戏数据和大量反编译，不沿用这种发布方式。

不提交游戏 data.win 或完整 dump，代码复制另核实许可。

