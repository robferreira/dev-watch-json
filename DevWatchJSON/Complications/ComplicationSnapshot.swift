import Foundation

/// Identificador da complicação. O app e a extensão precisam usar o mesmo valor
/// em `WidgetCenter.reloadTimelines(ofKind:)`.
public enum DevWatchComplicationKind {
    public static let status = "DevWatchJSONStatus"
}

/// Valor já decidido para uma linha da complicação.
///
/// `pending` existe só enquanto o app ainda não recebeu a resposta. Ele não
/// apaga um valor anterior. Na tela, passos e bateria pendentes aparecem como
/// `null`, e o clima pendente aparece como `"--"`, o mesmo fallback do app.
public enum ComplicationValue: Equatable, Sendable, Codable {
    case pending
    case null
    case string(String)

    public var plainText: String {
        switch self {
        case .pending, .null:
            return "null"
        case let .string(text):
            return text
        }
    }

    func displayed(as fallback: ComplicationValue) -> ComplicationValue {
        self == .pending ? fallback : self
    }

    private enum CodingKeys: String, CodingKey {
        case kind
        case text
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .pending:
            try container.encode("pending", forKey: .kind)
        case .null:
            try container.encode("null", forKey: .kind)
        case let .string(text):
            try container.encode("string", forKey: .kind)
            try container.encode(text, forKey: .text)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        switch try container.decode(String.self, forKey: .kind) {
        case "pending":
            self = .pending
        case "null":
            self = .null
        case "string":
            self = .string(try container.decode(String.self, forKey: .text))
        default:
            self = .pending
        }
    }
}

/// Estado que a extensão desenha. Não inclui a hora: ela continua no mostrador.
public struct ComplicationSnapshot: Equatable, Sendable, Codable {
    public var steps: ComplicationValue
    public var weather: ComplicationValue
    public var battery: ComplicationValue
    public var updatedAt: Date

    public init(
        steps: ComplicationValue,
        weather: ComplicationValue,
        battery: ComplicationValue,
        updatedAt: Date
    ) {
        self.steps = steps
        self.weather = weather
        self.battery = battery
        self.updatedAt = updatedAt
    }

    /// Amostra da galeria de complicações. Não é uma medição real.
    public static let sample = ComplicationSnapshot(
        steps: .string("8.421"),
        weather: .string("24°C"),
        battery: .string("78%"),
        updatedAt: Date(timeIntervalSinceReferenceDate: 0)
    )

    /// Nada gravado ainda. Os fallbacks seguem o app: `null`, `"--"`, `null`.
    public static let unavailable = ComplicationSnapshot(
        steps: .null,
        weather: .string(StatusJSON.weatherFallback),
        battery: .null,
        updatedAt: Date(timeIntervalSinceReferenceDate: 0)
    )

    public var displayedSteps: ComplicationValue {
        steps.displayed(as: .null)
    }

    public var displayedWeather: ComplicationValue {
        weather.displayed(as: .string(StatusJSON.weatherFallback))
    }

    public var displayedBattery: ComplicationValue {
        battery.displayed(as: .null)
    }

    public var hasResolvedValue: Bool {
        steps != .pending || weather != .pending || battery != .pending
    }

    public func hasSameValues(as other: ComplicationSnapshot) -> Bool {
        steps == other.steps && weather == other.weather && battery == other.battery
    }

    /// Mantém o último valor concreto enquanto a leitura nova ainda está em andamento.
    public func resolvingPending(with previous: ComplicationSnapshot?) -> ComplicationSnapshot {
        ComplicationSnapshot(
            steps: steps.keepingPrevious(previous?.steps),
            weather: weather.keepingPrevious(previous?.weather),
            battery: battery.keepingPrevious(previous?.battery),
            updatedAt: updatedAt
        )
    }

    public static func make(
        from status: WatchStatus,
        now: Date,
        locale: Locale = .autoupdatingCurrent
    ) -> ComplicationSnapshot {
        ComplicationSnapshot(
            steps: stepsValue(status.steps, locale: locale),
            weather: weatherValue(status.weather),
            battery: batteryValue(status.battery),
            updatedAt: now
        )
    }

    /// Passos disponíveis viram texto agrupado, como `8.421` em pt-BR.
    /// O app principal continua mostrando o inteiro sem separador.
    public static func groupedSteps(_ steps: Int, locale: Locale) -> String {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.usesGroupingSeparator = true
        return formatter.string(from: NSNumber(value: steps)) ?? String(steps)
    }

    private static func stepsValue(_ steps: DataAvailability<Int>, locale: Locale) -> ComplicationValue {
        switch steps {
        case .loading:
            return .pending
        case let .available(value):
            return .string(groupedSteps(value, locale: locale))
        case .unavailable:
            return .null
        }
    }

    private static func weatherValue(_ weather: DataAvailability<String>) -> ComplicationValue {
        switch weather {
        case .loading:
            return .pending
        case let .available(value):
            let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
            return .string(text.isEmpty ? StatusJSON.weatherFallback : text)
        case .unavailable:
            return .string(StatusJSON.weatherFallback)
        }
    }

    private static func batteryValue(_ battery: DataAvailability<String>) -> ComplicationValue {
        switch battery {
        case .loading:
            return .pending
        case let .available(value):
            return .string(value)
        case .unavailable:
            return .null
        }
    }
}

private extension ComplicationValue {
    func keepingPrevious(_ previous: ComplicationValue?) -> ComplicationValue {
        guard self == .pending, let previous, previous != .pending else {
            return self
        }
        return previous
    }
}
