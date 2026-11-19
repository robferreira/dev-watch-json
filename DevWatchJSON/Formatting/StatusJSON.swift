import Foundation

public enum JSONToken: Equatable, Sendable {
    case string(String)
    case number(Int)
    case null

    /// Texto JSON do valor, usado em testes e em acessibilidade.
    /// A tela nativa não desenha o arquivo como uma string única.
    public var sourceText: String {
        switch self {
        case let .string(value):
            return "\"\(value)\""
        case let .number(value):
            return String(value)
        case .null:
            return "null"
        }
    }
}

public enum StatusJSON {
    public static let weatherFallback = "--"

    public static func stepsToken(_ steps: DataAvailability<Int>) -> JSONToken {
        switch steps {
        case let .available(value):
            return .number(value)
        case .loading, .unavailable:
            return .null
        }
    }

    /// Clima continua string. Sem dado, o fallback é `"--"`, não um número.
    public static func weatherToken(_ weather: DataAvailability<String>) -> JSONToken {
        switch weather {
        case let .available(value):
            return .string(value)
        case .loading, .unavailable:
            return .string(weatherFallback)
        }
    }

    /// Percentual conhecido permanece string com `%`. Valor desconhecido vira `null`.
    public static func batteryToken(_ battery: DataAvailability<String>) -> JSONToken {
        switch battery {
        case let .available(value):
            return .string(value)
        case .loading, .unavailable:
            return .null
        }
    }
}
