import Foundation

struct DeepSeekAPIClient {
    struct Configuration: Sendable {
        var endpoint = URL(string: "https://api.deepseek.com/chat/completions")!
        var model = "deepseek-chat"
    }

    enum APIError: LocalizedError {
        case missingAPIKey
        case invalidResponse
        case server(String)
        case emptyResponse

        var errorDescription: String? {
            switch self {
            case .missingAPIKey:
                return "请先在设置中保存 DeepSeek API Key。"
            case .invalidResponse:
                return "服务器返回了无法识别的响应。"
            case .server(let message):
                return message
            case .emptyResponse:
                return "AI 没有返回文字内容。"
            }
        }
    }

    private struct Request: Encodable {
        let model: String
        let messages: [Message]
    }

    private struct Message: Codable {
        let role: String
        let content: String
    }

    private struct Response: Decodable {
        struct Choice: Decodable {
            let message: Message
        }

        let choices: [Choice]
        let error: ErrorPayload?
    }

    private struct ErrorPayload: Decodable {
        let message: String?
    }

    private let configuration: Configuration
    private let session: URLSession

    init(
        configuration: Configuration = .init(),
        session: URLSession = .shared
    ) {
        self.configuration = configuration
        self.session = session
    }

    func send(messages: [ChatMessage], apiKey: String) async throws -> String {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else { throw APIError.missingAPIKey }

        var request = URLRequest(url: configuration.endpoint)
        request.httpMethod = "POST"
        request.timeoutInterval = 60
        request.setValue("Bearer \(trimmedKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(Request(
            model: configuration.model,
            messages: messages.map {
                Message(role: $0.role.rawValue, content: $0.content)
            }
        ))

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        let decoded = try? JSONDecoder().decode(Response.self, from: data)
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw APIError.server(
                decoded?.error?.message ??
                    "DeepSeek 请求失败（HTTP \(httpResponse.statusCode)）。"
            )
        }

        guard let content = decoded?.choices.first?.message.content
            .trimmingCharacters(in: .whitespacesAndNewlines),
            !content.isEmpty else {
            throw APIError.emptyResponse
        }
        return content
    }
}

