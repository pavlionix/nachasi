import Foundation

public struct YearCalculator {

    public static func percentage(for date: Date = Date()) -> Double {
        let calendar = Calendar.current
        let year = calendar.component(.year, from: date)

        guard
            let start = calendar.date(from: DateComponents(year: year, month: 1, day: 1)),
            let end   = calendar.date(from: DateComponents(year: year + 1, month: 1, day: 1))
        else { return 0 }

        let total   = end.timeIntervalSince(start)
        let elapsed = date.timeIntervalSince(start)
        return max(0, min(100, elapsed / total * 100))
    }

    public static func percentageString(for date: Date = Date()) -> String {
        String(format: "%.1f%%", percentage(for: date))
    }

    public static func daysElapsed(for date: Date = Date()) -> Int {
        Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
    }

    public static func daysRemaining(for date: Date = Date()) -> Int {
        let calendar = Calendar.current
        let yearLength = calendar.range(of: .day, in: .year, for: date)?.count ?? 365
        return yearLength - daysElapsed(for: date)
    }

    public static func currentYear(for date: Date = Date()) -> Int {
        Calendar.current.component(.year, from: date)
    }
}
