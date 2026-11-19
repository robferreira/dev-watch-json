import DevWatchCore
import Foundation
@preconcurrency import HealthKit

/// Consulta os passos de hoje no HealthKit.
///
/// Este arquivo só compila no SDK do watchOS, dentro do Xcode.
/// Não foi compilado no Windows.
///
/// A contagem usa `HKStatisticsQuery` com `.cumulativeSum`, que é a agregação
/// do HealthKit para somar `stepCount` sem duplicar amostras sobrepostas das
/// fontes. Amostras que começam antes da meia-noite ficam de fora
/// (`.strictStartDate`). O observador só fica ativo com o app aberto:
/// não há `enableBackgroundDelivery`.
@MainActor
final class HealthService: HealthServiceProtocol {
    private let store = HKHealthStore()
    private let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount)
    private var observerQuery: HKObserverQuery?

    public func requestAuthorization() async -> PermissionState {
        guard HKHealthStore.isHealthDataAvailable(), let stepType else {
            return .unavailable
        }
        do {
            try await store.requestAuthorization(toShare: [], read: [stepType])
            // Sucesso não significa que a leitura foi concedida.
            // O HealthKit esconde essa resposta de propósito.
            return .requested
        } catch let error as HKError {
            switch error.code {
            case .errorAuthorizationDenied, .errorHealthDataRestricted:
                return .denied
            case .errorAuthorizationNotDetermined:
                return .notDetermined
            default:
                return .unavailable
            }
        } catch {
            return .unavailable
        }
    }

    public func stepsToday(now: Date) async throws -> Int {
        guard HKHealthStore.isHealthDataAvailable(), let stepType else {
            throw HealthServiceError.unavailable
        }
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: now)
        let predicate = HKQuery.predicateForSamples(
            withStart: start,
            end: now,
            options: .strictStartDate
        )
        let store = self.store
        let quantityType = stepType

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: quantityType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, error in
                if let error {
                    continuation.resume(throwing: Self.map(error))
                    return
                }
                let count = statistics?.sumQuantity()?.doubleValue(for: HKUnit.count()) ?? 0
                let steps = Int(count.rounded(.toNearestOrAwayFromZero))
                continuation.resume(returning: max(steps, 0))
            }
            store.execute(query)
        }
    }

    public func startObserving(onChange: @escaping @MainActor () -> Void) {
        guard let stepType else {
            return
        }
        stopObserving()
        let query = HKObserverQuery(sampleType: stepType, predicate: nil) { _, completionHandler, error in
            if error == nil {
                Task { @MainActor in
                    onChange()
                }
            }
            completionHandler()
        }
        observerQuery = query
        store.execute(query)
    }

    public func stopObserving() {
        guard let observerQuery else {
            return
        }
        store.stop(observerQuery)
        self.observerQuery = nil
    }

    nonisolated private static func map(_ error: Error) -> HealthServiceError {
        guard let healthError = error as? HKError else {
            return .failed
        }
        switch healthError.code {
        case .errorAuthorizationDenied, .errorHealthDataRestricted:
            return .permissionDenied
        case .errorAuthorizationNotDetermined:
            return .notDetermined
        case .errorHealthDataUnavailable:
            return .unavailable
        default:
            return .failed
        }
    }
}
