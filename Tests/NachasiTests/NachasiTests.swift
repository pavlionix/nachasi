import Foundation
import NachasiCore

// MARK: - Minimal test runner

private var passed = 0
private var failed = 0

private func check(_ condition: Bool, _ message: String) {
    if condition {
        print("  ✓ \(message)")
        passed += 1
    } else {
        print("  ✗ FAIL: \(message)")
        failed += 1
    }
}

private func checkEq<T: Equatable>(_ a: T, _ b: T, _ msg: String) {
    if a == b { print("  ✓ \(msg)"); passed += 1 }
    else       { print("  ✗ FAIL \(msg): got \(a), expected \(b)"); failed += 1 }
}

private func checkApprox(_ a: Double, _ b: Double, accuracy: Double = 1.0, _ msg: String) {
    if abs(a - b) <= accuracy { print("  ✓ \(msg)"); passed += 1 }
    else                      { print("  ✗ FAIL \(msg): got \(a), expected ≈\(b) ±\(accuracy)"); failed += 1 }
}

// MARK: - Helpers

private let cal = Calendar.current

private func date(year: Int, month: Int, day: Int, hour: Int = 0, minute: Int = 0) -> Date {
    cal.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

// MARK: - Tests

func runTests() {
    print("\n=== YearCalculator Tests ===\n")

    // --- percentage ---
    print("percentage(for:)")

    let jan1_2025  = date(year: 2025, month: 1,  day: 1)
    let dec31_2025 = date(year: 2025, month: 12, day: 31, hour: 23, minute: 59)
    let mid_2025   = date(year: 2025, month: 7,  day: 2)
    let mid_2024   = date(year: 2024, month: 7,  day: 2)  // leap year

    checkApprox(YearCalculator.percentage(for: jan1_2025),  0.0,  accuracy: 0.01, "Jan 1 → ~0%")
    checkApprox(YearCalculator.percentage(for: dec31_2025), 100.0, accuracy: 0.1,  "Dec 31 23:59 → ~100%")
    checkApprox(YearCalculator.percentage(for: mid_2025),   50.0,  accuracy: 1.0,  "July 2 → ~50% (normal year)")
    checkApprox(YearCalculator.percentage(for: mid_2024),   50.0,  accuracy: 1.0,  "July 2 → ~50% (leap year)")

    for d in [jan1_2025, mid_2025, dec31_2025] {
        let pct = YearCalculator.percentage(for: d)
        check(pct >= 0 && pct <= 100, "percentage in [0,100] for \(d)")
    }

    // --- percentageString ---
    print("\npercentageString(for:)")
    let s = YearCalculator.percentageString(for: jan1_2025)
    check(s == "0.0%",          "Jan 1 → \"0.0%\"")
    check(s.hasSuffix("%"),     "ends with %")
    check(s.contains("."),      "has decimal point")

    // --- daysElapsed ---
    print("\ndaysElapsed(for:)")
    checkEq(YearCalculator.daysElapsed(for: jan1_2025),                         1,   "Jan 1 → day 1")
    checkEq(YearCalculator.daysElapsed(for: date(year: 2025, month: 2, day: 1)), 32,  "Feb 1 → day 32")
    checkEq(YearCalculator.daysElapsed(for: date(year: 2025, month: 12, day: 31)), 365, "Dec 31 (normal) → day 365")
    checkEq(YearCalculator.daysElapsed(for: date(year: 2024, month: 12, day: 31)), 366, "Dec 31 (leap) → day 366")

    // --- daysRemaining ---
    print("\ndaysRemaining(for:)")
    // remaining = yearLength - elapsed: Jan 1 is day 1, so 365-1=364 remain
    checkEq(YearCalculator.daysRemaining(for: jan1_2025),  364, "Jan 1  → 364 remaining")
    // Dec 31 is day 365, so 365-365=0 remain — today is the last day
    checkEq(YearCalculator.daysRemaining(for: dec31_2025), 0,   "Dec 31 → 0 remaining")

    // --- elapsed + remaining = year length ---
    print("\nelapsed + remaining = year length")
    let normal_d = date(year: 2025, month: 5, day: 15)
    let leap_d   = date(year: 2024, month: 5, day: 15)
    checkEq(YearCalculator.daysElapsed(for: normal_d) + YearCalculator.daysRemaining(for: normal_d), 365, "2025 (normal): elapsed+remaining=365")
    checkEq(YearCalculator.daysElapsed(for: leap_d)   + YearCalculator.daysRemaining(for: leap_d),   366, "2024 (leap):   elapsed+remaining=366")

    // --- currentYear ---
    print("\ncurrentYear(for:)")
    checkEq(YearCalculator.currentYear(for: date(year: 2025, month: 6, day: 1)), 2025, "2025")
    checkEq(YearCalculator.currentYear(for: date(year: 2026, month: 1, day: 1)), 2026, "2026")
}

// MARK: - Entry point

runTests()

print("\n─────────────────────────────")
if failed == 0 {
    print("✅ All \(passed) tests passed")
} else {
    print("❌ \(failed) failed, \(passed) passed")
    exit(1)
}
