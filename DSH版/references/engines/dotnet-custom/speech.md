# 自定义 .NET 引擎：语音

来源：Game Access Kit 0.1.0 对应专题，经授权中文整理。XNA／FNA／MonoGame／自研引擎共享部分思路，不保证接口完全相同。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 绑定与路径

Tolk 保留；Prism 或托管 wrapper 另选。原文按 .NET 版本称存在／不存在 NuGet wrapper 是时间性信息，本模板要求查所选包的目标框架、内置库版本、ABI 与许可；不能把包自带 native 自动解析能力当作插件宿主保证。

手写绑定明确 cdecl、UTF-8 零结尾、一字节 bool 与固定头文件错误码；老 Framework 需自行受限解码返回 UTF-8。I1 避免 ABI 宽度不匹配，但原文断言一定破坏后续参数不普遍成立。

完整路径＋明确导出／resolver 绑定实际模块，不能承诺 LoadLibrary 后裸 DllImport 必定复用目标。归档内的 native 文件需宿主允许的提取／部署机制，不强制安装到共享加载器根目录。

## 线程与恢复

游戏 tick 读取模型，语音单一所有者管理；锁只能防并发，不能满足所有后端线程亲和性。timer／开发服务传完成字符串，不能直接触摸游戏静态状态。读屏器重启恢复有界，记录返回码与是否已输出，不盲目重播。

x86 使用经过验证的匹配后端；自编 Prism 仍为实验，不默认要求。System.Speech／SAPI 回退的支持随目标框架与包核对，缺包或 stub 错误不掩盖。去混淆程序集只静态研究，不 reflection-load 后执行未知静态构造。详见 [Prism API](../../../.dsh/skills/speech/prism-api.md)。

