import Foundation

struct TimezoneInfo: Identifiable, Codable, Hashable {
    let id: String
    let displayName: String
    let identifier: String
    var isEnabled: Bool

    var timeZone: TimeZone? {
        TimeZone(identifier: identifier)
    }
}
