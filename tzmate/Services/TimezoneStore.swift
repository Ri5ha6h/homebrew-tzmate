import Foundation

final class TimezoneStore {
    private let userDefaults: UserDefaults
    private let userDefaultsKey = "tzmate.enabledTimezones"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func loadTimezones() -> [TimezoneInfo] {
        guard
            let data = userDefaults.data(forKey: userDefaultsKey),
            let decoded = try? JSONDecoder().decode([TimezoneInfo].self, from: data)
        else {
            return Self.defaultTimezones
        }

        return decoded
    }

    func saveTimezones(_ timezones: [TimezoneInfo]) {
        guard let encoded = try? JSONEncoder().encode(timezones) else {
            return
        }

        userDefaults.set(encoded, forKey: userDefaultsKey)
    }

    static let defaultTimezones: [TimezoneInfo] = [
        TimezoneInfo(id: "utc", displayName: "UTC", identifier: "UTC", isEnabled: true),
        TimezoneInfo(id: "pst", displayName: "PST", identifier: "America/Los_Angeles", isEnabled: true),
        TimezoneInfo(id: "est", displayName: "EST", identifier: "America/New_York", isEnabled: false),
        TimezoneInfo(id: "cet", displayName: "CET", identifier: "Europe/Paris", isEnabled: false),
        TimezoneInfo(id: "gmt", displayName: "GMT", identifier: "Europe/London", isEnabled: false),
        TimezoneInfo(id: "ist", displayName: "IST", identifier: "Asia/Kolkata", isEnabled: false),
        TimezoneInfo(id: "jst", displayName: "JST", identifier: "Asia/Tokyo", isEnabled: false),
        TimezoneInfo(id: "aest", displayName: "AEST", identifier: "Australia/Sydney", isEnabled: false),
        TimezoneInfo(id: "cst", displayName: "CST", identifier: "America/Chicago", isEnabled: false),
        TimezoneInfo(id: "mst", displayName: "MST", identifier: "America/Denver", isEnabled: false),
        TimezoneInfo(id: "hkt", displayName: "HKT", identifier: "Asia/Hong_Kong", isEnabled: false),
        TimezoneInfo(id: "sgt", displayName: "SGT", identifier: "Asia/Singapore", isEnabled: false),
    ]
}
