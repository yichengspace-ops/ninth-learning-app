# 第九类深度学习法 App

> 2天学完一本书，效率提升8倍

## 项目简介

第九类深度学习法是一款高效预习学习方法培训软件，基于科学的九遍学习法，帮助学生快速掌握数理化知识。

### 核心特点

- 🧠 **科学学习顺序**：理解 → 记忆 → 应用
- 🔄 **九遍学习法**：系统化学习流程
- ⚡ **高效学习**：效率提升8倍
- 📚 **与课本对应**：知识点完美匹配

### MVP范围

- 初二物理上学期（6章）
- 第1-5遍学习流程完整实现
- 基础用户系统和进度管理

---

## 快速开始

### 方式一：GitHub Actions 自动编译（推荐）

**无需安装任何环境！**

#### 步骤：

1. **创建 GitHub 仓库**
   - 登录 GitHub
   - 创建新仓库（如：`ninth-learning-app`）

2. **上传代码**
   ```bash
   # 初始化Git
   cd ninth-learning-app
   git init
   git add .
   git commit -m "Initial commit"
   
   # 连接远程仓库
   git remote add origin https://github.com/你的用户名/ninth-learning-app.git
   git branch -M main
   git push -u origin main
   ```

3. **等待自动编译**
   - GitHub Actions 自动触发
   - 约10-15分钟完成编译
   - 在 Actions 页面查看进度

4. **下载 APK**
   - 编译完成后，在 Releases 页面下载 APK
   - 或在 Actions 页面下载 Artifact

5. **安装测试**
   - 将 APK 传输到 Android 手机
   - 安装并运行

---

### 方式二：本地编译

#### 环境要求

| 工具 | 版本 | 说明 |
|------|------|------|
| Flutter SDK | 3.16+ | 跨平台开发框架 |
| Android Studio | 最新版 | Android开发 |
| JDK | 17+ | Java开发环境 |

#### 安装步骤

1. **安装 Flutter**
   ```bash
   # Windows/Mac/Linux
   # 下载：https://flutter.dev/docs/get-started/install
   
   # 验证安装
   flutter doctor
   ```

2. **获取依赖**
   ```bash
   cd ninth-learning-app
   flutter pub get
   ```

3. **编译 APK**
   ```bash
   flutter build apk --release
   ```

4. **输出位置**
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```

---

## 项目结构

```
ninth-learning-app/
├── lib/
│   ├── main.dart                 # 入口文件
│   ├── models/                   # 数据模型
│   │   ├── chapter.dart          # 章节、知识点、进度模型
│   │   └── user.dart             # 用户模型
│   ├── providers/                # 状态管理
│   │   ├── app_provider.dart     # 应用状态
│   │   ├── user_provider.dart    # 用户状态
│   │   └── learning_provider.dart # 学习状态
│   ├── services/                 # 服务层
│   │   ├── database_service.dart # 数据库服务
│   │   └── notification_service.dart # 通知服务
│   ├── pages/                    # 页面
│   │   ├── splash_page.dart      # 启动页
│   │   ├── welcome_page.dart     # 欢迎页
│   │   ├── login_page.dart       # 登录页
│   │   ├── home_page.dart        # 主页
│   │   ├── learning_flow_page.dart # 九遍流程页
│   │   ├── error_book_page.dart  # 错题本
│   │   ├── profile_page.dart     # 个人中心
│   │   └── pass_pages/           # 各遍学习页
│   │       ├── pass_1_page.dart  # 第1遍
│   │       ├── pass_2_page.dart  # 第2遍
│   │       ├── pass_3_page.dart  # 第3遍
│   │       ├── pass_4_page.dart  # 第4遍
│   │       ├── pass_5_page.dart  # 第5遍
│   └── widgets/                  # 通用组件
├── assets/                       # 资源文件
│   ├── images/                   # 图片
│   └── videos/                   # 视频
├── .github/
│   └ workflows/
│       └── build.yml             # GitHub Actions配置
├── pubspec.yaml                  # 项目配置
└── README.md                     # 说明文档
```

---

## 已实现功能

### ✅ 完整实现

| 功能 | 状态 | 说明 |
|------|------|------|
| 启动页 | ✅ | 品牌展示、自动登录 |
| 欢迎引导页 | ✅ | 3页滑动引导 |
| 登录注册 | ✅ | 手机号登录、本地存储 |
| 主页 | ✅ | 进度展示、章节导航 |
| 九遍流程页 | ✅ | 进度可视化、阶段锁定 |
| 第1遍 | ✅ | 破冰浏览、难点标记 |
| 第2遍 | ✅ | 攻克难点 |
| 第3遍 | ✅ | 搞清结构、知识图谱 |
| 第4遍 | ✅ | 一张纸总结 |
| 第5遍 | ✅ | 翻转卡片记忆 |
| 错题本 | ✅ | 错题列表、练习统计 |
| 个人中心 | ✅ | 用户信息、设置 |
| 学习报告 | ✅ | 统计数据展示 |
| 成就系统 | ✅ | 成就列表、积分 |
| 数据库 | ✅ | SQLite本地存储 |
| 通知服务 | ✅ | 本地通知框架 |

### 🚧 待开发

| 功能 | 优先级 | 说明 |
|------|--------|------|
| 第6-9遍 | P0 | 例题研究、练习巩固 |
| 视频播放 | P0 | 真实视频集成 |
| 后端API | P1 | 云端数据同步 |
| 家长端 | P2 | 学习监督功能 |
| iOS上架 | P2 | App Store发布 |

---

## 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.16 |
| 语言 | Dart |
| 状态管理 | Provider |
| 数据库 | SQLite |
| 视频播放 | video_player + chewie |
| 通知 | flutter_local_notifications |
| 图表 | fl_chart |
| 翻转卡片 | flip_card |

---

## 下一步

1. **完善第6-9遍页面**
2. **集成真实教学视频**
3. **开发后端API**
4. **iOS版本上架**

---

## 联系方式

如有问题，请提交 Issue 或联系开发者。

---

*版本：MVP v1.0*
*更新时间：2026-04-27*