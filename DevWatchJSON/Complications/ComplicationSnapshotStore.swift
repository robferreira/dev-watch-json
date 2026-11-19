import Foundation

/// Gravador do snapshot lido pela extensão de complicação.
///
/// App Group esperado nos dois targets, o app do relógio e a extensão:
/// `group.br.com.robinsonferreira.DevWatchJSON`.
///
/// Sem esse grupo habilitado na assinatura, o app e a extensão não enxergam
/// o mesmo `UserDefaults`. A complicação fica no fallback.
public enum ComplicationSnapshotStore {
    public static let appGroupIdentifier = "group.br.com.robinsonferreira.DevWatchJSON"
    public static let storageKey = "devwatch.complication.snapshot.v1"

    public static func save(_ snapshot: ComplicationSnapshot, defaults: UserDefaults? = sharedDefaults()) {
        guard let defaults, let data = try? JSONEncoder().encode(snapshot) else {
            return
        }
        defaults.set(data, forKey: storageKey)
    }

    public static func load(defaults: UserDefaults? = sharedDefaults()) -> ComplicationSnapshot? {
        guard let data = defaults?.data(forKey: storageKey) else {
            return nil
        }
        return try? JSONDecoder().decode(ComplicationSnapshot.self, from: data)
    }

    public static func sharedDefaults() -> UserDefaults? {
        UserDefaults(suiteName: appGroupIdentifier)
    }
}
