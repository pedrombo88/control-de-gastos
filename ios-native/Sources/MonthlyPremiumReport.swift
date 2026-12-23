import Foundation
import UIKit
import SwiftUI
import PDFKit

/// Informe generado íntegramente en el iPhone: no sube movimientos a servidores.
enum BudvivaMonthlyReport {
    struct Summary {
        let month: String
        let income: Int
        let expense: Int
        let previousExpense: Int
        let categories: [(name:String,amount:Int)]
        let movements: [Movement]
        let unnecessary: Int
        let classifiedCount: Int

        init(data:FinanceData,date:Date) {
            let formatter=DateFormatter()
            formatter.locale=Locale(identifier:"en_US_POSIX")
            formatter.timeZone=TimeZone.current
            formatter.dateFormat="yyyy-MM"
            let selectedMonth=formatter.string(from:date)
            month=selectedMonth
            let previous=Calendar.current.date(byAdding:.month,value:-1,to:date) ?? date
            let previousMonth=formatter.string(from:previous)
            let rows=data.transactions.filter { $0.date.hasPrefix(selectedMonth) }
            income=rows.filter{$0.type=="income"}.reduce(0){$0+$1.amount}
            expense=rows.filter{$0.type=="expense"}.reduce(0){$0+$1.amount}
            previousExpense=data.transactions.filter {
                $0.type=="expense" && $0.date.hasPrefix(previousMonth)
            }.reduce(0){$0+$1.amount}
            let expenses=rows.filter{$0.type=="expense"}
            categories=Dictionary(grouping:expenses,by:{$0.category})
                .map { (name:FinanceCategory.title($0.key),
                        amount:$0.value.reduce(0){$0+$1.amount}) }
                .sorted {$0.amount > $1.amount}
            movements=rows.sorted {
                if $0.date == $1.date {return $0.amount > $1.amount}
                return $0.date > $1.date
            }
            let products=expenses.flatMap{$0.receiptItems ?? []}
            unnecessary=products.filter{$0.necessity=="optional"}.reduce(0){$0+$1.amount}
            classifiedCount=products.filter{
                $0.necessity=="necessary" || $0.necessity=="optional"
            }.count
        }
    }

    private final class Canvas {
        let context: UIGraphicsPDFRendererContext
        let page = CGRect(x:0,y:0,width:595.28,height:841.89)
        let margin: CGFloat = 45
        var y: CGFloat = 0
        var pageNumber = 0
        let month: String

        init(context:UIGraphicsPDFRendererContext,month:String) {
            self.context=context
            self.month=month
            begin()
        }

        func begin() {
            context.beginPage()
            pageNumber += 1
            y=92
            UIColor(red:0.06,green:0.19,blue:0.27,alpha:1).setFill()
            UIBezierPath(rect:CGRect(x:0,y:0,width:page.width,height:67)).fill()
            let white:[NSAttributedString.Key:Any]=[
                .font:UIFont.boldSystemFont(ofSize:19), .foregroundColor:UIColor.white
            ]
            ("BUDVIVA  |  INFORME FINANCIERO" as NSString)
                .draw(at:CGPoint(x:margin,y:23),withAttributes:white)
            let gray:[NSAttributedString.Key:Any]=[
                .font:UIFont.systemFont(ofSize:9), .foregroundColor:UIColor.darkGray
            ]
            ("Datos privados · generado en el dispositivo · \(month)" as NSString)
                .draw(at:CGPoint(x:margin,y:page.height-34),withAttributes:gray)
            ("Página \(pageNumber)" as NSString)
                .draw(at:CGPoint(x:page.width-margin-60,y:page.height-34),withAttributes:gray)
        }

        func require(_ height:CGFloat) {
            if y+height > page.height-65 {begin()}
        }

        func text(_ message:String,size:CGFloat=11,bold:Bool=false,
                  color:UIColor = .black,spacing:CGFloat=7) {
            let font=bold ? UIFont.boldSystemFont(ofSize:size) : UIFont.systemFont(ofSize:size)
            let attrs:[NSAttributedString.Key:Any]=[
                .font:font,.foregroundColor:color
            ]
            let width=page.width-margin*2
            let clipped=String(message.prefix(600))
            let rect=(clipped as NSString).boundingRect(
                with:CGSize(width:width,height:CGFloat.greatestFiniteMagnitude),
                options:[.usesLineFragmentOrigin,.usesFontLeading],
                attributes:attrs,context:nil)
            let height=ceil(rect.height)+3
            require(height+spacing)
            (clipped as NSString).draw(
                with:CGRect(x:margin,y:y,width:width,height:height),
                options:[.usesLineFragmentOrigin,.usesFontLeading],
                attributes:attrs,context:nil)
            y += height+spacing
        }

        func section(_ title:String) {
            require(43)
            y += 14
            UIColor(red:0.08,green:0.45,blue:0.52,alpha:1).setFill()
            UIBezierPath(rect:CGRect(x:margin,y:y+2,width:4,height:20)).fill()
            let attrs:[NSAttributedString.Key:Any]=[
                .font:UIFont.boldSystemFont(ofSize:15),
                .foregroundColor:UIColor(red:0.06,green:0.22,blue:0.30,alpha:1)
            ]
            (title as NSString).draw(
                at:CGPoint(x:margin+12,y:y),withAttributes:attrs)
            y+=32
        }

        func bar(_ title:String,amount:Int,total:Int) {
            require(43)
            text("\(title)    \(FinanceFormat.money(amount))",size:10,spacing:4)
            let proportion=total>0 ? min(1,CGFloat(amount)/CGFloat(total)) : 0
            let line=CGRect(x:margin,y:y,width:page.width-2*margin,height:7)
            UIColor(red:0.89,green:0.93,blue:0.94,alpha:1).setFill()
            UIBezierPath(roundedRect:line,cornerRadius:3).fill()
            if proportion>0 {
                UIColor(red:0.08,green:0.58,blue:0.55,alpha:1).setFill()
                UIBezierPath(roundedRect:CGRect(x:margin,y:y,
                    width:line.width*proportion,height:7),cornerRadius:3).fill()
            }
            y+=15
        }
    }

    static func generate(data:FinanceData,date:Date) throws -> URL {
        let summary=Summary(data:data,date:date)
        let page=CGRect(x:0,y:0,width:595.28,height:841.89) // A4 points
        let format=UIGraphicsPDFRendererFormat()
        format.documentInfo=[
            kCGPDFContextTitle as String:"Budviva · Informe mensual \(summary.month)",
            kCGPDFContextCreator as String:"Budviva"
        ]
        let renderer=UIGraphicsPDFRenderer(bounds:page,format:format)
        let bytes=renderer.pdfData { context in
            let canvas=Canvas(context:context,month:summary.month)
            canvas.text("Resumen del mes \(summary.month)",size:20,bold:true,spacing:14)
            canvas.section("Balance mensual")
            canvas.text("Ingresos: \(FinanceFormat.money(summary.income))",size:14,bold:true)
            canvas.text("Gastos: \(FinanceFormat.money(summary.expense))",size:14,bold:true)
            canvas.text("Balance: \(FinanceFormat.money(summary.income-summary.expense))",
                        size:15,bold:true,spacing:10)
            canvas.text("Gasto mes anterior: \(FinanceFormat.money(summary.previousExpense))",
                        color:.darkGray)
            if summary.previousExpense>0 {
                let difference=summary.expense-summary.previousExpense
                canvas.text("Variación del gasto: \(difference>0 ? "+" : "")\(FinanceFormat.money(difference))",
                            bold:true,color:difference>0 ? .systemRed:.systemGreen)
            }
            canvas.section("Desglose de gastos por categorías")
            if summary.categories.isEmpty {
                canvas.text("No hay gastos registrados en el mes seleccionado.")
            } else {
                for row in summary.categories {
                    canvas.bar(row.name,amount:row.amount,total:summary.expense)
                }
            }
            canvas.section("Gastos revisables en tickets")
            canvas.text("Productos marcados «No necesario»: \(FinanceFormat.money(summary.unnecessary))",
                        bold:true)
            canvas.text(summary.classifiedCount>0
                ? "Importe identificado por ti como prescindible, no un ahorro conseguido."
                : "No se han clasificado productos de tickets este mes.",
                        size:10,color:.darkGray)
            canvas.section("Movimientos del periodo")
            if summary.movements.isEmpty {
                canvas.text("No hay movimientos registrados para este mes.")
            } else {
                for row in summary.movements.prefix(30) {
                    let concept=String(row.title.prefix(72))
                    let category=FinanceCategory.title(row.category)
                    canvas.text("\(row.date)  ·  \(concept)",size:10,bold:true,spacing:2)
                    canvas.text("\(row.type=="income" ? "Ingreso" : "Gasto") · \(category) · \(FinanceFormat.money(row.amount))",
                                size:9,color:.darkGray,spacing:7)
                }
                if summary.movements.count>30 {
                    canvas.text("Se muestran los 30 movimientos más recientes de \(summary.movements.count). Los totales incluyen todos.",
                                size:9,color:.darkGray)
                }
            }
            canvas.section("Sobre este informe")
            canvas.text("Los datos proceden del registro personal de este dispositivo. Las cifras no incluyen el servicio web Compartidos ni movimientos bancarios no importados. No constituye asesoramiento financiero.",
                        size:10,color:.darkGray)
        }
        guard bytes.count > 100, (PDFDocument(data:bytes)?.pageCount ?? 0) > 0 else {
            throw CocoaError(.fileWriteUnknown)
        }
        let folder=FileManager.default.temporaryDirectory
            .appendingPathComponent("BudvivaInformes",isDirectory:true)
        try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
        let url=folder.appendingPathComponent("Budviva-Informe-\(summary.month).pdf")
        try bytes.write(to:url,options:.atomic)
        return url
    }
}

struct PremiumMonthlyReportScreen: View {
    @EnvironmentObject private var store:FinanceStore
    @EnvironmentObject private var premium:BudvivaPremiumStore
    @State private var selectedDate=Date()
    @State private var fileURL:URL?
    @State private var error:String?

    var body: some View {
        Form {
            if premium.isPremium {
                Section("Informe mensual") {
                    Text("Genera un informe profesional en PDF con los ingresos, gastos, balance, categorías y movimientos de un mes.")
                        .font(.subheadline)
                    DatePicker("Mes que quieres analizar",selection:$selectedDate,
                               displayedComponents:.date)
                        .onChange(of:selectedDate) { _,_ in fileURL=nil }
                    Button {
                        do {
                            fileURL=try BudvivaMonthlyReport.generate(data:store.data,date:selectedDate)
                            error=nil
                        } catch {fileURL=nil;self.error="No se ha podido generar el PDF: \(error.localizedDescription)"}
                    } label: {
                        Label("Generar informe PDF",systemImage:"doc.richtext")
                    }
                    .accessibilityIdentifier("budviva-premium-create-pdf")
                    if let fileURL {
                        ShareLink(item:fileURL,preview:SharePreview("Informe financiero Budviva")) {
                            Label("Compartir o guardar PDF",systemImage:"square.and.arrow.up")
                                .font(.headline)
                        }
                        .accessibilityIdentifier("budviva-premium-share-pdf")
                    }
                }
                Section {
                    Text("El PDF se prepara en este iPhone. Solo se compartirá si eliges enviarlo o guardarlo. No contiene gastos de Compartidos.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            } else {
                ContentUnavailableView("Necesitas Premium",systemImage:"lock",
                    description:Text("Activa Premium para exportar informes mensuales."))
            }
        }
        .navigationTitle("Informe mensual")
        .alert("Informe PDF",isPresented:Binding(
            get:{error != nil},set:{if !$0{error=nil}}
        )) {Button("Aceptar"){error=nil}}
        message:{Text(error ?? "")}
    }
}
