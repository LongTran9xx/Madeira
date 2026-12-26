// SPDX-License-Identifier: GPL-3.0-or-later
// Long Trần Port: credit, liên kết và giao diện cyberpunk.

import SwiftUI
import UIKit

enum CyberTheme {
    static let cyan = Color(red: 0.00, green: 0.94, blue: 1.00)
    static let magenta = Color(red: 1.00, green: 0.17, blue: 0.84)
    static let yellow = Color(red: 0.99, green: 0.93, blue: 0.04)
    static let bg = Color(red: 0.035, green: 0.020, blue: 0.090)
    static let card = Color(red: 0.090, green: 0.060, blue: 0.180)

    /// Lần đầu mở app: chọn tiếng Việt (người dùng vẫn đổi được trong Cài đặt iOS).
    static func preferVietnamese() {
        let d = UserDefaults.standard
        guard !d.bool(forKey: "ltpLanguageSet") else { return }
        d.set(["vi"], forKey: "AppleLanguages")
        d.set(true, forKey: "ltpLanguageSet")
    }

    static func applyAppearance() {
        let neon = UIColor(cyan)
        let title: [NSAttributedString.Key: Any] = [.foregroundColor: neon]
        UINavigationBar.appearance().titleTextAttributes = title
        UINavigationBar.appearance().largeTitleTextAttributes = title
        UITabBar.appearance().tintColor = neon
        UISwitch.appearance().onTintColor = UIColor(magenta)
    }
}

struct CyberRoot: ViewModifier {
    func body(content: Content) -> some View {
        content.tint(CyberTheme.cyan).preferredColorScheme(.dark)
    }
}

/// Nền tím đen với lưới neon.
struct CyberBackground: View {
    var body: some View {
        Canvas { ctx, size in
            var grid = Path()
            for x in stride(from: CGFloat(0), through: size.width, by: 32) {
                grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height))
            }
            for y in stride(from: CGFloat(0), through: size.height, by: 32) {
                grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y))
            }
            ctx.stroke(grid, with: .color(CyberTheme.cyan.opacity(0.07)), lineWidth: 1)
        }
        .background(CyberTheme.bg)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// Chữ "Long Trần Port" 7 sắc cầu vồng và 3 nút liên kết.
struct LongTranCredit: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let rainbow: [Color] = [
        .red, .orange, .yellow, .green, .blue,
        Color(red: 0.29, green: 0.0, blue: 0.85),   // chàm
        Color(red: 0.65, green: 0.2, blue: 1.0),    // tím
    ]
    private static let links: [(title: String, icon: String, url: String, color: Color)] = [
        ("Trang chủ", "house.fill", "https://game-port-ios.pages.dev", CyberTheme.cyan),
        ("Nhóm Telegram", "paperplane.fill", "https://t.me/gameportiosipad", CyberTheme.magenta),
        ("Ủng Hộ", "heart.fill", "https://longtran9xx.github.io/donate/", CyberTheme.yellow),
    ]

    var body: some View {
        VStack(spacing: 14) {
            TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
                let t = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate
                let shift = CGFloat((t / 4).truncatingRemainder(dividingBy: 1))
                Text(verbatim: "Long Trần Port")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .lineLimit(1).minimumScaleFactor(0.6)
                    // Dải màu lặp hai lần để trượt liền mạch.
                    .foregroundStyle(LinearGradient(
                        colors: Self.rainbow + Self.rainbow + [.red],
                        startPoint: UnitPoint(x: shift - 1, y: 0.5),
                        endPoint: UnitPoint(x: shift + 1, y: 0.5)))
                    .shadow(color: CyberTheme.magenta.opacity(0.6), radius: 10)
            }
            VStack(spacing: 10) {
                ForEach(Self.links, id: \.url) { item in
                    if let url = URL(string: item.url) {
                        Link(destination: url) {
                            Label { Text(verbatim: item.title) } icon: { Image(systemName: item.icon) }
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .foregroundStyle(item.color)
                                .background(item.color.opacity(0.12), in: CyberCut())
                                .overlay(CyberCut().strokeBorder(item.color, lineWidth: 1.5))
                                .shadow(color: item.color.opacity(0.45), radius: 6)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
    }
}

/// Khung vát cạnh cyberpunk: cắt chéo góc trên trái và góc dưới phải.
struct CyberCut: InsettableShape {
    var cut: CGFloat = 12
    var inset: CGFloat = 0
    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset)
        let c = min(cut, min(r.width, r.height) / 2)
        var p = Path()
        p.move(to: CGPoint(x: r.minX + c, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - c))
        p.addLine(to: CGPoint(x: r.maxX - c, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + c))
        p.closeSubpath()
        return p
    }
    func inset(by amount: CGFloat) -> CyberCut { var s = self; s.inset += amount; return s }
}

/// Nền một mục cài đặt: thẻ vát cạnh viền neon.
struct CyberRowBackground: View {
    var body: some View {
        CyberCut()
            .fill(CyberTheme.card)
            .overlay(CyberCut().strokeBorder(CyberTheme.cyan.opacity(0.55), lineWidth: 1))
            .padding(.vertical, 2)
    }
}

extension View {
    func cyberRows() -> some View {
        listRowBackground(CyberRowBackground()).listRowSeparator(.hidden)
    }
}

/// Nút vát cạnh. filled: nút chính.
struct CyberButtonStyle: ButtonStyle {
    var filled = false
    @Environment(\.isEnabled) private var isEnabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 18)
            .frame(minHeight: 46)
            .foregroundStyle(filled ? Color.black : CyberTheme.cyan)
            .background(filled ? CyberTheme.cyan : CyberTheme.cyan.opacity(0.12), in: CyberCut())
            .overlay(CyberCut().strokeBorder(CyberTheme.cyan, lineWidth: 1.5))
            .contentShape(CyberCut())
            .opacity(!isEnabled ? 0.4 : configuration.isPressed ? 0.6 : 1)
    }
}
