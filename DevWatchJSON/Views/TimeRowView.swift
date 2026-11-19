import DevWatchCore
import SwiftUI

struct TimeRowView: View {
    let line: Int
    let time: String
    let metrics: JSONMetrics

    var body: some View {
        JSONRowView(
            line: line,
            name: "time",
            token: .string(time),
            showsComma: true,
            metrics: metrics,
            emphasizesValue: true
        )
    }
}
