import DevWatchCore
import Foundation
import WidgetKit

/// Grava o snapshot e pede uma recarga da complicação.
///
/// O WidgetKit não atualiza a cada segundo. A hora do mostrador continua
/// sendo a do sistema. Esta recarga acontece quando passos, clima ou bateria
/// mudam enquanto o app está aberto.
enum ComplicationReloader {
    static func publish(
        _ status: WatchStatus,
        now: Date = Date(),
        locale: Locale = .autoupdatingCurrent
    ) {
        let proposed = ComplicationSnapshot.make(from: status, now: now, locale: locale)
        let previous = ComplicationSnapshotStore.load()
        let resolved = proposed.resolvingPending(with: previous)
        guard resolved.hasResolvedValue else {
            return
        }
        if let previous, previous.hasSameValues(as: resolved) {
            return
        }
        ComplicationSnapshotStore.save(resolved)
        WidgetCenter.shared.reloadTimelines(ofKind: DevWatchComplicationKind.status)
    }
}
