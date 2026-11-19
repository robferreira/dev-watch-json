import DevWatchCore
import SwiftUI

@main
struct DevWatchJSONApp: App {
    @StateObject private var viewModel = AppDependencies.makeViewModel()

    var body: some Scene {
        WindowGroup {
            StatusView(viewModel: viewModel)
                .onValueChange(of: viewModel.status) { status in
                    ComplicationReloader.publish(status)
                }
        }
    }
}
