# GameMaker：加载与补丁

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理；案例中的运行时与工具版本只作历史依据。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## VM 补丁路线

UTMT 的 csx 可用 CodeImportGroup 的 QueueAppend／Prepend／Replace／FindReplace／RegexFindReplace 后 Import。启用无匹配失败；必需入口缺失应停止该功能或安装，而不是所有缺失都跳过并宣称成功。

最少修改真实持久控制器 Create／Step 或页面事件；确认标题界面也执行。append／prepend 可能反编译再编译整个事件，需核实反编译质量。幂等标记须是实际代码，编译可能丢弃注释。

补丁基于**当前游戏版本**的已核验原件；临时输出、检查成功后才部署。输入 hash 不支持、输出未通过或版本备份关系不明时停止。CLI 标准输入需明确关闭，避免等待未结束管道；覆盖参数随工具版本核实。

不使用跨版本“一次备份”恢复更新后的游戏。卸载先比较当前修改文件 hash，原件备份绑定版本，遵循 [部署清单](../../../docs/deployment-manifest.zh-CN.md)。

## YYC 与未知部分

Aurie＋YYToolkit 的 CreateCallback、CallBuiltin、对象变量和脚本 hook 是候选；原资料对无障碍用途为**未验证**。2022～2024 x64／x86 和 VM 可靠性是原版 README 信息，按选定版本重查。修改程序入口的安装并非默认动作，必须明确文件与恢复步骤。

GM Studio 1.4 某些字节码 15 游戏增加 global 变量导致崩溃是案例，先测最小状态，必要时存自己拥有的控制器变量。EnsureDefined 与 UTMT 编译器内建表可能不一致；逐项验证新增函数。YYC 先 Data.IsYYC，不写 VM 补丁。

## 许可与证明

捆绑 UTMT／Aurie 等分别保留许可、精确版本、源码与相应义务。玩家本地编译并不自动消除所有许可问题；技能授权不包含游戏数据再分发。原文二进制差异补丁为可选路线，本模板仅在权利明确且输入版本固定时评估。

使用桥接库自己的日志，或经验证 runner 的 show_debug_message／-output；Studio 1 的输出参数在原版为**未验证**。无热重载保证时每次改动重新补丁并正常启动确认。

