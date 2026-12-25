import UIKit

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

// MARK: - 汉字首笔画查询（1=一横 2=丨竖 3=丿撇 4=丶点 5=乛折）
final class FirstStrokeLookup {
    static let shared = FirstStrokeLookup()
    private var map: [Character: Int] = [:]

    private init() {
        loadStarterTable()
        loadExternalTableIfPresent()
    }

    func stroke(for word: String) -> Int? {
        guard word.count == 1, let ch = word.first else { return nil }
        return map[ch]
    }

    /// 若在 SharedSupport 中放入完整 first_strokes.txt（每行格式：字 1~5，如 "用 3"），自动覆盖加载
    private func loadExternalTableIfPresent() {
        let path = Bundle.main.path(forResource: "first_strokes", ofType: "txt", inDirectory: "SharedSupport")
            ?? (Bundle.main.bundlePath + "/SharedSupport/first_strokes.txt")
        guard let content = try? String(contentsOfFile: path, encoding: .utf8) else { return }
        for line in content.split(whereSeparator: \.isNewline) {
            let parts = line.split(separator: " ")
            if parts.count >= 2, let ch = parts[0].first, let code = Int(parts[1]), (1...5).contains(code) {
                map[ch] = code
            }
        }
    }

    private func loadStarterTable() {
        let groups: [(Int, String)] = [
            (1, "一丁七万三下不与专且世东两严丽事二于互五亚再百而面革平干开王天夫无元云正玉示未末本术打找把报拉拍推提接换控操支改政故教散数整车转软轻较辅辆载十土在地下场城基塔增声大太奇套夹要威石破硬确研砖西木机权材村条来杨松板极林果枝枪架柏染查标校样根格案桌梅梦梯检棉棋棒森植楼概模工左巧差古右可耳职联聚雨雪雷零需震露青静"),
            (2, "中串临上止步此卡北业旧归目直相省看真眼着睡睛瞧日早时明旺星映昨是显晚景晴暂暖暗暴口只叫吃各合吉同向吓吗吧含听吵吸吹呀呆呈告员呢周味呵呼命和咏咋咖咬咱哀品哄哇哈响哥哨哭哲唇唐唤唯唱商啊啡啤啥啦喂善喇喊喝喵喜喷嗅嘴嘻器山岁岂岛岩岭岸峰崇水四回因团园围固国图圆圈田由甲申电男界留略番足跃跌跑距跟路跳踏踩"),
            (3, "人入八几九千个久么乃及什么今介从他付代令以仪们仰仲件任份仿企伊伍休众优伙会伟传伤伦伪伯伴伸似但位低住体何余佛作你佩佳使例供依侠侦侧侨便促俄俊俗保信修俯俱倍倒候借倦值倾假偏做停健偶偷偿像僧儿先免手白的皇皆禾利私秋种科秒秘租称移程稍税稳稿稻竹笑笔笛符第等答策签简算管箭箱篇篮筹籍月朋服朗望朝期用金针钉钓钟钢钥钦钧钩钱铁铃铜银铭铲链销锁锅锋错锡锤锦键镜生失年午牛物特牧风凡凤我自息臭鼻"),
            (4, "主为义之六市亡交亦产京亮亲亭享火灭灯灰灵灶灿灼炉炎炒炫炮炸点烂烈烤烦烧热焦燃爆心必忘忙快怕怀态怒思急怨怪恋恐恒恢恨恩悦悬情惊惜惠恶想惹感愧慈慢懂懒汉汗江池汤汪汽沃沈沉沙沟没沧河油治沿泊法泛泡波泣泥注泪泳洋洗洛洞津洪活洽派流浅测济浑浓浙浩浪浮浴海涂消涉涌液涵淋淡深混清渐渡渣温港渴游湖湘湾湿溃源溜溪溶滑满滤滥滨滴滚漂漏演漠漫涨激浊灌言计认讨让训议讯记讲许论设访证评识诉词译试诗诚话诞询该详语误说请诸读课谁调谅谈谋谓谢谨谱广庄庆床序库应底店庙府庞废度座庭康庸廉廊宝安完宏宗官宙定宛宜实宠审客宣室宪宫害宴家容宽宾宿寂寄密富寒察寡文齐高斗方施旁旅族旗"),
            (5, "了子孔孙孩孤也习书买飞女好如妇妈妖妙妥妨妹妻姆姐姑姓委姿娃娘娱娶婆婚婶媒嫁嫩红约级纪纯纲纳纵纷纸纹纺纽线练组绅细织终绊绍经结绕绘给绝统继绩绪续维绵综绿缓编缘缚缝缩缴己已巴巷弓引张弥弦弧弯弱弹强马驰驱驳驴驶驹驻驾驿骂骄验骑骗骚骤队防阳阴阵阶阻阿附际陆陈降限院除险陪陶陷隆随隐隔障力办劝加务动助努劲劳势勇勉勒勤又叉双发叠民那皮司")
        ]
        for (code, chars) in groups {
            for ch in chars {
                map[ch] = code
            }
        }
    }
}

// MARK: - 轻量级系统按键音效容器
private final class ClickableAudioView: UIView, UIInputViewAudioFeedback {
    var enableInputClicksWhenVisible: Bool { return true }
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

// MARK: - 纯 UIView 顶部候选栏（50pt 高度 + 右侧展开箭头 ∨/∧，避开 UIScrollView 模糊）
private final class CandidateBarView: UIView {
    var onSelectCandidate: ((Int) -> Void)?
    var onToggleExpand: (() -> Void)?

    private let clipContainer = UIView()
    private let contentView = UIView()
    private let expandButton = UIButton(type: .system)
    private let dividerView = UIView()

    private var buttons: [UIButton] = []
    private var offsetX: CGFloat = 0
    private var contentWidth: CGFloat = 0
    private var isExpanded = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear

        clipContainer.clipsToBounds = true
        clipContainer.backgroundColor = .clear
        addSubview(clipContainer)
        clipContainer.addSubview(contentView)

        dividerView.backgroundColor = UIColor.separator.withAlphaComponent(0.35)
        addSubview(dividerView)

        expandButton.tintColor = .label
        expandButton.addTarget(self, action: #selector(handleExpandTap), for: .touchUpInside)
        addSubview(expandButton)
        setExpanded(false)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.cancelsTouchesInView = true
        clipContainer.addGestureRecognizer(pan)
    }

    required init?(coder: NSCoder) { fatalError() }

    func setExpanded(_ expanded: Bool) {
        isExpanded = expanded
        let name = expanded ? "chevron.up" : "chevron.down"
        let cfg = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        expandButton.setImage(UIImage(systemName: name, withConfiguration: cfg), for: .normal)
    }

    func update(candidates: [String]) {
        buttons.forEach { $0.removeFromSuperview() }
        buttons.removeAll()
        offsetX = 0

        let hasItems = !candidates.isEmpty
        expandButton.isHidden = !hasItems
        dividerView.isHidden = !hasItems

        for (idx, word) in candidates.enumerated() {
            let btn = UIButton(type: .system)
            var config = UIButton.Configuration.plain()
            config.contentInsets = idx == 0
                ? NSDirectionalEdgeInsets(top: 6, leading: 13, bottom: 6, trailing: 13)
                : NSDirectionalEdgeInsets(top: 6, leading: 11, bottom: 6, trailing: 11)
            var attr = AttributedString(word)
            attr.font = .systemFont(ofSize: 21, weight: .regular)
            attr.foregroundColor = UIColor.label
            config.attributedTitle = attr
            btn.configuration = config

            if idx == 0 {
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
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let h = bounds.height
        let arrowW: CGFloat = 42
        clipContainer.frame = CGRect(x: 0, y: 0, width: max(0, bounds.width - arrowW), height: h)
        dividerView.frame = CGRect(x: bounds.width - arrowW, y: 12, width: 0.5, height: max(0, h - 24))
        expandButton.frame = CGRect(x: bounds.width - arrowW, y: 0, width: arrowW, height: h)

        var x: CGFloat = 8
        for (idx, btn) in buttons.enumerated() {
            let size = btn.sizeThatFits(CGSize(width: CGFloat.greatestFiniteMagnitude, height: h))
            let btnH = idx == 0 ? min(h - 8, 40) : min(h - 8, 38)
            let btnW = idx == 0 ? max(48, ceil(size.width)) : ceil(size.width)
            btn.frame = CGRect(x: x, y: (h - btnH) * 0.5, width: btnW, height: btnH)
            x += btnW + 8
        }
        contentWidth = max(x + 6, clipContainer.bounds.width)
        let minOffset = min(0, clipContainer.bounds.width - contentWidth)
        offsetX = max(minOffset, min(0, offsetX))
        contentView.frame = CGRect(x: offsetX, y: 0, width: contentWidth, height: h)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard contentWidth > clipContainer.bounds.width else { return }
        let dx = gesture.translation(in: clipContainer).x
        gesture.setTranslation(.zero, in: clipContainer)
        let minOffset = clipContainer.bounds.width - contentWidth
        offsetX = max(minOffset, min(0, offsetX + dx))
        contentView.frame.origin.x = offsetX
    }

    @objc private func handleTap(_ sender: UIButton) { onSelectCandidate?(sender.tag) }
    @objc private func handleExpandTap() { onToggleExpand?() }
}

// MARK: - 展开态候选词网格面板（图2 样式：右侧 全部/单字 + 底部 首笔五画与退格，无表情）
private final class ExpandedCandidateView: UIView {
    var onSelectCandidate: ((Int) -> Void)?
    var onBackspace: (() -> Void)?

    private var allItems: [(index: Int, text: String)] = []
    private var singleCharOnly = false
    private var selectedStroke: Int? = nil // 1..5

    private let gridClipView = UIView()
    private let gridContentView = UIView()
    private var gridButtons: [UIButton] = []
    private var offsetY: CGFloat = 0
    private var contentHeight: CGFloat = 0

    private let rightTabBar = UIView()
    private let allTabButton = UIButton(type: .system)
    private let singleTabButton = UIButton(type: .system)

    private let bottomBar = UIView()
    private let strokeTitleLabel = UILabel()
    private var strokeButtons: [UIButton] = []
    private let backspaceButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        setupSubViews()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupSubViews() {
        gridClipView.clipsToBounds = true
        gridClipView.backgroundColor = .clear
        addSubview(gridClipView)
        gridClipView.addSubview(gridContentView)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleVerticalPan(_:)))
        pan.cancelsTouchesInView = true
        gridClipView.addGestureRecognizer(pan)

        // 右侧筛选栏（仅 全部 + 单字）
        rightTabBar.backgroundColor = .clear
        addSubview(rightTabBar)

        configureTabButton(allTabButton, title: "全部", action: #selector(tapAllTab))
        configureTabButton(singleTabButton, title: "单字", action: #selector(tapSingleTab))
        rightTabBar.addSubview(allTabButton)
        rightTabBar.addSubview(singleTabButton)

        // 底部首笔画栏 + 退格
        bottomBar.backgroundColor = .clear
        addSubview(bottomBar)

        strokeTitleLabel.text = "首笔"
        strokeTitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        strokeTitleLabel.textColor = .secondaryLabel
        strokeTitleLabel.textAlignment = .center
        bottomBar.addSubview(strokeTitleLabel)

        let strokes = ["一", "丨", "丿", "丶", "乛"]
        for (i, sym) in strokes.enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(sym, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 18, weight: .regular)
            btn.setTitleColor(.label, for: .normal)
            btn.layer.cornerRadius = 8
            btn.layer.cornerCurve = .continuous
            btn.tag = i + 1
            btn.addTarget(self, action: #selector(tapStroke(_:)), for: .touchUpInside)
            bottomBar.addSubview(btn)
            strokeButtons.append(btn)
        }

        let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: .regular)
        backspaceButton.setImage(UIImage(systemName: "delete.left", withConfiguration: cfg), for: .normal)
        backspaceButton.tintColor = .label
        backspaceButton.addTarget(self, action: #selector(tapBackspace), for: .touchUpInside)
        bottomBar.addSubview(backspaceButton)

        refreshTabAndStrokeAppearance()
    }

    private func configureTabButton(_ btn: UIButton, title: String, action: Selector) {
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        btn.layer.cornerRadius = 15
        btn.layer.cornerCurve = .continuous
        btn.addTarget(self, action: action, for: .touchUpInside)
    }

    func update(candidates: [String], resetFilter: Bool = false) {
        allItems = candidates.enumerated().map { ($0.offset, $0.element) }
        if resetFilter {
            singleCharOnly = false
            selectedStroke = nil
            refreshTabAndStrokeAppearance()
        }
        rebuildGrid()
    }

    private func filteredItems() -> [(index: Int, text: String)] {
        if let stroke = selectedStroke {
            return allItems.filter { item in
                item.text.count == 1 && FirstStrokeLookup.shared.stroke(for: item.text) == stroke
            }
        }
        if singleCharOnly {
            return allItems.filter { $0.text.count == 1 }
        }
        return allItems
    }

    private func rebuildGrid() {
        gridButtons.forEach { $0.removeFromSuperview() }
        gridButtons.removeAll()
        offsetY = 0

        let items = filteredItems()
        for item in items {
            let btn = UIButton(type: .system)
            btn.setTitle(item.text, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 20, weight: .regular)
            btn.setTitleColor(.label, for: .normal)
            btn.contentHorizontalAlignment = .center
            btn.tag = item.index
            btn.addTarget(self, action: #selector(tapGridCandidate(_:)), for: .touchUpInside)
            gridContentView.addSubview(btn)
            gridButtons.append(btn)
        }
        setNeedsLayout()
    }

    private func refreshTabAndStrokeAppearance() {
        let activeBg = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(white: 1.0, alpha: 0.20) : UIColor(white: 1.0, alpha: 0.92)
        }
        let isAllActive = !singleCharOnly && selectedStroke == nil
        allTabButton.backgroundColor = isAllActive ? activeBg : .clear
        allTabButton.setTitleColor(isAllActive ? .label : .secondaryLabel, for: .normal)

        singleTabButton.backgroundColor = !isAllActive ? activeBg : .clear
        singleTabButton.setTitleColor(!isAllActive ? .label : .secondaryLabel, for: .normal)

        for btn in strokeButtons {
            let active = (selectedStroke == btn.tag)
            btn.backgroundColor = active ? activeBg : .clear
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = bounds.width
        let h = bounds.height
        let bottomH: CGFloat = 44
        let rightW: CGFloat = 58

        gridClipView.frame = CGRect(x: 4, y: 0, width: max(0, w - rightW - 8), height: max(0, h - bottomH))
        rightTabBar.frame = CGRect(x: w - rightW, y: 0, width: rightW, height: max(0, h - bottomH))
        bottomBar.frame = CGRect(x: 0, y: h - bottomH, width: w, height: bottomH)

        // 右侧 全部 / 单字 按钮
        let tabW: CGFloat = 46
        let tabH: CGFloat = 30
        allTabButton.frame = CGRect(x: (rightW - tabW) * 0.5, y: 18, width: tabW, height: tabH)
        singleTabButton.frame = CGRect(x: (rightW - tabW) * 0.5, y: 58, width: tabW, height: tabH)

        // 底部 首笔 + 5 笔画 + 退格
        let titleW: CGFloat = 48
        let backW: CGFloat = 48
        strokeTitleLabel.frame = CGRect(x: 6, y: 0, width: titleW, height: bottomH)
        backspaceButton.frame = CGRect(x: w - backW - 4, y: 0, width: backW, height: bottomH)

        let strokeAreaX = titleW + 10
        let strokeAreaW = max(0, w - strokeAreaX - backW - 10)
        let eachW = strokeAreaW / CGFloat(max(1, strokeButtons.count))
        for (i, btn) in strokeButtons.enumerated() {
            btn.frame = CGRect(x: strokeAreaX + CGFloat(i) * eachW + 2, y: 5, width: max(20, eachW - 4), height: bottomH - 10)
        }

        // 流式多行网格排版
        let areaW = gridClipView.bounds.width
        let rowH: CGFloat = 42
        var x: CGFloat = 4
        var y: CGFloat = 4
        for btn in gridButtons {
            let textW = btn.sizeThatFits(CGSize(width: areaW, height: rowH)).width
            let cellW = min(areaW - 8, max(54, ceil(textW) + 18))
            if x + cellW > areaW - 4 && x > 4 {
                x = 4
                y += rowH
            }
            btn.frame = CGRect(x: x, y: y, width: cellW, height: rowH)
            x += cellW + 4
        }
        contentHeight = max(y + rowH + 8, gridClipView.bounds.height)
        let minOffsetY = min(0, gridClipView.bounds.height - contentHeight)
        offsetY = max(minOffsetY, min(0, offsetY))
        gridContentView.frame = CGRect(x: 0, y: offsetY, width: areaW, height: contentHeight)
    }

    @objc private func handleVerticalPan(_ gesture: UIPanGestureRecognizer) {
        guard contentHeight > gridClipView.bounds.height else { return }
        let dy = gesture.translation(in: gridClipView).y
        gesture.setTranslation(.zero, in: gridClipView)
        let minOffsetY = gridClipView.bounds.height - contentHeight
        offsetY = max(minOffsetY, min(0, offsetY + dy))
        gridContentView.frame.origin.y = offsetY
    }

    @objc private func tapAllTab() {
        singleCharOnly = false
        selectedStroke = nil
        refreshTabAndStrokeAppearance()
        rebuildGrid()
    }

    @objc private func tapSingleTab() {
        singleCharOnly = true
        selectedStroke = nil
        refreshTabAndStrokeAppearance()
        rebuildGrid()
    }

    @objc private func tapStroke(_ sender: UIButton) {
        if selectedStroke == sender.tag {
            selectedStroke = nil
        } else {
            selectedStroke = sender.tag
            singleCharOnly = true
        }
        refreshTabAndStrokeAppearance()
        rebuildGrid()
    }

    @objc private func tapGridCandidate(_ sender: UIButton) { onSelectCandidate?(sender.tag) }
    @objc private func tapBackspace() { onBackspace?() }
}

// MARK: - 键盘面板与 Shift 状态
private enum KeyboardMode {
    case pinyin
    case numbers
    case symbols
}

private enum ShiftState {
    case off
    case single
    case locked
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
    private let audioClickView = ClickableAudioView()

    private var mode: KeyboardMode = .pinyin
    private var shiftState: ShiftState = .off
    private var lastShiftTapTime: TimeInterval = 0
    private var isCandidatesExpanded = false

    private var currentPreedit: String = ""
    private var currentLexiconMatches: [String] = []
    private var currentRimeCandidates: [String] = []
    private var displayCandidates: [String] = []

    // iOS 系统自定义短语缓存（userInput 小写 -> [替换文本]）
    private var systemLexiconMap: [String: [String]] = [:]

    // 剪贴板（防卡顿：仅切入键盘或闲置冷却后读取，绝不在每次按键读取）
    private var lastShownPasteboardChangeCount: Int = -1
    private var dismissedPasteboardChangeCount: Int = -1
    private var lastPasteCheckTime: TimeInterval = 0
    private var cachedPasteText: String?

    // 删除键长按连删 + 上滑清空 / 下滑恢复
    private var backspaceTimer: Timer?
    private var backspaceStartPoint: CGPoint = .zero
    private var backspaceSwipeHandled = false
    private var backspaceSnapshotBefore: String = ""
    private var backspaceSnapshotAfter: String = ""
    private var lastClearedText: String?

    // 空格键触控板
    private var isTrackpadMode = false
    private var trackpadLastPoint: CGPoint = .zero
    private var trackpadAccX: CGFloat = 0
    private var trackpadAccY: CGFloat = 0

    private let numberPanelAutoReturnSymbols: Set<String> = [
        "。", "，", "、", "？", "！", "；", "）", "”", "."
    ]

    // MARK: UI 容器
    private let topBar = UIView()
    private let candidateBar = CandidateBarView()
    private let expandedCandidateView = ExpandedCandidateView()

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
        audioClickView.frame = .zero
        view.addSubview(audioClickView)

        setupKeyboardHeight()
        setupBaseAppearance()
        setupRimeEngine()
        loadSystemCustomPhrases()
        setupTopBar()
        setupKeyboardPanels()
        setupExpandedOverlay()
        setupSettingsOverlay()
        refreshReturnKeyAppearance()
        refreshShiftAppearance()
        refreshTopBarState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        checkPasteboard(force: true)
        refreshReturnKeyAppearance()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        layoutPinyinRowsEqually()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        refreshReturnKeyAppearance()
        // 仅在非打字闲置态且超过 1.5 秒冷却时检查剪贴板，避免每次按键阻塞主线程
        if currentPreedit.isEmpty {
            checkPasteboard(force: false)
        }
    }

    // MARK: - 同步 iOS 系统「自定义短语」
    private func loadSystemCustomPhrases() {
        requestSupplementaryLexicon { [weak self] lexicon in
            var dict: [String: [String]] = [:]
            for entry in lexicon.entries {
                let key = entry.userInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                let text = entry.documentText
                guard !key.isEmpty, !text.isEmpty, key != text.lowercased() else { continue }
                dict[key, default: []].append(text)
            }
            DispatchQueue.main.async {
                self?.systemLexiconMap = dict
            }
        }
    }

    // MARK: - 高度与原生磨砂底色
    private func setupKeyboardHeight() {
        // 顶部栏 50（对齐图3第三方候选栏高度）+ 间距 6 + 4行按键 + 底部 = 274pt
        let heightConstraint = view.heightAnchor.constraint(equalToConstant: 274)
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

    // MARK: - 顶部栏（50pt）
    private func setupTopBar() {
        topBar.backgroundColor = .clear
        topBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topBar)

        candidateBar.translatesAutoresizingMaskIntoConstraints = false
        candidateBar.onSelectCandidate = { [weak self] idx in
            self?.selectCandidate(at: idx)
        }
        candidateBar.onToggleExpand = { [weak self] in
            self?.toggleExpandedCandidates()
        }
        topBar.addSubview(candidateBar)

        pasteBannerButton.translatesAutoresizingMaskIntoConstraints = false
        pasteBannerButton.layer.cornerRadius = 11
        pasteBannerButton.layer.cornerCurve = .continuous
        pasteBannerButton.addTarget(self, action: #selector(handlePasteBannerTap), for: .touchUpInside)
        pasteBannerButton.isHidden = true
        topBar.addSubview(pasteBannerButton)

        pastePreviewLabel.font = .systemFont(ofSize: 16, weight: .regular)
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
            topBar.heightAnchor.constraint(equalToConstant: 50),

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

    // MARK: - 展开态候选词网格覆盖层
    private func setupExpandedOverlay() {
        expandedCandidateView.isHidden = true
        expandedCandidateView.translatesAutoresizingMaskIntoConstraints = false
        expandedCandidateView.onSelectCandidate = { [weak self] idx in
            self?.selectCandidate(at: idx)
        }
        expandedCandidateView.onBackspace = { [weak self] in
            self?.triggerFeedback()
            self?.performBackspace()
        }
        view.addSubview(expandedCandidateView)

        NSLayoutConstraint.activate([
            expandedCandidateView.topAnchor.constraint(equalTo: topBar.bottomAnchor),
            expandedCandidateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            expandedCandidateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            expandedCandidateView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func toggleExpandedCandidates() {
        triggerFeedback()
        setExpandedCandidates(!isCandidatesExpanded)
    }

    private func setExpandedCandidates(_ expanded: Bool) {
        isCandidatesExpanded = expanded
        candidateBar.setExpanded(expanded)
        expandedCandidateView.isHidden = !expanded
        keyboardContainer.isHidden = expanded

        if expanded {
            // 仅展开时拉取前 80 个候选词，保持平时打字流畅
            currentRimeCandidates = bridgeFetchCandidates(limit: 80)
            rebuildDisplayCandidates()
            expandedCandidateView.update(candidates: displayCandidates, resetFilter: true)
        }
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
                backspaceSwipeHandled = true
                backspaceTimer?.invalidate()
                backspaceTimer = nil
                clearAllTextInInputBox()
            } else if dy >= 28 {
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

        if !currentPreedit.isEmpty {
            clearComposingUI()
        }

        let liveBefore = textDocumentProxy.documentContextBeforeInput ?? ""
        let liveAfter = textDocumentProxy.documentContextAfterInput ?? ""
        let snapFull = backspaceSnapshotBefore + backspaceSnapshotAfter
        let liveFull = liveBefore + liveAfter
        let textToSave = snapFull.count >= liveFull.count ? snapFull : liveFull
        if !textToSave.isEmpty {
            lastClearedText = textToSave
        }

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

    // MARK: - 空格键触控板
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

    // MARK: - 拼音区触控拦截
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, !isCandidatesExpanded, settingsOverlay.isHidden, let touch = touches.first else { return }
        updateHighlight(for: touch)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, !isCandidatesExpanded, settingsOverlay.isHidden, let touch = touches.first else { return }
        updateHighlight(for: touch)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, !isCandidatesExpanded, settingsOverlay.isHidden, let touch = touches.first else {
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

    // MARK: - 字母输入与 Shift 逻辑
    private func handleLetterInput(primary: String, fallback: String?) {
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
           displayCandidates.isEmpty,
           !(wasEmpty && settings.skipFirstKeyCorrection),
           let alt = fallback,
           let altAscii = alt.unicodeScalars.first?.value {
            _ = bridgeProcessKey(0xFF08)
            _ = bridgeProcessKey(Int32(altAscii))
            syncStateFromRime()
            if displayCandidates.isEmpty {
                _ = bridgeProcessKey(0xFF08)
                _ = bridgeProcessKey(Int32(ascii))
                syncStateFromRime()
            }
        }
    }

    @objc private func handleShiftTap() {
        triggerFeedback()
        if !currentPreedit.isEmpty {
            _ = bridgeProcessKey(0x27)
            syncStateFromRime()
            return
        }

        let now = CACurrentMediaTime()
        switch shiftState {
        case .locked:
            shiftState = .off
        case .single:
            shiftState = (now - lastShiftTapTime) < 0.35 ? .locked : .off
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
            clearComposingUI()
            textDocumentProxy.insertText(raw)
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
        if mode == .symbols || numberPanelAutoReturnSymbols.contains(sym) {
            switchMode(to: .pinyin)
        }
    }

    // MARK: - 同步 Rime 状态 + 合并系统自定义短语
    private func syncStateFromRime() {
        if let committed = bridgeGetCommitText(), !committed.isEmpty {
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textDocumentProxy.unmarkText()
            textDocumentProxy.insertText(committed)
        }

        currentPreedit = bridgeGetPreedit()
        let limit = isCandidatesExpanded ? 80 : 18
        currentRimeCandidates = currentPreedit.isEmpty ? [] : bridgeFetchCandidates(limit: limit)

        // 匹配 iOS 系统自定义短语
        let rawInput = currentPreedit
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()
        currentLexiconMatches = rawInput.isEmpty ? [] : (systemLexiconMap[rawInput] ?? [])
        rebuildDisplayCandidates()

        if currentPreedit.isEmpty {
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textDocumentProxy.unmarkText()
            if isCandidatesExpanded {
                setExpandedCandidates(false)
            }
        } else {
            let caretPos = bridgeGetCaretPos()
            let safeLoc = max(0, min(caretPos, currentPreedit.utf16.count))
            textDocumentProxy.setMarkedText(currentPreedit, selectedRange: NSRange(location: safeLoc, length: 0))
            if isCandidatesExpanded {
                expandedCandidateView.update(candidates: displayCandidates, resetFilter: false)
            }
        }

        refreshTopBarState()
        refreshShiftAppearance()
    }

    private func rebuildDisplayCandidates() {
        if currentLexiconMatches.isEmpty {
            displayCandidates = currentRimeCandidates
        } else {
            let lexSet = Set(currentLexiconMatches)
            let filteredRime = currentRimeCandidates.filter { !lexSet.contains($0) }
            displayCandidates = currentLexiconMatches + filteredRime
        }
    }

    private func clearComposingUI() {
        bridgeClearComposition()
        textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
        textDocumentProxy.unmarkText()
        currentPreedit = ""
        currentLexiconMatches = []
        currentRimeCandidates = []
        displayCandidates = []
        if isCandidatesExpanded {
            setExpandedCandidates(false)
        }
        refreshTopBarState()
        refreshShiftAppearance()
    }

    private func selectCandidate(at index: Int) {
        guard index >= 0 && index < displayCandidates.count else { return }
        triggerFeedback()

        // 命中系统自定义短语：直接上屏并清空当前编码
        if index < currentLexiconMatches.count {
            let phrase = currentLexiconMatches[index]
            clearComposingUI()
            textDocumentProxy.insertText(phrase)
            return
        }

        // 命中 Rime 候选词：换算回 Rime 真实全局索引
        let selectedWord = displayCandidates[index]
        let rimeIndex = currentRimeCandidates.firstIndex(of: selectedWord) ?? (index - currentLexiconMatches.count)
        bridgeSelectCandidateGlobal(at: rimeIndex)
        syncStateFromRime()
    }

    private func refreshTopBarState() {
        let isComposing = !currentPreedit.isEmpty || !displayCandidates.isEmpty
        if isComposing {
            pasteBannerButton.isHidden = true
            candidateBar.isHidden = false
            candidateBar.update(candidates: displayCandidates)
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

    // MARK: - 剪贴板粘贴框（带冷却节流，防卡顿）
    private func checkPasteboard(force: Bool) {
        guard hasFullAccess else { return }
        let now = CACurrentMediaTime()
        if !force && (now - lastPasteCheckTime) < 1.5 { return }
        lastPasteCheckTime = now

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
        guard currentPreedit.isEmpty, displayCandidates.isEmpty,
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
        UIDevice.current.playInputClick()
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

    private func bridgeFetchCandidates(limit: Int) -> [String] {
        return rimeBridge.fetchCandidates(limit)
    }

    private func bridgeGetCommitText() -> String? {
        return rimeBridge.consumeCommitText()
    }

    private func bridgeSelectCandidateGlobal(at index: Int) {
        _ = rimeBridge.selectCandidateGlobal(index)
    }

    private func bridgeClearComposition() {
        rimeBridge.clearComposition()
    }
}
