import Foundation
import Combine

public final class YearProgressState: ObservableObject {
    @Published public var percentage: Double
    @Published public var percentageString: String
    @Published public var daysElapsed: Int
    @Published public var daysRemaining: Int
    @Published public var currentYear: Int

    private var timer: Timer?

    public init() {
        percentage      = YearCalculator.percentage()
        percentageString = YearCalculator.percentageString()
        daysElapsed     = YearCalculator.daysElapsed()
        daysRemaining   = YearCalculator.daysRemaining()
        currentYear     = YearCalculator.currentYear()

        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.refresh()
        }
    }

    private func refresh() {
        percentage      = YearCalculator.percentage()
        percentageString = YearCalculator.percentageString()
        daysElapsed     = YearCalculator.daysElapsed()
        daysRemaining   = YearCalculator.daysRemaining()
        currentYear     = YearCalculator.currentYear()
    }

    deinit { timer?.invalidate() }
}
