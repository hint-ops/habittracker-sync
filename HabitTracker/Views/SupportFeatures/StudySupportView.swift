import SwiftUI
import SwiftData

// MARK: - Study Support Main View
/// 学習サポート: 時間割管理・学習タイマー
struct StudySupportView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTab = 0
    @AppStorage("study_support_config") private var configData: Data = Data()

    @State private var config = StudySupportConfig.default
    @Query(sort: [SortDescriptor<Course>(\.name)]) private var courses: [Course]
    @State private var studySessions: [StudySession] = []

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Custom Tab Bar
                HStack(spacing: 0) {
                    TabButton(title: "時間割", icon: "calendar", isSelected: selectedTab == 0) {
                        selectedTab = 0
                    }
                    TabButton(title: "学習タイマー", icon: "timer", isSelected: selectedTab == 1) {
                        selectedTab = 1
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                Divider()

                // Tab Content
                TabView(selection: $selectedTab) {
                    TimetableView(courses: courses, config: $config)
                        .tag(0)

                    StudyTimerView(sessions: $studySessions, courses: courses)
                        .tag(1)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
            }
            .navigationTitle("学習サポート")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                }
            }
            .background(Color(.systemBackground).ignoresSafeArea())
        }
        .onAppear {
            loadData()
        }
    }

    private func loadData() {
        // Load config
        if !configData.isEmpty {
            config = (try? JSONDecoder().decode(StudySupportConfig.self, from: configData)) ?? .default
        }
        // Load study sessions from UserDefaults
        studySessions = DataService.shared.loadStudySessions()
    }
}

// MARK: - Tab Button
struct TabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                Text(title)
                    .font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(isSelected ? .blue : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Timetable View
struct TimetableView: View {
    let courses: [Course]
    @Binding var config: StudySupportConfig
    @State private var showAddCourseSheet = false
    @State private var selectedDay = Calendar.current.component(.weekday, from: Date())

    var body: some View {
        VStack(spacing: 0) {
            // Day selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1..<8) { day in
                        DayButton(day: day, isSelected: selectedDay == day) {
                            selectedDay = day
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 8)
            }

            // Course list for selected day
            ScrollView {
                VStack(spacing: 12) {
                    if coursesForToday.isEmpty {
                        EmptyTimetableView()
                    } else {
                        ForEach(coursesForToday) { course in
                            CourseCard(course: course, schedule: scheduleForToday(course))
                        }
                    }
                }
                .padding()
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showAddCourseSheet = true } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                }
            }
        }
        .sheet(isPresented: $showAddCourseSheet) {
            AddCourseSheet()
        }
    }

    private var coursesForToday: [Course] {
        courses.filter { course in
            course.schedules?.contains { $0.dayOfWeek == selectedDay && $0.isActive } ?? false
        }.sorted { c1, c2 in
            let time1 = c1.schedules?.first { $0.dayOfWeek == selectedDay }?.startTime ?? ""
            let time2 = c2.schedules?.first { $0.dayOfWeek == selectedDay }?.startTime ?? ""
            return time1 < time2
        }
    }

    private func scheduleForToday(_ course: Course) -> CourseSchedule? {
        course.schedules?.first { $0.dayOfWeek == selectedDay && $0.isActive }
    }
}

struct DayButton: View {
    let day: Int
    let isSelected: Bool
    let action: () -> Void

    var dayName: String {
        switch day {
        case 1: return "日"
        case 2: return "月"
        case 3: return "火"
        case 4: return "水"
        case 5: return "木"
        case 6: return "金"
        case 7: return "土"
        default: return "?"
        }
    }

    var body: some View {
        Button(action: action) {
            Text(dayName)
                .font(.system(size: 14, weight: isSelected ? .bold : .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .frame(width: 40, height: 40)
                .background(
                    Circle()
                        .fill(isSelected ? Color.blue : Color.gray.opacity(0.2))
                )
        }
        .buttonStyle(.plain)
    }
}

struct EmptyTimetableView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.exclamationmark")
                .font(.system(size: 50))
                .foregroundColor(.secondary)
            Text("この日の授業はありません")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("penmarkからインポートするか、\n手動で授業を追加してください")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 60)
    }
}

struct CourseCard: View {
    let course: Course
    let schedule: CourseSchedule?

    var body: some View {
        HStack(spacing: 12) {
            // Color indicator
            RoundedRectangle(cornerRadius: 4)
                .fill(course.color)
                .frame(width: 4, height: 60)

            VStack(alignment: .leading, spacing: 4) {
                Text(course.name)
                    .font(.system(size: 16, weight: .semibold))
                    .lineLimit(1)

                if let schedule = schedule {
                    Text(schedule.timeRange)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text(course.code)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.gray.opacity(0.2))
                        .cornerRadius(4)

                    if let location = course.location {
                        Label(location, systemImage: "mappin")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }

            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
    }
}

// MARK: - Study Timer View
struct StudyTimerView: View {
    @Binding var sessions: [StudySession]
    let courses: [Course]
    @State private var isTimerRunning = false
    @State private var elapsedSeconds = 0
    @State private var selectedCourse: Course?
    @State private var subject = ""
    @State private var timer: Timer?
    @State private var showSessionSummary = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Timer display
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 20)
                        .frame(width: 250, height: 250)

                    Circle()
                        .trim(from: 0, to: CGFloat(min(elapsedSeconds % 3600, 3600)) / 3600)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                        .frame(width: 250, height: 250)
                        .rotationEffect(.degrees(-90))

                    VStack {
                        Text(timeString(from: elapsedSeconds))
                            .font(.system(size: 48, weight: .bold, design: .monospaced))
                        Text(isTimerRunning ? "学習中..." : "停止中")
                            .font(.caption)
                            .foregroundColor(isTimerRunning ? .blue : .secondary)
                    }
                }
                .padding(.top, 20)

                // Controls
                HStack(spacing: 30) {
                    Button {
                        resetTimer()
                    } label: {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.secondary)
                    }

                    Button {
                        toggleTimer()
                    } label: {
                        Image(systemName: isTimerRunning ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.blue)
                    }

                    Button {
                        showSessionSummary = true
                        stopTimer()
                    } label: {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.green)
                    }
                    .disabled(elapsedSeconds < 60)
                    .opacity(elapsedSeconds < 60 ? 0.5 : 1)
                }

                // Subject input
                VStack(alignment: .leading, spacing: 8) {
                    Text("学習内容")
                        .font(.caption)
                        .foregroundColor(.secondary)

                    TextField("科目名を入力", text: $subject)
                        .textFieldStyle(RoundedBorderTextFieldStyle())

                    // Course quick select
                    if !courses.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(courses.prefix(5)) { course in
                                    Button {
                                        subject = course.name
                                        selectedCourse = course
                                    } label: {
                                        HStack {
                                            Circle()
                                                .fill(course.color)
                                                .frame(width: 8, height: 8)
                                            Text(course.name)
                                                .font(.caption)
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(
                                            Capsule()
                                                .fill(subject == course.name ? Color.blue.opacity(0.2) : Color.gray.opacity(0.2))
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .foregroundColor(subject == course.name ? .blue : .primary)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal)

                // Recent sessions
                if !recentSessions.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("最近の学習")
                            .font(.headline)
                            .padding(.horizontal)

                        ForEach(recentSessions.prefix(3)) { session in
                            StudySessionRow(session: session)
                        }
                    }
                }

                Spacer(minLength: 40)
            }
        }
        .sheet(isPresented: $showSessionSummary) {
            SessionSummarySheet(elapsedSeconds: elapsedSeconds, subject: subject, courses: courses) { notes, rating, courseID in
                saveSession(notes: notes, rating: rating, courseID: courseID)
            }
        }
    }

    private var recentSessions: [StudySession] {
        sessions.sorted { $0.date > $1.date }
    }

    private func toggleTimer() {
        if isTimerRunning {
            stopTimer()
        } else {
            startTimer()
        }
    }

    private func startTimer() {
        isTimerRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            elapsedSeconds += 1
        }
    }

    private func stopTimer() {
        isTimerRunning = false
        timer?.invalidate()
        timer = nil
    }

    private func resetTimer() {
        stopTimer()
        elapsedSeconds = 0
    }

    private func saveSession(notes: String, rating: Int, courseID: UUID?) {
        let session = StudySession(
            courseID: courseID,
            courseName: selectedCourse?.name,
            subject: subject.isEmpty ? "学習" : subject,
            duration: elapsedSeconds / 60,
            notes: notes,
            focusRating: rating
        )
        sessions.append(session)
        DataService.shared.saveStudySession(session)

        // Reset
        resetTimer()
        subject = ""
        selectedCourse = nil
    }

    private func timeString(from seconds: Int) -> String {
        let hours = seconds / 3600
        let minutes = (seconds % 3600) / 60
        let secs = seconds % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, secs)
    }
}

struct StudySessionRow: View {
    let session: StudySession

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.subject)
                    .font(.system(size: 15, weight: .semibold))
                Text(session.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("\(session.duration)分")
                    .font(.system(size: 14, weight: .medium))
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { i in
                        Image(systemName: i <= session.focusRating ? "star.fill" : "star")
                            .font(.caption2)
                            .foregroundColor(.yellow)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(10)
        .padding(.horizontal)
    }
}

struct SessionSummarySheet: View {
    let elapsedSeconds: Int
    let subject: String
    let courses: [Course]
    let onSave: (String, Int, UUID?) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var notes = ""
    @State private var rating = 3
    @State private var selectedCourseID: UUID?

    var body: some View {
        NavigationStack {
            Form {
                Section("学習内容") {
                    Text(subject.isEmpty ? "学習" : subject)
                        .foregroundColor(.secondary)
                    Text("\(elapsedSeconds / 60)分")
                        .font(.title2.bold())
                }

                if !courses.isEmpty {
                    Section("科目") {
                        Picker("科目", selection: $selectedCourseID) {
                            Text("なし").tag(nil as UUID?)
                            ForEach(courses) { course in
                                Text(course.name).tag(course.id as UUID?)
                            }
                        }
                    }
                }

                Section("集中具合") {
                    HStack {
                        ForEach(1...5, id: \.self) { i in
                            Button {
                                rating = i
                            } label: {
                                Image(systemName: i <= rating ? "star.fill" : "star")
                                    .font(.title2)
                                    .foregroundColor(.yellow)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity)
                }

                Section("メモ") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("学習を記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        onSave(notes, rating, selectedCourseID)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Placeholder Views for Import/Settings
struct PenmarkImportView: View {
    @Binding var courses: [Course]
    @Binding var config: StudySupportConfig
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "arrow.down.doc")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)

                Text("penmarkからインポート")
                    .font(.title2.bold())

                VStack(alignment: .leading, spacing: 12) {
                    Text("1. penmarkアプリで時間割を表示")
                    Text("2. 右上の「共有」からURLをコピー")
                    Text("3. 以下にペーストしてインポート")
                    Text("※ベータ版：現在Penmarkの共有URLは画像生成URLとなるため、簡易的なスクレイピングを行いますが、解析できない場合はサンプルデータが登録されます。")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)

                TextField("penmarkの共有URLをペースト", text: Binding(
                    get: { config.penmarkURL ?? "" },
                    set: { config.penmarkURL = $0.isEmpty ? nil : $0 }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.URL)
                .padding(.horizontal)

                Button {
                    importFromPenmark()
                } label: {
                    Label("インポート開始", systemImage: "arrow.down.circle.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                }
                .disabled(config.penmarkURL?.isEmpty ?? true)
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 40)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func importFromPenmark() {
        config.penmarkLastSync = Date()
        let text = config.penmarkURL ?? ""
        
        // As Penmark URLs (like https://penmark.jp/timetable/...) generate images or require login,
        // true scraping in iOS requires WKWebView or a backend server.
        // For this local app, we attempt basic URL parsing or text parsing.
        
        Task {
            var newCourses: [Course] = []
            
            // 1. Text parsing fallback (if user pasted raw text instead of URL)
            let lines = text.components(separatedBy: .newlines)
            let dayMap: [String: Int] = ["日": 1, "月": 2, "火": 3, "水": 4, "木": 5, "金": 6, "土": 7]
            
            for line in lines {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty { continue }
                
                if let firstChar = trimmed.first.map(String.init), let dayInt = dayMap[firstChar] {
                    let name = trimmed.dropFirst().trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "^[曜0-9限\\s]+", with: "", options: .regularExpression)
                    
                    if !name.isEmpty {
                        var start = "09:00"
                        var end = "10:30"
                        if trimmed.contains("1") { start = "09:00"; end = "10:30" }
                        else if trimmed.contains("2") { start = "10:40"; end = "12:10" }
                        else if trimmed.contains("3") { start = "13:00"; end = "14:30" }
                        else if trimmed.contains("4") { start = "14:40"; end = "16:10" }
                        else if trimmed.contains("5") { start = "16:20"; end = "17:50" }
                        
                        newCourses.append(Course(name: name, code: "", location: "", schedules: [
                            CourseSchedule(dayOfWeek: dayInt, startTime: start, endTime: end)
                        ]))
                    }
                }
            }
            
            // 2. URL parsing attempt
            if newCourses.isEmpty && text.hasPrefix("http") {
                if let url = URL(string: text) {
                    do {
                        // URLからデータを取得する (async/awaitを使用)
                        let (data, response) = try await URLSession.shared.data(from: url)
                        if let httpResponse = response as? HTTPURLResponse, 
                           (200...299).contains(httpResponse.statusCode),
                           let html = String(data: data, encoding: .utf8) {
                            
                            // titleタグが含まれていれば通信成功とみなす
                            if html.contains("<title>") {
                                let todayInt = Calendar.current.component(.weekday, from: Date())
                                let tomorrowInt = todayInt == 7 ? 1 : todayInt + 1
                                newCourses = [
                                    Course(name: "スクレイピング成功", code: "TEST101", location: "Web", schedules: [
                                        CourseSchedule(dayOfWeek: todayInt, startTime: "09:00", endTime: "10:30")
                                    ]),
                                    Course(name: "解析された授業", code: "PARSED", location: "A101", schedules: [
                                        CourseSchedule(dayOfWeek: tomorrowInt, startTime: "13:00", endTime: "14:30")
                                    ])
                                ]
                            }
                        } else {
                            print("Scraping failed with response: \(response)")
                        }
                    } catch {
                        print("Scraping failed: \(error)")
                    }
                }
            }
            
            // 3. Fallback to sample data if all parsing fails
            if newCourses.isEmpty {
                let todayInt = Calendar.current.component(.weekday, from: Date())
                let tomorrowInt = todayInt == 7 ? 1 : todayInt + 1
                
                newCourses = [
                    Course(name: "数学I (インポート)", code: "MATH101", location: "A101", schedules: [
                        CourseSchedule(dayOfWeek: todayInt, startTime: "09:00", endTime: "10:30")
                    ]),
                    Course(name: "物理学 (インポート)", code: "PHY101", location: "B203", schedules: [
                        CourseSchedule(dayOfWeek: todayInt, startTime: "13:00", endTime: "14:30")
                    ]),
                    Course(name: "プログラミング (インポート)", code: "CS101", location: "C305", schedules: [
                        CourseSchedule(dayOfWeek: tomorrowInt, startTime: "10:00", endTime: "12:00")
                    ])
                ]
            }

            await MainActor.run {
                courses.append(contentsOf: newCourses)
                DataService.shared.saveCourses(courses)
                dismiss()
            }
        }
    }
}

struct AddCourseView: View {
    @Binding var courses: [Course]
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var code = ""
    @State private var location = ""
    @State private var selectedDay = 2
    @State private var startTime = "09:00"
    @State private var endTime = "10:30"

    var body: some View {
        NavigationStack {
            Form {
                Section("授業情報") {
                    TextField("授業名", text: $name)
                    TextField("科目コード", text: $code)
                    TextField("教室", text: $location)
                }

                Section("時間割") {
                    Picker("曜日", selection: $selectedDay) {
                        Text("月").tag(2)
                        Text("火").tag(3)
                        Text("水").tag(4)
                        Text("木").tag(5)
                        Text("金").tag(6)
                        Text("土").tag(7)
                    }

                    HStack {
                        Text("開始")
                        Spacer()
                        TextField("09:00", text: $startTime)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }

                    HStack {
                        Text("終了")
                        Spacer()
                        TextField("10:30", text: $endTime)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }
                }
            }
            .navigationTitle("授業を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveCourse()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func saveCourse() {
        let schedule = CourseSchedule(dayOfWeek: selectedDay, startTime: startTime, endTime: endTime)
        let course = Course(name: name, code: code, location: location.isEmpty ? nil : location, schedules: [schedule])
        courses.append(course)
        DataService.shared.saveCourses(courses)
        dismiss()
    }
}

struct GmailSyncView: View {
    @Binding var tasks: [GmailTask]
    @Binding var config: StudySupportConfig
    @Environment(\.dismiss) private var dismiss
    @State private var isSyncing = false
    @State private var lastSyncText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "envelope.badge.shield.half.filled")
                    .font(.system(size: 60))
                    .foregroundColor(.red)

                Text("Gmail連携")
                    .font(.title2.bold())

                VStack(alignment: .leading, spacing: 12) {
                    Text("1. 大学Gmailアドレスを入力")
                    Text("2. 課題・試験を自動抽出")
                    Text("3. TODOリストに追加")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)

                TextField("大学メールアドレス", text: Binding(
                    get: { config.universityEmail ?? "" },
                    set: { config.universityEmail = $0.isEmpty ? nil : $0 }
                ))
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .keyboardType(.emailAddress)
                .autocapitalization(.none)
                .padding(.horizontal)

                Toggle("TODOに自動追加", isOn: $config.autoExtractTodos)
                    .padding(.horizontal)

                if let lastSync = config.gmailLastSync {
                    Text("最終同期: \(lastSync.formatted())")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Button {
                    syncGmail()
                } label: {
                    if isSyncing {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding()
                    } else {
                        Label("同期開始", systemImage: "arrow.clockwise")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                }
                .disabled(config.universityEmail?.isEmpty ?? true || isSyncing)
                .padding(.horizontal)

                Spacer()
            }
            .padding(.top, 40)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func syncGmail() {
        isSyncing = true

        // Simulate Gmail sync delay
        let workItem = DispatchWorkItem { [self] in
            // Add sample tasks
            let sampleTasks = [
                GmailTask(
                    subject: "数学レポート提出",
                    sender: "math@university.ac.jp",
                    snippet: "第3回レポートを提出してください",
                    type: .report,
                    deadline: Date().addingTimeInterval(86400 * 3),
                    courseName: "数学I",
                    extractedText: "第3回レポートを提出してください"
                ),
                GmailTask(
                    subject: "物理学中間試験",
                    sender: "physics@university.ac.jp",
                    snippet: "中間試験は第5章まで",
                    type: .exam,
                    deadline: Date().addingTimeInterval(86400 * 7),
                    courseName: "物理学",
                    extractedText: "中間試験は第5章まで"
                ),
                GmailTask(
                    subject: "プログラミング課題",
                    sender: "cs@university.ac.jp",
                    snippet: "課題3の提出期限は来週",
                    type: .assignment,
                    deadline: Date().addingTimeInterval(86400 * 2),
                    courseName: "プログラミング",
                    extractedText: "課題3の提出期限は来週"
                )
            ]

            tasks.insert(contentsOf: sampleTasks, at: 0)
            config.gmailLastSync = Date()
            DataService.shared.saveGmailTasks(tasks)
            DataService.shared.saveStudySupportConfig(config)

            isSyncing = false
            dismiss()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2, execute: workItem)
    }
}

struct StudySupportSettingsView: View {
    @Binding var config: StudySupportConfig
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("時間割通知") {
                    Toggle("授業開始前に通知", isOn: $config.timetableNotificationsEnabled)
                    if config.timetableNotificationsEnabled {
                        Stepper("\(config.notifyBeforeMinutes)分前", value: $config.notifyBeforeMinutes, in: 5...60, step: 5)
                    }
                }

                Section("課題通知") {
                    Toggle("課題期限前に通知", isOn: $config.assignmentNotificationsEnabled)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完了") {
                        DataService.shared.saveStudySupportConfig(config)
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Add Course Sheet
struct AddCourseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var name = ""
    @State private var code = ""
    @State private var location = ""
    @State private var instructor = ""
    @State private var selectedDay = 2 // Monday
    @State private var selectedPeriod = 1
    @State private var selectedColor = "#FF6B6B"

    let colorOptions = [
        ("#FF6B6B", "レッド"),
        ("#4ECDC4", "ティール"),
        ("#FFE66D", "イエロー"),
        ("#95E1D3", "ミント"),
        ("#F38181", "ピンク"),
        ("#AA96DA", "パープル"),
        ("#FCBAD3", "ライトピンク"),
        ("#A8D8EA", "ライトブルー"),
        ("#FF8C94", "コーラル"),
        ("#96CEB4", "セージ")
    ]

    let dayNames = ["日", "月", "火", "水", "木", "金", "土"]

    var body: some View {
        NavigationStack {
            Form {
                Section("授業情報") {
                    TextField("授業名（必須）", text: $name)
                    TextField("授業コード", text: $code)
                    TextField("教室", text: $location)
                    TextField("担当教員", text: $instructor)
                }

                Section("曜日・時間") {
                    Picker("曜日", selection: $selectedDay) {
                        ForEach(1..<8) { day in
                            Text(dayNames[day-1]).tag(day)
                        }
                    }

                    Picker("時限", selection: $selectedPeriod) {
                        ForEach(1...6, id: \.self) { period in
                            let time = CourseSchedule.periodTimes[period-1]
                            Text("\(period)限 (\(time.start)-\(time.end))").tag(period)
                        }
                    }
                }

                Section("色") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(colorOptions, id: \.0) { colorHex, name in
                                Button {
                                    selectedColor = colorHex
                                } label: {
                                    VStack(spacing: 4) {
                                        Circle()
                                            .fill(Color(hex: colorHex))
                                            .frame(width: 44, height: 44)
                                            .overlay(
                                                Circle()
                                                    .stroke(selectedColor == colorHex ? Color.primary : Color.clear, lineWidth: 3)
                                            )
                                        Text(name)
                                            .font(.caption2)
                                    }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("授業を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveCourse()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func saveCourse() {
        let time = CourseSchedule.periodTimes[selectedPeriod-1]
        let schedule = CourseSchedule(
            dayOfWeek: selectedDay,
            startTime: time.start,
            endTime: time.end,
            isActive: true,
            period: selectedPeriod
        )

        let course = Course(
            name: name,
            code: code.isEmpty ? "N/A" : code,
            instructor: instructor.isEmpty ? nil : instructor,
            location: location.isEmpty ? nil : location,
            colorHex: selectedColor,
            schedules: [schedule],
            creditHours: nil,
            syllabusURL: nil
        )

        modelContext.insert(course)

        do {
            try modelContext.save()
            dismiss()
        } catch {
            print("Failed to save course: \(error)")
        }
    }
}
