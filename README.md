# 个人衣橱 App — Flutter 跨平台版

轻量化个人衣橱管理应用，支持衣物录入、多维度筛选、智能搭配推荐、实时天气联动穿搭、每日打卡。

## 功能清单

| 功能 | 说明 |
|------|------|
| 衣物录入 | 名称/大类/色系/风格/季节/面料/频率/厚度/场景/照片/备注 |
| 多维筛选 | 按色系、风格、季节、场景、类别组合筛选 |
| 智能搭配 | 选中一件衣物，自动生成 3~4 套完整搭配（上衣+下装+外套+鞋履+配饰），标注色彩逻辑 |
| 天气穿搭 | 定位广州，实时获取气温/降雨/风力，按厚度筛选衣物，生成 3 套场景穿搭 |
| 穿搭打卡 | 记录每日穿搭、天气、场景、满意度、照片 |
| 本地存储 | 所有数据本地 JSON 持久化，图片存储在应用沙盒，无云端上传 |

---

## 环境要求

| 工具 | 版本 | 说明 |
|------|------|------|
| Flutter SDK | 3.22+ | `flutter --version` 检查 |
| Dart SDK | 3.5+ | 随 Flutter 自动安装 |
| Apple ID | 任意 | 免费 Apple ID 即可，用于 Sideloadly 签名 |

> **重要说明**: Flutter 编译 iOS 应用需要 macOS 环境 (Xcode)。Windows 用户通过 **GitHub Actions 云端构建**（完全免费）生成 IPA，再用 **Sideloadly** 在 Windows 上签名安装到 iPhone。

---

## 一、项目初始化（Windows 本地操作）

### 1.1 Flutter SDK 环境配置

> **国内用户必读**: `pub.dev` 在国内无法直接访问，直接运行 `flutter` 命令会报网络错误。
> 本工程已自带 `flutter_env.bat` 脚本，自动配置国内镜像 + PATH + stamp 修复，**所有 flutter 命令都必须通过此脚本执行**。

1. 下载 Flutter SDK: https://docs.flutter.dev/get-started/install/windows
2. 解压到 `C:\flutter`（脚本默认路径，如不同请修改脚本中的路径）
3. 打开 **Windows CMD**（不是 PowerShell），进入项目目录，验证环境:

```cmd
cd wardrobe_flutter
flutter_env.bat --version
```

看到 `Flutter 3.x.x` 输出即表示环境正常。

### 1.2 iOS 平台目录（已生成）

本工程的 `ios/` 目录已通过 `flutter create --platforms ios` 生成完毕，包含:
- `ios/Runner.xcworkspace` — Xcode 工作区
- `ios/Runner.xcodeproj` — Xcode 工程
- `ios/Runner/Info.plist` — 已配置相册/相机/网络权限
- `ios/Runner/Assets.xcassets` — App 图标和启动图

> 如需重新生成，在 CMD 中执行:
> ```cmd
> flutter_env.bat create --platforms ios --project-name wardrobe_app .
> ```
> 然后将本工程自带的 `ios/Runner/Info.plist` 覆盖回去（包含权限配置）。

### 1.3 安装依赖

```cmd
flutter_env.bat pub get
```

### 1.4 代码检查

```cmd
flutter_env.bat analyze
```

预期输出: `0 error, 0 warning`（21 条 info 为代码风格建议，不影响编译）。

### 1.5 本地验证（Web 预览）

本工程已包含 Web 平台支持，可在 Windows 上直接运行验证功能:

```cmd
REM 方式1: 启动开发服务器 (热重载)
flutter_env.bat run -d edge

REM 方式2: 构建 Web Release 后用任意 HTTP 服务器预览
flutter_env.bat build web
cd build\web
python -m http.server 8080
REM 然后浏览器打开 http://localhost:8080
```

> **注意**: Web 版本中 `image_picker` 使用文件上传对话框替代原生相册选择，`path_provider` 使用浏览器存储。
> 搭配算法、天气 API、筛选等核心功能在 Web 上完全可用。

---

## 二、构建 iOS IPA（通过 GitHub Actions 云端构建，完全免费）

由于 Windows 无法直接编译 iOS 应用，使用 **GitHub Actions** 的 macOS 云端环境构建。公共仓库完全免费，每月 2000 分钟 macOS 额度。

### 2.1 注册 GitHub 账号

1. 访问 https://github.com/signup
2. 注册一个 GitHub 账号（免费）
3. 如果已有账号，跳过此步

### 2.2 创建新仓库

1. 登录 GitHub，点击右上角 **+** → **New repository**
2. Repository name 填 `wardrobe_flutter`
3. 选择 **Public**（公共仓库免费额度充足）
4. **不要**勾选 "Add a README file" 等任何初始化选项
5. 点击 **Create repository**

### 2.3 推送代码到 GitHub

在项目目录打开 **CMD**，执行以下命令（将 `<your-username>` 替换为你的 GitHub 用户名）:

```cmd
cd wardrobe_flutter

REM 确认已有的 Git 提交
git log --oneline

REM 设置远程仓库地址（注意替换用户名）
git remote add origin https://github.com/<your-username>/wardrobe_flutter.git

REM 推送到 GitHub
git branch -M main
git push -u origin main
```

> **提示**: 推送时会要求输入 GitHub 用户名和密码。密码请使用 **Personal Access Token**（不是登录密码）:
> - GitHub → Settings → Developer settings → Personal access tokens → Generate new token
> - 勾选 `repo` 权限，生成后复制 Token 作为密码粘贴

### 2.4 自动触发构建

1. 推送完成后，GitHub 会**自动触发**构建（`.github/workflows/build_ios.yml` 已配置）
2. 进入仓库页面，点击顶部 **Actions** 标签
3. 可以看到名为 "Build iOS IPA" 的构建任务正在运行
4. 也可以手动触发: Actions → Build iOS IPA → Run workflow

### 2.5 构建过程说明

GitHub Actions 会自动完成:
- 启动 macOS 云端环境（`macos-latest`，预装 Xcode）
- 安装 Flutter SDK（stable 通道）
- 运行 `flutter pub get` 安装依赖
- 运行 `pod install` 安装 iOS 原生依赖
- 执行 `flutter build ipa --release --no-codesign` 构建 unsigned IPA
- 将 IPA 上传为构建产物 (Artifact)

> 构建时间约 **15~25 分钟**（首次较慢，后续有缓存会更快）

### 2.6 下载 IPA

1. 构建完成后（绿色 ✓ 标记），点击该次构建记录
2. 页面底部找到 **Artifacts** 区域
3. 点击 `wardrobe-app-ipa` 下载
4. 下载得到一个 ZIP，解压后即为 `wardrobe_app.ipa` 文件

---

## 三、使用 Sideloadly 签名并安装到 iPhone

Sideloadly 是一款 Windows/macOS 上的 IPA 签名安装工具，使用免费 Apple ID 即可签名（7 天有效期）。

### 3.1 安装 Sideloadly

1. 下载: https://sideloadly.io
2. 安装 Sideloadly（需要同时安装 iTunes 和 iCloud，Sideloadly 安装向导会提示）

### 3.2 签名安装步骤

1. **连接 iPhone**: 用数据线将 iPhone 连接到 Windows 电脑，在 iPhone 上点击"信任此电脑"

2. **打开 Sideloadly**:
   - Apple ID: 输入你的 Apple ID 邮箱
   - IPA: 点击 IPA 图标，选择下载的 `wardrobe_app.ipa`
   - 设备: 下拉选择你连接的 iPhone

3. **高级选项**（可选）:
   - Bundle ID: 可改为自定义值（默认会自动加后缀）
   - 如需推送通知等高级功能，需创建专用 App-Specific Password

4. **开始安装**:
   - 点击 **Start** 按钮
   - 首次使用会提示输入 Apple ID 密码
   - Sideloadly 会:
     a. 向 Apple 服务器请求开发证书
     b. 用你的证书对 IPA 重新签名
     c. 将签名后的 IPA 安装到 iPhone
   - 等待进度条完成（约 2~5 分钟）

5. **信任开发者证书** (iPhone 上操作):
   - 设置 → 通用 → VPN与设备管理
   - 找到你的 Apple ID 对应的开发者描述文件
   - 点击 → 信任

6. **打开应用**: 在桌屉找到"衣橱"图标，点击打开

### 3.3 7 天续签说明

免费 Apple ID 签名的应用有效期 7 天，过期后需要:
1. 连接 iPhone 到电脑
2. 打开 Sideloadly
3. 重复上述签名安装步骤（数据不会丢失）

### 3.4 付费 Apple Developer 账号（可选，1 年有效期）

如果有 Apple Developer Program 会员 ($99/年):
- 在 Sideloadly 中选择 Developer 模式
- 签名有效期 1 年
- 不需要频繁续签

---

## 四、项目结构

```
wardrobe_flutter/
├── lib/
│   ├── main.dart                      # 应用入口，Provider 注入
│   ├── models/
│   │   ├── enums.dart                 # 全部枚举 (色系/风格/类别/季节/场景/厚度/频率/满意度/风力)
│   │   ├── clothing_item.dart         # 衣物数据模型 (JSON 序列化)
│   │   ├── weather_info.dart          # 天气模型 + WMO 天气码映射
│   │   ├── outfit_recommendation.dart # 搭配方案模型 + 筛选条件
│   │   └── daily_checkin.dart         # 打卡记录模型
│   ├── services/
│   │   ├── wardrobe_store.dart        # 衣橱数据管理 (ChangeNotifier, JSON 持久化)
│   │   ├── checkin_store.dart         # 打卡记录管理 (ChangeNotifier, JSON 持久化)
│   │   ├── image_store.dart           # 图片本地存储 (单例, JPEG 压缩)
│   │   ├── weather_service.dart       # Open-Meteo API (免费, 无需 Key)
│   │   └── outfit_matcher.dart        # 智能搭配算法引擎
│   ├── screens/
│   │   ├── home_screen.dart           # 4-Tab 主界面
│   │   ├── wardrobe_screen.dart       # 衣橱网格 + 统计 + 分类快筛
│   │   ├── add_edit_item_screen.dart  # 衣物录入/编辑 (照片+全属性表单)
│   │   ├── item_detail_screen.dart    # 衣物详情 + 搭配入口
│   │   ├── filter_screen.dart         # 多维筛选面板
│   │   ├── outfit_match_screen.dart   # 单品搭配推荐 (3~4 套方案)
│   │   ├── weather_outfit_screen.dart # 实时天气 + 3 套场景穿搭
│   │   ├── checkin_screen.dart        # 每日打卡
│   │   └── checkin_history_screen.dart # 打卡历史 + 统计
│   └── widgets/
│       ├── chip_selector.dart         # 可复用标签选择器
│       └── empty_state.dart           # 空状态占位
├── ios/Runner/Info.plist              # iOS 权限配置 (相册/相机/网络)
├── pubspec.yaml                       # Flutter 依赖配置
├── .github/workflows/build_ios.yml    # GitHub Actions iOS 构建工作流
├── codemagic.yaml                     # Codemagic 构建配置（备用）
└── README.md                          # 本文档
```

## 搭配算法说明

**兼容性评分** = 色彩(40%) + 风格(30%) + 季节(15%) + 场景(15%) + 穿着频率加成(10%)

| 维度 | 评分逻辑 |
|------|----------|
| 色彩 | 中性色百搭(0.90) > 邻近色(0.80) > 同色系(0.75) > 互补撞色(0.65) > 冷暖对比(0.55) |
| 风格 | 同风格(1.0) > 兼容风格对(0.75) > 无特别关系(0.50) > 冲突风格(0.25) |
| 季节 | 重叠季节(1.0) > 相邻季节(0.60) > 未标注(0.70) > 不重叠(0.30) |
| 天气 | 气温→厚度映射(5档)，降雨→优先防水材质，大风→确保外套可选 |

## 依赖包

| 包 | 用途 |
|----|------|
| provider | 状态管理 (ChangeNotifier) |
| image_picker | 相册/相机选择衣物照片 |
| path_provider | 获取应用沙盒目录 (存储JSON和图片) |
| http | 调用 Open-Meteo 天气 API |
| uuid | 生成衣物/打卡唯一 ID |

## 常见问题

**Q: 能否在 Windows 上直接编译 IPA？**
A: 不能。Flutter iOS 编译依赖 Xcode (仅 macOS)。Windows 用户通过 GitHub Actions 云端构建（免费）。

**Q: 免费 Apple ID 签名限制？**
A: 7天有效期，同时最多 3 个 App，每 7 天可重新签名。数据存储在本地不受影响。

**Q: 天气 API 需要付费吗？**
A: Open-Meteo 完全免费，无需注册和 API Key，直接请求即可。

**Q: 衣物照片存在哪里？**
A: 存储在 iPhone 应用沙盒的 Documents/clothing_images/ 目录，卸载 App 时自动清除，不会上传到云端。
