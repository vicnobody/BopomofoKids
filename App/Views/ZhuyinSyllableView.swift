import SwiftUI
import BopomofoCore

/// Renders a single Chinese character paired with compact vertical Taiwan-standard Zhuyin typography
/// (side tone marks `ˊ`, `ˇ`, `ˋ` right next to the stack; light tone `˙` centered on top).
struct ZhuyinSyllableView: View {
    let syllable: ZhuyinSyllable
    var highlightSymbol: String? = nil
    var scale: CGFloat = 1.0

    var body: some View {
        HStack(alignment: .center, spacing: 6 * scale) {
            Text(syllable.hanzi)
                .font(.system(size: 38 * scale, weight: .bold, design: .serif))
                .foregroundStyle(AppTheme.ink)

            HStack(alignment: .center, spacing: 2 * scale) {
                VStack(spacing: -2 * scale) {
                    if syllable.isLightTone {
                        Text("˙")
                            .font(.system(size: 16 * scale, weight: .bold))
                            .foregroundStyle(AppTheme.ink)
                            .offset(y: 3 * scale)
                    }
                    ForEach(Array(syllable.symbols.enumerated()), id: \.offset) { _, sym in
                        let isHighlighted = (sym == highlightSymbol)
                        Text(sym)
                            .font(.system(size: 18 * scale, weight: isHighlighted ? .black : .semibold, design: .rounded))
                            .foregroundStyle(isHighlighted ? AppTheme.navy : AppTheme.ink)
                    }
                }

                if !syllable.isLightTone && !syllable.tone.isEmpty {
                    Text(syllable.tone)
                        .font(.system(size: 16 * scale, weight: .bold))
                        .foregroundStyle(AppTheme.ink)
                }
            }
            .fixedSize()
        }
        .padding(.horizontal, 12 * scale)
        .padding(.vertical, 6 * scale)
        .background(
            RoundedRectangle(cornerRadius: 12 * scale, style: .continuous)
                .fill(AppTheme.navyLight.opacity(0.65))
        )
        .fixedSize()
    }
}
