# Post-it 便利贴 v2

[English](README.md) | 简体中文

> 把生活和想法，贴在最重要的地方。

一款完全离线的 Android 便签 App：纸感便签、分类标签、搜索收藏、回收站、图片、
手写涂鸦，以及可以贴在便签上的贴纸与印章。

---

## 功能

| 模块 | 说明 |
|---|---|
| **便签** | 四个分类、标签、搜索、收藏、置顶、回收站、图片、手写涂鸦 |
| **外观** | 4 套场景主题、6 种纸色、4 款手写字体 + 系统默认 |
| **装饰** | 贴纸与印章：星星、小花、幸运草、已完成、重要、灵感……最多 6 枚/条 |
| **隐私** | 完全离线，Manifest 无网络权限，数据只存在本机 |

---

## 快速开始

```powershell
flutter pub get
flutter test
flutter run
```

出包：

```powershell
flutter build apk --release
```

完整说明见 [docs/构建.md](docs/构建.md)。

---

## 项目结构

```
lib/
├─ core/          常量、主题、工具、通用组件
├─ data/
│  ├─ db/         SQLite 建表与迁移
│  ├─ models/     实体、查询条件、贴纸模型
│  └─ repositories/  抽象接口 + SQLite 实现
├─ features/      首页 / 笔记 / 编辑 / 个人中心 / 设置 / 回收站
├─ providers/     Riverpod 状态（按领域拆分）
├─ app.dart
└─ main.dart
```

依赖方向：`features → providers → data → core`。

---

## 质量状态

| 指标 | 值 |
|---|---|
| 静态检查 | `flutter analyze` 零问题 |
| 自动化测试 | 38 项全部通过 |
| 最低系统 | 由 Flutter 的 `minSdkVersion` 决定（Android 7.0 / API 24）|
| 网络权限 | 无 |

---

## 已知限制

- **暂用 debug 签名**，未配置正式 keystore，因此**不能直接上架**。
- 不支持云同步或跨设备迁移；数据只在本机。
- 标签目前只支持展示，编辑与筛选入口尚未提供。

---

## 文档

| 文档 | 内容 |
|---|---|
| [架构.md](docs/架构.md) | 分层设计、Provider、数据流 |
| [构建.md](docs/构建.md) | 从零到 APK 的完整步骤 |
| [开发历程.md](docs/开发历程.md) | 关键技术决策与踩坑记录 |

---

## 许可

- 本项目代码：[MIT](LICENSE)
- 字体：Google Fonts 旗下字体，SIL Open Font License 1.1（见 [`assets/fonts/`](assets/fonts/)）
- “Post-it” 是 3M 的商标；本项目与 3M 无关。
