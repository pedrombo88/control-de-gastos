import SwiftUI
import StoreKit

/// Presentación de las compras reales en App Store. Nunca se muestran precios
/// codificados: se usan los precios localizados que devuelve StoreKit.
struct BudvivaPremiumScreen: View {
    @EnvironmentObject private var premium: BudvivaPremiumStore
    @EnvironmentObject private var store: FinanceStore
    @State private var showManageSubscriptions = false

    private var insights: PremiumInsights { PremiumInsights.calculate(data:store.data) }

    private var totalCategories: [(name:String,amount:Int)] {
        let spent = store.data.transactions.filter { $0.type == "expense" }
        return Dictionary(grouping:spent, by: { $0.category })
            .map { (key,values) in
                (name:FinanceCategory.title(key),amount:values.reduce(0) { $0+$1.amount })
            }
            .sorted { $0.amount > $1.amount }
    }

    private var historicalMonths: [(key:String,income:Int,expense:Int)] {
        let grouped = Dictionary(grouping:store.data.transactions) { String($0.date.prefix(7)) }
        return grouped.map { key,movements in
            (key:key,
             income:movements.filter{$0.type=="income"}.reduce(0){$0+$1.amount},
             expense:movements.filter{$0.type=="expense"}.reduce(0){$0+$1.amount})
        }.sorted { $0.key > $1.key }
    }

    var body: some View {
        List {
            Section {
                HStack(spacing:12) {
                    Image(systemName:"crown.fill")
                        .font(.largeTitle).foregroundStyle(.yellow)
                    VStack(alignment:.leading,spacing:4) {
                        Text("Budviva Premium").font(.title2.bold())
                        Text(premium.isPremium ? "Suscripción activa" : "Análisis avanzado de tus finanzas")
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical,8)
                if premium.isPremium {
                    Label("Tu suscripción se ha verificado con App Store.",systemImage:"checkmark.seal.fill")
                        .foregroundStyle(.green)
                    Text(premium.activeProductID == BudvivaPremiumStore.monthlyID
                         ? "Plan mensual activo · Puedes pasarte al anual en cualquier momento."
                         : premium.activeProductID == BudvivaPremiumStore.yearlyID
                         ? "Plan anual activo · Puedes volver al mensual desde Apple."
                         : "Gestiona o cambia tu plan desde Apple.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }

            Section("Qué incluye Premium") {
                Label("Informe financiero mensual descargable en PDF",systemImage:"doc.richtext")
                Label("Análisis por participantes de Compartidos",systemImage:"person.2.chart.bar")
                Label("Radar de ahorro: oportunidades y gastos prescindibles",systemImage:"sparkles")
                Label("Previsión de gasto y alertas avanzadas de presupuesto",systemImage:"chart.line.uptrend.xyaxis")
                Label("Control de costes recurrentes",systemImage:"arrow.triangle.2.circlepath")
                Label("Historial comparativo de todos los meses",systemImage:"calendar")
                Label("Clasificación histórica de gastos por categorías",systemImage:"chart.bar.xaxis")
                Label("Evolución de ingresos, gastos y balance",systemImage:"chart.line.uptrend.xyaxis")
                Text("Tus registros, presupuestos, ahorro, importaciones y Compartidos existentes siguen disponibles sin Premium.")
                    .font(.footnote).foregroundStyle(.secondary)
            }

            if premium.isPremium {
                Section("Tus herramientas Premium") {
                    NavigationLink {
                        PremiumMonthlyReportScreen()
                    } label: {
                        Label("Informe mensual en PDF",systemImage:"doc.richtext")
                            .font(.subheadline.bold())
                    }
                    .accessibilityIdentifier("budviva-premium-monthly-pdf")
                    NavigationLink {
                        PremiumSharedAnalysisScreen()
                    } label: {
                        Label("Análisis avanzado de Compartidos",systemImage:"person.2")
                            .font(.subheadline.bold())
                    }
                    .accessibilityIdentifier("budviva-premium-shared-analysis")
                }
                Section("Radar de ahorro · este mes") {
                    HStack {
                        Label("Gastos registrados",systemImage:"eurosign.circle")
                        Spacer()
                        Text(FinanceFormat.money(insights.currentExpenses)).bold()
                    }
                    if let forecast = insights.forecastMonthExpenses {
                        VStack(alignment:.leading,spacing:4) {
                            Label("Previsión de cierre del mes",systemImage:"chart.line.uptrend.xyaxis")
                                .font(.subheadline.bold())
                            Text(FinanceFormat.money(forecast))
                                .font(.title2.bold())
                            Text("Estimación lineal según el ritmo de gasto registrado hasta hoy. No incluye gastos futuros desconocidos.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    } else {
                        Text("La previsión del mes se mostrará a partir del día 7, si has registrado gastos.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    VStack(alignment:.leading,spacing:5) {
                        Label("Productos prescindibles identificados",systemImage:"cart")
                            .font(.subheadline.bold())
                        Text(FinanceFormat.money(insights.discretionaryItems))
                            .font(.title2.bold())
                        Text("Suma de productos que has marcado «No necesario» en los tickets del mes. Es gasto revisable, no un ahorro garantizado.")
                            .font(.footnote).foregroundStyle(.secondary)
                        if insights.unclassifiedItems > 0 {
                            Text("\(insights.unclassifiedItems) productos pendientes de clasificar en tus tickets.")
                                .font(.footnote).foregroundStyle(.orange)
                        } else if insights.classifiedItems == 0 {
                            Text("Clasifica los productos al importar tickets para descubrir oportunidades concretas.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                    if insights.estimatedMonthlyRecurring > 0 {
                        VStack(alignment:.leading,spacing:4) {
                            Label("Pagos recurrentes previstos",systemImage:"calendar.badge.clock")
                                .font(.subheadline.bold())
                            Text("\(FinanceFormat.money(insights.estimatedMonthlyRecurring)) al mes")
                                .font(.title3.bold())
                            Text("Estimación a partir de las reglas recurrentes activas. No son cargos bancarios confirmados.")
                                .font(.footnote).foregroundStyle(.secondary)
                        }
                    }
                }
                Section("Alertas Premium · presupuestos") {
                    if insights.budgetRisks.isEmpty {
                        Text("No se proyectan excesos con los datos actuales. Revisa que tus presupuestos y movimientos estén actualizados.")
                            .font(.footnote).foregroundStyle(.secondary)
                    } else {
                        ForEach(insights.budgetRisks.prefix(5)) { risk in
                            VStack(alignment:.leading,spacing:5) {
                                Label(FinanceCategory.title(risk.category),systemImage:"exclamationmark.triangle.fill")
                                    .foregroundStyle(.orange).font(.subheadline.bold())
                                Text("Presupuesto: \(FinanceFormat.money(risk.limit)) · Gastado: \(FinanceFormat.money(risk.actual))")
                                    .font(.caption)
                                Text("Posible cierre: \(FinanceFormat.money(risk.projected))")
                                    .font(.subheadline.bold())
                            }.padding(.vertical,4)
                        }
                        Text("Avisos basados en proyección lineal; cambiarán al añadir movimientos.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                }
                Section("Cambiar de plan") {
                    Text("Los planes mensual y anual incluyen las mismas funciones. Solo cambia el periodo y el precio de renovación.")
                        .font(.footnote).foregroundStyle(.secondary)
                    if premium.isLoading {
                        ProgressView("Consultando App Store…")
                    }
                    ForEach(premium.products,id:\.id) { product in
                        VStack(alignment:.leading,spacing:8) {
                            HStack {
                                Text(product.id == BudvivaPremiumStore.yearlyID ? "Premium anual" : "Premium mensual").bold()
                                Spacer()
                                Text(product.displayPrice).bold()
                            }
                            if premium.activeProductID == product.id {
                                Label("Plan activo",systemImage:"checkmark.circle.fill")
                                    .foregroundStyle(.green)
                                    .font(.subheadline)
                            } else {
                                Button(product.id == BudvivaPremiumStore.yearlyID
                                       ? "Cambiar a Premium anual"
                                       : "Cambiar a Premium mensual") {
                                    showManageSubscriptions = true
                                }
                                .buttonStyle(.borderedProminent)
                                .accessibilityIdentifier(product.id == BudvivaPremiumStore.yearlyID
                                                          ? "budviva-change-to-yearly"
                                                          : "budviva-change-to-monthly")
                            }
                        }.padding(.vertical,4)
                    }
                    if premium.products.isEmpty && !premium.isLoading {
                        Button("Consultar planes en Apple") { showManageSubscriptions = true }
                        Button("Actualizar precios") { Task { await premium.reload() } }
                    }
                    Text("Apple gestiona el cambio de modalidad y te indica cuándo se aplicará. No necesitas contratar ambas suscripciones.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Section("Comparativa entre meses") {
                    if historicalMonths.count < 2 {
                        Text("Necesitas movimientos de al menos dos meses para comparar.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(0..<(historicalMonths.count-1),id:\.self) { i in
                            let month = historicalMonths[i]
                            let previous = historicalMonths[i+1]
                            let expenseDifference = month.expense - previous.expense
                            VStack(alignment:.leading,spacing:5) {
                                Text("\(month.key) frente a \(previous.key)").font(.headline)
                                HStack {
                                    Text("Variación de gastos")
                                    Spacer()
                                    Text("\(expenseDifference > 0 ? "+" : "")\(FinanceFormat.money(expenseDifference))")
                                        .foregroundStyle(expenseDifference > 0 ? .red : .green)
                                        .bold()
                                }.font(.subheadline)
                            }.padding(.vertical,3)
                        }
                    }
                }
                Section("Evolución mensual") {
                    if historicalMonths.isEmpty {
                        Text("Añade movimientos para obtener estadísticas históricas.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(historicalMonths.indices,id:\.self) { i in
                            let month = historicalMonths[i]
                            VStack(alignment:.leading,spacing:5) {
                                Text(month.key).font(.headline)
                                HStack {
                                    Text("Ingresos \(FinanceFormat.money(month.income))")
                                    Spacer()
                                    Text("Gastos \(FinanceFormat.money(month.expense))")
                                }.font(.caption)
                                Text("Balance: \(FinanceFormat.money(month.income-month.expense))")
                                    .font(.subheadline.bold())
                            }
                            .padding(.vertical,3)
                        }
                    }
                }
                Section("Categorías · histórico total") {
                    if totalCategories.isEmpty {
                        Text("Aún no tienes gastos registrados.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(totalCategories.indices,id:\.self) { i in
                            let row = totalCategories[i]
                            HStack {
                                Text(row.name)
                                Spacer()
                                Text(FinanceFormat.money(row.amount)).bold()
                            }
                        }
                    }
                }
            } else {
                Section("Elegir suscripción") {
                    if premium.isLoading {
                        ProgressView("Consultando App Store…")
                    }
                    ForEach(premium.products,id:\.id) { product in
                        VStack(alignment:.leading,spacing:8) {
                            HStack(alignment:.firstTextBaseline) {
                                Text(product.id == BudvivaPremiumStore.yearlyID ? "Premium anual" : "Premium mensual").bold()
                                Spacer()
                                Text(product.displayPrice).bold()
                            }
                            Button {
                                Task { await premium.purchase(product) }
                            } label: {
                                Text("Suscribirme a \(product.displayPrice)")
                                    .frame(maxWidth:.infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(premium.isPurchasing || premium.isLoading)
                        }.padding(.vertical,5)
                    }
                    if premium.products.isEmpty && !premium.isLoading {
                        Text("Las suscripciones aún no están disponibles en App Store. Revisa su configuración.")
                            .font(.footnote).foregroundStyle(.secondary)
                        Button("Volver a consultar") { Task { await premium.reload() } }
                    }
                }
            }

            Section("Gestionar suscripción") {
                Button("Restaurar compras") { Task { await premium.restore() } }
                    .disabled(premium.isLoading || premium.isPurchasing)
                Button("Cambiar, gestionar o cancelar en Apple") {
                    showManageSubscriptions = true
                }
                Text("La suscripción se renueva automáticamente según el periodo elegido. El precio y las condiciones finales aparecen en la confirmación de App Store. Puedes cancelarla desde las suscripciones de tu cuenta de Apple.")
                    .font(.footnote).foregroundStyle(.secondary)
                Link("Política de privacidad",destination:BudvivaPublicWebsite.privacy)
                Link("Condiciones de uso de Apple (EULA)",destination:URL(string:"https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
            }
        }
        .navigationTitle("Premium")
        .manageSubscriptionsSheet(isPresented:$showManageSubscriptions)
        .onChange(of:showManageSubscriptions) { _, visible in
            if !visible { Task { await premium.refreshEntitlement() } }
        }
        .task { await premium.refreshEntitlement() }
        .alert("Budviva Premium",isPresented:Binding(
            get:{premium.message != nil},
            set:{if !$0 { premium.message=nil }}
        )) {
            Button("Aceptar") {premium.message=nil}
        } message: {Text(premium.message ?? "")}
    }
}
