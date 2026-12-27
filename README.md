# Learnova AirPlay (WNWK)

多设备 iOS AirPlay 无线投屏接收端（Windows 10 / 11，最多支持 4 台设备同时投屏）。  
Multi-Device iOS AirPlay Wireless Mirroring Receiver for Windows 10 / 11 (up to 4 iOS devices simultaneously).

---

## 简体中文使用说明

### 1. 下载与运行
前往右侧 **[Releases](https://github.com/king-8868/learnova-airplay/releases)** 页面下载 `LearnovaAirPlay.exe`，**双击即可直接运行**（独立单文件，无需安装 .NET 运行库）。

### 2. 主要功能
- **多设备投屏**：支持最多 4 台 iPhone / iPad 同时无线投屏，支持自动排版、四分屏、单画面最大化与全屏。
- **双语切换**：默认简体中文，右上角点击 `EN` / `中文` 一键切换。
- **多主题色**：右上角点击 `🎨` 一键切换 5 套主题色（科技蓝 / 极简深色 / 紫罗兰 / 翠绿 / 暖橙）。
- **画笔标注 & 录屏**：右侧可展开画笔/荧光笔标注，左侧可展开 MP4 录屏（支持含声音录制）。

### 3. 苹果设备搜不到 / 连不上怎么办？
Windows 防火墙或“公用网络”设置可能会拦截局域网投屏，解决方法（二选一）：
- **方法 A（推荐）**：在软件右上角直接点击 **`🛡 防火墙`** 按钮，弹出管理员权限窗口点“是”即可一键放行。
- **方法 B**：从 Releases 下载 **`Fix_LearnovaAirPlay.bat`**，双击运行并允许管理员权限，完成后重启 `LearnovaAirPlay.exe`。
- 同时请确认电脑与 iPhone / iPad 连接在**同一个 Wi-Fi 局域网**，且未开启 VPN/代理的 TUN 模式。

---

## English Guide

### 1. Download & Run
Download `LearnovaAirPlay.exe` from the **[Releases](https://github.com/king-8868/learnova-airplay/releases)** page and **double-click to run** (standalone single-file executable, no .NET runtime installation required).

### 2. Key Features
- **Multi-Device Mirroring**: Mirror up to 4 iPhone / iPad screens simultaneously with Auto, Quad, Single, and Fullscreen modes.
- **Bilingual UI**: Switch between Simplified Chinese and English anytime via the top-right `EN` / `中文` button.
- **Theme Switcher**: Cycle through 5 built-in themes (Tech Blue, Dark, Violet, Emerald, Warm Orange) via the `🎨` button.
- **Annotation & Recording**: Built-in drawing/highlighter overlay (right tab) and MP4 screen + audio recorder (left tab).

### 3. Troubleshooting: Cannot Find or Connect from iPhone / iPad?
Windows Firewall or a **Public** Wi-Fi profile may block inbound AirPlay traffic. Fix it in one click:
- **Option A (Recommended)**: Click the **`🛡 Firewall`** button in the top bar and approve the Windows UAC prompt.
- **Option B**: Download **`Fix_LearnovaAirPlay.bat`** from Releases, double-click it, approve the UAC prompt, then restart `LearnovaAirPlay.exe`.
- Make sure your PC and iPhone/iPad are on the **same Wi-Fi network** and disable VPN TUN mode if active.
