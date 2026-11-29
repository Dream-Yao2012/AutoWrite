import Combine
import Foundation

@MainActor
final class ChatViewModel: ObservableObject {
    @Published private(set) var messages: [ChatMessage] = []
    @Published var draft = ""
    @Published private(set) var isSending = false
    @Published var errorMessage: String?
    @Published var apiKey = ""
    @Published var showingSettings = false

    private let keychain = KeychainStore()
    private let client = DeepSeekAPIClient()
    private let messagesKey = "conversation.messages.v1"

    init() {
        loadMessages()
        apiKey = (try? keychain.readAPIKey()) ?? ""
    }

    func sendDraft() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }

        draft = ""
        messages.append(ChatMessage(role: .user, content: text))
        persistMessages()
        isSending = true
        errorMessage = nil

        Task { [weak self] in
            guard let self else { return }
            do {
                let reply = try await client.send(messages: messages, apiKey: apiKey)
                messages.append(ChatMessage(role: .assistant, content: reply))
                persistMessages()
            } catch {
                self.errorMessage = error.localizedDescription
            }
            isSending = false
        }
    }

    func saveAPIKey() {
        do {
            let trimmed = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.isEmpty {
                try keychain.deleteAPIKey()
            } else {
                try keychain.saveAPIKey(trimmed)
            }
            apiKey = trimmed
            showingSettings = false
            errorMessage = nil
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }

    func clearConversation() {
        messages.removeAll()
        persistMessages()
    }

    private func loadMessages() {
        guard let data = UserDefaults.standard.data(forKey: messagesKey),
              let saved = try? JSONDecoder().decode([ChatMessage].self, from: data) else {
            return
        }
        messages = saved
    }

    private func persistMessages() {
        guard let data = try? JSONEncoder().encode(messages) else { return }
        UserDefaults.standard.set(data, forKey: messagesKey)
    }
}

