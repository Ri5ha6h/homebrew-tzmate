import Foundation

struct ReferenceDateParseResult {
    let date: Date
    let inferredTime: Bool
}

enum ReferenceDateParseError: Error {
    case unrecognized
}

protocol ReferenceDateParsing {
    func parse(_ text: String, now: Date, timeZone: TimeZone, calendar: Calendar) -> Result<ReferenceDateParseResult, ReferenceDateParseError>
}

struct ReferenceDateParser: ReferenceDateParsing {
    private static let englishLocale = Locale(identifier: "en_US_POSIX")
    private static let monthSymbols = [
        "january": 1, "jan": 1,
        "february": 2, "feb": 2,
        "march": 3, "mar": 3,
        "april": 4, "apr": 4,
        "may": 5,
        "june": 6, "jun": 6,
        "july": 7, "jul": 7,
        "august": 8, "aug": 8,
        "september": 9, "sep": 9, "sept": 9,
        "october": 10, "oct": 10,
        "november": 11, "nov": 11,
        "december": 12, "dec": 12
    ]
    private static let weekdaySymbols = [
        "sunday": 1, "sun": 1,
        "monday": 2, "mon": 2,
        "tuesday": 3, "tue": 3, "tues": 3,
        "wednesday": 4, "wed": 4,
        "thursday": 5, "thu": 5, "thurs": 5,
        "friday": 6, "fri": 6,
        "saturday": 7, "sat": 7
    ]
    private static let wordNumbers = [
        "zero": 0,
        "one": 1,
        "two": 2,
        "three": 3,
        "four": 4,
        "five": 5,
        "six": 6,
        "seven": 7,
        "eight": 8,
        "nine": 9,
        "ten": 10,
        "eleven": 11,
        "twelve": 12,
        "thirteen": 13,
        "fourteen": 14,
        "fifteen": 15,
        "sixteen": 16,
        "seventeen": 17,
        "eighteen": 18,
        "nineteen": 19,
        "twenty": 20,
        "thirty": 30,
        "forty": 40,
        "fifty": 50
    ]

    func parse(_ text: String, now: Date, timeZone: TimeZone, calendar: Calendar) -> Result<ReferenceDateParseResult, ReferenceDateParseError> {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else {
            return .failure(.unrecognized)
        }

        var localCalendar = calendar
        localCalendar.timeZone = timeZone
        let normalized = normalize(trimmed)

        if let result = parseStructuredDate(normalized, original: trimmed, now: now, timeZone: timeZone, calendar: localCalendar) {
            return .success(result)
        }

        if let result = parseDetectedDate(trimmed, now: now, timeZone: timeZone, calendar: localCalendar) {
            return .success(result)
        }

        if let result = parseRelativeDate(normalized, now: now, calendar: localCalendar) {
            return .success(result)
        }

        return .failure(.unrecognized)
    }

    private func parseStructuredDate(_ normalized: String, original: String, now: Date, timeZone: TimeZone, calendar: Calendar) -> ReferenceDateParseResult? {
        let structuredFormats: [(String, Bool)] = [
            ("yyyy-MM-dd HH:mm:ss", false),
            ("yyyy-MM-dd HH:mm", false),
            ("yyyy/MM/dd HH:mm:ss", false),
            ("yyyy/MM/dd HH:mm", false),
            ("MMM d yyyy h:mm a", false),
            ("MMM d yyyy h a", false),
            ("MMM d yyyy HH:mm:ss", false),
            ("MMM d yyyy HH:mm", false),
            ("MMMM d yyyy h:mm a", false),
            ("MMMM d yyyy h a", false),
            ("MMMM d yyyy HH:mm:ss", false),
            ("MMMM d yyyy HH:mm", false),
            ("d MMM yyyy HH:mm:ss", false),
            ("d MMM yyyy HH:mm", false),
            ("d MMM yyyy h:mm a", false),
            ("d MMM yyyy h a", false),
            ("d MMMM yyyy HH:mm:ss", false),
            ("d MMMM yyyy HH:mm", false),
            ("d MMMM yyyy h:mm a", false),
            ("d MMMM yyyy h a", false),
            ("yyyy-MM-dd", true),
            ("yyyy/MM/dd", true)
        ]

        for (format, inferredTime) in structuredFormats {
            let formatter = makeFormatter(format: format, timeZone: timeZone)
            if let date = formatter.date(from: original) {
                return ReferenceDateParseResult(date: normalizeTimeIfNeeded(date, inferredTime: inferredTime, calendar: calendar), inferredTime: inferredTime)
            }
        }

        if let result = parseMonthDay(normalized, now: now, calendar: calendar) {
            return result
        }

        return nil
    }

    private func parseDetectedDate(_ text: String, now: Date, timeZone: TimeZone, calendar: Calendar) -> ReferenceDateParseResult? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue) else {
            return nil
        }

        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = detector.firstMatch(in: text, options: [], range: range), match.range == range, let date = match.date else {
            return nil
        }

        let inferredTime = match.timeZone == nil && containsExplicitTime(text) == false
        let localDate = adjust(date: date, to: timeZone, calendar: calendar)
        return ReferenceDateParseResult(
            date: normalizeTimeIfNeeded(localDate, inferredTime: inferredTime, calendar: calendar),
            inferredTime: inferredTime
        )
    }

    private func parseRelativeDate(_ normalized: String, now: Date, calendar: Calendar) -> ReferenceDateParseResult? {
        let startOfToday = calendar.startOfDay(for: now)

        switch normalized {
        case "tomorrow":
            return makeRelativeResult(from: startOfToday, addingDays: 1, calendar: calendar)
        case "yesterday":
            return makeRelativeResult(from: startOfToday, addingDays: -1, calendar: calendar)
        default:
            break
        }

        if let weekday = Self.weekdaySymbols[normalized.replacingOccurrences(of: "next ", with: "")], normalized.hasPrefix("next ") {
            return nextWeekdayResult(weekday: weekday, after: now, calendar: calendar)
        }

        if let match = firstMatch(for: #"^in\s+(.+)\s+days?$"#, in: normalized),
           let dayCount = parseNumber(match[1]) {
            return makeRelativeResult(from: startOfToday, addingDays: dayCount, calendar: calendar)
        }

        if let match = firstMatch(for: #"^(.+)\s+days?\s+ago$"#, in: normalized),
           let dayCount = parseNumber(match[1]) {
            return makeRelativeResult(from: startOfToday, addingDays: -dayCount, calendar: calendar)
        }

        if let match = firstMatch(for: #"^([a-z]+)\s+from\s+(.+)\s+weeks?\s+now$"#, in: normalized),
           let weekday = Self.weekdaySymbols[match[1]],
           let weekCount = parseNumber(match[2]) {
            return weekdayOffsetResult(weekday: weekday, weekOffset: weekCount, after: now, calendar: calendar)
        }

        if let match = firstMatch(for: #"^(.+)\s+weeks?\s+from\s+([a-z]+)$"#, in: normalized),
           let weekCount = parseNumber(match[1]),
           let weekday = Self.weekdaySymbols[match[2]] {
            return weekdayOffsetResult(weekday: weekday, weekOffset: weekCount, after: now, calendar: calendar)
        }

        return nil
    }

    private func parseMonthDay(_ normalized: String, now: Date, calendar: Calendar) -> ReferenceDateParseResult? {
        if let match = firstMatch(for: #"^(?:(sun|sunday|mon|monday|tue|tues|tuesday|wed|wednesday|thu|thurs|thursday|fri|friday|sat|saturday)\s+)?(\d{1,2})$"#, in: normalized),
           let day = Int(match[2]) {
            return upcomingDayNumber(day, now: now, calendar: calendar)
        }

        if let match = firstMatch(for: #"^(?:(sun|sunday|mon|monday|tue|tues|tuesday|wed|wednesday|thu|thurs|thursday|fri|friday|sat|saturday)\s+)?([a-z]+)\s+(\d{1,2})$"#, in: normalized),
           let month = Self.monthSymbols[match[2]],
           let day = Int(match[3]) {
            return upcomingDate(month: month, day: day, now: now, calendar: calendar)
        }

        if let match = firstMatch(for: #"^([a-z]+)\s+(\d{1,2})$"#, in: normalized),
           let month = Self.monthSymbols[match[1]],
           let day = Int(match[2]) {
            return upcomingDate(month: month, day: day, now: now, calendar: calendar)
        }

        return nil
    }

    private func upcomingDate(month: Int, day: Int, now: Date, calendar: Calendar) -> ReferenceDateParseResult? {
        let startOfToday = calendar.startOfDay(for: now)
        let currentYear = calendar.component(.year, from: now)

        for yearOffset in 0...1 {
            var components = DateComponents()
            components.year = currentYear + yearOffset
            components.month = month
            components.day = day
            components.hour = 0
            components.minute = 0
            components.second = 0
            components.timeZone = calendar.timeZone

            guard let candidate = calendar.date(from: components) else {
                continue
            }

            if candidate >= startOfToday || yearOffset == 1 {
                return ReferenceDateParseResult(date: candidate, inferredTime: true)
            }
        }

        return nil
    }

    private func upcomingDayNumber(_ day: Int, now: Date, calendar: Calendar) -> ReferenceDateParseResult? {
        guard (1...31).contains(day) else {
            return nil
        }

        let startOfToday = calendar.startOfDay(for: now)
        let startingMonthDate = calendar.date(from: calendar.dateComponents([.year, .month], from: startOfToday)) ?? startOfToday

        for monthOffset in 0..<24 {
            guard let monthDate = calendar.date(byAdding: .month, value: monthOffset, to: startingMonthDate) else {
                continue
            }

            let components = calendar.dateComponents([.year, .month], from: monthDate)
            guard let year = components.year, let month = components.month else {
                continue
            }

            var candidateComponents = DateComponents()
            candidateComponents.year = year
            candidateComponents.month = month
            candidateComponents.day = day
            candidateComponents.hour = 0
            candidateComponents.minute = 0
            candidateComponents.second = 0
            candidateComponents.timeZone = calendar.timeZone

            guard let candidate = calendar.date(from: candidateComponents) else {
                continue
            }

            if candidate >= startOfToday {
                return ReferenceDateParseResult(date: candidate, inferredTime: true)
            }
        }

        return nil
    }

    private func nextWeekdayResult(weekday: Int, after now: Date, calendar: Calendar) -> ReferenceDateParseResult? {
        var components = DateComponents()
        components.weekday = weekday
        components.hour = 0
        components.minute = 0
        components.second = 0
        components.timeZone = calendar.timeZone

        guard let date = calendar.nextDate(after: now, matching: components, matchingPolicy: .nextTime, direction: .forward) else {
            return nil
        }

        return ReferenceDateParseResult(date: date, inferredTime: true)
    }

    private func weekdayOffsetResult(weekday: Int, weekOffset: Int, after now: Date, calendar: Calendar) -> ReferenceDateParseResult? {
        guard let base = nextWeekdayResult(weekday: weekday, after: now, calendar: calendar)?.date,
              let date = calendar.date(byAdding: .day, value: weekOffset * 7, to: base) else {
            return nil
        }

        return ReferenceDateParseResult(date: date, inferredTime: true)
    }

    private func makeRelativeResult(from base: Date, addingDays dayOffset: Int, calendar: Calendar) -> ReferenceDateParseResult? {
        guard let date = calendar.date(byAdding: .day, value: dayOffset, to: base) else {
            return nil
        }

        return ReferenceDateParseResult(date: date, inferredTime: true)
    }

    private func normalize(_ text: String) -> String {
        text
            .lowercased()
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }

    private func normalizeTimeIfNeeded(_ date: Date, inferredTime: Bool, calendar: Calendar) -> Date {
        guard inferredTime else {
            return date
        }

        return calendar.startOfDay(for: date)
    }

    private func adjust(date: Date, to timeZone: TimeZone, calendar: Calendar) -> Date {
        let seconds = TimeInterval(timeZone.secondsFromGMT(for: date) - calendar.timeZone.secondsFromGMT(for: date))
        return date.addingTimeInterval(seconds)
    }

    private func containsExplicitTime(_ text: String) -> Bool {
        text.range(of: #"\b\d{1,2}:\d{2}(:\d{2})?\b|\b\d{1,2}\s?(am|pm)\b"#, options: .regularExpression) != nil
    }

    private func parseNumber(_ text: String) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let number = Int(trimmed) {
            return number
        }

        let tokens = trimmed
            .replacingOccurrences(of: "-", with: " ")
            .split(whereSeparator: \.isWhitespace)
            .map(String.init)

        guard tokens.isEmpty == false else {
            return nil
        }

        var total = 0
        var current = 0

        for token in tokens {
            if token == "hundred" {
                current = max(current, 1) * 100
                continue
            }

            guard let value = Self.wordNumbers[token] else {
                return nil
            }

            if value >= 20 {
                current += value
            } else {
                current += value
            }
        }

        total += current
        return total == 0 && trimmed != "zero" ? nil : total
    }

    private func makeFormatter(format: String, timeZone: TimeZone) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Self.englishLocale
        formatter.timeZone = timeZone
        formatter.dateFormat = format
        return formatter
    }

    private func firstMatch(for pattern: String, in text: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return nil
        }

        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: nsRange) else {
            return nil
        }

        return (0..<match.numberOfRanges).compactMap { index in
            let range = match.range(at: index)
            guard let swiftRange = Range(range, in: text) else {
                return nil
            }

            return String(text[swiftRange])
        }
    }
}
