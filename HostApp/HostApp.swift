import SwiftUI
import UIKit

@main
struct MyRimeKeyboardHostApp: App {
    var body: some Scene {
        WindowGroup {
            HostContentView()
        }
    }
}

private struct HostContentView: View {
    @State private var showSyncSheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("白霜万象自建输入法")
                .font(.title2)
                .bold()
            Text("1. 打开系统「设置」-「通用」-「键盘」-「键盘」-「添加新键盘」")
            Text("2. 选择本输入法，点进后开启「允许完全访问」以启用快捷粘贴功能")
            Text("3. 所有词库与万象模型均内置于本地，程序不含任何网络请求代码")
                .foregroundColor(.secondary)
                .font(.footnote)

            Divider()
                .padding(.vertical, 4)

            Button(action: {
                showSyncSheet = true
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.left.arrow.right.circle.fill")
                    Text("Rime 词库双向同步（iCloud / 文件）")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(12)
            }

            Spacer()
        }
        .padding(24)
        .sheet(isPresented: $showSyncSheet) {
            RimeSyncSheetWrapper(isPresented: $showSyncSheet)
                .ignoresSafeArea()
        }
    }
}

/// 将 UIKit 的 RimeSyncViewController 桥接至 SwiftUI 弹窗，并附带导航栏关闭按钮
private struct RimeSyncSheetWrapper: UIViewControllerRepresentable {
    @Binding var isPresented: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(isPresented: $isPresented)
    }

    func makeUIViewController(context: Context) -> UINavigationController {
        let syncVC = RimeSyncViewController()
        syncVC.navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "关闭",
            style: .done,
            target: context.coordinator,
            action: #selector(Coordinator.dismissSheet)
        )
        return UINavigationController(rootViewController: syncVC)
    }

    func updateUIViewController(_ uiViewController: UINavigationController, context: Context) {}

    final class Coordinator: NSObject {
        @Binding var isPresented: Bool

        init(isPresented: Binding<Bool>) {
            _isPresented = isPresented
        }

        @objc func dismissSheet() {
            isPresented = false
        }
    }
}
