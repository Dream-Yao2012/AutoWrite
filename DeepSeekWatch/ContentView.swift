import SwiftUI

struct ContentView: View {
    @ObservedObject var viewModel: ChatViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 6) {
                if viewModel.messages.isEmpty {
                    ContentUnavailableView(
                        "开始对话",
                        systemImage: "sparkles",
                        description: Text("输入问题，直接在手表上连接 DeepSeek")
                    )
                } else {
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 8) {
                                ForEach(viewModel.messages) { message in
                                    MessageBubble(message: message)
                                        .id(message.id)
                                }
                                if viewModel.isSending {
                                    ProgressView()
                                        .padding(.horizontal, 8)
                                }
                            }
                            .padding(.horizontal, 4)
                        }
                        .onChange(of: viewModel.messages.count) { _, _ in
                            guard let lastID = viewModel.messages.last?.id else { return }
                            withAnimation {
                                proxy.scrollTo(lastID, anchor: .bottom)
                            }
                        }
                    }
                }

                HStack(spacing: 6) {
                    TextField("问点什么…", text: $viewModel.draft, axis: .vertical)
                        .textFieldStyle(.plain)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.secondary.opacity(0.16))
                        )

                    Button(action: viewModel.sendDraft) {
                        Image(systemName: "arrow.up.circle.fill")
                    }
                    .disabled(
                        viewModel.draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                        viewModel.isSending
                    )
                }
            }
            .padding(6)
            .navigationTitle("DeepSeek")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        viewModel.showingSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.clearConversation()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .disabled(viewModel.messages.isEmpty)
                }
            }
            .sheet(isPresented: $viewModel.showingSettings) {
                SettingsView(viewModel: viewModel)
            }
            .alert(
                "请求失败",
                isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { if !$0 { viewModel.errorMessage = nil } }
                )
            ) {
                Button("好") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
}

private struct MessageBubble: View {
    let message: ChatMessage

    var body: some View {
        HStack {
            if message.role == .user { Spacer(minLength: 20) }

            Text(message.content)
                .font(.footnote)
                .padding(8)
                .foregroundStyle(message.role == .user ? .white : .primary)
                .background(
                    message.role == .user
                        ? Color.accentColor
                        : Color.secondary.opacity(0.16),
                    in: RoundedRectangle(cornerRadius: 12)
                )

            if message.role != .user { Spacer(minLength: 20) }
        }
    }
}
