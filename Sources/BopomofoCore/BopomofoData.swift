import Foundation

/// Complete dataset of all 37 Bopomofo (Zhuyin) symbols with polished everyday
/// kid-friendly Traditional Chinese words (Taiwan MOE pronunciation) and
/// canonical normalized stroke-order guides.
public enum BopomofoData {

    public static let all: [BopomofoEntry] = [
        // MARK: - 聲母 (21 Initials)

        BopomofoEntry(
            order: 1,
            symbol: "ㄅ",
            category: .initial,
            groupTitle: "雙唇音與唇齒音",
            word: "爸爸",
            syllables: [
                ZhuyinSyllable(hanzi: "爸", symbols: ["ㄅ", "ㄚ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "爸", symbols: ["ㄅ", "ㄚ"], tone: "˙")
            ],
            wordCategory: "家人稱謂",
            emoji: "👨",
            speakCue: "ㄅ，爸爸",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.38, 0.21),
                        StrokePoint(0.29, 0.42),
                        StrokePoint(0.71, 0.37),
                        StrokePoint(0.61, 0.77),
                        StrokePoint(0.47, 0.71)
                    ],
                    hint: "一筆寫完：從左上斜撇一小段，向右橫過去，再往下彎並向左勾起來"
                )
            ]
        ),
        BopomofoEntry(
            order: 2,
            symbol: "ㄆ",
            category: .initial,
            groupTitle: "雙唇音與唇齒音",
            word: "泡泡",
            syllables: [
                ZhuyinSyllable(hanzi: "泡", symbols: ["ㄆ", "ㄠ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "泡", symbols: ["ㄆ", "ㄠ"], tone: "ˋ")
            ],
            wordCategory: "日常童趣",
            emoji: "🫧",
            speakCue: "ㄆ，泡泡",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.375, 0.211),
                        StrokePoint(0.352, 0.344),
                        StrokePoint(0.680, 0.344),
                        StrokePoint(0.602, 0.516),
                        StrokePoint(0.453, 0.656),
                        StrokePoint(0.289, 0.758)
                    ],
                    hint: "先從上方偏左往下折向右橫，再向左下方撇下來"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.344, 0.477),
                        StrokePoint(0.555, 0.617),
                        StrokePoint(0.711, 0.742)
                    ],
                    hint: "再從左邊中間向右下方點一長點（不捺）"
                )
            ]
        ),
        BopomofoEntry(
            order: 3,
            symbol: "ㄇ",
            category: .initial,
            groupTitle: "雙唇音與唇齒音",
            word: "媽媽",
            syllables: [
                ZhuyinSyllable(hanzi: "媽", symbols: ["ㄇ", "ㄚ"], tone: ""),
                ZhuyinSyllable(hanzi: "媽", symbols: ["ㄇ", "ㄚ"], tone: "˙")
            ],
            wordCategory: "家人稱謂",
            emoji: "👩",
            speakCue: "ㄇ，媽媽",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.24, 0.24),
                        StrokePoint(0.24, 0.78)
                    ],
                    hint: "先畫左邊直直往下的豎"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.24, 0.24),
                        StrokePoint(0.76, 0.24),
                        StrokePoint(0.76, 0.78)
                    ],
                    hint: "從左上向右橫過去，再直直往下"
                )
            ]
        ),
        BopomofoEntry(
            order: 4,
            symbol: "ㄈ",
            category: .initial,
            groupTitle: "雙唇音與唇齒音",
            word: "飯糰",
            syllables: [
                ZhuyinSyllable(hanzi: "飯", symbols: ["ㄈ", "ㄢ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "糰", symbols: ["ㄊ", "ㄨ", "ㄢ"], tone: "ˊ")
            ],
            wordCategory: "美味食物",
            emoji: "🍙",
            speakCue: "ㄈ，飯糰",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.24, 0.24),
                        StrokePoint(0.76, 0.24)
                    ],
                    hint: "先畫上面由左向右的橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.26, 0.24),
                        StrokePoint(0.26, 0.76),
                        StrokePoint(0.76, 0.76)
                    ],
                    hint: "從左上往下豎，再向右橫過去"
                )
            ]
        ),
        BopomofoEntry(
            order: 5,
            symbol: "ㄉ",
            category: .initial,
            groupTitle: "舌尖音",
            word: "蛋糕",
            syllables: [
                ZhuyinSyllable(hanzi: "蛋", symbols: ["ㄉ", "ㄢ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "糕", symbols: ["ㄍ", "ㄠ"], tone: "")
            ],
            wordCategory: "美味點心",
            emoji: "🎂",
            speakCue: "ㄉ，蛋糕",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.35, 0.23),
                        StrokePoint(0.31, 0.38),
                        StrokePoint(0.71, 0.38),
                        StrokePoint(0.70, 0.65),
                        StrokePoint(0.62, 0.75),
                        StrokePoint(0.51, 0.75)
                    ],
                    hint: "先從左上往下寫一小段，向右橫折往下，最後向左彎勾"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.49, 0.38),
                        StrokePoint(0.44, 0.52),
                        StrokePoint(0.37, 0.65),
                        StrokePoint(0.28, 0.75)
                    ],
                    hint: "再從橫線中間向左下方彎撇下來"
                )
            ]
        ),
        BopomofoEntry(
            order: 6,
            symbol: "ㄊ",
            category: .initial,
            groupTitle: "舌尖音",
            word: "太陽",
            syllables: [
                ZhuyinSyllable(hanzi: "太", symbols: ["ㄊ", "ㄞ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "陽", symbols: ["ㄧ", "ㄤ"], tone: "ˊ")
            ],
            wordCategory: "自然天地",
            emoji: "☀️",
            speakCue: "ㄊ，太陽",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.24, 0.32),
                        StrokePoint(0.76, 0.32)
                    ],
                    hint: "先畫上面由左向右的橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.48, 0.16),
                        StrokePoint(0.30, 0.72),
                        StrokePoint(0.72, 0.64)
                    ],
                    hint: "從中間偏上左下撇下來，再向右橫"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.64, 0.48),
                        StrokePoint(0.78, 0.80)
                    ],
                    hint: "最後在右下角點一筆"
                )
            ]
        ),
        BopomofoEntry(
            order: 7,
            symbol: "ㄋ",
            category: .initial,
            groupTitle: "舌尖音",
            word: "奶奶",
            syllables: [
                ZhuyinSyllable(hanzi: "奶", symbols: ["ㄋ", "ㄞ"], tone: "ˇ"),
                ZhuyinSyllable(hanzi: "奶", symbols: ["ㄋ", "ㄞ"], tone: "˙")
            ],
            wordCategory: "家人稱謂",
            emoji: "👵",
            speakCue: "ㄋ，奶奶",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.27, 0.25),
                        StrokePoint(0.68, 0.25),
                        StrokePoint(0.55, 0.44),
                        StrokePoint(0.70, 0.44),
                        StrokePoint(0.65, 0.71),
                        StrokePoint(0.56, 0.76),
                        StrokePoint(0.47, 0.73)
                    ],
                    hint: "一筆寫完：橫、斜折、再橫折往下圓弧勾起"
                )
            ]
        ),
        BopomofoEntry(
            order: 8,
            symbol: "ㄌ",
            category: .initial,
            groupTitle: "舌尖音",
            word: "拉麵",
            syllables: [
                ZhuyinSyllable(hanzi: "拉", symbols: ["ㄌ", "ㄚ"], tone: ""),
                ZhuyinSyllable(hanzi: "麵", symbols: ["ㄇ", "ㄧ", "ㄢ"], tone: "ˋ")
            ],
            wordCategory: "美味食物",
            emoji: "🍜",
            speakCue: "ㄌ，拉麵",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.35, 0.23),
                        StrokePoint(0.31, 0.39),
                        StrokePoint(0.71, 0.39),
                        StrokePoint(0.70, 0.65),
                        StrokePoint(0.63, 0.75),
                        StrokePoint(0.51, 0.75)
                    ],
                    hint: "先從左上往下寫一小段，向右橫折往下，最後向左彎勾"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.54, 0.22),
                        StrokePoint(0.49, 0.42),
                        StrokePoint(0.41, 0.58),
                        StrokePoint(0.29, 0.75)
                    ],
                    hint: "再從上方穿過橫線向左下方撇下來"
                )
            ]
        ),
        BopomofoEntry(
            order: 9,
            symbol: "ㄍ",
            category: .initial,
            groupTitle: "舌根音",
            word: "哥哥",
            syllables: [
                ZhuyinSyllable(hanzi: "哥", symbols: ["ㄍ", "ㄜ"], tone: ""),
                ZhuyinSyllable(hanzi: "哥", symbols: ["ㄍ", "ㄜ"], tone: "˙")
            ],
            wordCategory: "家人稱謂",
            emoji: "👦",
            speakCue: "ㄍ，哥哥",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.46, 0.18),
                        StrokePoint(0.24, 0.50),
                        StrokePoint(0.46, 0.80)
                    ],
                    hint: "先寫左邊：左下撇再右下折"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.74, 0.18),
                        StrokePoint(0.52, 0.50),
                        StrokePoint(0.74, 0.80)
                    ],
                    hint: "再寫右邊：跟左邊一樣的尖角"
                )
            ]
        ),
        BopomofoEntry(
            order: 10,
            symbol: "ㄎ",
            category: .initial,
            groupTitle: "舌根音",
            word: "恐龍",
            syllables: [
                ZhuyinSyllable(hanzi: "恐", symbols: ["ㄎ", "ㄨ", "ㄥ"], tone: "ˇ"),
                ZhuyinSyllable(hanzi: "龍", symbols: ["ㄌ", "ㄨ", "ㄥ"], tone: "ˊ")
            ],
            wordCategory: "可愛動物",
            emoji: "🦖",
            speakCue: "ㄎ，恐龍",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.24, 0.26),
                        StrokePoint(0.76, 0.26)
                    ],
                    hint: "先畫上面由左向右的長橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.41, 0.26),
                        StrokePoint(0.33, 0.49),
                        StrokePoint(0.70, 0.49),
                        StrokePoint(0.62, 0.77),
                        StrokePoint(0.47, 0.71)
                    ],
                    hint: "往下斜一點，向右橫再往下勾起來"
                )
            ]
        ),
        BopomofoEntry(
            order: 11,
            symbol: "ㄏ",
            category: .initial,
            groupTitle: "舌根音",
            word: "喝水",
            syllables: [
                ZhuyinSyllable(hanzi: "喝", symbols: ["ㄏ", "ㄜ"], tone: ""),
                ZhuyinSyllable(hanzi: "水", symbols: ["ㄕ", "ㄨ", "ㄟ"], tone: "ˇ")
            ],
            wordCategory: "日常動作",
            emoji: "🥤",
            speakCue: "ㄏ，喝水",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.28, 0.24),
                        StrokePoint(0.76, 0.24)
                    ],
                    hint: "先畫上面由左向右的橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.30, 0.24),
                        StrokePoint(0.28, 0.56),
                        StrokePoint(0.20, 0.80)
                    ],
                    hint: "從左上角往下再向左下撇"
                )
            ]
        ),
        BopomofoEntry(
            order: 12,
            symbol: "ㄐ",
            category: .initial,
            groupTitle: "舌面音",
            word: "積木",
            syllables: [
                ZhuyinSyllable(hanzi: "積", symbols: ["ㄐ", "ㄧ"], tone: ""),
                ZhuyinSyllable(hanzi: "木", symbols: ["ㄇ", "ㄨ"], tone: "ˋ")
            ],
            wordCategory: "益智玩具",
            emoji: "🧱",
            speakCue: "ㄐ，積木",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.34, 0.25),
                        StrokePoint(0.34, 0.64),
                        StrokePoint(0.66, 0.53)
                    ],
                    hint: "先往下豎，再向右上提過去"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.62, 0.22),
                        StrokePoint(0.62, 0.77)
                    ],
                    hint: "再畫右邊直直往下的長豎"
                )
            ]
        ),
        BopomofoEntry(
            order: 13,
            symbol: "ㄑ",
            category: .initial,
            groupTitle: "舌面音",
            word: "氣球",
            syllables: [
                ZhuyinSyllable(hanzi: "氣", symbols: ["ㄑ", "ㄧ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "球", symbols: ["ㄑ", "ㄧ", "ㄡ"], tone: "ˊ")
            ],
            wordCategory: "童年玩具",
            emoji: "🎈",
            speakCue: "ㄑ，氣球",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.58, 0.18),
                        StrokePoint(0.30, 0.50),
                        StrokePoint(0.64, 0.82)
                    ],
                    hint: "一筆寫完：先向左下撇，再向右下折"
                )
            ]
        ),
        BopomofoEntry(
            order: 14,
            symbol: "ㄒ",
            category: .initial,
            groupTitle: "舌面音",
            word: "西瓜",
            syllables: [
                ZhuyinSyllable(hanzi: "西", symbols: ["ㄒ", "ㄧ"], tone: ""),
                ZhuyinSyllable(hanzi: "瓜", symbols: ["ㄍ", "ㄨ", "ㄚ"], tone: "")
            ],
            wordCategory: "香甜水果",
            emoji: "🍉",
            speakCue: "ㄒ，西瓜",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.20, 0.24),
                        StrokePoint(0.80, 0.24)
                    ],
                    hint: "先畫上面由左向右的橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.50, 0.24),
                        StrokePoint(0.50, 0.82)
                    ],
                    hint: "再從中間直直往下畫一豎"
                )
            ]
        ),
        BopomofoEntry(
            order: 15,
            symbol: "ㄓ",
            category: .initial,
            groupTitle: "翹舌音",
            word: "蜘蛛",
            syllables: [
                ZhuyinSyllable(hanzi: "蜘", symbols: ["ㄓ"], tone: ""),
                ZhuyinSyllable(hanzi: "蛛", symbols: ["ㄓ", "ㄨ"], tone: "")
            ],
            wordCategory: "自然昆蟲",
            emoji: "🕷️",
            speakCue: "ㄓ，蜘蛛",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.297, 0.320),
                        StrokePoint(0.297, 0.568),
                        StrokePoint(0.688, 0.568)
                    ],
                    hint: "先從左邊直直往下，再轉彎向右橫過去"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.688, 0.320),
                        StrokePoint(0.688, 0.568)
                    ],
                    hint: "再從右上直直往下畫短豎"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.492, 0.258),
                        StrokePoint(0.492, 0.750)
                    ],
                    hint: "接著從正上方中間直直往下畫長豎"
                ),
                StrokeDefinition(
                    id: 4,
                    points: [
                        StrokePoint(0.266, 0.750),
                        StrokePoint(0.719, 0.750)
                    ],
                    hint: "最後在底部從左向右橫過去"
                )
            ]
        ),
        BopomofoEntry(
            order: 16,
            symbol: "ㄔ",
            category: .initial,
            groupTitle: "翹舌音",
            word: "吃飯",
            syllables: [
                ZhuyinSyllable(hanzi: "吃", symbols: ["ㄔ"], tone: ""),
                ZhuyinSyllable(hanzi: "飯", symbols: ["ㄈ", "ㄢ"], tone: "ˋ")
            ],
            wordCategory: "日常動作",
            emoji: "🍚",
            speakCue: "ㄔ，吃飯",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.58, 0.18),
                        StrokePoint(0.28, 0.44)
                    ],
                    hint: "先寫上面的短撇"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.64, 0.36),
                        StrokePoint(0.24, 0.64)
                    ],
                    hint: "再寫下面長一點的撇"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.52, 0.48),
                        StrokePoint(0.52, 0.84)
                    ],
                    hint: "最後直直往下畫一豎"
                )
            ]
        ),
        BopomofoEntry(
            order: 17,
            symbol: "ㄕ",
            category: .initial,
            groupTitle: "翹舌音",
            word: "獅子",
            syllables: [
                ZhuyinSyllable(hanzi: "獅", symbols: ["ㄕ"], tone: ""),
                ZhuyinSyllable(hanzi: "子", symbols: ["ㄗ"], tone: "˙")
            ],
            wordCategory: "陸地動物",
            emoji: "🦁",
            speakCue: "ㄕ，獅子",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.28, 0.22),
                        StrokePoint(0.72, 0.22),
                        StrokePoint(0.72, 0.44)
                    ],
                    hint: "先寫上面的橫折"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.28, 0.44),
                        StrokePoint(0.72, 0.44)
                    ],
                    hint: "再畫中間由左向右的橫"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.30, 0.22),
                        StrokePoint(0.28, 0.56),
                        StrokePoint(0.20, 0.82)
                    ],
                    hint: "最後從左上往下再向左下撇"
                )
            ]
        ),
        BopomofoEntry(
            order: 18,
            symbol: "ㄖ",
            category: .initial,
            groupTitle: "翹舌音",
            word: "日月",
            syllables: [
                ZhuyinSyllable(hanzi: "日", symbols: ["ㄖ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "月", symbols: ["ㄩ", "ㄝ"], tone: "ˋ")
            ],
            wordCategory: "自然天地",
            emoji: "🌞",
            speakCue: "ㄖ，日月",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.29, 0.25),
                        StrokePoint(0.29, 0.75)
                    ],
                    hint: "先畫左邊直直往下的豎"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.29, 0.25),
                        StrokePoint(0.70, 0.25),
                        StrokePoint(0.70, 0.75)
                    ],
                    hint: "再從左上向右橫折往下"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.41, 0.43),
                        StrokePoint(0.59, 0.54)
                    ],
                    hint: "畫中間斜斜的一小點"
                ),
                StrokeDefinition(
                    id: 4,
                    points: [
                        StrokePoint(0.29, 0.75),
                        StrokePoint(0.70, 0.75)
                    ],
                    hint: "最後把下面的橫封起來"
                )
            ]
        ),
        BopomofoEntry(
            order: 19,
            symbol: "ㄗ",
            category: .initial,
            groupTitle: "平舌音",
            word: "早安",
            syllables: [
                ZhuyinSyllable(hanzi: "早", symbols: ["ㄗ", "ㄠ"], tone: "ˇ"),
                ZhuyinSyllable(hanzi: "安", symbols: ["ㄢ"], tone: "")
            ],
            wordCategory: "日常招呼",
            emoji: "🌤️",
            speakCue: "ㄗ，早安",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.40, 0.27),
                        StrokePoint(0.70, 0.27),
                        StrokePoint(0.68, 0.52),
                        StrokePoint(0.57, 0.55)
                    ],
                    hint: "先由左向右橫折往下，輕輕向左彎"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.40, 0.27),
                        StrokePoint(0.40, 0.77)
                    ],
                    hint: "再從左上直直往下畫長豎"
                )
            ]
        ),
        BopomofoEntry(
            order: 20,
            symbol: "ㄘ",
            category: .initial,
            groupTitle: "平舌音",
            word: "草莓",
            syllables: [
                ZhuyinSyllable(hanzi: "草", symbols: ["ㄘ", "ㄠ"], tone: "ˇ"),
                ZhuyinSyllable(hanzi: "莓", symbols: ["ㄇ", "ㄟ"], tone: "ˊ")
            ],
            wordCategory: "美味水果",
            emoji: "🍓",
            speakCue: "ㄘ，草莓",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.26, 0.34),
                        StrokePoint(0.74, 0.34)
                    ],
                    hint: "先畫橫線"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.46, 0.16),
                        StrokePoint(0.30, 0.58),
                        StrokePoint(0.74, 0.52),
                        StrokePoint(0.60, 0.82)
                    ],
                    hint: "從上方往下撇，向右折再彎下來"
                )
            ]
        ),
        BopomofoEntry(
            order: 21,
            symbol: "ㄙ",
            category: .initial,
            groupTitle: "平舌音",
            word: "森林",
            syllables: [
                ZhuyinSyllable(hanzi: "森", symbols: ["ㄙ", "ㄣ"], tone: ""),
                ZhuyinSyllable(hanzi: "林", symbols: ["ㄌ", "ㄧ", "ㄣ"], tone: "ˊ")
            ],
            wordCategory: "自然環境",
            emoji: "🌲",
            speakCue: "ㄙ，森林",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.52, 0.18),
                        StrokePoint(0.26, 0.72),
                        StrokePoint(0.74, 0.68)
                    ],
                    hint: "先左下撇，再向右折過去"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.64, 0.50),
                        StrokePoint(0.78, 0.80)
                    ],
                    hint: "最後在右邊點一筆"
                )
            ]
        ),

        // MARK: - 介符 (3 Medials)

        BopomofoEntry(
            order: 22,
            symbol: "ㄧ",
            category: .medial,
            groupTitle: "介符",
            word: "衣服",
            syllables: [
                ZhuyinSyllable(hanzi: "衣", symbols: ["ㄧ"], tone: ""),
                ZhuyinSyllable(hanzi: "服", symbols: ["ㄈ", "ㄨ"], tone: "ˊ")
            ],
            wordCategory: "生活穿著",
            emoji: "👕",
            speakCue: "ㄧ，衣服",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.18, 0.50),
                        StrokePoint(0.82, 0.50)
                    ],
                    hint: "由左向右平平地畫一橫"
                )
            ]
        ),
        BopomofoEntry(
            order: 23,
            symbol: "ㄨ",
            category: .medial,
            groupTitle: "介符",
            word: "烏龜",
            syllables: [
                ZhuyinSyllable(hanzi: "烏", symbols: ["ㄨ"], tone: ""),
                ZhuyinSyllable(hanzi: "龜", symbols: ["ㄍ", "ㄨ", "ㄟ"], tone: "")
            ],
            wordCategory: "可愛動物",
            emoji: "🐢",
            speakCue: "ㄨ，烏龜",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.74, 0.22),
                        StrokePoint(0.24, 0.78)
                    ],
                    hint: "先從右上向左下撇"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.26, 0.22),
                        StrokePoint(0.76, 0.78)
                    ],
                    hint: "再從左上向右下捺，打個漂亮的叉"
                )
            ]
        ),
        BopomofoEntry(
            order: 24,
            symbol: "ㄩ",
            category: .medial,
            groupTitle: "介符",
            word: "雨傘",
            syllables: [
                ZhuyinSyllable(hanzi: "雨", symbols: ["ㄩ"], tone: "ˇ"),
                ZhuyinSyllable(hanzi: "傘", symbols: ["ㄙ", "ㄢ"], tone: "ˇ")
            ],
            wordCategory: "雨天用具",
            emoji: "☂️",
            speakCue: "ㄩ，雨傘",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.24, 0.24),
                        StrokePoint(0.24, 0.76),
                        StrokePoint(0.76, 0.76)
                    ],
                    hint: "先畫左邊的豎，再向右橫過去"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.76, 0.24),
                        StrokePoint(0.76, 0.76)
                    ],
                    hint: "最後補上右邊往下的豎"
                )
            ]
        ),

        // MARK: - 韻母 (13 Finals)

        BopomofoEntry(
            order: 25,
            symbol: "ㄚ",
            category: .final,
            groupTitle: "單韻母",
            word: "阿姨",
            syllables: [
                ZhuyinSyllable(hanzi: "阿", symbols: ["ㄚ"], tone: ""),
                ZhuyinSyllable(hanzi: "姨", symbols: ["ㄧ"], tone: "ˊ")
            ],
            wordCategory: "家人稱謂",
            emoji: "👩‍🦱",
            speakCue: "ㄚ，阿姨",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.28, 0.24),
                        StrokePoint(0.46, 0.48)
                    ],
                    hint: "先在左上角向右下方點一撇"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.72, 0.22),
                        StrokePoint(0.50, 0.50)
                    ],
                    hint: "再從右上角向左下撇到中間"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.50, 0.48),
                        StrokePoint(0.50, 0.82)
                    ],
                    hint: "最後從中間直直往下畫一豎"
                )
            ]
        ),
        BopomofoEntry(
            order: 26,
            symbol: "ㄛ",
            category: .final,
            groupTitle: "單韻母",
            word: "婆婆",
            syllables: [
                ZhuyinSyllable(hanzi: "婆", symbols: ["ㄆ", "ㄛ"], tone: "ˊ"),
                ZhuyinSyllable(hanzi: "婆", symbols: ["ㄆ", "ㄛ"], tone: "˙")
            ],
            wordCategory: "家人稱謂",
            emoji: "👵",
            speakCue: "ㄛ，婆婆",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.28, 0.28),
                        StrokePoint(0.72, 0.28)
                    ],
                    hint: "先畫上面由左向右的橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.50, 0.28),
                        StrokePoint(0.46, 0.44),
                        StrokePoint(0.32, 0.53),
                        StrokePoint(0.31, 0.68),
                        StrokePoint(0.42, 0.75),
                        StrokePoint(0.63, 0.75),
                        StrokePoint(0.73, 0.64)
                    ],
                    hint: "從中間折向左邊，再圓圓地往下彎向右勾起"
                )
            ]
        ),
        BopomofoEntry(
            order: 27,
            symbol: "ㄜ",
            category: .final,
            groupTitle: "單韻母",
            word: "白鵝",
            syllables: [
                ZhuyinSyllable(hanzi: "白", symbols: ["ㄅ", "ㄞ"], tone: "ˊ"),
                ZhuyinSyllable(hanzi: "鵝", symbols: ["ㄜ"], tone: "ˊ")
            ],
            wordCategory: "可愛動物",
            emoji: "🦢",
            speakCue: "ㄜ，白鵝",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.242, 0.320),
                        StrokePoint(0.758, 0.320)
                    ],
                    hint: "先畫上面由左向右的橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.516, 0.218),
                        StrokePoint(0.516, 0.450),
                        StrokePoint(0.383, 0.475),
                        StrokePoint(0.320, 0.600),
                        StrokePoint(0.355, 0.720),
                        StrokePoint(0.469, 0.762),
                        StrokePoint(0.648, 0.670)
                    ],
                    hint: "從上方直直往下穿過橫線，向左圓彎再向右勾起"
                )
            ]
        ),
        BopomofoEntry(
            order: 28,
            symbol: "ㄝ",
            category: .final,
            groupTitle: "單韻母",
            word: "椰子",
            syllables: [
                ZhuyinSyllable(hanzi: "椰", symbols: ["ㄧ", "ㄝ"], tone: "ˊ"),
                ZhuyinSyllable(hanzi: "子", symbols: ["ㄗ"], tone: "˙")
            ],
            wordCategory: "熱帶水果",
            emoji: "🥥",
            speakCue: "ㄝ，椰子",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.22, 0.44),
                        StrokePoint(0.76, 0.44)
                    ],
                    hint: "先畫中間由左向右的長橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.61, 0.24),
                        StrokePoint(0.61, 0.62)
                    ],
                    hint: "再畫右邊往下的短豎"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.35, 0.27),
                        StrokePoint(0.35, 0.73),
                        StrokePoint(0.73, 0.73)
                    ],
                    hint: "最後從左邊往下豎，再向右橫過去"
                )
            ]
        ),
        BopomofoEntry(
            order: 29,
            symbol: "ㄞ",
            category: .final,
            groupTitle: "複韻母",
            word: "愛心",
            syllables: [
                ZhuyinSyllable(hanzi: "愛", symbols: ["ㄞ"], tone: "ˋ"),
                ZhuyinSyllable(hanzi: "心", symbols: ["ㄒ", "ㄧ", "ㄣ"], tone: "")
            ],
            wordCategory: "溫暖情感",
            emoji: "❤️",
            speakCue: "ㄞ，愛心",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.25, 0.27),
                        StrokePoint(0.74, 0.27)
                    ],
                    hint: "先畫上面由左向右的橫"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.36, 0.27),
                        StrokePoint(0.32, 0.49),
                        StrokePoint(0.70, 0.48),
                        StrokePoint(0.61, 0.77)
                    ],
                    hint: "從左邊折向右橫，再向左下方斜寫下來"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.52, 0.27),
                        StrokePoint(0.38, 0.56),
                        StrokePoint(0.26, 0.76)
                    ],
                    hint: "最後從中間向左下方撇下來"
                )
            ]
        ),
        BopomofoEntry(
            order: 30,
            symbol: "ㄟ",
            category: .final,
            groupTitle: "複韻母",
            word: "黑白",
            syllables: [
                ZhuyinSyllable(hanzi: "黑", symbols: ["ㄏ", "ㄟ"], tone: ""),
                ZhuyinSyllable(hanzi: "白", symbols: ["ㄅ", "ㄞ"], tone: "ˊ")
            ],
            wordCategory: "顏色對比",
            emoji: "⚫",
            speakCue: "ㄟ，黑白",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.29, 0.29),
                        StrokePoint(0.44, 0.28),
                        StrokePoint(0.56, 0.48),
                        StrokePoint(0.74, 0.74)
                    ],
                    hint: "一筆寫完：輕輕往右微平，再向右下斜長地滑下去"
                )
            ]
        ),
        BopomofoEntry(
            order: 31,
            symbol: "ㄠ",
            category: .final,
            groupTitle: "複韻母",
            word: "貓咪",
            syllables: [
                ZhuyinSyllable(hanzi: "貓", symbols: ["ㄇ", "ㄠ"], tone: ""),
                ZhuyinSyllable(hanzi: "咪", symbols: ["ㄇ", "ㄧ"], tone: "")
            ],
            wordCategory: "可愛動物",
            emoji: "🐱",
            speakCue: "ㄠ，貓咪",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.50, 0.18),
                        StrokePoint(0.28, 0.46),
                        StrokePoint(0.54, 0.44)
                    ],
                    hint: "先寫上面的小撇折"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.64, 0.30),
                        StrokePoint(0.26, 0.74),
                        StrokePoint(0.72, 0.70)
                    ],
                    hint: "再從右上左下撇，向右折過去"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.64, 0.56),
                        StrokePoint(0.78, 0.80)
                    ],
                    hint: "最後在右下角點一筆"
                )
            ]
        ),
        BopomofoEntry(
            order: 32,
            symbol: "ㄡ",
            category: .final,
            groupTitle: "複韻母",
            word: "海鷗",
            syllables: [
                ZhuyinSyllable(hanzi: "海", symbols: ["ㄏ", "ㄞ"], tone: "ˇ"),
                ZhuyinSyllable(hanzi: "鷗", symbols: ["ㄡ"], tone: "")
            ],
            wordCategory: "海洋動物",
            emoji: "🕊️",
            speakCue: "ㄡ，海鷗",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.26, 0.26),
                        StrokePoint(0.72, 0.26),
                        StrokePoint(0.48, 0.54),
                        StrokePoint(0.24, 0.80)
                    ],
                    hint: "先由左向右橫，再向左下方撇下來"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.28, 0.36),
                        StrokePoint(0.52, 0.58),
                        StrokePoint(0.76, 0.80)
                    ],
                    hint: "再從左邊向右下捺過去"
                )
            ]
        ),
        BopomofoEntry(
            order: 33,
            symbol: "ㄢ",
            category: .final,
            groupTitle: "聲隨韻母",
            word: "安全",
            syllables: [
                ZhuyinSyllable(hanzi: "安", symbols: ["ㄢ"], tone: ""),
                ZhuyinSyllable(hanzi: "全", symbols: ["ㄑ", "ㄩ", "ㄢ"], tone: "ˊ")
            ],
            wordCategory: "生活防護",
            emoji: "🛡️",
            speakCue: "ㄢ，安全",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.258, 0.273),
                        StrokePoint(0.665, 0.273),
                        StrokePoint(0.625, 0.492)
                    ],
                    hint: "先由左向右橫過去，再往下折寫短斜豎"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.352, 0.273),
                        StrokePoint(0.328, 0.492),
                        StrokePoint(0.719, 0.492),
                        StrokePoint(0.656, 0.768)
                    ],
                    hint: "再從左邊往下斜一點，向右橫折並向左下方斜寫（不鉤）"
                )
            ]
        ),
        BopomofoEntry(
            order: 34,
            symbol: "ㄣ",
            category: .final,
            groupTitle: "聲隨韻母",
            word: "門牙",
            syllables: [
                ZhuyinSyllable(hanzi: "門", symbols: ["ㄇ", "ㄣ"], tone: "ˊ"),
                ZhuyinSyllable(hanzi: "牙", symbols: ["ㄧ", "ㄚ"], tone: "ˊ")
            ],
            wordCategory: "身體部位",
            emoji: "🦷",
            speakCue: "ㄣ，門牙",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.32, 0.26),
                        StrokePoint(0.28, 0.62),
                        StrokePoint(0.70, 0.46),
                        StrokePoint(0.64, 0.77)
                    ],
                    hint: "一筆寫完：往下微斜，右上折一下再往下"
                )
            ]
        ),
        BopomofoEntry(
            order: 35,
            symbol: "ㄤ",
            category: .final,
            groupTitle: "聲隨韻母",
            word: "陽光",
            syllables: [
                ZhuyinSyllable(hanzi: "陽", symbols: ["ㄧ", "ㄤ"], tone: "ˊ"),
                ZhuyinSyllable(hanzi: "光", symbols: ["ㄍ", "ㄨ", "ㄤ"], tone: "")
            ],
            wordCategory: "自然天地",
            emoji: "🌤️",
            speakCue: "ㄤ，陽光",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.26, 0.35),
                        StrokePoint(0.74, 0.35)
                    ],
                    hint: "先畫橫線"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.50, 0.23),
                        StrokePoint(0.41, 0.55),
                        StrokePoint(0.27, 0.76)
                    ],
                    hint: "從上方穿過中間向左下撇"
                ),
                StrokeDefinition(
                    id: 3,
                    points: [
                        StrokePoint(0.53, 0.35),
                        StrokePoint(0.53, 0.74),
                        StrokePoint(0.74, 0.74),
                        StrokePoint(0.74, 0.63)
                    ],
                    hint: "最後往下畫豎彎鉤"
                )
            ]
        ),
        BopomofoEntry(
            order: 36,
            symbol: "ㄥ",
            category: .final,
            groupTitle: "聲隨韻母",
            word: "燈籠",
            syllables: [
                ZhuyinSyllable(hanzi: "燈", symbols: ["ㄉ", "ㄥ"], tone: ""),
                ZhuyinSyllable(hanzi: "籠", symbols: ["ㄌ", "ㄨ", "ㄥ"], tone: "ˊ")
            ],
            wordCategory: "節慶童趣",
            emoji: "🏮",
            speakCue: "ㄥ，燈籠",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.54, 0.18),
                        StrokePoint(0.26, 0.74),
                        StrokePoint(0.76, 0.70)
                    ],
                    hint: "一筆寫完：先左下撇，再向右平折過去"
                )
            ]
        ),
        BopomofoEntry(
            order: 37,
            symbol: "ㄦ",
            category: .final,
            groupTitle: "捲舌韻母",
            word: "耳朵",
            syllables: [
                ZhuyinSyllable(hanzi: "耳", symbols: ["ㄦ"], tone: "ˇ"),
                ZhuyinSyllable(hanzi: "朵", symbols: ["ㄉ", "ㄨ", "ㄛ"], tone: "ˇ")
            ],
            wordCategory: "身體器官",
            emoji: "👂",
            speakCue: "ㄦ，耳朵",
            strokes: [
                StrokeDefinition(
                    id: 1,
                    points: [
                        StrokePoint(0.38, 0.26),
                        StrokePoint(0.34, 0.56),
                        StrokePoint(0.25, 0.75)
                    ],
                    hint: "先寫左邊往下彎的撇"
                ),
                StrokeDefinition(
                    id: 2,
                    points: [
                        StrokePoint(0.57, 0.24),
                        StrokePoint(0.57, 0.71),
                        StrokePoint(0.64, 0.75),
                        StrokePoint(0.73, 0.75),
                        StrokePoint(0.77, 0.67)
                    ],
                    hint: "再寫右邊往下的豎彎鉤"
                )
            ]
        )
    ]

    public static func entry(for symbol: String) -> BopomofoEntry? {
        all.first { $0.symbol == symbol }
    }

    public static func entries(in category: BopomofoCategory?) -> [BopomofoEntry] {
        guard let category else { return all }
        return all.filter { $0.category == category }
    }
}
