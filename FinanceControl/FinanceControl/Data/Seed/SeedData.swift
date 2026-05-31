import Foundation
import SwiftData

enum SeedData {

    static func insertIfNeeded(context: ModelContext) {
        let existing = (try? context.fetch(FetchDescriptor<Account>())) ?? []
        guard existing.isEmpty else { return }

        let account = Account(name: "Conta Principal", type: .checking,
                              balance: 8500, isDefault: true)
        context.insert(account)

        let cats: [(String, String, Budget50_30_20, String)] = [
            ("Alimentação",   "fork.knife",               .needs, "#5B8FD6"),
            ("Moradia",       "house.fill",               .needs, "#5B8FD6"),
            ("Transporte",    "car.fill",                 .needs, "#5B8FD6"),
            ("Saúde",         "heart.fill",               .needs, "#5B8FD6"),
            ("Lazer",         "gamecontroller.fill",      .wants, "#B57FBF"),
            ("Vestuário",     "tshirt.fill",              .wants, "#B57FBF"),
            ("Assinaturas",   "play.rectangle.fill",      .wants, "#B57FBF"),
            ("Poupança",      "banknote.fill",            .save,  "#5BB88A"),
            ("Investimentos", "chart.line.uptrend.xyaxis",.save,  "#5BB88A"),
            ("Tecnologia",    "laptopcomputer",           .wants, "#B57FBF"),
        ]

        var catMap: [String: Category] = [:]
        for (name, sym, bucket, hex) in cats {
            let cat = Category(name: name, sfSymbol: sym, defaultBucket: bucket, colorHex: hex)
            context.insert(cat)
            catMap[name] = cat
        }

        let accID = account.id
        let now   = Date()
        let cal   = Calendar.current

        func date(daysAgo: Int, hour: Int = 12) -> Date {
            let d = cal.date(byAdding: .day, value: -daysAgo, to: now)!
            return cal.date(bySettingHour: hour, minute: 0, second: 0, of: d)!
        }

        let seeded: [(String, Decimal, TransactionKind, Budget50_30_20, String, Int)] = [
            ("Aluguel",    2200, .expense, .needs, "Moradia",     2),
            ("Supermercado", 380, .expense, .needs, "Alimentação", 1),
            ("Uber Eats",   78,  .expense, .wants, "Alimentação", 0),
            ("Netflix",     55,  .expense, .wants, "Assinaturas", 3),
            ("Spotify",     22,  .expense, .wants, "Assinaturas", 3),
            ("Academia",   120,  .expense, .needs, "Saúde",       4),
            ("Salário",   8500,  .income,  .none,  "Poupança",    0),
            ("Farmácia",    89,  .expense, .needs, "Saúde",       1),
        ]

        for (title, amount, kind, bucket, catName, daysAgo) in seeded {
            let catID = catMap[catName]?.id ?? UUID()
            let tx = Transaction(title: title, amount: amount, kind: kind,
                                 bucket: bucket, categoryID: catID,
                                 accountID: accID, date: date(daysAgo: daysAgo))
            context.insert(tx)
        }

        let macCatID = catMap["Tecnologia"]!.id
        let planStart = cal.date(byAdding: .month, value: -1, to: now)!
        try? TransactionRepository.createInstallmentPlan(
            title: "MacBook Pro", total: 4000, count: 10,
            bucket: .wants, categoryID: macCatID,
            accountID: accID, startDate: planStart, context: context
        )

        // Seed wishes
        let techCatID  = catMap["Tecnologia"]?.id ?? UUID()
        let lazerCatID = catMap["Lazer"]?.id      ?? UUID()

        let seedWishes: [(String, Decimal, Decimal, UUID, SavingPace)] = [
            ("iPhone 17 Pro",       9_500, 2_380, techCatID,  .balanced),
            ("Viagem para o Japão", 18_000, 4_200, lazerCatID, .slow),
            ("Notebook novo",       7_800, 6_200, techCatID,  .fast),
        ]
        for (title, value, saved, catID, pace) in seedWishes {
            context.insert(Wish(title: title, value: value, saved: saved,
                                categoryID: catID, pace: pace))
        }

        try? context.save()
    }
}
