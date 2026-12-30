import SwiftUI
import AppKit

// MARK: - App info
enum AppInfo {
    static let repo = "dbetheo/DAMACRAFT-"
    static var version: String {
        (Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String) ?? "dev"
    }
    static var userAgent: String { "DamaCraft/\(version) (https://github.com/\(repo))" }
}

// MARK: - Accent themes
enum AccentTheme: String, CaseIterable, Identifiable {
    case purple, cyan, green, orange, pink

    var id: String { rawValue }

    var label: String {
        switch self {
        case .purple: return "Violet"
        case .cyan: return "Cyan"
        case .green: return "Vert"
        case .orange: return "Orange"
        case .pink: return "Rose"
        }
    }

    var color: Color {
        switch self {
        case .purple: return Color(red: 0.62, green: 0.42, blue: 1.0)
        case .cyan: return Color(red: 0.24, green: 0.90, blue: 0.98)
        case .green: return Color(red: 0.25, green: 0.80, blue: 0.50)
        case .orange: return Color(red: 0.98, green: 0.58, blue: 0.20)
        case .pink: return Color(red: 0.96, green: 0.38, blue: 0.68)
        }
    }

    var deep: Color {
        switch self {
        case .purple: return Color(red: 0.32, green: 0.16, blue: 0.72)
        case .cyan: return Color(red: 0.08, green: 0.42, blue: 0.72)
        case .green: return Color(red: 0.10, green: 0.50, blue: 0.40)
        case .orange: return Color(red: 0.85, green: 0.30, blue: 0.20)
        case .pink: return Color(red: 0.62, green: 0.22, blue: 0.80)
        }
    }
}

// MARK: - Design tokens
enum DC {
    static let bg = Color(red: 0.035, green: 0.038, blue: 0.06)
    static let surface = Color.white.opacity(0.05)
    static let surfaceStrong = Color.white.opacity(0.09)
    static let border = Color.white.opacity(0.09)
    static let cyan = Color(red: 0.28, green: 0.93, blue: 1.0)
    static let green = Color(red: 0.32, green: 0.88, blue: 0.58)
    static let amber = Color(red: 1.0, green: 0.74, blue: 0.28)
    static let red = Color(red: 1.0, green: 0.40, blue: 0.42)
    static let textSec = Color.white.opacity(0.55)
    static let textTer = Color.white.opacity(0.34)
    static let radius: CGFloat = 16

    private(set) static var theme: AccentTheme = .purple

    @discardableResult
    static func apply(_ name: String) -> Bool {
        theme = AccentTheme(rawValue: name) ?? .purple
        return true
    }

    static var accent: Color { theme.color }
    static var accentDeep: Color { theme.deep }
    static var accentDim: Color { theme.color.opacity(0.16) }
    static var accentGradient: LinearGradient {
        LinearGradient(colors: [theme.color, theme.deep], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

// MARK: - Components
struct DCCard<Content: View>: View {
    private let padding: CGFloat
    private let content: Content

    init(padding: CGFloat = 16, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(DC.surface)
            .clipShape(RoundedRectangle(cornerRadius: DC.radius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: DC.radius, style: .continuous)
                    .stroke(DC.border, lineWidth: 1)
            )
    }
}

struct SectionHeader<Trailing: View>: View {
    let title: String
    let subtitle: String?
    private let trailing: Trailing

    init(_ title: String, subtitle: String? = nil, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing()
    }

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(DC.textSec)
                }
            }
            Spacer()
            trailing
        }
    }
}

extension SectionHeader where Trailing == EmptyView {
    init(_ title: String, subtitle: String? = nil) {
        self.init(title, subtitle: subtitle) { EmptyView() }
    }
}

struct EmptyState: View {
    let title: String
    let icon: String
    var message: String? = nil

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 34, weight: .light))
                .foregroundStyle(DC.cyan.opacity(0.85))
            Text(title)
                .font(.system(size: 15, weight: .semibold, design: .rounded))
            if let message {
                Text(message)
                    .font(.system(size: 12, design: .rounded))
                    .foregroundStyle(DC.textSec)
                    .multilineTextAlignment(.center)
            }
        }
        .foregroundStyle(.white.opacity(0.85))
        .frame(maxWidth: .infinity)
        .padding(36)
        .background(DC.surface)
        .clipShape(RoundedRectangle(cornerRadius: DC.radius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: DC.radius, style: .continuous)
                .stroke(DC.border, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
        )
    }
}

struct StatusPill: View {
    let text: String
    let color: Color
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 6) {
            if let icon {
                Image(systemName: icon).font(.system(size: 10, weight: .bold))
            } else {
                Circle().fill(color).frame(width: 6, height: 6)
            }
            Text(text).font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(color.opacity(0.28), lineWidth: 1))
    }
}

struct ChipButtonStyle: ButtonStyle {
    var tint: Color?
    @Environment(\.isEnabled) private var isEnabled

    init(tint: Color? = nil) { self.tint = tint }

    func makeBody(configuration: Configuration) -> some View {
        let base = tint ?? Color.white
        return configuration.label
            .font(.system(size: 12, weight: .medium, design: .rounded))
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(base.opacity(configuration.isPressed ? 0.20 : (tint == nil ? 0.07 : 0.14)))
            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(base.opacity(tint == nil ? 0.09 : 0.35), lineWidth: 1)
            )
            .foregroundStyle(tint ?? Color.white.opacity(0.9))
            .opacity(isEnabled ? 1 : 0.35)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    var color: Color?
    @Environment(\.isEnabled) private var isEnabled

    init(color: Color? = nil) { self.color = color }

    func makeBody(configuration: Configuration) -> some View {
        let fill: AnyShapeStyle = {
            if let color { return AnyShapeStyle(color.opacity(0.92)) }
            return AnyShapeStyle(LinearGradient(colors: [DC.accent, DC.accentDeep], startPoint: .leading, endPoint: .trailing))
        }()
        return configuration.label
            .font(.system(size: 13, weight: .semibold, design: .rounded))
            .padding(.horizontal, 16)
            .padding(.vertical, 9)
            .foregroundStyle(.white)
            .background(isEnabled ? fill : AnyShapeStyle(Color.white.opacity(0.08)))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .shadow(color: isEnabled ? (color ?? DC.accent).opacity(0.28) : .clear, radius: 8, y: 3)
            .opacity(isEnabled ? (configuration.isPressed ? 0.85 : 1) : 0.5)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

extension View {
    func dcField() -> some View {
        self
            .textFieldStyle(.plain)
            .padding(10)
            .background(Color.white.opacity(0.06))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(DC.border, lineWidth: 1)
            )
    }

    func dcPanel(cornerRadius: CGFloat = DC.radius) -> some View {
        self
            .background(Color.black.opacity(0.4))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(DC.border, lineWidth: 1)
            )
    }
}

func consoleColor(_ line: String) -> Color {
    let l = line.lowercased()
    if line.hasPrefix(">") || line.hasPrefix("[RCON]") { return DC.cyan }
    if l.contains("error") || l.contains("exception") || l.contains("severe") || l.contains("erreur") { return DC.red.opacity(0.95) }
    if l.contains("warn") { return DC.amber.opacity(0.9) }
    if l.contains("joined the game") { return DC.green }
    if l.contains("left the game") { return Color.yellow.opacity(0.85) }
    if l.contains("/info") { return Color.white.opacity(0.72) }
    return Color.white.opacity(0.55)
}

// MARK: - Marque
/// Dessinée dans l'app. Ne dépend pas de l'ancienne icône du bundle.
struct AppLogo: View {
    var size: CGFloat = 40

    var body: some View {
        RackMark()
            .frame(width: size, height: size)
            .accessibilityLabel("DamaCraft")
    }
}

struct RackMark: View {
    var body: some View {
        GeometryReader { g in
            let s = min(g.size.width, g.size.height)
            ZStack {
                RoundedRectangle(cornerRadius: s * 0.28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.12, green: 0.09, blue: 0.26),
                                Color(red: 0.04, green: 0.035, blue: 0.09)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                VStack(spacing: s * 0.035) {
                    block(s, width: 0.58, height: 0.13, color: Color(red: 0.62, green: 0.40, blue: 1.0))
                    blade(s)
                    blade(s)
                    blade(s)
                    block(s, width: 0.46, height: 0.09, color: Color(red: 0.28, green: 0.16, blue: 0.55))
                }
                .frame(width: s * 0.72)
            }
            .frame(width: s, height: s)
            .position(x: g.size.width / 2, y: g.size.height / 2)
        }
    }

    private func block(_ s: CGFloat, width: CGFloat, height: CGFloat, color: Color) -> some View {
        RoundedRectangle(cornerRadius: s * 0.03, style: .continuous)
            .fill(color)
            .frame(width: s * width, height: s * height)
    }

    private func blade(_ s: CGFloat) -> some View {
        HStack(spacing: s * 0.018) {
            Circle().frame(width: s * 0.035, height: s * 0.035)
            Circle().frame(width: s * 0.035, height: s * 0.035)
            Circle().frame(width: s * 0.035, height: s * 0.035)
            Spacer(minLength: 0)
            Capsule().frame(width: s * 0.12, height: s * 0.028)
        }
        .foregroundStyle(Color(red: 0.55, green: 0.98, blue: 1.0))
        .padding(.horizontal, s * 0.04)
        .frame(width: s * 0.62, height: s * 0.11)
        .background(Color(red: 0.02, green: 0.12, blue: 0.16))
        .clipShape(RoundedRectangle(cornerRadius: s * 0.025, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: s * 0.025, style: .continuous)
                .stroke(DC.cyan.opacity(0.85), lineWidth: max(0.6, s * 0.012))
        )
    }
}
