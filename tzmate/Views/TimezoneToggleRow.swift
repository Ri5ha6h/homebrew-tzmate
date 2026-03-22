import SwiftUI

struct TimezoneToggleRow: View {
    @EnvironmentObject private var timezoneViewModel: TimezoneViewModel

    let timezone: TimezoneInfo

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(timezone.displayName)
                    .font(.system(size: 14, weight: .medium))
                Text(timezone.identifier)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Toggle(
                "",
                isOn: Binding(
                    get: { timezone.isEnabled },
                    set: { _ in timezoneViewModel.toggleTimezone(id: timezone.id) }
                )
            )
            .toggleStyle(.switch)
            .controlSize(.small)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color.primary.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
