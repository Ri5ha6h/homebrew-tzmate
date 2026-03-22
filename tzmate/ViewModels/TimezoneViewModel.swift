import Foundation

final class TimezoneViewModel: ObservableObject {
    @Published var currentDate: Date
    @Published var selectedReferenceDate: Date?
    @Published var referenceInputText: String
    @Published var referenceInputError: String?
    @Published var timezones: [TimezoneInfo]

    private let store: TimezoneStore
    private let referenceDateParser: any ReferenceDateParsing

    init(
        store: TimezoneStore = TimezoneStore(),
        referenceDateParser: any ReferenceDateParsing = ReferenceDateParser()
    ) {
        self.store = store
        self.referenceDateParser = referenceDateParser
        self.currentDate = Date()
        self.selectedReferenceDate = nil
        self.referenceInputText = ""
        self.referenceInputError = nil
        self.timezones = store.loadTimezones()
    }

    var enabledTimezones: [TimezoneInfo] {
        timezones.filter(\.isEnabled)
    }

    var localTimezoneAbbreviation: String {
        TimeZone.current.abbreviation() ?? "Local"
    }

    var effectiveReferenceDate: Date {
        selectedReferenceDate ?? currentDate
    }

    var hasManualReference: Bool {
        selectedReferenceDate != nil
    }

    var pickerReferenceDate: Date {
        selectedReferenceDate ?? currentDate
    }

    var localTimeString: String {
        Self.localTimeFormatter.string(from: effectiveReferenceDate)
    }

    var localDateString: String {
        Self.localDateFormatter.string(from: effectiveReferenceDate)
    }

    var menuBarTimeString: String {
        Self.menuBarFormatter.string(from: currentDate)
    }

    func toggleTimezone(id: String) {
        guard let index = timezones.firstIndex(where: { $0.id == id }) else {
            return
        }

        timezones[index].isEnabled.toggle()
        store.saveTimezones(timezones)
    }

    func formattedTime(for timezone: TimezoneInfo) -> String {
        guard let timeZone = timezone.timeZone else {
            return "--:--"
        }

        return Self.makeFormatter(format: "HH:mm:ss", timeZone: timeZone).string(from: effectiveReferenceDate)
    }

    func formattedDate(for timezone: TimezoneInfo) -> String {
        guard let timeZone = timezone.timeZone else {
            return "--"
        }

        return Self.makeFormatter(format: "EEE, MMM d", timeZone: timeZone).string(from: effectiveReferenceDate)
    }

    func refreshCurrentDate(_ date: Date = Date()) {
        currentDate = date
    }

    func applyReferenceInput(_ text: String) {
        referenceInputText = text

        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedText.isEmpty == false else {
            clearReferenceDate()
            return
        }

        var calendar = Calendar.current
        calendar.timeZone = .current

        switch referenceDateParser.parse(trimmedText, now: currentDate, timeZone: .current, calendar: calendar) {
        case .success(let result):
            selectedReferenceDate = result.date
            referenceInputError = nil
        case .failure:
            referenceInputError = "Couldn't understand that date"
        }
    }

    func setReferenceDateFromPicker(_ date: Date) {
        selectedReferenceDate = date
        referenceInputText = ""
        referenceInputError = nil
    }

    func setReferenceDateComponent(_ date: Date) {
        var calendar = Calendar.current
        calendar.timeZone = .current

        let baseDate = pickerReferenceDate
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let timeComponents = calendar.dateComponents([.hour, .minute, .second], from: baseDate)

        var mergedComponents = DateComponents()
        mergedComponents.timeZone = .current
        mergedComponents.year = dateComponents.year
        mergedComponents.month = dateComponents.month
        mergedComponents.day = dateComponents.day
        mergedComponents.hour = timeComponents.hour
        mergedComponents.minute = timeComponents.minute
        mergedComponents.second = timeComponents.second

        if let mergedDate = calendar.date(from: mergedComponents) {
            selectedReferenceDate = mergedDate
        }

        referenceInputText = ""
        referenceInputError = nil
    }

    func setReferenceTimeComponent(_ date: Date) {
        var calendar = Calendar.current
        calendar.timeZone = .current

        let baseDate = pickerReferenceDate
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: baseDate)
        let timeComponents = calendar.dateComponents([.hour, .minute, .second], from: date)

        var mergedComponents = DateComponents()
        mergedComponents.timeZone = .current
        mergedComponents.year = dateComponents.year
        mergedComponents.month = dateComponents.month
        mergedComponents.day = dateComponents.day
        mergedComponents.hour = timeComponents.hour
        mergedComponents.minute = timeComponents.minute
        mergedComponents.second = timeComponents.second

        if let mergedDate = calendar.date(from: mergedComponents) {
            selectedReferenceDate = mergedDate
        }

        referenceInputText = ""
        referenceInputError = nil
    }

    func clearReferenceDate() {
        selectedReferenceDate = nil
        referenceInputText = ""
        referenceInputError = nil
    }

    private static let localTimeFormatter = makeFormatter(format: "HH:mm:ss", timeZone: .current)
    private static let localDateFormatter = makeFormatter(format: "EEEE, MMMM d, yyyy", timeZone: .current)
    private static let menuBarFormatter = makeFormatter(format: "HH:mm", timeZone: .current)

    private static func makeFormatter(format: String, timeZone: TimeZone) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.timeZone = timeZone
        return formatter
    }
}
