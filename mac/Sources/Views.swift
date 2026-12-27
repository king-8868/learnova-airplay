import SwiftUI

private final class Hover: ObservableObject { @Published var on = false }

enum Pill {
    case normal, accent, soft, overlay
}

private struct PillBody: View {
    let label: ButtonStyleConfiguration.Label
    let pressed: Bool
    let pill: Pill, theme: AppTheme, h: CGFloat, v: CGFloat, fill: Bool
    @StateObject private var hover = Hover()
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        let bg: Color = {
            switch pill {
            case .accent: return Color(theme.accent).opacity(pressed ? 0.85 : hover.on ? 0.92 : 1.0)
            case .soft: return Color(theme.softBg).opacity(pressed ? 0.85 : 1.0)
            case .overlay: return Color(theme.bgSurface, 0.92)
            case .normal: return Color(hover.on ? theme.btnHover : theme.btnBg)
            }
        }()
        let border: Color = {
            switch pill {
            case .accent: return Color(theme.accentBorder)
            case .soft: return Color(theme.softBorder)
            case .overlay, .normal: return Color(hover.on ? theme.accent : theme.btnBorder)
            }
        }()
        label
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, h).padding(.vertical, v)
            .frame(maxWidth: fill ? .infinity : nil)
            .background(RoundedRectangle(cornerRadius: 10).fill(bg))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(border, lineWidth: 1.2))
            .contentShape(RoundedRectangle(cornerRadius: 10))
            .opacity(enabled ? 1 : 0.5)
            .onHover { hover.on = $0 && enabled }
    }
}

private struct PillStyle: ButtonStyle {
    var pill: Pill, theme: AppTheme, h: CGFloat, v: CGFloat, fill: Bool
    func makeBody(configuration c: Configuration) -> some View {
        PillBody(label: c.label, pressed: c.isPressed, pill: pill, theme: theme, h: h, v: v, fill: fill)
    }
}

private struct PillButton: View {
    var title: String
    var pill = Pill.normal
    var theme: AppTheme
    var size: CGFloat = 12
    var h: CGFloat = 10
    var v: CGFloat = 4.5
    var fill = false
    var fg: Color?
    var help = ""
    var action: () -> Void

    var body: some View {
        let defaultFg: Color = {
            switch pill {
            case .accent: return .white
            case .soft: return Color(theme.softText)
            case .normal, .overlay: return Color(theme.textPrimary)
            }
        }()
        Button(action: action) {
            Text(title).font(.system(size: size, weight: .semibold)).foregroundColor(fg ?? defaultFg)
        }
        .buttonStyle(PillStyle(pill: pill, theme: theme, h: h, v: v, fill: fill))
        .help(help)
    }
}

private struct Flow: Layout {
    var spacing: CGFloat = 5

    private func rows(_ subs: Subviews, _ width: CGFloat) -> [(items: [(Int, CGSize)], width: CGFloat, height: CGFloat)] {
        var out: [(items: [(Int, CGSize)], width: CGFloat, height: CGFloat)] = []
        for i in subs.indices {
            let s = subs[i].sizeThatFits(.unspecified)
            if var r = out.last, r.width + spacing + s.width <= width {
                r.items.append((i, s))
                r.width += spacing + s.width
                r.height = max(r.height, s.height)
                out[out.count - 1] = r
            } else {
                out.append(([(i, s)], s.width, s.height))
            }
        }
        return out
    }

    func sizeThatFits(proposal p: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let r = rows(subviews, p.width ?? .infinity)
        return CGSize(width: p.width ?? r.map(\.width).max() ?? 0, height: r.map(\.height).reduce(0, +) + spacing * CGFloat(max(0, r.count - 1)))
    }

    func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = b.minY
        for r in rows(subviews, b.width) {
            var x = b.maxX - r.width
            for (i, s) in r.items {
                subviews[i].place(at: CGPoint(x: x, y: y + (r.height - s.height) / 2), proposal: .unspecified)
                x += s.width + spacing
            }
            y += r.height + spacing
        }
    }
}

// MARK: - Root

struct RootView: View {
    @ObservedObject var m: AppModel

    var body: some View {
        VStack(spacing: 0) {
            if !m.fullscreen { TopBar(m: m) }
            ZStack {
                Stage(m: m).padding(m.fullscreen ? 0 : 12)
                Canvas(view: m.canvas).allowsHitTesting(m.tool != .pointer)
                HStack(spacing: 0) {
                    RecordPanel(m: m)
                    Spacer(minLength: 0)
                    DrawPanel(m: m)
                }
                if m.fullscreen { ExitFullscreenButton(m: m) { m.toggleFullscreen() } }
            }
            if !m.fullscreen { Footer(m: m) }
        }
        .background(m.fullscreen ? Color.black : Color(m.theme.bgPrimary))
        .ignoresSafeArea()
    }

    private struct Canvas: NSViewRepresentable {
        let view: AnnotationView
        func makeNSView(context: Context) -> AnnotationView { view }
        func updateNSView(_ v: AnnotationView, context: Context) {}
    }
}

private struct ExitFullscreenButton: View {
    @ObservedObject var m: AppModel
    let action: () -> Void
    @StateObject private var hover = Hover()
    var body: some View {
        Button(action: action) {
            Text(m.t("❐ 退出全屏", "❐ Exit Fullscreen")).font(.system(size: 12.5, weight: .semibold)).foregroundColor(.white)
                .padding(.horizontal, 12).padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(0x0F172A, 0.72)))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color(0xFFFFFF, 0.44)))
        }
        .buttonStyle(.plain)
        .opacity(hover.on ? 0.95 : 0.45)
        .onHover { hover.on = $0 }
        .help(m.t("退出全屏 (Esc)", "Exit Fullscreen (Esc)"))
        .padding(14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
    }
}

// MARK: - Top bar and footer

private struct TopBar: View {
    @ObservedObject var m: AppModel

    var body: some View {
        let th = m.theme
        HStack(spacing: 14) {
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 9).fill(Color(th.accent)).frame(width: 34, height: 34)
                    .overlay(Text("L").font(.system(size: 19, weight: .bold)).foregroundColor(.white))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text("Learnova AirPlay").font(.system(size: 15.5, weight: .bold)).foregroundColor(Color(th.textPrimary))
                        Text("WNWK").font(.system(size: 10, weight: .bold)).foregroundColor(Color(th.softText))
                            .padding(.horizontal, 6).padding(.vertical, 1)
                            .background(RoundedRectangle(cornerRadius: 6).fill(Color(th.softBg)))
                            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color(th.softBorder)))
                    }
                    HStack(spacing: 5) {
                        Circle().fill(m.serviceOK ? Color(0x22C55E) : Color(0xEF4444)).frame(width: 8, height: 8)
                        Text(m.networkText).font(.system(size: 11)).foregroundColor(Color(th.textMuted))
                    }
                }
                .fixedSize()
            }
            Flow {
                HStack(spacing: 0) {
                    Text(m.t("名称：", "Name:")).font(.system(size: 11.5)).foregroundColor(Color(th.textMuted))
                    TextField("", text: $m.nameField)
                        .textFieldStyle(.plain)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(Color(th.textPrimary))
                        .frame(width: 120)
                        .onSubmit { m.applyName() }
                }
                .padding(.horizontal, 9).padding(.vertical, 4.5)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color(th.btnBg)))
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color(th.btnBorder), lineWidth: 1.2))

                PillButton(title: m.t("应用", "Apply"), pill: .soft, theme: th) { m.applyName() }
                PillButton(title: m.t("🛡 防火墙", "🛡 Firewall"), pill: .normal, theme: th) { m.openFirewall() }
                PillButton(title: m.t("📄 日志", "📄 Logs"), pill: .normal, theme: th) { m.openLog() }
                PillButton(title: m.t("✨ 自动", "✨ Auto"), pill: m.layout == .auto ? .accent : .normal, theme: th) { m.layout = .auto }
                PillButton(title: m.t("⊞ 四格", "⊞ Quad"), pill: m.layout == .quad ? .accent : .normal, theme: th) { m.layout = .quad }
                HStack(spacing: 3) {
                    ForEach(m.slots) { SlotPick(m: m, s: $0) }
                }
                PillButton(title: m.stretch ? m.t("↔ 已拉伸", "↔ Stretched") : m.t("↔ 拉伸", "↔ Stretch"),
                           pill: m.stretch ? .accent : .normal, theme: th) { m.toggleStretch() }
                PillButton(title: m.t("⛶ 全屏", "⛶ Fullscreen"), pill: .soft, theme: th) { m.toggleFullscreen() }
                PillButton(title: "🎨 \(m.isEnglish ? th.nameEn : th.nameZh)", pill: .normal, theme: th) { m.nextTheme() }
                PillButton(title: m.isEnglish ? "中文" : "EN", pill: .soft, theme: th) { m.toggleLang() }
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 9)
        .background(Color(th.bgSurface))
        .overlay(Rectangle().fill(Color(th.borderSoft)).frame(height: 1.5), alignment: .bottom)
    }

    private struct SlotPick: View {
        @ObservedObject var m: AppModel
        @ObservedObject var s: SlotModel
        var body: some View {
            let on = m.layout == .single(s.id)
            PillButton(title: "\(s.connected ? "●" : "○") \(s.id + 1)", pill: on ? .accent : .normal, theme: m.theme, h: 8,
                       fg: on ? .white : (s.connected ? Color(0x16A34A) : Color(m.theme.textMuted))) { m.layout = .single(s.id) }
        }
    }
}

private struct Footer: View {
    @ObservedObject var m: AppModel
    var body: some View {
        let th = m.theme
        HStack(spacing: 16) {
            Text("Powered by Learnova · WNWK")
                .font(.system(size: 12.5, weight: .bold))
                .foregroundColor(Color(th.accent))
                .fixedSize()
            Text(m.t("多设备无线投屏接收端 · 支持最多 4 台 iOS 设备", "Multi-Device Wireless Mirroring · Up to 4 iOS Devices"))
                .font(.system(size: 11.5)).foregroundColor(Color(th.textMuted)).lineLimit(1)
            Spacer(minLength: 0)
            Text(m.t("已连接：\(m.connectedCount) / 4", "Connected: \(m.connectedCount) / 4"))
                .font(.system(size: 11.5, weight: .bold)).foregroundColor(Color(th.softText))
                .fixedSize()
                .padding(.horizontal, 10).padding(.vertical, 3)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color(th.softBg)))
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color(th.softBorder)))
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
        .background(Color(th.bgSurface))
        .overlay(Rectangle().fill(Color(th.borderSoft)).frame(height: 1.5), alignment: .top)
    }
}

// MARK: - Projection stage

private struct Stage: View {
    @ObservedObject var m: AppModel
    var body: some View {
        GeometryReader { g in
            ForEach(m.slots) { s in
                let r = m.slotRects[s.id]
                let u = r ?? CGRect(x: 0, y: 0, width: 1, height: 1)
                SlotView(m: m, s: s)
                    .padding(m.fullscreen ? 0 : 6)
                    .frame(width: u.width * g.size.width, height: u.height * g.size.height)
                    .offset(x: u.minX * g.size.width, y: u.minY * g.size.height)
                    .opacity(r == nil ? 0 : 1)
                    .allowsHitTesting(r != nil)
            }
        }
    }
}

private struct SlotView: View {
    @ObservedObject var m: AppModel
    @ObservedObject var s: SlotModel

    private struct Video: NSViewRepresentable {
        let view: VideoView
        func makeNSView(context: Context) -> VideoView { view }
        func updateNSView(_ v: VideoView, context: Context) {}
    }

    var body: some View {
        let th = m.theme
        let radius: CGFloat = m.fullscreen ? 0 : 14
        ZStack(alignment: .top) {
            (m.fullscreen ? Color.black : s.hasVideo ? Color(0x121620) : Color(th.bgCard))
            if !s.hasVideo { idle }
            Video(view: s.view)
            if !m.fullscreen { bar }
        }
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .overlay(RoundedRectangle(cornerRadius: radius)
            .strokeBorder(s.connected ? Color(th.accent) : Color(th.borderSoft), lineWidth: m.fullscreen ? 0 : 1.8))
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { m.toggleMaximize(s.id) }
        .contextMenu { menu }
    }

    private var idle: some View {
        let th = m.theme
        return VStack(spacing: 6) {
            Text("\(s.id + 1)").font(.system(size: 24, weight: .bold)).foregroundColor(Color(th.softText))
                .frame(width: 60, height: 60)
                .background(Circle().fill(Color(th.softBg)))
                .overlay(Circle().strokeBorder(Color(th.softBorder), lineWidth: 2))
                .padding(.bottom, 6)
            Text(s.connected ? "\(s.name)：\(s.status)" : m.t("等待设备 \(s.id + 1) 连接", "Waiting for Device \(s.id + 1)"))
                .font(.system(size: 16, weight: .bold)).foregroundColor(m.fullscreen ? Color(0xE2E8F0) : Color(th.textPrimary))
            if !s.connected {
                Text(m.t("在 iPhone / iPad 控制中心打开「屏幕镜像」，选择「\(m.nameField)」",
                         "Open Screen Mirroring on iPhone / iPad and select \"\(m.nameField)\""))
                    .font(.system(size: 12.5)).foregroundColor(Color(th.textMuted))
            }
        }
        .multilineTextAlignment(.center)
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var bar: some View {
        let th = m.theme
        return HStack(spacing: 8) {
            Circle().fill(Color(s.connected ? 0x22C55E : 0x94A3B8)).frame(width: 9, height: 9)
            Text(m.t("设备 \(s.id + 1)", "Device \(s.id + 1)")).font(.system(size: 11, weight: .bold)).foregroundColor(Color(th.softText)).fixedSize()
                .padding(.horizontal, 8).padding(.vertical, 2)
                .background(RoundedRectangle(cornerRadius: 8).fill(Color(th.softBg)))
            Text(s.connected ? s.name : m.t("未连接", "Disconnected")).font(.system(size: 13, weight: .bold)).foregroundColor(Color(th.textPrimary))
            if s.hasVideo { Text(s.status).font(.system(size: 11).monospacedDigit()).foregroundColor(Color(th.textMuted)) }
            Spacer(minLength: 4)
            HStack(spacing: 5) {
                button(s.muted ? "🔇" : "🔊") { m.toggleMute(s) }
                button(s.rotation == 0 ? m.t("⟳ 旋转", "⟳ Rotate") : "⟳ \(s.rotation)°") { m.rotate(s, to: s.rotation + 90) }
                button(m.layout == .single(s.id) ? m.t("⊞ 返回", "⊞ Back") : m.t("⛶ 最大化", "⛶ Max")) { m.toggleMaximize(s.id) }
                if s.connected { button("✕") { m.disconnect(s) } }
            }
        }
        .lineLimit(1)
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(Color(th.bgSurface, 0.90))
        .overlay(Rectangle().fill(Color(th.borderSoft)).frame(height: 1), alignment: .bottom)
    }

    private func button(_ t: String, _ a: @escaping () -> Void) -> some View {
        PillButton(title: t, pill: .overlay, theme: m.theme, size: 11, h: 8, v: 3, action: a)
    }

    @ViewBuilder private var menu: some View {
        Button(m.layout == .single(s.id) ? m.t("返回自动排版", "Back to Auto Layout") : m.t("最大化此画面", "Maximize Slot")) { m.toggleMaximize(s.id) }
        Button(s.rotation == 0 ? m.t("顺时针旋转 90°", "Rotate 90° CW") : m.t("顺时针旋转 90°（当前 \(s.rotation)°）", "Rotate 90° CW (\(s.rotation)°)")) { m.rotate(s, to: s.rotation + 90) }
        Button(m.t("重置旋转", "Reset Rotation")) { m.rotate(s, to: 0) }.disabled(s.rotation == 0)
        Toggle(m.t("拉伸填满画面", "Stretch to Fill"), isOn: Binding(get: { m.stretch }, set: { _ in m.toggleStretch() }))
        Toggle(m.t("静音此设备", "Mute Device"), isOn: Binding(get: { s.muted }, set: { _ in m.toggleMute(s) }))
        Divider()
        Button(m.fullscreen ? m.t("退出全屏 (Esc)", "Exit Fullscreen (Esc)") : m.t("全屏", "Fullscreen")) { m.toggleFullscreen() }
        Button(m.t("断开此设备", "Disconnect")) { m.disconnect(s) }.disabled(!s.connected)
    }
}

// MARK: - Side panels

private struct SideShape: Shape {
    var r: CGFloat, left: Bool
    func path(in b: CGRect) -> Path {
        let ext = left ? CGRect(x: b.minX - r, y: b.minY, width: b.width + r, height: b.height) : CGRect(x: b.minX, y: b.minY, width: b.width + r, height: b.height)
        return Path(roundedRect: ext, cornerRadius: r)
    }
}

private struct Handle: View {
    let left: Bool, arrow: String, icon: String, label: String, theme: AppTheme
    let action: () -> Void
    @StateObject private var hover = Hover()
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(arrow).font(.system(size: 10)).foregroundColor(Color(theme.accent))
                Text(icon).font(.system(size: 16)).foregroundColor(Color(0xEF4444))
                Text(label).font(.system(size: 10.5, weight: .bold)).foregroundColor(Color(theme.textPrimary))
            }
            .padding(.horizontal, 7.5).padding(.vertical, 14)
            .background(SideShape(r: 14, left: left).fill(Color(theme.bgSurface, 0.94)))
            .overlay(SideShape(r: 14, left: left).stroke(Color(theme.borderSoft), lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(hover.on ? 1 : 0.8)
        .onHover { hover.on = $0 }
        .clipped()
    }
}

private extension View {
    func sidePanel(left: Bool, theme: AppTheme) -> some View {
        padding(10)
            .background(SideShape(r: 16, left: left).fill(Color(theme.bgSurface, 0.96)).shadow(color: Color(0x000000, 0.22), radius: 7, y: 2))
            .overlay(SideShape(r: 16, left: left).stroke(Color(theme.borderSoft), lineWidth: 1.5))
    }
}

private struct RecordPanel: View {
    @ObservedObject var m: AppModel
    var body: some View {
        let th = m.theme
        if !m.recOpen {
            Handle(left: true, arrow: "▶", icon: m.recording ? "🔴" : "⏺", label: m.recording ? m.recTime : m.t("录屏", "Rec"), theme: th) { m.recOpen = true }
        } else {
            VStack(spacing: 5) {
                PillButton(title: m.t("◀ 收起", "◀ Hide"), theme: th, size: 11, h: 4, v: 3, fill: true) { m.recOpen = false }
                Text(m.t("录屏范围", "Capture Area")).font(.system(size: 10.5, weight: .bold)).foregroundColor(Color(th.textMuted)).frame(maxWidth: .infinity, alignment: .leading)
                Group {
                    target(m.t("🖥 全窗口", "🖥 Window"), .app)
                    target(m.t("📱 指定设备", "📱 Device"), .slot)
                    target(m.t("✂️ 框选区域", "✂️ Region"), .region)
                    if m.recTarget == .slot {
                        ForEach([0, 2], id: \.self) { r in
                            HStack(spacing: 3) {
                                ForEach(r..<r + 2, id: \.self) { i in
                                    PillButton(title: m.t("设备\(i + 1)", "Dev \(i + 1)"), pill: m.recSlot == i ? .accent : .normal, theme: th, size: 10.5, h: 2, v: 3, fill: true) { m.recSlot = i }
                                }
                            }
                        }
                    }
                    PillButton(title: m.recAudio ? m.t("🔊 含声音", "🔊 Audio") : m.t("🔇 无声音", "🔇 Muted"), pill: m.recAudio ? .soft : .normal, theme: th, size: 11, h: 5, fill: true) { m.recAudio.toggle() }
                }
                .disabled(m.recording)
                Divider().padding(.vertical, 2)
                if m.recording { Text("🔴 \(m.recTime)").font(.system(size: 13, weight: .bold).monospacedDigit()).foregroundColor(Color(0xEF4444)) }
                PillButton(title: m.recording ? m.t("⏹ 停止录屏", "⏹ Stop") : m.t("⏺ 开始录屏", "⏺ Record"), pill: .accent, theme: th, size: 11.5, h: 5, v: 7, fill: true) { m.toggleRecording() }
                PillButton(title: m.t("📂 录屏文件", "📂 Folder"), pill: .normal, theme: th, size: 11, h: 5, fill: true) { m.openRecordings() }
            }
            .frame(width: 100)
            .sidePanel(left: true, theme: th)
        }
    }

    private func target(_ t: String, _ v: RecordTarget) -> some View {
        PillButton(title: t, pill: m.recTarget == v ? .accent : .normal, theme: m.theme, size: 11, h: 5, v: 5, fill: true) { m.pickTarget(v) }
    }
}

private struct DrawPanel: View {
    @ObservedObject var m: AppModel
    private static let colors: [UInt32] = [0xEF4444, 0xF97316, 0xFACC15, 0x10B981, 0x2563EB, 0xFFFFFF]

    var body: some View {
        let th = m.theme
        if !m.drawOpen {
            Handle(left: false, arrow: "◀", icon: "✏️", label: m.t("画笔", "Draw"), theme: th) { m.openDrawing() }
        } else {
            VStack(spacing: 5) {
                PillButton(title: m.t("收起 ▶", "Hide ▶"), theme: th, size: 11, h: 4, v: 3, fill: true) { m.closeDrawing() }
                tool(m.t("👆 光标", "👆 Cursor"), .pointer)
                tool(m.t("✏️ 画笔", "✏️ Pen"), .pen)
                tool(m.t("🖍 荧光", "🖍 Marker"), .highlighter)
                tool(m.t("🧹 橡皮", "🧹 Eraser"), .eraser)
                Divider().padding(.vertical, 2)
                ForEach([0, 2, 4], id: \.self) { r in
                    HStack(spacing: 4) {
                        ForEach(r..<r + 2, id: \.self) { i in swatch(Self.colors[i]) }
                    }
                }
                HStack(spacing: 2) {
                    ForEach([CGFloat(3), 6, 12], id: \.self) { t in
                        let on = m.thickness == t
                        Button { m.pick(thickness: t) } label: {
                            Circle().fill(on ? Color.white : Color(th.textPrimary)).frame(width: 4 + t * 0.75, height: 4 + t * 0.75).frame(width: 15, height: 15)
                        }
                        .buttonStyle(PillStyle(pill: on ? .accent : .normal, theme: th, h: 0, v: 4, fill: true))
                    }
                }
                Divider().padding(.vertical, 2)
                PillButton(title: m.t("↩ 撤销", "↩ Undo"), pill: .normal, theme: th, size: 11, h: 4, fill: true) { m.canvas.undo() }
                PillButton(title: m.t("🗑 清空", "🗑 Clear"), pill: .soft, theme: th, size: 11, h: 4, fill: true) { m.canvas.clear() }
            }
            .frame(width: 72)
            .sidePanel(left: false, theme: th)
        }
    }

    private func tool(_ t: String, _ v: DrawTool) -> some View {
        PillButton(title: t, pill: m.tool == v ? .accent : .normal, theme: m.theme, size: 11, h: 4, v: 5, fill: true) { m.tool = v }
    }

    private func swatch(_ c: UInt32) -> some View {
        Button { m.pick(color: c) } label: {
            Circle().fill(Color(c)).overlay(Circle().strokeBorder(Color(0x94A3B8), lineWidth: c == 0xFFFFFF ? 1 : 0)).padding(2)
                .overlay(Circle().strokeBorder(Color(m.theme.textPrimary), lineWidth: m.color == c ? 2 : 0))
                .frame(width: 24, height: 24)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}
