import UIKit
import AudioToolbox

final class CustomKeyboardViewController: UIInputViewController {
    private let rimeBridge = RimeBridge.shared()
    private let trackpadHandler = SpacebarTrackpadHandler()
    private let fuzzyToggleKey = "com.custom.ime.fuzzyPinyinEnabled"
    private let impactFeedback = UIImpactFeedbackGenerator(style: .light)

    private var isEnglishMode = false
    private var isShiftActive = false

    private let preeditLabel = UILabel()
    private let candidateStack = UIStackView()
    private let candidateScroll = UIScrollView()
    private let fuzzyButton = UIButton(type: .system)
    private let langButton = UIButton(type: .system)
    private let spaceButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemGray5
        setupRimeEngine()
        buildKeyboardLayout()
        setupSpacebarGesture()
    }

    private func setupRimeEngine() {
        guard let sharedDir = Bundle.main.path(forResource: "SharedSupport", ofType: nil) else { return }
        let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let userDir = docsURL.appendingPathComponent("Rime").path
        try? FileManager.default.createDirectory(atPath: userDir, withIntermediateDirectories: true)

        rimeBridge.start(withSharedDataDir: sharedDir, userDataDir: userDir)
        let isFuzzy = UserDefaults.standard.bool(forKey: fuzzyToggleKey)
        rimeBridge.selectSchema(isFuzzy ? "rime_frost_fuzzy" : "rime_frost")
    }

    private func buildKeyboardLayout() {
        let mainStack = UIStackView()
        mainStack.axis = .vertical
        mainStack.spacing = 6
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(mainStack)

        NSLayoutConstraint.activate([
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            mainStack.topAnchor.constraint(equalTo: view.topAnchor, constant: 4),
            mainStack.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -6),
            mainStack.heightAnchor.constraint(equalToConstant: 266)
        ])

        // 顶部工具栏与拼音预编辑显示
        let toolbar = UIStackView()
        toolbar.axis = .horizontal
        toolbar.spacing = 8
        toolbar.heightAnchor.constraint(equalToConstant: 30).isActive = true

        preeditLabel.font = .systemFont(ofSize: 13)
        preeditLabel.textColor = .secondaryLabel
        preeditLabel.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let pasteBtn = makeToolButton(title: "粘贴", action: #selector(handleQuickPaste))
        fuzzyButton.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        fuzzyButton.addTarget(self, action: #selector(handleToggleFuzzy), for: .touchUpInside)
        updateFuzzyTitle()

        toolbar.addArrangedSubview(preeditLabel)
        toolbar.addArrangedSubview(pasteBtn)
        toolbar.addArrangedSubview(fuzzyButton)
        mainStack.addArrangedSubview(toolbar)

        // 候选词滚动栏
        candidateScroll.showsHorizontalScrollIndicator = false
        candidateScroll.heightAnchor.constraint(equalToConstant: 36).isActive = true
        candidateStack.axis = .horizontal
        candidateStack.spacing = 12
        candidateStack.translatesAutoresizingMaskIntoConstraints = false
        candidateScroll.addSubview(candidateStack)
        NSLayoutConstraint.activate([
            candidateStack.leadingAnchor.constraint(equalTo: candidateScroll.leadingAnchor, constant: 8),
            candidateStack.trailingAnchor.constraint(equalTo: candidateScroll.trailingAnchor, constant: -8),
            candidateStack.topAnchor.constraint(equalTo: candidateScroll.topAnchor),
            candidateStack.bottomAnchor.constraint(equalTo: candidateScroll.bottomAnchor),
            candidateStack.heightAnchor.constraint(equalTo: candidateScroll.heightAnchor)
        ])
        mainStack.addArrangedSubview(candidateScroll)

        // 三行字母键
        let rows = [
            ["q","w","e","r","t","y","u","i","o","p"],
            ["a","s","d","f","g","h","j","k","l"],
            ["z","x","c","v","b","n","m"]
        ]

        for (idx, keys) in rows.enumerated() {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.spacing = 5
            rowStack.distribution = .fillEqually
            rowStack.heightAnchor.constraint(equalToConstant: 42).isActive = true

            if idx == 2 {
                let shiftBtn = makeKeyButton(title: "⇧", isFunction: true)
                shiftBtn.addTarget(self, action: #selector(handleShiftTap), for: .touchUpInside)
                rowStack.addArrangedSubview(shiftBtn)
            }

            for key in keys {
                let btn = makeKeyButton(title: key, isFunction: false)
                btn.addTarget(self, action: #selector(handleCharKeyTap(_:)), for: .touchUpInside)
                rowStack.addArrangedSubview(btn)
            }

            if idx == 2 {
                let delBtn = makeKeyButton(title: "⌫", isFunction: true)
                delBtn.addTarget(self, action: #selector(handleBackspaceTap), for: .touchUpInside)
                rowStack.addArrangedSubview(delBtn)
            }
            mainStack.addArrangedSubview(rowStack)
        }

        // 底部功能行（切输入法 / 中英 / 空格 / 回车）
        let bottomRow = UIStackView()
        bottomRow.axis = .horizontal
        bottomRow.spacing = 5
        bottomRow.heightAnchor.constraint(equalToConstant: 42).isActive = true

        let globeBtn = makeKeyButton(title: "🌐", isFunction: true)
        globeBtn.widthAnchor.constraint(equalToConstant: 44).isActive = true
        globeBtn.addTarget(self, action: #selector(handleInputModeList(from:with:)), for: .allTouchEvents)

        langButton.setTitle("中/英", for: .normal)
        styleKeyButton(langButton, isFunction: true)
        langButton.widthAnchor.constraint(equalToConstant: 56).isActive = true
        langButton.addTarget(self, action: #selector(handleLangSwitch), for: .touchUpInside)

        spaceButton.setTitle("空格（左右滑动移光标）", for: .normal)
        styleKeyButton(spaceButton, isFunction: false)
        spaceButton.addTarget(self, action: #selector(handleSpaceTap), for: .touchUpInside)

        let returnBtn = makeKeyButton(title: "换行", isFunction: true)
        returnBtn.widthAnchor.constraint(equalToConstant: 72).isActive = true
        returnBtn.addTarget(self, action: #selector(handleReturnTap), for: .touchUpInside)

        bottomRow.addArrangedSubview(globeBtn)
        bottomRow.addArrangedSubview(langButton)
        bottomRow.addArrangedSubview(spaceButton)
        bottomRow.addArrangedSubview(returnBtn)
        mainStack.addArrangedSubview(bottomRow)
    }

    private func setupSpacebarGesture() {
        trackpadHandler.isComposing = { [weak self] in
            return self?.rimeBridge.isComposing() ?? false
        }
        trackpadHandler.onRimeKeyEvent = { [weak self] keyCode in
            self?.rimeBridge.processKey(keyCode, modifiers: 0)
            self?.refreshUI()
        }
        trackpadHandler.onMoveSystemCursor = { [weak self] offset in
            self?.textDocumentProxy.adjustTextPosition(byCharacterOffset: offset)
        }
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleSpacePan(_:)))
        spaceButton.addGestureRecognizer(pan)
    }

    // MARK: - 按键事件处理
    @objc private func handleCharKeyTap(_ sender: UIButton) {
        triggerFeedback()
        guard let raw = sender.currentTitle else { return }
        let charStr = isShiftActive ? raw.uppercased() : raw.lowercased()

        if isEnglishMode {
            textDocumentProxy.insertText(charStr)
            isShiftActive = false
            return
        }

        if let scalar = charStr.unicodeScalars.first {
            rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
            refreshUI()
        }
        isShiftActive = false
    }

    @objc private func handleBackspaceTap() {
        triggerFeedback()
        if rimeBridge.isComposing() {
            rimeBridge.processKey(0xff08, modifiers: 0) // X11 BackSpace
            refreshUI()
        } else {
            textDocumentProxy.deleteBackward()
        }
    }

    @objc private func handleSpaceTap() {
        triggerFeedback()
        if rimeBridge.isComposing() {
            rimeBridge.processKey(0x0020, modifiers: 0) // 选第一候选词上屏
            refreshUI()
        } else {
            textDocumentProxy.insertText(" ")
        }
    }

    @objc private func handleReturnTap() {
        triggerFeedback()
        if rimeBridge.isComposing() {
            if let preedit = rimeBridge.preeditText() {
                textDocumentProxy.insertText(preedit.replacingOccurrences(of: " ", with: ""))
            }
            rimeBridge.clearComposition()
            refreshUI()
        } else {
            textDocumentProxy.insertText("\n")
        }
    }

    @objc private func handleShiftTap() {
        triggerFeedback()
        isShiftActive.toggle()
    }

    @objc private func handleLangSwitch() {
        triggerFeedback()
        isEnglishMode.toggle()
        if isEnglishMode { rimeBridge.clearComposition() }
        langButton.setTitle(isEnglishMode ? "英" : "中/英", for: .normal)
        refreshUI()
    }

    @objc private func handleQuickPaste() {
        triggerFeedback()
        guard let text = UIPasteboard.general.string, !text.isEmpty else { return }
        textDocumentProxy.insertText(text)
    }

    @objc private func handleToggleFuzzy() {
        triggerFeedback()
        let next = !UserDefaults.standard.bool(forKey: fuzzyToggleKey)
        UserDefaults.standard.set(next, forKey: fuzzyToggleKey)
        rimeBridge.clearComposition()
        rimeBridge.selectSchema(next ? "rime_frost_fuzzy" : "rime_frost")
        updateFuzzyTitle()
        refreshUI()
    }

    @objc private func handleSpacePan(_ gesture: UIPanGestureRecognizer) {
        trackpadHandler.handlePanGesture(gesture, in: spaceButton)
    }

    @objc private func handleCandidateTap(_ sender: UIButton) {
        triggerFeedback()
        rimeBridge.selectCandidate(at: sender.tag)
        refreshUI()
    }

    // MARK: - 界面刷新与工具方法
    private func refreshUI() {
        if let commit = rimeBridge.consumeCommitText(), !commit.isEmpty {
            textDocumentProxy.insertText(commit)
        }
        preeditLabel.text = rimeBridge.preeditText() ?? ""

        candidateStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let list = rimeBridge.candidates()
        for (idx, word) in list.enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(word, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 17)
            btn.setTitleColor(.label, for: .normal)
            btn.tag = idx
            btn.addTarget(self, action: #selector(handleCandidateTap(_:)), for: .touchUpInside)
            candidateStack.addArrangedSubview(btn)
        }
    }

    private func updateFuzzyTitle() {
        let on = UserDefaults.standard.bool(forKey: fuzzyToggleKey)
        fuzzyButton.setTitle(on ? "模糊音:开" : "模糊音:关", for: .normal)
    }

    private func triggerFeedback() {
        impactFeedback.impactOccurred()
        AudioServicesPlaySystemSound(1104)
    }

    private func makeToolButton(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }

    private func makeKeyButton(title: String, isFunction: Bool) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        styleKeyButton(btn, isFunction: isFunction)
        return btn
    }

    private func styleKeyButton(_ btn: UIButton, isFunction: Bool) {
        btn.backgroundColor = isFunction ? .systemGray3 : .systemBackground
        btn.setTitleColor(.label, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: isFunction ? 15 : 18)
        btn.layer.cornerRadius = 6
    }
}
