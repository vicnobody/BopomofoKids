import SwiftUI

enum AppTheme {
    /// Warm paper-like canvas background easy on children's eyes.
    static let paperBackground = Color(red: 0.973, green: 0.965, blue: 0.945)
    static let cardBackground = Color.white
    /// Deep handbook navy inspired by the original worksheet.
    static let navy = Color(red: 0.118, green: 0.227, blue: 0.541) // #1E3A8A
    static let navyLight = Color(red: 0.925, green: 0.945, blue: 0.992)
    /// Orange accent for stroke hints and gentle reminders.
    static let hintOrange = Color(red: 0.918, green: 0.345, blue: 0.047) // #EA580C
    static let hintOrangeLight = Color(red: 1.0, green: 0.953, blue: 0.914)
    /// Emerald for correct strokes and mastered badges.
    static let successGreen = Color(red: 0.020, green: 0.588, blue: 0.412) // #059669
    static let successGreenLight = Color(red: 0.925, green: 0.992, blue: 0.961)
    /// Soft amber for in-progress symbols.
    static let progressAmber = Color(red: 0.851, green: 0.467, blue: 0.024)
    static let progressAmberLight = Color(red: 0.996, green: 0.953, blue: 0.780)
    /// Ink & grid colors.
    static let ink = Color(red: 0.118, green: 0.161, blue: 0.231) // #1E293B
    static let mutedText = Color(red: 0.392, green: 0.455, blue: 0.545) // #64748B
    static let gridBorder = Color(red: 0.580, green: 0.639, blue: 0.722) // #94A3B8
    static let gridCrosshair = Color(red: 0.800, green: 0.835, blue: 0.882) // #CBD5E1
}

struct RoundedCardModifier: ViewModifier {
    var background: Color = AppTheme.cardBackground
    var border: Color = AppTheme.gridCrosshair.opacity(0.6)
    var cornerRadius: CGFloat = 24

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(background)
                    .shadow(color: Color.black.opacity(0.05), radius: 12, x: 0, y: 4)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(border, lineWidth: 1)
            )
    }
}

extension View {
    func handbookCard(
        background: Color = AppTheme.cardBackground,
        border: Color = AppTheme.gridCrosshair.opacity(0.6),
        cornerRadius: CGFloat = 24
    ) -> some View {
        modifier(RoundedCardModifier(background: background, border: border, cornerRadius: cornerRadius))
    }
}
