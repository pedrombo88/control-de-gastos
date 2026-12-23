import Foundation
import SwiftUI
import StoreKit

/// Verificación local de compras de App Store. Nunca se concede Premium por un
/// flag persistido ni por el simple resultado de la interfaz de compra.
@MainActor
final class BudvivaPremiumStore: ObservableObject {
    static let monthlyID = "com.budviva.app.premium.monthly"
    static let yearlyID = "com.budviva.app.premium.yearly"
    static let productIDs: Set<String> = [monthlyID, yearlyID]

    @Published private(set) var products: [Product] = []
    @Published private(set) var isPremium = false
    @Published private(set) var activeProductID: String?
    @Published private(set) var isLoading = false
    @Published private(set) var isPurchasing = false
    @Published var message: String?

    private var updates: Task<Void, Never>?

    init() {
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                guard let self else { break }
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self.refreshEntitlement()
            }
        }
        Task { await reload() }
    }

    deinit { updates?.cancel() }

    func reload() async {
        isLoading = true
        defer { isLoading = false }
        do {
            let loaded = try await Product.products(for: Self.productIDs)
            products = loaded.sorted { ($0.id == Self.yearlyID ? 0 : 1) < ($1.id == Self.yearlyID ? 0 : 1) }
            message = loaded.isEmpty
                ? "Las suscripciones aún no están disponibles en App Store. Comprueba su configuración y el contrato de aplicaciones de pago."
                : nil
        } catch {
            message = "No se pudieron consultar los precios en App Store: \(error.localizedDescription)"
        }
        await refreshEntitlement()
    }

    func refreshEntitlement() async {
        var currentID: String?
        var latestExpiry = Date.distantPast
        let now = Date()
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            guard Self.productIDs.contains(transaction.productID),
                  transaction.revocationDate == nil,
                  let expiry = transaction.expirationDate,
                  expiry > now else { continue }
            if expiry > latestExpiry {
                latestExpiry = expiry
                currentID = transaction.productID
            }
        }
        activeProductID = currentID
        isPremium = currentID != nil
    }

    func purchase(_ product: Product) async {
        guard Self.productIDs.contains(product.id), !isPurchasing else { return }
        isPurchasing = true
        defer { isPurchasing = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(.verified(let transaction)):
                await transaction.finish()
                await refreshEntitlement()
                message = isPremium ? "Budviva Premium está activo." : "La compra se ha registrado. Estamos comprobando el estado de la suscripción."
            case .success(.unverified):
                message = "La compra no ha podido verificarse. No se ha activado Premium."
            case .pending:
                message = "La compra está pendiente de autorización o confirmación de Apple."
            case .userCancelled:
                break
            @unknown default:
                message = "Apple ha devuelto un estado de compra no reconocido."
            }
        } catch {
            message = "No se pudo completar la compra: \(error.localizedDescription)"
        }
    }

    func restore() async {
        isLoading = true
        defer { isLoading = false }
        do {
            try await AppStore.sync()
            await refreshEntitlement()
            message = isPremium
                ? "Suscripción Premium restaurada."
                : "No se ha encontrado ninguna suscripción Premium activa para esta cuenta de Apple."
        } catch {
            message = "No se pudieron restaurar las compras: \(error.localizedDescription)"
        }
    }

    func product(id: String) -> Product? { products.first { $0.id == id } }
}
