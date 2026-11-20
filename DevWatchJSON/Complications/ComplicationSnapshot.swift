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
    case number(Int)
    case string(String)

    public var plainText: String {
        switch self {
        case .pending, .null:
            return "null"
        case let .number(value):
            return String(value)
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
        case let .number(value):
            try container.encode("number", forKey: .kind)
            try container.encode(value, forKey: .text)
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
        case "number":
            self = .number(try container.decode(Int.self, forKey: .text))
        case "string":
            self = .string(try container.decode(String.self, forKey: .text))
        default:
            self = .pending
        }
    }
}

/// Estado que a extensão desenha. Não inclui a hora: ela continua no mostrador.
public struct ComplicationSnapshot: Equatable, Sendable, Codable {
    public var date: ComplicationValue
    public var steps: ComplicationValue
    public var weather: ComplicationValue
    public var battery: ComplicationValue
    public var updatedAt: Date

    public init(
        date: ComplicationValue,
        steps: ComplicationValue,
        weather: ComplicationValue,
        battery: ComplicationValue,
        updatedAt: Date
    ) {
        self.date = date
        self.steps = steps
        self.weather = weather
        self.battery = battery
        self.updatedAt = updatedAt
    }

    /// Amostra só da galeria e da prévia. O mostrador não grava este valor.
    public static let sample = ComplicationSnapshot(
        date: .string("19/11/2026"),
        steps: .number(8421),
        weather: .string("24°C"),
        battery: .string("78%"),
        updatedAt: Date(timeIntervalSinceReferenceDate: 0)
    )

    /// Nada gravado ainda. Os fallbacks seguem o app: data do dia, `null`, `"--"`, `null`.
    public static let unavailable = ComplicationSnapshot(
        date: .string("--"),
        steps: .null,
        weather: .string(StatusJSON.weatherFallback),
        battery: .null,
        updatedAt: Date(timeIntervalSinceReferenceDate: 0)
    )

    public var displayedDate: ComplicationValue {
        if case let .string(text) = date, !text.isEmpty {
            return date
        }
        return .string("--")
    }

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
        date == other.date && steps == other.steps && weather == other.weather && battery == other.battery
    }

    /// Mantém o último valor concreto enquanto a leitura nova ainda está em andamento.
    public func resolvingPending(with previous: ComplicationSnapshot?) -> ComplicationSnapshot {
        ComplicationSnapshot(
            date: date,
            steps: steps.keepingPrevious(previous?.steps),
            weather: weather.keepingPrevious(previous?.weather),
            battery: battery.keepingPrevious(previous?.battery),
            updatedAt: updatedAt
        )
    }

    /// Data numérica do fuso local, como `19/11/2026`. A hora não entra.
    public static func localDateText(from date: Date, calendar: Calendar = .autoupdatingCurrent) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "dd/MM/yyyy"
        return formatter.string(from: date)
    }

    /// Meia-noite local do dia seguinte. A complicação troca a data nesse instante.
    public static func nextLocalDay(after date: Date, calendar: Calendar = .autoupdatingCurrent) -> Date {
        let start = calendar.startOfDay(for: date)
        return calendar.date(byAdding: .day, value: 1, to: start)
            ?? date.addingTimeInterval(24 * 60 * 60)
    }

    public func withLocalDate(_ date: Date, calendar: Calendar = .autoupdatingCurrent) -> ComplicationSnapshot {
        var copy = self
        copy.date = .string(Self.localDateText(from: date, calendar: calendar))
        return copy
    }

    private enum CodingKeys: String, CodingKey {
        case date
        case steps
        case weather
        case battery
        case updatedAt
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(date, forKey: .date)
        try container.encode(steps, forKey: .steps)
        try container.encode(weather, forKey: .weather)
        try container.encode(battery, forKey: .battery)
        try container.encode(updatedAt, forKey: .updatedAt)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        date = try container.decodeIfPresent(ComplicationValue.self, forKey: .date) ?? .string("--")
        steps = try container.decode(ComplicationValue.self, forKey: .steps)
        weather = try container.decode(ComplicationValue.self, forKey: .weather)
        battery = try container.decode(ComplicationValue.self, forKey: .battery)
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }

    public static func make(
        from status: WatchStatus,
        now: Date,
        calendar: Calendar = .autoupdatingCurrent
    ) -> ComplicationSnapshot {
        ComplicationSnapshot(
            date: .string(localDateText(from: now, calendar: calendar)),
            steps: stepsValue(status.steps),
            weather: weatherValue(status.weather),
            battery: batteryValue(status.battery),
            updatedAt: now
        )
    }

    private static func stepsValue(_ steps: DataAvailability<Int>) -> ComplicationValue {
        switch steps {
        case .loading:
            return .pending
        case let .available(value):
            return .number(value)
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
