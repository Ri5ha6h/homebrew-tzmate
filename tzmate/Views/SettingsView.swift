import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var timezoneViewModel: TimezoneViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Enable timezones")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 16)

            Divider()
                .padding(.horizontal, 20)

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(timezoneViewModel.timezones) { timezone in
                        TimezoneToggleRow(timezone: timezone)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }

            Divider()
                .padding(.horizontal, 20)

            HStack {
                Text("\(timezoneViewModel.enabledTimezones.count) timezone(s) enabled")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
        }
        .frame(width: 360, height: 460)
        .background(Color(NSColor.windowBackgroundColor))
    }
}

#Preview {
    SettingsView()
        .environmentObject(TimezoneViewModel())
}
