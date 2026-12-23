import SwiftUI
import Charts
import QuickLook

struct HomeScreen: View {
    @EnvironmentObject var store: FinanceStore
    @EnvironmentObject private var premium: BudvivaPremiumStore
    @Binding var selected: Int
    @State private var adding = false
    private var palette:BudvivaPalette { BudvivaPalette(store.theme) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("BALANCE DEL MES").font(.system(size:11,weight:.bold)).tracking(1.2).foregroundStyle(.white.opacity(0.85))
                    Text(FinanceFormat.money(store.balance))
                        .font(.system(size: 42, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
                        .accessibilityIdentifier("home-balance")
                    Divider().overlay(.white.opacity(0.2))
                    HStack(spacing: 20) {
                        summary("Ingresos", store.income, "arrow.down.left")
                        Spacer()
                        summary("Gastos", store.expense, "arrow.up.right")
                    }.padding(.top, 10)
                }
                .padding(24)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(palette.hero,in:RoundedRectangle(cornerRadius:26))
                .shadow(color:palette.accent.opacity(0.17),radius:15,y:10)
                HStack {
                    Button { adding = true } label: {
                        Label("Añadir gasto",systemImage:"plus.circle.fill")
                            .font(.subheadline.bold()).frame(maxWidth:.infinity,minHeight:52)
                    }
                    .buttonStyle(.plain).foregroundStyle(.white)
                    .background(palette.accent,in:RoundedRectangle(cornerRadius:17))
                    Button { selected=1 } label: {
                        Label("Importar",systemImage:"doc.text.viewfinder")
                            .font(.subheadline.bold()).frame(maxWidth:.infinity,minHeight:52)
                    }
                    .buttonStyle(.plain).foregroundStyle(palette.accent)
                    .background(palette.surface,in:RoundedRectangle(cornerRadius:17))
                }
                NavigationLink {
                    BudvivaPremiumScreen()
                } label: {
                    HStack(spacing:14) {
                        Image(systemName:premium.isPremium ? "checkmark.seal.fill" : "crown.fill")
                            .font(.system(size:23,weight:.semibold))
                            .foregroundStyle(palette.accent)
                            .frame(width:48,height:48)
                            .background(palette.soft,in:RoundedRectangle(cornerRadius:15))
                            .accessibilityHidden(true)
                        VStack(alignment:.leading,spacing:4) {
                            Text(premium.isPremium ? "Tu Budviva Premium" : "Descubre Budviva Premium")
                                .font(.subheadline.bold())
                                .foregroundStyle(.primary)
                            Text(premium.isPremium
                                 ? "Consulta tus ventajas y gestiona tu suscripción"
                                 : "Planes mensual y anual · Estadísticas avanzadas")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal:false,vertical:true)
                        }
                        Spacer(minLength:4)
                        Image(systemName:"chevron.right")
                            .font(.caption.bold())
                            .foregroundStyle(palette.accent)
                            .accessibilityHidden(true)
                    }
                    .padding(14)
                    .frame(maxWidth:.infinity,alignment:.leading)
                    .background(palette.surface,in:RoundedRectangle(cornerRadius:18))
                    .overlay(RoundedRectangle(cornerRadius:18)
                        .strokeBorder(palette.accent.opacity(0.13),lineWidth:1))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("budviva-home-premium")
                let warnings = FinanceCategory.expense.filter { id,_ in
                    guard let budget=store.data.budgets[id],budget>0 else { return false }
                    return (store.current.filter { $0.type=="expense" && $0.category==id }.reduce(0) {$0+$1.amount}) * 100 / budget >= store.data.budgetAlerts.threshold
                }
                if store.data.budgetAlerts.enabled && !warnings.isEmpty {
                    GroupBox {
                        VStack(alignment:.leading,spacing:6) {
                            ForEach(warnings.indices,id:\.self) { i in Text(warnings[i].1).font(.subheadline) }
                            Text("Una o más categorías alcanzaron el umbral de aviso.").font(.caption).foregroundStyle(.secondary)
                        }
                    } label: { Label("Avisos de presupuesto",systemImage:"exclamationmark.triangle").foregroundStyle(.orange) }
                    .onTapGesture { selected=2 }
                }
                if let goal=store.data.savingsGoals.sorted(by:{$0.dueDate<$1.dueDate}).first {
                    GroupBox {
                        VStack(alignment:.leading,spacing:9) {
                            HStack { Text(goal.title).bold(); Spacer();Text("\(Int(goal.fraction*100)) %").font(.caption).bold() }
                            ProgressView(value:goal.fraction)
                            Text("\(FinanceFormat.money(goal.saved)) de \(FinanceFormat.money(goal.target)) reservados")
                                .font(.caption).foregroundStyle(.secondary)
                        }.onTapGesture { selected=3 }
                    } label: { Label("Meta de ahorro",systemImage:"target") }
                }
                VStack(alignment:.leading,spacing:12) {
                    HStack {
                        Text("Últimos movimientos").font(.system(size:18,weight:.bold,design:.rounded))
                        Spacer()
                        Button("Ver todos") { selected=1 }.font(.subheadline)
                    }
                    ForEach(store.current.sorted(by:{$0.date>$1.date}).prefix(4)) { row in
                        MovementRow(movement:row)
                        Divider()
                    }
                    if store.current.isEmpty { ContentUnavailableView("Sin movimientos",systemImage:"eurosign.circle",description:Text("Añade un gasto o ingreso para comenzar.")) }
                }
                .padding(17)
                .background(palette.surface,in:RoundedRectangle(cornerRadius:21))
            }.padding(17)
        }
        .background(palette.canvas.ignoresSafeArea())
        .navigationTitle("Budviva")
        .toolbar {
            ToolbarItem(placement: .principal) {
                HStack(spacing: 8) {
                    Image("BudvivaMark")
                        .resizable().scaledToFit()
                        .frame(width: 30, height: 30)
                        .clipShape(RoundedRectangle(cornerRadius: 7))
                        .accessibilityHidden(true)
                    Text("Budviva").font(.headline)
                }.accessibilityElement(children: .combine)
            }
        }
        .sheet(isPresented:$adding) { EntryEditor(entry:nil) }
    }
    private func summary(_ name:String,_ value:Int,_ icon:String) -> some View {
        VStack(alignment:.leading,spacing:3) {
            Label(name,systemImage:icon).font(.caption)
            Text(FinanceFormat.money(value)).font(.callout).bold()
        }
    }
}

struct MovementRow: View {
    var movement: Movement
    var body: some View {
        HStack {
            Image(systemName:movement.type=="income" ? "arrow.down.left":"arrow.up.right")
                .font(.system(size:17,weight:.bold))
                .foregroundStyle(movement.type=="income" ? Color.green:Color.orange)
                .frame(width:42,height:42)
                .background((movement.type=="income" ? Color.green:Color.orange).opacity(0.1),
                            in:RoundedRectangle(cornerRadius:14))
                .accessibilityHidden(true)
            VStack(alignment:.leading,spacing:3) {
                Text(movement.title).font(.subheadline).fontWeight(.semibold)
                Text("\(FinanceCategory.title(movement.category)) · \(movement.date)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text((movement.type=="income" ? "+" : "−")+FinanceFormat.money(movement.amount))
                .font(.subheadline).bold()
        }.padding(.vertical,5)
    }
}

struct MovementsScreen: View {
    @EnvironmentObject var store: FinanceStore
    @State private var filter="all"
    @State private var query=""
    @State private var showEditor=false
    @State private var editing:Movement?
    @State private var pendingDeletionIDs: [String] = []
    @State private var showDeleteConfirmation=false
    @State private var selectedTool: Tool?
    enum Tool:String,Identifiable { case importFiles,recurring,statistics,shared; var id:String{rawValue} }
    private var visible: [Movement] {
        store.data.transactions.filter {
            (filter=="all" || $0.type==filter) &&
            (query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || FinanceCategory.title($0.category).localizedCaseInsensitiveContains(query))
        }.sorted { $0.date == $1.date ? $0.id > $1.id : $0.date > $1.date }
    }
    var body: some View {
        VStack(spacing:0) {
            LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:10) {
                tool("Importar","doc.text.viewfinder",.importFiles)
                tool("Recurrentes","repeat",.recurring)
                tool("Estadísticas","chart.bar",.statistics)
                tool("Compartidos","person.2",.shared)
            }
            .padding(.horizontal,16)
            .padding(.vertical,12)
            Picker("Tipo",selection:$filter) {
                Text("Todos").tag("all");Text("Gastos").tag("expense");Text("Ingresos").tag("income")
            }.pickerStyle(.segmented).padding(.horizontal,16)
            List {
                ForEach(visible) { movement in
                    Button {
                        editing=movement;showEditor=true
                    } label: { MovementRow(movement:movement).foregroundStyle(.primary) }
                }
                .onDelete { offsets in
                    let rows=visible
                    pendingDeletionIDs=offsets.compactMap { index in
                        rows.indices.contains(index) ? rows[index].id : nil
                    }
                    showDeleteConfirmation = !pendingDeletionIDs.isEmpty
                }
            }.scrollContentBackground(.hidden)
                .searchable(text:$query,prompt:"Buscar concepto o categoría")
                .overlay { if visible.isEmpty { ContentUnavailableView.search(text:query) } }
        }
        .background(BudvivaPalette(store.theme).canvas.ignoresSafeArea())
        .confirmationDialog("¿Eliminar los movimientos seleccionados?",
                            isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Eliminar definitivamente", role: .destructive) {
                let ids=pendingDeletionIDs
                pendingDeletionIDs=[]
                ids.forEach { store.delete($0) }
            }
            Button("Cancelar", role: .cancel) { pendingDeletionIDs=[] }
        } message: {
            Text("Se borrarán solo los movimientos seleccionados de este iPhone. No modifica los gastos de Compartidos.")
        }
        .navigationTitle("Movimientos")
        .toolbar { ToolbarItem(placement:.topBarTrailing) {
            Button { editing=nil;showEditor=true } label: { Image(systemName:"plus") }
                .accessibilityLabel("Nuevo movimiento")
        }}
        .sheet(isPresented:$showEditor,onDismiss:{editing=nil}) { EntryEditor(entry:editing) }
        .sheet(item:$selectedTool) { tool in
            NavigationStack {
                Group {
                    switch tool {
                    case .importFiles: ImportScreen()
                    case .recurring: RecurringScreen()
                    case .statistics: StatisticsScreen()
                    case .shared: SharedExpensesScreen()
                    }
                }
                .toolbar { ToolbarItem(placement:.topBarTrailing) { Button("Cerrar"){selectedTool=nil} } }
            }
        }
    }
    private func tool(_ title:String,_ icon:String,_ value:Tool)->some View {
        Button { selectedTool=value } label: {
            HStack(spacing:9) {
                Image(systemName:icon).font(.title3).foregroundStyle(BudvivaPalette(store.theme).accent)
                    .frame(width:34,height:34)
                    .background(BudvivaPalette(store.theme).soft,in:RoundedRectangle(cornerRadius:11))
                Text(title).font(.subheadline).fontWeight(.semibold).lineLimit(1)
                Spacer(minLength:0)
            }
            .padding(.horizontal,11).frame(maxWidth:.infinity,minHeight:68)
            .background(BudvivaPalette(store.theme).surface,in:RoundedRectangle(cornerRadius:17))
        }.buttonStyle(.plain)
    }
}

struct EntryEditor: View {
    @EnvironmentObject var store:FinanceStore
    @Environment(\.dismiss) private var dismiss
    var entry:Movement?
    @State private var type="expense"
    @State private var title=""
    @State private var amount=""
    @State private var category="alimentacion"
    @State private var date=Date()
    @State private var note=""
    @State private var method="card"
    @State private var invalid=false
    @State private var confirmDelete=false
    @State private var previewOriginal:URL?
    @State private var previewCopies:[URL]=[]
    var body:some View {
        NavigationStack {
            Form {
                Section("Importe") { TextField("0,00 €",text:$amount).keyboardType(.decimalPad).font(.title2) }
                Section("Movimiento") {
                    Picker("Tipo",selection:$type) { Text("Gasto").tag("expense");Text("Ingreso").tag("income") }
                        .onChange(of:type) { _,next in category=next=="income" ? "nomina":"alimentacion" }
                    TextField("Concepto",text:$title)
                    Picker("Categoría",selection:$category) {
                        ForEach((type=="income" ? FinanceCategory.income:FinanceCategory.expense).indices,id:\.self) { i in
                            let item=(type=="income" ? FinanceCategory.income:FinanceCategory.expense)[i]
                            Text(item.1).tag(item.0)
                        }
                    }
                    DatePicker("Fecha",selection:$date,in:...Date(),displayedComponents:.date)
                    Picker("Método",selection:$method) {
                        Text("Tarjeta").tag("card");Text("Efectivo").tag("cash");Text("Otro").tag("other")
                    }
                    TextField("Nota",text:$note)
                }
                if let entry,let originals=entry.sourceDocumentIds,!originals.isEmpty {
                    Section("Documentos originales") {
                        ForEach(originals,id:\.self) { id in
                            Button {
                                do {
                                    let url=try store.previewOriginal(id)
                                    previewCopies.append(url)
                                    previewOriginal=url
                                }catch {
                                    store.errorMessage="No se pudo abrir el original: "+error.localizedDescription
                                }
                            } label:{
                                Label("Abrir documento original",systemImage:"doc.text")
                            }
                        }
                    }
                }
                if entry != nil {
                    Section {
                        Button("Eliminar movimiento",role:.destructive) { confirmDelete=true }
                    }
                }
            }
            .navigationTitle(entry == nil ? "Nuevo movimiento":"Editar movimiento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement:.cancellationAction) { Button("Cancelar"){dismiss()} }
                ToolbarItem(placement:.confirmationAction) { Button("Guardar"){save()} }
            }
            .alert("Revisa los datos",isPresented:$invalid) { Button("Aceptar",role:.cancel){} }
                message:{Text("Introduce un concepto y una cantidad válida mayor de cero.")}
            .confirmationDialog("¿Eliminar este movimiento?",isPresented:$confirmDelete,titleVisibility:.visible) {
                Button("Eliminar definitivamente",role:.destructive) {
                    guard let entry else { return }
                    store.delete(entry.id)
                    dismiss()
                }
                Button("Cancelar",role:.cancel) {}
            } message: {
                Text("Se eliminará el movimiento de este iPhone. Esta acción no borra los gastos de Compartidos ni las copias descargadas.")
            }
            .quickLookPreview($previewOriginal)
            .onDisappear {
                for url in previewCopies {try? FileManager.default.removeItem(at:url)}
                previewCopies=[]
            }
            .onAppear {
                guard let entry else { return }
                type=entry.type;title=entry.title;amount=String(format:"%.2f",Double(entry.amount)/100).replacingOccurrences(of:".",with:",")
                category=entry.category;date=FinanceFormat.parsedDate(entry.date);note=entry.note ?? "";method=entry.method ?? "card"
            }
        }
    }
    private func save() {
        guard !title.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty,let cents=FinanceFormat.cents(amount) else { invalid=true;return }
        let next=Movement(id:entry?.id ?? UUID().uuidString,type:type,amount:cents,date:FinanceFormat.date(date),
                          title:String(title.prefix(90)),category:category,method:method,note:String(note.prefix(200)),
                          receiptItems:type=="expense" ? entry?.receiptItems:nil,
                          sourceDocumentIds:entry?.sourceDocumentIds,importSource:entry?.importSource,
                          recurringId:entry?.recurringId,occurrenceDate:entry?.occurrenceDate)
        if store.save(next) { dismiss() }
    }
}

struct BudgetsScreen: View {
    @EnvironmentObject var store:FinanceStore
    @State private var editingCategory:String?
    @State private var amount=""
    private var current: [Movement] { store.current.filter { $0.type == "expense" } }
    var body: some View {
        List {
            Section("Avisos de gasto") {
                Toggle("Avisarme al alcanzar un límite",isOn:Binding(get:{store.data.budgetAlerts.enabled},set:{value in store.write{$0.budgetAlerts.enabled=value}}))
                Picker("Umbral",selection:Binding(get:{store.data.budgetAlerts.threshold},set:{n in store.write{$0.budgetAlerts.threshold=n}})) {
                    Text("70 %").tag(70);Text("80 %").tag(80);Text("90 %").tag(90)
                }.disabled(!store.data.budgetAlerts.enabled)
            }
            Section("Límites por categoría") {
                ForEach(FinanceCategory.expense.indices,id:\.self) { i in
                    let item=FinanceCategory.expense[i]
                    let used=current.filter{$0.category==item.0}.reduce(0){$0+$1.amount}
                    let limit=store.data.budgets[item.0]
                    Button {
                        editingCategory=item.0
                        amount=limit.map { String(format:"%.2f",Double($0)/100).replacingOccurrences(of:".",with:",") } ?? ""
                    } label: {
                        VStack(alignment:.leading,spacing:6) {
                            HStack {
                                Text(item.1).foregroundStyle(.primary)
                                Spacer()
                                Text(limit.map{FinanceFormat.money($0)} ?? "Sin límite").foregroundStyle(.secondary)
                            }
                            if let limit,limit>0 {
                                ProgressView(value:min(1,Double(used)/Double(limit)))
                                    .tint(used>=limit ? .red : BudvivaPalette(store.theme).accent)
                            }
                            Text("Gastados: "+FinanceFormat.money(used)).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
        }.scrollContentBackground(.hidden)
         .background(BudvivaPalette(store.theme).canvas.ignoresSafeArea())
         .navigationTitle("Presupuestos")
        .sheet(item:Binding(get:{editingCategory.map{CategoryID(id:$0)}},set:{editingCategory=$0?.id})) { chosen in
            NavigationStack {
                Form {
                    Text("Límite mensual de "+FinanceCategory.title(chosen.id)).font(.headline)
                    TextField("Importe en euros",text:$amount).keyboardType(.decimalPad)
                    Button("Eliminar límite",role:.destructive){store.setBudget(chosen.id,amount:nil);editingCategory=nil}
                }
                .navigationTitle("Presupuesto")
                .toolbar {
                    ToolbarItem(placement:.cancellationAction){Button("Cancelar"){editingCategory=nil}}
                    ToolbarItem(placement:.confirmationAction){Button("Guardar"){
                        if let cents=FinanceFormat.cents(amount) {store.setBudget(chosen.id,amount:cents);editingCategory=nil}
                    }}
                }
            }.presentationDetents([.medium])
        }
    }
}
struct CategoryID: Identifiable { var id:String }

struct StatisticsScreen: View {
    @EnvironmentObject var store:FinanceStore
    @State private var months=6
    struct MonthPoint:Identifiable { let month:String;let income:Int;let expense:Int;var id:String{month} }
    var points:[MonthPoint] {
        let cal=Calendar.current
        return (0..<months).reversed().compactMap { back in
            guard let date=cal.date(byAdding:.month,value:-back,to:Date()) else{return nil}
            let key=String(FinanceFormat.date(date).prefix(7))
            let entries=store.data.transactions.filter{$0.date.hasPrefix(key)}
            return MonthPoint(month:key,income:entries.filter{$0.type=="income"}.reduce(0){$0+$1.amount},expense:entries.filter{$0.type=="expense"}.reduce(0){$0+$1.amount})
        }
    }
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                Picker("Periodo",selection:$months) { Text("3 meses").tag(3);Text("6 meses").tag(6);Text("12 meses").tag(12) }.pickerStyle(.segmented)
                Chart {
                    ForEach(points) { p in
                        BarMark(x:.value("Mes",p.month),y:.value("Ingresos",Double(p.income)/100))
                            .foregroundStyle(by:.value("Tipo","Ingresos")).position(by:.value("Tipo","Ingresos"))
                        BarMark(x:.value("Mes",p.month),y:.value("Gastos",Double(p.expense)/100))
                            .foregroundStyle(by:.value("Tipo","Gastos")).position(by:.value("Tipo","Gastos"))
                    }
                }.frame(height:260)
                Text("Gastos por categoría").font(.headline)
                ForEach(FinanceCategory.expense.indices,id:\.self) { i in
                    let id=FinanceCategory.expense[i].0, name=FinanceCategory.expense[i].1
                    let sum=store.data.transactions.filter { $0.type=="expense" && $0.category==id && points.map(\.month).contains(String($0.date.prefix(7))) }.reduce(0){$0+$1.amount}
                    if sum>0 { HStack {Text(name);Spacer();Text(FinanceFormat.money(sum))}.font(.subheadline) }
                }
                Text("Los importes son registros y no constituyen asesoramiento financiero.")
                    .font(.caption).foregroundStyle(.secondary)
            }.padding(17)
        }.navigationTitle("Estadísticas")
    }
}
