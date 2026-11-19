import Foundation

public enum StatusFormatting {
    /// Data curta da tela, como `seg, 16 nov` ou `mon, 16 nov`.
    /// Dia e mês seguem o idioma do calendário. Sem idioma definido, usam o do sistema.
    static func dateString(from date: Date, calendar: Calendar) -> String {
        var calendar = calendar
        if calendar.locale == nil {
            calendar.locale = .autoupdatingCurrent
        }
        let locale = calendar.locale ?? .autoupdatingCurrent
        let weekday = shortName(formatted(date, calendar: calendar, pattern: "EEE", locale: locale), locale: locale)
        let day = formatted(date, calendar: calendar, pattern: "d", locale: locale)
        let month = shortName(formatted(date, calendar: calendar, pattern: "LLL", locale: locale), locale: locale)
        return "\(weekday), \(day) \(month)"
    }

    /// `HH:mm` em 24 horas, sem segundos.
    static func timeString(from date: Date, calendar: Calendar) -> String {
        formatted(date, calendar: calendar, pattern: "HH:mm")
    }

    /// Converte a fração pública do watchOS (0...1) em percentual inteiro.
    /// `-1` e qualquer valor fora de 0...1 significam nível desconhecido.
    public static func batteryPercentage(fromLevel level: Float) -> String? {
        guard level.isFinite, level >= 0, level <= 1 else {
            return nil
        }
        let percent = Int((Double(level) * 100).rounded(.toNearestOrAwayFromZero))
        return "\(percent)%"
    }

    /// Temperatura inteira em Celsius, no formato `23°C`.
    public static func temperatureCelsius(_ celsius: Double) -> String? {
        guard celsius.isFinite else {
            return nil
        }
        let rounded = Int(celsius.rounded(.toNearestOrAwayFromZero))
        return "\(rounded)°C"
    }

    private static func shortName(_ symbol: String, locale: Locale) -> String {
        var text = symbol.trimmingCharacters(in: .whitespacesAndNewlines)
        while text.last == "." {
            text.removeLast()
        }
        return text.lowercased(with: locale)
    }

    private static func formatted(
        _ date: Date,
        calendar: Calendar,
        pattern: String,
        locale: Locale = Locale(identifier: "en_US_POSIX")
    ) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }
}
