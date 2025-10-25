# 安卓导出指南

本指南将帮助你将《我在地府打掼蛋》游戏导出为安卓APK文件。

## 前置要求

在导出安卓应用之前，你需要准备以下工具：

### 1. 安装 Android SDK

1. 下载并安装 [Android Studio](https://developer.android.com/studio)
2. 打开 Android Studio，进入 **SDK Manager**（Tools → SDK Manager）
3. 确保安装以下组件：
   - **Android SDK Platform** (API Level 34 或更高)
   - **Android SDK Build-Tools**
   - **Android SDK Command-line Tools**
   - **Android SDK Platform-Tools**
   - **NDK (Side by side)** - 用于原生代码编译

### 2. 配置 Godot 编辑器

1. 打开 Godot 编辑器
2. 进入 **编辑器 → 编辑器设置 → Export → Android**
3. 配置以下路径：
   - **Android SDK Path**: Android SDK 的安装路径
     - Windows 默认: `C:\Users\你的用户名\AppData\Local\Android\Sdk`
     - macOS 默认: `~/Library/Android/sdk`
     - Linux 默认: `~/Android/Sdk`
   - **Debug Keystore**: 用于调试签名的密钥库（Godot 会自动生成）

### 3. 下载 Godot 安卓导出模板

1. 在 Godot 编辑器中，进入 **编辑器 → 管理导出模板**
2. 点击 **下载并安装**，下载对应版本（4.5）的导出模板
3. 等待下载完成

## 导出步骤

### 方法一：使用 Godot 编辑器导出（推荐）

1. **打开项目**
   - 在 Godot 编辑器中打开项目

2. **打开导出设置**
   - 点击 **项目 → 导出**
   - 你会看到已经配置好的 "Android" 预设

3. **配置导出选项**（可选）
   - **应用名称**: 默认为 "我在地府打掼蛋"
   - **包名**: `com.guandan.underworld`
   - **版本号**: 1.0.0
   - **版本代码**: 1
   - **最低 SDK**: 21 (Android 5.0)
   - **目标 SDK**: 34 (Android 14)
   - **架构**: 默认选择 ARM64 (arm64-v8a)

4. **添加应用图标**（可选）
   - 在导出预设中，找到 **Launcher Icons** 部分
   - 可以设置自定义的应用图标：
     - **main_192x192**: 192x192 像素的图标
     - **adaptive_foreground_432x432**: 自适应图标前景（432x432）
     - **adaptive_background_432x432**: 自适应图标背景（432x432）

5. **导出 APK**
   - 点击 **导出项目**
   - 选择保存位置（默认为 `build/我在地府打掼蛋.apk`）
   - 点击 **保存**
   - 等待导出完成

### 方法二：使用命令行导出

如果你想使用命令行导出，可以运行：

```bash
# Windows
godot --headless --export-debug "Android" "build/我在地府打掼蛋.apk"

# 或者导出 Release 版本
godot --headless --export-release "Android" "build/我在地府打掼蛋.apk"
```

## 安装到安卓设备

### 通过 USB 连接

1. **启用开发者选项**
   - 在安卓设备上，进入 **设置 → 关于手机**
   - 连续点击 **版本号** 7 次，启用开发者选项

2. **启用 USB 调试**
   - 进入 **设置 → 系统 → 开发者选项**
   - 打开 **USB 调试**

3. **连接设备并安装**
   - 用 USB 线连接设备到电脑
   - 在电脑上运行：
     ```bash
     adb install build/我在地府打掼蛋.apk
     ```

### 直接安装 APK

1. 将生成的 APK 文件传输到安卓设备
2. 在设备上打开文件管理器，找到 APK 文件
3. 点击安装（可能需要允许 "未知来源" 的应用安装）

## 签名 APK（发布到应用商店）

如果你想发布到 Google Play 或其他应用商店，需要使用正式的签名密钥：

### 1. 生成发布密钥

```bash
keytool -genkey -v -keystore release.keystore -alias my_key_alias -keyalg RSA -keysize 2048 -validity 10000
```

### 2. 在 Godot 中配置

1. 打开 **项目 → 导出 → Android**
2. 找到 **Keystore** 部分
3. 设置：
   - **Release Keystore**: 你的 `release.keystore` 文件路径
   - **Release User**: 密钥别名（如 `my_key_alias`）
   - **Release Password**: 密钥库密码

### 3. 导出 Release 版本

- 在导出时选择 **导出项目**（而不是导出调试版本）
- 这将生成一个已签名的 Release APK

## 优化建议

### 减小 APK 体积

1. **只导出需要的架构**
   - 在导出设置中，只勾选 **arm64-v8a**（现代设备）
   - 如果需要支持旧设备，可以额外勾选 **armeabi-v7a**

2. **启用 AAB 格式**（Google Play）
   - 在导出设置中，将 **Export Format** 改为 **AAB (Android App Bundle)**
   - Google Play 会自动为不同设备生成优化的 APK

### 性能优化

项目已经配置为移动端优化：
- 使用 **Mobile** 渲染器
- 启用 **Canvas Items** 拉伸模式
- 分辨率设置为 1920x1080，全屏模式

### 触摸控制

游戏已经优化了触摸控制：
- 支持点击选择卡牌
- 支持长按拖动批量选择卡牌
- 按钮尺寸已针对触摸操作优化

## 常见问题

### Q: 导出时提示 "Android SDK not found"
**A**: 确保在编辑器设置中正确配置了 Android SDK 路径。

### Q: 安装 APK 时提示 "应用未安装"
**A**: 可能是签名问题或设备不兼容。尝试：
- 卸载旧版本后重新安装
- 检查设备是否支持 ARM64 架构

### Q: 游戏在手机上运行缓慢
**A**: 尝试：
- 降低游戏分辨率（在 `project.godot` 中修改 `window/size/viewport_width` 和 `height`）
- 确保使用 Mobile 渲染器

### Q: 触摸不响应
**A**: 确保：
- 项目已更新为最新版本（包含触摸支持）
- 设备触摸屏正常工作

## 测试建议

在发布前，建议在以下设备上测试：
- 不同屏幕尺寸（手机、平板）
- 不同 Android 版本（至少测试 Android 5.0 和最新版本）
- 不同性能级别的设备

## 技术支持

如果遇到问题，可以：
1. 查看 [Godot 官方文档](https://docs.godotengine.org/zh-cn/4.x/tutorials/export/exporting_for_android.html)
2. 访问 [Godot 社区论坛](https://godotengine.org/community)
3. 检查项目的 GitHub Issues

---

祝你导出顺利！享受在安卓设备上玩掼蛋的乐趣！

