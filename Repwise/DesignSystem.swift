import SwiftUI

extension Color {
    static let rwBackground = Color(hex: 0x101214)
    static let rwSurface = Color(hex: 0x1A1E21)
    static let rwSurfaceRaised = Color(hex: 0x22282B)
    static let rwLime = Color(hex: 0xC6F36A)
    static let rwMuted = Color(hex: 0x8B969B)
    static let rwLine = Color.white.opacity(0.08)

    init(hex: UInt, alpha: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255, opacity: alpha)
    }
}

struct RWCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.rwSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.rwLine, lineWidth: 1))
    }
}

struct RWSectionTitle: View {
    let title: String
    var trailing: String? = nil
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.system(size: 19, weight: .bold, design: .rounded)).foregroundStyle(.white)
            Spacer()
            if let trailing { Text(trailing).font(.system(size: 12, weight: .medium)).foregroundStyle(Color.rwMuted) }
        }
    }
}

struct RWPrimaryButton: View {
    let title: String
    var icon: String = "arrow.right"
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Text(title).font(.system(size: 15, weight: .bold, design: .rounded))
                Image(systemName: icon).font(.system(size: 13, weight: .bold))
            }
            .foregroundStyle(Color.rwBackground)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.rwLime, in: RoundedRectangle(cornerRadius: 15, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct RWProgressBar: View {
    let progress: Double
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.07))
                Capsule().fill(Color.rwLime)
                    .frame(width: proxy.size.width * min(max(progress, 0), 1))
                    .animation(.spring(response: 0.6, dampingFraction: 0.82), value: progress)
            }
        }
        .frame(height: 8)
    }
}

extension Double {
    var compactWeight: String {
        if self.rounded() == self { return String(Int(self)) }
        return String(format: "%.1f", self)
    }
}

extension Date {
    var shortDay: String { formatted(.dateTime.day().month(.abbreviated)) }
}
