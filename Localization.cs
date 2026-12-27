using System;
using System.Collections.Generic;

namespace TouShangLaiAirPlay
{
    public static class L
    {
        public static bool IsEnglish => string.Equals(AppSettings.Current.Language, "en-US", StringComparison.OrdinalIgnoreCase);

        private static readonly Dictionary<string, (string Zh, string En)> Strings = new()
        {
            ["AppTitle"] = ("Learnova AirPlay — 多设备无线投屏接收端 (WNWK)", "Learnova AirPlay — Multi-Device Wireless Mirroring (WNWK)"),
            ["BrandTitle"] = ("Learnova AirPlay", "Learnova AirPlay"),
            ["Starting"] = ("启动中…", "Starting…"),
            ["RunningIp"] = ("运行中 · 局域网 IP：{0}", "Running · LAN IP: {0}"),
            ["NoLanIp"] = ("未检测到局域网 IP", "No LAN IP detected"),
            ["StartFailed"] = ("启动失败：{0}", "Start failed: {0}"),
            ["StartFailedMsg"] = ("无法启动 AirPlay 接收服务（请确认端口 5000 / 7000 未被其他程序占用）：\n\n{0}", "Failed to start AirPlay receiver (please ensure ports 5000 / 7000 are free):\n\n{0}"),
            ["NameLabel"] = ("名称：", "Name:"),
            ["Apply"] = ("应用", "Apply"),
            ["ApplyTip"] = ("应用新的 AirPlay 显示名称", "Apply new AirPlay display name"),
            ["InvalidName"] = ("请输入有效的接收名称。", "Please enter a valid receiver name."),
            ["ApplyNameFailed"] = ("重新应用名称失败：{0}", "Failed to apply name: {0}"),
            ["Firewall"] = ("🛡 防火墙", "🛡 Firewall"),
            ["FirewallTip"] = ("一键放行 Windows 防火墙并将网络设为专用", "Allow through Windows Firewall & set network to Private"),
            ["FirewallDone"] = ("已完成 Windows 防火墙放行并将当前网络设为专用！\n请确认电脑与 iPhone/iPad 连接至同一个 Wi-Fi 局域网。", "Windows Firewall rules added & network set to Private!\nMake sure your PC and iPhone/iPad are on the same Wi-Fi."),
            ["FirewallDoneTitle"] = ("防火墙配置完成", "Firewall Configured"),
            ["FirewallFail"] = ("未能自动应用防火墙规则（可能已取消管理员授权）：\n{0}", "Could not apply firewall rules (admin prompt may have been cancelled):\n{0}"),
            ["Log"] = ("📄 日志", "📄 Logs"),
            ["LogTip"] = ("打开连接日志文件（排障用）", "Open connection log file"),
            ["AutoView"] = ("✨ 自动", "✨ Auto"),
            ["AutoViewTip"] = ("按连接台数自动排版：1台全屏、2台左右分屏、3~4台四分屏", "Auto layout: 1 full, 2 side-by-side, 3-4 quad"),
            ["QuadView"] = ("⊞ 四格", "⊞ Quad"),
            ["SlotTip"] = ("最大化设备 {0}", "Maximize Device {0}"),
            ["Stretch"] = ("↔ 拉伸", "↔ Stretch"),
            ["Stretched"] = ("↔ 已拉伸", "↔ Stretched"),
            ["StretchTip"] = ("切换“保持原比例”或“拉伸填满整个画面”", "Toggle aspect ratio vs stretch fill"),
            ["Fullscreen"] = ("⛶ 全屏", "⛶ Fullscreen"),
            ["ExitFullscreen"] = ("❐ 退出全屏", "❐ Exit Fullscreen"),
            ["FullscreenTip"] = ("切换纯投屏全屏模式（隐藏工具栏，按 Esc 或 F11 退出）", "Toggle fullscreen mode (Esc or F11 to exit)"),
            ["ExitFullscreenTip"] = ("退出全屏 (Esc / F11)", "Exit Fullscreen (Esc / F11)"),
            ["ThemeTip"] = ("切换主题色", "Switch theme color"),
            ["LangBtn"] = ("EN", "中文"),
            ["LangTip"] = ("切换语言 (简体中文 / English)", "Switch language (Chinese / English)"),
            ["ConnectedCount"] = ("已连接：{0} / 4", "Connected: {0} / 4"),
            ["FooterBrand"] = ("Powered by Learnova · WNWK", "Powered by Learnova · WNWK"),
            ["FooterCredit"] = ("基于开源项目二次定制 · 保留原作者署名", "Customized from open-source project · Original attribution retained"),

            // Slot
            ["WaitingDevice"] = ("等待设备 {0} 连接", "Waiting for Device {0}"),
            ["IdleHint"] = ("在 iPhone / iPad 控制中心打开「屏幕镜像」", "Open Screen Mirroring in iPhone / iPad Control Center"),
            ["DeviceN"] = ("设备 {0}", "Device {0}"),
            ["NotConnected"] = ("未连接", "Disconnected"),
            ["Connecting"] = ("连接中…", "Connecting…"),
            ["ConnectedWaiting"] = ("{0} 已连接，等待画面…", "{0} connected, waiting for video…"),
            ["MuteTip"] = ("开启或静音此设备的声音", "Mute / unmute this device"),
            ["MutedTip"] = ("已静音（点此恢复声音）", "Muted (click to unmute)"),
            ["Rotate"] = ("⟳ 旋转", "⟳ Rotate"),
            ["RotateTip"] = ("画面方向不对时，点此顺时针旋转 90°（自动记住）", "Rotate 90° clockwise (remembered per device)"),
            ["Maximize"] = ("⛶ 最大化", "⛶ Maximize"),
            ["BackQuad"] = ("⊞ 四分屏", "⊞ Quad"),
            ["MaximizeTip"] = ("最大化此设备画面（或双击画面）", "Maximize this slot (or double-click)"),
            ["BackQuadTip"] = ("返回四分屏视图（或双击画面）", "Return to quad view (or double-click)"),
            ["DisconnectTip"] = ("断开此设备连接", "Disconnect this device"),
            ["MenuMaximize"] = ("⛶ 最大化此画面", "⛶ Maximize Slot"),
            ["MenuBackQuad"] = ("⊞ 返回四分屏", "⊞ Back to Quad"),
            ["MenuRotate"] = ("⟳ 顺时针旋转 90°", "⟳ Rotate 90° CW"),
            ["MenuRotateCur"] = ("⟳ 顺时针旋转 90°（当前 {0}°）", "⟳ Rotate 90° CW ({0}°)"),
            ["MenuRotateReset"] = ("↺ 重置旋转", "↺ Reset Rotation"),
            ["MenuStretch"] = ("↔ 拉伸填满画面", "↔ Stretch to Fill"),
            ["MenuMute"] = ("🔇 静音此设备", "🔇 Mute Device"),
            ["MenuFullscreen"] = ("⛶ 全屏 (F11)", "⛶ Fullscreen (F11)"),
            ["MenuExitFullscreen"] = ("❐ 退出全屏 (Esc)", "❐ Exit Fullscreen (Esc)"),
            ["MenuDisconnect"] = ("✕ 断开此设备", "✕ Disconnect"),

            // Recording
            ["RecTab"] = ("录屏", "Rec"),
            ["RecExpandTip"] = ("展开录屏工具（支持全窗口、指定设备、框选区域与声音录制）", "Expand screen recorder (window, device, region & audio)"),
            ["RecRunningTip"] = ("录屏中 ({0}) — 点此展开停止录屏", "Recording ({0}) — click to stop"),
            ["RecCollapse"] = ("◀ 收起", "◀ Hide"),
            ["RecRange"] = ("录屏范围", "Capture Area"),
            ["RecApp"] = ("🖥 全窗口", "🖥 Window"),
            ["RecSlot"] = ("📱 指定设备", "📱 Device"),
            ["RecRegion"] = ("✂️ 框选区域", "✂️ Region"),
            ["RecAudioOn"] = ("🔊 含声音", "🔊 Audio On"),
            ["RecAudioOff"] = ("🔇 无声音", "🔇 Muted"),
            ["RecStart"] = ("⏺ 开始录屏", "⏺ Record"),
            ["RecStop"] = ("⏹ 停止录屏", "⏹ Stop"),
            ["RecFolder"] = ("📂 录屏文件", "📂 Folder"),
            ["RecSlotHidden"] = ("设备 {0} 当前未显示在画面上，请先切换到该设备或改选「全窗口 / 框选区域」。", "Device {0} is not visible. Switch to it or choose Window / Region."),
            ["RecTitle"] = ("Learnova AirPlay 录屏", "Learnova AirPlay Recorder"),
            ["RecFailed"] = ("无法启动录屏：{0}", "Failed to start recording: {0}"),
            ["RecSaved"] = ("录屏已完成并保存！（共 {0} 帧，{1:F0} KB）\n\n文件位置：\n{2}\n\n要立即打开文件夹查看吗？", "Recording saved! ({0} frames, {1:F0} KB)\n\nPath:\n{2}\n\nOpen folder now?"),
            ["RecSavedTitle"] = ("录屏完成", "Recording Saved"),
            ["RecSaveErr"] = ("录屏保存异常（大小：{0} bytes，已采集 {1} 帧）：\n{2}", "Recording error (size: {0} bytes, {1} frames):\n{2}"),
            ["RecSaveErrTitle"] = ("录屏失败", "Recording Failed"),

            // Drawing
            ["DrawTab"] = ("画笔", "Draw"),
            ["DrawExpandTip"] = ("展开画笔标注工具", "Expand annotation tools"),
            ["DrawCollapse"] = ("收起 ▶", "Hide ▶"),
            ["DrawPointer"] = ("👆 光标", "👆 Cursor"),
            ["DrawPen"] = ("✏️ 画笔", "✏️ Pen"),
            ["DrawHighlighter"] = ("🖍 荧光", "🖍 Marker"),
            ["DrawEraser"] = ("🧹 橡皮", "🧹 Eraser"),
            ["DrawUndo"] = ("↩ 撤销", "↩ Undo"),
            ["DrawClear"] = ("🗑 清空", "🗑 Clear"),
        };

        public static string T(string key, params object[] args)
        {
            if (Strings.TryGetValue(key, out var pair))
            {
                string raw = IsEnglish ? pair.En : pair.Zh;
                return args.Length > 0 ? string.Format(raw, args) : raw;
            }
            return key;
        }
    }
}
