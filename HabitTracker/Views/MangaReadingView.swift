import SwiftUI
import SwiftData

struct MangaReadingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \MangaReadingPlan.createdAt, order: .reverse) private var plans: [MangaReadingPlan]
    @Query(sort: \MangaReadingLog.date, order: .reverse) private var logs: [MangaReadingLog]

    @State private var selectedPlan: MangaReadingPlan? = nil
    @State private var showCreateSheet = false
    @State private var showEditSheet = false
    @State private var showTemplateSheet = false
    @State private var showLogSheet = false
    @State private var volumeToEdit: MangaVolume? = nil
    @State private var episodeEditingVolume: MangaVolume? = nil

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    if let plan = selectedPlan ?? plans.first {
                        planDashboard(plan: plan)
                    } else {
                        emptyState
                    }
                }
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("漫画読破計画")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Button {
                            showCreateSheet = true
                        } label: {
                            Label("新しい計画", systemImage: "plus")
                        }
                        Button {
                            showTemplateSheet = true
                        } label: {
                            Label("テンプレートから作成", systemImage: "sparkles.rectangle.stack")
                        }
                        if let plan = selectedPlan ?? plans.first {
                            Button {
                                showEditSheet = true
                            } label: {
                                Label("計画を編集", systemImage: "pencil")
                            }
                            Button {
                                showLogSheet = true
                            } label: {
                                Label("読書記録", systemImage: "book.fill")
                            }
                        }
                        if plans.count > 1 {
                            Section("計画を切り替え") {
                                ForEach(plans) { plan in
                                    Button(plan.name) {
                                        selectedPlan = plan
                                    }
                                }
                            }
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                MangaPlanEditorView(plan: nil)
            }
            .sheet(isPresented: $showEditSheet) {
                if let plan = selectedPlan ?? plans.first {
                    MangaPlanEditorView(plan: plan)
                }
            }
            .sheet(isPresented: $showTemplateSheet) {
                MangaTemplateSheet(selectedPlan: $selectedPlan)
            }
            .sheet(isPresented: $showLogSheet) {
                if let plan = selectedPlan ?? plans.first {
                    MangaReadingLogSheet(plan: plan)
                }
            }
            .sheet(item: $episodeEditingVolume) { volume in
                MangaEpisodeEditorView(volume: volume)
            }
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "book.closed.fill")
                .font(.system(size: 70))
                .foregroundStyle(.secondary)
            Text("漫画読破計画を始めよう")
                .font(.title2.bold())
            Text("テンプレートからデスノートや\nワンピースの計画を立てられます")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button {
                showTemplateSheet = true
            } label: {
                Text("テンプレートを見る")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.indigo)
                    .clipShape(Capsule())
            }
            Spacer()
        }
        .padding()
    }

    // MARK: - Dashboard
    private func planDashboard(plan: MangaReadingPlan) -> some View {
        VStack(spacing: 20) {
            planHeader(plan: plan)
            progressCard(plan: plan)
            bigReadFlagCard(plan: plan)
            nextVolumeCard(plan: plan)
            volumesSection(plan: plan)
            recentLogsSection(plan: plan)
        }
    }

    private func planHeader(plan: MangaReadingPlan) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(plan.name)
                    .font(.system(size: 22, weight: .bold))
                Spacer()
                if plan.isActive {
                    Label("進行中", systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                }
            }
            if let author = plan.author {
                Text(author)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 12) {
                Label("1日\(plan.dailyTargetVolumes)巻", systemImage: "speedometer")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let days = plan.estimatedDaysRemaining {
                    Label("残り約\(days)日", systemImage: "calendar")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func progressCard(plan: MangaReadingPlan) -> some View {
        let volumeProgress = plan.progressPercent
        let volumeCompleted = plan.completedVolumesCount
        let volumeTotal = plan.totalVolumesCount
        let hasEpisodes = plan.totalEpisodesCount > 0
        let episodeProgress = plan.episodeProgressPercent
        let episodeCompleted = plan.completedEpisodesCount
        let episodeTotal = plan.totalEpisodesCount

        return VStack(spacing: 12) {
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text("\(volumeCompleted)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(.indigo)
                Text("/ \(volumeTotal) 巻")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(volumeProgress * 100))%")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.indigo)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(.systemFill))
                        .frame(height: 12)
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [.indigo, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * CGFloat(volumeProgress), height: 12)
                }
            }
            .frame(height: 12)

            if hasEpisodes {
                HStack(alignment: .lastTextBaseline, spacing: 4) {
                    Text("\(episodeCompleted)")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(.purple)
                    Text("/ \(episodeTotal) 話")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(episodeProgress * 100))%")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.purple)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color(.systemFill))
                            .frame(height: 6)
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.purple.opacity(0.8))
                            .frame(width: geo.size.width * CGFloat(episodeProgress), height: 6)
                    }
                }
                .frame(height: 6)
            }

            if plan.isCompleted {
                Label("読破完了！", systemImage: "party.popper.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.green)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func bigReadFlagCard(plan: MangaReadingPlan) -> some View {
        if let next = plan.nextVolumeToRead {
            let hasEpisodes = next.totalEpisodes > 0
            let nextEpisode = hasEpisodes ? min(next.completedEpisodes + 1, next.totalEpisodes) : nil
            VStack(spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("今読んでいる")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(.secondary)
                        Text("第\(next.volumeNumber)巻")
                            .font(.system(size: 26, weight: .bold, design: .rounded))
                        if let ep = nextEpisode, let title = next.title {
                            Text("\(title)  第\(ep)話")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.indigo)
                        } else if let title = next.title {
                            Text(title)
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.indigo)
                        } else if let ep = nextEpisode {
                            Text("第\(ep)話")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.indigo)
                        }
                    }
                    Spacer()
                    if hasEpisodes {
                        ZStack {
                            Circle()
                                .fill(Color.indigo.opacity(0.1))
                                .frame(width: 56, height: 56)
                            Text("\(nextEpisode ?? 0)")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .foregroundStyle(.indigo)
                        }
                    }
                }

                HStack(spacing: 12) {
                    if hasEpisodes {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                next.completedEpisodes += 1
                                if next.completedEpisodes >= next.totalEpisodes {
                                    next.isCompleted = true
                                    next.completedDate = Date()
                                }
                                try? modelContext.save()
                            }
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "flag.fill")
                                Text("この話を読破！")
                                    .font(.system(size: 15, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                LinearGradient(
                                    colors: [.indigo, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(Capsule())
                            .shadow(color: .indigo.opacity(0.3), radius: 8, x: 0, y: 4)
                        }
                        .disabled(next.completedEpisodes >= next.totalEpisodes && next.totalEpisodes > 0)
                        .buttonStyle(.plain)
                    }

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            if !next.isCompleted {
                                next.isCompleted = true
                                next.completedDate = Date()
                                if hasEpisodes {
                                    next.completedEpisodes = next.totalEpisodes
                                }
                                try? modelContext.save()
                            }
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: next.isCompleted ? "checkmark.seal.fill" : "book.closed.fill")
                            Text(next.isCompleted ? "読破済み" : "この巻を読破！")
                                .font(.system(size: 15, weight: .bold))
                        }
                        .foregroundStyle(next.isCompleted ? .green : .white)
                        .frame(maxWidth: hasEpisodes ? nil : .infinity)
                        .padding(.horizontal, hasEpisodes ? 20 : 0)
                        .padding(.vertical, 14)
                        .background(
                            next.isCompleted
                            ? AnyShapeStyle(Color.green.opacity(0.15))
                            : AnyShapeStyle(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                        )
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(next.isCompleted ? Color.green : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.indigo.opacity(0.3), .purple.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .padding(.horizontal, 16)
        }
    }

    @ViewBuilder
    private func nextVolumeCard(plan: MangaReadingPlan) -> some View {
        if let next = plan.nextVolumeToRead {
            let hasEpisodes = next.totalEpisodes > 0
            let nextEpisodeStr = hasEpisodes ? "・第\(min(next.completedEpisodes + 1, next.totalEpisodes))話〜" : ""
            VStack(alignment: .leading, spacing: 8) {
                Text("次に読む")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("第\(next.volumeNumber)巻\(nextEpisodeStr)")
                            .font(.headline)
                        if let title = next.title {
                            Text(title)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Button {
                        toggleVolume(next)
                    } label: {
                        Image(systemName: next.isCompleted ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 28))
                            .foregroundStyle(next.isCompleted ? .green : .indigo)
                    }
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.indigo.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.indigo.opacity(0.2), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 16)
        }
    }

    private func volumesSection(plan: MangaReadingPlan) -> some View {
        let volumes = plan.volumes.sorted { $0.order < $1.order }
        return VStack(alignment: .leading, spacing: 12) {
            Text("巻一覧")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60, maximum: 80), spacing: 10)], spacing: 10) {
                ForEach(volumes) { volume in
                    volumeCell(volume)
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func volumeCell(_ volume: MangaVolume) -> some View {
        Button {
            toggleVolume(volume)
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(volume.isCompleted ? Color.green.opacity(0.15) : Color(.secondarySystemGroupedBackground))
                        .frame(height: 70)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(
                                    volume.isCompleted ? Color.green.opacity(0.4) : Color.indigo.opacity(0.15),
                                    lineWidth: volume.isCompleted ? 2 : 1
                                )
                        )
                    VStack(spacing: 2) {
                        Text("\(volume.volumeNumber)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(volume.isCompleted ? .green : .primary)
                        if volume.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundStyle(.green)
                        }
                    }
                }
                if let title = volume.title {
                    Text(title)
                        .font(.system(size: 9))
                        .lineLimit(1)
                        .foregroundStyle(volume.isCompleted ? .green : .secondary)
                }
                if volume.totalEpisodes > 0 {
                    HStack(spacing: 2) {
                        Text("\(volume.completedEpisodes)/\(volume.totalEpisodes)話")
                            .font(.system(size: 8, weight: .medium))
                            .foregroundStyle(volume.episodeProgressPercent >= 1 ? .green : .purple)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule()
                                    .fill(Color(.systemFill))
                                    .frame(height: 3)
                                Capsule()
                                    .fill(.purple.opacity(0.7))
                                    .frame(width: geo.size.width * CGFloat(volume.episodeProgressPercent), height: 3)
                            }
                        }
                        .frame(width: 40, height: 3)
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .contextMenu {
            if volume.totalEpisodes > 0 {
                Button {
                    episodeEditingVolume = volume
                } label: {
                    Label("話数を編集", systemImage: "pencil")
                }
            }
            Button {
                toggleVolume(volume)
            } label: {
                Label(volume.isCompleted ? "未読に戻す" : "読破", systemImage: volume.isCompleted ? "arrow.uturn.backward" : "checkmark")
            }
        }
    }

    @ViewBuilder
    private func recentLogsSection(plan: MangaReadingPlan) -> some View {
        let planLogs = logs.filter { $0.plan?.id == plan.id }.prefix(5)
        if !planLogs.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("最近の記録")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 16)
                VStack(spacing: 8) {
                    ForEach(Array(planLogs)) { log in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(log.date, style: .date)
                                    .font(.subheadline.weight(.semibold))
                                Text("\(log.volumeNumbers.sorted().map(String.init).joined(separator: ", "))巻")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if log.durationMinutes > 0 {
                                Text("\(log.durationMinutes)分")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(.secondarySystemGroupedBackground))
                )
                .padding(.horizontal, 16)
            }
        }
    }

    private func toggleVolume(_ volume: MangaVolume) {
        withAnimation {
            volume.isCompleted.toggle()
            volume.completedDate = volume.isCompleted ? Date() : nil
            try? modelContext.save()
        }
    }
}

// MARK: - Helper to return AnyView
private extension View {
    func eraseToAnyView() -> AnyView { AnyView(self) }
}

// MARK: - Template Sheet
struct MangaTemplateSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedPlan: MangaReadingPlan?

    var body: some View {
        NavigationStack {
            List {
                ForEach(MangaTemplateLibrary.all) { template in
                    Button {
                        createPlan(from: template)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(template.name)
                                    .font(.headline)
                                Text(template.author)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                Text("\(template.volumes.count)巻・1日\(template.estimatedDailyVolumes)巻想定")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                                .foregroundStyle(.indigo)
                        }
                    }
                }
            }
            .navigationTitle("テンプレート")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("閉じる") { dismiss() }
                }
            }
        }
    }

    private func createPlan(from template: MangaTemplate) {
        let plan = MangaReadingPlan(
            name: template.name,
            author: template.author,
            dailyTargetVolumes: template.estimatedDailyVolumes
        )
        modelContext.insert(plan)
        for (index, vol) in template.volumes.enumerated() {
            let volume = MangaVolume(
                volumeNumber: vol.number,
                title: vol.1,
                order: index,
                totalEpisodes: vol.2
            )
            volume.plan = plan
            modelContext.insert(volume)
        }
        try? modelContext.save()
        selectedPlan = plan
        dismiss()
    }
}

// MARK: - Plan Editor
struct MangaPlanEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let plan: MangaReadingPlan?

    @State private var name: String = ""
    @State private var author: String = ""
    @State private var dailyTarget: Int = 1
    @State private var volumeCount: Int = 10

    init(plan: MangaReadingPlan?) {
        self.plan = plan
        if let plan = plan {
            _name = State(initialValue: plan.name)
            _author = State(initialValue: plan.author ?? "")
            _dailyTarget = State(initialValue: plan.dailyTargetVolumes)
            _volumeCount = State(initialValue: plan.volumes.count)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("作品情報") {
                    TextField("作品名", text: $name)
                    TextField("作者", text: $author)
                }
                Section("目標") {
                    Stepper("1日の目標巻数: \(dailyTarget)", value: $dailyTarget, in: 1...10)
                    if plan == nil {
                        Stepper("総巻数: \(volumeCount)", value: $volumeCount, in: 1...200)
                    }
                }
            }
            .navigationTitle(plan == nil ? "新しい計画" : "計画を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        if let plan = plan {
            plan.name = name
            plan.author = author.isEmpty ? nil : author
            plan.dailyTargetVolumes = dailyTarget
        } else {
            let newPlan = MangaReadingPlan(
                name: name,
                author: author.isEmpty ? nil : author,
                dailyTargetVolumes: dailyTarget
            )
            modelContext.insert(newPlan)
            for i in 0..<volumeCount {
                let vol = MangaVolume(volumeNumber: i + 1, order: i)
                vol.plan = newPlan
                modelContext.insert(vol)
            }
        }
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Reading Log Sheet
struct MangaReadingLogSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let plan: MangaReadingPlan

    @State private var selectedVolumes: Set<Int> = []
    @State private var date: Date = Date()
    @State private var durationMinutes: Int = 30
    @State private var notes: String = ""

    private var availableVolumes: [MangaVolume] {
        plan.volumes.sorted { $0.order < $1.order }
            .filter { !$0.isCompleted || selectedVolumes.contains($0.volumeNumber) }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("読んだ巻") {
                    ForEach(availableVolumes) { volume in
                        Button {
                            if selectedVolumes.contains(volume.volumeNumber) {
                                selectedVolumes.remove(volume.volumeNumber)
                            } else {
                                selectedVolumes.insert(volume.volumeNumber)
                            }
                        } label: {
                            HStack {
                                Text("第\(volume.volumeNumber)巻")
                                if let title = volume.title {
                                    Text(title)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if selectedVolumes.contains(volume.volumeNumber) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.indigo)
                                } else {
                                    Image(systemName: "circle")
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
                Section("日付・時間") {
                    DatePicker("日付", selection: $date, displayedComponents: .date)
                    Stepper("読書時間: \(durationMinutes)分", value: $durationMinutes, in: 0...300, step: 5)
                }
                Section("メモ") {
                    TextField("感想やメモ", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("読書記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveLog()
                    }
                    .disabled(selectedVolumes.isEmpty)
                }
            }
        }
    }

    private func saveLog() {
        let log = MangaReadingLog(
            date: date,
            volumeNumbers: Array(selectedVolumes).sorted(),
            notes: notes.isEmpty ? nil : notes,
            durationMinutes: durationMinutes
        )
        log.plan = plan
        modelContext.insert(log)

        // Mark selected volumes as completed
        for volume in plan.volumes {
            if selectedVolumes.contains(volume.volumeNumber) && !volume.isCompleted {
                volume.isCompleted = true
                volume.completedDate = date
            }
        }
        try? modelContext.save()
        dismiss()
    }
}

// MARK: - Episode Editor
struct MangaEpisodeEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let volume: MangaVolume

    @State private var totalEpisodes: Int = 0
    @State private var completedEpisodes: Int = 0

    init(volume: MangaVolume) {
        self.volume = volume
        _totalEpisodes = State(initialValue: volume.totalEpisodes)
        _completedEpisodes = State(initialValue: volume.completedEpisodes)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("第\(volume.volumeNumber)巻") {
                    if let title = volume.title {
                        Text(title)
                            .foregroundStyle(.secondary)
                    }
                }
                Section("話数設定") {
                    Stepper("総話数: \(totalEpisodes)", value: $totalEpisodes, in: 1...200)
                    Stepper("読破済み: \(completedEpisodes)", value: $completedEpisodes, in: 0...totalEpisodes)
                }
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 8) {
                            Text("\(completedEpisodes)/\(totalEpisodes)話")
                                .font(.headline)
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(.systemFill))
                                        .frame(height: 8)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(.indigo)
                                        .frame(width: geo.size.width * CGFloat(Double(completedEpisodes) / Double(max(totalEpisodes, 1))), height: 8)
                                }
                            }
                            .frame(height: 8)
                        }
                        Spacer()
                    }
                }
            }
            .navigationTitle("話数編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        volume.totalEpisodes = totalEpisodes
                        volume.completedEpisodes = min(completedEpisodes, totalEpisodes)
                        if volume.completedEpisodes >= volume.totalEpisodes && volume.totalEpisodes > 0 {
                            volume.isCompleted = true
                        }
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}
