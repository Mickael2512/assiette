import Foundation
import HealthKit

/// Connexion Apple Santé (HealthKit) : écrit les calories et les macros
/// de chaque nouveau repas dans l'app Santé. Écriture seule, rien n'est lu.
/// Tout est silencieux en cas d'indisponibilité ou de refus : l'app ne
/// plante jamais à cause de Santé.
@MainActor final class HealthKitManager {
    static let shared = HealthKitManager()

    enum Status { case unknown, unavailable, authorized, denied }

    private(set) var status: Status = .unknown

    private let store = HKHealthStore()

    private static let energyType = HKQuantityType(.dietaryEnergyConsumed)
    private static let proteinType = HKQuantityType(.dietaryProtein)
    private static let fatType = HKQuantityType(.dietaryFatTotal)
    private static let carbsType = HKQuantityType(.dietaryCarbohydrates)

    private var writeTypes: Set<HKSampleType> {
        [Self.energyType, Self.proteinType, Self.fatType, Self.carbsType]
    }

    private init() { refreshStatus() }

    func refreshStatus() {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return }
        switch store.authorizationStatus(for: Self.energyType) {
        case .sharingAuthorized: status = .authorized
        case .sharingDenied: status = .denied
        case .notDetermined: status = .unknown
        @unknown default: status = .unknown
        }
    }

    /// Demande l'autorisation d'écrire dans Santé (feuille système).
    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return }
        do {
            try await store.requestAuthorization(toShare: writeTypes, read: [])
        } catch {
            // Refus ou erreur : on reste silencieux, l'app fonctionne sans Santé.
        }
        refreshStatus()
    }

    /// Enregistre un repas dans Santé (énergie + 3 macros, datés de l'entrée).
    /// Appelé uniquement pour les nouveaux ajouts, jamais pour l'historique.
    func save(_ entry: Entry) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        guard store.authorizationStatus(for: Self.energyType) == .sharingAuthorized else { return }
        func sample(_ type: HKQuantityType, _ value: Double, _ unit: HKUnit) -> HKQuantitySample {
            HKQuantitySample(type: type, quantity: HKQuantity(unit: unit, doubleValue: value), start: entry.date, end: entry.date)
        }
        let samples = [
            sample(Self.energyType, entry.m.kcal, .kilocalorie()),
            sample(Self.proteinType, entry.m.p, .gram()),
            sample(Self.fatType, entry.m.l, .gram()),
            sample(Self.carbsType, entry.m.g, .gram())
        ]
        try? await store.save(samples)
    }
}
