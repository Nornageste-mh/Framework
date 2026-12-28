# 离线检查用代码

TemplateBehavior.cs 检查当前选择、本地化与语音队列的行为；LoaderStubs.cs 只提供最小宿主替身，使模板能在没有目标游戏 SDK 的情况下检查 C# 组合。

由上级 Test-TemplateIntegration.ps1 复制到独立临时目录、替换命名空间后编译。检查不调用真实加载器或语音 DLL，替身编译通过不证明真实 API、目标框架或 ABI 在游戏中可用。

这些文件不属于模组代码。三个 csproj 样板均排除 scripts/checks；发行白名单也不得包含本目录。
