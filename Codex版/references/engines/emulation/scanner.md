# 模拟器、移植与静态重编译：环境扫描

来源：Game Access Kit 0.1.0 同名专题，经授权中文整理。主机版本、核心模式、游戏地区／修订／汉化分别验证；以 [中文通用约定](../../../docs/project-rules.zh-CN.md) 为准。

## 数据与身份

8／16 位 object slot、PS1 stride 表、port actor 数组、recompiled manager 和 live tile map 可互补。地址、数量、端序、stride、mapped region 与 active 标志都验证；不能只读两条记录就认为整表布局正确。

ROM／静态商店与路标数据只有当前玩家可知时暴露。类型用真实规则／已验证表；vtable 行为检查不是跨编译版本保证。ID 为 slot＋spawn／generation＋区域，槽复用立即取消旧选择。

格子距离用格／步；真实行走距离和直线分开。三维位置用当前游戏有效组件。单位和同名差异有中文说明，不默认索引。

## 边界与性能

memory domain 不等于总地址空间，NES main RAM 与 cartridge／system bus 分别确认；guest fault 可能洪泛日志，范围先验且错误有界。

同一扫描共享一次距离场而非每实体重复 BFS，有搜索上限与可知区域限制。结果只读，不冻结／删除敌人等以改变难度或舒适度；原版允许修改的例外不作为扫描器能力。见 [扫描器指南](../../../docs/scanner-guide.zh-CN.md)。

