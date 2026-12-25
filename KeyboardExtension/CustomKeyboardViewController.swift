import UIKit
import AudioToolbox

// MARK: - 键盘设置存储（键盘沙盒 UserDefaults，免 App Groups）
final class KeyboardSettings {
    static let shared = KeyboardSettings()
    private let defaults = UserDefaults.standard

    private enum Key {
        static let fuzzyPinyin = "com.custom.ime.fuzzyPinyinEnabled"
        static let dynamicHitbox = "com.custom.ime.dynamicHitboxEnabled"
        static let adjacentCorrection = "com.custom.ime.adjacentCorrectionEnabled"
        static let skipFirstKeyCorrection = "com.custom.ime.skipFirstKeyCorrection"
    }

    var fuzzyPinyinEnabled: Bool {
        get { defaults.object(forKey: Key.fuzzyPinyin) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Key.fuzzyPinyin) }
    }

    var dynamicHitboxEnabled: Bool {
        get { defaults.object(forKey: Key.dynamicHitbox) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.dynamicHitbox) }
    }

    var adjacentCorrectionEnabled: Bool {
        get { defaults.object(forKey: Key.adjacentCorrection) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.adjacentCorrection) }
    }

    var skipFirstKeyCorrection: Bool {
        get { defaults.object(forKey: Key.skipFirstKeyCorrection) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.skipFirstKeyCorrection) }
    }
}

// MARK: - 动态按键区与邻键纠错引擎
final class PinyinTouchCorrector {
    private static let validNextLetters: [Character: Set<Character>] = [
        "b": ["a", "o", "i", "u", "e"],
        "p": ["a", "o", "i", "u", "e"],
        "m": ["a", "o", "e", "i", "u"],
        "f": ["a", "o", "e", "u"],
        "d": ["a", "e", "i", "u", "o"],
        "t": ["a", "e", "i", "u", "o"],
        "n": ["a", "e", "i", "u", "v", "g", "o"],
        "l": ["a", "e", "i", "u", "v", "o"],
        "g": ["a", "e", "u", "o"],
        "k": ["a", "e", "u", "o"],
        "h": ["a", "e", "u", "o"],
        "j": ["i", "u"],
        "q": ["i", "u"],
        "x": ["i", "u"],
        "z": ["h", "a", "e", "i", "u", "o"],
        "c": ["h", "a", "e", "i", "u", "o"],
        "s": ["h", "a", "e", "i", "u", "o"],
        "r": ["a", "e", "i", "u", "o"],
        "y": ["a", "e", "i", "o", "u"],
        "w": ["a", "o", "e", "u", "i"],
        "a": ["i", "o", "n", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"],
        "e": ["i", "n", "r", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"],
        "i": ["a", "e", "o", "u", "n", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"],
        "o": ["u", "n", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"],
        "u": ["a", "o", "e", "i", "n", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"]
    ]

    struct HitResult {
        let primary: String
        let fallback: String?
    }

    static func resolveKey(
        at point: CGPoint,
        keyFrames: [String: CGRect],
        currentPreedit: String,
        dynamicHitboxEnabled: Bool
    ) -> HitResult? {
        guard !keyFrames.isEmpty else { return nil }

        let cleaned = currentPreedit
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()
        let preferredNext: Set<Character> = cleaned.last.flatMap { validNextLetters[$0] } ?? []

        var scored: [(key: String, score: CGFloat, rawDist: CGFloat)] = []
        for (letter, frame) in keyFrames {
            let dx = point.x - frame.midX
            let dy = point.y - frame.midY
            let rawDist = hypot(dx, dy)
            var score = rawDist
            if dynamicHitboxEnabled, let ch = letter.lowercased().first, preferredNext.contains(ch) {
                score *= 0.80
            }
            scored.append((letter.lowercased(), score, rawDist))
        }

        scored.sort { $0.score < $1.score }
        guard let best = scored.first else { return nil }

        let sampleWidth = keyFrames.values.first?.width ?? 34
        let fallbackKey = (scored.count > 1 && scored[1].rawDist <= sampleWidth * 1.35) ? scored[1].key : nil
        return HitResult(primary: best.key, fallback: fallbackKey)
    }
}

// MARK: - 纯 UIView 横向滑动候选栏（对齐图1 iOS 首候选白色圆角矩形框）
private final class CandidateBarView: UIView {
    var onSelectCandidate: ((Int) -> Void)?

    private let contentView = UIView()
    private var buttons: [UIButton] = []
    private var offsetX: CGFloat = 0
    private var contentWidth: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        clipsToBounds = true
        backgroundColor = .clear
        addSubview(contentView)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.cancelsTouchesInView = true
        addGestureRecognizer(pan)
    }

    required init?(coder: NSCoder) { fatalError() }

    func update(candidates: [String]) {
        buttons.forEach { $0.removeFromSuperview() }
        buttons.removeAll()
        offsetX = 0

        for (idx, word) in candidates.enumerated() {
            let btn = UIButton(type: .system)
            var config = UIButton.Configuration.plain()
            config.contentInsets = idx == 0
                ? NSDirectionalEdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12)
                : NSDirectionalEdgeInsets(top: 6, leading: 10, bottom: 6, trailing: 10)
            var attr = AttributedString(word)
            attr.font = .systemFont(ofSize: 19, weight: .regular)
            attr.foregroundColor = UIColor.label
            config.attributedTitle = attr
            btn.configuration = config

            if idx == 0 {
                // 对齐图1：较饱满的白色连续圆角矩形框
                btn.backgroundColor = UIColor { trait in
                    trait.userInterfaceStyle == .dark
                        ? UIColor(white: 1.0, alpha: 0.18)
                        : UIColor(white: 1.0, alpha: 0.96)
                }
                btn.layer.cornerRadius = 11
                btn.layer.cornerCurve = .continuous
                btn.layer.shadowColor = UIColor.black.cgColor
                btn.layer.shadowOpacity = 0.06
                btn.layer.shadowOffset = CGSize(width: 0, height: 0.5)
                btn.layer.shadowRadius = 1.2
            }

            btn.tag = idx
            btn.addTarget(self, action: #selector(handleTap(_:)), for: .touchUpInside)
            contentView.addSubview(btn)
            buttons.append(btn)
        }
        setNeedsLayout()
        layoutIfNeeded()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let h = bounds.height
        var x: CGFloat = 8
        for (idx, btn) in buttons.enumerated() {
            let size = btn.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: h))
            let btnH = idx == 0 ? min(h - 6, 38) : min(h - 6, 36)
            // 首候选设置 46pt 最小宽度，确保单字时也呈舒展圆角矩形而非窄圆块
            let btnW = idx == 0 ? max(46, ceil(size.width)) : ceil(size.width)
            btn.frame = CGRect(x: x, y: (h - btnH) * 0.5, width: btnW, height: btnH)
            x += btnW + 8
        }
        contentWidth = max(x + 6, bounds.width)
        let minOffset = min(0, bounds.width - contentWidth)
        offsetX = max(minOffset, min(0, offsetX))
        contentView.frame = CGRect(x: offsetX, y: 0, width: contentWidth, height: h)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard contentWidth > bounds.width else { return }
        let dx = gesture.translation(in: self).x
        gesture.setTranslation(.zero, in: self)
        let minOffset = bounds.width - contentWidth
        offsetX = max(minOffset, min(0, offsetX + dx))
        contentView.frame.origin.x = offsetX
    }

    @objc private func handleTap(_ sender: UIButton) {
        onSelectCandidate?(sender.tag)
    }
}

// MARK: - 键盘面板与 Shift 状态
private enum KeyboardMode {
    case pinyin
    case numbers
    case symbols
}

private enum ShiftState {
    case off      // 正常拼音输入
    case single   // 单击：下一键输出大写字母，随后自动回落为 off
    case locked   // 双击：持续输出大写字母，再单击取消
}

// MARK: - iOS 原生圆角与配色字母按键
private final class KeyCapView: UIView {
    let titleLabel = UILabel()
    var keyValue: String

    init(title: String, value: String? = nil) {
        self.keyValue = value ?? title
        super.init(frame: .zero)

        layer.cornerRadius = 8.5
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.14
        layer.shadowOffset = CGSize(width: 0, height: 1)
        layer.shadowRadius = 0.8

        titleLabel.text = title
        titleLabel.textAlignment = .center
        titleLabel.font = .systemFont(ofSize: 22.5, weight: .regular)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -0.5)
        ])

        updateAppearance(highlighted: false)
    }

    required init?(coder: NSCoder) { fatalError() }

    func updateAppearance(highlighted: Bool) {
        let normalBg = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white
        }
        let highBg = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(white: 0.50, alpha: 1) : UIColor(white: 0.86, alpha: 1)
        }
        backgroundColor = highlighted ? highBg : normalBg
        titleLabel.textColor = .label
    }
}

// MARK: - 主键盘控制器
final class CustomKeyboardViewController: UIInputViewController {

    private let rimeBridge = RimeBridge.shared()
    private let settings = KeyboardSettings.shared
    private let impactFeedback = UIImpactFeedbackGenerator(style: .light)
    private let mediumFeedback = UIImpactFeedbackGenerator(style: .medium)
    private let selectionFeedback = UISelectionFeedbackGenerator()

    private var mode: KeyboardMode = .pinyin
    private var shiftState: ShiftState = .off
    private var lastShiftTapTime: TimeInterval = 0

    private var currentPreedit: String = ""
    private var currentCandidates: [String] = []
    private var lastShownPasteboardChangeCount: Int = -1
    private var dismissedPasteboardChangeCount: Int = -1
    private var cachedPasteText: String?

    // 删除键长按连删 + 上滑清空 / 下滑恢复状态
    private var backspaceTimer: Timer?
    private var backspaceStartPoint: CGPoint = .zero
    private var backspaceSwipeHandled = false
    private var backspaceSnapshotBefore: String = ""
    private var backspaceSnapshotAfter: String = ""
    private var lastClearedText: String?

    // 空格键触控板状态
    private var isTrackpadMode = false
    private var trackpadLastPoint: CGPoint = .zero
    private var trackpadAccX: CGFloat = 0
    private var trackpadAccY: CGFloat = 0

    // 123 面板中点击后自动跳回拼音主键盘的标点（#+= 面板下全部符号均自动跳回）
    private let numberPanelAutoReturnSymbols: Set<String> = [
        "。", "，", "、", "？", "！", "；", "）", "”", "."
    ]

    // MARK: UI 容器
    private let topBar = UIView()
    private let candidateBar = CandidateBarView()

    private let pasteBannerButton = UIButton(type: .system)
    private let pastePreviewLabel = UILabel()
    private let pasteSubLabel = UILabel()

    private let keyboardContainer = UIView()
    private let pinyinPanel = UIView()
    private let numberPanel = UIView()
    private let symbolPanel = UIView()

    private var letterKeyViews: [String: KeyCapView] = [:]
    private var activeHighlightedKey: KeyCapView?
    private var shiftKeyButton: UIButton!
    private var returnKeyButtons: [UIButton] = []

    private var row1Caps: [KeyCapView] = []
    private var row2Caps: [KeyCapView] = []
    private var row3Caps: [KeyCapView] = []
    private var pinyinRow1View = UIView()
    private var pinyinRow2View = UIView()
    private var pinyinRow3View = UIView()
    private var pinyinBackspaceBtn: UIButton!

    private let settingsOverlay = UIView()

    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        setupKeyboardHeight()
        setupBaseAppearance()
        setupRimeEngine()
        setupTopBar()
        setupKeyboardPanels()
        setupSettingsOverlay()
        refreshReturnKeyAppearance()
        refreshShiftAppearance()
        refreshTopBarState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkPasteboard()
        refreshReturnKeyAppearance()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutPinyinRowsEqually()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        refreshReturnKeyAppearance()
        checkPasteboard()
    }

    // MARK: - 高度与原生磨砂底色
    private func setupKeyboardHeight() {
        let heightConstraint = view.heightAnchor.constraint(equalToConstant: 268)
        heightConstraint.priority = .required - 1
        heightConstraint.isActive = true
    }

    private func setupBaseAppearance() {
        view.backgroundColor = .clear
    }

    private func setupRimeEngine() {
        let sharedDir = Bundle.main.path(forResource: "SharedSupport", ofType: nil)
            ?? (Bundle.main.bundlePath + "/SharedSupport")

        let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first
            ?? NSTemporaryDirectory()
        let userDir = (docDir as NSString).appendingPathComponent("RimeUser")
        try? FileManager.default.createDirectory(atPath: userDir, withIntermediateDirectories: true, attributes: nil)

        rimeBridge.start(withSharedDataDir: sharedDir, userDataDir: userDir)
        applyFuzzySchema()
    }

    // MARK: - 顶部栏
    private func setupTopBar() {
        topBar.backgroundColor = .clear
        topBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topBar)

        candidateBar.translatesAutoresizingMaskIntoConstraints = false
        candidateBar.onSelectCandidate = { [weak self] idx in
            self?.selectCandidate(at: idx)
        }
        topBar.addSubview(candidateBar)

        pasteBannerButton.translatesAutoresizingMaskIntoConstraints = false
        pasteBannerButton.layer.cornerRadius = 11
        pasteBannerButton.layer.cornerCurve = .continuous
        pasteBannerButton.addTarget(self, action: #selector(handlePasteBannerTap), for: .touchUpInside)
        pasteBannerButton.isHidden = true
        topBar.addSubview(pasteBannerButton)

        pastePreviewLabel.font = .systemFont(ofSize: 15, weight: .regular)
        pastePreviewLabel.textColor = .label
        pastePreviewLabel.textAlignment = .center
        pastePreviewLabel.lineBreakMode = .byTruncatingTail
        pastePreviewLabel.translatesAutoresizingMaskIntoConstraints = false

        pasteSubLabel.text = "轻点粘贴"
        pasteSubLabel.font = .systemFont(ofSize: 11, weight: .regular)
        pasteSubLabel.textColor = .secondaryLabel
        pasteSubLabel.textAlignment = .center
        pasteSubLabel.translatesAutoresizingMaskIntoConstraints = false

        let pasteVStack = UIStackView(arrangedSubviews: [pastePreviewLabel, pasteSubLabel])
        pasteVStack.axis = .vertical
        pasteVStack.spacing = 1
        pasteVStack.alignment = .center
        pasteVStack.isUserInteractionEnabled = false
        pasteVStack.translatesAutoresizingMaskIntoConstraints = false
        pasteBannerButton.addSubview(pasteVStack)

        NSLayoutConstraint.activate([
            topBar.topAnchor.constraint(equalTo: view.topAnchor),
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 44),

            candidateBar.topAnchor.constraint(equalTo: topBar.topAnchor),
            candidateBar.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            candidateBar.leadingAnchor.constraint(equalTo: topBar.leadingAnchor),
            candidateBar.trailingAnchor.constraint(equalTo: topBar.trailingAnchor),

            pasteBannerButton.topAnchor.constraint(equalTo: topBar.topAnchor, constant: 2),
            pasteBannerButton.bottomAnchor.constraint(equalTo: topBar.bottomAnchor, constant: -2),
            pasteBannerButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 28),
            pasteBannerButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -28),

            pasteVStack.centerXAnchor.constraint(equalTo: pasteBannerButton.centerXAnchor),
            pasteVStack.centerYAnchor.constraint(equalTo: pasteBannerButton.centerYAnchor),
            pasteVStack.leadingAnchor.constraint(greaterThanOrEqualTo: pasteBannerButton.leadingAnchor, constant: 8),
            pasteVStack.trailingAnchor.constraint(lessThanOrEqualTo: pasteBannerButton.trailingAnchor, constant: -8)
        ])
    }

    // MARK: - 三套键盘面板
    private func setupKeyboardPanels() {
        keyboardContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keyboardContainer)

        NSLayoutConstraint.activate([
            keyboardContainer.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 6),
            keyboardContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4),
            keyboardContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4),
            keyboardContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -9)
        ])

        for panel in [pinyinPanel, numberPanel, symbolPanel] {
            panel.translatesAutoresizingMaskIntoConstraints = false
            keyboardContainer.addSubview(panel)
            NSLayoutConstraint.activate([
                panel.topAnchor.constraint(equalTo: keyboardContainer.topAnchor),
                panel.bottomAnchor.constraint(equalTo: keyboardContainer.bottomAnchor),
                panel.leadingAnchor.constraint(equalTo: keyboardContainer.leadingAnchor),
                panel.trailingAnchor.constraint(equalTo: keyboardContainer.trailingAnchor)
            ])
        }

        buildPinyinPanel()
        buildNumberPanel()
        buildSymbolPanel()
        switchMode(to: .pinyin)
    }

    private func buildPinyinPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 11
        vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        pinyinPanel.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: pinyinPanel.topAnchor),
            vStack.bottomAnchor.constraint(equalTo: pinyinPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: pinyinPanel.leadingAnchor),
            vStack.trailingAnchor.constraint(equalTo: pinyinPanel.trailingAnchor)
        ])

        row1Caps = makeLetterCaps(["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"], into: pinyinRow1View)
        row2Caps = makeLetterCaps(["A", "S", "D", "F", "G", "H", "J", "K", "L"], into: pinyinRow2View)
        row3Caps = makeLetterCaps(["Z", "X", "C", "V", "B", "N", "M"], into: pinyinRow3View)

        shiftKeyButton = makeFunctionButton(title: nil, symbolName: "shift", action: #selector(handleShiftTap))
        pinyinBackspaceBtn = makeBackspaceButton()
        pinyinRow3View.addSubview(shiftKeyButton)
        pinyinRow3View.addSubview(pinyinBackspaceBtn)

        let row4 = makeBottomRow(leftTitle: "123", leftAction: #selector(switchToNumbers), showPinBadge: true, enableSettingsLongPress: true)

        vStack.addArrangedSubview(pinyinRow1View)
        vStack.addArrangedSubview(pinyinRow2View)
        vStack.addArrangedSubview(pinyinRow3View)
        vStack.addArrangedSubview(row4)
    }

    private func makeLetterCaps(_ letters: [String], into container: UIView) -> [KeyCapView] {
        var result: [KeyCapView] = []
        for letter in letters {
            let cap = KeyCapView(title: letter, value: letter.lowercased())
            cap.isUserInteractionEnabled = false
            letterKeyViews[letter.lowercased()] = cap
            container.addSubview(cap)
            result.append(cap)
        }
        return result
    }

    private func layoutPinyinRowsEqually() {
        let totalW = pinyinRow1View.bounds.width
        let h1 = pinyinRow1View.bounds.height
        guard totalW > 0, h1 > 0 else { return }

        let gap: CGFloat = 6
        let keyW = (totalW - gap * 9) / 10.0

        for (i, cap) in row1Caps.enumerated() {
            cap.frame = CGRect(x: CGFloat(i) * (keyW + gap), y: 0, width: keyW, height: h1)
        }

        let h2 = pinyinRow2View.bounds.height
        let row2TotalW = 9 * keyW + 8 * gap
        let row2StartX = (totalW - row2TotalW) * 0.5
        for (i, cap) in row2Caps.enumerated() {
            cap.frame = CGRect(x: row2StartX + CGFloat(i) * (keyW + gap), y: 0, width: keyW, height: h2)
        }

        let h3 = pinyinRow3View.bounds.height
        let row3LettersW = 7 * keyW + 6 * gap
        let row3StartX = (totalW - row3LettersW) * 0.5
        for (i, cap) in row3Caps.enumerated() {
            cap.frame = CGRect(x: row3StartX + CGFloat(i) * (keyW + gap), y: 0, width: keyW, height: h3)
        }

        let sideGap: CGFloat = 12
        let sideBtnW = max(38, row3StartX - sideGap)
        shiftKeyButton.frame = CGRect(x: 0, y: 0, width: sideBtnW, height: h3)
        pinyinBackspaceBtn.frame = CGRect(x: totalW - sideBtnW, y: 0, width: sideBtnW, height: h3)
    }

    // 图4：123 数字与常用标点面板（对齐原生加粗字号与比例）
    private func buildNumberPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 11
        vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        numberPanel.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: numberPanel.topAnchor),
            vStack.bottomAnchor.constraint(equalTo: numberPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: numberPanel.leadingAnchor),
            vStack.trailingAnchor.constraint(equalTo: numberPanel.trailingAnchor)
        ])

        vStack.addArrangedSubview(makeSymbolRow(["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"], fontSize: 23, weight: .regular))
        vStack.addArrangedSubview(makeSymbolRow(["-", "/", ":", ";", "(", ")", "¥", "@", "“", "”"], fontSize: 22.5, weight: .medium))

        let row3 = UIStackView()
        row3.axis = .horizontal
        row3.spacing = 10
        let moreBtn = makeFunctionButton(title: "#+=", symbolName: nil, action: #selector(switchToSymbols))
        let midRow = makeSymbolRow(["。", "，", "、", "？", "！", "."], fontSize: 22.5, weight: .medium)
        let backBtn = makeBackspaceButton()
        row3.addArrangedSubview(moreBtn)
        row3.addArrangedSubview(midRow)
        row3.addArrangedSubview(backBtn)
        moreBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.13).isActive = true
        backBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.13).isActive = true
        vStack.addArrangedSubview(row3)

        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showPinBadge: true, enableSettingsLongPress: false))
    }

    // 图5：#+= 符号面板（对齐原生加粗字号与比例，点击任意符号自动回跳拼音键盘）
    private func buildSymbolPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 11
        vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        symbolPanel.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: symbolPanel.topAnchor),
            vStack.bottomAnchor.constraint(equalTo: symbolPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: symbolPanel.leadingAnchor),
            vStack.trailingAnchor.constraint(equalTo: symbolPanel.trailingAnchor)
        ])

        vStack.addArrangedSubview(makeSymbolRow(["【", "】", "{", "}", "#", "%", "^", "*", "+", "="], fontSize: 22.5, weight: .medium))
        vStack.addArrangedSubview(makeSymbolRow(["_", "—", "\\", "|", "~", "《", "》", "$", "&", "·"], fontSize: 22.5, weight: .medium))

        let row3 = UIStackView()
        row3.axis = .horizontal
        row3.spacing = 10
        let numBtn = makeFunctionButton(title: "123", symbolName: nil, action: #selector(switchToNumbers))
        let midRow = makeSymbolRow(["…", ",", "^^", "?", "!", "’"], fontSize: 22.5, weight: .medium)
        let backBtn = makeBackspaceButton()
        row3.addArrangedSubview(numBtn)
        row3.addArrangedSubview(midRow)
        row3.addArrangedSubview(backBtn)
        numBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.13).isActive = true
        backBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.13).isActive = true
        vStack.addArrangedSubview(row3)

        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showPinBadge: true, enableSettingsLongPress: false))
    }

    private func makeSymbolRow(_ symbols: [String], fontSize: CGFloat, weight: UIFont.Weight) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 6
        stack.distribution = .fillEqually
        for sym in symbols {
            let btn = UIButton(type: .system)
            btn.setTitle(sym, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: fontSize, weight: weight)
            btn.setTitleColor(.label, for: .normal)
            btn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white }
            btn.layer.cornerRadius = 8.5
            btn.layer.cornerCurve = .continuous
            btn.layer.shadowColor = UIColor.black.cgColor
            btn.layer.shadowOpacity = 0.14
            btn.layer.shadowOffset = CGSize(width: 0, height: 1)
            btn.layer.shadowRadius = 0.8
            btn.addTarget(self, action: #selector(handleSymbolTap(_:)), for: .touchUpInside)
            stack.addArrangedSubview(btn)
        }
        return stack
    }

    private func makeBottomRow(leftTitle: String, leftAction: Selector, showPinBadge: Bool, enableSettingsLongPress: Bool) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6

        let leftBtn = makeFunctionButton(title: leftTitle, symbolName: nil, action: leftAction)
        if enableSettingsLongPress {
            let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleOpenSettings(_:)))
            lp.minimumPressDuration = 0.45
            leftBtn.addGestureRecognizer(lp)
        }

        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle(showPinBadge ? "" : "␣", for: .normal)
        spaceBtn.setTitleColor(.label, for: .normal)
        spaceBtn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white }
        spaceBtn.layer.cornerRadius = 8.5
        spaceBtn.layer.cornerCurve = .continuous
        spaceBtn.layer.shadowColor = UIColor.black.cgColor
        spaceBtn.layer.shadowOpacity = 0.14
        spaceBtn.layer.shadowOffset = CGSize(width: 0, height: 1)
        spaceBtn.layer.shadowRadius = 0.8
        spaceBtn.addTarget(self, action: #selector(handleSpaceTap), for: .touchUpInside)

        if showPinBadge {
            let pinLabel = UILabel()
            pinLabel.text = "拼"
            pinLabel.font = .systemFont(ofSize: 12)
            pinLabel.textColor = .tertiaryLabel
            pinLabel.translatesAutoresizingMaskIntoConstraints = false
            spaceBtn.addSubview(pinLabel)
            NSLayoutConstraint.activate([
                pinLabel.trailingAnchor.constraint(equalTo: spaceBtn.trailingAnchor, constant: -9),
                pinLabel.bottomAnchor.constraint(equalTo: spaceBtn.bottomAnchor, constant: -5)
            ])
        }

        let trackpadLongPress = UILongPressGestureRecognizer(target: self, action: #selector(handleSpaceTrackpad(_:)))
        trackpadLongPress.minimumPressDuration = 0.22
        trackpadLongPress.allowableMovement = .greatestFiniteMagnitude
        spaceBtn.addGestureRecognizer(trackpadLongPress)

        let retBtn = makeFunctionButton(title: "换行", symbolName: nil, action: #selector(handleReturnTap))
        returnKeyButtons.append(retBtn)

        row.addArrangedSubview(leftBtn)
        row.addArrangedSubview(spaceBtn)
        row.addArrangedSubview(retBtn)

        leftBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.22).isActive = true
        retBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.23).isActive = true
        return row
    }

    private func functionKeyBackgroundColor() -> UIColor {
        return UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(white: 0.25, alpha: 0.92)
                : UIColor(white: 0.97, alpha: 0.92)
        }
    }

    private func makeFunctionButton(title: String?, symbolName: String?, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        if let title = title {
            btn.setTitle(title, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        }
        if let symbolName = symbolName {
            let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: .regular)
            btn.setImage(UIImage(systemName: symbolName, withConfiguration: cfg), for: .normal)
        }
        btn.tintColor = .label
        btn.setTitleColor(.label, for: .normal)
        btn.backgroundColor = functionKeyBackgroundColor()
        btn.layer.cornerRadius = 8.5
        btn.layer.cornerCurve = .continuous
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOpacity = 0.14
        btn.layer.shadowOffset = CGSize(width: 0, height: 1)
        btn.layer.shadowRadius = 0.8
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }

    private func makeBackspaceButton() -> UIButton {
        let btn = makeFunctionButton(title: nil, symbolName: "delete.left", action: #selector(handleBackspaceTap))
        let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleBackspaceLongPress(_:)))
        lp.minimumPressDuration = 0.30
        lp.allowableMovement = .greatestFiniteMagnitude
        btn.addGestureRecognizer(lp)
        return btn
    }

    // MARK: - 删除键长按连删 + 上滑清空 / 下滑恢复
    @objc private func handleBackspaceLongPress(_ gesture: UILongPressGestureRecognizer) {
        let loc = gesture.location(in: view)
        switch gesture.state {
        case .began:
            backspaceStartPoint = loc
            backspaceSwipeHandled = false
            // 在连删前先完整快照当前文本框内容，确保上滑清空时可完整保留恢复数据
            backspaceSnapshotBefore = textDocumentProxy.documentContextBeforeInput ?? ""
            backspaceSnapshotAfter = textDocumentProxy.documentContextAfterInput ?? ""
            mediumFeedback.prepare()

            backspaceTimer?.invalidate()
            backspaceTimer = Timer.scheduledTimer(withTimeInterval: 0.09, repeats: true) { [weak self] _ in
                guard let self = self, !self.backspaceSwipeHandled else { return }
                self.performBackspace()
            }

        case .changed:
            guard !backspaceSwipeHandled else { return }
            let dy = loc.y - backspaceStartPoint.y
            if dy <= -28 {
                // 上滑：清空整个输入框文字
                backspaceSwipeHandled = true
                backspaceTimer?.invalidate()
                backspaceTimer = nil
                clearAllTextInInputBox()
            } else if dy >= 28 {
                // 下滑：恢复刚清空的文字
                backspaceSwipeHandled = true
                backspaceTimer?.invalidate()
                backspaceTimer = nil
                restoreClearedText()
            }

        case .ended, .cancelled, .failed:
            backspaceTimer?.invalidate()
            backspaceTimer = nil
            backspaceSwipeHandled = false

        default:
            break
        }
    }

    private func clearAllTextInInputBox() {
        mediumFeedback.impactOccurred()

        // 1. 先清理未上屏的拼音编码
        if !currentPreedit.isEmpty {
            bridgeClearComposition()
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textDocumentProxy.unmarkText()
            currentPreedit = ""
            currentCandidates = []
            refreshTopBarState()
            refreshShiftAppearance()
        }

        // 2. 保存清空前的完整文本，供下滑恢复使用
        let liveBefore = textDocumentProxy.documentContextBeforeInput ?? ""
        let liveAfter = textDocumentProxy.documentContextAfterInput ?? ""
        let snapFull = backspaceSnapshotBefore + backspaceSnapshotAfter
        let liveFull = liveBefore + liveAfter
        let textToSave = snapFull.count >= liveFull.count ? snapFull : liveFull
        if !textToSave.isEmpty {
            lastClearedText = textToSave
        }

        // 3. 若光标后方仍有文字，先移动光标至末尾再全部删除
        if !liveAfter.isEmpty {
            textDocumentProxy.adjustTextPosition(byCharacterOffset: liveAfter.count)
        }
        var guardCount = 0
        while let before = textDocumentProxy.documentContextBeforeInput, !before.isEmpty, guardCount < 500 {
            textDocumentProxy.deleteBackward()
            guardCount += 1
        }
    }

    private func restoreClearedText() {
        guard let saved = lastClearedText, !saved.isEmpty else { return }
        mediumFeedback.impactOccurred()
        textDocumentProxy.insertText(saved)
        lastClearedText = nil
    }

    // MARK: - 空格键触控板（按住上下左右移动光标）
    @objc private func handleSpaceTrackpad(_ gesture: UILongPressGestureRecognizer) {
        let loc = gesture.location(in: view)
        switch gesture.state {
        case .began:
            isTrackpadMode = true
            trackpadLastPoint = loc
            trackpadAccX = 0
            trackpadAccY = 0
            impactFeedback.impactOccurred()
            selectionFeedback.prepare()
            setTrackpadVisualState(active: true)

        case .changed:
            guard isTrackpadMode else { return }
            let dx = loc.x - trackpadLastPoint.x
            let dy = loc.y - trackpadLastPoint.y
            trackpadLastPoint = loc

            trackpadAccX += dx
            trackpadAccY += dy

            let stepX: CGFloat = 12
            let stepY: CGFloat = 24

            if abs(trackpadAccX) >= stepX {
                let steps = Int(trackpadAccX / stepX)
                trackpadAccX -= CGFloat(steps) * stepX
                moveCursorHorizontally(steps: steps)
                selectionFeedback.selectionChanged()
            }

            if abs(trackpadAccY) >= stepY {
                let lines = Int(trackpadAccY / stepY)
                trackpadAccY -= CGFloat(lines) * stepY
                moveCursorVertically(lines: lines)
                selectionFeedback.selectionChanged()
            }

        case .ended, .cancelled, .failed:
            isTrackpadMode = false
            setTrackpadVisualState(active: false)
        default:
            break
        }
    }

    private func setTrackpadVisualState(active: Bool) {
        let targetAlpha: CGFloat = active ? 0.35 : 1.0
        UIView.animate(withDuration: 0.15) {
            for cap in self.letterKeyViews.values {
                cap.titleLabel.alpha = targetAlpha
            }
        }
    }

    private func moveCursorHorizontally(steps: Int) {
        guard steps != 0 else { return }
        if !currentPreedit.isEmpty {
            let key: Int32 = steps < 0 ? 0xFF51 : 0xFF53
            for _ in 0..<abs(steps) {
                _ = bridgeProcessKey(key)
            }
            syncStateFromRime()
        } else {
            textDocumentProxy.adjustTextPosition(byCharacterOffset: steps)
        }
    }

    private func moveCursorVertically(lines: Int) {
        guard lines != 0, currentPreedit.isEmpty else { return }
        let fallbackLineChars = 18
        if lines < 0 {
            for _ in 0..<abs(lines) {
                let before = textDocumentProxy.documentContextBeforeInput ?? ""
                guard !before.isEmpty else { break }
                if let lastNL = before.lastIndex(of: "\n") {
                    let distToLineStart = before.distance(from: lastNL, to: before.endIndex)
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: -max(1, distToLineStart))
                } else {
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: -min(fallbackLineChars, before.count))
                }
            }
        } else {
            for _ in 0..<lines {
                let after = textDocumentProxy.documentContextAfterInput ?? ""
                guard !after.isEmpty else { break }
                if let nextNL = after.firstIndex(of: "\n") {
                    let distToNextLine = after.distance(from: after.startIndex, to: nextNL) + 1
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: max(1, distToNextLine))
                } else {
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: min(fallbackLineChars, after.count))
                }
            }
        }
    }

    // MARK: - 拼音区触控拦截（动态按键区与邻键纠错）
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, settingsOverlay.isHidden, let touch = touches.first else { return }
        updateHighlight(for: touch)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, settingsOverlay.isHidden, let touch = touches.first else { return }
        updateHighlight(for: touch)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, settingsOverlay.isHidden, let touch = touches.first else {
            clearHighlight()
            return
        }
        defer { clearHighlight() }

        let pt = touch.location(in: pinyinPanel)
        guard let result = resolveTouchInPinyinPanel(at: pt) else { return }
        triggerFeedback()
        handleLetterInput(primary: result.primary, fallback: result.fallback)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        clearHighlight()
    }

    private func resolveTouchInPinyinPanel(at point: CGPoint) -> PinyinTouchCorrector.HitResult? {
        var frames: [String: CGRect] = [:]
        var unionRect = CGRect.null
        for (letter, cap) in letterKeyViews {
            let rect = cap.convert(cap.bounds, to: pinyinPanel)
            frames[letter] = rect
            unionRect = unionRect.union(rect)
        }
        guard unionRect.insetBy(dx: -4, dy: -4).contains(point) else { return nil }

        return PinyinTouchCorrector.resolveKey(
            at: point,
            keyFrames: frames,
            currentPreedit: currentPreedit,
            dynamicHitboxEnabled: settings.dynamicHitboxEnabled
        )
    }

    private func updateHighlight(for touch: UITouch) {
        let pt = touch.location(in: pinyinPanel)
        let hit = resolveTouchInPinyinPanel(at: pt)
        let targetView = hit.flatMap { letterKeyViews[$0.primary] }
        if activeHighlightedKey !== targetView {
            activeHighlightedKey?.updateAppearance(highlighted: false)
            targetView?.updateAppearance(highlighted: true)
            activeHighlightedKey = targetView
        }
    }

    private func clearHighlight() {
        activeHighlightedKey?.updateAppearance(highlighted: false)
        activeHighlightedKey = nil
    }

    // MARK: - 字母输入与 Shift 大小写 / 分词逻辑
    private func handleLetterInput(primary: String, fallback: String?) {
        // 闲置状态下若激活了 Shift（单次大写或双击锁定），直接输出大写字母
        if currentPreedit.isEmpty && shiftState != .off {
            textDocumentProxy.insertText(primary.uppercased())
            if shiftState == .single {
                shiftState = .off
                refreshShiftAppearance()
            }
            return
        }

        let wasEmpty = currentPreedit.isEmpty
        guard let ascii = primary.unicodeScalars.first?.value else { return }

        _ = bridgeProcessKey(Int32(ascii))
        syncStateFromRime()

        if settings.adjacentCorrectionEnabled,
           currentCandidates.isEmpty,
           !(wasEmpty && settings.skipFirstKeyCorrection),
           let alt = fallback,
           let altAscii = alt.unicodeScalars.first?.value {
            _ = bridgeProcessKey(0xFF08)
            _ = bridgeProcessKey(Int32(altAscii))
            syncStateFromRime()
            if currentCandidates.isEmpty {
                _ = bridgeProcessKey(0xFF08)
                _ = bridgeProcessKey(Int32(ascii))
                syncStateFromRime()
            }
        }
    }

    @objc private func handleShiftTap() {
        triggerFeedback()
        if !currentPreedit.isEmpty {
            // 正在输入拼音时：Shift 担任分词键
            _ = bridgeProcessKey(0x27)
            syncStateFromRime()
            return
        }

        // 未输入拼音时：单击一次大写，双击锁定大写，再单击取消
        let now = CACurrentMediaTime()
        switch shiftState {
        case .locked:
            shiftState = .off
        case .single:
            if (now - lastShiftTapTime) < 0.35 {
                shiftState = .locked
            } else {
                shiftState = .off
            }
        case .off:
            shiftState = .single
        }
        lastShiftTapTime = now
        refreshShiftAppearance()
    }

    @objc private func handleSpaceTap() {
        guard !isTrackpadMode else { return }
        triggerFeedback()
        if !currentPreedit.isEmpty {
            selectCandidate(at: 0)
        } else {
            textDocumentProxy.insertText(" ")
            if mode != .pinyin {
                switchMode(to: .pinyin)
            }
        }
    }

    @objc private func handleReturnTap() {
        triggerFeedback()
        if !currentPreedit.isEmpty {
            let raw = currentPreedit.replacingOccurrences(of: " ", with: "")
            bridgeClearComposition()
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textDocumentProxy.unmarkText()
            textDocumentProxy.insertText(raw)
            currentPreedit = ""
            currentCandidates = []
            refreshTopBarState()
            refreshShiftAppearance()
        } else {
            textDocumentProxy.insertText("\n")
        }
    }

    @objc private func handleBackspaceTap() {
        triggerFeedback()
        performBackspace()
    }

    private func performBackspace() {
        if !currentPreedit.isEmpty {
            _ = bridgeProcessKey(0xFF08)
            syncStateFromRime()
        } else {
            textDocumentProxy.deleteBackward()
        }
    }

    @objc private func handleSymbolTap(_ sender: UIButton) {
        guard let sym = sender.title(for: .normal) else { return }
        triggerFeedback()
        if !currentPreedit.isEmpty {
            selectCandidate(at: 0)
        }
        textDocumentProxy.insertText(sym)
        // #+= 符号键盘点击任意符号均自动跳回拼音键盘；123 面板仅标点自动跳回
        if mode == .symbols || numberPanelAutoReturnSymbols.contains(sym) {
            switchMode(to: .pinyin)
        }
    }

    // MARK: - 同步 Rime 状态（含精确内嵌光标位置）
    private func syncStateFromRime() {
        if let committed = bridgeGetCommitText(), !committed.isEmpty {
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textDocumentProxy.unmarkText()
            textDocumentProxy.insertText(committed)
        }

        currentPreedit = bridgeGetPreedit()
        currentCandidates = bridgeGetCandidates()

        if currentPreedit.isEmpty {
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textDocumentProxy.unmarkText()
        } else {
            // 将 Rime 当前真实光标位置同步到系统输入框（修复图2 移动光标不显示问题）
            let caretPos = bridgeGetCaretPos()
            let safeLoc = max(0, min(caretPos, currentPreedit.utf16.count))
            textDocumentProxy.setMarkedText(currentPreedit, selectedRange: NSRange(location: safeLoc, length: 0))
        }

        refreshTopBarState()
        refreshShiftAppearance()
    }

    private func selectCandidate(at index: Int) {
        guard index < currentCandidates.count else { return }
        triggerFeedback()
        bridgeSelectCandidate(at: index)
        syncStateFromRime()
    }

    private func refreshTopBarState() {
        let isComposing = !currentPreedit.isEmpty || !currentCandidates.isEmpty
        if isComposing {
            pasteBannerButton.isHidden = true
            candidateBar.isHidden = false
            candidateBar.update(candidates: currentCandidates)
        } else {
            candidateBar.isHidden = true
            updatePasteBannerVisibility()
        }
    }

    private func refreshShiftAppearance() {
        let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: .regular)
        if !currentPreedit.isEmpty {
            shiftKeyButton.setImage(nil, for: .normal)
            shiftKeyButton.setTitle("分词", for: .normal)
            shiftKeyButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
            shiftKeyButton.backgroundColor = functionKeyBackgroundColor()
            shiftKeyButton.tintColor = .label
            return
        }

        shiftKeyButton.setTitle(nil, for: .normal)
        switch shiftState {
        case .off:
            shiftKeyButton.setImage(UIImage(systemName: "shift", withConfiguration: cfg), for: .normal)
            shiftKeyButton.backgroundColor = functionKeyBackgroundColor()
            shiftKeyButton.tintColor = .label
        case .single:
            shiftKeyButton.setImage(UIImage(systemName: "shift.fill", withConfiguration: cfg), for: .normal)
            shiftKeyButton.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.55, alpha: 1) : .white }
            shiftKeyButton.tintColor = .label
        case .locked:
            shiftKeyButton.setImage(UIImage(systemName: "capslock.fill", withConfiguration: cfg), for: .normal)
            shiftKeyButton.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.55, alpha: 1) : .white }
            shiftKeyButton.tintColor = .label
        }
    }

    private func refreshReturnKeyAppearance() {
        let type = textDocumentProxy.returnKeyType ?? .default
        let title: String
        let isBlue: Bool
        switch type {
        case .send: title = "发送"; isBlue = true
        case .search: title = "搜索"; isBlue = true
        case .go: title = "前往"; isBlue = true
        case .done: title = "完成"; isBlue = true
        default: title = "换行"; isBlue = false
        }
        for btn in returnKeyButtons {
            btn.setTitle(title, for: .normal)
            if isBlue {
                btn.backgroundColor = .systemBlue
                btn.setTitleColor(.white, for: .normal)
            } else {
                btn.backgroundColor = functionKeyBackgroundColor()
                btn.setTitleColor(.label, for: .normal)
            }
        }
    }

    // MARK: - 剪贴板粘贴框
    private func checkPasteboard() {
        guard hasFullAccess else { return }
        let pb = UIPasteboard.general
        let count = pb.changeCount
        if count != lastShownPasteboardChangeCount && count != dismissedPasteboardChangeCount {
            if pb.hasStrings, let str = pb.string?.trimmingCharacters(in: .whitespacesAndNewlines), !str.isEmpty {
                cachedPasteText = str
                lastShownPasteboardChangeCount = count
            } else {
                cachedPasteText = nil
            }
        }
        updatePasteBannerVisibility()
    }

    private func updatePasteBannerVisibility() {
        guard currentPreedit.isEmpty, currentCandidates.isEmpty,
              let text = cachedPasteText,
              dismissedPasteboardChangeCount != lastShownPasteboardChangeCount else {
            pasteBannerButton.isHidden = true
            return
        }
        pastePreviewLabel.text = text.replacingOccurrences(of: "\n", with: " ")
        pasteBannerButton.isHidden = false
    }

    @objc private func handlePasteBannerTap() {
        guard let text = cachedPasteText else { return }
        triggerFeedback()
        textDocumentProxy.insertText(text)
        dismissedPasteboardChangeCount = lastShownPasteboardChangeCount
        pasteBannerButton.isHidden = true
    }

    // MARK: - 面板切换
    private func switchMode(to newMode: KeyboardMode) {
        mode = newMode
        pinyinPanel.isHidden = (newMode != .pinyin)
        numberPanel.isHidden = (newMode != .numbers)
        symbolPanel.isHidden = (newMode != .symbols)
    }

    @objc private func switchToPinyin() { triggerFeedback(); switchMode(to: .pinyin) }
    @objc private func switchToNumbers() { triggerFeedback(); switchMode(to: .numbers) }
    @objc private func switchToSymbols() { triggerFeedback(); switchMode(to: .symbols) }

    // MARK: - 内置极简设置面板（长按 123 呼出）
    private func setupSettingsOverlay() {
        settingsOverlay.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.14, alpha: 0.96) : UIColor(white: 0.96, alpha: 0.96) }
        settingsOverlay.isHidden = true
        settingsOverlay.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(settingsOverlay)

        NSLayoutConstraint.activate([
            settingsOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            settingsOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            settingsOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            settingsOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        settingsOverlay.addSubview(stack)

        let header = UIStackView()
        header.axis = .horizontal
        let titleLbl = UILabel()
        titleLbl.text = "键盘设置（长按 123 呼出）"
        titleLbl.font = .systemFont(ofSize: 16, weight: .semibold)
        let closeBtn = UIButton(type: .system)
        closeBtn.setTitle("完成", for: .normal)
        closeBtn.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        closeBtn.addTarget(self, action: #selector(closeSettings), for: .touchUpInside)
        header.addArrangedSubview(titleLbl)
        header.addArrangedSubview(closeBtn)
        stack.addArrangedSubview(header)

        stack.addArrangedSubview(makeToggleRow("模糊音（白霜拼音模糊音方案）", isOn: settings.fuzzyPinyinEnabled, action: #selector(toggleFuzzy(_:))))
        stack.addArrangedSubview(makeToggleRow("动态按键区（合法拼音吸附）", isOn: settings.dynamicHitboxEnabled, action: #selector(toggleDynamic(_:))))
        stack.addArrangedSubview(makeToggleRow("邻键纠错（无候选自动试邻键）", isOn: settings.adjacentCorrectionEnabled, action: #selector(toggleAdjacent(_:))))
        stack.addArrangedSubview(makeToggleRow("首键不参与纠错", isOn: settings.skipFirstKeyCorrection, action: #selector(toggleSkipFirst(_:))))

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: settingsOverlay.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: settingsOverlay.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: settingsOverlay.trailingAnchor, constant: -20)
        ])
    }

    private func makeToggleRow(_ title: String, isOn: Bool, action: Selector) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .center
        let lbl = UILabel()
        lbl.text = title
        lbl.font = .systemFont(ofSize: 15)
        let sw = UISwitch()
        sw.isOn = isOn
        sw.addTarget(self, action: action, for: .valueChanged)
        row.addArrangedSubview(lbl)
        row.addArrangedSubview(sw)
        return row
    }

    @objc private func handleOpenSettings(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        impactFeedback.impactOccurred()
        settingsOverlay.isHidden = false
    }

    @objc private func closeSettings() { settingsOverlay.isHidden = true }

    @objc private func toggleFuzzy(_ sender: UISwitch) {
        settings.fuzzyPinyinEnabled = sender.isOn
        applyFuzzySchema()
    }

    @objc private func toggleDynamic(_ sender: UISwitch) { settings.dynamicHitboxEnabled = sender.isOn }
    @objc private func toggleAdjacent(_ sender: UISwitch) { settings.adjacentCorrectionEnabled = sender.isOn }
    @objc private func toggleSkipFirst(_ sender: UISwitch) { settings.skipFirstKeyCorrection = sender.isOn }

    private func triggerFeedback() {
        impactFeedback.impactOccurred()
        AudioServicesPlaySystemSound(1104)
    }

    // MARK: - RimeBridge 适配层
    private func applyFuzzySchema() {
        let schemaId = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
        _ = rimeBridge.selectSchema(schemaId)
    }

    private func bridgeProcessKey(_ keyCode: Int32) -> Bool {
        return rimeBridge.processKey(keyCode, modifiers: 0)
    }

    private func bridgeGetPreedit() -> String {
        return rimeBridge.preeditText() ?? ""
    }

    private func bridgeGetCaretPos() -> Int {
        return rimeBridge.caretPosition()
    }

    private func bridgeGetCandidates() -> [String] {
        return rimeBridge.candidates()
    }

    private func bridgeGetCommitText() -> String? {
        return rimeBridge.consumeCommitText()
    }

    private func bridgeSelectCandidate(at index: Int) {
        _ = rimeBridge.selectCandidate(at: index)
    }

    private func bridgeClearComposition() {
        rimeBridge.clearComposition()
    }
}
