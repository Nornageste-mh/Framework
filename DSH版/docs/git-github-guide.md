# Git 与 GitHub 入门

Git 在本机记录源码变更；GitHub 可以托管你选择公开的仓库并接收问题报告。**Git 提交不是发布，GitHub 仓库也不应包含游戏反编译产物。** 本页只讲模板项目需要的基本操作。

## 初次准备

先检查 Git 是否可用：

```powershell
git --version
```

配置提交身份时，使用你愿意出现在提交记录中的姓名和邮箱：

```powershell
git config --global user.name "你的名称"
git config --global user.email "你的邮箱"
```

在模组项目目录初始化仓库前，确认当前路径。可以从本模板复制 `.gitignore`，并至少忽略构建输出、`reverse/`、`decompiled/`、游戏资源、日志和本机密钥。忽略规则中的 `#` 只有单独成行时才是注释，不能当作行内注释；目录规则带尾斜杠、取反白名单和嵌套目录容易误伤或漏拦，可用 `git check-ignore -v <路径>` 核对实际命中的规则。忽略规则也不会自动清除**已经被 Git 跟踪**的文件；首次提交前必须检查实际暂存清单。

```powershell
git init
git status --short
git add AGENTS.md CLAUDE.md .dsh docs templates scripts
git diff --cached --name-only
git commit -m "建立无障碍模组项目"
```

上面的 `git add` 只是示例；按当前项目的真实目录选择文件。若清单出现游戏 DLL、完整字符串库、反编译源码或私钥，先从暂存区移除并检查 `.gitignore`，再提交。需要写较长的提交信息时，可把临时文件放在仓库外（例如 `$env:TEMP`）并使用 `git commit -F <临时文件>`；不要把临时提交文件留在仓库里，否则可能被提交并让后续发布标签对错提交。可在项目中安装可选的提交前检查 `scripts/Install-GitHooks.ps1`，它检查暂存内容中的私有目录、反编译头部、临时提交文件和二进制归档，但仍需人工确认。

## 日常工作

完成一个有明确边界的改动后，先看状态和差异，再提交可解释的变更：

```powershell
git status --short
git diff
git add <已核对的文件>
git diff --cached
git commit -m "说明本次改动"
```

提交信息说明做了什么，不把“构建通过”写成“玩家实机通过”。游戏内验证结果和版本指纹写入项目状态或验证文档。恢复到旧版本前先确认未提交工作，避免覆盖玩家提供的日志或当前修改。

## GitHub 与发布

公开仓库前，再检查跟踪文件、历史提交和发布白名单；`.gitignore` 不能从历史中删除已提交的敏感内容。建立远程仓库、推送或发布 Release 都会对外写入内容，应先准备可审阅的说明和包，再由项目负责人确认发布。

GitHub 可用于源码协作与问题报告；玩家安装包另按 `distribution-guide.md` 打包。安装和正式验证应说明游戏版本、加载器构建与目标读屏器，不把仓库源代码直接当成玩家包。

## 常用查看命令

```powershell
git status --short            # 当前变更
git diff                      # 未暂存差异
git diff --cached             # 已暂存差异
git log --oneline -n 10       # 最近提交
git check-ignore -v <路径>    # 查看某路径命中的忽略规则
```

若命令失败，先读错误消息并确认当前目录、分支与远程地址；不要为了“修复”不明状态而直接强制覆盖或删除仓库。GitHub 页面和 CLI 操作会变化，以当前官方界面与项目设置为准。
