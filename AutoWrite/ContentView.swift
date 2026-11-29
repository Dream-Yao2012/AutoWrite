import SwiftUI

struct HostContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "applewatch")
                .font(.system(size: 48))
                .foregroundStyle(.tint)

            Text("DeepSeekWatch")
                .font(.title2.weight(.semibold))

            Text("这是 Apple Watch 独立 AI 聊天 App。\n安装后请在系统 Watch App 中安装 Watch 版本。")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
        }
        .padding(24)
    }
}

