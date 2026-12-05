import Foundation

public enum ThingyanCalculator {
    public static func thingyan(for myanmarYear: Int) -> ThingyanInfo {
        let atatJDN = CalendarConstants.solarYear * Double(myanmarYear) + CalendarConstants.myanmarEpoch
        let akyaJDN = myanmarYear >= CalendarConstants.thirdEraStart
            ? atatJDN - 2.169918982
            : atatJDN - 2.1675

        let akyaInt = Int(akyaJDN.rounded())
        let atatInt = Int(atatJDN.rounded())

        let akyo = JulianDate.julianToGregorian(akyaInt - 1)
        let akya = JulianDate.julianToGregorian(akyaInt)
        let atat = JulianDate.julianToGregorian(atatInt)
        let newYearDay = JulianDate.julianToGregorian(atatInt + 1)

        var akyat: [GregorianDate] = []
        if atatInt - akyaInt > 1 {
            for j in (akyaInt + 1)..<atatInt {
                akyat.append(JulianDate.julianToGregorian(j))
            }
        }

        return ThingyanInfo(
            myanmarYear: myanmarYear,
            akyo: akyo,
            akya: akya,
            akyat: akyat,
            atat: atat,
            newYearDay: newYearDay,
            akyaTime: JulianDate.julianToUTCDate(akyaJDN),
            atatTime: JulianDate.julianToUTCDate(atatJDN)
        )
    }

    /// Returns the next upcoming Thingyan (target Myanmar year, Akya date, days remaining from `from`).
    public static func nextThingyanCountdown(from gregorian: GregorianDate) -> (targetYear: Int, akya: GregorianDate, newYearDay: GregorianDate, daysRemaining: Int) {
        let todayJDN = JulianDate.gregorianToJulian(gregorian)
        let currentMM = CalendarEngine.myanmarDate(from: gregorian)
        var targetYear = currentMM.year + 1
        var info = thingyan(for: targetYear)
        var akyaJDN = JulianDate.gregorianToJulian(info.akya)

        if akyaJDN < todayJDN {
            targetYear += 1
            info = thingyan(for: targetYear)
            akyaJDN = JulianDate.gregorianToJulian(info.akya)
        } else {
            // Check if current year's Thingyan hasn't happened yet
            let thisYearInfo = thingyan(for: currentMM.year)
            let thisAkyaJDN = JulianDate.gregorianToJulian(thisYearInfo.akya)
            if thisAkyaJDN >= todayJDN {
                targetYear = currentMM.year
                info = thisYearInfo
                akyaJDN = thisAkyaJDN
            }
        }

        return (targetYear, info.akya, info.newYearDay, max(0, akyaJDN - todayJDN))
    }
}
