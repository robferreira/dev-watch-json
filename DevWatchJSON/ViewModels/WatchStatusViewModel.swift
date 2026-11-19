import Combine
import Foundation

@MainActor
public final class WatchStatusViewModel: ObservableObject {
    @Published public private(set) var status: WatchStatus

    private let dateTime: any DateTimeProviding
    private let health: any HealthServiceProtocol
    private let weather: any WeatherServiceProtocol
    private let battery: any BatteryServiceProtocol
    private let healthDebounceNanoseconds: UInt64

    private var appeared = false
    private var healthGeneration = 0
    private var weatherGeneration = 0
    private var healthRefreshTask: Task<Void, Never>?
    private var sceneRefreshTask: Task<Void, Never>?
    private var notificationTokens: [NSObjectProtocol] = []

    public init(
        dateTime: any DateTimeProviding,
        health: any HealthServiceProtocol,
        weather: any WeatherServiceProtocol,
        battery: any BatteryServiceProtocol,
        healthDebounceNanoseconds: UInt64 = 5_000_000_000
    ) {
        self.dateTime = dateTime
        self.health = health
        self.weather = weather
        self.battery = battery
        self.healthDebounceNanoseconds = healthDebounceNanoseconds
        let now = dateTime.now()
        status = .initial(
            date: dateTime.formattedDate(from: now),
            time: dateTime.formattedTime(from: now)
        )
    }

    public func onAppear() async {
        let isFirstAppearance = !appeared
        appeared = true
        battery.startMonitoring()
        handleMinuteTick(dateTime.now())
        if isFirstAppearance {
            startObservers()
        }
        await refreshHealth()
        await refreshWeather()
        status.isLoading = false
    }

    public func onDisappear() {
        appeared = false
        stopObservers()
    }

    public func handleScenePhase(isActive: Bool) {
        guard appeared else {
            return
        }
        if isActive {
            battery.startMonitoring()
            handleMinuteTick(dateTime.now())
            health.startObserving { [weak self] in
                self?.scheduleHealthRefresh()
            }
            sceneRefreshTask?.cancel()
            sceneRefreshTask = Task { [weak self] in
                await self?.refreshHealth()
                await self?.refreshWeather()
            }
        } else {
            sceneRefreshTask?.cancel()
            healthRefreshTask?.cancel()
            health.stopObserving()
            weather.cancel()
            battery.stopMonitoring()
        }
    }

    public func handleMinuteTick(_ date: Date) {
        let day = dateTime.formattedDate(from: date)
        let time = dateTime.formattedTime(from: date)
        if status.date != day {
            status.date = day
        }
        if status.time != time {
            status.time = time
        }
        refreshBattery()
    }

    func refreshBattery() {
        let reading = battery.currentReading()
        status.batteryPowerState = reading.powerState
        assign(reading.percentage, to: \.battery)
    }

    func refreshHealth() async {
        healthGeneration += 1
        let generation = healthGeneration
        let permission = await health.requestAuthorization()
        guard isCurrentHealth(generation) else {
            return
        }
        status.healthPermission = permission

        switch permission {
        case .denied, .notDetermined:
            assign(.unavailable(.permissionDenied), to: \.steps)
            return
        case .unavailable:
            assign(.unavailable(.unavailable), to: \.steps)
            return
        case .unknown:
            assign(.unavailable(.failed), to: \.steps)
            return
        case .requested, .authorized:
            break
        }

        do {
            let steps = try await health.stepsToday(now: dateTime.now())
            guard isCurrentHealth(generation) else {
                return
            }
            assign(.available(steps), to: \.steps)
        } catch let error as HealthServiceError {
            guard isCurrentHealth(generation) else {
                return
            }
            assign(.unavailable(error.reason), to: \.steps)
        } catch {
            guard isCurrentHealth(generation) else {
                return
            }
            assign(.unavailable(.failed), to: \.steps)
        }
    }

    func refreshWeather() async {
        weatherGeneration += 1
        let generation = weatherGeneration
        let response = await weather.currentTemperature(now: dateTime.now())
        guard isCurrentWeather(generation) else {
            return
        }
        if case .failure(.cancelled) = response.result {
            return
        }
        status.locationPermission = response.locationPermission
        switch response.result {
        case let .success(temperature):
            let text = temperature.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else {
                assign(.unavailable(.failed), to: \.weather)
                if !status.weather.isAvailable {
                    status.weatherAttribution = nil
                }
                return
            }
            assign(.available(text), to: \.weather)
            status.weatherAttribution = response.attribution
        case let .failure(failure):
            assign(.unavailable(failure.reason), to: \.weather)
            if !status.weather.isAvailable {
                status.weatherAttribution = nil
            }
        }
    }

    func scheduleHealthRefresh() {
        healthRefreshTask?.cancel()
        let delay = healthDebounceNanoseconds
        healthRefreshTask = Task { [weak self] in
            if delay > 0 {
                try? await Task.sleep(nanoseconds: delay)
            }
            guard !Task.isCancelled, let self else {
                return
            }
            await self.refreshHealth()
        }
    }

    func waitForPendingHealthRefresh() async {
        await healthRefreshTask?.value
    }

    private func startObservers() {
        health.startObserving { [weak self] in
            self?.scheduleHealthRefresh()
        }
        let names: [Notification.Name] = [
            .NSCalendarDayChanged,
            .NSSystemClockDidChange,
            .NSSystemTimeZoneDidChange,
        ]
        notificationTokens = names.map { name in
            NotificationCenter.default.addObserver(
                forName: name,
                object: nil,
                queue: nil
            ) { [weak self] _ in
                Task { @MainActor in
                    guard let self else {
                        return
                    }
                    self.handleMinuteTick(self.dateTime.now())
                }
            }
        }
    }

    private func stopObservers() {
        sceneRefreshTask?.cancel()
        healthRefreshTask?.cancel()
        health.stopObserving()
        weather.cancel()
        battery.stopMonitoring()
        notificationTokens.forEach(NotificationCenter.default.removeObserver)
        notificationTokens.removeAll()
    }

    private func isCurrentHealth(_ generation: Int) -> Bool {
        generation == healthGeneration && !Task.isCancelled
    }

    private func isCurrentWeather(_ generation: Int) -> Bool {
        generation == weatherGeneration && !Task.isCancelled
    }

    /// Falha posterior não apaga um valor que já estava na tela.
    /// `WatchStatus` é struct, então o caminho é `WritableKeyPath`.
    /// `ReferenceWritableKeyPath` só vale para classe.
    private func assign<T>(
        _ availability: DataAvailability<T>,
        to keyPath: WritableKeyPath<WatchStatus, DataAvailability<T>>
    ) {
        switch availability {
        case .available:
            status[keyPath: keyPath] = availability
        case .loading, .unavailable:
            guard !status[keyPath: keyPath].isAvailable else {
                return
            }
            status[keyPath: keyPath] = availability
        }
    }
}
