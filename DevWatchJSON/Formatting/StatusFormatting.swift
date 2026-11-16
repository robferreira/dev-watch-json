import Foundation

enum StatusFormatting {
    /// Data curta da tela, como `mon, 16 nov`.
    /// O nome vem do inglês e fica em minúsculas para caber na linha.
    /// O calendário é aplicado depois do locale.
    static func dateString(from date: Date, calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US")
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = "EEE, d MMM"
        return formatter.string(from: date).lowercased()
    }

    /// `HH:mm` em 24 horas, sem segundos.
    static func timeString(from date: Date, calendar: Calendar) -> String {
        formatted(date, calendar: calendar, pattern: "HH:mm")
    }

    /// Converte a fração pública do watchOS (0...1) em percentual inteiro.
    /// `-1` e qualquer valor fora de 0...1 significam nível desconhecido.
    static func batteryPercentage(fromLevel level: Float) -> String? {
        guard level.isFinite, level >= 0, level <= 1 else {
            return nil
        }
        let percent = Int((Double(level) * 100).rounded(.toNearestOrAwayFromZero))
        return "\(percent)%"
    }

    /// Temperatura inteira em Celsius, no formato `23°C`.
    static func temperatureCelsius(_ celsius: Double) -> String? {
        guard celsius.isFinite else {
            return nil
        }
        let rounded = Int(celsius.rounded(.toNearestOrAwayFromZero))
        return "\(rounded)°C"
    }

    private static func formatted(_ date: Date, calendar: Calendar, pattern: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.dateFormat = pattern
        return formatter.string(from: date)
    }
}
