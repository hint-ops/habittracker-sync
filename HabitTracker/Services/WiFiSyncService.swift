import Foundation
import SwiftData
import UIKit

@MainActor
class WiFiSyncService: ObservableObject {
    static let shared = WiFiSyncService()

    @Published var serverURL: String {
        didSet { UserDefaults.standard.set(serverURL, forKey: "wifi_sync_url") }
    }
    @Published var syncUserId: String {
        didSet { UserDefaults.standard.set(syncUserId, forKey: "wifi_sync_user_id") }
    }
    @Published var lastError: String?
    @Published var isSyncing = false
    @Published var lastSyncStatus: SyncStatus?

    let deviceId = UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString

    init() {
        self.serverURL = UserDefaults.standard.string(forKey: "wifi_sync_url") ?? "http://192.168.1.102:8766"
        if let savedId = UserDefaults.standard.string(forKey: "wifi_sync_user_id") {
            self.syncUserId = savedId
        } else {
            let newId = "habittracker-default"
            self.syncUserId = newId
            UserDefaults.standard.set(newId, forKey: "wifi_sync_user_id")
        }
    }

    // MARK: - URL Helpers
    private func syncURL() -> URL? {
        let base = serverURL.trimmingCharacters(in: .init(charactersIn: "/"))
        return URL(string: "\(base)/sync/\(syncUserId)")
    }

    private func statusURL() -> URL? {
        let base = serverURL.trimmingCharacters(in: .init(charactersIn: "/"))
        return URL(string: "\(base)/sync/\(syncUserId)/status")
    }

    // MARK: - Push
    func push(context: ModelContext) async {
        guard let url = syncURL() else {
            lastError = "サーバーURLが無効です"
            return
        }
        print("[WiFiSync] Push start to \(url)")
        isSyncing = true
        defer { isSyncing = false }
        do {
            let payload = try SyncService.shared.buildPayload(modelContext: context)
            var req = URLRequest(url: url)
            req.httpMethod = "POST"
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.setValue(deviceId, forHTTPHeaderField: "X-Device-ID")
            req.setValue("ios", forHTTPHeaderField: "X-Source")
            req.httpBody = try JSONEncoder().encode(payload)

            let (data, res) = try await URLSession.shared.data(for: req)
            guard let httpRes = res as? HTTPURLResponse, httpRes.statusCode == 200 else {
                print("[WiFiSync] Push failed: status \((res as? HTTPURLResponse)?.statusCode ?? -1)")
                throw URLError(.badServerResponse)
            }
            let result = try JSONDecoder().decode(SyncPushResponse.self, from: data)
            print("[WiFiSync] Push success: habits=\(result.counts?.habits ?? 0) todos=\(result.counts?.todos ?? 0)")
            lastSyncStatus = .success(habits: result.counts?.habits, todos: result.counts?.todos, diary: result.counts?.diary)
        } catch {
            print("[WiFiSync] Push error: \(error)")
            lastError = "アップロード失敗: \(error.localizedDescription)"
            lastSyncStatus = .failure(error.localizedDescription)
        }
    }

    // MARK: - Pull
    func pull(context: ModelContext) async {
        guard let url = syncURL() else {
            lastError = "サーバーURLが無効です"
            return
        }
        print("[WiFiSync] Pull start from \(url)")
        isSyncing = true
        defer { isSyncing = false }
        do {
            var req = URLRequest(url: url)
            req.setValue(deviceId, forHTTPHeaderField: "X-Device-ID")
            let (data, res) = try await URLSession.shared.data(for: req)
            guard let httpRes = res as? HTTPURLResponse, httpRes.statusCode == 200 else {
                print("[WiFiSync] Pull failed: status \((res as? HTTPURLResponse)?.statusCode ?? -1)")
                throw URLError(.badServerResponse)
            }
            print("[WiFiSync] Pull received \(data.count) bytes")
            let tmp = FileManager.default.temporaryDirectory.appendingPathComponent("cloud_sync_\(syncUserId).json")
            try data.write(to: tmp)
            print("[WiFiSync] Pull wrote to \(tmp.path)")
            try SyncService.shared.importFromURL(tmp, modelContext: context)
            print("[WiFiSync] Pull importFromURL succeeded")
            lastSyncStatus = .success(message: "同期完了")
        } catch {
            print("[WiFiSync] Pull error: \(error)")
            lastError = "ダウンロード失敗: \(error.localizedDescription)"
            lastSyncStatus = .failure(error.localizedDescription)
        }
    }

    // MARK: - Status Check
    func checkStatus() async -> ServerStatus? {
        guard let url = statusURL() else { return nil }
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return try JSONDecoder().decode(ServerStatus.self, from: data)
        } catch {
            return nil
        }
    }

    // MARK: - Auto Sync
    func autoSync(context: ModelContext) async {
        await pull(context: context)
        await push(context: context)
    }

    private var pushTask: Task<Void, Never>?
    func schedulePush(context: ModelContext) {
        pushTask?.cancel()
        pushTask = Task {
            try? await Task.sleep(for: .seconds(3))
            guard !Task.isCancelled else { return }
            await push(context: context)
        }
    }
}

// MARK: - Response Models
struct SyncPushResponse: Codable {
    let success: Bool
    let merged: Bool?
    let serverTime: String?
    let counts: SyncCounts?
}

struct SyncCounts: Codable {
    let habits: Int
    let records: Int
    let todos: Int
    let diary: Int
    let runSessions: Int?
    let runPlans: Int?
    let pianoPlans: Int?
    let mangaPlans: Int?
    let bucketList: Int?
    let workoutRecords: Int?
    let scholarshipTodos: Int?
}

struct ServerStatus: Codable {
    let userId: String
    let lastSync: String?
    let source: String?
    let counts: CountInfo?

    struct CountInfo: Codable {
        let habit_count: Int
        let record_count: Int
        let todo_count: Int
        let diary_count: Int
    }
}

enum SyncStatus: Equatable {
    case success(message: String? = nil, habits: Int? = nil, todos: Int? = nil, diary: Int? = nil)
    case failure(String)
}
