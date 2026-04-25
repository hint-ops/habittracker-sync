import SwiftUI
import UserNotifications

/// 通知の一括設定画面. 就寝前リマインダーや朝サマリーなどを設定できる.
struct NotificationSettingsView: View {
    @StateObject private var settings = NotificationSettings.shared
    @State private var permissionGranted: Bool = true
    @State private var bedtimeDate: Date = Date()
    @State private var morningDate: Date = Date()

    var body: some View {
        Form {
            if !permissionGranted {
                Section {
                    Label("通知が許可されていません", systemImage: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Button("設定アプリを開く") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                }
            }

            // MARK: Bedtime
            Section {
                Toggle(isOn: Binding(
                    get: { settings.bedtimeEnabled },
                    set: { newValue in
                        settings.bedtimeEnabled = newValue
                        settings.applyBedtime()
                    })
                ) {
                    Label("就寝前リマインダー", systemImage: "moon.stars.fill")
                }
                if settings.bedtimeEnabled {
                    DatePicker("通知時刻", selection: $bedtimeDate, displayedComponents: .hourAndMinute)
                        .onChange(of: bedtimeDate) { _, newValue in
                            let c = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                            settings.bedtimeHour = c.hour ?? 22
                            settings.bedtimeMinute = c.minute ?? 30
                            settings.applyBedtime()
                        }
                }
            } header: {
                Text("睡眠記録の促し")
            } footer: {
                Text("毎日この時刻に「今日の睡眠記録を残しておきましょう」という通知を表示します。")
            }

            // MARK: Morning summary
            Section {
                Toggle(isOn: Binding(
                    get: { settings.morningEnabled },
                    set: { newValue in
                        settings.morningEnabled = newValue
                        settings.applyMorning()
                    })
                ) {
                    Label("朝のサマリー通知", systemImage: "sun.max.fill")
                }
                if settings.morningEnabled {
                    DatePicker("通知時刻", selection: $morningDate, displayedComponents: .hourAndMinute)
                        .onChange(of: morningDate) { _, newValue in
                            let c = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                            settings.morningHour = c.hour ?? 8
                            settings.morningMinute = c.minute ?? 0
                            settings.applyMorning()
                        }
                }
            } header: {
                Text("今日の予定通知")
            } footer: {
                Text("毎朝この時刻に今日のTODOと習慣を通知します。")
            }

            // MARK: Evening TODO summary
            Section {
                Toggle(isOn: Binding(
                    get: { settings.eveningTodoEnabled },
                    set: { newValue in
                        settings.eveningTodoEnabled = newValue
                        settings.applyEveningTodoSummary()
                    })
                ) {
                    Label("夕方のTODOお節介通知", systemImage: "moon.fill")
                }
            } header: {
                Text("TODOリマインダー")
            } footer: {
                Text("毎晩20:00に未完了TODOの残り件数を通知。期限切れや高優先度があるとさらにうるさくなります。")
            }

            // MARK: info
            Section {
                Label {
                    Text("TODO個別の通知（期限前・当日朝・毎日繰り返し・期限切れ煽り）は各TODOの編集画面から設定できます。")
                        .font(.caption)
                } icon: {
                    Image(systemName: "info.circle").foregroundColor(.turquoise)
                }
                Label {
                    Text("習慣のリマインダーは習慣の編集画面から設定できます。")
                        .font(.caption)
                } icon: {
                    Image(systemName: "info.circle").foregroundColor(.turquoise)
                }
            }
        }
        .navigationTitle("通知設定")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            loadDates()
            checkPermission()
        }
    }

    private func loadDates() {
        bedtimeDate = Calendar.current.date(bySettingHour: settings.bedtimeHour,
                                             minute: settings.bedtimeMinute,
                                             second: 0, of: Date()) ?? Date()
        morningDate = Calendar.current.date(bySettingHour: settings.morningHour,
                                             minute: settings.morningMinute,
                                             second: 0, of: Date()) ?? Date()
    }

    private func checkPermission() {
        UNUserNotificationCenter.current().getNotificationSettings { s in
            DispatchQueue.main.async {
                permissionGranted = s.authorizationStatus == .authorized
                    || s.authorizationStatus == .provisional
                if !permissionGranted {
                    Task {
                        let granted = await NotificationService.shared.requestPermission()
                        permissionGranted = granted
                    }
                }
            }
        }
    }
}
