# Lua、Python、Squirrel 等脚本引擎：语音

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。UE4SS、WitcherScript、GDScript 与模拟器脚本另见各自分类；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 能力阶梯

已有宿主语音（如 Hell2Modding 的 Tolk）优先；其次游戏合法提供的 LuaJIT FFI／Python ctypes、匹配 ABI 的 native Lua／pyd，再到明确允许的 VM 注册接口。无此能力时外部日志／stdout 桥可用，不把沙箱限制等同“绝对只有一个方案”。

LuaJIT cdef 的 pointer／bool／cdecl 精确匹配；完整路径 Unicode 加载与 ffi 绑定确实为同一模块，不保证先 LoadLibraryW 再裸名一定正确。Python CDLL 明确所有 argtypes／restype，句柄为 c_void_p，UTF-8 零结尾，避免默认 c_int 截断。

native module 匹配 Lua／Python 版本、编译选项和架构；模块入口只启动受控所有者，DllMain 不初始化语音。原版“脚本线程通常合适”不能代替后端线程亲和性验证。

## 状态与恢复

语音句柄不存进游戏序列化／pickle 对象；模块所有者清楚，加载存档后验证状态与当前文字。x86 保留匹配 Tolk／NVDA 或外部进程；自编 Prism 是实验路线。

外部进程有可靠队列、消息边界与退出；不能因独立进程就认为无失联。Tolk 不被强制替换，Prism ABI 见 [中文参考](../../../.dsh/skills/speech/prism-api.md)。

