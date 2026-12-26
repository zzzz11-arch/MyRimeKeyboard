import UIKit
import UniformTypeIdentifiers

/// 宿主 App（HostApp）词库同步页面：免 App Groups / 免 iCloud 专属证书权限
/// 通过系统原生 UIDocumentPickerViewController 直接读写「文件 / iCloud 云盘」中的 Rime userdb.txt 快照
final class RimeSyncViewController: UIViewController, UIDocumentPickerDelegate {

    private let statusLabel = UILabel()
    private let exportButton = UIButton(type: .system)
    private let importButton = UIButton(type: .system)
    private var tempExportURL: URL?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Rime 词库双向同步"
        view.backgroundColor = .systemGroupedBackground
        setupUI()
    }

    private func setupUI() {
        let guideLabel = UILabel()
        guideLabel.numberOfLines = 0
        guideLabel.font = .systemFont(ofSize: 14)
        guideLabel.textColor = .secondaryLabel
        guideLabel.text = """
        免 App Groups 无损双向同步步骤：
        1. 手机 → 电脑：在键盘长按「123」点「导出同步快照」，切回本页点下方「保存快照到 iCloud / 文件」，存入电脑 Rime 的 sync/MyRimeKeyboard-iOS/ 目录，电脑点击同步即可合并。
        2. 电脑 → 手机：在下方点「从 iCloud / 文件导入电脑快照」选中电脑的 rime_frost.userdb.txt，再切回键盘长按「123」点「导入同步快照」即可无损合并。
        """

        configureActionButton(exportButton, title: "保存手机快照到 iCloud / 文件", bg: .systemBlue, fg: .white, action: #selector(handleExportToFiles))
        configureActionButton(importButton, title: "从 iCloud / 文件导入电脑快照", bg: .secondarySystemGroupedBackground, fg: .label, action: #selector(handleImportFromFiles))

        statusLabel.numberOfLines = 0
        statusLabel.textAlignment = .center
        statusLabel.font = .systemFont(ofSize: 13.5, weight: .medium)
        statusLabel.textColor = .systemBlue
        statusLabel.text = "就绪"

        let stack = UIStackView(arrangedSubviews: [guideLabel, exportButton, importButton, statusLabel])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            exportButton.heightAnchor.constraint(equalToConstant: 48),
            importButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }

    private func configureActionButton(_ btn: UIButton, title: String, bg: UIColor, fg: UIColor, action: Selector) {
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        btn.backgroundColor = bg
        btn.setTitleColor(fg, for: .normal)
        btn.layer.cornerRadius = 12
        btn.layer.cornerCurve = .continuous
        btn.addTarget(self, action: action, for: .touchUpInside)
    }

    @objc private func handleExportToFiles() {
        guard let text = UIPasteboard.general.string, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            statusLabel.text = "剪贴板为空：请先在键盘长按「123」点击「导出同步快照」"
            return
        }

        var fileName = "rime_frost.userdb.txt"
        for line in text.split(whereSeparator: \.isNewline).prefix(12) {
            if line.hasPrefix("@/db_name\t") {
                let cols = line.split(separator: "\t")
                if cols.count >= 2 && !cols[1].isEmpty {
                    fileName = "\(cols[1]).userdb.txt"
                }
                break
            }
        }

        let tmpURL = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)
        do {
            try text.write(to: tmpURL, atomically: true, encoding: .utf8)
            tempExportURL = tmpURL
            let picker = UIDocumentPickerViewController(forExporting: [tmpURL], asCopy: true)
            picker.delegate = self
            present(picker, animated: true)
        } catch {
            statusLabel.text = "生成临时文件失败：\(error.localizedDescription)"
        }
    }

    @objc private func handleImportFromFiles() {
        let types: [UTType] = [.plainText, .text, .data]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        present(picker, animated: true)
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }

        if controller.documentPickerMode == .exportToService {
            statusLabel.text = "已保存至：\(url.lastPathComponent)（电脑端点击 Rime 同步即可无损合并）"
            if let tmp = tempExportURL { try? FileManager.default.removeItem(at: tmp) }
            tempExportURL = nil
            return
        }

        let accessing = url.startAccessingSecurityScopedResource()
        defer { if accessing { url.stopAccessingSecurityScopedResource() } }
        do {
            let content = try String(contentsOf: url, encoding: .utf8)
            UIPasteboard.general.string = content
            let lines = content.split(whereSeparator: \.isNewline).filter { !$0.hasPrefix("#") && !$0.hasPrefix("@") }.count
            statusLabel.text = "已读取 \(url.lastPathComponent)（约 \(lines) 条）到剪贴板，请切回键盘长按「123」点「导入同步快照」"
        } catch {
            statusLabel.text = "读取文件失败：\(error.localizedDescription)"
        }
    }
}
