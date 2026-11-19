import DevWatchCore
import Foundation
import WatchKit

/// Lê a bateria por `WKInterfaceDevice`.
///
/// O watchOS não oferece uma notificação pública equivalente à do iOS
/// quando o nível muda. Este serviço apenas habilita a leitura. Quem observa
/// é o `WatchStatusViewModel`: na ativação e em cada minuto em que a tela
/// está visível. Não há timer de um segundo.
///
/// Contrato usado, a confirmar no dispositivo: `batteryLevel` fica entre
/// 0 e 1 com o monitoramento ligado, e vem `-1` quando o valor é desconhecido.
/// No simulador o retorno `-1` é comum.
@MainActor
final class BatteryService: BatteryServiceProtocol {
    public func startMonitoring() {
        WKInterfaceDevice.current().isBatteryMonitoringEnabled = true
    }

    public func stopMonitoring() {
        WKInterfaceDevice.current().isBatteryMonitoringEnabled = false
    }

    public func currentReading() -> BatteryReading {
        let device = WKInterfaceDevice.current()
        let powerState = BatteryPowerState(deviceState: device.batteryState)
        guard let percentage = StatusFormatting.batteryPercentage(fromLevel: device.batteryLevel) else {
            return BatteryReading(percentage: .unavailable(.unknown), powerState: powerState)
        }
        return BatteryReading(percentage: .available(percentage), powerState: powerState)
    }
}

extension BatteryPowerState {
    init(deviceState: WKInterfaceDeviceBatteryState) {
        switch deviceState {
        case .unknown:
            self = .unknown
        case .unplugged:
            self = .unplugged
        case .charging:
            self = .charging
        case .full:
            self = .full
        @unknown default:
            self = .unknown
        }
    }
}
