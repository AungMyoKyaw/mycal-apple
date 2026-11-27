import Foundation

public enum CalendarConstants {
    public static let solarYear: Double = 1_577_917_828.0 / 4_320_000.0
    public static let myanmarEpoch: Double = 1_954_168.050623
    public static let thirdEraStart: Int = 1312
    public static let lunarMonth: Double = 1_577_917_828.0 / 53_433_336.0
    public static let kaliYuga: Int = 3739

    public enum ThirdEra {
        public static let ta: Double = 3.630567
        public static let tw: Double = 22.2694539
        public static let wo: Double = -0.5
    }

    public enum SecondEra {
        public static let ta: Double = 7.261134
        public static let tw: Double = 25.90002
        public static let wo: Double = -1.0
    }

    public enum FirstEra {
        public static let ta: Double = 11.799343
        public static let wo1: Double = -1.1
        public static let wo2: Double = -0.85
    }

    public struct EraExceptions: Sendable {
        public let begin: Int
        public let end: Int
        public let fme: [Int: Int]
        public let wte: [Int: Int]
    }

    private static let era1_1 = EraExceptions(
        begin: 0,
        end: 797,
        fme: [
            205: 1, 246: 1, 471: 1, 572: -1, 651: 1,
            653: 2, 656: 1, 672: 1, 729: 1, 767: -1
        ],
        wte: [:]
    )

    private static let era1_2 = EraExceptions(
        begin: 798,
        end: 1099,
        fme: [
            813: -1, 849: -1, 851: -1, 854: -1, 927: -1,
            933: -1, 936: -1, 938: -1, 949: -1, 952: -1,
            963: -1, 968: -1, 1039: -1
        ],
        wte: [:]
    )

    private static let era1_3 = EraExceptions(
        begin: 1100,
        end: 1216,
        fme: [
            1120: 1, 1126: -1, 1150: 1, 1172: -1, 1207: 1
        ],
        wte: [
            1201: 1, 1202: 0
        ]
    )

    private static let era2 = EraExceptions(
        begin: 1217,
        end: 1311,
        fme: [
            1234: 1, 1261: -1
        ],
        wte: [
            1263: 1, 1264: 0
        ]
    )

    private static let era3 = EraExceptions(
        begin: 1312,
        end: 9999,
        fme: [
            1377: 1
        ],
        wte: [
            1344: 1, 1345: 0
        ]
    )

    public static func exceptions(for myanmarYear: Int) -> EraExceptions {
        if myanmarYear <= era1_1.end { return era1_1 }
        if myanmarYear <= era1_2.end { return era1_2 }
        if myanmarYear <= era1_3.end { return era1_3 }
        if myanmarYear <= era2.end { return era2 }
        return era3
    }
}
