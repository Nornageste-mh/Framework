# 显式构建、部署与恢复

把四个 ps1.template 复制并去掉 .template 后放在项目 scripts，FileSafety 与其他脚本同目录。本样板使用 PowerShell 7 和明确参数，不自动安装工具或执行部署。

从 JSON 清单样板建立项目自己的清单。填写真实程序 hash、每个源文件 hash 和相对目标；新增要求 expectedOriginalSha256 为 null，覆盖要求填写**当前原件**的准确 hash。共享加载器／语音库必须记录所有者及已获得的授权，不能只因名字相同覆盖。游戏、发行、备份目录相互独立；游戏目录不能作为源码或构建输出。

```powershell
pwsh -NoProfile -File ./scripts/Build-Mod.ps1 -ProjectFile ./Mod.csproj -ReleaseDirectory ./release
pwsh -NoProfile -File ./scripts/Deploy-Mod.ps1 -GamePath "已确认游戏目录" -ReleasePath ./release -ManifestPath ./deployment-manifest.json -BackupDirectory ./backups/本次版本 -DryRun
```

DryRun 核对后，在当前授权范围执行相同命令去掉 DryRun。部署前关闭游戏并停止其他更新工具；脚本不能提供跨进程原子事务。全部文件预检查并备份后才动游戏文件，先写恢复收据，单文件以同目录暂存替换。失败保留收据，核对当前值后恢复；未完成的单文件被其他程序改写时会拒绝自动覆盖。

恢复先 DryRun，再在授权范围执行：

```powershell
pwsh -NoProfile -File ./scripts/Restore-Mod.ps1 -ReceiptPath ./backups/本次版本/receipt.json -DryRun
```

已经是原状的文件跳过，新增文件只删除自己 hash 一致的单文件，不递归删目录；原程序或模组文件变化时拒绝。重复部署使用已存在备份目录会停止，先核原收据与当前状态再创建新版本清单，不能重复备份已修改文件。修改游戏主程序等专用补丁路线需要单独版本与恢复设计，不属于此通用 DLL／资源部署样板。

本次仅在临时模拟目录验证；没有部署实际游戏。完整约束见 [部署说明](../../docs/deployment-manifest.zh-CN.md)。

