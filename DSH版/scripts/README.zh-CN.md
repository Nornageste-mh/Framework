# 工具使用说明

使用 PowerShell 7（pwsh），路径含空格或中文时用引号。脚本没有自动管理员提权、工具安装或游戏启动。下列路径均为需要替换的示例。查找和探测依据不是兼容性证明；原脚本来源为经授权整理的 Game Access Kit 0.1.0（Pyrhame／Access Guild）。

## 查找与候选探测

```powershell
pwsh -NoProfile -File ./scripts/Find-Game.ps1 -Name "游戏短名称"
pwsh -NoProfile -File ./scripts/Find-Game.ps1 -SteamPaths "D:\Steam" -NoRegistry
pwsh -NoProfile -File ./scripts/Detect-GameEngine.ps1 -Path "D:\Games\游戏"
```

Find-Game 查询 Steam 多库、Epic 清单与 GOG 注册表，输出 JSON 数组。不可访问或无效的单份清单写中文诊断，不阻断其他清单；pathExists 区分商店登记与实际目录。退出码 0 表示有匹配，1 表示没有匹配。NoRegistry 和 EpicManifestPath 可用于隔离的模拟目录。

Detect-GameEngine 只读文件特征、有限头部和版本资源，不深入重解析目录。列表有层数与数量预算，scanIncomplete 提示未穷尽。最大非辅助 exe 只是主程序候选，confirmed 恒为 false；machine 区分 x64 与 ARM64，不能只看 64-bit。IL2CPP 元数据格式不等于精确 Unity 版本。退出码 0 有候选、1 未知、2 路径错误；真实程序、版本、入口与运行状态仍需取证。

## 固定版本 Prism

```powershell
pwsh -NoProfile -File ./scripts/Get-Prism.ps1 -ProjectRoot "D:\Projects\MyMod" -Destination "D:\Projects\MyMod\third-party\prism-0.18.2" -DryRun
```

DryRun 只输出版本、URL、哈希和目标文件计划，不创建目录、不联网。删除 DryRun 才会下载固定 v0.18.2 x64 包并检查原始来源记录的 SHA-256；本次整合没有下载或重新验证此二进制。目标须位于项目下且尚不存在，拒绝重解析路径和覆盖共享库；必要条目齐全后才发布到该新目录。

Variant prism 提取动态库、头文件、许可与 NOTICE；Variant tolk-shim 取对应兼容层及许可，不能把它作为无需验证的迁移保证。更新版本时同时核对 URL、哈希、条目、ABI 与许可。退出码 0 成功、2 路径问题、3 下载失败、4 指纹不符、5 包不完整。脚本只获取项目依赖，不部署游戏。

## 设置与日志

```powershell
pwsh -NoProfile -File ./scripts/Test-ModSetup.ps1 -GamePath "D:\Games\游戏" -ProjectPath "D:\Projects\MyMod" -Loader bepinex-mono -Architecture x64 -SpeechBackend tolk -SpeechDirectory "D:\Games\游戏"
pwsh -NoProfile -File ./scripts/Get-MelonLoaderInfo.ps1 -LogPath "D:\Games\游戏\MelonLoader\Latest.log"
```

Test-ModSetup 必须声明 Loader，支持 melonloader、bepinex-mono、bepinex-il2cpp、ue4ss 和 custom；检查对应文件，可选检查语音 PE 架构及 csproj 的目标框架、引用、逆向目录排除与构建后复制。多个项目时显式指定 ProjectFile；非 .NET 项目不要求 csproj。退出码 0 仅表示未发现本脚本覆盖的静态错误，未知与警告保留；1 表示静态错误。

Get-MelonLoaderInfo 提取指定日志最后出现的关键值及时间戳。旧日志不证明当前加载；net35 标签不直接等于 CLR 版本。找不到日志退出 1。

## Git 钩子

```powershell
pwsh -NoProfile -File ./scripts/Install-GitHooks.ps1
```

仅在需要安装的项目目录执行，按 Git 的 hooks 路径兼容工作树；拒绝覆盖不同的已有钩子或辅助脚本。已有 core.hooksPath 时停止自动安装，保留可能共用的入口，由所有者手动合并。pre-commit 调用 PowerShell 检查**暂存区内容**，阻止 reverse／decompiled／runtime-logs／extracted-game-assets 路径、识别到的反编译 C# 头部、仓库内临时提交信息文件以及二进制／归档／运行转储扩展名；这是一项辅助检查，不能代替提交前人工核对。

## 构建、部署与恢复

[project-scripts 样板](../templates/project-scripts/README.zh-CN.md)需复制、去掉 .template 并填写当前游戏清单后使用；构建不自动写入游戏。Deploy 与 Restore 依据版本及文件哈希操作明确文件，先用 DryRun 查看计划。它们不会自动判断游戏是否关闭，实际运行前按项目约定停止游戏和更新程序。

## 本模板离线检查

```powershell
pwsh -NoProfile -File ./scripts/Test-TemplateIntegration.ps1
```

检查结构、引用、来源记录、PowerShell／项目 XML，并用临时目录检查调查工具、暂存区钩子、部署和恢复；C# 通过离线宿主替身验证样板编译与关键行为，不加载语音 DLL。需要 pwsh、Git；编译器使用 pwsh 内置 Add-Type，不要求安装 .NET SDK。退出码 0 通过，1 失败。检查输出及边界记录见[验证结果](../docs/integration/verification-results.zh-CN.md)。

## 模板本地技能与可迁移检查

Test-TemplateIntegration.ps1检查 DSH 主入口与 `.dsh/skills` 中的全部技能（七阶段、图片口述、操作提示、上下文术语库、按需求启用的可见无障碍面板及兼容总路由），验证模板内部链接与样板，不读取模板父目录的游戏工程。整目录复制到其他位置仍应按本目录独立运行；检查没有实际游戏／读屏器验收含义。
