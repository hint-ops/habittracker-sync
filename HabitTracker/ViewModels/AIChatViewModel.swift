import Foundation
import Combine

// MARK: - AI Chat ViewModel
/// AIチャット画面のビューモデル

@MainActor
class AIChatViewModel: ObservableObject {
    @Published var sessions: [AIChatSession] = []
    @Published var currentSession: AIChatSession?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()
    private let service: GeminiService

    init(service: GeminiService? = nil) {
        self.service = service ?? GeminiService.shared
        loadSessions()
    }

    func loadSessions() {
        // Load from UserDefaults or SwiftData
        sessions = []
    }

    func createNewSession() {
        let session = AIChatSession()
        currentSession = session
        sessions.append(session)
    }

    func sendMessage(_ content: String) {
        guard !content.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let userMessage = AIChatMessage(content: content, isUser: true)
        addMessage(userMessage)

        isLoading = true
        errorMessage = nil

        Task {
            do {
                let response = try await service.generateResponse(for: content)
                let aiMessage = AIChatMessage(content: response, isUser: false)
                addMessage(aiMessage)
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }

    private func addMessage(_ message: AIChatMessage) {
        if currentSession == nil {
            createNewSession()
        }
        currentSession?.messages.append(message)
        currentSession?.updatedAt = Date()
    }

    func clearError() {
        errorMessage = nil
    }
}
