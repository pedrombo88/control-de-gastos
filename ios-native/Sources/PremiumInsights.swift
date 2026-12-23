import Foundation

/// Indicadores derivados exclusivamente del registro local de movimientos.
/// No solicita datos a terceros ni afirma identificar ahorros garantizados.
struct PremiumInsights {
    struct BudgetRisk: Identifiable {
        let category: String
        let actual: Int
        let limit: Int
        let projected: Int
        var id: String { category }
    }

    let currentExpenses: Int
    let discretionaryItems: Int
    let classifiedItems: Int
    let unclassifiedItems: Int
    let estimatedMonthlyRecurring: Int
    let forecastMonthExpenses: Int?
    let budgetRisks: [BudgetRisk]

    static func calculate(data: FinanceData,
                          now: Date = Date(),
                          calendar: Calendar = .current) -> PremiumInsights {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "yyyy-MM"
        let month = formatter.string(from: now)
        formatter.dateFormat = "yyyy-MM-dd"
        let today = formatter.string(from: now)
        let dayOfMonth = calendar.component(.day, from: now)
        let daysInMonth = calendar.range(of: .day, in: .month, for: now)?.count ?? 30
        let expenses = data.transactions.filter {
            $0.type == "expense" && $0.date.hasPrefix(month) && $0.date <= today
        }
        let spent = expenses.reduce(0) { $0 + $1.amount }
        let items = expenses.flatMap { $0.receiptItems ?? [] }
        let discretionary = items.filter { $0.necessity == "optional" }
            .reduce(0) { $0 + $1.amount }
        let pending = items.filter { $0.necessity == "pending" }.count
        let classified = items.filter {
            $0.necessity == "necessary" || $0.necessity == "optional"
        }.count

        // Una proyección lineal, no una predicción de certeza ni un cargo pendiente.
        let forecast: Int? = dayOfMonth >= 7 && spent > 0
            ? Int((Double(spent) * Double(daysInMonth) / Double(dayOfMonth)).rounded())
            : nil

        let costs = data.recurring.filter {
            $0.active != false && $0.type == "expense" && $0.start <= today
                && ($0.from == nil || $0.from! <= today)
        }
            .reduce(0.0) { running, rule in
                let monthlyFactor: Double
                switch rule.frequency {
                case "daily": monthlyFactor = 365.25 / 12
                case "weekly": monthlyFactor = 52.18 / 12
                case "monthly": monthlyFactor = 1
                case "yearly": monthlyFactor = 1.0 / 12
                default: monthlyFactor = 0
                }
                return running + Double(rule.amount) * monthlyFactor
            }
        let byCategory = Dictionary(grouping: expenses, by: { $0.category })
            .mapValues { movements in movements.reduce(0) { $0 + $1.amount } }
        let risks: [BudgetRisk] = forecast == nil ? [] : data.budgets.compactMap { key, limit in
            guard limit > 0, let actual = byCategory[key], actual > 0 else { return nil }
            let projected = Int((Double(actual) * Double(daysInMonth) / Double(dayOfMonth)).rounded())
            guard projected > limit else { return nil }
            return BudgetRisk(category: key, actual: actual, limit: limit, projected: projected)
        }.sorted { ($0.projected - $0.limit) > ($1.projected - $1.limit) }

        return PremiumInsights(currentExpenses: spent,
                               discretionaryItems: discretionary,
                               classifiedItems: classified,
                               unclassifiedItems: pending,
                               estimatedMonthlyRecurring: Int(costs.rounded()),
                               forecastMonthExpenses: forecast,
                               budgetRisks: risks)
    }
}
