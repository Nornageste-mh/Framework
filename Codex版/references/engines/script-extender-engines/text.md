# 脚本扩展器与社区框架：界面文本

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。各子引擎无共同 ABI，版本与框架分别核对。以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 语义来源

Creation 的 MenuOpenCloseEvent、GFxMovieView.GetVariable／GetMember 与列表绑定记录可研究；测试每步值类型 Int／UInt／Number。GFx 线程由宿主 task queue 管理，避免重复在途任务。AdvanceMovie／短轮询原方案不直接继承为默认，优先键触发和完成事件。

OpenMW fork 可在 addResponse、消息与 book parser 取全文，MyGUI replaceTags 解析本地化；Lua UI.registerWindow 能否替换及访问范围按实际版本，不为读文本默认替换整个窗口。

Witcher 3 wrap 选中事件与 manager，Flash field／text／htmlText 的两级读取是案例。hover 声音早于实际选择，可一次延后核实，不以此引入每帧后台扫。

Cyberpunk 的 ink／controller／blackboard 模型优先；GetText 可能为占位 pattern，查格式化完成值。原文每帧重建平行树改为真实事件和身份更新。

RE 的 flow 参数类型、原生 focus getter 与 child 数组顺序须验证；对象销毁重建采用稳定身份与正确生命周期，不每 tick 无差别重绑。Source captions／VGUI／Panorama 的无障碍适配在原版为**未测试**。

## 共性风险

存在不代表显示；检查活跃页面、遮挡与祖先状态。跨 fade／load 清空失效缓存。按名重找不是安全保证，所有访问仍要线程和 ABI 证据。名称来自本地化文案，不读类型标识。

