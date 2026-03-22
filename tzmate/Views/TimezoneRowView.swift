import SwiftUI

struct TimezoneRowView: View {
    @EnvironmentObject private var timezoneViewModel: TimezoneViewModel

    let timezone: TimezoneInfo

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(timezone.displayName)
                    .font(.system(size: 13, weight: .medium))
                Text(timezoneViewModel.formattedDate(for: timezone))
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text(timezoneViewModel.formattedTime(for: timezone))
                .font(.system(size: 18, weight: .light, design: .monospaced))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.primary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
