# RPG Maker、网页与视觉小说：侦察

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。不同子引擎分别验证，不把整个分类当作同一运行时。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 分辨子类型

RGSS 的 Game.ini 指向运行时，rxdata／rvdata／rvdata2 与 rgssad／rgss2a／rgss3a 提供 XP／VX／Ace 线索。Scripts 数据是打包 Ruby，mkxp.json 则提示 mkxp-z。Essentials 的 PBTerrain、pbMessage、player／Trainer 与 Reborn 的 Scripts、patch/Mods 只作具体框架证据。

MV 常为 www/index.html、js/rpg_*.js、plugins.js、data；MZ 常为根目录 rmmz_*.js。Utils.RPGMAKER_NAME／VERSION 提供运行时读回证据。NW.js 查 nw.dll 与 package.json／package.nw，Electron 查 resources/app.asar；DOM 与 canvas 的无障碍路线不同。

TyranoScript 查 tyrano 与 data/scenario/*.ks；Twine 查 tw-storydata 与 story format；Ren'Py 查 game 的 rpy／rpyc／rpa、renpy 目录及 Python。原版称 Ren'Py 7 为 Python 2.7、8 为 Python 3、8.4+ 为 3.12，具体捆绑版本另核实；日志首行版本在原版为**未实机验证**。KiriKiri、NScripter、Artemis 等原生 VN 不保证可注入脚本。

真实宿主 PE、process.arch、process.versions 或 Python 架构共同核对，不能仅由 renamed exe 推断 Node／Python 位数。

## 工具、案例与边界

原工具包括 RPG Maker Decrypter（MIT）、RGSS Script Editor（GPL 3）、mkxp-z（GPL 2）、MV corescript（MIT）、unrpyc（MIT）、unrpa／Textractor（GPL 3）。只分析合法可读文件，不将可读脚本称作自由许可。

[Fear & Hunger](https://github.com/aefren/fear-and-hunger-accessibility)（MIT 加署名要求）：插件、双 live region、事件分类统计。
[rpgmaker-mv-access](https://github.com/craigbrett17/rpgmaker-mv-access)（MIT）：墙声、交互菜单。
[PokeEssentialsAccess](https://github.com/tiflojuegos-com/PokeEssentialsAccess)（自身 MIT）：preload、桥接、能力门控、原生通行规则。
[Pokemon Reborn Access](https://github.com/fclorenzo/pkreborn-access)（GPL 3）：既有无障碍模式、共同路线函数。
[Contradiction](https://github.com/ObjectInSpace/contradiction-access)（自身 MIT）：DOM 树修复。
[Cookie Clicker](https://github.com/Amsel142857/Cookie-Clicker-Access)（未见许可）：官方加载器、数据标签。
[Class of '09](https://github.com/swarup-developer/class09-access) 与 [RenPy NVDA Bridge](https://github.com/yinpong/renpy-nvda-bridge)（未见许可）：早期 init、自朗读挂钩。

这些许可为原版描述；研究和代码复用分别核实。

