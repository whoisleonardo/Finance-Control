import Foundation
import SwiftData

enum BudgetCalculator {

    static func monthRange(for date: Date) -> (start: Date, end: Date) {
        var cal = Calendar.current
        cal.locale = Locale(identifier: "pt_BR")
        let comps = cal.dateComponents([.year, .month], from: date)
        let start = cal.date(from: comps)!
        let end   = cal.date(byAdding: DateComponents(month: 1, second: -1), to: start)!
        return (start, end)
    }

    static func spent(in bucket: Budget50_30_20, month: Date, context: ModelContext) -> Decimal {
        let (start, end) = monthRange(for: month)
        let raw = bucket.rawValue
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate<Transaction> { t in
                t.kind == "expense" && t.bucket == raw && t.date >= start && t.date <= end
            }
        )
        return ((try? context.fetch(descriptor)) ?? []).reduce(.zero) { $0 + $1.amount }
    }

    static func remaining(in bucket: Budget50_30_20, month: Date,
                          income: Decimal, context: ModelContext) -> Decimal {
        let limit = income * Decimal(bucket.percentage)
        return limit - spent(in: bucket, month: month, context: context)
    }

    static func forecastNext12Months(context: ModelContext) -> [Date: Decimal] {
        let cal = Calendar.current
        let today = Date()
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate<Transaction> { t in
                t.installmentPlanID != nil && t.kind == "expense"
            }
        )
        let installmentTxs = (try? context.fetch(descriptor)) ?? []
        var result: [Date: Decimal] = [:]
        for offset in 0..<12 {
            let month = cal.date(byAdding: .month, value: offset, to: today)!
            let (start, end) = monthRange(for: month)
            result[month] = installmentTxs
                .filter { $0.date >= start && $0.date <= end }
                .reduce(.zero) { $0 + $1.amount }
        }
        return result
    }

    static func score(month: Date, income: Decimal, context: ModelContext) -> Int {
        guard income > 0 else { return 0 }
        var total = 0
        for bucket in [Budget50_30_20.needs, .wants, .save] {
            let limit = income * Decimal(bucket.percentage)
            let used  = spent(in: bucket, month: month, context: context)
            guard limit > 0 else { continue }
            let ratio = Double(truncating: (used / limit) as NSDecimalNumber)
            total += ratio <= 1.0 ? 33 : ratio <= 1.2 ? 15 : 0
        }
        return min(100, total)
    }
}
