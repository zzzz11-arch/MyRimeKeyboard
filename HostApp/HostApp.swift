import SwiftUI

@main
struct MyRimeKeyboardHostApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(alignment: .leading, spacing: 16) {
                Text("白霜万象自建输入法")
                    .font(.title2)
                    .bold()
                Text("1. 打开系统「设置」-「通用」-「键盘」-「键盘」-「添加新键盘」")
                Text("2. 选择本输入法，点进后开启「允许完全访问」以启用快捷粘贴功能")
                Text("3. 所有词库与万象模型均内置于本地，程序不含任何网络请求代码")
                    .foregroundColor(.secondary)
                    .font(.footnote)
            }
            .padding(24)
        }
    }
}
