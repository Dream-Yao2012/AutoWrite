import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: ChatViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("DeepSeek API") {
                    SecureField("API Key", text: $viewModel.apiKey)

                    Text("API Key 只保存到 Apple Watch Keychain，不会写入聊天记录或代码仓库。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { viewModel.saveAPIKey() }
                }
            }
        }
    }
}

