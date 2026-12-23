import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// Lee únicamente exportaciones explícitas de Compartidos; no accede a su sesión web.
struct SharedPremiumExport: Decodable {
    struct Household: Decodable {
        let id:String
        let title:String
    }
    struct Member: Decodable, Identifiable {
        let id:String
        let name:String
        let joinedAt:String
    }
    struct Expense: Decodable, Identifiable {
        let id:String
        let date:String
        let concept:String
        let category:String
        let payerId:String
        let amountCents:Int64
        let shareBasisPointsA:Int
    }
    struct Settlement: Decodable, Identifiable {
        let id:String
        let payerId:String
        let receiverId:String
        let amountCents:Int64
        let status:String
    }

    let format:String
    let household:Household
    let members:[Member]
    let expenses:[Expense]
    let settlements:[Settlement]

    enum ImportError: LocalizedError {
        case wrongFormat, tooLarge, invalidData
        var errorDescription:String? {
            switch self {
            case .wrongFormat: return "Selecciona un JSON completo exportado desde Compartidos de Budviva."
            case .tooLarge: return "El archivo supera el límite de 10 MB."
            case .invalidData: return "El archivo contiene movimientos o participantes no válidos."
            }
        }
    }

    static func decode(_ source:Data) throws -> Self {
        guard source.count>0 && source.count<=10*1024*1024 else {throw ImportError.tooLarge}
        let document:Self
        do {document=try JSONDecoder().decode(Self.self,from:source)}
        catch {throw ImportError.wrongFormat}
        guard document.format == "budviva-shared-export-v1",
              document.members.count == 2,
              document.members[0].id != document.members[1].id,
              !document.members[0].id.isEmpty,!document.members[1].id.isEmpty,
              document.expenses.count <= 20000,
              document.settlements.count <= 20000 else {throw ImportError.invalidData}
        let ids=Set(document.members.map(\.id))
        let validExpenses=document.expenses.allSatisfy {
            ids.contains($0.payerId) && $0.amountCents>0 &&
            $0.amountCents<=9_999_999_999 && $0.shareBasisPointsA>=0 &&
            $0.shareBasisPointsA<=10000 &&
            $0.date.range(of:#"^\d{4}-\d{2}-\d{2}$"#,options:.regularExpression) != nil
        }
        let validSettlements=document.settlements.allSatisfy {
            ids.contains($0.payerId) && ids.contains($0.receiverId) &&
            $0.payerId != $0.receiverId &&
            $0.amountCents>0 && $0.amountCents<=9_999_999_999 &&
            ["pending","confirmed","rejected"].contains($0.status)
        }
        guard validExpenses && validSettlements else {throw ImportError.invalidData}
        return document
    }

    struct Category:Identifiable {
        let name:String
        let amount:Int64
        var id:String{name}
    }

    struct Analysis {
        let month:String
        let members:[Member]
        let expenses:Int64
        let previousExpenses:Int64
        let paid:[Int64]
        let owed:[Int64]
        /// Balance de todos los meses, descontando compensaciones confirmadas.
        let balance:[Int64]
        let categories:[Category]
    }

    func analyze(month:String) -> Analysis {
        let current=expenses.filter {$0.date.hasPrefix(month)}
        let previous=Calendar.current.date(from:DateComponents(
            year:Int(month.prefix(4)),month:Int(month.suffix(2)),day:1))
            .flatMap {Calendar.current.date(byAdding:.month,value:-1,to:$0)}
        let df=DateFormatter()
        df.locale=Locale(identifier:"en_US_POSIX")
        df.dateFormat="yyyy-MM"
        let prev=previous.map(df.string(from:)) ?? ""
        let previousTotal=expenses.filter {$0.date.hasPrefix(prev)}
            .reduce(Int64(0)) {$0+$1.amountCents}
        var paid=[Int64](repeating:0,count:2)
        var owed=[Int64](repeating:0,count:2)
        var net=[Int64](repeating:0,count:2)
        let currentIDs=Set(current.map(\.id))
        for expense in expenses {
            let payer=expense.payerId==members[0].id ? 0 : 1
            let partA=(expense.amountCents*Int64(expense.shareBasisPointsA)+5000)/10000
            let partB=expense.amountCents-partA
            net[payer]+=expense.amountCents
            net[0]-=partA
            net[1]-=partB
            if currentIDs.contains(expense.id) {
                paid[payer]+=expense.amountCents
                owed[0]+=partA
                owed[1]+=partB
            }
        }
        for item in settlements where item.status=="confirmed" {
            let payer=item.payerId==members[0].id ? 0 : 1
            net[payer]+=item.amountCents
            net[1-payer]-=item.amountCents
        }
        let categories=Dictionary(grouping:current,by:{$0.category})
            .map {Category(name:$0.key,amount:$0.value.reduce(0){$0+$1.amountCents})}
            .sorted {$0.amount>$1.amount}
        return Analysis(month:month,members:members,
                        expenses:current.reduce(0){$0+$1.amountCents},
                        previousExpenses:previousTotal,
                        paid:paid,owed:owed,balance:net,categories:categories)
    }
}

/// Preview Premium local. Cargar un JSON es siempre una acción explícita del usuario.
struct PremiumSharedAnalysisScreen: View {
    @EnvironmentObject private var premium:BudvivaPremiumStore
    @State private var showImporter=false
    @State private var document:SharedPremiumExport?
    @State private var selectedDate=Date()
    @State private var error:String?

    private var month:String {
        let format=DateFormatter()
        format.locale=Locale(identifier:"en_US_POSIX")
        format.dateFormat="yyyy-MM"
        return format.string(from:selectedDate)
    }

    private func money(_ cents:Int64)->String {
        FinanceFormat.money(Int(clamping:cents))
    }

    var body: some View {
        List {
            if premium.isPremium {
                Section("Análisis avanzado de Compartidos") {
                    Text("Compara lo que ha pagado cada participante, su parte proporcional y las tendencias del grupo.")
                        .font(.subheadline)
                    Text("Para proteger las cuentas, importa una copia del grupo. No se conectan automáticamente tus datos privados con la web.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Button {
                        showImporter=true
                    } label: {
                        Label("Importar JSON completo de Compartidos",systemImage:"square.and.arrow.down")
                    }
                    .accessibilityIdentifier("budviva-shared-premium-import")
                }
                Section("Cómo obtener los datos") {
                    Text("1. Abre Compartidos y accede a tu grupo.")
                    Text("2. En «Control de tus datos compartidos», pulsa «JSON completo».")
                    Text("3. Guarda el archivo en Archivos y vuelve a esta pantalla para importarlo.")
                }
                if let document {
                    Section("Grupo importado") {
                        Text(document.household.title).font(.headline)
                        Text("Análisis local · los datos se actualizarán cuando importes otra copia.")
                            .font(.footnote).foregroundStyle(.secondary)
                        DatePicker("Mes que quieres comparar",selection:$selectedDate,
                                   displayedComponents:.date)
                    }
                    let analysis=document.analyze(month:month)
                    Section("Comparativa mensual") {
                        HStack {
                            Text("Gastos compartidos")
                            Spacer()
                            Text(money(analysis.expenses)).bold()
                        }
                        HStack {
                            Text("Mes anterior")
                            Spacer()
                            Text(money(analysis.previousExpenses))
                        }
                        HStack {
                            Text("Variación")
                            Spacer()
                            let difference=analysis.expenses-analysis.previousExpenses
                            Text("\(difference>0 ? "+" : "")\(money(difference))")
                                .bold()
                        }
                    }
                    Section("Gastos por participante") {
                        ForEach(0..<2,id:\.self) { i in
                            VStack(alignment:.leading,spacing:4) {
                                Text(analysis.members[i].name).bold()
                                Text("Ha pagado: \(money(analysis.paid[i]))")
                                Text("Le corresponde: \(money(analysis.owed[i]))")
                                    .foregroundStyle(.secondary)
                            }.font(.subheadline).padding(.vertical,4)
                        }
                    }
                    Section("Balance acumulado · todos los meses") {
                        let amount=abs(analysis.balance[0])
                        if amount==0 {
                            Label("El grupo está al día",systemImage:"checkmark.circle.fill")
                                .foregroundStyle(.green)
                        } else {
                            let payer=analysis.balance[0]<0 ? analysis.members[0].name : analysis.members[1].name
                            let receiver=analysis.balance[0]<0 ? analysis.members[1].name : analysis.members[0].name
                            Text("\(payer) debe \(money(amount)) a \(receiver).")
                                .font(.subheadline.bold())
                        }
                        Text("Se tienen en cuenta todas las compensaciones confirmadas. Las pendientes o rechazadas no modifican el saldo.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    Section("Categorías compartidas") {
                        if analysis.categories.isEmpty {
                            Text("Sin gastos compartidos en este mes.")
                                .foregroundStyle(.secondary)
                        }
                        ForEach(analysis.categories.prefix(12)) { item in
                            HStack {
                                Text(item.name.capitalized)
                                Spacer()
                                Text(money(item.amount)).bold()
                            }
                        }
                    }
                }
            } else {
                ContentUnavailableView("Análisis exclusivo Premium",
                    systemImage:"lock.shield",
                    description:Text("Activa Premium para comparar los gastos del grupo."))
            }
        }
        .navigationTitle("Compartidos Premium")
        .fileImporter(isPresented:$showImporter,allowedContentTypes:[.json]) { result in
            do {
                let url=try result.get()
                let scoped=url.startAccessingSecurityScopedResource()
                defer {if scoped{url.stopAccessingSecurityScopedResource()}}
                let fileSize=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize ?? 0
                guard fileSize<=10*1024*1024 else {throw SharedPremiumExport.ImportError.tooLarge}
                let content=try Data(contentsOf:url)
                document=try SharedPremiumExport.decode(content)
                error=nil
            } catch {
                self.error="No se ha podido cargar el informe: \(error.localizedDescription)"
            }
        }
        .alert("Datos de Compartidos",isPresented:Binding(
            get:{error != nil},set:{if !$0{error=nil}}
        )) {Button("Aceptar"){error=nil}}
        message:{Text(error ?? "")}
    }
}
