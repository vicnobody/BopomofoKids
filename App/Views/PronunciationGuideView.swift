import SwiftUI

/// Describes the articulatory mouth shape, tongue position, airflow, and kid-friendly coaching tip
/// for each of the 37 Taiwan Bopomofo symbols.
struct ArticulationSpec {
    enum LipShape {
        case closedToOpen   // ㄅ ㄆ ㄇ
        case biteLowerLip   // ㄈ
        case spreadSmile    // ㄧ ㄝ ㄐ ㄑ ㄒ ㄗ ㄘ ㄙ
        case openWide       // ㄚ ㄞ ㄠ
        case roundSmall     // ㄨ ㄩ ㄛ ㄡ
        case neutralRelax   // ㄉ ㄊ ㄋ ㄌ ㄍ ㄎ ㄏ ㄓ ㄔ ㄕ ㄖ ㄜ ㄟ ㄢ ㄣ ㄤ ㄥ ㄦ
    }

    enum TonguePose {
        case flatLow        // ㄚ ㄛ ㄏ
        case flatTipTeeth   // ㄗ ㄘ ㄙ (平舌尖前)
        case alveolarTap    // ㄉ ㄊ ㄋ ㄌ
        case bladeHigh      // ㄐ ㄑ ㄒ ㄧ ㄝ ㄩ
        case curlRetroflex  // ㄓ ㄔ ㄕ ㄖ ㄦ (捲舌)
        case backRaised     // ㄍ ㄎ ㄍ ㄜ ㄨ ㄡ ㄤ ㄥ
    }

    enum AirflowKind {
        case gentleUnaspirated  // ㄅ ㄉ ㄍ ㄐ ㄓ ㄗ
        case strongAspirated    // ㄆ ㄊ ㄎ ㄑ ㄔ ㄘ
        case steadyFricative    // ㄈ ㄏ ㄒ ㄕ ㄖ ㄙ
        case nasalResonance     // ㄇ ㄋ ㄢ ㄣ ㄤ ㄥ
        case vowelVoice         // ㄚ ㄛ ㄜ ㄝ ㄞ ㄟ ㄠ ㄡ ㄦ ㄧ ㄨ ㄩ

        var badgeText: String {
            switch self {
            case .gentleUnaspirated: return "輕輕發音（少氣）"
            case .strongAspirated:   return "大力吹氣（送氣）"
            case .steadyFricative:   return "持續吹出氣流"
            case .nasalResonance:    return "從鼻子哼氣"
            case .vowelVoice:        return "喉嚨震動發聲"
            }
        }

        var badgeColor: Color {
            switch self {
            case .strongAspirated:   return AppTheme.hintOrange
            case .steadyFricative:   return Color(red: 0.16, green: 0.52, blue: 0.78)
            case .nasalResonance:    return Color(red: 0.45, green: 0.36, blue: 0.76)
            case .gentleUnaspirated: return AppTheme.successGreen
            case .vowelVoice:        return AppTheme.navy
            }
        }
    }

    let lip: LipShape
    let tongue: TonguePose
    let airflow: AirflowKind
    let placeTag: String
    let tip: String

    /// Natural Mandarin coaching sentence stripped of isolated Bopomofo quotes so Meijia TTS
    /// never mispronounces embedded symbols when reading the mouth/tongue instruction aloud.
    var spokenTip: String {
        switch placeTag {
        case "捲舌 · 不送氣": return "要捲舌！舌尖往上捲起來頂住上顎，不送氣，輕輕發音。"
        case "捲舌 · 送氣":   return "要捲舌！舌尖往上捲起來，大力吹出一股氣。"
        case "捲舌 · 擦音":   return "要捲舌！舌尖捲起靠近上顎，持續吹氣。"
        case "捲舌 · 濁擦音": return "要捲舌！舌尖捲起靠近上顎，喉嚨震動發聲。"
        case "平舌 · 不送氣": return "不要捲舌！舌尖平伸抵住上下門牙後面，輕輕發音。"
        case "平舌 · 送氣":   return "不要捲舌！舌尖平平抵住門牙縫，大力吹出一股氣。"
        case "平舌 · 擦音":   return "不要捲舌！舌尖平放靠近門牙縫，像小蛇一樣持續吹氣。"
        case "韻母 · 大張嘴": return "嘴巴自然張到最大，舌頭平平放低。"
        case "韻母 · 圓嘴":   return "嘴唇保持圓圓的形狀，放鬆發音。"
        case "韻母 · 扁開嘴": return "嘴唇不要嘟圓，嘴角稍微往兩側拉平，喉嚨放鬆。"
        case "韻母 · 微微笑": return "嘴角稍微張開微笑，舌尖抵住下門牙後面。"
        case "韻母 · 大到小": return "先大張嘴，再很快滑向微笑的嘴形。"
        case "韻母 · 滑向一": return "嘴角微開，很快滑向微笑的嘴形。"
        case "韻母 · 大到圓": return "先大張嘴，再很快收圓嘟嘴。"
        case "韻母 · 圓滑音": return "嘴唇從微圓，再嘟得更小一點。"
        case "韻母 · 前鼻音": return "結尾的時候，舌尖頂住上牙齦，從鼻子哼氣收音。"
        case "韻母 · 後鼻音": return "結尾的時候，舌根往後抬高，讓聲音在鼻子共鳴。"
        case "韻母 · 捲舌音": return "放鬆開口的同時，舌尖慢慢往上捲起來。"
        case "介符 · 微笑音": return "嘴角向左右拉開像微笑，上下牙齒微微靠近。"
        case "介符 · 圓嘟嘴": return "嘴唇向前嘟起變成小圓圈，舌頭往後縮。"
        case "介符 · 吹笛嘴": return "嘴唇嘟成小圓圈，同時舌面往前抬高，像吹直笛一樣。"
        default:
            var cleaned = tip
            for scalar in 0x3105...0x3129 {
                if let us = UnicodeScalar(scalar) {
                    cleaned = cleaned.replacingOccurrences(of: String(us), with: "")
                }
            }
            return cleaned
                .replacingOccurrences(of: "「", with: "")
                .replacingOccurrences(of: "」", with: "")
                .replacingOccurrences(of: "～", with: "")
        }
    }

    static func spec(for symbol: String) -> ArticulationSpec {
        switch symbol {
        // 雙唇／唇齒音
        case "ㄅ": return .init(lip: .closedToOpen, tongue: .flatLow, airflow: .gentleUnaspirated, placeTag: "雙唇 · 不送氣", tip: "雙唇先輕輕閉起來，再彈開，不要大力吹氣。")
        case "ㄆ": return .init(lip: .closedToOpen, tongue: .flatLow, airflow: .strongAspirated, placeTag: "雙唇 · 送氣", tip: "雙唇閉緊後突然張開，大力噴出一股氣！")
        case "ㄇ": return .init(lip: .closedToOpen, tongue: .flatLow, airflow: .nasalResonance, placeTag: "雙唇 · 鼻音", tip: "雙唇閉起來，聲音從鼻子「嗯～」再張開。")
        case "ㄈ": return .init(lip: .biteLowerLip, tongue: .flatLow, airflow: .steadyFricative, placeTag: "唇齒 · 擦音", tip: "上門牙輕輕碰下嘴唇，氣流從中間吹出來。")
        // 舌尖中音
        case "ㄉ": return .init(lip: .neutralRelax, tongue: .alveolarTap, airflow: .gentleUnaspirated, placeTag: "舌尖 · 不送氣", tip: "舌尖頂住上門牙後面，輕輕彈開，少一點氣。")
        case "ㄊ": return .init(lip: .neutralRelax, tongue: .alveolarTap, airflow: .strongAspirated, placeTag: "舌尖 · 送氣", tip: "舌尖頂住上門牙後面，彈開時大力吹氣！")
        case "ㄋ": return .init(lip: .neutralRelax, tongue: .alveolarTap, airflow: .nasalResonance, placeTag: "舌尖 · 鼻音", tip: "舌尖頂住上牙齦，讓氣流從鼻子出來。")
        case "ㄌ": return .init(lip: .neutralRelax, tongue: .alveolarTap, airflow: .vowelVoice, placeTag: "舌尖 · 邊音", tip: "舌尖頂上牙齦，聲音從舌頭兩旁滑出來。")
        // 舌根音
        case "ㄍ": return .init(lip: .neutralRelax, tongue: .backRaised, airflow: .gentleUnaspirated, placeTag: "舌根 · 不送氣", tip: "舌頭後根輕抬頂住喉嚨上方，不送氣彈開。")
        case "ㄎ": return .init(lip: .neutralRelax, tongue: .backRaised, airflow: .strongAspirated, placeTag: "舌根 · 送氣", tip: "舌根抬高後用力打開，送出一股清楚的氣！")
        case "ㄏ": return .init(lip: .neutralRelax, tongue: .backRaised, airflow: .steadyFricative, placeTag: "舌根 · 擦音", tip: "像哈氣取暖一樣，從喉嚨輕輕呼出長氣。")
        // 舌面音
        case "ㄐ": return .init(lip: .spreadSmile, tongue: .bladeHigh, airflow: .gentleUnaspirated, placeTag: "舌面 · 不送氣", tip: "嘴角微笑拉開，舌面貼上顎前部，輕輕發音。")
        case "ㄑ": return .init(lip: .spreadSmile, tongue: .bladeHigh, airflow: .strongAspirated, placeTag: "舌面 · 送氣", tip: "嘴角微笑拉開，舌面貼上顎後大力吹氣！")
        case "ㄒ": return .init(lip: .spreadSmile, tongue: .bladeHigh, airflow: .steadyFricative, placeTag: "舌面 · 擦音", tip: "嘴角微笑，舌面靠近上顎，輕輕吹出細氣。")
        // 翹舌（捲舌）音
        case "ㄓ": return .init(lip: .neutralRelax, tongue: .curlRetroflex, airflow: .gentleUnaspirated, placeTag: "捲舌 · 不送氣", tip: "舌尖往上捲起來頂住上顎，不送氣輕輕發音。")
        case "ㄔ": return .init(lip: .neutralRelax, tongue: .curlRetroflex, airflow: .strongAspirated, placeTag: "捲舌 · 送氣", tip: "舌尖往上捲起來，用力吹出一股氣！")
        case "ㄕ": return .init(lip: .neutralRelax, tongue: .curlRetroflex, airflow: .steadyFricative, placeTag: "捲舌 · 擦音", tip: "舌尖捲起靠近上顎（不貼緊），持續吹氣。")
        case "ㄖ": return .init(lip: .neutralRelax, tongue: .curlRetroflex, airflow: .steadyFricative, placeTag: "捲舌 · 濁擦音", tip: "舌尖捲起靠近上顎，同時讓喉嚨震動發聲。")
        // 平舌（舌尖前）音
        case "ㄗ": return .init(lip: .spreadSmile, tongue: .flatTipTeeth, airflow: .gentleUnaspirated, placeTag: "平舌 · 不送氣", tip: "舌尖平伸抵住上下門牙後面，不捲舌、輕輕發音。")
        case "ㄘ": return .init(lip: .spreadSmile, tongue: .flatTipTeeth, airflow: .strongAspirated, placeTag: "平舌 · 送氣", tip: "舌尖平平抵住門牙縫，不捲舌，大力吹出一股氣「ㄘ～」。")
        case "ㄙ": return .init(lip: .spreadSmile, tongue: .flatTipTeeth, airflow: .steadyFricative, placeTag: "平舌 · 擦音", tip: "舌尖平放靠近門牙縫，像小蛇一樣持續吹氣。")
        // 介符
        case "ㄧ": return .init(lip: .spreadSmile, tongue: .bladeHigh, airflow: .vowelVoice, placeTag: "介符 · 微笑音", tip: "嘴角向左右拉開像微笑，上下牙齒微靠。")
        case "ㄨ": return .init(lip: .roundSmall, tongue: .backRaised, airflow: .vowelVoice, placeTag: "介符 · 圓嘟嘴", tip: "嘴唇向前嘟起變成小圓圈，舌頭往後縮。")
        case "ㄩ": return .init(lip: .roundSmall, tongue: .bladeHigh, airflow: .vowelVoice, placeTag: "介符 · 吹笛嘴", tip: "嘴唇嘟小圓圈，舌面保持往前抬高（像吹直笛）。")
        // 韻母
        case "ㄚ": return .init(lip: .openWide, tongue: .flatLow, airflow: .vowelVoice, placeTag: "韻母 · 大張嘴", tip: "嘴巴自然張到最大，舌頭平平放低。")
        case "ㄛ": return .init(lip: .roundSmall, tongue: .backRaised, airflow: .vowelVoice, placeTag: "韻母 · 圓嘴", tip: "嘴唇保持圓圓的形狀，放鬆發出「ㄛ」。")
        case "ㄜ": return .init(lip: .neutralRelax, tongue: .backRaised, airflow: .vowelVoice, placeTag: "韻母 · 扁開嘴", tip: "嘴唇不要嘟圓，嘴角稍微往兩側拉平放鬆。")
        case "ㄝ": return .init(lip: .spreadSmile, tongue: .bladeHigh, airflow: .vowelVoice, placeTag: "韻母 · 微微笑", tip: "嘴角稍微張開微笑，舌尖抵下門牙後面。")
        case "ㄞ": return .init(lip: .openWide, tongue: .flatLow, airflow: .vowelVoice, placeTag: "韻母 · 大到小", tip: "先大張嘴發「ㄚ」，再很快滑向微笑「ㄧ」。")
        case "ㄟ": return .init(lip: .neutralRelax, tongue: .bladeHigh, airflow: .vowelVoice, placeTag: "韻母 · 滑向一", tip: "嘴角微開滑向微笑的「ㄧ」，聲音俐落。")
        case "ㄠ": return .init(lip: .openWide, tongue: .backRaised, airflow: .vowelVoice, placeTag: "韻母 · 大到圓", tip: "先大張嘴發「ㄚ」，再很快收圓嘟嘴「ㄨ」。")
        case "ㄡ": return .init(lip: .roundSmall, tongue: .backRaised, airflow: .vowelVoice, placeTag: "韻母 · 圓滑音", tip: "嘴唇從微圓「ㄛ」再嘟更小變成「ㄨ」。")
        case "ㄢ": return .init(lip: .openWide, tongue: .alveolarTap, airflow: .nasalResonance, placeTag: "韻母 · 前鼻音", tip: "先張嘴「ㄚ」，結尾舌尖頂上牙齦、鼻子哼氣。")
        case "ㄣ": return .init(lip: .neutralRelax, tongue: .alveolarTap, airflow: .nasalResonance, placeTag: "韻母 · 前鼻音", tip: "放鬆發「ㄜ」，結尾舌尖頂上牙齦、鼻子收音。")
        case "ㄤ": return .init(lip: .openWide, tongue: .backRaised, airflow: .nasalResonance, placeTag: "韻母 · 後鼻音", tip: "張大嘴「ㄚ」，結尾舌根抬起讓聲音在鼻子共鳴。")
        case "ㄥ": return .init(lip: .neutralRelax, tongue: .backRaised, airflow: .nasalResonance, placeTag: "韻母 · 後鼻音", tip: "微開嘴，舌根往後抬高，鼻子「嗯～」共鳴。")
        case "ㄦ": return .init(lip: .neutralRelax, tongue: .curlRetroflex, airflow: .vowelVoice, placeTag: "韻母 · 捲舌音", tip: "發「ㄜ」的同時，舌尖慢慢往上捲起來。")
        default:  return .init(lip: .neutralRelax, tongue: .flatLow, airflow: .vowelVoice, placeTag: "發音提示", tip: "跟著標準音慢慢念一次。")
        }
    }
}

/// Animated sagittal (side-view) mouth, tongue, lips, teeth & airflow coaching card.
/// Fixed height & layout so it never shifts or jumps while animating.
struct PronunciationGuideView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    let symbol: String
    var onPlayStandard: () -> Void

    private var isCompact: Bool { horizontalSizeClass == .compact }
    private var spec: ArticulationSpec { ArticulationSpec.spec(for: symbol) }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label("發音動畫教學", systemImage: "mouth.fill")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(AppTheme.navy)
                Spacer()
                Text(spec.placeTag)
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(spec.airflow.badgeColor)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Capsule().fill(spec.airflow.badgeColor.opacity(0.14)))
            }

            // Continuous gentle loop showing tongue position, lip motion & airflow puffs
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                let cycle = context.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2.2) / 2.2
                // Smooth pulse 0 -> 1 -> 0 for mouth/tongue action
                let pulse = CGFloat(sin(cycle * .pi))
                Canvas { ctx, size in
                    drawMouthCrossSection(ctx: &ctx, size: size, spec: spec, cycle: CGFloat(cycle), pulse: pulse)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: isCompact ? 158 : 192)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(red: 0.96, green: 0.97, blue: 0.99))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(AppTheme.gridCrosshair, lineWidth: 1)
            )

            // Airflow cue pill + legend
            HStack(spacing: 8) {
                Image(systemName: airflowIcon(spec.airflow))
                    .font(.system(size: 14, weight: .bold))
                Text(spec.airflow.badgeText)
                    .font(.system(size: 14, weight: .bold, design: .rounded))
            }
            .foregroundStyle(spec.airflow.badgeColor)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(spec.airflow.badgeColor.opacity(0.12)))

            // Kid-friendly 1–2 line tip (fixed height to prevent layout jumping)
            Text(spec.tip)
                .font(.system(size: isCompact ? 14 : 15, weight: .semibold, design: .rounded))
                .foregroundStyle(AppTheme.ink)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, minHeight: isCompact ? 38 : 46, maxHeight: 62)

            Button(action: onPlayStandard) {
                Label("再聽標準「\(symbol)」", systemImage: "speaker.wave.2.fill")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Capsule().fill(AppTheme.successGreen))
            }
        }
        .padding(isCompact ? 14 : 18)
        .handbookCard()
    }

    private func airflowIcon(_ airflow: ArticulationSpec.AirflowKind) -> String {
        switch airflow {
        case .strongAspirated:   return "wind"
        case .steadyFricative:   return "waveform.path"
        case .nasalResonance:    return "nose"
        case .gentleUnaspirated: return "drop.circle"
        case .vowelVoice:        return "waveform"
        }
    }

    private func drawMouthCrossSection(
        ctx: inout GraphicsContext,
        size: CGSize,
        spec: ArticulationSpec,
        cycle: CGFloat,
        pulse: CGFloat
    ) {
        let w = size.width
        let h = size.height
        let s = min(w / 280.0, h / 192.0)
        let ox = (w - 280.0 * s) * 0.5
        let oy = (h - 192.0 * s) * 0.5

        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: ox + x * s, y: oy + y * s)
        }

        // Dynamic jaw opening based on lip shape + animation pulse
        let jawOpen: CGFloat = {
            switch spec.lip {
            case .closedToOpen: return 6 + 18 * max(0, sin((cycle - 0.15) * .pi * 1.15))
            case .biteLowerLip: return 7 + 4 * pulse
            case .spreadSmile:  return 9 + 5 * pulse
            case .openWide:     return 22 + 12 * pulse
            case .roundSmall:   return 11 + 6 * pulse
            case .neutralRelax: return 14 + 6 * pulse
            }
        }()

        // 1. Soft head profile facing RIGHT
        var head = Path()
        head.move(to: p(35, 18))
        head.addLine(to: p(118, 18))
        head.addQuadCurve(to: p(154, 48), control: p(145, 22))
        // Nose
        head.addLine(to: p(175, 76))
        head.addQuadCurve(to: p(158, 90), control: p(176, 90))
        // Upper lip
        let lipRoundX: CGFloat = spec.lip == .roundSmall ? 9 : 0
        head.addQuadCurve(to: p(164 + lipRoundX, 102), control: p(158, 98))
        head.addQuadCurve(to: p(153, 108), control: p(166 + lipRoundX, 108))
        // Oral opening interior back
        head.addLine(to: p(96, 108))
        head.addLine(to: p(96, 118 + jawOpen * 0.6))
        // Lower lip / chin
        let lowerLipX: CGFloat = spec.lip == .biteLowerLip ? -6 : (spec.lip == .roundSmall ? 8 : 0)
        head.addLine(to: p(153 + lowerLipX, 114 + jawOpen))
        head.addQuadCurve(to: p(162 + lowerLipX, 124 + jawOpen), control: p(166 + lowerLipX, 115 + jawOpen))
        head.addQuadCurve(to: p(148, 148 + jawOpen * 0.55), control: p(158, 142 + jawOpen))
        head.addQuadCurve(to: p(92, 168), control: p(134, 166))
        head.addLine(to: p(35, 168))
        head.closeSubpath()
        ctx.fill(head, with: .color(Color(red: 0.99, green: 0.90, blue: 0.84)))
        ctx.stroke(head, with: .color(Color(red: 0.78, green: 0.62, blue: 0.54)), lineWidth: 2 * s)

        // 2. Nasal cavity (highlighted when nasal sound)
        var nasal = Path()
        nasal.move(to: p(70, 82))
        nasal.addQuadCurve(to: p(122, 62), control: p(92, 54))
        nasal.addQuadCurve(to: p(158, 86), control: p(142, 66))
        nasal.addQuadCurve(to: p(118, 84), control: p(140, 86))
        nasal.closeSubpath()
        let nasalColor = spec.airflow == .nasalResonance
            ? Color(red: 0.55, green: 0.44, blue: 0.86).opacity(0.28 + 0.25 * pulse)
            : Color(red: 0.90, green: 0.70, blue: 0.66).opacity(0.55)
        ctx.fill(nasal, with: .color(nasalColor))

        // 3. Oral cavity background + palate
        var mouth = Path()
        mouth.move(to: p(74, 108))
        mouth.addQuadCurve(to: p(116, 92), control: p(90, 90))
        mouth.addQuadCurve(to: p(150, 106), control: p(136, 92))
        mouth.addLine(to: p(150, 114 + jawOpen))
        mouth.addQuadCurve(to: p(105, 134 + jawOpen * 0.45), control: p(132, 134 + jawOpen * 0.75))
        mouth.addQuadCurve(to: p(74, 132), control: p(85, 140))
        mouth.closeSubpath()
        ctx.fill(mouth, with: .color(Color(red: 0.65, green: 0.26, blue: 0.30).opacity(0.85)))

        // 4. Hard palate / alveolar ridge cue line
        var palate = Path()
        palate.move(to: p(84, 102))
        palate.addQuadCurve(to: p(144, 102), control: p(118, 89))
        ctx.stroke(palate, with: .color(Color(red: 0.95, green: 0.72, blue: 0.68)), lineWidth: 2.5 * s)

        // 5. Upper & lower teeth
        let upperTooth = Path(roundedRect: CGRect(origin: p(143, 102), size: CGSize(width: 7 * s, height: 10 * s)), cornerRadius: 2 * s)
        let lowerTooth = Path(roundedRect: CGRect(origin: p(141, 107 + jawOpen), size: CGSize(width: 7 * s, height: 9 * s)), cornerRadius: 2 * s)
        ctx.fill(upperTooth, with: .color(.white))
        ctx.fill(lowerTooth, with: .color(.white))

        // 6. Animated Tongue!
        let tongueBaseY = 128 + jawOpen * 0.45
        var tongue = Path()
        var focusPoint: CGPoint? = nil

        switch spec.tongue {
        case .flatLow:
            tongue.move(to: p(76, 136))
            tongue.addQuadCurve(to: p(138, tongueBaseY), control: p(110, tongueBaseY - 4 - 2 * pulse))
            tongue.addQuadCurve(to: p(132, tongueBaseY + 10), control: p(142, tongueBaseY + 5))
            tongue.addLine(to: p(76, 138))
        case .flatTipTeeth:
            // 平舌尖前 (ㄗ / ㄘ / ㄙ): straight flat blade pushing RIGHT to touch teeth gap!
            let tipX = 136 + 5 * pulse
            let tipY = 109 + jawOpen * 0.25
            tongue.move(to: p(76, 136))
            tongue.addQuadCurve(to: p(tipX, tipY), control: p(112, 114))
            tongue.addQuadCurve(to: p(130, tipY + 14), control: p(tipX + 4, tipY + 8))
            tongue.addLine(to: p(76, 138))
            focusPoint = p(tipX + 1, tipY)
        case .alveolarTap:
            let lift = 10 * pulse
            let tipY = 113 - lift * 0.8
            tongue.move(to: p(76, 136))
            tongue.addQuadCurve(to: p(136, tipY), control: p(112, 118))
            tongue.addQuadCurve(to: p(134, tongueBaseY + 6), control: p(142, tipY + 8))
            tongue.addLine(to: p(76, 138))
            focusPoint = p(136, tipY)
        case .bladeHigh:
            let lift = 6 * pulse
            tongue.move(to: p(76, 136))
            tongue.addQuadCurve(to: p(122, 102 - lift * 0.4), control: p(104, 100 - lift * 0.5))
            tongue.addQuadCurve(to: p(138, 114 + jawOpen * 0.3), control: p(134, 104))
            tongue.addQuadCurve(to: p(130, tongueBaseY + 8), control: p(140, tongueBaseY + 2))
            tongue.addLine(to: p(76, 138))
            focusPoint = p(120, 102 - lift * 0.4)
        case .curlRetroflex:
            // 捲舌 (ㄓ / ㄔ / ㄕ / ㄖ / ㄦ): visibly curls UP & BACK toward hard palate!
            let curlLift = 9 * pulse
            let tipX = 118 - 4 * pulse
            let tipY = 104 - curlLift * 0.75
            tongue.move(to: p(76, 136))
            tongue.addQuadCurve(to: p(124, 118), control: p(102, 120))
            tongue.addQuadCurve(to: p(tipX, tipY), control: p(136, 108 - curlLift * 0.3))
            tongue.addQuadCurve(to: p(130, tongueBaseY + 6), control: p(112, 114))
            tongue.addLine(to: p(76, 138))
            focusPoint = p(tipX, tipY)
        case .backRaised:
            let lift = 7 * pulse
            tongue.move(to: p(76, 136))
            tongue.addQuadCurve(to: p(98, 104 - lift * 0.6), control: p(82, 104 - lift * 0.6))
            tongue.addQuadCurve(to: p(136, tongueBaseY - 2), control: p(118, 112))
            tongue.addQuadCurve(to: p(130, tongueBaseY + 8), control: p(140, tongueBaseY + 4))
            tongue.addLine(to: p(76, 138))
            focusPoint = p(98, 104 - lift * 0.6)
        }
        tongue.closeSubpath()
        ctx.fill(tongue, with: .color(Color(red: 0.94, green: 0.46, blue: 0.48)))
        ctx.stroke(tongue, with: .color(Color(red: 0.76, green: 0.25, blue: 0.30)), lineWidth: 1.5 * s)

        // Glowing target articulation point (helps kids instantly see WHERE the tongue touches!)
        if let fp = focusPoint {
            let r = (5.0 + 3.0 * pulse) * s
            ctx.fill(
                Path(ellipseIn: CGRect(x: fp.x - r, y: fp.y - r, width: r * 2, height: r * 2)),
                with: .color(AppTheme.hintOrange.opacity(0.45))
            )
            let cr = 3.5 * s
            ctx.fill(
                Path(ellipseIn: CGRect(x: fp.x - cr, y: fp.y - cr, width: cr * 2, height: cr * 2)),
                with: .color(AppTheme.hintOrange)
            )
        }

        // 7. Animated airflow / nasal / vibration indicators outside the mouth
        let mouthExitY = 108 + jawOpen * 0.45
        switch spec.airflow {
        case .strongAspirated:
            // 3 strong animated wind puffs flying rightward (送氣!)
            for idx in 0..<3 {
                let t = (cycle + CGFloat(idx) * 0.28).truncatingRemainder(dividingBy: 1.0)
                let x = 172 + t * 88
                let y = mouthExitY + sin(t * .pi * 2 + CGFloat(idx)) * 7 - CGFloat(idx - 1) * 9
                let radius = (5.0 + t * 8.0) * s
                let alpha = (1.0 - t) * 0.9
                ctx.fill(
                    Path(ellipseIn: CGRect(x: ox + x * s - radius, y: oy + y * s - radius, width: radius * 2, height: radius * 2)),
                    with: .color(AppTheme.hintOrange.opacity(alpha))
                )
            }
            // Small label inside diagram
            ctx.draw(Text("吹氣!").font(.system(size: 13 * s, weight: .black, design: .rounded)).foregroundStyle(AppTheme.hintOrange), at: p(222, mouthExitY - 26))

        case .gentleUnaspirated:
            // One tiny dot near lips (不送氣!)
            let r = (3.5 + 1.5 * pulse) * s
            ctx.fill(
                Path(ellipseIn: CGRect(x: ox + 176 * s - r, y: oy + mouthExitY * s - r, width: r * 2, height: r * 2)),
                with: .color(AppTheme.successGreen.opacity(0.65))
            )
            ctx.draw(Text("輕音").font(.system(size: 12 * s, weight: .bold, design: .rounded)).foregroundStyle(AppTheme.successGreen), at: p(208, mouthExitY))

        case .steadyFricative:
            // Smooth continuous wavy airflow stream
            for idx in 0..<5 {
                let t = (cycle + CGFloat(idx) * 0.2).truncatingRemainder(dividingBy: 1.0)
                let x = 170 + t * 84
                let y = mouthExitY + sin(t * .pi * 3) * 6
                let r = (3.2 + t * 2.2) * s
                ctx.fill(
                    Path(ellipseIn: CGRect(x: ox + x * s - r, y: oy + y * s - r, width: r * 2, height: r * 2)),
                    with: .color(Color(red: 0.16, green: 0.52, blue: 0.78).opacity((1.0 - t) * 0.85))
                )
            }
            ctx.draw(Text("長氣流").font(.system(size: 12 * s, weight: .bold, design: .rounded)).foregroundStyle(Color(red: 0.16, green: 0.52, blue: 0.78)), at: p(216, mouthExitY - 24))

        case .nasalResonance:
            // Rising dots coming out of the nose!
            for idx in 0..<3 {
                let t = (cycle + CGFloat(idx) * 0.33).truncatingRemainder(dividingBy: 1.0)
                let x = 174 + t * 54
                let y = 84 - t * 34
                let r = (3.8 + t * 3.0) * s
                ctx.fill(
                    Path(ellipseIn: CGRect(x: ox + x * s - r, y: oy + y * s - r, width: r * 2, height: r * 2)),
                    with: .color(Color(red: 0.45, green: 0.36, blue: 0.76).opacity((1.0 - t) * 0.9))
                )
            }
            ctx.draw(Text("鼻音").font(.system(size: 12 * s, weight: .bold, design: .rounded)).foregroundStyle(Color(red: 0.45, green: 0.36, blue: 0.76)), at: p(228, 56))

        case .vowelVoice:
            // Expanding concentric sound arcs
            for idx in 0..<3 {
                let t = (cycle + CGFloat(idx) * 0.33).truncatingRemainder(dividingBy: 1.0)
                let rad = (12 + t * 44) * s
                var arc = Path()
                arc.addArc(center: p(168, mouthExitY), radius: rad, startAngle: .degrees(-35), endAngle: .degrees(35), clockwise: false)
                ctx.stroke(arc, with: .color(AppTheme.navy.opacity((1.0 - t) * 0.75)), lineWidth: 2.5 * s)
            }
        }

        // Tiny key caption at bottom-left
        let cueLabel = spec.tongue == .flatTipTeeth ? "平舌不捲" : (spec.tongue == .curlRetroflex ? "舌尖捲起" : "側面嘴形")
        ctx.draw(
            Text(cueLabel)
                .font(.system(size: 11 * s, weight: .bold, design: .rounded))
                .foregroundStyle(AppTheme.mutedText),
            at: p(66, 182)
        )
    }
}
