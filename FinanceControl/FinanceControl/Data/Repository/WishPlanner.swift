import Foundation

struct ProjectionPoint: Identifiable {
    let id = UUID()
    let month: Date
    let accumulated: Decimal
    let pct: Double
}

struct WishPlan {
    let monthly: Decimal
    let remaining: Decimal
    let months: Int
    let pctOfIncome: Double
    let finishDate: Date
    let pace: SavingPace
}

struct WishPlanner {
    let monthlyIncome: Decimal
    let savePct: Double

    var saveBucket: Decimal { monthlyIncome * Decimal(savePct) }

    func plan(for wish: Wish, pace: SavingPace? = nil) -> WishPlan {
        let p = pace ?? wish.pace
        let monthly = saveBucket * Decimal(p.pctOfSave)
        let remaining = max(0, wish.value - wish.saved)
        let months: Int
        if remaining == 0 || monthly == 0 {
            months = 0
        } else {
            months = Int(ceil(NSDecimalNumber(decimal: remaining / monthly).doubleValue))
        }
        let pctOfIncome = monthlyIncome > 0
            ? NSDecimalNumber(decimal: monthly / monthlyIncome).doubleValue * 100
            : 0
        let finishDate = Calendar.current
            .date(byAdding: .month, value: months, to: Date()) ?? Date()
        return WishPlan(
            monthly: monthly, remaining: remaining, months: months,
            pctOfIncome: pctOfIncome, finishDate: finishDate, pace: p
        )
    }

    func totalCommitment(for wishes: [Wish]) -> Decimal {
        wishes.reduce(.zero) { $0 + plan(for: $1).monthly }
    }

    func isOvercommitted(_ wishes: [Wish]) -> Bool {
        totalCommitment(for: wishes) > saveBucket
    }

    // Up to 18 monthly data points for the area chart.
    func projection(for wish: Wish, pace: SavingPace? = nil) -> [ProjectionPoint] {
        let p = plan(for: wish, pace: pace)
        guard p.monthly > 0, p.months > 0 else { return [] }
        let totalMonths = min(p.months, 18)
        let cal = Calendar.current
        let now = Date()
        return (1...totalMonths).map { i in
            let accumulated = min(wish.saved + p.monthly * Decimal(i), wish.value)
            let pct = wish.value > 0
                ? min(100.0, NSDecimalNumber(decimal: accumulated / wish.value).doubleValue * 100)
                : 100.0
            let month = cal.date(byAdding: .month, value: i, to: now) ?? now
            return ProjectionPoint(month: month, accumulated: accumulated, pct: pct)
        }
    }
}
