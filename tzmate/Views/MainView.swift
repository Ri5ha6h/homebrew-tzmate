import SwiftUI

struct MainView: View {
    @EnvironmentObject private var timezoneViewModel: TimezoneViewModel
    @State private var showsSettings = false
    @State private var showsAbout = false

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Check time across timezones")
                    .font(.system(size: 14, weight: .semibold))
                Spacer()
                headerIconButton(systemImage: "info.circle", helpText: "About") {
                    showsAbout = true
                }
                headerIconButton(systemImage: "gearshape", helpText: "Settings") {
                    showsSettings = true
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)

            Divider()
                .padding(.horizontal, 16)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 4) {
                    Text("My Time")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                    Text("(\(timezoneViewModel.localTimezoneAbbreviation))")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary.opacity(0.8))
                    Spacer()
                }

                Text(timezoneViewModel.localTimeString)
                    .font(.system(size: 32, weight: .light, design: .monospaced))

                Text(timezoneViewModel.localDateString)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Reference moment")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        if timezoneViewModel.hasManualReference || timezoneViewModel.referenceInputText.isEmpty == false {
                            Button("Reset") {
                                timezoneViewModel.clearReferenceDate()
                            }
                            .buttonStyle(.link)
                            .font(.system(size: 11))
                        }
                    }

                    HStack(spacing: 8) {
                        TextField("next tuesday, monday from two weeks now", text: referenceInputBinding)
                            .textFieldStyle(.roundedBorder)

                        if timezoneViewModel.referenceInputText.isEmpty == false {
                            Button {
                                timezoneViewModel.clearReferenceDate()
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                            .help("Clear reference moment")
                        }
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        DatePicker(
                            "Date",
                            selection: referenceDateBinding,
                            displayedComponents: [.date]
                        )
                        .datePickerStyle(.compact)

                        DatePicker(
                            "Time",
                            selection: referenceTimeBinding,
                            displayedComponents: [.hourAndMinute]
                        )
                        .datePickerStyle(.compact)
                    }

                    Text("Examples: next tuesday, monday from two weeks now, 2026-03-21 14:30. If no time is provided, 00:00:00 is used.")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)

                    if let error = timezoneViewModel.referenceInputError {
                        Text(error)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.red)
                    }
                }
                .padding(.top, 10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Divider()
                .padding(.horizontal, 16)

            ScrollView {
                VStack(spacing: 8) {
                    ForEach(timezoneViewModel.enabledTimezones) { timezone in
                        TimezoneRowView(timezone: timezone)
                    }

                    if timezoneViewModel.enabledTimezones.isEmpty {
                        Text("No timezones enabled")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                            .padding(.vertical, 24)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .frame(maxHeight: 190)
        }
        .frame(width: 380)
        .background(Color(NSColor.windowBackgroundColor))
        .sheet(isPresented: $showsSettings) {
            SettingsView()
                .environmentObject(timezoneViewModel)
        }
        .alert(AboutContent.title, isPresented: $showsAbout) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(AboutContent.message)
        }
    }

    private var referenceInputBinding: Binding<String> {
        Binding(
            get: { timezoneViewModel.referenceInputText },
            set: { timezoneViewModel.applyReferenceInput($0) }
        )
    }

    private var referenceDateBinding: Binding<Date> {
        Binding(
            get: { timezoneViewModel.pickerReferenceDate },
            set: { timezoneViewModel.setReferenceDateComponent($0) }
        )
    }

    private var referenceTimeBinding: Binding<Date> {
        Binding(
            get: { timezoneViewModel.pickerReferenceDate },
            set: { timezoneViewModel.setReferenceTimeComponent($0) }
        )
    }

    @ViewBuilder
    private func headerIconButton(systemImage: String, helpText: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .medium))
                .frame(width: 28, height: 28)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(helpText)
    }
}

#Preview {
    MainView()
        .environmentObject(TimezoneViewModel())
}
