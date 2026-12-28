// SPDX-License-Identifier: GPL-3.0-or-later
// Long Trần Port: credit, liên kết và giao diện cyberpunk.

import AVFoundation
import CoreImage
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
        content.listStyle(.grouped).tint(CyberTheme.cyan).preferredColorScheme(.dark)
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
    private static let links: [(title: String, icon: String, url: String, color: Color)] = [
        ("Trang chủ", "house.fill", "https://game-port-ios.pages.dev", CyberTheme.cyan),
        ("Nhóm Telegram", "paperplane.fill", "https://t.me/gameportiosipad", CyberTheme.magenta),
        ("Ủng Hộ", "heart.fill", "https://longtran9xx.github.io/donate/", CyberTheme.yellow),
    ]

    var body: some View {
        VStack(spacing: 14) {
            LongTranLogo()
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
            .padding(.horizontal, 8)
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

/// Logo động "Long Trần Port": video lặp mãi, nền trong suốt, có nút loa nhỏ.
struct LongTranLogo: View {
    @AppStorage("ltpLogoSound") private var sound = false

    var body: some View {
        LongTranVideo(muted: !sound)
            .aspectRatio(720.0 / 402.0, contentMode: .fit)
            .frame(maxWidth: 520)
            .accessibilityLabel(Text(verbatim: "Long Trần Port"))
            .overlay(alignment: .bottomTrailing) {
                Button { sound.toggle() } label: {
                    Image(systemName: sound ? "speaker.wave.2.fill" : "speaker.slash.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(CyberTheme.cyan)
                        .frame(width: 28, height: 28)
                        .background(CyberTheme.card, in: CyberCut(cut: 6))
                        .overlay(CyberCut(cut: 6).strokeBorder(CyberTheme.cyan, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: sound ? "Tắt tiếng logo" : "Bật tiếng logo"))
            }
    }
}

struct LongTranVideo: UIViewRepresentable {
    let muted: Bool
    func makeUIView(context: Context) -> LongTranPlayerView { LongTranPlayerView() }
    func updateUIView(_ view: LongTranPlayerView, context: Context) { view.player.isMuted = muted }
}

/// Video xếp chồng: nửa trên là màu, nửa dưới là độ trong suốt.
final class LongTranPlayerView: UIView {
    override static var layerClass: AnyClass { AVPlayerLayer.self }
    let player = AVPlayer()

    init() {
        super.init(frame: .zero)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        player.isMuted = true
        player.actionAtItemEnd = .none
        player.preventsDisplaySleepDuringVideoPlayback = false
        guard let url = Bundle.main.url(forResource: "ltp_logo", withExtension: "mp4"),
              let playerLayer = layer as? AVPlayerLayer else { return }
        let asset = AVURLAsset(url: url)
        let composition = AVMutableVideoComposition(asset: asset, applyingCIFiltersWithHandler: { request in
            let source = request.sourceImage
            let width = source.extent.width, half = source.extent.height / 2
            let color = source.cropped(to: CGRect(x: 0, y: half, width: width, height: half))
                .transformed(by: CGAffineTransform(translationX: 0, y: -half))
            let mask = source.cropped(to: CGRect(x: 0, y: 0, width: width, height: half))
            let output = color.applyingFilter("CIBlendWithMask", parameters: [
                "inputBackgroundImage": CIImage(color: .clear).cropped(to: mask.extent),
                "inputMaskImage": mask,
            ])
            request.finish(with: output, context: nil)
        })
        composition.renderSize = CGSize(width: 720, height: 402)
        let item = AVPlayerItem(asset: asset)
        item.videoComposition = composition
        player.replaceCurrentItem(with: item)
        playerLayer.player = player
        playerLayer.videoGravity = .resizeAspect
        playerLayer.pixelBufferAttributes = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        NotificationCenter.default.addObserver(self, selector: #selector(restart), name: .AVPlayerItemDidPlayToEndTime, object: item)
        NotificationCenter.default.addObserver(self, selector: #selector(resume), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    required init?(coder: NSCoder) { nil }

    @objc private func restart() {
        player.seek(to: .zero)
        resume()
    }

    @objc private func resume() {
        if window != nil { player.play() }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { player.pause() } else { player.play() }
    }
}
