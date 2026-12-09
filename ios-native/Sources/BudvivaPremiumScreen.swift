import SwiftUI
import StoreKit

/// Presentación de las compras reales en App Store. Nunca se muestran precios
/// codificados: se usan los precios localizados que devuelve StoreKit.
struct BudvivaPremiumScreen: View {
    @EnvironmentObject private var premium: BudvivaPremiumStore
    @EnvironmentObject private var store: FinanceStore
    @Environment(\.openURL) private var openURL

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
                }
            }

            Section("Qué incluye Premium") {
                Label("Historial comparativo de todos los meses",systemImage:"calendar")
                Label("Clasificación histórica de gastos por categorías",systemImage:"chart.bar.xaxis")
                Label("Evolución de ingresos, gastos y balance",systemImage:"chart.line.uptrend.xyaxis")
                Text("Tus registros, presupuestos, ahorro, importaciones y Compartidos existentes siguen disponibles sin Premium.")
                    .font(.footnote).foregroundStyle(.secondary)
            }

            if premium.isPremium {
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
                Button("Gestionar o cancelar en Apple") {
                    guard let url=URL(string:"https://apps.apple.com/account/subscriptions") else { return }
                    openURL(url)
                }
                Text("La suscripción se renueva automáticamente según el periodo elegido. El precio y las condiciones finales aparecen en la confirmación de App Store. Puedes cancelarla desde las suscripciones de tu cuenta de Apple.")
                    .font(.footnote).foregroundStyle(.secondary)
                Link("Política de privacidad",destination:BudvivaPublicWebsite.privacy)
                Link("Condiciones de uso de Apple (EULA)",destination:URL(string:"https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
            }
        }
        .navigationTitle("Premium")
        .task { await premium.refreshEntitlement() }
        .alert("Budviva Premium",isPresented:Binding(
            get:{premium.message != nil},
            set:{if !$0 { premium.message=nil }}
        )) {
            Button("Aceptar") {premium.message=nil}
        } message: {Text(premium.message ?? "")}
    }
}
