import Foundation

@MainActor
public final class MockHealthService: HealthServiceProtocol {
    var permission: PermissionState = .requested
    var stepsResult: Result<Int, HealthServiceError> = .success(8241)
    private(set) var authorizationRequests = 0
    private(set) var stepsRequests = 0
    private(set) var stopCount = 0
    private var onChange: (@MainActor () -> Void)?

    public init() {}

    public func requestAuthorization() async -> PermissionState {
        authorizationRequests += 1
        return permission
    }

    public func stepsToday(now: Date) async throws -> Int {
        stepsRequests += 1
        return try stepsResult.get()
    }

    public func startObserving(onChange: @escaping @MainActor () -> Void) {
        self.onChange = onChange
    }

    public func stopObserving() {
        stopCount += 1
        onChange = nil
    }

    func emitChange() {
        onChange?()
    }
}
