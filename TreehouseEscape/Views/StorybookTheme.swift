import SwiftUI

enum StorybookTheme {
    // Sunny, cheerful children's picture-book palette (100% distinct from dark vintage themes)
    static let creamCanvas  = Color(red: 0.99, green: 0.97, blue: 0.91)
    static let warmCard     = Color(red: 1.00, green: 0.99, blue: 0.95)
    static let honeyGold    = Color(red: 0.98, green: 0.72, blue: 0.22)
    static let sunnyOrange  = Color(red: 0.97, green: 0.50, blue: 0.20)
    static let leafGreen    = Color(red: 0.22, green: 0.70, blue: 0.44)
    static let skyBlue      = Color(red: 0.24, green: 0.62, blue: 0.95)
    static let berryPink    = Color(red: 0.93, green: 0.36, blue: 0.56)
    static let grapePurple  = Color(red: 0.56, green: 0.36, blue: 0.88)
    static let cocoaInk     = Color(red: 0.24, green: 0.16, blue: 0.11)
    static let softCocoa    = Color(red: 0.48, green: 0.38, blue: 0.31)
    static let woodBorder   = Color(red: 0.76, green: 0.54, blue: 0.32)

    static func hex(_ value: String) -> Color {
        var clean = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if clean.hasPrefix("#") { clean.removeFirst() }
        var n: UInt64 = 0
        Scanner(string: clean).scanHexInt64(&n)
        return Color(
            red: Double((n >> 16) & 0xFF) / 255.0,
            green: Double((n >> 8) & 0xFF) / 255.0,
            blue: Double(n & 0xFF) / 255.0
        )
    }
}

struct KidsBouncyButtonStyle: ButtonStyle {
    var bg: Color = StorybookTheme.honeyGold
    var fg: Color = StorybookTheme.cocoaInk

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .bold, design: .rounded))
            .foregroundColor(fg)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(bg)
                    .shadow(color: bg.opacity(0.35), radius: 4, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.65), lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.22, dampingFraction: 0.65), value: configuration.isPressed)
    }
}

struct KidsItemBadgeView: View {
    let item: KidsItemID
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.white, StorybookTheme.creamCanvas],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(Circle().strokeBorder(StorybookTheme.honeyGold, lineWidth: 2.2))
                .shadow(color: Color.black.opacity(0.10), radius: 4, x: 0, y: 2)

            Text(item.emoji)
                .font(.system(size: size * 0.56))
        }
        .frame(width: size, height: size)
    }
}
