import XCTest
@testable import Budviva

final class PremiumInsightsTests: XCTestCase {
    func testRadarUsesTicketNecessitiesAndProjectsOnlyAfterFirstWeek() {
        var data = FinanceData()
        data.transactions = [
            Movement(type:"expense",amount:10_000,date:"2026-12-23",
                     title:"Compra",category:"compras",
                     receiptItems:[
                        ReceiptProduct(name:"Capricho",amount:2_000,necessity:"optional"),
                        ReceiptProduct(name:"Comida",amount:5_000,necessity:"necessary"),
                        ReceiptProduct(name:"Sin revisar",amount:3_000,necessity:"pending")
                     ]),
            Movement(type:"expense",amount:90_000,date:"2026-11-15",
                     title:"Mes anterior",category:"compras")
        ]
        data.budgets["compras"] = 11_000
        data.recurring = [
            RecurringRule(id:"fijo",type:"expense",start:"2026-01-01",
                          amount:1_200,title:"Servicio",category:"suscripciones",
                          frequency:"monthly",active:true)
        ]
        var calendar = Calendar(identifier:.gregorian)
        calendar.timeZone = TimeZone(identifier:"Europe/Madrid")!
        let now = calendar.date(from:DateComponents(year:2026,month:12,day:23))!
        let insights = PremiumInsights.calculate(data:data,now:now,calendar:calendar)
        XCTAssertEqual(insights.currentExpenses,10_000)
        XCTAssertEqual(insights.discretionaryItems,2_000)
        XCTAssertEqual(insights.classifiedItems,2)
        XCTAssertEqual(insights.unclassifiedItems,1)
        XCTAssertEqual(insights.estimatedMonthlyRecurring,1_200)
        XCTAssertEqual(insights.forecastMonthExpenses,13_478)
        XCTAssertEqual(insights.budgetRisks.count,1)
        XCTAssertEqual(insights.budgetRisks.first?.projected,13_478)
    }

    func testRadarDoesNotClaimSavingsOrForecastWithMissingHistory() {
        var calendar = Calendar(identifier:.gregorian)
        calendar.timeZone = TimeZone(identifier:"Europe/Madrid")!
        let now = calendar.date(from:DateComponents(year:2026,month:12,day:2))!
        let empty = PremiumInsights.calculate(data:FinanceData(),now:now,calendar:calendar)
        XCTAssertEqual(empty.currentExpenses,0)
        XCTAssertEqual(empty.discretionaryItems,0)
        XCTAssertNil(empty.forecastMonthExpenses)
        XCTAssertTrue(empty.budgetRisks.isEmpty)
    }
}
