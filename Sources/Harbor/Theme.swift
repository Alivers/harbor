import SwiftUI
import AppKit

// Harbor Switchboard theme: monochrome neutral greys, one signal-orange accent, and muted status colors.
// Every color token lives here; views never use literal Color or opacity values.
// Contrast verified in both light and dark appearances:
//   - Body & secondary text >= 4.6:1 against every surface (canvas, well, surface, hover, selected, controls, soft banners).
//   - Structural hairlines and rails stay calm and quiet so content, status glyphs, faults, and ports lead visually.
//   - Selection (sbSelected) is a cool neutral grey clearly distinct from fault error tint (sbBadSoft / sbBadSelected).

extension Color {
    // MARK: Neutral Surfaces
    static let sbCanvas = Color(light: 0xF5F5F4, dark: 0x0E0E0F)
    static let sbWell = Color(light: 0xEEEEEC, dark: 0x141416)
    static let sbSurface = Color(light: 0xFFFFFF, dark: 0x19191C)
    static let sbHover = Color(light: 0xEAEAE6, dark: 0x1F1F24)
    static let sbSelected = Color(light: 0xE4E6EC, dark: 0x24262D)
    static let sbControlFill = Color(light: 0x000000, lightAlpha: 0.055, dark: 0xFFFFFF, darkAlpha: 0.075)
    static let sbControlHover = Color(light: 0x000000, lightAlpha: 0.10, dark: 0xFFFFFF, darkAlpha: 0.13)

    // MARK: Structural Lines (calm hairlines, rails, and borders)
    static let sbHairline = Color(light: 0x000000, lightAlpha: 0.075, dark: 0xFFFFFF, darkAlpha: 0.075)
    static let sbDivider = Color(light: 0x000000, lightAlpha: 0.12, dark: 0xFFFFFF, darkAlpha: 0.11)
    static let sbRail = Color(light: 0x000000, lightAlpha: 0.22, dark: 0xFFFFFF, darkAlpha: 0.20)
    static let sbBorder = Color(light: 0x000000, lightAlpha: 0.16, dark: 0xFFFFFF, darkAlpha: 0.16)
    static let sbWire = Color(light: 0x000000, lightAlpha: 0.28, dark: 0xFFFFFF, darkAlpha: 0.28)

    // MARK: Text Ink (>= 4.6:1 on all surfaces including selected and controls)
    static let sbInk = Color(light: 0x18181B, dark: 0xEDEDED)
    static let sbInk2 = Color(light: 0x52525A, dark: 0xA2A2AC)

    // MARK: Signal Orange Accent (primary actions, published ports, active trace, exec prompt)
    static let sbAccent = Color(light: 0x9E3B00, dark: 0xFF885E)
    static let sbFill = Color(light: 0xC2470A, dark: 0xFF6A3D)
    static let sbOnFill = Color(light: 0xFFFFFF, dark: 0x140702)
    static let sbAccentSoft = Color(light: 0xB84600, lightAlpha: 0.08, dark: 0xFF8157, darkAlpha: 0.12)
    static let sbAccentLine = Color(light: 0xA64408, lightAlpha: 0.72, dark: 0xFF885E, darkAlpha: 0.65)

    // MARK: Muted Runtime Status Colors (live state only; fault tint never reused for selection)
    static let sbOk = Color(light: 0x166534, dark: 0x4ADE80)
    static let sbOkSoft = Color(light: 0x166534, lightAlpha: 0.08, dark: 0x4ADE80, darkAlpha: 0.11)
    static let sbOkLine = Color(light: 0x246A3E, lightAlpha: 0.60, dark: 0x41B06C, darkAlpha: 0.55)

    static let sbWarn = Color(light: 0x7C470B, dark: 0xFACC15)
    static let sbWarnSoft = Color(light: 0x854D0E, lightAlpha: 0.08, dark: 0xFACC15, darkAlpha: 0.11)
    static let sbWarnLine = Color(light: 0x805315, lightAlpha: 0.60, dark: 0xCEA91E, darkAlpha: 0.55)

    static let sbBad = Color(light: 0xB91C1C, dark: 0xF87171)
    static let sbBadSoft = Color(light: 0xB91C1C, lightAlpha: 0.08, dark: 0xF87171, darkAlpha: 0.10)
    static let sbBadSelected = Color(light: 0xB91C1C, lightAlpha: 0.13, dark: 0xF87171, darkAlpha: 0.16)
    static let sbBadLine = Color(light: 0xB42B2B, lightAlpha: 0.62, dark: 0xF87171, darkAlpha: 0.55)

    // MARK: Elevation & Scrim
    static let sbShadow = Color(light: 0x000000, lightAlpha: 0.14, dark: 0x000000, darkAlpha: 0.56)
    static let sbControlShadow = Color(light: 0x000000, lightAlpha: 0.08, dark: 0x000000, darkAlpha: 0.35)
    static let sbScrim = Color(light: 0x000000, lightAlpha: 0.24, dark: 0x000000, darkAlpha: 0.54)

    init(light: UInt32, lightAlpha: CGFloat = 1, dark: UInt32, darkAlpha: CGFloat = 1) {
        self.init(nsColor: NSColor.sbDynamic(light: light, lightAlpha: lightAlpha, dark: dark, darkAlpha: darkAlpha))
    }
}

extension NSColor {
    static func sbDynamic(light: UInt32, lightAlpha: CGFloat = 1, dark: UInt32, darkAlpha: CGFloat = 1) -> NSColor {
        NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            let hex = isDark ? dark : light
            let alpha = isDark ? darkAlpha : lightAlpha
            return NSColor(
                srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: alpha
            )
        }
    }

    static let sbInkNS = sbDynamic(light: 0x18181B, dark: 0xEDEDED)
    static let sbLogBandNS = sbDynamic(light: 0x18181B, lightAlpha: 0.03, dark: 0xFFFFFF, darkAlpha: 0.025)
    static let sbLogRuleNS = sbDynamic(light: 0x80807D, lightAlpha: 0.22, dark: 0x6E6E76, darkAlpha: 0.28)
}

// MARK: - Typography Scale (SF Pro 13 pt medium resource names, mono 11 pt metadata, one small-caps sans header)

enum SBFont {
    static let wordmark = Font.system(size: 13, weight: .semibold)
    static let deckTitle = Font.system(size: 13, weight: .semibold)
    static let name = Font.system(size: 13, weight: .medium)
    static let nameBold = Font.system(size: 13, weight: .semibold)
    static let rowName = Font.system(size: 13, weight: .medium)
    static let body = Font.system(size: 12, weight: .regular)
    static let bodyMedium = Font.system(size: 12, weight: .medium)
    static let bodySemibold = Font.system(size: 12, weight: .semibold)
    static let button = Font.system(size: 11.5, weight: .medium)
    static let buttonCompact = Font.system(size: 11, weight: .medium)
    static let mono = Font.system(size: 11.5, weight: .regular, design: .monospaced).monospacedDigit()
    static let monoMedium = Font.system(size: 11.5, weight: .medium, design: .monospaced).monospacedDigit()
    static let monoSmall = Font.system(size: 11, weight: .regular, design: .monospaced).monospacedDigit()
    static let monoSmallMedium = Font.system(size: 11, weight: .medium, design: .monospaced).monospacedDigit()
    static let secondary = Font.system(size: 11, weight: .regular)
    static let secondaryMedium = Font.system(size: 11, weight: .medium)
    static let sectionTitle = Font.system(size: 11.5, weight: .semibold).lowercaseSmallCaps()
    static let tag = Font.system(size: 11, weight: .medium, design: .monospaced)
}

/// Unified small-caps sans style for every column and section header across Switchboard.
struct SBSectionHeader: View {
    let title: String
    var color: Color = .sbInk2

    init(_ title: String, color: Color = .sbInk2) {
        self.title = title
        self.color = color
    }

    var body: some View {
        Text(title.lowercased())
            .font(SBFont.sectionTitle)
            .tracking(0.6)
            .foregroundStyle(color)
            .lineLimit(1)
            .accessibilityLabel(title)
    }
}

// MARK: - Status Glyph (Shape-Coded, Never Color Alone)

enum SBStatusKind: Equatable {
    case ok, idle, bad, warn, none
}

struct SBStatusGlyph: View {
    let status: SBStatusKind
    var size: CGFloat = 8.5
    var label: String? = nil
    var decorative: Bool = false

    private var accessibilityText: String {
        if let label { return label }
        switch status {
        case .ok: return "Running"
        case .idle: return "Stopped"
        case .bad: return "Fault"
        case .warn: return "Degraded"
        case .none: return ""
        }
    }

    var body: some View {
        Group {
            switch status {
            case .ok:
                Circle()
                    .fill(Color.sbOk)
                    .frame(width: size * 0.78, height: size * 0.78)
                    .frame(width: size, height: size)
            case .idle:
                Circle()
                    .stroke(Color.sbInk2, lineWidth: 1.5)
                    .frame(width: size * 0.72, height: size * 0.72)
                    .frame(width: size, height: size)
            case .bad:
                TriangleShape()
                    .fill(Color.sbBad)
                    .frame(width: size, height: size)
            case .warn:
                DiamondShape()
                    .fill(Color.sbWarn)
                    .frame(width: size, height: size)
            case .none:
                EmptyView()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityHidden(decorative || status == .none)
    }
}

private struct TriangleShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.1))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.maxY - rect.height * 0.12))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.maxY - rect.height * 0.12))
        p.closeSubpath()
        return p
    }
}

private struct DiamondShape: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY + rect.height * 0.08))
        p.addLine(to: CGPoint(x: rect.maxX - rect.width * 0.08, y: rect.midY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY - rect.height * 0.08))
        p.addLine(to: CGPoint(x: rect.minX + rect.width * 0.08, y: rect.midY))
        p.closeSubpath()
        return p
    }
}

// MARK: - Kind Stroke Icons (Exact 12 pt Monochrome Silhouettes)

enum SBIconKind {
    case container, network, volume, image, cluster, node, machine, builder, engine, dns, registry
}

struct SBIcon: View {
    let kind: SBIconKind
    var size: CGFloat = 12
    var color: Color = .sbInk2

    var body: some View {
        SBIconShape(kind: kind)
            .stroke(color, style: StrokeStyle(lineWidth: 1.35, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
}

private struct SBIconShape: Shape {
    let kind: SBIconKind

    func path(in rect: CGRect) -> Path {
        let sx = rect.width / 16.0
        let sy = rect.height / 16.0
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * sx, y: rect.minY + y * sy) }
        var p = Path()
        switch kind {
        case .container:
            // Isometric 3D cube
            p.move(to: pt(8, 1.8)); p.addLine(to: pt(13.4, 4.8)); p.addLine(to: pt(13.4, 11.2))
            p.addLine(to: pt(8, 14.2)); p.addLine(to: pt(2.6, 11.2)); p.addLine(to: pt(2.6, 4.8)); p.closeSubpath()
            p.move(to: pt(8, 8)); p.addLine(to: pt(8, 14.2))
            p.move(to: pt(13.4, 4.8)); p.addLine(to: pt(8, 8)); p.addLine(to: pt(2.6, 4.8))
        case .network:
            // Bus line with 3 vertical taps
            p.move(to: pt(1.5, 9.5)); p.addLine(to: pt(14.5, 9.5))
            p.move(to: pt(4, 9.5)); p.addLine(to: pt(4, 13))
            p.move(to: pt(8, 9.5)); p.addLine(to: pt(8, 13))
            p.move(to: pt(12, 9.5)); p.addLine(to: pt(12, 13))
            p.move(to: pt(8, 5.1)); p.addLine(to: pt(8, 9.5))
            p.addEllipse(in: CGRect(x: rect.minX + 6.6 * sx, y: rect.minY + 2.4 * sy, width: 2.8 * sx, height: 2.8 * sy))
        case .volume:
            // Database cylinder
            p.addEllipse(in: CGRect(x: rect.minX + 3 * sx, y: rect.minY + 2.5 * sy, width: 10 * sx, height: 4 * sy))
            p.move(to: pt(3, 4.5)); p.addLine(to: pt(3, 11.5))
            p.addCurve(to: pt(13, 11.5), control1: pt(3, 13.5), control2: pt(13, 13.5))
            p.addLine(to: pt(13, 4.5))
            p.move(to: pt(3, 8))
            p.addCurve(to: pt(13, 8), control1: pt(3, 10), control2: pt(13, 10))
        case .image:
            // Three stacked planes
            p.move(to: pt(8, 2.3)); p.addLine(to: pt(13.5, 5.2)); p.addLine(to: pt(8, 8.1)); p.addLine(to: pt(2.5, 5.2)); p.closeSubpath()
            p.move(to: pt(2.5, 8.1)); p.addLine(to: pt(8, 11)); p.addLine(to: pt(13.5, 8.1))
            p.move(to: pt(2.5, 11)); p.addLine(to: pt(8, 13.9)); p.addLine(to: pt(13.5, 11))
        case .cluster:
            // 3-node triangle mesh
            p.move(to: pt(8, 2.6)); p.addLine(to: pt(3, 12)); p.addLine(to: pt(13, 12)); p.closeSubpath()
            p.move(to: pt(8, 2.6)); p.addLine(to: pt(8, 8.6))
            p.move(to: pt(3, 12)); p.addLine(to: pt(8, 8.6)); p.addLine(to: pt(13, 12))
        case .node:
            // Hexagon with inner cross
            p.move(to: pt(8, 2)); p.addLine(to: pt(13.2, 5)); p.addLine(to: pt(13.2, 11))
            p.addLine(to: pt(8, 14)); p.addLine(to: pt(2.8, 11)); p.addLine(to: pt(2.8, 5)); p.closeSubpath()
            p.move(to: pt(8, 6.2)); p.addLine(to: pt(8, 9.8))
            p.move(to: pt(6.2, 8)); p.addLine(to: pt(9.8, 8))
        case .machine:
            // Terminal monitor
            p.addRect(CGRect(x: rect.minX + 2.2 * sx, y: rect.minY + 3.2 * sy, width: 11.6 * sx, height: 8.4 * sy))
            p.move(to: pt(5, 6.3)); p.addLine(to: pt(6.8, 7.6)); p.addLine(to: pt(5, 8.9))
            p.move(to: pt(8.4, 8.9)); p.addLine(to: pt(11, 8.9))
            p.move(to: pt(5.5, 13.6)); p.addLine(to: pt(10.5, 13.6))
        case .builder:
            // Build block with inner cross
            p.addRect(CGRect(x: rect.minX + 3 * sx, y: rect.minY + 4.5 * sy, width: 10 * sx, height: 8 * sy))
            p.move(to: pt(5.5, 4.5)); p.addLine(to: pt(5.5, 2.5)); p.addLine(to: pt(10.5, 2.5)); p.addLine(to: pt(10.5, 4.5))
            p.move(to: pt(6, 8.5)); p.addLine(to: pt(10, 8.5))
            p.move(to: pt(8, 6.5)); p.addLine(to: pt(8, 10.5))
        case .engine:
            // Silicon microchip
            p.addRect(CGRect(x: rect.minX + 5 * sx, y: rect.minY + 5 * sy, width: 6 * sx, height: 6 * sy))
            for x in [6.5, 9.5] as [CGFloat] {
                p.move(to: pt(x, 2)); p.addLine(to: pt(x, 5))
                p.move(to: pt(x, 11)); p.addLine(to: pt(x, 14))
            }
            for y in [6.5, 9.5] as [CGFloat] {
                p.move(to: pt(2, y)); p.addLine(to: pt(5, y))
                p.move(to: pt(11, y)); p.addLine(to: pt(14, y))
            }
        case .dns:
            // Globe
            p.addEllipse(in: CGRect(x: rect.minX + 2.2 * sx, y: rect.minY + 2.2 * sy, width: 11.6 * sx, height: 11.6 * sy))
            p.move(to: pt(2.4, 8)); p.addLine(to: pt(13.6, 8))
            p.addEllipse(in: CGRect(x: rect.minX + 5.4 * sx, y: rect.minY + 2.2 * sy, width: 5.2 * sx, height: 11.6 * sy))
        case .registry:
            // Key
            p.addEllipse(in: CGRect(x: rect.minX + 2.8 * sx, y: rect.minY + 6.3 * sy, width: 5 * sx, height: 5 * sy))
            p.move(to: pt(7.8, 8.8)); p.addLine(to: pt(13.8, 8.8))
            p.move(to: pt(11.4, 8.8)); p.addLine(to: pt(11.4, 11.2))
            p.move(to: pt(13.4, 8.8)); p.addLine(to: pt(13.4, 10.8))
        }
        return p
    }
}

// MARK: - D-Shaped Port Plug & Mini Sparkline

/// Flat left wall edge (`2 pt`) with rounded right cap (`999 pt`) for published ports.
struct DPlugShape: InsettableShape {
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> DPlugShape {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: insetAmount, dy: insetAmount)
        let leftR: CGFloat = min(2, r.height / 2)
        let rightR: CGFloat = r.height / 2
        return UnevenRoundedRectangle(
            topLeadingRadius: leftR,
            bottomLeadingRadius: leftR,
            bottomTrailingRadius: rightR,
            topTrailingRadius: rightR,
            style: .continuous
        ).path(in: r)
    }
}

/// Compact 32x11 CPU activity sparkline for running workloads.
struct SBSparkline: View {
    let points: [Double]
    var color: Color = .sbOk

    var body: some View {
        Canvas { ctx, size in
            guard points.count >= 2 else { return }
            let hi = max(points.max() ?? 1, 1)
            let lo = min(points.min() ?? 0, 0)
            let span = max(hi - lo, 1)
            var path = Path()
            for (idx, val) in points.enumerated() {
                let x = size.width * CGFloat(idx) / CGFloat(points.count - 1)
                let norm = (val - lo) / span
                let y = size.height - 1.5 - CGFloat(norm) * (size.height - 3)
                if idx == 0 { path.move(to: CGPoint(x: x, y: y)) }
                else { path.addLine(to: CGPoint(x: x, y: y)) }
            }
            ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: 1.4, lineCap: .round, lineJoin: .round))
        }
        .frame(width: 30, height: 11)
        .accessibilityHidden(true)
    }
}

// MARK: - Buttons, Segments, Pills, Tags, and Inline Metadata Links

struct SBButtonStyle: ButtonStyle {
    enum Tone { case normal, primary, danger, plug, ghost }
    var tone: Tone = .normal
    var compact: Bool = false
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        BodyView(configuration: configuration, tone: tone, compact: compact, enabled: enabled)
    }

    private struct BodyView: View {
        let configuration: Configuration
        let tone: Tone
        let compact: Bool
        let enabled: Bool
        @ViewState<Bool> private var hovering = false

        var body: some View {
            let isPlug = tone == .plug
            let isGhost = tone == .ghost
            configuration.label
                .font(isPlug ? SBFont.monoSmallMedium : (compact ? SBFont.buttonCompact : SBFont.button))
                .foregroundStyle(foreground)
                .padding(.leading, isPlug ? 7 : (isGhost ? 5 : (compact ? 7 : 10)))
                .padding(.trailing, isPlug ? 8 : (isGhost ? 5 : (compact ? 7 : 10)))
                .frame(height: compact || isPlug ? 22 : 26)
                .background {
                    if isPlug {
                        DPlugShape().fill(background(pressed: configuration.isPressed))
                    } else {
                        RoundedRectangle(cornerRadius: compact ? 4 : 5, style: .continuous)
                            .fill(background(pressed: configuration.isPressed))
                    }
                }
                .overlay {
                    if isPlug {
                        DPlugShape().strokeBorder(hovering ? Color.sbAccent : Color.sbAccentLine, lineWidth: 1)
                    } else if let border = borderColor {
                        RoundedRectangle(cornerRadius: compact ? 4 : 5, style: .continuous)
                            .strokeBorder(border, lineWidth: 1)
                    }
                }
                .opacity(enabled ? (configuration.isPressed ? 0.86 : 1) : 0.42)
                .contentShape(.rect)
                .onHover { hovering = $0 }
        }

        private var foreground: Color {
            switch tone {
            case .primary: .sbOnFill
            case .danger: .sbBad
            case .plug: .sbAccent
            case .ghost: hovering ? .sbInk : .sbInk2
            case .normal: .sbInk
            }
        }

        private func background(pressed: Bool) -> Color {
            switch tone {
            case .primary: return .sbFill
            case .danger: return hovering || pressed ? .sbBadSelected : .sbBadSoft
            case .plug: return hovering || pressed ? .sbHover : .sbAccentSoft
            case .ghost: return pressed ? .sbControlHover : (hovering ? .sbControlFill : .clear)
            case .normal:
                if compact {
                    return hovering || pressed ? .sbControlHover : .sbControlFill
                }
                return hovering || pressed ? .sbHover : .sbSurface
            }
        }

        private var borderColor: Color? {
            switch tone {
            case .primary, .plug, .ghost: return nil
            case .danger: return compact ? nil : .sbBadLine
            case .normal: return compact ? nil : (hovering ? .sbWire : .sbBorder)
            }
        }
    }
}

struct SBSegmentButton: View {
    let label: String
    let active: Bool
    let action: () -> Void
    @ViewState<Bool> private var hovering = false

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(SBFont.buttonCompact)
                .foregroundStyle(active || hovering ? Color.sbInk : Color.sbInk2)
                .padding(.horizontal, 8)
                .frame(height: 22)
                .background(
                    active ? Color.sbSurface : (hovering ? Color.sbControlFill : Color.clear),
                    in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                )
                .shadow(color: active ? Color.sbControlShadow : .clear, radius: 1, y: 0.5)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityAddTraits(active ? .isSelected : [])
    }
}

struct SBPillButton<Label: View>: View {
    var active: Bool = false
    let action: () -> Void
    @ViewBuilder var label: () -> Label
    @ViewState<Bool> private var hovering = false

    var body: some View {
        Button(action: action) {
            label()
                .font(SBFont.buttonCompact)
                .foregroundStyle(active ? Color.sbAccent : Color.sbInk)
                .padding(.horizontal, 9)
                .frame(height: 24)
                .background(
                    active ? Color.sbAccentSoft : (hovering ? Color.sbControlHover : Color.sbControlFill),
                    in: Capsule()
                )
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .accessibilityAddTraits(active ? .isSelected : [])
    }
}

/// Borderless compact monospace kind code used in Deck header, pinned Deck tabs, Trace bar, Fault strip, and ⌘K results.
struct SBTag: View {
    let text: String
    var body: some View {
        Text(text)
            .font(SBFont.tag)
            .foregroundStyle(Color.sbInk2)
            .padding(.horizontal, 5)
            .frame(height: 16)
            .background(Color.sbControlFill, in: RoundedRectangle(cornerRadius: 3, style: .continuous))
            .fixedSize()
    }
}

/// Borderless Signal Trace relationship badge placed quietly on traced rows.
struct SBRelationTag: View {
    let text: String
    var body: some View {
        Text("↳ " + text)
            .font(SBFont.monoSmallMedium)
            .foregroundStyle(Color.sbAccent)
            .padding(.horizontal, 5)
            .frame(height: 17)
            .background(Color.sbAccentSoft, in: RoundedRectangle(cornerRadius: 3, style: .continuous))
            .fixedSize()
    }
}

/// Borderless quiet secondary-grey inline link for volume mounts, images, and DNS aliases on a container's second line.
struct SBInlineMetaLink: View {
    let text: String
    var truncation: Text.TruncationMode = .tail
    let action: () -> Void
    @ViewState<Bool> private var hovering = false

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(SBFont.monoSmall)
                .foregroundStyle(hovering ? Color.sbInk : Color.sbInk2)
                .underline(hovering)
                .lineLimit(1)
                .truncationMode(truncation)
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

enum SBMicroChipKind { case plain, volume, image, dns }

/// Borderless soft-filled interactive chip for Trace links and Exec quick probes.
struct SBMicroChip<Label: View>: View {
    var kind: SBMicroChipKind = .plain
    let action: () -> Void
    @ViewBuilder var label: () -> Label
    @ViewState<Bool> private var hovering = false

    var body: some View {
        Button(action: action) {
            label()
                .font(SBFont.monoSmall)
                .foregroundStyle(hovering ? Color.sbInk : Color.sbInk2)
                .padding(.horizontal, 6)
                .frame(height: 20)
                .background(
                    hovering ? Color.sbControlHover : Color.sbControlFill,
                    in: RoundedRectangle(cornerRadius: 4, style: .continuous)
                )
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
    }
}

// MARK: - Shape-Grammar Card Modifiers

enum SBHighlightState: Equatable {
    case normal, selected, tracedOrigin, traced, faulted

    var isSelectedStyle: Bool { self == .selected || self == .tracedOrigin }
}

private func sbCardEdge(highlight: SBHighlightState, hovering: Bool, faulted: Bool = false) -> Color {
    switch highlight {
    case .tracedOrigin: return .sbAccent
    case .traced: return .sbAccentLine
    case .selected: return faulted ? .sbBad : .sbInk
    case .faulted: return .sbBadLine
    case .normal: return hovering ? .sbInk : .sbWire
    }
}

extension View {
    /// Borderless segmented control track matching the Switchboard calm grammar.
    func sbSegmentedTrack() -> some View {
        self
            .padding(2)
            .background(Color.sbControlFill, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    /// Calm box-free row surface for Columns 01, 02, and 03.
    /// - Resting: transparent (separated from siblings by spacing and faint hairlines).
    /// - Hover and selection: background fill only (no heavy outline).
    /// - Faults: soft fault fill + 3 pt fault-colored left status bar.
    /// - Active trace: soft accent fill + thin accent left bar.
    /// - Unused volumes and unused images (`dashedUnused: true`): single calm dashed outline.
    func sbListRow(
        faulted: Bool = false,
        dashedUnused: Bool = false,
        highlight: SBHighlightState,
        hovering: Bool,
        verticalPadding: CGFloat = 5
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: 4, style: .continuous)
        let isFault = faulted || highlight == .faulted
        let bg: Color = if isFault {
            (highlight.isSelectedStyle || hovering) ? .sbBadSelected : .sbBadSoft
        } else if highlight == .tracedOrigin || highlight == .traced {
            .sbAccentSoft
        } else if highlight == .selected {
            .sbSelected
        } else if hovering {
            .sbHover
        } else {
            .clear
        }
        let barColor: Color? = if isFault {
            .sbBad
        } else if highlight == .tracedOrigin {
            .sbAccent
        } else if highlight == .traced {
            .sbAccentLine
        } else {
            nil
        }
        let barWidth: CGFloat = isFault ? 3 : (highlight == .tracedOrigin ? 3 : 2)
        let dashedColor: Color = if highlight == .tracedOrigin {
            .sbAccent
        } else if highlight == .traced {
            .sbAccentLine
        } else if hovering || highlight == .selected {
            .sbWire
        } else {
            .sbBorder
        }
        return self
            .padding(.leading, 9)
            .padding(.trailing, 7)
            .padding(.vertical, verticalPadding)
            .background(bg, in: shape)
            .overlay(alignment: .leading) {
                if let barColor {
                    Rectangle().fill(barColor).frame(width: barWidth)
                }
            }
            .clipShape(shape)
            .overlay {
                if dashedUnused {
                    shape.strokeBorder(dashedColor, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                }
            }
    }

    /// Square-cornered container row (`3 pt` radius; solid when running, dashed when stopped).
    func sbContainerCard(running: Bool, faulted: Bool = false, highlight: SBHighlightState, hovering: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3, style: .continuous)
        let bg: Color = (faulted || highlight == .faulted)
            ? .sbBadSoft
            : (highlight.isSelectedStyle ? .sbSelected : (hovering ? .sbHover : .sbSurface))
        let edge = sbCardEdge(highlight: highlight, hovering: hovering, faulted: faulted)
        let width: CGFloat = highlight.isSelectedStyle ? 1.5 : (highlight == .traced ? 1.25 : 1)
        return self
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(bg, in: shape)
            .overlay {
                shape.strokeBorder(
                    edge,
                    style: running ? StrokeStyle(lineWidth: width)
                                   : StrokeStyle(lineWidth: width, dash: [4, 3])
                )
            }
    }

    /// Full capsule volume pill (`999 pt` radius; solid = mounted, dashed = unused).
    func sbVolumePill(mounted: Bool, highlight: SBHighlightState, hovering: Bool) -> some View {
        let bg: Color = highlight.isSelectedStyle ? .sbSelected : (hovering ? .sbHover : .sbWell)
        let edge = sbCardEdge(highlight: highlight, hovering: hovering)
        let width: CGFloat = highlight.isSelectedStyle ? 1.5 : (highlight == .traced ? 1.25 : 1)
        return self
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(bg, in: Capsule())
            .overlay {
                Capsule().strokeBorder(
                    edge,
                    style: mounted ? StrokeStyle(lineWidth: width)
                                   : StrokeStyle(lineWidth: width, dash: [4, 3])
                )
            }
    }

    /// Compact OCI image card (`2 pt` radius). Active images draw a solid stacked card with an offset back-edge;
    /// unused images and the grouped unused-images row draw one clean dashed outline only.
    func sbImageCard(inUse: Bool, highlight: SBHighlightState, hovering: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 2, style: .continuous)
        let bg: Color = highlight.isSelectedStyle ? .sbSelected : (hovering ? .sbHover : .sbSurface)
        let edge = sbCardEdge(highlight: highlight, hovering: hovering)
        let backEdge: Color = (highlight == .tracedOrigin || highlight == .traced) ? .sbAccentLine : .sbWire
        let width: CGFloat = highlight.isSelectedStyle ? 1.5 : (highlight == .traced ? 1.25 : 1)
        let borderStyle = inUse
            ? StrokeStyle(lineWidth: width)
            : StrokeStyle(lineWidth: width, dash: [4, 3])
        return self
            .padding(.horizontal, 8).padding(.vertical, 5)
            .background {
                ZStack {
                    if inUse {
                        shape.fill(Color.sbCanvas)
                            .overlay { shape.strokeBorder(backEdge, lineWidth: 1) }
                            .offset(x: 3, y: 3)
                    }
                    shape.fill(bg)
                }
            }
            .overlay {
                shape.strokeBorder(edge, style: borderStyle)
            }
            .padding(.trailing, inUse ? 3 : 0).padding(.bottom, inUse ? 3 : 0)
    }

    /// Heavy Kubernetes cluster chassis frame (`3 pt` solid top bar).
    func sbClusterCard(degraded: Bool, highlight: SBHighlightState, hovering: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3, style: .continuous)
        let bg: Color = highlight.isSelectedStyle ? .sbSelected : .sbSurface
        let edge = sbCardEdge(highlight: highlight, hovering: hovering)
        let topBar: Color = degraded ? .sbWarn : (highlight == .tracedOrigin ? .sbAccent : (highlight == .selected ? .sbInk : .sbWire))
        let width: CGFloat = highlight.isSelectedStyle ? 1.5 : (highlight == .traced ? 1.25 : 1)
        return self
            .padding(.horizontal, 9).padding(.vertical, 8)
            .background(bg, in: shape)
            .overlay(alignment: .top) {
                Rectangle().fill(topBar).frame(height: 3)
            }
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(edge, lineWidth: width)
            }
    }

    /// Cluster node blade with full-height `3.5 pt` solid left spine.
    func sbNodeBlade(faulted: Bool, highlight: SBHighlightState, hovering: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 2, style: .continuous)
        let bg: Color = faulted ? .sbBadSoft : (highlight.isSelectedStyle ? .sbSelected : (hovering ? .sbHover : .sbWell))
        let edge = sbCardEdge(highlight: highlight, hovering: hovering, faulted: faulted)
        let spine: Color = faulted ? .sbBad : (highlight == .tracedOrigin ? .sbAccent : (highlight == .selected ? .sbInk : .sbWire))
        let width: CGFloat = highlight.isSelectedStyle ? 1.5 : (highlight == .traced ? 1.25 : 1)
        return self
            .padding(.leading, 10).padding(.trailing, 8).padding(.vertical, 6)
            .background(bg, in: shape)
            .overlay(alignment: .leading) {
                Rectangle().fill(spine).frame(width: 3.5)
            }
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(edge, lineWidth: width)
            }
    }

    /// Standalone Linux machine chassis with full-height `4 pt` double left spine (distinct from cluster node's solid spine).
    func sbVMChassis(running: Bool, highlight: SBHighlightState, hovering: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 2, style: .continuous)
        let bg: Color = highlight.isSelectedStyle ? .sbSelected : (hovering ? .sbHover : .sbSurface)
        let edge = sbCardEdge(highlight: highlight, hovering: hovering)
        let spine: Color = highlight == .tracedOrigin ? .sbAccent : (highlight == .selected ? .sbInk : .sbWire)
        let width: CGFloat = highlight.isSelectedStyle ? 1.5 : (highlight == .traced ? 1.25 : 1)
        return self
            .padding(.leading, 11).padding(.trailing, 8).padding(.vertical, 6)
            .background(bg, in: shape)
            .overlay(alignment: .leading) {
                HStack(spacing: 1.5) {
                    Rectangle().fill(spine).frame(width: 1.25)
                    Rectangle().fill(spine).frame(width: 1.25)
                }
                .padding(.leading, 1)
            }
            .clipShape(shape)
            .overlay {
                shape.strokeBorder(
                    edge,
                    style: running ? StrokeStyle(lineWidth: width)
                                   : StrokeStyle(lineWidth: width, dash: [4, 3])
                )
            }
    }

    /// Calm host tile in the Host Fabric popover (soft well fill; thin accent bar when highlighted).
    func sbHostTile(kind: SBIconKind, highlighted: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        return self
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(highlighted ? Color.sbAccentSoft : Color.sbWell, in: shape)
            .overlay(alignment: .leading) {
                if highlighted {
                    Rectangle().fill(Color.sbAccent).frame(width: 3)
                }
            }
            .clipShape(shape)
    }
}

// MARK: - Shapes Legend Swatches (15x10 Mini Key)

enum SBSwatchKind: String, CaseIterable, Identifiable {
    case ctr = "CTR"
    case port = "PORT ↗"
    case net = "NET"
    case vol = "VOL"
    case img = "IMG"
    case clu = "CLU"
    case node = "NODE"
    case vm = "VM"
    case svc = "DNS/REG"
    var id: String { rawValue }
}

struct SBShapeSwatch: View {
    let kind: SBSwatchKind

    var body: some View {
        HStack(spacing: 4) {
            swatch
                .frame(width: 15, height: 10)
                .accessibilityHidden(true)
            Text(kind.rawValue)
                .font(SBFont.secondary)
                .foregroundStyle(Color.sbInk2)
                .fixedSize()
        }
    }

    @ViewBuilder
    private var swatch: some View {
        switch kind {
        case .ctr:
            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                .fill(Color.sbSurface)
                .overlay { RoundedRectangle(cornerRadius: 2.5, style: .continuous).strokeBorder(Color.sbWire, lineWidth: 1) }
        case .port:
            DPlugShape()
                .fill(Color.sbWell)
                .overlay { DPlugShape().strokeBorder(Color.sbWire, lineWidth: 1) }
        case .net:
            VStack {
                Spacer()
                Rectangle()
                    .fill(Color.clear)
                    .frame(height: 1)
                    .overlay {
                        Path { p in
                            p.move(to: CGPoint(x: 0, y: 0.5))
                            p.addLine(to: CGPoint(x: 15, y: 0.5))
                        }
                        .stroke(Color.sbWire, style: StrokeStyle(lineWidth: 1.2, dash: [3, 2]))
                    }
                Spacer()
            }
        case .vol:
            Capsule()
                .fill(Color.sbWell)
                .overlay { Capsule().strokeBorder(Color.sbWire, lineWidth: 1) }
        case .img:
            ZStack {
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(Color.sbWell)
                    .overlay { RoundedRectangle(cornerRadius: 1.5, style: .continuous).strokeBorder(Color.sbWire, lineWidth: 1) }
                    .offset(x: 1.8, y: 1.8)
                RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                    .fill(Color.sbSurface)
                    .overlay { RoundedRectangle(cornerRadius: 1.5, style: .continuous).strokeBorder(Color.sbWire, lineWidth: 1) }
            }
            .padding(.trailing, 2).padding(.bottom, 2)
        case .clu:
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color.sbSurface)
                .overlay(alignment: .top) { Rectangle().fill(Color.sbWire).frame(height: 2.5) }
                .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 2, style: .continuous).strokeBorder(Color.sbWire, lineWidth: 1) }
        case .node:
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(Color.sbWell)
                .overlay(alignment: .leading) { Rectangle().fill(Color.sbWire).frame(width: 3) }
                .clipShape(RoundedRectangle(cornerRadius: 1.5, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 1.5, style: .continuous).strokeBorder(Color.sbWire, lineWidth: 1) }
        case .vm:
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(Color.sbSurface)
                .overlay(alignment: .leading) {
                    HStack(spacing: 1) {
                        Rectangle().fill(Color.sbWire).frame(width: 1.2)
                        Rectangle().fill(Color.sbWire).frame(width: 1.2)
                    }
                    .padding(.leading, 0.5)
                }
                .clipShape(RoundedRectangle(cornerRadius: 1.5, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 1.5, style: .continuous).strokeBorder(Color.sbWire, lineWidth: 1) }
        case .svc:
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(Color.sbSurface)
                .overlay {
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .strokeBorder(Color.sbWire, style: StrokeStyle(lineWidth: 1, dash: [1.5, 1.5]))
                }
        }
    }
}

/// Wrapping horizontal layout for container sub-row chips and connected neighbor pills.
struct FlowWrap: Layout {
    var spacing: CGFloat = 5

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxW = proposal.width ?? 400
        var x: CGFloat = 0, y: CGFloat = 0, rowH: CGFloat = 0
        for view in subviews {
            let s = view.sizeThatFits(.unspecified)
            if x > 0 && x + s.width > maxW {
                x = 0; y += rowH + spacing; rowH = 0
            }
            rowH = max(rowH, s.height)
            x += s.width + spacing
        }
        return CGSize(width: maxW, height: y + rowH)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowH: CGFloat = 0
        for view in subviews {
            let s = view.sizeThatFits(.unspecified)
            if x > bounds.minX && x + s.width > bounds.maxX {
                x = bounds.minX; y += rowH + spacing; rowH = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(s))
            rowH = max(rowH, s.height)
            x += s.width + spacing
        }
    }
}
