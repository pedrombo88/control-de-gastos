import XCTest
import PDFKit
@testable import Budviva

final class PremiumReportsTests:XCTestCase {
    func testMonthlySummarySeparatesPeriodsAndClassifiesTicketProducts() throws {
        var data=FinanceData()
        data.transactions=[
            Movement(type:"income",amount:250_000,date:"2026-12-01",
                     title:"Nómina",category:"nomina"),
            Movement(type:"expense",amount:12_000,date:"2026-12-05",
                     title:"Supermercado",category:"alimentacion",receiptItems:[
                        ReceiptProduct(name:"Prescindible",amount:2_000,necessity:"optional"),
                        ReceiptProduct(name:"Necesario",amount:3_000,necessity:"necessary")
                     ]),
            Movement(type:"expense",amount:8_000,date:"2026-11-08",
                     title:"Mes anterior",category:"hogar")
        ]
        let f=DateFormatter()
        f.locale=Locale(identifier:"en_US_POSIX")
        f.dateFormat="yyyy-MM-dd"
        let selected=try XCTUnwrap(f.date(from:"2026-12-15"))
        let result=BudvivaMonthlyReport.Summary(data:data,date:selected)
        XCTAssertEqual(result.month,"2026-12")
        XCTAssertEqual(result.income,250_000)
        XCTAssertEqual(result.expense,12_000)
        XCTAssertEqual(result.previousExpense,8_000)
        XCTAssertEqual(result.unnecessary,2_000)
        XCTAssertEqual(result.classifiedCount,2)
        XCTAssertEqual(result.categories.first?.name,"Alimentación")
        let path=try BudvivaMonthlyReport.generate(data:data,date:selected)
        defer {try? FileManager.default.removeItem(at:path)}
        let pdf=try XCTUnwrap(PDFDocument(url:path))
        XCTAssertGreaterThanOrEqual(pdf.pageCount,1)
        XCTAssertTrue((pdf.page(at:0)?.string ?? "").lowercased().contains("budviva"))
    }

    func testSharedExportCalculatesMonthlyPaidObligationsAndConfirmedBalance() throws {
        let json = """
        {
          "format":"budviva-shared-export-v1",
          "household":{"id":"hogar-prueba","title":"Compartidos"},
          "members":[
            {"id":"a","name":"Persona A","joinedAt":"2026-01-01"},
            {"id":"b","name":"Persona B","joinedAt":"2026-01-02"}
          ],
          "expenses":[
            {"id":"1","date":"2026-12-02","concept":"Compra","category":"alimentacion",
             "payerId":"a","amountCents":1000,"shareBasisPointsA":5000},
            {"id":"2","date":"2026-12-06","concept":"Comida","category":"ocio",
             "payerId":"b","amountCents":2000,"shareBasisPointsA":5000},
            {"id":"3","date":"2026-11-01","concept":"Antes","category":"hogar",
             "payerId":"a","amountCents":900,"shareBasisPointsA":5000}
          ],
          "settlements":[
            {"id":"s1","payerId":"a","receiverId":"b","amountCents":300,"status":"confirmed"},
            {"id":"s2","payerId":"b","receiverId":"a","amountCents":1000,"status":"pending"}
          ]
        }
        """
        let data=try SharedPremiumExport.decode(Data(json.utf8))
        let result=data.analyze(month:"2026-12")
        XCTAssertEqual(result.expenses,3000)
        XCTAssertEqual(result.previousExpenses,900)
        XCTAssertEqual(result.paid,[1000,2000])
        XCTAssertEqual(result.owed,[1500,1500])
        // Total lifetime: A paid 1900, owes 1950, paid settlement 300 => +250.
        XCTAssertEqual(result.balance,[250,-250])
        XCTAssertEqual(result.categories.count,2)
    }

    func testSharedImportRejectsBrokenMembershipAndUnverifiedFormat() {
        let bogus="""
        {"format":"unknown","household":{"id":"x","title":"X"},"members":[],
        "expenses":[],"settlements":[]}
        """
        XCTAssertThrowsError(try SharedPremiumExport.decode(Data(bogus.utf8)))
    }
}
