import Foundation
import ServiceManagement

enum LoginItemService {
    private static let defaultConfiguredKey = "kastor.didConfigureDefaultLaunchAtLogin"

    static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    static func enableByDefaultIfNeeded() {
        let defaults = UserDefaults.standard
        guard !defaults.bool(forKey: defaultConfiguredKey) else { return }
        defaults.set(true, forKey: defaultConfiguredKey)
        guard SMAppService.mainApp.status == .notRegistered else { return }
        try? SMAppService.mainApp.register()
    }

    static func set(_ enabled: Bool) throws {
        UserDefaults.standard.set(true, forKey: defaultConfiguredKey)
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}
