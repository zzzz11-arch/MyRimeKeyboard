import UIKit
import AudioToolbox

// MARK: - 键盘设置存储（存储在键盘沙盒 UserDefaults，免 App Groups）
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
    /// 拼音合法后继字母表（用于动态按键区热区加权）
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
        "e": ["i", "n", "r", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "y", "w"],
        "i": ["a", "e", "o", "u", "n", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"],
        "o": ["u", "n", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"],
        "u": ["a", "o", "e", "i", "n", "b", "p", "m", "f", "d", "t", "l", "g", "k", "h", "j", "q", "x", "z", "c", "s", "r", "y", "w"]
    ]

    struct HitResult {
        let primary: String      // 首选小写字母
        let fallback: String?    // 次近物理邻键（用于邻键纠错）
    }

    /// 根据触控点与各字母键中心距离，结合当前拼音前缀计算首选键与备选邻键
    static func resolveKey(
        at point: CGPoint,
        keyFrames: [String: CGRect],
        currentPreedit: String,
        dynamicHitboxEnabled: Bool
    ) -> HitResult? {
        guard !keyFrames.isEmpty else { return nil }

        let cleaned = currentPreedit.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "'", with: "").lowercased()
        let lastChar = cleaned.last
        let preferredNext: Set<Character> = lastChar.flatMap { validNextLetters[$0] } ?? []

        var scored: [(key: String, score: CGFloat, rawDist: CGFloat)] = []

        for (letter, frame) in keyFrames {
            let center = CGPoint(x: frame.midX, y: frame.midY)
            let dx = point.x - center.x
            let dy = point.y - center.y
            let rawDist = hypot(dx, dy)

            var score = rawDist
            // 动态按键区：对合法后继拼音字母给予 20% 距离吸附加成
            if dynamicHitboxEnabled, let ch = letter.lowercased().first, preferredNext.contains(ch) {
                score *= 0.80
            }
            scored.append((letter.lowercased(), score, rawDist))
        }

        scored.sort { $0.score < $1.score }
        guard let best = scored.first else { return nil }

        // 仅当次近键与触控点距离在合理邻键阈值内（约 1.35 倍键宽）才作为纠错候选
        let sampleWidth = keyFrames.values.first?.width ?? 36
        let fallbackKey: String?
        if scored.count > 1 && scored[1].rawDist <= sampleWidth * 1.35 {
            fallbackKey = scored[1].key
        } else {
            fallbackKey = nil
        }

        return HitResult(primary: best.key, fallback: fallbackKey)
    }
}

// MARK: - 键盘面板模式
private enum KeyboardMode {
    case pinyin
    case numbers    // 图3: 123 面板
    case symbols    // 图4: #+= 面板
}

// MARK: - 自定义按键视觉控件（iOS 原生圆角与阴影）
private final class KeyCapView: UIView {
    let titleLabel = UILabel()
    let subLabel = UILabel()
    var keyValue: String = ""

    private let isFunctionKey: Bool

    init(title: String, value: String? = nil, isFunctionKey: Bool = false) {
        self.isFunctionKey = isFunctionKey
        super.init(frame: .zero)
        self.keyValue = value ?? title

        layer.cornerRadius = 5.5
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.28
        layer.shadowOffset = CGSize(width: 0, height: 1)
        layer.shadowRadius = 0.4

        titleLabel.text = title
        titleLabel.textAlignment = .center
        titleLabel.font = isFunctionKey ? .systemFont(ofSize: 16, weight: .regular) : .systemFont(ofSize: 22, weight: .regular)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)

        subLabel.font = .systemFont(ofSize: 11, weight: .regular)
        subLabel.textColor = .secondaryLabel
        subLabel.translatesAutoresizingMaskIntoConstraints = false
        subLabel.isHidden = true
        addSubview(subLabel)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            subLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),
            subLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -3)
        ])

        updateAppearance(highlighted: false)
    }

    required init?(coder: NSCoder) { fatalError() }

    func updateAppearance(highlighted: Bool, accentBlue: Bool = false) {
        if accentBlue {
            backgroundColor = highlighted ? UIColor.systemBlue.withAlphaComponent(0.75) : UIColor.systemBlue
            titleLabel.textColor = .white
            return
        }

        let normalBg: UIColor
        let highBg: UIColor
        if isFunctionKey {
            normalBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.27, alpha: 1) : UIColor(red: 0.67, green: 0.70, blue: 0.74, alpha: 1) }
            highBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.42, alpha: 1) : .white }
        } else {
            normalBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.40, alpha: 1) : .white }
            highBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.55, alpha: 1) : UIColor(white: 0.85, alpha: 1) }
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
    private let selectionFeedback = UISelectionFeedbackGenerator()

    private var mode: KeyboardMode = .pinyin
    private var currentPreedit: String = ""
    private var currentCandidates: [String] = []
    private var lastShownPasteboardChangeCount: Int = -1
    private var dismissedPasteboardChangeCount: Int = -1
    private var cachedPasteText: String?

    private var backspaceTimer: Timer?
    private var spacePanAccumulator: CGFloat = 0

    // 点击后自动跳回拼音主键盘的符号集合（与 iOS 原生中文键盘习惯一致）
    private let autoReturnSymbols: Set<String> = [
        "。", "，", "、", "？", "！", "；", "）", "”",
        "】", "》", "’", "…", "?", "!", ","
    ]

    // MARK: UI 容器
    private let topBar = UIView()
    private let candidateScrollView = UIScrollView()
    private let candidateStack = UIStackView()

    // 图1 样式居中粘贴横幅
    private let pasteBannerButton = UIButton(type: .system)
    private let pastePreviewLabel = UILabel()
    private let pasteSubLabel = UILabel()

    // 键盘区容器
    private let keyboardContainer = UIView()
    private let pinyinPanel = UIView()
    private let numberPanel = UIView()
    private let symbolPanel = UIView()

    // 拼音主键盘字母键引用（用于动态热区与邻键纠错坐标计算）
    private var letterKeyViews: [String: KeyCapView] = [:]
    private var activeHighlightedKey: KeyCapView?
    private var shiftKeyButton: UIButton!
    private var returnKeyButtons: [UIButton] = []

    // 内置极简设置面板（长按 123 呼出）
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
        refreshTopBarState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkPasteboard()
        refreshReturnKeyAppearance()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        refreshReturnKeyAppearance()
        checkPasteboard()
    }

    // MARK: - 布局与外观
    private func setupKeyboardHeight() {
        let heightConstraint = view.heightAnchor.constraint(equalToConstant: 260)
        heightConstraint.priority = .required - 1
        heightConstraint.isActive = true
    }

    private func setupBaseAppearance() {
        view.backgroundColor = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(red: 0.17, green: 0.17, blue: 0.18, alpha: 1)
                : UIColor(red: 0.82, green: 0.84, blue: 0.86, alpha: 1)
        }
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


    private func setupTopBar() {
        topBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topBar)

        // 候选词横向滚动栏
        candidateScrollView.showsHorizontalScrollIndicator = false
        candidateScrollView.translatesAutoresizingMaskIntoConstraints = false
        topBar.addSubview(candidateScrollView)

        candidateStack.axis = .horizontal
        candidateStack.spacing = 14
        candidateStack.alignment = .center
        candidateStack.translatesAutoresizingMaskIntoConstraints = false
        candidateScrollView.addSubview(candidateStack)

        // 图1 居中双行粘贴框
        pasteBannerButton.translatesAutoresizingMaskIntoConstraints = false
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

            candidateScrollView.topAnchor.constraint(equalTo: topBar.topAnchor),
            candidateScrollView.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            candidateScrollView.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 10),
            candidateScrollView.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -10),

            candidateStack.topAnchor.constraint(equalTo: candidateScrollView.topAnchor),
            candidateStack.bottomAnchor.constraint(equalTo: candidateScrollView.bottomAnchor),
            candidateStack.leadingAnchor.constraint(equalTo: candidateScrollView.leadingAnchor),
            candidateStack.trailingAnchor.constraint(equalTo: candidateScrollView.trailingAnchor),
            candidateStack.heightAnchor.constraint(equalTo: candidateScrollView.heightAnchor),

            pasteBannerButton.topAnchor.constraint(equalTo: topBar.topAnchor, constant: 2),
            pasteBannerButton.bottomAnchor.constraint(equalTo: topBar.bottomAnchor, constant: -2),
            pasteBannerButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 28),
            pasteBannerButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -28),

            pasteVStack.centerXAnchor.constraint(equalTo: pasteBannerButton.centerXAnchor),
            pasteVStack.centerYAnchor.constraint(equalTo: pasteBannerButton.centerYAnchor),
            pasteVStack.leadingAnchor.constraint(greaterThanOrEqualTo: pasteBannerButton.leadingAnchor),
            pasteVStack.trailingAnchor.constraint(lessThanOrEqualTo: pasteBannerButton.trailingAnchor)
        ])
    }

    // MARK: - 三套键盘面板搭建
    private func setupKeyboardPanels() {
        keyboardContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keyboardContainer)

        NSLayoutConstraint.activate([
            keyboardContainer.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 4),
            keyboardContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 3),
            keyboardContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -3),
            keyboardContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -4)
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
        vStack.spacing = 10
        vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        pinyinPanel.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: pinyinPanel.topAnchor),
            vStack.bottomAnchor.constraint(equalTo: pinyinPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: pinyinPanel.leadingAnchor),
            vStack.trailingAnchor.constraint(equalTo: pinyinPanel.trailingAnchor)
        ])

        // 第 1 行：Q W E R T Y U I O P（全大写）
        let row1 = makeLetterRow(["Q", "W", "E", "R", "T", "Y", "U", "I", "O", "P"])
        vStack.addArrangedSubview(row1)

        // 第 2 行：A S D F G H J K L（左右各缩进半键，还原 iOS 比例）
        let row2Container = UIView()
        let row2 = makeLetterRow(["A", "S", "D", "F", "G", "H", "J", "K", "L"])
        row2.translatesAutoresizingMaskIntoConstraints = false
        row2Container.addSubview(row2)
        NSLayoutConstraint.activate([
            row2.topAnchor.constraint(equalTo: row2Container.topAnchor),
            row2.bottomAnchor.constraint(equalTo: row2Container.bottomAnchor),
            row2.widthAnchor.constraint(equalTo: row2Container.widthAnchor, multiplier: 0.90),
            row2.centerXAnchor.constraint(equalTo: row2Container.centerXAnchor)
        ])
        vStack.addArrangedSubview(row2Container)

        // 第 3 行：Shift(打字时作分词键) + Z X C V B N M + 退格
        let row3 = UIStackView()
        row3.axis = .horizontal
        row3.spacing = 6

        shiftKeyButton = makeFunctionButton(title: "⇧", action: #selector(handleShiftTap))
        let zToM = makeLetterRow(["Z", "X", "C", "V", "B", "N", "M"])
        let backspaceBtn = makeBackspaceButton()

        row3.addArrangedSubview(shiftKeyButton)
        row3.addArrangedSubview(zToM)
        row3.addArrangedSubview(backspaceBtn)

        shiftKeyButton.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.13).isActive = true
        backspaceBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.13).isActive = true
        vStack.addArrangedSubview(row3)

        // 第 4 行：123（长按进设置） + 空格（带“拼”角标，滑动移光标） + 换行/发送（无表情、无中英）
        let row4 = makeBottomRow(leftTitle: "123", leftAction: #selector(switchToNumbers), showPinBadge: true, enableSettingsLongPress: true)
        vStack.addArrangedSubview(row4)
    }

    private func makeLetterRow(_ letters: [String]) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 6
        stack.distribution = .fillEqually
        for letter in letters {
            let cap = KeyCapView(title: letter, value: letter.lowercased(), isFunctionKey: false)
            cap.isUserInteractionEnabled = false // 统一由 pinyinPanel 拦截触控实现动态热区
            letterKeyViews[letter.lowercased()] = cap
            stack.addArrangedSubview(cap)
        }
        return stack
    }

    // 图3：123 数字与常用标点面板
    private func buildNumberPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 10
        vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        numberPanel.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: numberPanel.topAnchor),
            vStack.bottomAnchor.constraint(equalTo: numberPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: numberPanel.leadingAnchor),
            vStack.trailingAnchor.constraint(equalTo: numberPanel.trailingAnchor)
        ])

        vStack.addArrangedSubview(makeSymbolRow(["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]))
        vStack.addArrangedSubview(makeSymbolRow(["-", "/", ":", ";", "(", ")", "¥", "@", "“", "”"]))

        let row3 = UIStackView()
        row3.axis = .horizontal
        row3.spacing = 6
        let moreBtn = makeFunctionButton(title: "#+=", action: #selector(switchToSymbols))
        let midRow = makeSymbolRow(["。", "，", "、", "？", "！", "."])
        let backBtn = makeBackspaceButton()
        row3.addArrangedSubview(moreBtn)
        row3.addArrangedSubview(midRow)
        row3.addArrangedSubview(backBtn)
        moreBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.14).isActive = true
        backBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.14).isActive = true
        vStack.addArrangedSubview(row3)

        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showPinBadge: true, enableSettingsLongPress: false))
    }

    // 图4：#+= 更多符号面板
    private func buildSymbolPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 10
        vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        symbolPanel.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: symbolPanel.topAnchor),
            vStack.bottomAnchor.constraint(equalTo: symbolPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: symbolPanel.leadingAnchor),
            vStack.trailingAnchor.constraint(equalTo: symbolPanel.trailingAnchor)
        ])

        vStack.addArrangedSubview(makeSymbolRow(["【", "】", "{", "}", "#", "%", "^", "*", "+", "="]))
        vStack.addArrangedSubview(makeSymbolRow(["_", "—", "\\", "|", "~", "《", "》", "`", "&", "·"]))

        let row3 = UIStackView()
        row3.axis = .horizontal
        row3.spacing = 6
        let numBtn = makeFunctionButton(title: "123", action: #selector(switchToNumbers))
        let midRow = makeSymbolRow(["…", ",", ".", "?", "!", "‘", "’"])
        let backBtn = makeBackspaceButton()
        row3.addArrangedSubview(numBtn)
        row3.addArrangedSubview(midRow)
        row3.addArrangedSubview(backBtn)
        numBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.14).isActive = true
        backBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.14).isActive = true
        vStack.addArrangedSubview(row3)

        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showPinBadge: false, enableSettingsLongPress: false))
    }

    private func makeSymbolRow(_ symbols: [String]) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 6
        stack.distribution = .fillEqually
        for sym in symbols {
            let btn = UIButton(type: .system)
            btn.setTitle(sym, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 20, weight: .regular)
            btn.setTitleColor(.label, for: .normal)
            btn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.40, alpha: 1) : .white }
            btn.layer.cornerRadius = 5.5
            btn.layer.shadowColor = UIColor.black.cgColor
            btn.layer.shadowOpacity = 0.25
            btn.layer.shadowOffset = CGSize(width: 0, height: 1)
            btn.layer.shadowRadius = 0.4
            btn.addTarget(self, action: #selector(handleSymbolTap(_:)), for: .touchUpInside)
            stack.addArrangedSubview(btn)
        }
        return stack
    }

    private func makeBottomRow(leftTitle: String, leftAction: Selector, showPinBadge: Bool, enableSettingsLongPress: Bool) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6

        let leftBtn = makeFunctionButton(title: leftTitle, action: leftAction)
        if enableSettingsLongPress {
            let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleOpenSettings(_:)))
            lp.minimumPressDuration = 0.45
            leftBtn.addGestureRecognizer(lp)
        }

        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle(showPinBadge ? "" : "␣", for: .normal)
        spaceBtn.setTitleColor(.label, for: .normal)
        spaceBtn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.40, alpha: 1) : .white }
        spaceBtn.layer.cornerRadius = 5.5
        spaceBtn.layer.shadowColor = UIColor.black.cgColor
        spaceBtn.layer.shadowOpacity = 0.25
        spaceBtn.layer.shadowOffset = CGSize(width: 0, height: 1)
        spaceBtn.layer.shadowRadius = 0.4
        spaceBtn.addTarget(self, action: #selector(handleSpaceTap), for: .touchUpInside)

        if showPinBadge {
            let pinLabel = UILabel()
            pinLabel.text = "拼"
            pinLabel.font = .systemFont(ofSize: 11)
            pinLabel.textColor = .tertiaryLabel
            pinLabel.translatesAutoresizingMaskIntoConstraints = false
            spaceBtn.addSubview(pinLabel)
            NSLayoutConstraint.activate([
                pinLabel.trailingAnchor.constraint(equalTo: spaceBtn.trailingAnchor, constant: -8),
                pinLabel.bottomAnchor.constraint(equalTo: spaceBtn.bottomAnchor, constant: -4)
            ])
        }

        // 空格键左右滑动移动光标
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleSpacePan(_:)))
        spaceBtn.addGestureRecognizer(pan)

        let retBtn = makeFunctionButton(title: "换行", action: #selector(handleReturnTap))
        returnKeyButtons.append(retBtn)

        row.addArrangedSubview(leftBtn)
        row.addArrangedSubview(spaceBtn)
        row.addArrangedSubview(retBtn)

        leftBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.22).isActive = true
        retBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.22).isActive = true
        return row
    }

    private func makeFunctionButton(title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .regular)
        btn.setTitleColor(.label, for: .normal)
        btn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.27, alpha: 1) : UIColor(red: 0.67, green: 0.70, blue: 0.74, alpha: 1) }
        btn.layer.cornerRadius = 5.5
        btn.layer.shadowColor = UIColor.black.cgColor
        btn.layer.shadowOpacity = 0.25
        btn.layer.shadowOffset = CGSize(width: 0, height: 1)
        btn.layer.shadowRadius = 0.4
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }

    private func makeBackspaceButton() -> UIButton {
        let btn = makeFunctionButton(title: "⌫", action: #selector(handleBackspaceTap))
        btn.titleLabel?.font = .systemFont(ofSize: 18)
        let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleBackspaceLongPress(_:)))
        lp.minimumPressDuration = 0.35
        btn.addGestureRecognizer(lp)
        return btn
    }

    // MARK: - 拼音区触控拦截（实现动态按键区与邻键纠错）
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard mode == .pinyin, settingsOverlay.isHidden, let touch = touches.first else { return }
        updateHighlight(for: touch)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard mode == .pinyin, settingsOverlay.isHidden, let touch = touches.first else { return }
        updateHighlight(for: touch)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard mode == .pinyin, settingsOverlay.isHidden, let touch = touches.first else {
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
        // 仅拦截位于前 3 行字母区域范围内的点击
        var frames: [String: CGRect] = [:]
        var unionRect = CGRect.null
        for (letter, cap) in letterKeyViews {
            let rect = cap.convert(cap.bounds, to: pinyinPanel)
            frames[letter] = rect
            unionRect = unionRect.union(rect)
        }
        guard unionRect.insetBy(dx: -8, dy: -6).contains(point) else { return nil }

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

    // MARK: - 输入与内嵌拼音逻辑（图6 效果）
    private func handleLetterInput(primary: String, fallback: String?) {
        let wasEmpty = currentPreedit.isEmpty
        guard let ascii = primary.unicodeScalars.first?.value else { return }

        _ = bridgeProcessKey(Int32(ascii))
        syncStateFromRime()

        // 邻键纠错：若首选键导致无候选，且未命中“首键不参与纠错”，自动退格尝试次近邻键
        if settings.adjacentCorrectionEnabled,
           currentCandidates.isEmpty,
           !(wasEmpty && settings.skipFirstKeyCorrection),
           let alt = fallback,
           let altAscii = alt.unicodeScalars.first?.value {
            _ = bridgeProcessKey(0xFF08) // BackSpace
            _ = bridgeProcessKey(Int32(altAscii))
            syncStateFromRime()
            // 若邻键依然无候选，恢复原首选键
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
            // 打拼音时 Shift 作为分词键，向 Rime 发送单引号 ' (0x27)
            _ = bridgeProcessKey(0x27)
            syncStateFromRime()
        }
    }

    @objc private func handleSpaceTap() {
        triggerFeedback()
        if !currentPreedit.isEmpty {
            // 正在打拼音时，空格首选上屏
            selectCandidate(at: 0)
        } else {
            textDocumentProxy.insertText(" ")
            if mode != .pinyin {
                switchMode(to: .pinyin)
            }
        }
    }

    @objc private func handleSpacePan(_ gesture: UIPanGestureRecognizer) {
        guard currentPreedit.isEmpty else { return }
        switch gesture.state {
        case .began:
            spacePanAccumulator = 0
            selectionFeedback.prepare()
        case .changed:
            let translation = gesture.translation(in: view)
            spacePanAccumulator += translation.x
            gesture.setTranslation(.zero, in: view)
            let step: CGFloat = 14
            if abs(spacePanAccumulator) >= step {
                let offset = Int(spacePanAccumulator / step)
                spacePanAccumulator -= CGFloat(offset) * step
                textDocumentProxy.adjustTextPosition(byCharacterOffset: offset)
                selectionFeedback.selectionChanged()
            }
        default:
            spacePanAccumulator = 0
        }
    }

    @objc private func handleReturnTap() {
        triggerFeedback()
        if !currentPreedit.isEmpty {
            // 有未上屏拼音时，回车直接将当前拼音字母原样上屏
            let raw = currentPreedit.replacingOccurrences(of: " ", with: "")
            bridgeClearComposition()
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

    @objc private func handleBackspaceLongPress(_ gesture: UILongPressGestureRecognizer) {
        switch gesture.state {
        case .began:
            backspaceTimer?.invalidate()
            backspaceTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [weak self] _ in
                self?.performBackspace()
            }
        case .ended, .cancelled, .failed:
            backspaceTimer?.invalidate()
            backspaceTimer = nil
        default:
            break
        }
    }

    private func performBackspace() {
        if !currentPreedit.isEmpty {
            _ = bridgeProcessKey(0xFF08) // Rime BackSpace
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
        if autoReturnSymbols.contains(sym) {
            switchMode(to: .pinyin)
        }
    }

    // MARK: - 同步 Rime 状态并驱动内嵌拼音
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
            // 直接内嵌到系统输入框，模拟 iOS 与元书效果（图6）
            let len = currentPreedit.utf16.count
            textDocumentProxy.setMarkedText(currentPreedit, selectedRange: NSRange(location: len, length: 0))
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
            candidateScrollView.isHidden = false
            rebuildCandidateButtons()
        } else {
            candidateScrollView.isHidden = true
            updatePasteBannerVisibility()
        }
    }

    private func rebuildCandidateButtons() {
        candidateStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        for (idx, word) in currentCandidates.enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(word, for: .normal)
            btn.titleLabel?.font = idx == 0 ? .systemFont(ofSize: 19, weight: .medium) : .systemFont(ofSize: 18, weight: .regular)
            btn.setTitleColor(.label, for: .normal)
            if idx == 0 {
                btn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.30, alpha: 1) : UIColor.white.withAlphaComponent(0.85) }
                btn.layer.cornerRadius = 6
                btn.contentEdgeInsets = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
            }
            btn.tag = idx
            btn.addTarget(self, action: #selector(handleCandidateTap(_:)), for: .touchUpInside)
            candidateStack.addArrangedSubview(btn)
        }
        candidateScrollView.setContentOffset(.zero, animated: false)
    }

    @objc private func handleCandidateTap(_ sender: UIButton) {
        selectCandidate(at: sender.tag)
    }

    private func refreshShiftAppearance() {
        if currentPreedit.isEmpty {
            shiftKeyButton.setTitle("⇧", for: .normal)
            shiftKeyButton.titleLabel?.font = .systemFont(ofSize: 18)
        } else {
            shiftKeyButton.setTitle("分词", for: .normal)
            shiftKeyButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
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
                btn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.27, alpha: 1) : UIColor(red: 0.67, green: 0.70, blue: 0.74, alpha: 1) }
                btn.setTitleColor(.label, for: .normal)
            }
        }
    }

    // MARK: - 剪贴板粘贴框逻辑（图1 样式）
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

    // MARK: - 内置极简设置面板（长按 123 键呼出，免 App Groups）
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

    @objc private func closeSettings() {
        settingsOverlay.isHidden = true
    }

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

    // MARK: - RimeBridge 适配层（如编译报方法名不匹配，仅需修改下面 6 个方法）
    private func applyFuzzySchema() {
        let schemaId = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
        _ = rimeBridge.selectSchema(schemaId)
    }


    private func bridgeProcessKey(_ keyCode: Int32) -> Bool {
        return rimeBridge.processKey(keyCode)
    }

    private func bridgeGetPreedit() -> String {
        return rimeBridge.currentPreedit() ?? ""
    }

    private func bridgeGetCandidates() -> [String] {
        return rimeBridge.currentCandidates() ?? []
    }

    private func bridgeGetCommitText() -> String? {
        return rimeBridge.consumeCommitText()
    }

    private func bridgeSelectCandidate(at index: Int) {
        rimeBridge.selectCandidate(at: Int32(index))
    }

    private func bridgeClearComposition() {
        rimeBridge.clearComposition()
    }
}
