import UIKit
import QuartzCore
import AudioToolbox
import CoreText
import AVFoundation

// MARK: - 键盘设置存储（键盘沙盒 UserDefaults，免 App Groups）
final class KeyboardSettings {
    static let shared = KeyboardSettings()
    private let defaults = UserDefaults.standard

    private enum Key {
        static let fuzzyPinyin = "com.custom.ime.fuzzyPinyinEnabled"
        static let dynamicHitbox = "com.custom.ime.dynamicHitboxEnabled"
        static let adjacentCorrection = "com.custom.ime.adjacentCorrectionEnabled"
        static let skipFirstKeyCorrection = "com.custom.ime.skipFirstKeyCorrection"
        static let emojiSuggestion = "com.custom.ime.emojiSuggestionEnabled"
        static let nextWordPrediction = "com.custom.ime.nextWordPredictionEnabled"
        static let doubleSpacePeriod = "com.custom.ime.doubleSpacePeriodEnabled"
        static let panguSpacing = "com.custom.ime.panguSpacingEnabled"
        static let autoPairPunctuation = "com.custom.ime.autoPairPunctuationEnabled"
        static let autoCapEnglish = "com.custom.ime.autoCapEnglishEnabled"
        static let keySound = "com.custom.ime.keySoundEnabled"
        static let keySoundMode = "com.custom.ime.keySoundMode.v17"
        static let swipeUpSymbolEnabled = "com.custom.ime.swipeUpSymbolEnabled.v14"
        static let swipeUpSymbolMap = "com.custom.ime.swipeUpSymbolMap.v14"
        static let syllableCursorEnabled = "com.custom.ime.syllableCursorEnabled.v14"
        static let filterRareExpandedChars = "com.custom.ime.filterRareExpandedChars.v15"
        static let undoCommitEnabled = "com.custom.ime.undoCommitEnabled"
        static let undoCommitTimeout = "com.custom.ime.undoCommitTimeout"
        static let undoCommitPillCompact = "com.custom.ime.undoCommitPillCompact.v17"
        static let cursorMoveSpeed = "com.custom.ime.cursorMoveSpeed"
        static let hapticLevel = "com.custom.ime.hapticLevel"
        static let hapticStyle = "com.custom.ime.hapticStyle.v17"
        static let hapticIntensity = "com.custom.ime.hapticIntensity.v17"
        static let adaptiveBiasEnabled = "com.custom.ime.adaptiveBiasEnabled.v17"
        static let touchDiagEnabled = "com.custom.ime.touchDiagEnabled.v17"
        static let oneHandedMode = "com.custom.ime.oneHandedMode"
        static let hideLanguageKey = "com.custom.ime.hideLanguageKeyEnabled"
        static let lastDismissedPasteCount = "com.custom.ime.lastDismissedPasteCount"
        static let quickPasteRetentionSeconds = "com.custom.ime.quickPasteRetentionSeconds.v17_2"
        static let lastSeenPasteCount = "com.custom.ime.lastSeenPasteCount.v17_2"
        static let lastSeenPasteTime = "com.custom.ime.lastSeenPasteTime.v17_2"
        static let inlinePreeditEnabled = "com.custom.ime.inlinePreeditEnabled.v17_3"
        static let selectionHomophoneEnabled = "com.custom.ime.selectionHomophoneEnabled.v17_3"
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
        get { defaults.object(forKey: Key.skipFirstKeyCorrection) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Key.skipFirstKeyCorrection) }
    }
    var emojiSuggestionEnabled: Bool {
        get { defaults.object(forKey: Key.emojiSuggestion) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.emojiSuggestion) }
    }
    var nextWordPredictionEnabled: Bool {
        get { defaults.object(forKey: Key.nextWordPrediction) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.nextWordPrediction) }
    }
    var doubleSpacePeriodEnabled: Bool {
        get { defaults.object(forKey: Key.doubleSpacePeriod) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.doubleSpacePeriod) }
    }
    var panguSpacingEnabled: Bool {
        get { defaults.object(forKey: Key.panguSpacing) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Key.panguSpacing) }
    }
    var autoPairPunctuationEnabled: Bool {
        get { defaults.object(forKey: Key.autoPairPunctuation) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.autoPairPunctuation) }
    }
    var autoCapEnglishEnabled: Bool {
        get { defaults.object(forKey: Key.autoCapEnglish) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.autoCapEnglish) }
    }
    var keySoundEnabled: Bool {
        get { defaults.object(forKey: Key.keySound) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.keySound) }
    }
    /// 上屏后退格撤回原拼音开关
    var undoCommitEnabled: Bool {
        get { defaults.object(forKey: Key.undoCommitEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.undoCommitEnabled) }
    }
    /// 退格撤回有效秒数 0.5 ~ 5.0（默认 2.0s）
    var undoCommitTimeout: Double {
        get {
            let v = defaults.object(forKey: Key.undoCommitTimeout) as? Double ?? 2.0
            return max(0.5, min(5.0, v))
        }
        set { defaults.set(max(0.5, min(5.0, newValue)), forKey: Key.undoCommitTimeout) }
    }
    /// 撤回拼音气泡尺寸：true = 紧凑(58pt「↩ 撤回」), false = 标准(92pt「↩ 撤回拼音」)
    var undoCommitPillCompact: Bool {
        get { defaults.object(forKey: Key.undoCommitPillCompact) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.undoCommitPillCompact) }
    }
    /// 光标滑动速度 1.0(慢) ~ 5.0(快)（默认 3.0）
    var cursorMoveSpeed: Float {
        get {
            let v = defaults.object(forKey: Key.cursorMoveSpeed) as? Float ?? 3.0
            return max(1.0, min(5.0, v))
        }
        set { defaults.set(max(1.0, min(5.0, newValue)), forKey: Key.cursorMoveSpeed) }
    }
    /// 速度映射为单步水平滑动像素阈值：22pt(最慢) ~ 6pt(最快)
    var cursorStepPoints: CGFloat {
        let normalized = CGFloat((cursorMoveSpeed - 1.0) / 4.0)
        return 22.0 - normalized * 16.0
    }
    /// 0 = 关闭, 1 = 柔和, 2 = 清脆（兼容旧属性名）
    var hapticLevel: Int {
        get { hapticStyle }
        set { hapticStyle = newValue }
    }
    /// 震动风格：0 = 关闭, 1 = 柔和(.soft), 2 = 清脆(.rigid)
    var hapticStyle: Int {
        get {
            if let v = defaults.object(forKey: Key.hapticStyle) as? Int {
                return max(0, min(2, v))
            }
            let legacy = defaults.object(forKey: Key.hapticLevel) as? Int ?? 1
            return legacy == 0 ? 0 : 1
        }
        set {
            let clamped = max(0, min(2, newValue))
            defaults.set(clamped, forKey: Key.hapticStyle)
            defaults.set(clamped, forKey: Key.hapticLevel)
        }
    }
    /// 连续震动力度：0.25 ~ 1.0（默认 0.55，设置页预览与实际打字统一）
    var hapticIntensity: Float {
        get {
            let v = defaults.object(forKey: Key.hapticIntensity) as? Float ?? 0.55
            return max(0.25, min(1.0, v))
        }
        set { defaults.set(max(0.25, min(1.0, newValue)), forKey: Key.hapticIntensity) }
    }
    /// 自适应触控偏移学习总开关（默认开启，上屏确认后缓慢更新）
    var adaptiveBiasEnabled: Bool {
        get { defaults.object(forKey: Key.adaptiveBiasEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.adaptiveBiasEnabled) }
    }
    /// 触控诊断 CSV 采样开关（默认关闭保护隐私，调优时按需开启）
    var touchDiagEnabled: Bool {
        get { defaults.object(forKey: Key.touchDiagEnabled) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Key.touchDiagEnabled) }
    }
    /// 0 = 关闭, 1 = 左手, 2 = 右手
    var oneHandedMode: Int {
        get { defaults.integer(forKey: Key.oneHandedMode) }
        set { defaults.set(newValue, forKey: Key.oneHandedMode) }
    }
    var hideLanguageKeyEnabled: Bool {
        get { defaults.object(forKey: Key.hideLanguageKey) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Key.hideLanguageKey) }
    }
    var lastDismissedPasteboardChangeCount: Int {
        get { defaults.object(forKey: Key.lastDismissedPasteCount) as? Int ?? -1 }
        set { defaults.set(newValue, forKey: Key.lastDismissedPasteCount) }
    }
    /// 快捷粘贴横幅保留时长（秒）：默认 60 秒，可选 30 / 60 / 180 / 300 秒
    var quickPasteRetentionSeconds: Double {
        get {
            let v = defaults.object(forKey: Key.quickPasteRetentionSeconds) as? Double ?? 60.0
            return max(15.0, min(300.0, v))
        }
        set { defaults.set(max(15.0, min(300.0, newValue)), forKey: Key.quickPasteRetentionSeconds) }
    }
    var lastSeenPasteboardChangeCount: Int {
        get { defaults.object(forKey: Key.lastSeenPasteCount) as? Int ?? -1 }
        set { defaults.set(newValue, forKey: Key.lastSeenPasteCount) }
    }
    var lastSeenPasteboardTimestamp: TimeInterval {
        get { defaults.object(forKey: Key.lastSeenPasteTime) as? TimeInterval ?? 0 }
        set { defaults.set(newValue, forKey: Key.lastSeenPasteTime) }
    }
    /// 内嵌拼音开关：true = 宿主输入框高亮 markedText（原生风格），false = 键盘顶栏独立拼音条 + 纯单次 insertText（彻底免疫小程序/WebView 残码）
    var inlinePreeditEnabled: Bool {
        get { defaults.object(forKey: Key.inlinePreeditEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.inlinePreeditEnabled) }
    }
    /// 选区反查同音/近音替换开关（选中 1~6 个纯汉字时在顶栏自动弹出同音与近音候选）
    var selectionHomophoneEnabled: Bool {
        get { defaults.object(forKey: Key.selectionHomophoneEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.selectionHomophoneEnabled) }
    }
    /// 按键音效模式（纯系统音频通道）：0 = 关闭，1 = 系统标准，2 = 清脆系统(1123)，3 = 沉稳系统(1104)
    var keySoundMode: Int {
        get {
            if let v = defaults.object(forKey: Key.keySoundMode) as? Int {
                return max(0, min(3, v))
            }
            return keySoundEnabled ? 1 : 0
        }
        set {
            let clamped = max(0, min(3, newValue))
            defaults.set(clamped, forKey: Key.keySoundMode)
            keySoundEnabled = (clamped != 0)
        }
    }
    /// 主面板按键上滑快速输入数字/标点总开关（默认关闭，可在设置页开启并逐键编辑）
    var swipeUpSymbolEnabled: Bool {
        get { defaults.object(forKey: Key.swipeUpSymbolEnabled) as? Bool ?? false }
        set { defaults.set(newValue, forKey: Key.swipeUpSymbolEnabled) }
    }
    /// 拼写态下长按空格触控板按音节边界步进开关
    var syllableCursorEnabled: Bool {
        get { defaults.object(forKey: Key.syllableCursorEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.syllableCursorEnabled) }
    }
    /// 展开面板过滤非本音/冷门古音偏音字（如 qi 下过滤 7/枝/揭/乾 等，默认开启）
    var filterRareExpandedCharsEnabled: Bool {
        get { defaults.object(forKey: Key.filterRareExpandedChars) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Key.filterRareExpandedChars) }
    }

    static let defaultSwipeUpSymbols: [String: String] = [
        "q": "1", "w": "2", "e": "3", "r": "4", "t": "5",
        "y": "6", "u": "7", "i": "8", "o": "9", "p": "0",
        "a": "@", "s": "#", "d": "¥", "f": "%", "g": "&",
        "h": "*", "j": "（", "k": "）", "l": "“",
        "z": "，", "x": "。", "c": "、", "v": "？", "b": "！", "n": "：", "m": "；"
    ]

    var swipeUpSymbolMap: [String: String] {
        get {
            if let saved = defaults.dictionary(forKey: Key.swipeUpSymbolMap) as? [String: String] {
                return saved
            }
            return Self.defaultSwipeUpSymbols
        }
        set {
            defaults.set(newValue, forKey: Key.swipeUpSymbolMap)
        }
    }

    func swipeUpSymbol(for letter: String) -> String? {
        let key = letter.lowercased()
        let val = swipeUpSymbolMap[key]
        return (val?.isEmpty == false) ? val : nil
    }

    func setSwipeUpSymbol(_ symbol: String?, for letter: String) {
        var map = swipeUpSymbolMap
        let key = letter.lowercased()
        if let sym = symbol, !sym.isEmpty {
            map[key] = sym
        } else {
            map.removeValue(forKey: key)
        }
        swipeUpSymbolMap = map
    }

    func resetSwipeUpSymbolsToDefault() {
        swipeUpSymbolMap = Self.defaultSwipeUpSymbols
    }
}


// MARK: - 系统字形可渲染性过滤（过滤 iOS 缺失字形 [?] 豆腐块与安卓私有区图标）
final class GlyphRenderabilityFilter {
    static let shared = GlyphRenderabilityFilter()
    private var cache: [String: Bool] = [:]
    private let lock = NSLock()
    private let baseFont = UIFont.systemFont(ofSize: 20, weight: .regular)

    func isRenderable(_ text: String) -> Bool {
        guard !text.isEmpty else { return false }
        lock.lock()
        if let cached = cache[text] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        let result = computeRenderable(text)
        lock.lock()
        if cache.count > 2000 { cache.removeAll(keepingCapacity: true) }
        cache[text] = result
        lock.unlock()
        return result
    }

    private func computeRenderable(_ text: String) -> Bool {
        // 1. 过滤私有区（PUA，常见于安卓自定义表情/字体图标）及替换字符 U+FFFD
        for scalar in text.unicodeScalars {
            let v = scalar.value
            if v == 0xFFFD { return false }
            if (0xE000...0xF8FF).contains(v) || (0xF0000...0xFFFFD).contains(v) || (0x100000...0x10FFFD).contains(v) {
                return false
            }
        }

        // 2. 通过 CoreText 实际排版检查是否落入 .LastResort 缺字字体或产生 .notdef (glyph == 0)
        let attr = NSAttributedString(string: text, attributes: [.font: baseFont])
        let line = CTLineCreateWithAttributedString(attr)
        guard let runs = CTLineGetGlyphRuns(line) as? [CTRun], !runs.isEmpty else { return false }

        for run in runs {
            let attrs = CTRunGetAttributes(run) as NSDictionary
            if let ctFont = attrs[kCTFontAttributeName as NSString] {
                let font = ctFont as! CTFont
                let psName = CTFontCopyPostScriptName(font) as String
                if psName.localizedCaseInsensitiveContains("LastResort") {
                    return false
                }
            }
            let glyphCount = CTRunGetGlyphCount(run)
            if glyphCount <= 0 { continue }
            var glyphs = [CGGlyph](repeating: 0, count: glyphCount)
            CTRunGetGlyphs(run, CFRange(location: 0, length: glyphCount), &glyphs)
            // 若非 ZWJ 序列且出现 .notdef (0)，说明系统无法渲染该字形
            if !text.unicodeScalars.contains(where: { $0.value == 0x200D }) {
                if glyphs.contains(0) { return false }
            }
        }
        return true
    }

    func clearCache() {
        lock.lock()
        cache.removeAll(keepingCapacity: false)
        lock.unlock()
    }
}

// MARK: - 纯观测触控诊断日志（1000 条满额角标提醒 + 一键导出 + 清空重测，不记录中文内容）
final class TouchDiagnosticLogger {
    static let shared = TouchDiagnosticLogger()
    let maxEntries = 1000

    struct Record: Codable {
        let tMs: Int64
        let type: String   // DIRECT / EDGE_SNAP / DEAD_ZONE / FUNC_DROP / FAST_BKSP
        let key: String
        let dx: Double
        let dy: Double
        let extra: String
    }

    private let defaults = UserDefaults.standard
    private let storageKey = "com.custom.ime.touchDiagLog.v1"
    private let dismissedFullKey = "com.custom.ime.touchDiagFullDismissed.v1"
    private let lock = NSLock()
    private var records: [Record] = []
    private var lastLetterKey: String = ""
    private var lastLetterTime: CFTimeInterval = 0
    private var lastLetterDx: Double = 0
    private var lastLetterDy: Double = 0
    private var pendingFuncDown: [String: CFTimeInterval] = [:]

    var count: Int {
        lock.lock()
        let c = records.count
        lock.unlock()
        return c
    }

    var isFull: Bool { count >= maxEntries }

    var shouldShowFullReminder: Bool {
        lock.lock()
        let full = records.count >= maxEntries
        lock.unlock()
        return full && !defaults.bool(forKey: dismissedFullKey)
    }

    private init() {
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Record].self, from: data) {
            records = Array(decoded.prefix(maxEntries))
        }
    }

    func dismissFullReminder() {
        defaults.set(true, forKey: dismissedFullKey)
    }

    func clearAll() {
        lock.lock()
        records.removeAll()
        lastLetterKey = ""
        lastLetterTime = 0
        pendingFuncDown.removeAll()
        lock.unlock()
        defaults.removeObject(forKey: storageKey)
        defaults.set(false, forKey: dismissedFullKey)
    }

    func logLetterHit(type: String, key: String, fallback: String?, dx: CGFloat, dy: CGFloat, dynamicOn: Bool, detail: String? = nil) -> Bool {
        guard KeyboardSettings.shared.touchDiagEnabled else { return false }
        let now = CACurrentMediaTime()
        let baseExtra = "fb=\(fallback ?? "-")|dyn=\(dynamicOn ? 1 : 0)"
        let extra = (detail?.isEmpty == false) ? "\(baseExtra)|\(detail!)" : baseExtra
        lock.lock()
        lastLetterKey = key
        lastLetterTime = now
        lastLetterDx = Double(dx)
        lastLetterDy = Double(dy)
        let justBecameFull = appendLocked(Record(
            tMs: Int64(Date().timeIntervalSince1970 * 1000),
            type: type,
            key: key,
            dx: (Double(dx) * 10).rounded() / 10,
            dy: (Double(dy) * 10).rounded() / 10,
            extra: extra
        ))
        lock.unlock()
        return justBecameFull
    }

    func logDeadZone(point: CGPoint, nearestKey: String, dx: CGFloat, dy: CGFloat) -> Bool {
        guard KeyboardSettings.shared.touchDiagEnabled else { return false }
        let extra = String(format: "pt=%.1f,%.1f", point.x, point.y)
        lock.lock()
        let justBecameFull = appendLocked(Record(
            tMs: Int64(Date().timeIntervalSince1970 * 1000),
            type: "DEAD_ZONE",
            key: nearestKey,
            dx: (Double(dx) * 10).rounded() / 10,
            dy: (Double(dy) * 10).rounded() / 10,
            extra: extra
        ))
        lock.unlock()
        return justBecameFull
    }

    func logTouchCancel(key: String, dx: CGFloat, dy: CGFloat, holdMs: Int) -> Bool {
        guard KeyboardSettings.shared.touchDiagEnabled else { return false }
        let extra = "holdMs=\(holdMs)"
        lock.lock()
        let justBecameFull = appendLocked(Record(
            tMs: Int64(Date().timeIntervalSince1970 * 1000),
            type: "TOUCH_CANCEL",
            key: key,
            dx: (Double(dx) * 10).rounded() / 10,
            dy: (Double(dy) * 10).rounded() / 10,
            extra: extra
        ))
        lock.unlock()
        return justBecameFull
    }

    func markFunctionDown(_ name: String) {
        lock.lock()
        pendingFuncDown[name] = CACurrentMediaTime()
        lock.unlock()
    }

    func markFunctionResolved(_ name: String) {
        lock.lock()
        pendingFuncDown.removeValue(forKey: name)
        lock.unlock()
    }

    func markFunctionDropped(_ name: String, reason: String) -> Bool {
        guard KeyboardSettings.shared.touchDiagEnabled else { return false }
        let now = CACurrentMediaTime()
        lock.lock()
        guard let downTime = pendingFuncDown.removeValue(forKey: name) else {
            lock.unlock()
            return false
        }
        let holdMs = Int((now - downTime) * 1000)
        let justBecameFull = appendLocked(Record(
            tMs: Int64(Date().timeIntervalSince1970 * 1000),
            type: "FUNC_DROP",
            key: name,
            dx: 0,
            dy: 0,
            extra: "holdMs=\(holdMs)|\(reason)"
        ))
        lock.unlock()
        return justBecameFull
    }

    func recordBackspaceTap() -> Bool {
        guard KeyboardSettings.shared.touchDiagEnabled else { return false }
        let now = CACurrentMediaTime()
        lock.lock()
        let dt = now - lastLetterTime
        var justBecameFull = false
        if !lastLetterKey.isEmpty && dt > 0 && dt <= 0.8 {
            justBecameFull = appendLocked(Record(
                tMs: Int64(Date().timeIntervalSince1970 * 1000),
                type: "FAST_BKSP",
                key: lastLetterKey,
                dx: (lastLetterDx * 10).rounded() / 10,
                dy: (lastLetterDy * 10).rounded() / 10,
                extra: "dtMs=\(Int(dt * 1000))"
            ))
            lastLetterKey = ""
        }
        lock.unlock()
        return justBecameFull
    }

    private func appendLocked(_ rec: Record) -> Bool {
        guard records.count < maxEntries else { return false }
        records.append(rec)
        let becameFull = (records.count == maxEntries)
        if becameFull || records.count % 10 == 0 {
            let snap = records
            DispatchQueue.global(qos: .utility).async { [weak self] in
                guard let self = self else { return }
                if let data = try? JSONEncoder().encode(snap) {
                    self.defaults.set(data, forKey: self.storageKey)
                }
            }
        }
        return becameFull
    }

    func flush() {
        lock.lock()
        let snap = records
        lock.unlock()
        if let data = try? JSONEncoder().encode(snap) {
            defaults.set(data, forKey: storageKey)
        }
    }

    func exportReportText() -> String {
        lock.lock()
        let snap = records
        lock.unlock()

        var typeCounts: [String: Int] = [:]
        var keyOffsets: [String: (sumDx: Double, sumDy: Double, n: Int, fastBksp: Int)] = [:]
        for r in snap {
            typeCounts[r.type, default: 0] += 1
            if r.type == "DIRECT" || r.type == "EDGE_SNAP" || r.type == "GLIDE_COMMIT" {
                var cur = keyOffsets[r.key] ?? (0, 0, 0, 0)
                cur.sumDx += r.dx; cur.sumDy += r.dy; cur.n += 1
                keyOffsets[r.key] = cur
            } else if r.type == "FAST_BKSP" {
                var cur = keyOffsets[r.key] ?? (0, 0, 0, 0)
                cur.fastBksp += 1
                keyOffsets[r.key] = cur
            }
        }

        var lines: [String] = []
        lines.append("# MyRimeKeyboard Touch Diagnostic Report (\(snap.count)/\(maxEntries))")
        lines.append(AdaptiveKeyBiasStore.shared.diagnosticHeader())
        lines.append("# Summary: DIRECT=\(typeCounts["DIRECT"] ?? 0) EDGE_SNAP=\(typeCounts["EDGE_SNAP"] ?? 0) GLIDE_COMMIT=\(typeCounts["GLIDE_COMMIT"] ?? 0) TOUCH_CANCEL=\(typeCounts["TOUCH_CANCEL"] ?? 0) DEAD_ZONE=\(typeCounts["DEAD_ZONE"] ?? 0) FUNC_DROP=\(typeCounts["FUNC_DROP"] ?? 0) FAST_BKSP=\(typeCounts["FAST_BKSP"] ?? 0)")
        lines.append("# Per-Key Avg Offset (key: avgDx, avgDy, hits, fastBksp):")
        for k in keyOffsets.keys.sorted() {
            let st = keyOffsets[k]!
            if st.n > 0 {
                lines.append(String(format: "#   %@: dx=%.1f dy=%.1f n=%d fastBksp=%d", k, st.sumDx / Double(st.n), st.sumDy / Double(st.n), st.n, st.fastBksp))
            }
        }
        lines.append("t_ms,type,key,dx,dy,extra")
        for r in snap {
            lines.append("\(r.tMs),\(r.type),\(r.key),\(r.dx),\(r.dy),\(r.extra)")
        }
        return lines.joined(separator: "\n") + "\n"
    }
}

// MARK: - 本地候选词屏蔽黑名单（解决静态词库 / 英文混输如 you'd 无法被 librime 删除的问题）
final class BlockedPhraseStore {
    static let shared = BlockedPhraseStore()
    private let defaults = UserDefaults.standard
    private let storageKey = "com.custom.ime.blockedPhrases.v1"
    private let lock = NSLock()
    private var table: [String: [String]] = [:]

    private init() {
        if let saved = defaults.dictionary(forKey: storageKey) as? [String: [String]] {
            table = saved
        }
    }

    private func normalizeKey(_ raw: String) -> String {
        raw.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()
    }

    func block(pinyin raw: String, word: String) {
        let key = normalizeKey(raw)
        let cleaned = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty, !cleaned.isEmpty else { return }
        lock.lock()
        var list = table[key] ?? []
        if !list.contains(cleaned) {
            list.append(cleaned)
            table[key] = list
        }
        let snapshot = table
        lock.unlock()
        defaults.set(snapshot, forKey: storageKey)
    }

    func isBlocked(pinyin raw: String, word: String) -> Bool {
        let key = normalizeKey(raw)
        guard !key.isEmpty else { return false }
        lock.lock()
        let hit = table[key]?.contains(word) ?? false
        lock.unlock()
        return hit
    }

    func blockedSet(for raw: String) -> Set<String> {
        let key = normalizeKey(raw)
        guard !key.isEmpty else { return [] }
        lock.lock()
        let result = Set(table[key] ?? [])
        lock.unlock()
        return result
    }
}

// MARK: - 4~6 位验证码正则识别器
enum VerificationCodeDetector {
    static func extractCode(from text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= 240 else { return nil }

        // 1. 整条本身就是 4~6 位纯数字
        if trimmed.range(of: #"^\d{4,6}$"#, options: .regularExpression) != nil {
            return trimmed
        }

        // 2. 包含验证码语义关键词的短信/通知文本
        let kwPattern = #"(验证码|校验码|动态码|安全码|确认码|登录码|认证码|提取码|code|otp|passcode|pin)"#
        guard trimmed.range(of: kwPattern, options: [.regularExpression, .caseInsensitive]) != nil else {
            return nil
        }

        // 3. 提取独立 4~6 位数字（前后不紧跟其他数字）
        let numPattern = #"(?<!\d)(\d{4,6})(?!\d)"#
        if let range = trimmed.range(of: numPattern, options: .regularExpression) {
            return String(trimmed[range])
        }
        return nil
    }
}

// MARK: - 文字大爆炸面板（逐字/标点/空格独立拆分 + 滑动连选 + 防遮挡 + 仅复制/上屏选中内容）
private final class BigBangOverlayView: UIView, UIGestureRecognizerDelegate {
    var onCopySelected: ((String) -> Void)?
    var onInsertSelected: ((String) -> Void)?
    var onSelectionTick: (() -> Void)?
    var onClose: (() -> Void)?

    private var sourceText: String = ""
    private var tokens: [String] = []
    private var selectedIndices: Set<Int> = []

    // 滑动连选状态
    private var dragStartIndex: Int?
    private var lastDragIndex: Int?
    private var dragTargetSelected: Bool = true
    private var preDragSelectedIndices: Set<Int> = []
    private lazy var swipeSelectPan: UIPanGestureRecognizer = {
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleSwipeSelect(_:)))
        pan.delegate = self
        pan.cancelsTouchesInView = true
        return pan
    }()

    private let headerBar = UIView()
    private let titleLabel = UILabel()
    private let closeButton = UIButton(type: .system)
    private let headerDivider = UIView()

    private let scrollView = UIScrollView()
    private let chipsContainer = UIView()
    private var chipButtons: [UIButton] = []

    private let footerBar = UIView()
    private let footerDivider = UIView()
    private let selectAllButton = UIButton(type: .system)
    private let copyButton = UIButton(type: .system)
    private let insertButton = UIButton(type: .system)

    private static let panelBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.14, alpha: 1.0) : UIColor(white: 0.95, alpha: 1.0) }
    private static let unselectedBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.28, alpha: 1.0) : .white }
    private static let selectedBg = UIColor.systemBlue

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Self.panelBg
        isOpaque = true
        clipsToBounds = true
        setupViews()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupViews() {
        scrollView.backgroundColor = Self.panelBg
        scrollView.clipsToBounds = true
        scrollView.showsVerticalScrollIndicator = true
        scrollView.alwaysBounceVertical = true
        scrollView.addGestureRecognizer(swipeSelectPan)
        addSubview(scrollView)
        scrollView.addSubview(chipsContainer)

        headerBar.backgroundColor = Self.panelBg
        addSubview(headerBar)
        headerDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.35)
        addSubview(headerDivider)

        footerBar.backgroundColor = Self.panelBg
        addSubview(footerBar)
        footerDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.35)
        addSubview(footerDivider)

        titleLabel.text = "文字大爆炸（点击或滑动选取）"
        titleLabel.font = .systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = .label
        titleLabel.lineBreakMode = .byTruncatingTail
        headerBar.addSubview(titleLabel)

        closeButton.setTitle("完成", for: .normal)
        closeButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        closeButton.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        headerBar.addSubview(closeButton)

        selectAllButton.setTitle("全选", for: .normal)
        selectAllButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        selectAllButton.addTarget(self, action: #selector(handleToggleSelectAll), for: .touchUpInside)
        footerBar.addSubview(selectAllButton)

        copyButton.setTitle("复制选中", for: .normal)
        copyButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        copyButton.backgroundColor = .systemBlue
        copyButton.setTitleColor(.white, for: .normal)
        copyButton.layer.cornerRadius = 8
        copyButton.layer.cornerCurve = .continuous
        copyButton.addTarget(self, action: #selector(handleCopySelected), for: .touchUpInside)
        footerBar.addSubview(copyButton)

        insertButton.setTitle("直接上屏", for: .normal)
        insertButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        insertButton.backgroundColor = Self.unselectedBg
        insertButton.setTitleColor(.label, for: .normal)
        insertButton.layer.cornerRadius = 8
        insertButton.layer.cornerCurve = .continuous
        insertButton.addTarget(self, action: #selector(handleInsertSelected), for: .touchUpInside)
        footerBar.addSubview(insertButton)
    }

    func load(text: String) {
        // v17 防 JetSam 内存峰值：单次文字大爆炸上限 500 字符
        sourceText = text.count > 500 ? String(text.prefix(500)) : text
        tokenizeAndBuildChips()
    }

    private func displayTitle(for token: String) -> String {
        if token == " " || token == "\u{00A0}" || token == "\t" { return "␣" }
        if token == "\n" { return "↵" }
        return token
    }

    private func isWhitespaceToken(_ token: String) -> Bool {
        return token == " " || token == "\u{00A0}" || token == "\t" || token == "\n"
    }

    /// 所有汉字、字母、数字、标点符号以及空格/换行全部拆成独立块
    private func tokenizeAndBuildChips() {
        selectedIndices.removeAll()
        dragStartIndex = nil
        lastDragIndex = nil
        preDragSelectedIndices.removeAll()
        chipButtons.forEach { $0.removeFromSuperview() }
        chipButtons.removeAll()

        tokens = sourceText.compactMap { ch in
            if ch == "\r" { return nil }
            return String(ch)
        }

        let font = UIFont.systemFont(ofSize: 17, weight: .regular)
        for (idx, charStr) in tokens.enumerated() {
            let btn = UIButton(type: .custom)
            btn.setTitle(displayTitle(for: charStr), for: .normal)
            btn.titleLabel?.font = font
            btn.setTitleColor(isWhitespaceToken(charStr) ? .secondaryLabel : .label, for: .normal)
            btn.backgroundColor = Self.unselectedBg
            btn.layer.cornerRadius = 8
            btn.layer.cornerCurve = .continuous
            btn.layer.shadowColor = UIColor.black.cgColor
            btn.layer.shadowOpacity = 0.08
            btn.layer.shadowOffset = CGSize(width: 0, height: 0.5)
            btn.layer.shadowRadius = 0.8
            btn.tag = idx
            btn.addTarget(self, action: #selector(handleTapChip(_:)), for: .touchUpInside)
            chipsContainer.addSubview(btn)
            chipButtons.append(btn)
        }

        scrollView.contentOffset = .zero
        updateFooterState()
        setNeedsLayout()
        layoutIfNeeded()
    }

    private func selectedMergedText() -> String {
        selectedIndices.sorted().map { tokens[$0] }.joined()
    }

    private func updateFooterState() {
        let count = selectedIndices.count
        let hasSelection = count > 0
        copyButton.isEnabled = hasSelection
        copyButton.alpha = hasSelection ? 1.0 : 0.45
        copyButton.setTitle(hasSelection ? "复制选中(\(count))" : "复制选中", for: .normal)

        insertButton.isEnabled = hasSelection
        insertButton.alpha = hasSelection ? 1.0 : 0.45

        selectAllButton.setTitle(count == tokens.count && !tokens.isEmpty ? "取消全选" : "全选", for: .normal)
    }

    private func refreshChipStyle(_ btn: UIButton, selected: Bool) {
        let idx = btn.tag
        let isSpace = (idx >= 0 && idx < tokens.count) ? isWhitespaceToken(tokens[idx]) : false
        btn.backgroundColor = selected ? Self.selectedBg : Self.unselectedBg
        btn.setTitleColor(selected ? .white : (isSpace ? .secondaryLabel : .label), for: .normal)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = bounds.width, h = bounds.height
        guard w > 0, h > 0 else { return }

        // 顶部下移 12pt，彻底避开 iOS 键盘顶部圆角边框遮挡
        let topOffset: CGFloat = 12
        let headerH: CGFloat = 38
        let footerH: CGFloat = 46

        headerBar.frame = CGRect(x: 0, y: topOffset, width: w, height: headerH)
        closeButton.frame = CGRect(x: w - 64, y: 0, width: 56, height: headerH)
        titleLabel.frame = CGRect(x: 14, y: 0, width: max(0, w - 84), height: headerH)
        headerDivider.frame = CGRect(x: 0, y: topOffset + headerH - 0.5, width: w, height: 0.5)

        let bodyY = topOffset + headerH
        let bodyH = max(0, h - bodyY - footerH)
        scrollView.frame = CGRect(x: 0, y: bodyY, width: w, height: bodyH)

        footerDivider.frame = CGRect(x: 0, y: h - footerH, width: w, height: 0.5)
        footerBar.frame = CGRect(x: 0, y: h - footerH, width: w, height: footerH)

        // 底部按钮顺序：[全选] ... [复制选中] [直接上屏]
        selectAllButton.frame = CGRect(x: 10, y: 6, width: 76, height: footerH - 12)
        let actionW = min(114, max(84, (w - 112) * 0.48))
        insertButton.frame = CGRect(x: w - actionW - 10, y: 6, width: actionW, height: footerH - 12)
        copyButton.frame = CGRect(x: insertButton.frame.minX - actionW - 8, y: 6, width: actionW, height: footerH - 12)

        // 流式排布独立单字/标点/空格块
        let paddingX: CGFloat = 10
        let paddingTop: CGFloat = 12
        let paddingBottom: CGFloat = 12
        let spacingX: CGFloat = 6
        let spacingY: CGFloat = 7
        let chipH: CGFloat = 34
        let maxW = max(40, w - paddingX * 2)
        let font = UIFont.systemFont(ofSize: 17, weight: .regular)

        var x = paddingX
        var y = paddingTop
        for btn in chipButtons {
            let text = btn.title(for: .normal) ?? ""
            let textW = ceil((text as NSString).size(withAttributes: [.font: font]).width)
            let chipW = min(maxW, max(34, textW + 14))
            if x + chipW > w - paddingX && x > paddingX {
                x = paddingX
                y += chipH + spacingY
            }
            btn.frame = CGRect(x: x, y: y, width: chipW, height: chipH)
            x += chipW + spacingX
        }

        let totalH = max(bodyH, y + chipH + paddingBottom)
        chipsContainer.frame = CGRect(x: 0, y: 0, width: w, height: totalH)
        scrollView.contentSize = CGSize(width: w, height: totalH)
    }

    // MARK: - 滑动连选命中与手势协调
    private func chipIndex(at pointInChips: CGPoint, maxSnapDist: CGFloat = 14) -> Int? {
        for btn in chipButtons {
            if btn.frame.insetBy(dx: -3, dy: -3).contains(pointInChips) {
                return btn.tag
            }
        }
        var bestIdx: Int? = nil
        var bestDistSq: CGFloat = maxSnapDist * maxSnapDist
        for btn in chipButtons {
            let clampedX = max(btn.frame.minX, min(pointInChips.x, btn.frame.maxX))
            let clampedY = max(btn.frame.minY, min(pointInChips.y, btn.frame.maxY))
            let dx = pointInChips.x - clampedX
            let dy = pointInChips.y - clampedY
            let distSq = dx * dx + dy * dy
            if distSq <= bestDistSq {
                bestDistSq = distSq
                bestIdx = btn.tag
            }
        }
        return bestIdx
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard gestureRecognizer === swipeSelectPan else { return true }
        let pt = swipeSelectPan.location(in: chipsContainer)
        guard chipIndex(at: pt, maxSnapDist: 16) != nil else { return false }

        // 内容未超出一屏时，任意方向滑动都直接触发连选
        if scrollView.contentSize.height <= scrollView.bounds.height + 2 {
            return true
        }
        // 内容超出一屏时，横向/斜向滑动触发连选，纯竖向滑动保留给滚动条
        let vel = swipeSelectPan.velocity(in: scrollView)
        return abs(vel.x) >= abs(vel.y) * 0.65
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }

    @objc private func handleSwipeSelect(_ pan: UIPanGestureRecognizer) {
        let pt = pan.location(in: chipsContainer)
        switch pan.state {
        case .began:
            guard let startIdx = chipIndex(at: pt, maxSnapDist: 18) else { return }
            dragStartIndex = startIdx
            lastDragIndex = startIdx
            preDragSelectedIndices = selectedIndices
            dragTargetSelected = !selectedIndices.contains(startIdx)
            applyDragSelection(to: startIdx)
            onSelectionTick?()
        case .changed:
            guard let currIdx = chipIndex(at: pt, maxSnapDist: 22), currIdx != lastDragIndex else { return }
            lastDragIndex = currIdx
            applyDragSelection(to: currIdx)
            onSelectionTick?()
        case .ended, .cancelled, .failed:
            dragStartIndex = nil
            lastDragIndex = nil
            preDragSelectedIndices.removeAll()
        default:
            break
        }
    }

    private func applyDragSelection(to currentIndex: Int) {
        guard let start = dragStartIndex else { return }
        let low = min(start, currentIndex)
        let high = max(start, currentIndex)
        var next = preDragSelectedIndices
        for i in low...high {
            if dragTargetSelected {
                next.insert(i)
            } else {
                next.remove(i)
            }
        }
        let changed = selectedIndices.symmetricDifference(next)
        selectedIndices = next
        for i in changed where i >= 0 && i < chipButtons.count {
            refreshChipStyle(chipButtons[i], selected: selectedIndices.contains(i))
        }
        updateFooterState()
    }

    @objc private func handleTapChip(_ sender: UIButton) {
        let idx = sender.tag
        if selectedIndices.contains(idx) {
            selectedIndices.remove(idx)
            refreshChipStyle(sender, selected: false)
        } else {
            selectedIndices.insert(idx)
            refreshChipStyle(sender, selected: true)
        }
        updateFooterState()
    }

    @objc private func handleToggleSelectAll() {
        if selectedIndices.count == tokens.count {
            selectedIndices.removeAll()
            for btn in chipButtons { refreshChipStyle(btn, selected: false) }
        } else {
            selectedIndices = Set(0..<tokens.count)
            for btn in chipButtons { refreshChipStyle(btn, selected: true) }
        }
        updateFooterState()
    }

    @objc private func handleCopySelected() {
        let text = selectedMergedText()
        guard !text.isEmpty else { return }
        onCopySelected?(text)
    }

    @objc private func handleInsertSelected() {
        let text = selectedMergedText()
        guard !text.isEmpty else { return }
        onInsertSelected?(text)
    }

    @objc private func handleClose() { onClose?() }
}

// MARK: - 兼容桌面端 Rime 的个人自造词存储（同时落盘标准 Rime .dict.yaml）
final class UserPhraseStore {
    static let shared = UserPhraseStore()
    private let defaults = UserDefaults.standard
    private let storageKey = "com.custom.ime.userPhrases.v1"
    private let maxEntries = 1000
    private let lock = NSLock()

    private struct Entry: Codable {
        let word: String
        var spacedPinyin: String?
        var count: Int
        var updatedAt: TimeInterval
    }

    private var table: [String: [Entry]] = [:]

    private init() {
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: [Entry]].self, from: data) {
            table = decoded
        }
    }

    private var rimeDictFilePath: String {
        let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first
            ?? NSTemporaryDirectory()
        let userDir = (docDir as NSString).appendingPathComponent("RimeUser")
        try? FileManager.default.createDirectory(atPath: userDir, withIntermediateDirectories: true, attributes: nil)
        return (userDir as NSString).appendingPathComponent("custom_user_phrases.dict.yaml")
    }

    func record(pinyin raw: String, spacedPinyin: String? = nil, word: String) {
        let key = raw.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "'", with: "").lowercased()
        let cleanedWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard key.count >= 2, cleanedWord.count >= 2, cleanedWord.count <= 12 else { return }
        guard key.allSatisfy({ $0 >= "a" && $0 <= "z" }) else { return }
        guard cleanedWord.unicodeScalars.contains(where: { $0.value >= 0x4E00 && $0.value <= 0x9FFF }) else { return }

        let cleanedSpaced = spacedPinyin?.replacingOccurrences(of: "'", with: " ").trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        lock.lock()
        var list = table[key] ?? []
        let now = Date().timeIntervalSince1970
        if let idx = list.firstIndex(where: { $0.word == cleanedWord }) {
            list[idx].count += 1
            list[idx].updatedAt = now
            if let sp = cleanedSpaced, !sp.isEmpty { list[idx].spacedPinyin = sp }
        } else {
            list.append(Entry(word: cleanedWord, spacedPinyin: cleanedSpaced, count: 1, updatedAt: now))
        }
        list.sort { $0.count != $1.count ? $0.count > $1.count : $0.updatedAt > $1.updatedAt }
        if list.count > 10 { list = Array(list.prefix(10)) }
        table[key] = list

        if table.count > maxEntries {
            let sortedKeys = table.keys.sorted { (table[$0]?.first?.updatedAt ?? 0) < (table[$1]?.first?.updatedAt ?? 0) }
            for k in sortedKeys.prefix(table.count - maxEntries) { table.removeValue(forKey: k) }
        }
        let snapshot = table
        lock.unlock()
        persistAsync(snapshot)
    }

    func remove(pinyin raw: String, word: String) {
        let key = raw.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "'", with: "").lowercased()
        lock.lock()
        var changed = false
        if var list = table[key] {
            let before = list.count
            list.removeAll { $0.word == word }
            if list.count != before {
                changed = true
                if list.isEmpty { table.removeValue(forKey: key) } else { table[key] = list }
            }
        }
        if !changed {
            for k in Array(table.keys) {
                guard var list = table[k] else { continue }
                let before = list.count
                list.removeAll { $0.word == word }
                if list.count != before {
                    changed = true
                    if list.isEmpty { table.removeValue(forKey: k) } else { table[k] = list }
                }
            }
        }
        let snapshot = table
        lock.unlock()
        if changed { persistAsync(snapshot) }
    }

    func matches(for raw: String) -> [String] {
        let key = raw.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "'", with: "").lowercased()
        guard key.count >= 2 else { return [] }
        lock.lock()
        let result = (table[key] ?? []).map { $0.word }
        lock.unlock()
        return result
    }

    func exportRimeDictText() -> String {
        lock.lock()
        let snapshot = table
        lock.unlock()
        return buildRimeDictYAML(from: snapshot)
    }

    @discardableResult
    func importRimeDictText(_ text: String) -> Int {
        var imported = 0
        lock.lock()
        let now = Date().timeIntervalSince1970
        for rawLine in text.split(whereSeparator: \.isNewline) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") || line.hasPrefix("---") || line.hasPrefix("...") || line.contains(":") { continue }
            let cols = line.split(separator: "\t").map { String($0).trimmingCharacters(in: .whitespaces) }
            guard cols.count >= 2 else { continue }
            let word = cols[0]
            let spaced = cols[1].lowercased()
            let compactKey = spaced.replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "'", with: "")
            let weight = (cols.count >= 3 ? Int(cols[2]) : nil) ?? 1
            guard word.count >= 2, compactKey.count >= 2, compactKey.allSatisfy({ $0 >= "a" && $0 <= "z" }) else { continue }

            var list = table[compactKey] ?? []
            if let idx = list.firstIndex(where: { $0.word == word }) {
                list[idx].count = max(list[idx].count, weight)
                list[idx].spacedPinyin = spaced
                list[idx].updatedAt = now
            } else {
                list.append(Entry(word: word, spacedPinyin: spaced, count: max(1, weight), updatedAt: now))
            }
            list.sort { $0.count > $1.count }
            table[compactKey] = list
            imported += 1
        }
        let snapshot = table
        lock.unlock()
        if imported > 0 { persistAsync(snapshot) }
        return imported
    }

    func flushToDisk() {
        lock.lock()
        let snapshot = table
        lock.unlock()
        persistSync(snapshot)
    }

    private func buildRimeDictYAML(from snapshot: [String: [Entry]]) -> String {
        var lines = [
            "# Rime user dictionary exported by MyRimeKeyboard",
            "# Compatible with Weasel / Squirrel / Hamster / Fcitx5-Rime",
            "---", "name: custom_user_phrases", "version: \"1.0\"", "sort: by_weight", "..."
        ]
        var allRows: [(word: String, code: String, weight: Int)] = []
        for (key, entries) in snapshot {
            for e in entries {
                let code = (e.spacedPinyin?.isEmpty == false) ? e.spacedPinyin! : key
                allRows.append((e.word, code, e.count))
            }
        }
        allRows.sort { $0.weight != $1.weight ? $0.weight > $1.weight : $0.code < $1.code }
        for row in allRows { lines.append("\(row.word)\t\(row.code)\t\(row.weight)") }
        return lines.joined(separator: "\n") + "\n"
    }

    private func persistAsync(_ snapshot: [String: [Entry]]) {
        DispatchQueue.global(qos: .utility).async { [weak self] in self?.persistSync(snapshot) }
    }

    private func persistSync(_ snapshot: [String: [Entry]]) {
        if let data = try? JSONEncoder().encode(snapshot) { defaults.set(data, forKey: storageKey) }
        try? buildRimeDictYAML(from: snapshot).write(toFile: rimeDictFilePath, atomically: true, encoding: .utf8)
    }
}

// MARK: - 离线高频联想 + 本地自学习二元词频模型（Bigram）
final class NextWordPredictor {
    static let shared = NextWordPredictor()

    private struct BigramEntry: Codable {
        let nextWord: String
        var count: Int
        var updatedAt: TimeInterval
    }

    private let defaults = UserDefaults.standard
    private let storageKey = "com.custom.ime.userBigrams.v1"
    private let maxSourceWords = 500
    private let maxTargetsPerSource = 6
    private let lock = NSLock()
    private var learned: [String: [BigramEntry]] = [:]

    private let starterMap: [String: [String]] = [
        "谢谢": ["你", "啦", "大家", "老板", "哈", "呀"], "好的": ["没问题", "收到", "谢谢", "呢", "呀"],
        "收到": ["谢谢", "好的", "马上", "啦"], "不好意思": ["打扰了", "久等了", "哈", "呀"],
        "麻烦": ["你", "您", "帮", "看下", "发一下"], "马上": ["到", "好", "发", "看", "来", "回"],
        "已经": ["好了", "发了", "到了", "收到", "处理"], "可以": ["的", "吗", "呀", "了", "先"],
        "没有": ["问题", "啊", "关系", "收到", "呢"], "没问题": ["的", "收到", "哈", "呀"],
        "晚上": ["好", "见", "吃什么", "一起"], "早上": ["好", "见", "起"],
        "明天": ["见", "再说", "上午", "下午", "有空"], "今天": ["下午", "晚上", "天气", "有空", "有点"],
        "怎么": ["了", "样", "说", "办", "回事"], "什么": ["时候", "意思", "情况", "地方", "东西"],
        "为什么": ["会", "不", "要", "这样"], "我": ["的", "也", "是", "们", "在", "去", "想", "先"],
        "你": ["好", "的", "们", "看", "说", "在", "先"], "他": ["们", "的", "说", "在", "是"],
        "她": ["们", "的", "说", "在", "是"], "我们": ["一起", "先", "这边", "明天", "可以"],
        "你们": ["那边", "先", "什么时候", "可以"], "还是": ["算了", "可以", "要", "不行", "有点"],
        "但是": ["我", "现在", "有点", "还是", "没"], "不过": ["我", "现在", "还是", "也", "可以"],
        "所以": ["我", "还是", "先", "才", "就"], "因为": ["我", "现在", "今天", "太", "有点"],
        "如果": ["有", "没问题", "可以", "方便", "需要"], "现在": ["就", "在", "有点", "方便", "可以"],
        "确实": ["是", "有点", "不错", "挺好", "可以"], "感觉": ["还行", "不错", "有点", "挺好", "不太"],
        "哈哈": ["哈哈", "太搞笑了", "真的吗", "可以"]
    ]

    private init() {
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: [BigramEntry]].self, from: data) {
            learned = decoded
        }
    }

    private func isValidChineseWord(_ w: String) -> Bool {
        guard !w.isEmpty, w.count <= 6 else { return false }
        return w.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
    }

    func recordTransition(from prev: String, to next: String) {
        let p = prev.trimmingCharacters(in: .whitespacesAndNewlines)
        let n = next.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValidChineseWord(p), isValidChineseWord(n) else { return }

        let now = Date().timeIntervalSince1970
        lock.lock()
        var list = learned[p] ?? []
        if let idx = list.firstIndex(where: { $0.nextWord == n }) {
            list[idx].count += 1
            list[idx].updatedAt = now
        } else {
            list.append(BigramEntry(nextWord: n, count: 1, updatedAt: now))
        }
        list.sort { $0.count != $1.count ? $0.count > $1.count : $0.updatedAt > $1.updatedAt }
        if list.count > maxTargetsPerSource { list = Array(list.prefix(maxTargetsPerSource)) }
        learned[p] = list

        if learned.count > maxSourceWords {
            let sortedKeys = learned.keys.sorted { (learned[$0]?.first?.updatedAt ?? 0) < (learned[$1]?.first?.updatedAt ?? 0) }
            for k in sortedKeys.prefix(learned.count - maxSourceWords) {
                learned.removeValue(forKey: k)
            }
        }
        let snap = learned
        lock.unlock()

        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            if let data = try? JSONEncoder().encode(snap) {
                self.defaults.set(data, forKey: self.storageKey)
            }
        }
    }

    func flushToDisk() {
        lock.lock()
        let snap = learned
        lock.unlock()
        if let data = try? JSONEncoder().encode(snap) {
            defaults.set(data, forKey: storageKey)
        }
    }

    func predictions(after word: String) -> [String] {
        var result: [String] = []
        var seen = Set<String>()

        func appendFrom(_ items: [String]?) {
            guard let items = items else { return }
            for item in items where seen.insert(item).inserted {
                result.append(item)
                if result.count >= 8 { return }
            }
        }

        lock.lock()
        let learnedDirect = learned[word]?.map { $0.nextWord }
        let learnedSuffix2 = word.count >= 2 ? learned[String(word.suffix(2))]?.map { $0.nextWord } : nil
        lock.unlock()

        appendFrom(learnedDirect)
        if result.count < 8 { appendFrom(learnedSuffix2) }
        if result.count < 8 { appendFrom(starterMap[word]) }
        if result.count < 8 && word.count >= 2 { appendFrom(starterMap[String(word.suffix(2))]) }
        if result.count < 8, let last = word.last { appendFrom(starterMap[String(last)]) }
        return result
    }

    /// 轻量汉字首字母映射：用于将前文 Bigram 预测词的首字转化为温和动态热区加权集合
    private static let commonCharInitials: [Character: Character] = [
        "的": "d", "了": "l", "是": "s", "在": "z", "我": "w", "有": "y", "和": "h", "就": "j",
        "不": "b", "人": "r", "都": "d", "一": "y", "上": "s", "也": "y", "很": "h", "到": "d",
        "说": "s", "要": "y", "去": "q", "你": "n", "会": "h", "着": "z", "没": "m", "看": "k",
        "好": "h", "这": "z", "个": "g", "们": "m", "来": "l", "为": "w", "大": "d", "中": "z",
        "国": "g", "可": "k", "以": "y", "发": "f", "吗": "m", "呀": "y", "呢": "n", "啊": "a",
        "哈": "h", "啦": "l", "问": "w", "题": "t", "收": "s", "谢": "x", "帮": "b", "先": "x",
        "再": "z", "下": "x", "明": "m", "今": "j", "晚": "w", "早": "z", "时": "s", "意": "y",
        "情": "q", "地": "d", "东": "d", "算": "s", "现": "x", "太": "t", "方": "f", "需": "x",
        "挺": "t", "还": "h", "见": "j", "吃": "c", "回": "h", "马": "m", "打": "d", "久": "j",
        "老": "l", "处": "c", "关": "g", "样": "y", "办": "b", "能": "n", "想": "x", "给": "g"
    ]

    func preferredInitials(after contextText: String) -> Set<Character> {
        let trimmed = contextText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }
        let suffix2 = trimmed.count >= 2 ? String(trimmed.suffix(2)) : trimmed
        let suffix1 = String(trimmed.suffix(1))
        var preds = predictions(after: suffix2)
        if preds.isEmpty && suffix1 != suffix2 {
            preds = predictions(after: suffix1)
        }
        var initials = Set<Character>()
        for w in preds.prefix(5) {
            if let first = w.first, let ini = Self.commonCharInitials[first] {
                initials.insert(ini)
            }
        }
        return initials
    }
}

// MARK: - 动态日期/时间/星期简码（rq / sj / xq）
private enum DynamicShortcutProvider {
    private static let dateCn: DateFormatter = { let f = DateFormatter(); f.dateFormat = "yyyy年M月d日"; return f }()
    private static let dateDash: DateFormatter = { let f = DateFormatter(); f.dateFormat = "yyyy-MM-dd"; return f }()
    private static let timeShort: DateFormatter = { let f = DateFormatter(); f.dateFormat = "HH:mm"; return f }()
    private static let timeFull: DateFormatter = { let f = DateFormatter(); f.dateFormat = "HH:mm:ss"; return f }()

    static func matches(for rawKey: String) -> [String] {
        let now = Date()
        switch rawKey {
        case "rq", "riqi": return [dateCn.string(from: now), dateDash.string(from: now)]
        case "sj", "shijian": return [timeShort.string(from: now), timeFull.string(from: now)]
        case "xq", "xingqi":
            let weekdays = ["星期日", "星期一", "星期二", "星期三", "星期四", "星期五", "星期六"]
            let wd = Calendar.current.component(.weekday, from: now)
            return (1...7).contains(wd) ? [weekdays[wd - 1]] : []
        default: return []
        }
    }
}

// MARK: - 剪贴板历史存储（独立沙盒 JSON 持久化 + 单条 60,000 字符上限 + 500 KB 非置顶容量软封顶）
final class ClipboardStore {
    static let shared = ClipboardStore()
    private let defaults = UserDefaults.standard
    private let legacyStorageKey = "com.custom.ime.clipboardHistory.v1"
    private let legacyPinnedKey = "com.custom.ime.clipboardPinned.v1"
    private let maxItems = 20
    private let maxCharsPerItem = 60_000
    private let maxNormalTotalBytes = 500 * 1024

    private struct PersistPayload: Codable {
        let pinned: [String]
        let normal: [String]
    }

    private(set) var pinnedItems: [String] = []
    private(set) var normalItems: [String] = []

    var allEntries: [(text: String, pinned: Bool)] {
        pinnedItems.map { ($0, true) } + normalItems.map { ($0, false) }
    }

    private var fileURL: URL {
        let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first
            ?? NSTemporaryDirectory()
        return URL(fileURLWithPath: docDir).appendingPathComponent("clipboard_history.json")
    }

    private init() {
        if let data = try? Data(contentsOf: fileURL),
           let payload = try? JSONDecoder().decode(PersistPayload.self, from: data) {
            pinnedItems = payload.pinned
            normalItems = payload.normal
        } else {
            // 首次启动无缝迁移旧 UserDefaults 剪贴板记录并清理旧键减负
            pinnedItems = defaults.stringArray(forKey: legacyPinnedKey) ?? []
            normalItems = defaults.stringArray(forKey: legacyStorageKey) ?? []
            if !pinnedItems.isEmpty || !normalItems.isEmpty {
                saveSync()
                defaults.removeObject(forKey: legacyPinnedKey)
                defaults.removeObject(forKey: legacyStorageKey)
            }
        }
    }

    func add(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let stored = text.count > maxCharsPerItem ? String(text.prefix(maxCharsPerItem)) : text
        if pinnedItems.contains(stored) { return }
        if let existingIdx = normalItems.firstIndex(of: stored) { normalItems.remove(at: existingIdx) }
        normalItems.insert(stored, at: 0)
        trimNormalItemsIfNeeded()
        saveAsync()
    }

    private func trimNormalItemsIfNeeded() {
        if normalItems.count > maxItems {
            normalItems = Array(normalItems.prefix(maxItems))
        }
        // 非置顶历史总容量软封顶 500 KB（始终保留最新 1 条，优先淘汰最旧的非置顶长条目）
        var totalBytes = normalItems.reduce(0) { $0 + $1.utf8.count }
        while totalBytes > maxNormalTotalBytes && normalItems.count > 1 {
            let removed = normalItems.removeLast()
            totalBytes -= removed.utf8.count
        }
    }

    func togglePin(at globalIndex: Int) {
        if globalIndex < pinnedItems.count {
            let item = pinnedItems.remove(at: globalIndex)
            normalItems.insert(item, at: 0)
            trimNormalItemsIfNeeded()
        } else {
            let normalIdx = globalIndex - pinnedItems.count
            guard normalIdx >= 0 && normalIdx < normalItems.count else { return }
            pinnedItems.insert(normalItems.remove(at: normalIdx), at: 0)
        }
        saveAsync()
    }

    func remove(at globalIndex: Int) {
        if globalIndex < pinnedItems.count {
            pinnedItems.remove(at: globalIndex)
        } else {
            let normalIdx = globalIndex - pinnedItems.count
            guard normalIdx >= 0 && normalIdx < normalItems.count else { return }
            normalItems.remove(at: normalIdx)
        }
        saveAsync()
    }

    func clearUnpinnedOrAll() {
        if !normalItems.isEmpty { normalItems.removeAll() } else { pinnedItems.removeAll() }
        saveAsync()
    }

    private func saveAsync() {
        let payload = PersistPayload(pinned: pinnedItems, normal: normalItems)
        let url = fileURL
        DispatchQueue.global(qos: .utility).async {
            if let data = try? JSONEncoder().encode(payload) {
                try? data.write(to: url, options: .atomic)
            }
        }
    }

    private func saveSync() {
        let payload = PersistPayload(pinned: pinnedItems, normal: normalItems)
        if let data = try? JSONEncoder().encode(payload) {
            try? data.write(to: fileURL, options: .atomic)
        }
    }
}

// MARK: - 离线 Emoji 表情联想词典（支持 SharedSupport/emoji.txt 扩展）
final class EmojiLookup {
    static let shared = EmojiLookup()
    private var map: [String: [String]] = [:]

    private init() {
        loadStarterTable()
        loadExternalTableIfPresent()
    }

    func emojis(for word: String, allowTailFallback: Bool = true, limit: Int = 2) -> [String] {
        guard !word.isEmpty else { return [] }
        if let exact = map[word], !exact.isEmpty {
            return Array(exact.prefix(limit))
        }
        guard allowTailFallback, word.count >= 2 else { return [] }
        // 词尾兜底匹配：优先后 2 字（如 笑死了 -> 笑死 / 吃大餐 -> 大餐），再降级后 1 字（如 好困 -> 困 / 没钱 -> 钱）
        let chars = Array(word)
        if chars.count >= 3 {
            let tail2 = String(chars.suffix(2))
            if let hit2 = map[tail2], !hit2.isEmpty {
                return Array(hit2.prefix(limit))
            }
            let head2 = String(chars.prefix(2))
            if let hitH2 = map[head2], !hitH2.isEmpty {
                return Array(hitH2.prefix(limit))
            }
        }
        let tail1 = String(chars.last!)
        if let hit1 = map[tail1], !hit1.isEmpty {
            return Array(hit1.prefix(min(1, limit)))
        }
        return []
    }

    private func loadExternalTableIfPresent() {
        let path = Bundle.main.path(forResource: "emoji", ofType: "txt", inDirectory: "SharedSupport")
            ?? (Bundle.main.bundlePath + "/SharedSupport/emoji.txt")
        guard let content = try? String(contentsOfFile: path, encoding: .utf8) else { return }
        for line in content.split(whereSeparator: \.isNewline) {
            let parts = line.split(separator: " ")
            guard parts.count >= 2 else { continue }
            let word = String(parts[0]), emoji = String(parts[1])
            guard GlyphRenderabilityFilter.shared.isRenderable(emoji) else { continue }
            var list = map[word] ?? []
            if !list.contains(emoji) { list.append(emoji); map[word] = list }
        }
    }

    private func loadStarterTable() {
        let entries: [([String], String)] = [
            (["火箭", "发射", "起飞"], "🚀"), (["火", "着火", "爆火", "热门", "红火"], "🔥"),
            (["太阳", "晴天", "阳光", "晴"], "☀️"), (["月亮", "赏月", "晚安"], "🌙"),
            (["星星", "星", "闪亮"], "⭐"), (["云", "多云", "白云"], "☁️"),
            (["雨", "下雨", "暴雨"], "🌧️"), (["雪", "下雪", "雪花"], "❄️"),
            (["闪电", "雷", "打雷"], "⚡"), (["彩虹"], "🌈"), (["水", "水滴", "流汗"], "💧"),
            (["花", "鲜花", "樱花"], "🌸"), (["玫瑰", "玫瑰花"], "🌹"), (["向日葵"], "🌻"),
            (["树", "大树"], "🌳"), (["圣诞节", "圣诞树", "圣诞"], "🎄"),
            (["哈哈", "哈哈哈", "笑", "开心", "高兴", "快乐"], "😄"), (["笑哭", "笑死", "破防"], "😂"),
            (["微笑", "呵呵"], "🙂"), (["偷笑", "坏笑", "嘿嘿"], "😏"),
            (["喜欢", "色", "花痴", "好看"], "😍"), (["亲亲", "么么哒", "吻"], "😘"),
            (["酷", "帅", "墨镜"], "😎"), (["害羞", "脸红"], "😳"),
            (["思考", "想想", "疑问"], "🤔"), (["无语", "沉默", "面无表情"], "😑"),
            (["汗", "尴尬", "擦汗"], "😅"), (["哭", "难过", "伤心", "呜呜", "大哭"], "😭"),
            (["生气", "愤怒", "气死", "滚"], "😡"), (["惊讶", "震惊", "卧槽", "天哪"], "😱"),
            (["睡觉", "困", "睡了", "犯困"], "😴"), (["生病", "发烧", "感冒"], "🤒"),
            (["口罩"], "😷"), (["吐", "恶心", "呕吐"], "🤮"), (["闭嘴", "嘘"], "🤫"), (["晕", "头晕"], "😵"),
            (["赞", "点赞", "棒", "厉害", "牛", "优秀", "强"], "👍"), (["踩", "差评", "不行"], "👎"),
            (["好的", "可以", "没问题"], "👌"), (["鼓掌", "掌声", "啪啪啪"], "👏"),
            (["拜托", "祈祷", "感谢", "谢谢", "保佑"], "🙏"), (["握手", "合作", "成交"], "🤝"),
            (["加油", "冲", "健身", "力量"], "💪"), (["耶", "胜利", "剪刀手"], "✌️"),
            (["再见", "拜拜", "挥手"], "👋"), (["爱心", "爱", "爱你", "心", "心动"], "❤️"), (["心碎"], "💔"),
            (["猫", "猫咪", "小猫", "布偶猫"], "🐱"), (["狗", "狗狗", "小狗", "汪"], "🐶"),
            (["猪", "小猪"], "🐷"), (["兔", "兔子", "小兔"], "🐰"), (["熊", "小熊"], "🐻"),
            (["熊猫"], "🐼"), (["牛", "小牛"], "🐮"), (["虎", "老虎"], "🐯"), (["龙", "🐉"], "🐉"),
            (["蛇"], "🐍"), (["马", "🐴"], "🐴"), (["羊", "🐑"], "🐑"), (["猴", "猴子"], "🐵"),
            (["鸡"], "🐔"), (["鱼", "摸鱼"], "🐟"), (["鸟", "小鸟"], "🐦"), (["蝴蝶"], "🦋"),
            (["咖啡", "美式", "拿铁"], "☕"), (["茶", "喝茶", "绿茶"], "🍵"), (["奶茶"], "🧋"),
            (["啤酒", "喝酒"], "🍺"), (["干杯", "碰杯"], "🍻"), (["红酒"], "🍷"),
            (["蛋糕", "生日", "生日快乐"], "🎂"), (["苹果"], "🍎"), (["西瓜", "吃瓜"], "🍉"),
            (["草莓"], "🍓"), (["桃子", "桃"], "🍑"), (["香蕉"], "🍌"), (["葡萄"], "🍇"),
            (["橘子", "橙子"], "🍊"), (["柠檬", "酸"], "🍋"), (["汉堡"], "🍔"), (["披萨"], "🍕"),
            (["薯条"], "🍟"), (["面", "面条", "拉面", "米线"], "🍜"), (["饭", "米饭", "吃饭", "干饭"], "🍚"),
            (["饺子"], "🥟"), (["火锅"], "🍲"), (["冰淇淋", "雪糕"], "🍦"), (["巧克力"], "🍫"), (["糖", "糖果"], "🍬"),
            (["车", "汽车", "开车"], "🚗"), (["出租车", "打车"], "🚕"), (["公交", "公交车", "大巴"], "🚌"),
            (["火车", "高铁", "动车"], "🚄"), (["地铁"], "🚇"), (["飞机", "航班", "出差"], "✈️"),
            (["船", "轮船"], "🚢"), (["自行车", "骑车"], "🚲"), (["摩托车", "电驴", "电动车"], "🏍️"),
            (["家", "回家", "房子"], "🏠"), (["公司", "上班", "办公室"], "🏢"), (["医院"], "🏥"),
            (["学校"], "🏫"), (["酒店"], "🏨"), (["地球", "世界"], "🌍"),
            (["钱", "发财", "有钱", "赚钱"], "💰"), (["红包"], "🧧"), (["礼物", "送礼"], "🎁"),
            (["气球"], "🎈"), (["恭喜", "庆祝", "祝贺", "太好了"], "🎉"), (["烟花", "新年"], "🎆"),
            (["奖杯", "冠军"], "🏆"), (["金牌", "第一"], "🥇"), (["足球"], "⚽"), (["篮球"], "🏀"),
            (["羽毛球"], "🏸"), (["乒乓球"], "🏓"), (["游泳"], "🏊"), (["跑步"], "🏃"),
            (["游戏", "打游戏", "开黑"], "🎮"), (["音乐", "听歌"], "🎵"), (["唱歌", "演唱会"], "🎤"),
            (["电影", "看电影"], "🎬"), (["拍照", "相机"], "📷"), (["手机", "电话"], "📱"),
            (["电脑"], "💻"), (["邮件", "邮箱"], "📧"), (["书", "看书", "学习"], "📖"),
            (["日历", "日程"], "📅"), (["时间", "闹钟", "迟到"], "⏰"), (["钥匙"], "🔑"),
            (["锁", "密码"], "🔒"), (["想法", "灵感", "灯泡"], "💡"), (["垃圾"], "🗑️"),
            (["电池", "充电", "没电"], "🔋"), (["药", "吃药"], "💊"), (["眼镜"], "👓"),
            (["衣服"], "👕"), (["鞋", "鞋子"], "👟"), (["皇冠"], "👑"), (["钻石"], "💎"), (["戒指", "结婚"], "💍"),
            (["警告", "注意", "危险"], "⚠️"), (["禁止", "严禁"], "🚫"), (["对", "完成", "通过", "确认"], "✅"),
            (["错", "错误", "失败"], "❌"), (["问号"], "❓"), (["满分", "百分百"], "💯"),
            (["炸弹", "爆炸", "炸了"], "💣"), (["便便", "屎"], "💩"), (["鬼"], "👻"), (["机器人"], "🤖"),
            (["早安", "早上好"], "☀️"), (["眼睛", "看", "盯"], "👀"), (["捂脸", "社死", "没眼看"], "🤦"),
            (["狗头", "保命"], "🐶"), (["摸头", "安慰"], "🤗"), (["吃惊", "哇"], "😮"),
            (["委屈", "可怜"], "🥺"), (["裂开", "崩溃"], "🤯"), (["比心", "笔芯"], "🫶"),
            (["干饭", "好吃", "美味", "香"], "😋"), (["打卡", "签到"], "📍"), (["出发", "走起"], "🏃")
        ]
        for (words, emoji) in entries {
            for word in words {
                var list = map[word] ?? []
                if !list.contains(emoji) { list.append(emoji); map[word] = list }
            }
        }
    }
}

// MARK: - 汉字首笔画查询（1=一横 2=丨竖 3=丿撇 4=丶点 5=乛折；内置 2,500+ 高频字表 + 支持 SharedSupport/first_strokes.txt 全量覆盖）
final class FirstStrokeLookup {
    static let shared = FirstStrokeLookup()
    private var map: [Character: Int] = [:]

    private init() {
        loadStarterTable()
        loadExternalTableIfPresent()
    }

    func stroke(for word: String) -> Int? {
        guard word.count == 1, let ch = word.first else { return nil }
        if let exact = map[ch] { return exact }
        return Self.kangxiBlockStroke(for: ch)
    }

    /// 基于 Unicode 基本区（U+4E00~U+9FA5）严格按康熙部首排序的特性，为未在精校表中的生僻字提供 O(1) 首笔画兜底
    private static func kangxiBlockStroke(for ch: Character) -> Int? {
        guard let v = ch.unicodeScalars.first?.value, (0x4E00...0x9FA5).contains(v) else { return nil }
        switch v {
        case 0x4EBA...0x513E: return 3 // 亻/人
        case 0x51AB...0x51DF: return 4 // 冫
        case 0x53E3...0x56D6: return 2 // 口
        case 0x571F...0x58E9: return 1 // 土
        case 0x5973...0x5B4F: return 5 // 女
        case 0x5B50...0x5B7F: return 5 // 子
        case 0x5B80...0x5BF7: return 4 // 宀
        case 0x5C38...0x5C6E: return 5 // 尸
        case 0x5C71...0x5DD9: return 2 // 山
        case 0x5DFE...0x5E71: return 2 // 巾
        case 0x5E7F...0x5EF3: return 4 // 广
        case 0x5F13...0x5F4F: return 5 // 弓
        case 0x5F73...0x5FC2: return 3 // 彳
        case 0x5FC4...0x6207: return 4 // 忄/心
        case 0x624E...0x652E: return 1 // 扌
        case 0x65E5...0x66F7: return 2 // 日
        case 0x6708...0x6727: return 3 // 月
        case 0x6728...0x6B1F: return 1 // 木
        case 0x6C3E...0x706A: return 4 // 氵
        case 0x706B...0x7229: return 4 // 火
        case 0x725B...0x72AA: return 3 // 牛/牜
        case 0x72AD...0x737F: return 3 // 犭
        case 0x7389...0x74DB: return 1 // 王/玉
        case 0x7530...0x758A: return 2 // 田
        case 0x7592...0x7675: return 4 // 疒
        case 0x767D...0x76AB: return 3 // 白
        case 0x76EE...0x77D7: return 2 // 目
        case 0x77F3...0x7939: return 1 // 石
        case 0x793A...0x79B7: return 4 // 礻/示
        case 0x79BE...0x7A73: return 3 // 禾
        case 0x7A74...0x7ACA: return 4 // 穴
        case 0x7ACB...0x7AF8: return 4 // 立
        case 0x7AF9...0x7C72: return 3 // 竹
        case 0x7C73...0x7CF7: return 4 // 米
        case 0x7CF8...0x7F35: return 5 // 糸/纟
        case 0x7F8A...0x7FBC: return 4 // 羊
        case 0x7FBD...0x7FFF: return 5 // 羽
        case 0x8033...0x807E: return 1 // 耳
        case 0x8089...0x81E2: return 3 // 肉/月旁
        case 0x821F...0x826D: return 3 // 舟
        case 0x8278...0x864C: return 1 // 艹
        case 0x866B...0x883F: return 2 // 虫
        case 0x8863...0x897E: return 4 // 衣/衤
        case 0x8A00...0x8C36: return 4 // 言/讠
        case 0x8C9D...0x8D63: return 2 // 貝/贝
        case 0x8D70...0x8DB2: return 1 // 走
        case 0x8DB3...0x8EAE: return 2 // 足
        case 0x8ECA...0x8F9A: return 1 // 車/车
        case 0x91D1...0x9576: return 3 // 金/钅
        case 0x9580...0x95E7: return 2 // 繁体門
        case 0x95E8...0x961D: return 4 // 简体门
        case 0x961C...0x96B8: return 5 // 左阝
        case 0x96E8...0x9751: return 1 // 雨
        case 0x9769...0x97C9: return 1 // 革
        case 0x98DF...0x9995: return 3 // 食/饣
        case 0x99AC...0x9A6B: return 2 // 繁体馬
        case 0x9A6C...0x9AA7: return 5 // 简体马
        case 0x9B5A...0x9CE4: return 3 // 魚/鱼
        case 0x9CE5...0x9E74: return 3 // 鳥/鸟
        default: return nil
        }
    }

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
            (1, "一丁七万丈三上下不与丐丑专且世丙业丛东丝丢两严丧丽举事二于亏云互五井亚些亟元克共其再匪匹区医匿十卖厂厅历厉压厌厕厘厚原厢厦厨厮取可土圣在圩地场均坊坎坏坐坑块坚坛坝坞坟坠坡坤坦坪坯坷垃垄型垒垛垢垦垫垮埃埋城埔域埠培基堆堕堡堤堪堰堵塌塑塔塘塞填境墅墓墙增墨墩壁壑声夏大天太夫夭央夯夷夸夹夺奇奈奉奋契奔奖套奥妻姜威寸寺寿封屯工左巧巨巩巫差布干平幸开戈戊戌戍戎成戒或戚截戴扑扒打扔托扛扣执扩扫扬扭扮扯扰扳扶批扼找承技抄抉把抑抒抓投抖抗折抚抛抠抡抢护报披抬抱抵抹押抽抿拂拄担拆拇拈拉拌拍拎拐拒拓拔拖拗拘拙招拟拢拣拥拦拧拨择括拭拯拱拳拴拷拼拽拾拿持挂指按挎挑挖挚挛挝挟挠挡挣挤挥挨挪挫振挺挽捂捅捆捉捍捎捏捐捕捞损捡换捣捧据捶捷捻掀掂掇授掉掏掐排掖掘掠探接控推掩措掬掰掷掸掺揉揍描提插揖揣揩揪揭援揽搀搁搂搅搏搓搜搞搬搭携摄摆摇摊摔摘摧摩摸摹撑撒撕撞撤撩撬播撮撰撵撼擂擅操擎擒擦攀支改政故教散数整无既更期木未末本术朱朴朵机朽杀杂权杆杈杉李杏材村杖杜杞束杠条来杨杭杯杰松板极构枇枉析枕林枚果枝枢枣枪枫枯架柄柏某柑染柜柠查柬柯柱柳柴柿标栈栋栏树栓栖栗校株样核根格栽桂桃桅框案桌桐桑桓桔档桥桦桩桶梁梅梆梗梢梦梧梨梭梯械梳检棉棋棍棒棕棘棚棠森棱棵棺椅植椎椒椰楞楷楼概榄榆榕榛榜榨槽模横樱橡橱檀欺正歪毒爽牙玉王玖玛玩玫环现玲玻珀珊珍珠班球琅理琉琐琢琥琪琳琴琵琶琼瑛瑞瑟瑰瑶璃璞璧百石矿码砂砌砍研砖砚砧破砸础硅硕硝硫硬确硼碎碑碗碟碧碰碳碴磁磨磷礁示票祭禁素而耍耐耳聊职联聘聚聪艾节芋芍芒芙芝芦芬芭花芳芹芽苇苍苏苑苔苗苟若苦苫苯英苹茂范茄茅茉茎茗茧茨茫茶茸荆草荐荒荔荚荡荣荤荧荫药荷莉莎莓莫莱莲获莹莽菇菊菌菜菠菩菱菲萌萎萝萤营萧萨落著葛葡董葫葬葱葵蒂蒙蒜蒸蓄蓉蓝蓬蔑蔓蔗蔚蔡蔬蔽蕉蕊蕴蕾薄薪薯藏藤藩藻表西要覆规豆赤赦赫走赴赵赶起趁超越趋趟趣车轧轨轩转轮软轰轻载轿较辅辆辉辑输辕辖辙邪酌配酒酣酥酪酬酷酸酿醉醋醒雅雨雪雯零雷雹雾需震霉霍霓霜霞露霸霹青静面革鞋鞍鞠鞭韦韧韩顶项顺须顽顾顿颁预领颇颈频颗题颜额颠飘黄鼓龙"),
            (2, "中丰串临兄光党内冈北卓占卡卢卤口古句另叨叩只叫召叮台史右叶号司叹叼叽吁吃各合吉吊同名后吏吐向吓吗君吝吞吟吠否吧吨吩含听吭吮吱吴吵吸吹吻吼呀呆呈告呐呕员呛呜呢周味呵呼命咀咂咄咆咋和咏咐咒咔咕咖咙咚咛咬咱咳咸咽哀品哄哆哇哈哉响哎哑哗哟哥哨哩哪哭哮哲哺哼唁唆唇唉唐唤唧售唯唱唾啃商啊啡啤啥啦啧啪啬啸喂喇喊喜喝喵喷喻嗅嗓嗜嗦嗨嗯嘉嘘嘛嘴嘻嘿器噪噬嚼囊四回因团园困围固国图圆圈堂小少尖尘尚尝山屹屿岁岂岐岗岚岛岩岭岸峡峰峻崇崎崩嵌巍巾币帅帆师希帐帕帖帘帚帝带席帮常帽幅幕归当彪影悲掌斐日旦旧旨早旬旭旱时旺昂昆昌明昏易昔星映春昨昭是昵昼显晃晋晒晓晕晚晨普景晰晴晶智暂暑暖暗暮暴曙曝止此步武歧水田由甲申电男甸画界畏畔留畜略番畸皿盂盆盈益盎监盒盔盖盘盛盟目盯盲直相盼盾省眉真眠眨眩眶眸眺眼着睁睐睛睡督睦瞄瞅瞒瞧瞪瞬瞳瞻网肉肖虎虏虐虑虚虞虫虱虹虽虾蚀蚁蚂蚊蚕蚜蛇蛋蛙蛛蛟蛤蛮蛰蛾蜂蜜蜡蜥蜻蝉蝶融螺蟹蠢裳裴见贝贞负贡财责贤败账货贩贪贫贬购贮贯贱贴贵贷贸费贺贼贾贿赂赃资赊赋赌赏赐赔赖赚赛赞赠足趴跃跌跑跛距跟跨跪路跳践踏踢踩踪蹄辈非靠骨黑黔默"),
            (3, "丘个乃久么乒乖乘九乞乱乳人亿什仁仆仇今介仍从仑仓仔他仗付仙代令以仪们仰仲件价任份仿企伊伍伏伐休众优伙会伟传伤伦伪伯估伴伸似伽但位低住佐佑体何余佛作你佣佩佬佳使侃侄例侍供依侠侣侦侧侨侮侯侵便促俄俊俗保信修俯俱倍倒倔候倚借倡倦倩值倾假偏做停健偶偷偿傀傅傍储傲傻像僧僵儒儿先免兔入八兵几凡凤凭凯凰利千升午华协卑卒及反受垂失射尔岳年彩往征径待很律徐徒得徘徙御微德息我所手拜斤斥月有朋服朗望朝欠次欢欣欧欲款歇歉歌毛气氛氟氢氧氮氯爪爬爱爵父爷爸爹片版牌牒牛牡牢牧物牲牵特犀犬犯状狂狐狗狠狡独狭狮狱狼猎猛猜猫献猴瓜瓢瓣瓦瓶瓷甘甚甜生用甩畅疏疑白皂的皆皇皎皑看矢知矩矫短矮禾秀私秃秋种科秒秘租秤秦秩积称移秽稀程稍税稚稳稻稼稽稿穆竹竺竿笃笋笑笔笛笠符笨第等筋筑筒答策筛筝筹签简算管箭箱篇篮篱籍系繁肋肌肚肝肠股肥肩肯育肺肾胃胆背胎胖胜胞胡胸能脆脉脊脏脑脓脚脱脸脾腊腐腹腾腿臂自臭舟航般舰船艇血衅行衍衔街衡质身躯躲躺辞迈迎运近返还这进远违连迫述迷追退送适逃选逊透逐递途逗通逛逝速造逢逮逸逼遇遍道遗遥遭遮遵避邀采重金钅针钉钊钎钒钓钙钛钞钟钠钢钥钦钧钩钮钱钳钻钾铁铂铃铅铆铜铝铬铭铮铰铲银铸铺链销锁锅锋错锡锤锦锭键锯锰镜长风饥饭饮饰饱饲饵饶饺饼饿馅馆馈鬼魂魄魅魏魔鱼鲁鲜鲤鲸鳄鸟鸠鸡鸣鸥鸦鸭鸯鸳鸽鸿鹅鹤鹰鼻"),
            (4, "为主义之亡交亦产享京亭亮亲六冬冯冰决况冶冷准凉凌减凑凝初判前剪半卷叛启善头宁它宇守安宋完宏宗官宙定宛宜宝实宠审客宣室宪宫害宴家容宽宾宿寂寄密富寒察寡市并广庄庆庇床序库应底店庙府庞废度座庭康庸廉廊弃心必忆忏忘忙快忱怀态怒怕怜思急怨怪总恋恐恒恢恨恩恶悦悬情惊惜惠想惹意感愧慈慢懂懒户房扁扇文斋斗料斜方施旁旅族旗曾毫永汁求汇汉汗汝江池污汤汪汰汲汹汽汾沁沃沈沉沐沙沛沟没沧河油治沿泄泉泊泌法泛泡波泣泥注泪泳泽洋洗洛洞津洪洲活洽派流浅浊测济浑浓浙浩浪浮浴海涂消涉涌涨液涵淋淡深混清渐渡渣温港渴游渺湖湘湾湿溃源溜溪溶滑滚满滤滥滨滴漂漆漏演漠漫激灌火灭灯灰灵灶灼灿炉炎炒炫炮炸点烂烈烤烦烧热烹焦煎煮燃爆疗疚疤疫疲疼疾病症痒痕痘痛痢瘟瘤瘦癌盗礼社祖祝神祥祸禄禅福究穷空穿突窃窄窗窝窟立站竞竟章童竭端米类粉粒粗粘粮粹精糊糕糖糟糠羊美羞羡群羹衣补衫衬衰衷袋袍袖被袭装裕裙裤裸言誉警计订认讨让训议讯记讲讳讶许论讼讽设访诀证评诅识诈诉诊词译试诗诚话诞询诣该详语误诱诲说诵请诸诺读课谁调谅谈谋谍谎谐谓谢谨谱辛辣辨辩门闪闭问闯闲间闷闹闻闽阀阁阅阉阎阐阔音韵首高齐"),
            (5, "也习书买了允充力劝办加务动助努劲劳势勇勉勒勤卫印即却卸参又叉双发叠女奴奶奸好如妇妈妖妙妥妨妹姆姐姑姓委姿娃娘娱娶婆婚婶媒嫁嫩子孔孙孤孩对寻导将尊尸尺尼尽尾局层居屈屋屎屏屑展属屠屡履己已巴巷幻幼幽延廷建异弄弊式弓引弗弘弟张弥弦弧弯弱弹强录彗形彭恳戏柔民皮矛红约级纪纯纲纳纵纷纸纹纺纽线练组绅细织终绊绍经结绕绘给绝统继绩绪续维绵综绿缓编缘缚缝缩缴羽翅翔翻耀艰观那队防阳阴阵阶阻阿附际陆陈降限院除险陪陶陷隆随隐隔障难飞马驰驱驳驴驶驹驻驾驿骂骄验骑骗骚骤")
        ]
        map.reserveCapacity(2593)
        for (code, chars) in groups { for ch in chars { map[ch] = code } }
        let extraOverrides: [(Int, String)] = [
            (1, "欹乾綦碁耆颀荠"),
            (2, "豈"),
            (3, "憩炁俟"),
            (4, "柒麒齊啟綮")
        ]
        for (code, chars) in extraOverrides { for ch in chars { map[ch] = code } }
    }
}

// MARK: - 汉字声调与读音查询（iOS 原生 CFStringTransform 离线覆盖全 20,902+ 汉字 + 常见多音字按当前拼音精准覆写 + 缓存）
final class CharToneLookup {
    static let shared = CharToneLookup()
    private var externalMap: [Character: Int] = [:]
    private var cache: [Character: (base: String, tone: Int)] = [:]
    private let lock = NSLock()

    /// 高频多音字按当前输入拼音的精准声调覆写表（避免 CFStringTransform 只返回主读音导致多音字归类偏差）
    private static let polyphoneOverrides: [String: [Character: Int]] = [
        "qi": ["期": 1, "栖": 1, "缉": 1, "蹊": 1, "其": 2, "奇": 2, "齐": 2, "骑": 2, "耆": 2, "俟": 2, "荠": 2, "起": 3, "稽": 3, "绮": 3, "气": 4, "契": 4, "亟": 4],
        "ji": ["奇": 1, "期": 1, "缉": 1, "稽": 1, "给": 3, "系": 4, "济": 4, "齐": 4, "亟": 2],
        "xing": ["行": 2, "兴": 1, "省": 3],
        "hang": ["行": 2],
        "chang": ["长": 2, "场": 3],
        "zhang": ["长": 3, "涨": 3],
        "chong": ["重": 2],
        "zhong": ["重": 4, "中": 1, "种": 3],
        "le": ["乐": 4, "了": 4],
        "yue": ["乐": 4],
        "de": ["得": 2, "地": 4],
        "dei": ["得": 3],
        "di": ["地": 4, "的": 4],
        "he": ["和": 2],
        "huo": ["和": 2],
        "wei": ["为": 4],
        "fa": ["发": 1],
        "shu": ["数": 4],
        "chao": ["朝": 2],
        "zhao": ["朝": 1, "着": 2],
        "zhe": ["着": 2],
        "tiao": ["调": 2],
        "diao": ["调": 4],
        "jue": ["觉": 2, "角": 2],
        "jiao": ["觉": 4, "教": 4, "角": 3],
        "hai": ["还": 2],
        "huan": ["还": 2],
        "cha": ["差": 4],
        "chai": ["差": 1],
        "chuan": ["传": 2],
        "zhuan": ["传": 4, "转": 3],
        "dou": ["都": 1],
        "du": ["都": 1, "度": 4],
        "hao": ["好": 3],
        "kong": ["空": 1],
        "luo": ["落": 4],
        "la": ["落": 4],
        "mei": ["没": 2],
        "mo": ["没": 4, "模": 2],
        "mu": ["模": 2],
        "nan": ["难": 2],
        "ning": ["宁": 2],
        "qiang": ["强": 2],
        "qie": ["切": 1, "契": 4],
        "qu": ["曲": 1],
        "san": ["散": 4],
        "shao": ["少": 3],
        "sheng": ["省": 3, "盛": 4],
        "cheng": ["盛": 2, "称": 1],
        "shuo": ["说": 1],
        "si": ["似": 4, "俟": 4],
        "shi": ["似": 4, "匙": 2],
        "xi": ["系": 4, "栖": 1],
        "xiang": ["相": 1, "降": 2],
        "jiang": ["降": 4, "强": 4],
        "xue": ["血": 4],
        "xie": ["血": 3, "解": 4],
        "ying": ["应": 1],
        "zai": ["载": 4],
        "zang": ["藏": 4, "脏": 1],
        "cang": ["藏": 2],
        "zhi": ["只": 3],
        "gan": ["干": 1, "乾": 1],
        "qian": ["乾": 2]
    ]

    private init() {
        loadExternalTableIfPresent()
    }

    private func loadExternalTableIfPresent() {
        let path = Bundle.main.path(forResource: "char_tones", ofType: "txt", inDirectory: "SharedSupport")
            ?? (Bundle.main.bundlePath + "/SharedSupport/char_tones.txt")
        guard let content = try? String(contentsOfFile: path, encoding: .utf8) else { return }
        for line in content.split(whereSeparator: \.isNewline) {
            let parts = line.split(separator: " ")
            if parts.count >= 2, let ch = parts[0].first, let code = Int(parts[1]), (1...4).contains(code) {
                externalMap[ch] = code
            }
        }
    }

    static func isCJKChar(_ text: String) -> Bool {
        guard text.count == 1, let v = text.unicodeScalars.first?.value else { return false }
        return (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v)
    }

    private func mandarinInfo(for ch: Character) -> (base: String, tone: Int)? {
        lock.lock()
        if let cached = cache[ch] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        let mutable = NSMutableString(string: String(ch)) as CFMutableString
        guard CFStringTransform(mutable, nil, kCFStringTransformMandarinLatin, false) else { return nil }
        let latin = (mutable as String).lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !latin.isEmpty else { return nil }

        var tone = 0
        var base = ""
        base.reserveCapacity(latin.count)
        for c in latin {
            switch c {
            case "ā": tone = 1; base.append("a")
            case "á": tone = 2; base.append("a")
            case "ǎ": tone = 3; base.append("a")
            case "à": tone = 4; base.append("a")
            case "ē": tone = 1; base.append("e")
            case "é": tone = 2; base.append("e")
            case "ě": tone = 3; base.append("e")
            case "è": tone = 4; base.append("e")
            case "ī": tone = 1; base.append("i")
            case "í": tone = 2; base.append("i")
            case "ǐ": tone = 3; base.append("i")
            case "ì": tone = 4; base.append("i")
            case "ō": tone = 1; base.append("o")
            case "ó": tone = 2; base.append("o")
            case "ǒ": tone = 3; base.append("o")
            case "ò": tone = 4; base.append("o")
            case "ū": tone = 1; base.append("u")
            case "ú": tone = 2; base.append("u")
            case "ǔ": tone = 3; base.append("u")
            case "ù": tone = 4; base.append("u")
            case "ǖ": tone = 1; base.append("v")
            case "ǘ": tone = 2; base.append("v")
            case "ǚ": tone = 3; base.append("v")
            case "ǜ": tone = 4; base.append("v")
            case "ü": base.append("v")
            default:
                if c.isASCII && c.isLetter { base.append(c) }
            }
        }
        guard !base.isEmpty else { return nil }
        let info = (base: base, tone: tone)
        lock.lock()
        if cache.count > 4000 { cache.removeAll(keepingCapacity: true) }
        cache[ch] = info
        lock.unlock()
        return info
    }

    private func normalizedBase(_ s: String) -> String {
        let lower = s.lowercased()
        // 统一处理 j/q/x/y 后的 u 与 v，以及常见模糊音比较
        return lower.replacingOccurrences(of: "ü", with: "v")
    }

    private func fuzzyCanonical(_ s: String) -> String {
        var r = normalizedBase(s).replacingOccurrences(of: "v", with: "u")
        // 平翘舌与边鼻音、唇齿音模糊归一化
        if r.hasPrefix("zh") { r = "z" + r.dropFirst(2) }
        else if r.hasPrefix("ch") { r = "c" + r.dropFirst(2) }
        else if r.hasPrefix("sh") { r = "s" + r.dropFirst(2) }
        else if r.hasPrefix("n") && r.count >= 2 { r = "l" + r.dropFirst(1) }
        else if r.hasPrefix("r") && r.count >= 2 { r = "l" + r.dropFirst(1) }
        else if r.hasPrefix("f") && r.count >= 2 { r = "h" + r.dropFirst(1) }
        // 前后鼻音模糊归一化（ang->an, eng->en, ing->in，自然覆盖 ian/iang 与 uan/uang）
        if r.hasSuffix("ang") { r = String(r.dropLast(1)) }
        else if r.hasSuffix("eng") { r = String(r.dropLast(1)) }
        else if r.hasSuffix("ing") { r = String(r.dropLast(1)) }
        return r
    }

    /// 判断单字在当前单音节输入下是否属于有效本音（开启模糊音时自动放行前后鼻音与平翘舌等价字，如 huan -> 黄/慌/晃）
    func matchesSyllable(_ word: String, expectedPinyin: String?) -> Bool {
        guard Self.isCJKChar(word), let ch = word.first else { return false }
        guard let expected = expectedPinyin?.lowercased(), expected.count >= 1, expected.allSatisfy({ $0.isASCII && $0.isLetter }) else {
            return true
        }
        if Self.polyphoneOverrides[expected]?[ch] != nil { return true }
        guard let info = mandarinInfo(for: ch) else { return true }
        let b = normalizedBase(info.base)
        let e = normalizedBase(expected)
        if b == e { return true }
        // 简拼单字母（如只打了 q）时放行同声母开头字
        if e.count == 1 && b.hasPrefix(e) { return true }
        // 兼容 lv/lu, nv/nu 互转
        if b.replacingOccurrences(of: "v", with: "u") == e.replacingOccurrences(of: "v", with: "u") { return true }
        // 模糊音模式：放行等价前后鼻音/平翘舌/边鼻音汉字
        if KeyboardSettings.shared.fuzzyPinyinEnabled {
            let fb = fuzzyCanonical(b)
            let fe = fuzzyCanonical(e)
            if fb == fe { return true }
            if fe.count == 1 && fb.hasPrefix(fe) { return true }
        }
        return false
    }

    func tone(for word: String, expectedPinyin: String? = nil) -> Int? {
        guard Self.isCJKChar(word), let ch = word.first else { return nil }
        if let expected = expectedPinyin?.lowercased(), !expected.isEmpty {
            if let ov = Self.polyphoneOverrides[expected]?[ch] { return ov }
        }
        if let ext = externalMap[ch] { return ext }
        guard let info = mandarinInfo(for: ch), (1...4).contains(info.tone) else { return nil }
        if let expected = expectedPinyin?.lowercased(), expected.count >= 2 {
            // 若当前为单音节，且该字主读音与当前拼音不符，则不混入该声调分组（避免 qi 一声出现 枝）
            if !matchesSyllable(word, expectedPinyin: expected) { return nil }
        }
        return info.tone
    }

    func clearCache() {
        lock.lock()
        cache.removeAll(keepingCapacity: false)
        lock.unlock()
    }
}

// MARK: - v17.3 选区汉字离线反查拼音与近音扩展（支持普通话平翘舌/边鼻音/前后鼻音纠错）
private enum SelectionHomophoneHelper {
    static func isEligibleChineseSelection(_ text: String) -> Bool {
        guard !text.isEmpty, text.count >= 1, text.count <= 6 else { return false }
        for ch in text {
            guard let scalar = ch.unicodeScalars.first, ch.unicodeScalars.count == 1 else { return false }
            let v = scalar.value
            guard (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v) else { return false }
        }
        return true
    }

    static func pinyinSyllables(for text: String) -> [String] {
        var result: [String] = []
        result.reserveCapacity(text.count)
        for ch in text {
            let mutable = NSMutableString(string: String(ch)) as CFMutableString
            guard CFStringTransform(mutable, nil, kCFStringTransformMandarinLatin, false) else { return [] }
            _ = CFStringTransform(mutable, nil, kCFStringTransformStripDiacritics, false)
            let raw = (mutable as String).lowercased().replacingOccurrences(of: "ü", with: "v")
            let cleaned = String(raw.filter { $0.isASCII && $0.isLetter })
            guard !cleaned.isEmpty else { return [] }
            result.append(cleaned)
        }
        return result
    }

    private static func nearVariants(of syl: String) -> [String] {
        var out: [String] = []
        func push(_ s: String) {
            if !s.isEmpty && s != syl && !out.contains(s) { out.append(s) }
        }
        // 1) 平翘舌互换 (zh<->z, ch<->c, sh<->s)
        if syl.hasPrefix("zh") { push("z" + syl.dropFirst(2)) }
        else if syl.hasPrefix("ch") { push("c" + syl.dropFirst(2)) }
        else if syl.hasPrefix("sh") { push("s" + syl.dropFirst(2)) }
        else if syl.hasPrefix("z") && syl.count >= 2 { push("zh" + syl.dropFirst(1)) }
        else if syl.hasPrefix("c") && syl.count >= 2 { push("ch" + syl.dropFirst(1)) }
        else if syl.hasPrefix("s") && syl.count >= 2 { push("sh" + syl.dropFirst(1)) }

        // 2) 边鼻音互换 (n<->l)
        if syl.hasPrefix("n") && syl.count >= 2 { push("l" + syl.dropFirst(1)) }
        else if syl.hasPrefix("l") && syl.count >= 2 { push("n" + syl.dropFirst(1)) }

        // 3) 前后鼻音互换 (ang<->an, eng<->en, ing<->in)
        if syl.hasSuffix("ang") { push(String(syl.dropLast(1))) }
        else if syl.hasSuffix("an") { push(syl + "g") }
        else if syl.hasSuffix("eng") { push(String(syl.dropLast(1))) }
        else if syl.hasSuffix("en") { push(syl + "g") }
        else if syl.hasSuffix("ing") { push(String(syl.dropLast(1))) }
        else if syl.hasSuffix("in") { push(syl + "g") }

        return out
    }

    static func buildQueries(for text: String, fuzzyAlreadyEnabled: Bool) -> [String] {
        let syls = pinyinSyllables(for: text)
        guard !syls.isEmpty else { return [] }
        var queries: [String] = [syls.joined()]
        if fuzzyAlreadyEnabled { return queries }

        let maxExtra = 4
        var extraCount = 0
        // 优先变异末字与首字（语音同音误识最高发位置），控制总探测次数 <= 5 保证毫秒级响应
        var order: [Int] = []
        if syls.count == 1 {
            order = [0]
        } else {
            order.append(syls.count - 1)
            order.append(0)
            if syls.count > 2 {
                for i in 1..<(syls.count - 1) { order.append(i) }
            }
        }
        for idx in order {
            for v in nearVariants(of: syls[idx]) {
                var mutated = syls
                mutated[idx] = v
                let q = mutated.joined()
                if !queries.contains(q) {
                    queries.append(q)
                    extraCount += 1
                    if extraCount >= maxExtra { return queries }
                }
            }
        }
        return queries
    }
}

// MARK: - 官方标准系统按键音效宿主视图（确保 UIDevice.current.playInputClick() 稳定出声并跟随系统）
private final class ClickableInputView: UIInputView, UIInputViewAudioFeedback {
    var enableInputClicksWhenVisible: Bool { return true }
}

// MARK: - v17 纯官方系统键盘音效通道（彻底移除 AVAudioEngine 正弦波合成，零失真零额外内存）
final class KeyboardSoundEngine {
    static let shared = KeyboardSoundEngine()

    enum SoundKind {
        case regular
        case modifier
        case delete
        case deleteRepeat
    }

    private var lastRepeatSoundTime: CFTimeInterval = 0

    private init() {}

    func prepareIfNeeded() {}
    func stopEngine() {}

    func play(_ kind: SoundKind, mode: Int = KeyboardSettings.shared.keySoundMode) {
        guard mode > 0 else { return }
        if kind == .deleteRepeat {
            let now = CACurrentMediaTime()
            guard (now - lastRepeatSoundTime) >= 0.075 else { return }
            lastRepeatSoundTime = now
        }
        switch mode {
        case 1:
            // 系统标准（与 iOS 原生键盘音色与音量 100% 同步）
            switch kind {
            case .regular:
                UIDevice.current.playInputClick()
            case .modifier:
                AudioServicesPlaySystemSound(1156)
            case .delete, .deleteRepeat:
                AudioServicesPlaySystemSound(1155)
            }
        case 2:
            // 系统清脆（1123 常规 + 1156 功能 + 1155 删除）
            switch kind {
            case .regular:
                AudioServicesPlaySystemSound(1123)
            case .modifier:
                AudioServicesPlaySystemSound(1156)
            case .delete, .deleteRepeat:
                AudioServicesPlaySystemSound(1155)
            }
        case 3:
            // 系统沉稳（1104 常规 + 1156 功能 + 1155 删除）
            switch kind {
            case .regular:
                AudioServicesPlaySystemSound(1104)
            case .modifier:
                AudioServicesPlaySystemSound(1156)
            case .delete, .deleteRepeat:
                AudioServicesPlaySystemSound(1155)
            }
        default:
            break
        }
    }
}

// MARK: - v17 分层受限自适应触控偏移引擎（上屏确认入库 + 横竖屏双表 + b键防上移 + 安全盒限幅）
final class AdaptiveKeyBiasStore {
    static let shared = AdaptiveKeyBiasStore()

    private struct BiasPoint: Codable {
        var dx: Double
        var dy: Double
        var count: Int
    }

    private struct OrientationTable: Codable {
        var rowDy: [Double] = [3.5, 4.5, 2.0]
        var rowCounts: [Int] = [30, 30, 30]
        var keys: [String: BiasPoint] = [:]
    }

    private struct PersistedState: Codable {
        var portrait = OrientationTable()
        var landscape = OrientationTable()
    }

    private struct PendingSample {
        let key: String
        let dx: Double
        let dy: Double
    }

    private let defaults = UserDefaults.standard
    private let storageKey = "com.custom.ime.adaptiveKeyBias.v17"
    private let lock = NSLock()
    private var state = PersistedState()
    private var pending: [PendingSample] = []
    private var dirtyCommits = 0

    private static let row0: Set<String> = ["q","w","e","r","t","y","u","i","o","p"]
    private static let row1: Set<String> = ["a","s","d","f","g","h","j","k","l"]
    private static let row2: Set<String> = ["z","x","c","v","b","n","m"]

    // 基于最新 1,000 + 67 条真机报告修正的单键残差种子（严格禁止 b 键静态上移）
    private static let portraitSeed: [String: (dx: Double, dy: Double)] = [
        "a": (-0.7, -2.0), "b": (-1.2, 2.5),  "c": (-4.5, 0.0),  "d": (-0.2, 0.0),
        "e": (-0.5, 0.0),  "f": (-2.5, 2.0),  "g": (1.2, 1.5),   "h": (0.2, 2.0),
        "i": (-0.2, 1.2),  "j": (-0.6, 0.0),  "k": (-3.0, 0.0),  "l": (0.5, -1.5),
        "m": (-2.5, 1.0),  "n": (-4.0, 1.0),  "o": (-1.2, 0.5),  "p": (-0.5, 0.0),
        "q": (4.5, -1.5),  "r": (-3.5, 1.5),  "s": (-1.0, -1.5), "t": (-3.0, 2.0),
        "u": (0.0, 2.0),   "w": (1.5, -1.5),  "x": (-2.5, -3.5), "y": (0.0, 2.5),
        "z": (4.0, -2.5)
    ]

    private init() {
        resetStateInMemory()
        if let data = defaults.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode(PersistedState.self, from: data) {
            state = decoded
        }
    }

    private func resetStateInMemory() {
        state = PersistedState()
        for (k, v) in Self.portraitSeed {
            state.portrait.keys[k] = BiasPoint(dx: v.dx, dy: v.dy, count: 30)
        }
    }

    private func rowIndex(for key: String) -> Int? {
        if Self.row0.contains(key) { return 0 }
        if Self.row1.contains(key) { return 1 }
        if Self.row2.contains(key) { return 2 }
        return nil
    }

    func bias(for key: String, isLandscape: Bool = false) -> (dx: CGFloat, dy: CGFloat) {
        guard KeyboardSettings.shared.adaptiveBiasEnabled else { return (0, 0) }
        let k = key.lowercased()
        guard let rIdx = rowIndex(for: k) else { return (0, 0) }

        lock.lock()
        let table = isLandscape ? state.landscape : state.portrait
        let rWeight = rampWeight(table.rowCounts[rIdx])
        let globalDy = table.rowDy[rIdx] * rWeight
        let pt = table.keys[k]
        let kWeight = rampWeight(pt?.count ?? 0)
        let resDx = (pt?.dx ?? 0) * kWeight
        let resDy = (pt?.dy ?? 0) * kWeight
        lock.unlock()

        let damping = 0.55
        let clampedX = max(-5.0, min(5.0, resDx * damping))
        var clampedY = max(-7.0, min(7.0, (globalDy + resDy) * damping))
        // v17 硬护栏：禁止静态上移 b 键中心，防止挤压 h 键下缘
        if k == "b" && clampedY < 0 { clampedY = 0 }
        return (CGFloat(clampedX), CGFloat(clampedY))
    }

    /// 击键按下阶段仅暂存干净样本（剔除 rollover / EDGE_SNAP / >18pt 离群点 / 密码框）
    func recordPendingHit(key: String, rawDx: CGFloat, rawDy: CGFloat, isDirect: Bool, isRollover: Bool, isSecure: Bool) {
        guard KeyboardSettings.shared.adaptiveBiasEnabled, !isSecure, isDirect, !isRollover else { return }
        guard abs(rawDx) <= 18.0, abs(rawDy) <= 18.0 else { return }
        let k = key.lowercased()
        guard rowIndex(for: k) != nil else { return }
        lock.lock()
        if pending.count >= 40 { pending.removeFirst() }
        pending.append(PendingSample(key: k, dx: Double(rawDx), dy: Double(rawDy)))
        lock.unlock()
    }

    func discardLastPending() {
        lock.lock()
        if !pending.isEmpty { pending.removeLast() }
        lock.unlock()
    }

    func clearPending() {
        lock.lock()
        pending.removeAll(keepingCapacity: true)
        lock.unlock()
    }

    /// 仅当候选词成功上屏时批量吸收 EMA，杜绝误触、退格与连击压测污染基线
    func commitPending(isLandscape: Bool) {
        guard KeyboardSettings.shared.adaptiveBiasEnabled else { clearPending(); return }
        lock.lock()
        guard !pending.isEmpty else { lock.unlock(); return }
        let batch = pending
        pending.removeAll(keepingCapacity: true)

        var table = isLandscape ? state.landscape : state.portrait
        for s in batch {
            guard let rIdx = rowIndex(for: s.key) else { continue }
            let rc = table.rowCounts[rIdx]
            let rAlpha = max(0.015, 1.0 / Double(rc + 1))
            table.rowDy[rIdx] = (rc == 0) ? s.dy : (table.rowDy[rIdx] * (1.0 - rAlpha) + s.dy * rAlpha)
            table.rowCounts[rIdx] = rc + 1

            let resDy = s.dy - table.rowDy[rIdx]
            var pt = table.keys[s.key] ?? BiasPoint(dx: 0, dy: 0, count: 0)
            let kAlpha = max(0.03, 1.0 / Double(pt.count + 1))
            if pt.count == 0 {
                pt.dx = s.dx
                pt.dy = resDy
            } else {
                pt.dx = pt.dx * (1.0 - kAlpha) + s.dx * kAlpha
                pt.dy = pt.dy * (1.0 - kAlpha) + resDy * kAlpha
            }
            pt.count += 1
            table.keys[s.key] = pt
        }
        if isLandscape { state.landscape = table } else { state.portrait = table }
        dirtyCommits += 1
        let shouldSave = (dirtyCommits >= 50)
        let snap = shouldSave ? state : nil
        if shouldSave { dirtyCommits = 0 }
        lock.unlock()

        if let snap = snap {
            DispatchQueue.global(qos: .utility).async { [weak self] in
                guard let self = self else { return }
                if let data = try? JSONEncoder().encode(snap) {
                    self.defaults.set(data, forKey: self.storageKey)
                }
            }
        }
    }

    func resetAll() {
        lock.lock()
        pending.removeAll()
        resetStateInMemory()
        dirtyCommits = 0
        lock.unlock()
        defaults.removeObject(forKey: storageKey)
    }

    func flushToDisk() {
        lock.lock()
        guard dirtyCommits > 0 else { lock.unlock(); return }
        let snap = state
        dirtyCommits = 0
        lock.unlock()
        if let data = try? JSONEncoder().encode(snap) {
            defaults.set(data, forKey: storageKey)
        }
    }

    func diagnosticHeader(isLandscape: Bool = false) -> String {
        lock.lock()
        let table = isLandscape ? state.landscape : state.portrait
        let r0 = table.rowDy[0], r1 = table.rowDy[1], r2 = table.rowDy[2]
        lock.unlock()
        return String(format: "# AdaptiveRowDy(%@): r0=%.1f r1=%.1f r2=%.1f", isLandscape ? "L" : "P", r0, r1, r2)
    }

    private func rampWeight(_ count: Int) -> Double {
        if count < 20 { return 0.0 }
        if count >= 60 { return 1.0 }
        return Double(count - 20) / 40.0
    }
}

// MARK: - 音节状态动态热区 + 通用普通话音节表单步纠错引擎
final class PinyinTouchCorrector {
    private static let allSyllablesList: [String] = [
        "a","ai","an","ang","ao",
        "ba","bai","ban","bang","bao","bei","ben","beng","bi","bian","biao","bie","bin","bing","bo","bu",
        "ca","cai","can","cang","cao","ce","cen","ceng","cha","chai","chan","chang","chao","che","chen","cheng","chi","chong","chou","chu","chua","chuai","chuan","chuang","chui","chun","chuo","ci","cong","cou","cu","cuan","cui","cun","cuo",
        "da","dai","dan","dang","dao","de","dei","den","deng","di","dia","dian","diao","die","ding","diu","dong","dou","du","duan","dui","dun","duo",
        "e","ei","en","eng","er",
        "fa","fan","fang","fei","fen","feng","fo","fou","fu",
        "ga","gai","gan","gang","gao","ge","gei","gen","geng","gong","gou","gu","gua","guai","guan","guang","gui","gun","guo",
        "ha","hai","han","hang","hao","he","hei","hen","heng","hong","hou","hu","hua","huai","huan","huang","hui","hun","huo",
        "ji","jia","jian","jiang","jiao","jie","jin","jing","jiong","jiu","ju","juan","jue","jun",
        "ka","kai","kan","kang","kao","ke","kei","ken","keng","kong","kou","ku","kua","kuai","kuan","kuang","kui","kun","kuo",
        "la","lai","lan","lang","lao","le","lei","leng","li","lia","lian","liang","liao","lie","lin","ling","liu","lo","long","lou","lu","luan","lue","lun","luo","lv","lve",
        "ma","mai","man","mang","mao","me","mei","men","meng","mi","mian","miao","mie","min","ming","miu","mo","mou","mu",
        "na","nai","nan","nang","nao","ne","nei","nen","neng","ni","nian","niang","niao","nie","nin","ning","niu","nong","nou","nu","nuan","nue","nuo","nv","nve",
        "o","ou",
        "pa","pai","pan","pang","pao","pei","pen","peng","pi","pian","piao","pie","pin","ping","po","pou","pu",
        "qi","qia","qian","qiang","qiao","qie","qin","qing","qiong","qiu","qu","quan","que","qun",
        "ran","rang","rao","re","ren","reng","ri","rong","rou","ru","rua","ruan","rui","run","ruo",
        "sa","sai","san","sang","sao","se","sen","seng","sha","shai","shan","shang","shao","she","shei","shen","sheng","shi","shou","shu","shua","shuai","shuan","shuang","shui","shun","shuo","si","song","sou","su","suan","sui","sun","suo",
        "ta","tai","tan","tang","tao","te","tei","teng","ti","tian","tiao","tie","ting","tong","tou","tu","tuan","tui","tun","tuo",
        "wa","wai","wan","wang","wei","wen","weng","wo","wu",
        "xi","xia","xian","xiang","xiao","xie","xin","xing","xiong","xiu","xu","xuan","xue","xun",
        "ya","yan","yang","yao","ye","yi","yin","ying","yo","yong","you","yu","yuan","yue","yun",
        "za","zai","zan","zang","zao","ze","zei","zen","zeng","zha","zhai","zhan","zhang","zhao","zhe","zhei","zhen","zheng","zhi","zhong","zhou","zhu","zhua","zhuai","zhuan","zhuang","zhui","zhun","zhuo","zi","zong","zou","zu","zuan","zui","zun","zuo"
    ]

    private static let validSyllables: Set<String> = Set(allSyllablesList)
    private static let validSyllableStarts: Set<Character> = Set(allSyllablesList.compactMap { $0.first })

    /// 预计算前缀 -> 合法后继字母映射（如 "zhan" -> ["g"], "sh" -> ["a","e","i","o","u"], "q" -> ["i","u"]）
    private static let prefixNextLetters: [String: Set<Character>] = {
        var map: [String: Set<Character>] = [:]
        for syl in allSyllablesList {
            let chars = Array(syl)
            var prefix = ""
            for i in 0..<chars.count {
                if !prefix.isEmpty {
                    map[prefix, default: []].insert(chars[i])
                }
                prefix.append(chars[i])
            }
        }
        return map
    }()

    private static let qwertyNeighbors: [Character: [Character]] = [
        "q": ["w", "a"], "w": ["e", "q", "a", "s"], "e": ["w", "r", "s", "d"], "r": ["e", "t", "d", "f"],
        "t": ["r", "y", "f", "g"], "y": ["u", "t", "g", "h"], "u": ["y", "i", "h", "j"], "i": ["u", "o", "j", "k"],
        "o": ["i", "p", "k", "l"], "p": ["o", "l"],
        "a": ["s", "q", "w", "z"], "s": ["a", "d", "w", "e", "z", "x"], "d": ["s", "f", "e", "r", "x", "c"],
        "f": ["d", "g", "r", "t", "c", "v"], "g": ["f", "h", "t", "y", "v", "b"], "h": ["g", "j", "y", "u", "b", "n"],
        "j": ["h", "k", "u", "i", "n", "m"], "k": ["j", "l", "i", "o", "m"], "l": ["k", "o", "p"],
        "z": ["x", "a", "s"], "x": ["z", "c", "s", "d"], "c": ["x", "v", "d", "f"],
        "v": ["c", "b", "f", "g"], "b": ["v", "n", "g", "h"], "n": ["b", "m", "h", "j"], "m": ["n", "j", "k"]
    ]

    private static let fastSuffixRules: [(bad: String, good: String)] = [
        ("shiu", "shou"), ("chiu", "chou"), ("zhiu", "zhou"),
        ("yiu", "you"), ("yoi", "you"), ("yuo", "you"),
        ("obg", "ong"), ("abg", "ang"), ("ebg", "eng"), ("ibg", "ing"),
        ("zehn", "zhen"), ("cehn", "chen"), ("sehn", "shen"),
        ("zahn", "zhan"), ("cahn", "chan"), ("sahn", "shan")
    ]

    struct TouchKeyEvidence {
        let primary: String
        let fallback: String?
        let edgeMargin: CGFloat
    }

    struct HitResult {
        let primary: String
        let fallback: String?
        let isDirect: Bool
        let dx: CGFloat
        let dy: CGFloat
        let edgeMargin: CGFloat
    }

    /// 提取当前正在输入的尾部未完成音节片段（优先依据 Rime 空格/分词符切分，退化取最长合法音节前缀后缀）
    private static func activeSyllableFragment(from preedit: String) -> String {
        guard !preedit.isEmpty else { return "" }
        var tail = ""
        for ch in preedit.reversed() {
            if ch == " " || ch == "'" || !ch.isASCII || !ch.isLetter {
                if !tail.isEmpty { break }
                continue
            }
            tail.append(Character(ch.lowercased()))
        }
        let frag = String(tail.reversed())
        if frag.isEmpty { return "" }
        if prefixNextLetters[frag] != nil || validSyllables.contains(frag) {
            return frag
        }
        // 若 Rime 尚未切分出空格，取尾部最长合法前缀
        let chars = Array(frag)
        let maxLen = min(6, chars.count)
        for len in stride(from: maxLen, through: 1, by: -1) {
            let sub = String(chars[(chars.count - len)...])
            if prefixNextLetters[sub] != nil || validSyllables.contains(sub) {
                return sub
            }
        }
        return String(chars.last!)
    }

    static func resolveKey(
        at point: CGPoint,
        keyFrames: [String: CGRect],
        currentPreedit: String,
        dynamicHitboxEnabled: Bool,
        contextInitials: Set<Character> = [],
        isLandscape: Bool = false
    ) -> HitResult? {
        guard !keyFrames.isEmpty else { return nil }

        // 按音节状态计算双层动态热区权重：
        // 1) continuingNext：能延续当前音节的合法字母（如 zhan -> g、q -> i/u），强加权 0.74
        // 2) newSyllableStarts：当当前片段已是完整音节时，允许开启下一音节的合法声母/韵母，温和加权 0.88
        var activeFrag = ""
        var continuingNext: Set<Character> = []
        var newSyllableStarts: Set<Character> = []
        if dynamicHitboxEnabled && !currentPreedit.isEmpty {
            activeFrag = activeSyllableFragment(from: currentPreedit)
            if !activeFrag.isEmpty {
                continuingNext = prefixNextLetters[activeFrag] ?? []
                if validSyllables.contains(activeFrag) {
                    newSyllableStarts = validSyllableStarts
                }
            }
        }
        // 非法纯声母自重复防护（如 w 后绝不可能接 w，解除偏向合法韵母侧的硬锁死并施加距离惩罚）
        let illegalRepeatInitial: String? = (activeFrag.count == 1 && !validSyllables.contains(activeFrag)) ? activeFrag : nil

        var directKey: String? = nil
        var bestKey: String? = nil
        var bestScoreSq: CGFloat = .greatestFiniteMagnitude
        var secondKey: String? = nil
        var secondDistSq: CGFloat = .greatestFiniteMagnitude
        var sampleWidth: CGFloat = 34

        for (letter, frame) in keyFrames {
            sampleWidth = frame.width
            let bias = AdaptiveKeyBiasStore.shared.bias(for: letter, isLandscape: isLandscape)
            let targetX = frame.midX + bias.dx
            let targetY = frame.midY + bias.dy
            let dx = point.x - targetX
            let dy = point.y - targetY

            let isIllegalSelfRepeat = (dynamicHitboxEnabled && letter == illegalRepeatInitial)
            // 仅当触点明确落入键帽核心区（内缩 5pt）才锁死直出；若为非法声母自重复且已明显偏离中心（>6pt），解除硬锁死交由音节权重仲裁
            let coreHalfW = isIllegalSelfRepeat ? min(6.0, max(4.0, frame.width * 0.5 - 5.0)) : max(6.0, frame.width * 0.5 - 5.0)
            let coreHalfH = max(6.0, frame.height * 0.5 - 5.0)
            if directKey == nil && abs(dx) <= coreHalfW && abs(dy) <= coreHalfH {
                directKey = letter
            }
            let distSq = dx * dx + dy * dy
            var scoreSq = distSq
            if dynamicHitboxEnabled, let ch = letter.first {
                if isIllegalSelfRepeat {
                    scoreSq *= 1.80
                } else if continuingNext.contains(ch) {
                    scoreSq *= 0.74
                } else if newSyllableStarts.contains(ch) {
                    scoreSq *= 0.88
                } else if currentPreedit.isEmpty && contextInitials.contains(ch) {
                    scoreSq *= 0.92
                }
            }
            if scoreSq < bestScoreSq {
                if let prevBest = bestKey {
                    secondKey = prevBest
                    secondDistSq = bestScoreSq
                }
                bestKey = letter
                bestScoreSq = scoreSq
            } else if distSq < secondDistSq {
                secondKey = letter
                secondDistSq = distSq
            }
        }

        guard let primary = directKey ?? bestKey,
              let hitFrame = keyFrames[primary] else { return nil }
        let maxFallbackSq = (sampleWidth * 1.35) * (sampleWidth * 1.35)
        var fallback: String? = nil
        if let sec = secondKey, sec != primary, secondDistSq <= maxFallbackSq {
            fallback = sec
        } else if let best = bestKey, best != primary, bestScoreSq <= maxFallbackSq {
            fallback = best
        }

        let rawDx = point.x - hitFrame.midX
        let rawDy = point.y - hitFrame.midY

        // v17 外缘防误吸硬截断：非直击且超出键帽外缘 16pt(无邻键 fb=-) / 20pt(有邻键) 直接判空，杜绝 m 误吸退格、a 误吸 Shift
        if directKey == nil {
            let overX = max(0, abs(rawDx) - hitFrame.width * 0.5)
            let overY = max(0, abs(rawDy) - hitFrame.height * 0.5)
            let maxSnapOutset: CGFloat = (fallback == nil) ? 16.0 : 20.0
            if (overX * overX + overY * overY) > (maxSnapOutset * maxSnapOutset) {
                return nil
            }
        }

        let marginX = hitFrame.width * 0.5 - abs(rawDx)
        let marginY = hitFrame.height * 0.5 - abs(rawDy)
        let edgeMargin = max(0, min(marginX, marginY))
        return HitResult(
            primary: primary,
            fallback: fallback,
            isDirect: (directKey != nil),
            dx: rawDx,
            dy: rawDy,
            edgeMargin: (directKey != nil) ? edgeMargin : 0
        )
    }

    /// 按 Rime 分词后的「最后一个音节」做单步纠错：杜绝跨音节误切（haoqilaile/kanzhuye/zaida）与双字母简拼误伤（my/ky/ws）
    static func matchImpossibleSuffix(rawInput: String, preeditText: String, skipFirstKey: Bool) -> (deleteCount: Int, replacement: String)? {
        let lower = rawInput.lowercased()
        guard lower.count >= 2 else { return nil }

        // 提取 Rime 分词后的最后一个纯字母片段（紧跟在最后一个空格/分词符之后）
        var lastTokenRev = ""
        for ch in preeditText.reversed() {
            if ch == " " || ch == "'" || !ch.isASCII || !ch.isLetter {
                if !lastTokenRev.isEmpty { break }
                continue
            }
            lastTokenRev.append(Character(ch.lowercased()))
        }
        let lastToken = lastTokenRev.isEmpty ? lower : String(lastTokenRev.reversed())

        // 1. 高频典型误拼快速通道（仅当尾部明确落在同一未合法音节内才触发）
        for rule in fastSuffixRules {
            if lower.hasSuffix(rule.bad) && lastToken.count >= 2 && (lastToken == rule.bad || !validSyllables.contains(lastToken)) {
                if skipFirstKey && lower.count == rule.bad.count && rule.bad.first != rule.good.first { continue }
                return (rule.bad.count, rule.good)
            }
        }

        // 2. 若 Rime 切出的最后一个音节本身已是合法音节或合法前缀（如 le、l、ye、da、g），直接放行，严禁跨音节拆字
        if validSyllables.contains(lastToken) || prefixNextLetters[lastToken] != nil {
            return nil
        }

        // 3. 双字母简拼保护（如 my / ky / ws / hd / gr）：两个字母均是合法声母/起始字母时视为简拼，禁止改成单音节
        let segChars = Array(lastToken)
        if segChars.count == 2,
           validSyllableStarts.contains(segChars[0]),
           validSyllableStarts.contains(segChars[1]) {
            return nil
        }

        guard segChars.count >= 2, segChars.count <= 6, lower.hasSuffix(lastToken) else { return nil }
        let isAtStart = (lower.count == segChars.count)

        // A) 仅在当前非法单音节内做相邻字符换位（如 zehn -> zhen, yoi -> you）
        for i in 0..<(segChars.count - 1) {
            if skipFirstKey && isAtStart && i == 0 { continue }
            var swapped = segChars
            swapped.swapAt(i, i + 1)
            let cand = String(swapped)
            if validSyllables.contains(cand) {
                return (segChars.count, cand)
            }
        }

        // B) 仅在当前非法单音节内做 QWERTY 邻键替换（如 yobg -> yong, tiqn -> tian）
        for i in stride(from: segChars.count - 1, through: 0, by: -1) {
            if skipFirstKey && isAtStart && i == 0 { continue }
            guard let neighbors = qwertyNeighbors[segChars[i]] else { continue }
            for nb in neighbors {
                var replaced = segChars
                replaced[i] = nb
                let cand = String(replaced)
                if validSyllables.contains(cand) {
                    return (segChars.count, cand)
                }
            }
        }
        return nil
    }

    /// 提取 preeditText 中的纯字母分词序列
    static func preeditTokens(_ preeditText: String) -> [String] {
        var result: [String] = []
        var cur = ""
        for ch in preeditText.lowercased() {
            if ch.isASCII && ch.isLetter {
                cur.append(ch)
            } else if !cur.isEmpty {
                result.append(cur)
                cur = ""
            }
        }
        if !cur.isEmpty { result.append(cur) }
        return result
    }

    /// 3) 中段孤立声母串纠错：当 preedit 被切出 >= 3 个连续单字母碎片（如 tong yan g w w n ti -> g w w n），
    ///    在碎片团内尝试将单个字母替换为 QWERTY 邻键元音，生成完整候选原码供 Rime 探测音节压缩收益
    static func fragmentedClusterFixes(rawInput: String, preeditText: String, skipFirstKey: Bool) -> [String] {
        let lower = rawInput.lowercased()
        guard lower.count >= 6 else { return [] }
        let toks = preeditTokens(preeditText)
        guard toks.joined() == lower else { return [] }

        let vowels: Set<Character> = ["a", "e", "i", "o", "u"]
        var results: [String] = []
        let rawChars = Array(lower)
        var i = 0
        while i < toks.count {
            if toks[i].count == 1 {
                var j = i
                while j < toks.count && toks[j].count == 1 { j += 1 }
                if j - i >= 3 {
                    let offset = toks[0..<i].reduce(0) { $0 + $1.count }
                    let cluster = Array(toks[i..<j].compactMap { $0.first })
                    for k in 0..<cluster.count {
                        let rawIdx = offset + k
                        if skipFirstKey && rawIdx == 0 { continue }
                        guard let neighbors = qwertyNeighbors[cluster[k]] else { continue }
                        for nb in neighbors where vowels.contains(nb) {
                            var testCluster = cluster
                            testCluster[k] = nb
                            var formsValid = false
                            let lowA = max(0, k - 2)
                            let highB = min(testCluster.count, k + 3)
                            outer: for a in lowA...k {
                                for b in (k + 1)...highB where (b - a) >= 2 {
                                    let sub = String(testCluster[a..<b])
                                    if validSyllables.contains(sub) {
                                        formsValid = true
                                        break outer
                                    }
                                }
                            }
                            if formsValid {
                                var candChars = rawChars
                                candChars[rawIdx] = nb
                                let candStr = String(candChars)
                                if !results.contains(candStr) {
                                    results.append(candStr)
                                    if results.count >= 3 { return results }
                                }
                            }
                        }
                    }
                }
                i = j
            } else {
                i += 1
            }
        }
        return results
    }

    /// 4) 孤立单韵母断层备选纠错：当 preedit 出现孤立单韵母 "o"（如 xu o ba）且与前音节拼合（xuo）非法时，
    ///    探测前音节首字母的 QWERTY 邻键（优先同排 z / c）拼出合法音节（zuo / cuo），仅作为第 2 位起备选项
    static func isolatedVowelFaultFixes(rawInput: String, preeditText: String, skipFirstKey: Bool) -> [String] {
        let lower = rawInput.lowercased()
        guard lower.count >= 3 else { return [] }
        let toks = preeditTokens(preeditText)
        guard toks.count >= 2, toks.joined() == lower else { return [] }

        var results: [String] = []
        let rawChars = Array(lower)
        var offset = 0
        for idx in 1..<toks.count {
            let prevTok = toks[idx - 1]
            let curTok = toks[idx]
            if curTok == "o", prevTok.count >= 2, !validSyllables.contains(prevTok + "o") {
                if !(skipFirstKey && offset == 0), let firstCh = prevTok.first,
                   let neighbors = qwertyNeighbors[firstCh] {
                    let rest = String(prevTok.dropFirst()) + "o"
                    for nb in neighbors {
                        if validSyllables.contains(String(nb) + rest) {
                            var candChars = rawChars
                            candChars[offset] = nb
                            let candStr = String(candChars)
                            if !results.contains(candStr) {
                                results.append(candStr)
                                if results.count >= 3 { return results }
                            }
                        }
                    }
                }
            }
            offset += prevTok.count
        }
        return results
    }

    /// 5) 单音节吞并分词探测判定（如 juanf / juanh 被 Rime 吞并为单音节 juan 时，返回需要插入分词符的位置信息）
    static func swallowedSplitProbeInfo(rawInput: String, preeditText: String, topCandidate: String?) -> (tailChar: Character, spacedPinyin: String)? {
        guard let top = topCandidate, top.count == 1 else { return nil }
        let toks = preeditTokens(preeditText)
        guard let lastTok = toks.last, lastTok.count >= 3 else { return nil }
        if validSyllables.contains(lastTok) || prefixNextLetters[lastTok] != nil { return nil }
        let prefix = String(lastTok.dropLast())
        guard let tailCh = lastTok.last,
              validSyllables.contains(prefix),
              validSyllableStarts.contains(tailCh),
              rawInput.lowercased().hasSuffix(lastTok) else { return nil }
        var spacedToks = Array(toks.dropLast())
        spacedToks.append(prefix)
        spacedToks.append(String(tailCh))
        return (tailCh, spacedToks.joined(separator: " "))
    }

    /// 6) 中英混输特征识别：命中绝对非拼音辅音簇或含 v 的常见英文缩写时跳过中文纠错并保护英文原码
    static func looksLikeEnglishToken(_ raw: String) -> Bool {
        let lower = raw.lowercased()
        guard lower.count >= 2 else { return false }
        if lower.contains("v") {
            let validV = ["lv", "nv", "lve", "nve"]
            if !validV.contains(where: { lower.contains($0) }) { return true }
        }
        let nonPinyinClusters = ["pr", "st", "cl", "tr", "th", "wh", "ph", "br", "cr", "dr", "fr", "sp", "sk", "pl", "fl", "bl", "gl", "sw", "ck", "gh", "qu"]
        if lower.count >= 3 {
            for cluster in nonPinyinClusters {
                if cluster == "qu" { continue }
                if lower.hasPrefix(cluster) || lower.contains(cluster) {
                    // 排除如 "zheng" / "shang" 等合法片段（均不含上述簇），同时排除 "b"+"r" 跨音节如 "buren"
                    if lower.hasPrefix(cluster) { return true }
                }
            }
        }
        return false
    }

    /// 7) 全序列触点代价缓存纠错（对标元书 alts）：按真实落点 edgeMargin 从小到大挑选最靠键缘的 1~2 个键，替换为实际 fallback 探测
    static func evidenceBasedFixes(
        rawInput: String,
        preeditText: String,
        evidences: [TouchKeyEvidence],
        skipFirstKey: Bool
    ) -> [String] {
        let lower = rawInput.lowercased()
        let chars = Array(lower)
        guard chars.count >= 2, evidences.count == chars.count else { return [] }

        // 仅选取落点贴近键缘（edgeMargin <= 6.5pt）且存在有效 fallback 的触点
        var edgeIndices: [(idx: Int, margin: CGFloat, fb: Character)] = []
        for (i, ev) in evidences.enumerated() {
            if skipFirstKey && i == 0 { continue }
            guard ev.edgeMargin <= 6.5, let fbCh = ev.fallback?.lowercased().first, fbCh != chars[i] else { continue }
            edgeIndices.append((i, ev.edgeMargin, fbCh))
        }
        guard !edgeIndices.isEmpty else { return [] }
        edgeIndices.sort { $0.margin < $1.margin }

        var results: [String] = []
        for item in edgeIndices.prefix(2) {
            var cand = chars
            cand[item.idx] = item.fb
            let s = String(cand)
            if !results.contains(s) { results.append(s) }
        }
        return results
    }

    /// 8) 非法连击去重（Insertion 容错）：检测非法双写字母（如 niihao / wwen / nn），探测删去 1 个重复字母的候选
    static func duplicateKeyFixes(rawInput: String, preeditText: String) -> [String] {
        let lower = rawInput.lowercased()
        let chars = Array(lower)
        guard chars.count >= 3 else { return [] }
        let illegalDoubles: Set<Character> = ["a", "e", "i", "o", "u", "n", "g", "w", "h", "r", "t", "y", "p", "s", "d", "f", "j", "k", "l", "z", "x", "c", "b", "m"]
        var results: [String] = []
        for i in 0..<(chars.count - 1) {
            if chars[i] == chars[i + 1] && illegalDoubles.contains(chars[i]) {
                // 若双写属于合法跨音节（如 an+nan -> annan），仅在 preedit 出现碎片或双写本身位于同一异常段时探测
                if chars[i] == "n" || chars[i] == "g" || chars[i] == "a" || chars[i] == "e" || chars[i] == "o" {
                    let toks = preeditTokens(preeditText)
                    if toks.allSatisfy({ validSyllables.contains($0) && $0.count >= 2 }) { continue }
                }
                var cand = chars
                cand.remove(at: i + 1)
                let s = String(cand)
                if !results.contains(s) {
                    results.append(s)
                    if results.count >= 2 { break }
                }
            }
        }
        return results
    }

    /// 9) 高频漏字母补全（Deletion 容错）：当 preedit 出现连续碎片或非法辅音片段（如 chng / wnti / yag）时，在断层处限量探测补入 e/n/o/a
    static func missingLetterFixes(rawInput: String, preeditText: String) -> [String] {
        let lower = rawInput.lowercased()
        guard lower.count >= 3, lower.count <= 14 else { return [] }
        let toks = preeditTokens(preeditText)
        guard toks.joined() == lower else { return [] }

        let insertPool: [Character] = ["e", "n", "o", "a"]
        let rawChars = Array(lower)
        var results: [String] = []

        // 扫描相邻两个碎片（如 w + n, ch + ng, ya + g），尝试在其间插入高频漏字形成完整合法音节
        var offset = 0
        for i in 0..<(toks.count - 1) {
            let t1 = toks[i]
            let t2 = toks[i + 1]
            let boundary = offset + t1.count
            let isSuspicious = (t1.count == 1 && t2.count == 1)
                || (t2.count == 1 && !validSyllables.contains(t1 + t2) && (t2 == "g" || t2 == "n"))
                || (t1 == "ch" || t1 == "sh" || t1 == "zh") && t2 == "ng"
            if isSuspicious {
                for ins in insertPool {
                    let merged = t1 + String(ins) + t2
                    if validSyllables.contains(merged) {
                        var cand = rawChars
                        cand.insert(ins, at: boundary)
                        let s = String(cand)
                        if !results.contains(s) {
                            results.append(s)
                            if results.count >= 3 { return results }
                        }
                    }
                }
            }
            offset += t1.count
        }
        return results
    }

    /// 10) 零声母歧义串免分词探测（如 xian -> xi'an 西安, fangan -> fang'an 方案, pingan -> ping'an 平安, changan -> chang'an 长安）
    static func zeroInitialSplitFixes(rawInput: String, preeditText: String) -> [String] {
        let toks = preeditTokens(preeditText)
        guard !toks.isEmpty else { return [] }
        let zeroStarts: Set<Character> = ["a", "o", "e"]
        var results: [String] = []

        for (idx, tok) in toks.enumerated() where tok.count >= 4 && validSyllables.contains(tok) {
            let chars = Array(tok)
            for splitPos in 2..<(chars.count - 1) {
                guard zeroStarts.contains(chars[splitPos]) else { continue }
                let left = String(chars[0..<splitPos])
                let right = String(chars[splitPos...])
                if validSyllables.contains(left) && validSyllables.contains(right) {
                    var newToks = toks
                    newToks[idx] = left + "'" + right
                    let cand = newToks.joined()
                    if !results.contains(cand) {
                        results.append(cand)
                        if results.count >= 2 { return results }
                    }
                }
            }
        }
        return results
    }

    private static let zeroInitialSyllables: Set<String> = Set(allSyllablesList.filter { s in
        guard let f = s.first else { return false }
        return f == "a" || f == "o" || f == "e"
    })

    private static let highFreqInitialsOrder: [String] = [
        "y", "h", "g", "d", "j", "q", "x", "z", "s", "sh", "zh", "ch", "l", "w", "b", "c", "t", "n", "k", "r", "m", "p", "f"
    ]

    struct WindowFixCandidate {
        let tailRaw: String
        let expectedSegGain: Int
        let hasBrokenSource: Bool
        let priority: Int
    }

    /// 将单个断裂窗口子串（2~7 字母）通过单步编辑（QWERTY 邻键替换 / 相邻换位 / 补漏字 / 删多余字）压缩为合法单音节
    private static func compressSubstringToSingleSyllables(_ sub: String) -> [String] {
        var fixes: [String] = []
        let chars = Array(sub)
        let n = chars.count
        if n >= 2 && n <= 6 {
            // A) QWERTY 邻键替换
            for i in 0..<n {
                guard let nbs = qwertyNeighbors[chars[i]] else { continue }
                for nb in nbs {
                    var cand = chars
                    cand[i] = nb
                    let s = String(cand)
                    if validSyllables.contains(s) && !fixes.contains(s) { fixes.append(s) }
                }
            }
            // B) 相邻两键换位
            for i in 0..<(n - 1) where chars[i] != chars[i + 1] {
                var cand = chars
                cand.swapAt(i, i + 1)
                let s = String(cand)
                if validSyllables.contains(s) && !fixes.contains(s) { fixes.append(s) }
            }
        }
        // C) 内部补入 1 个高频漏字母（如 w+n -> wen, ch+ng -> cheng, y+ag -> yang）
        if n >= 2 && n <= 5 {
            let insertPool: [Character] = ["e", "a", "i", "o", "u", "n"]
            for pos in 1..<n {
                for ch in insertPool {
                    var cand = chars
                    cand.insert(ch, at: pos)
                    let s = String(cand)
                    if validSyllables.contains(s) && !fixes.contains(s) { fixes.append(s) }
                }
            }
        }
        // D) 删去 1 个误触多余字母（如 xiongg -> xiong）
        if n >= 3 && n <= 7 {
            for pos in 0..<n {
                var cand = chars
                cand.remove(at: pos)
                let s = String(cand)
                if validSyllables.contains(s) && !fixes.contains(s) { fixes.append(s) }
            }
        }
        return fixes
    }

    /// 11) 统一滑动窗口音节压缩引擎（仅针对未上屏纯字母尾码 tokens，天然兼容已选中文前缀；
    ///     一次覆盖全部 5 类断层：合法+碎片 ji xu o n g / 碎片团 w n ti / 单声母+合法 d pu / 混合态 / 2合法零声母 bu an + 粘连非法段 xinwun / eu）
    static func unifiedWindowFixes(
        tokens: [String],
        evidences: [TouchKeyEvidence],
        skipFirstKey: Bool,
        hasSelectedPrefix: Bool
    ) -> [WindowFixCandidate] {
        guard !tokens.isEmpty else { return [] }
        let tailJoined = tokens.joined()
        guard tailJoined.count >= 2, tailJoined.count <= 28 else { return [] }

        // 先对尾段中的快速高频误拼后缀（如 yabg -> yang）预备一份清洗副本，支持双误触串联（如 d pu zhe yabg -> dou zhe yang）
        var cleanedTokens = tokens
        for idx in 0..<cleanedTokens.count {
            let tk = cleanedTokens[idx]
            if !validSyllables.contains(tk) {
                for rule in fastSuffixRules where tk.hasSuffix(rule.bad) {
                    let fixed = String(tk.dropLast(rule.bad.count)) + rule.good
                    if validSyllables.contains(fixed) {
                        cleanedTokens[idx] = fixed
                        break
                    }
                }
            }
        }

        let workToks = cleanedTokens
        let m = workToks.count
        let tailEvs: [TouchKeyEvidence] = (evidences.count >= tailJoined.count) ? Array(evidences.suffix(tailJoined.count)) : []

        var seen = Set<String>()
        var results: [WindowFixCandidate] = []

        func appendCandidate(_ newTail: String, gain: Int, broken: Bool, priority: Int) {
            guard newTail != tailJoined, seen.insert(newTail).inserted else { return }
            results.append(WindowFixCandidate(tailRaw: newTail, expectedSegGain: gain, hasBrokenSource: broken, priority: priority))
        }

        // Part A: 单段非法音节或粘连非法段（如 eu -> ru，xinwun -> xin + wun -> xinqun）
        var charOffset = 0
        for idx in 0..<m {
            let tok = workToks[idx]
            if tok.count >= 2 && !validSyllables.contains(tok) {
                // 双字母简拼保护：若 2 字母均为合法声母/起始字母（如 my / ws），不视为非法段
                let tChars = Array(tok)
                let isAbbrevPair = (tChars.count == 2 && validSyllableStarts.contains(tChars[0]) && validSyllableStarts.contains(tChars[1]))
                if !isAbbrevPair {
                    // A1. 整段直接压成 1 个合法音节（如 eu -> ru）
                    for fix in compressSubstringToSingleSyllables(tok) {
                        if skipFirstKey && !hasSelectedPrefix && idx == 0 && fix.first != tok.first { continue }
                        let newTail = workToks[0..<idx].joined() + fix + workToks[(idx + 1)...].joined()
                        var prio = 95
                        if !tailEvs.isEmpty && charOffset < tailEvs.count,
                           let fb = tailEvs[charOffset].fallback?.lowercased().first, fix.first == fb { prio += 15 }
                        appendCandidate(newTail, gain: 1, broken: true, priority: prio)
                    }
                    // A2. 粘连非法段剥离前部最长合法音节（如 xinwun -> xin + wun -> xin + qun）
                    if tok.count >= 4 {
                        for splitLen in stride(from: min(5, tok.count - 2), through: 2, by: -1) {
                            let head = String(tChars[0..<splitLen])
                            let rest = String(tChars[splitLen...])
                            if validSyllables.contains(head) && rest.count >= 2 && !validSyllables.contains(rest) {
                                for rFix in compressSubstringToSingleSyllables(rest) {
                                    let newTail = workToks[0..<idx].joined() + head + rFix + workToks[(idx + 1)...].joined()
                                    appendCandidate(newTail, gain: 1, broken: true, priority: 92)
                                }
                                break
                            }
                        }
                    }
                }
            }
            charOffset += tok.count
        }

        // Part B: 2~4 段滑动窗口音节压缩（覆盖 5 类全部跨段断层）
        if m >= 2 {
            var offsets: [Int] = []
            var acc = 0
            for t in workToks { offsets.append(acc); acc += t.count }

            for a in 0..<(m - 1) {
                let maxB = min(m, a + 4)
                for b in (a + 2)...maxB {
                    let win = Array(workToks[a..<b])
                    let sub = win.joined()
                    guard sub.count >= 2 && sub.count <= 7 else { continue }

                    let hasSingle = win.contains { $0.count == 1 }
                    let hasIllegal = win.contains { $0.count >= 2 && !validSyllables.contains($0) }
                    let isTwoValidZeroSplit: Bool = {
                        guard win.count == 2, win[0].count >= 2 && win[0].count <= 3 else { return false }
                        let second = win[1]
                        return zeroInitialSyllables.contains(second) || ["wo", "wu", "yi", "yu", "ye", "wa"].contains(second)
                    }()

                    guard hasSingle || hasIllegal || isTwoValidZeroSplit else { continue }
                    // 纯双字母简拼保护（如 ["m", "y"]）
                    if win.count == 2 && sub.count == 2 && win.allSatisfy({ $0.count == 1 }) {
                        let c0 = sub.first!, c1 = sub.last!
                        if validSyllableStarts.contains(c0) && validSyllableStarts.contains(c1) { continue }
                    }

                    let fixes = compressSubstringToSingleSyllables(sub)
                    let segGain = win.count - 1
                    let broken = hasSingle || hasIllegal

                    for fix in fixes {
                        if skipFirstKey && !hasSelectedPrefix && a == 0 && fix.first != sub.first { continue }
                        let newTail = workToks[0..<a].joined() + fix + workToks[b...].joined()
                        var prio = segGain * 30 + (broken ? 25 : 5)
                        // 若替换字母正好命中触点代价缓存中的边缘 fallback，额外加分
                        if !tailEvs.isEmpty && fix.count == sub.count {
                            let sArr = Array(sub), fArr = Array(fix)
                            for k in 0..<sArr.count where sArr[k] != fArr[k] {
                                let evIdx = offsets[a] + k
                                if evIdx < tailEvs.count,
                                   let fb = tailEvs[evIdx].fallback?.lowercased().first, fb == fArr[k] {
                                    prio += 20
                                }
                            }
                        }
                        appendCandidate(newTail, gain: segGain, broken: broken, priority: prio)
                    }
                }
            }
        }

        results.sort {
            if $0.priority != $1.priority { return $0.priority > $1.priority }
            return $0.expectedSegGain > $1.expectedSegGain
        }
        return Array(results.prefix(6))
    }

    /// 12) 鼻音韵尾防拆全拼优先探测（如 ni ba n hu zhao le m -> 前段 ni + 独立全拼后段 banhuzhaolem -> 你办护照了吗）
    static func nasalSplitProbeInfo(tokens: [String]) -> (prefixRaw: String, suffixRaw: String)? {
        guard tokens.count >= 3 else { return nil }
        for i in 1..<(tokens.count - 1) {
            let cur = tokens[i]
            let next = tokens[i + 1]
            if (next == "n" || next == "g") && cur.count >= 2 && validSyllables.contains(cur + next) {
                let prefixRaw = tokens[0..<i].joined()
                let suffixRaw = (cur + next) + tokens[(i + 2)...].joined()
                if !prefixRaw.isEmpty && suffixRaw.count >= 4 {
                    return (prefixRaw, suffixRaw)
                }
            }
        }
        return nil
    }

    /// 13) u〔拆字〕空候选泛化声母与首键按偏恢复（不写死 y，动态匹配当前 u 韵母的合法声母 + u 邻键，限量 6~7 路）
    static func uRadicalRecoveryCandidates(rawInput: String) -> [String] {
        let lower = rawInput.lowercased()
        guard lower.hasPrefix("u"), lower.count >= 2, lower.count <= 20 else { return [] }
        let rest = String(lower.dropFirst())
        var results: [String] = []

        // 通道一：首键 u 按偏为 QWERTY 紧邻键（y / i / h / j）
        for nb in ["y", "i", "h", "j"] {
            let cand = nb + rest
            let firstPrefix = String(cand.prefix(min(4, cand.count)))
            let hasValidStart = (2...min(5, cand.count)).contains { len in
                validSyllables.contains(String(cand.prefix(len)))
            } || prefixNextLetters[firstPrefix] != nil
            if hasValidStart && !results.contains(cand) {
                results.append(cand)
            }
        }

        // 通道二：漏打首声母（提取 u 开头的最长韵母，如 uan / uang / uo / ui / un / u，动态过滤合法声母）
        let uFinals = ["uang", "uan", "uai", "uo", "ui", "un", "ua", "ue", "u"]
        var matchedFinal = "u"
        for fin in uFinals where lower.hasPrefix(fin) {
            matchedFinal = fin
            break
        }
        var addedInitials = 0
        for ini in highFreqInitialsOrder {
            if validSyllables.contains(ini + matchedFinal) {
                let cand = ini + lower
                if !results.contains(cand) {
                    results.append(cand)
                    addedInitials += 1
                    if addedInitials >= 6 || results.count >= 8 { break }
                }
            }
        }
        return Array(results.prefix(7))
    }
}

// MARK: - 物理惯性滚动与边缘阻尼回弹控制器
private final class InertialScroller {
    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0
    private var onStep: ((CGFloat) -> Bool)?

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    func start(step: @escaping (CGFloat) -> Bool) {
        stop()
        onStep = step
        lastTimestamp = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        if #available(iOS 15.0, *) {
            link.preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
        }
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func tick(_ link: CADisplayLink) {
        let now = link.timestamp
        let dt = CGFloat(min(0.033, max(0.004, now - lastTimestamp)))
        lastTimestamp = now
        if !(onStep?(dt) ?? false) { stop() }
    }

    deinit { stop() }
}

// MARK: - 顶部展开箭头防漏点按钮（向左外扩 6pt + 上下外扩 4pt）
private final class TolerantExpandButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        let expanded = CGRect(x: bounds.minX - 6, y: bounds.minY - 4, width: bounds.width + 10, height: bounds.height + 8)
        return expanded.contains(point)
    }
}

// MARK: - 顶部候选栏（按钮复用池 + 宽度测量缓存 + 物理惯性滑行/回弹 + 长按删词）
private final class CandidateBarView: UIView {
    var onSelectCandidate: ((Int) -> Void)?
    var onLongPressCandidate: ((Int) -> Void)?
    var onToggleExpand: (() -> Void)?

    private let clipContainer = UIView()
    private let contentView = UIView()
    private let expandButton = TolerantExpandButton(type: .system)
    private let dividerView = UIView()

    private var buttonPool: [UIButton] = []
    private var visibleCount: Int = 0
    private var offsetX: CGFloat = 0
    private var contentWidth: CGFloat = 0
    private var velocityX: CGFloat = 0
    private let scroller = InertialScroller()
    private var highlightFirstPill = true
    private var widthCache: [String: CGFloat] = [:]

    private let candidateFont = UIFont.systemFont(ofSize: 19.5, weight: .regular)
    private let arrowHitWidth: CGFloat = 54

    private static let firstPillBgColor = UIColor { trait in
        trait.userInterfaceStyle == .dark ? UIColor(white: 1.0, alpha: 0.18) : UIColor(white: 1.0, alpha: 0.96)
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear

        let hitLayerBg = UIColor(white: 0.0, alpha: 0.001)
        backgroundColor = hitLayerBg
        clipContainer.clipsToBounds = true
        clipContainer.backgroundColor = hitLayerBg
        contentView.backgroundColor = hitLayerBg
        addSubview(clipContainer)
        clipContainer.addSubview(contentView)

        dividerView.backgroundColor = UIColor.separator.withAlphaComponent(0.32)
        addSubview(dividerView)

        expandButton.tintColor = .label
        expandButton.addTarget(self, action: #selector(handleExpandTap), for: .touchDown)
        addSubview(expandButton)
        setExpanded(false)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.cancelsTouchesInView = true
        clipContainer.addGestureRecognizer(pan)

        ensurePoolSize(18)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        if newWindow == nil { scroller.stop() }
    }

    private func ensurePoolSize(_ target: Int) {
        while buttonPool.count < target {
            let idx = buttonPool.count
            let btn = UIButton(type: .custom)
            btn.titleLabel?.font = candidateFont
            btn.setTitleColor(.label, for: .normal)
            btn.setTitleColor(UIColor.label.withAlphaComponent(0.45), for: .highlighted)
            btn.tag = idx
            btn.isHidden = true
            btn.addTarget(self, action: #selector(handleTap(_:)), for: .touchUpInside)

            let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPress(_:)))
            lp.minimumPressDuration = 0.40
            lp.cancelsTouchesInView = true
            btn.addGestureRecognizer(lp)

            contentView.addSubview(btn)
            buttonPool.append(btn)
        }
    }

    private func applyFirstButtonStyle() {
        guard let first = buttonPool.first else { return }
        if highlightFirstPill {
            first.backgroundColor = Self.firstPillBgColor
            first.layer.cornerRadius = 11
            first.layer.cornerCurve = .continuous
            first.layer.shadowColor = UIColor.black.cgColor
            first.layer.shadowOpacity = 0.06
            first.layer.shadowOffset = CGSize(width: 0, height: 0.5)
            first.layer.shadowRadius = 1.2
        } else {
            first.backgroundColor = .clear
            first.layer.shadowOpacity = 0
        }
    }

    func setExpanded(_ expanded: Bool) {
        let name = expanded ? "chevron.up" : "chevron.down"
        let cfg = UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        expandButton.setImage(UIImage(systemName: name, withConfiguration: cfg), for: .normal)
    }

    func update(candidates: [String], showExpandArrow: Bool = true, highlightFirst: Bool = true) {
        scroller.stop()
        if candidates.count > buttonPool.count { ensurePoolSize(candidates.count) }
        visibleCount = candidates.count
        highlightFirstPill = highlightFirst
        offsetX = 0
        applyFirstButtonStyle()

        let hasItems = visibleCount > 0 && showExpandArrow
        expandButton.isHidden = !hasItems
        dividerView.isHidden = !hasItems

        UIView.performWithoutAnimation {
            for idx in 0..<buttonPool.count {
                let btn = buttonPool[idx]
                if idx < visibleCount {
                    btn.isHidden = false
                    if btn.title(for: .normal) != candidates[idx] {
                        btn.setTitle(candidates[idx], for: .normal)
                    }
                } else {
                    btn.isHidden = true
                }
            }
            self.setNeedsLayout()
            if !self.isHidden { self.layoutIfNeeded() }
        }
    }

    private func measuredWidth(for text: String) -> CGFloat {
        if let cached = widthCache[text] { return cached }
        let w = ceil((text as NSString).size(withAttributes: [.font: candidateFont]).width)
        if widthCache.count > 500 { widthCache.removeAll(keepingCapacity: true) }
        widthCache[text] = w
        return w
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let h = bounds.height
        let rightReserved: CGFloat = expandButton.isHidden ? 0 : arrowHitWidth
        clipContainer.frame = CGRect(x: 0, y: 0, width: max(0, bounds.width - rightReserved), height: h)
        dividerView.frame = CGRect(x: bounds.width - arrowHitWidth, y: 10, width: 0.5, height: max(0, h - 20))
        expandButton.frame = CGRect(x: bounds.width - arrowHitWidth, y: 0, width: arrowHitWidth, height: h)

        var x: CGFloat = 4
        for idx in 0..<visibleCount {
            let btn = buttonPool[idx]
            let textW = measuredWidth(for: btn.title(for: .normal) ?? "")
            let isPill = (idx == 0 && highlightFirstPill)
            let btnH: CGFloat = isPill ? min(h - 6, 36) : min(h - 4, 40)
            // 对齐 iOS 原生实测间距：单字中心距 41.0pt、相邻两字净空白 ~24.6pt（单屏展示 9 个单字）
            let btnW: CGFloat = isPill ? max(42, textW + 22) : max(41, textW + 24)
            btn.frame = CGRect(x: x, y: (h - btnH) * 0.5, width: btnW, height: btnH)
            x += btnW
        }
        contentWidth = max(x + 6, clipContainer.bounds.width)
        let minOffset = min(0, clipContainer.bounds.width - contentWidth)
        offsetX = max(minOffset, min(0, offsetX))
        contentView.frame = CGRect(x: offsetX, y: 0, width: contentWidth, height: h)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let minOffset = min(0, clipContainer.bounds.width - contentWidth)
        switch gesture.state {
        case .began:
            scroller.stop()
        case .changed:
            let dx = gesture.translation(in: clipContainer).x
            gesture.setTranslation(.zero, in: clipContainer)
            offsetX += ((offsetX > 0 && dx > 0) || (offsetX < minOffset && dx < 0)) ? dx * 0.35 : dx
            contentView.frame.origin.x = offsetX
        case .ended, .cancelled:
            velocityX = gesture.velocity(in: clipContainer).x
            scroller.start { [weak self] dt in
                guard let self = self else { return false }
                let minOff = min(0, self.clipContainer.bounds.width - self.contentWidth)
                if self.offsetX > 0 {
                    self.velocityX = 0
                    self.offsetX *= pow(0.0015, dt)
                    if abs(self.offsetX) < 0.5 { self.offsetX = 0; self.contentView.frame.origin.x = 0; return false }
                    self.contentView.frame.origin.x = self.offsetX
                    return true
                } else if self.offsetX < minOff {
                    self.velocityX = 0
                    self.offsetX = minOff - (minOff - self.offsetX) * pow(0.0015, dt)
                    if abs(minOff - self.offsetX) < 0.5 { self.offsetX = minOff; self.contentView.frame.origin.x = minOff; return false }
                    self.contentView.frame.origin.x = self.offsetX
                    return true
                } else {
                    self.offsetX += self.velocityX * dt
                    self.velocityX *= pow(0.035, dt)
                    if self.offsetX > 0 { self.offsetX = min(28, self.offsetX * 0.4); self.velocityX = 0 }
                    else if self.offsetX < minOff { self.offsetX = max(minOff - 28, minOff + (self.offsetX - minOff) * 0.4); self.velocityX = 0 }
                    self.contentView.frame.origin.x = self.offsetX
                    return abs(self.velocityX) > 15 || self.offsetX > 0 || self.offsetX < minOff
                }
            }
        default: break
        }
    }

    @objc private func handleTap(_ sender: UIButton) { onSelectCandidate?(sender.tag) }
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began, let btn = gesture.view as? UIButton else { return }
        onLongPressCandidate?(btn.tag)
    }
    @objc private func handleExpandTap() { onToggleExpand?() }

    func clearCache() {
        widthCache.removeAll(keepingCapacity: false)
    }
}

// MARK: - 剪贴板面板（支持置顶 Pin + 20 条历史）
private final class ClipboardOverlayView: UIView {
    var onSelectText: ((String) -> Void)?
    var onClose: (() -> Void)?

    private let headerBar = UIView()
    private let titleLabel = UILabel()
    private let clearAllButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    private let headerDivider = UIView()

    private let listClipView = UIView()
    private let listContentView = UIView()
    private let emptyLabel = UILabel()

    private let backdropBlur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterial))
    private var rowViews: [UIView] = []
    private var offsetY: CGFloat = 0
    private var contentHeight: CGFloat = 0
    private var velocityY: CGFloat = 0
    private let scroller = InertialScroller()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        backdropBlur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        backdropBlur.frame = bounds
        addSubview(backdropBlur)
        setupViews()
    }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        if newWindow == nil { scroller.stop() }
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupViews() {
        addSubview(headerBar); addSubview(headerDivider); addSubview(listClipView)
        listClipView.addSubview(listContentView); addSubview(emptyLabel)

        titleLabel.text = "剪贴板（点图钉置顶）"
        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .label
        headerBar.addSubview(titleLabel)

        clearAllButton.setTitle("清空", for: .normal)
        clearAllButton.titleLabel?.font = .systemFont(ofSize: 15)
        clearAllButton.setTitleColor(.systemRed, for: .normal)
        clearAllButton.addTarget(self, action: #selector(handleClearAll), for: .touchUpInside)
        headerBar.addSubview(clearAllButton)

        closeButton.setTitle("完成", for: .normal)
        closeButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        closeButton.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        headerBar.addSubview(closeButton)

        headerDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.35)

        listClipView.clipsToBounds = true
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.cancelsTouchesInView = true
        listClipView.addGestureRecognizer(pan)

        emptyLabel.text = "暂无剪贴板记录"
        emptyLabel.font = .systemFont(ofSize: 15)
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.isHidden = true
    }

    func reload() {
        rowViews.forEach { $0.removeFromSuperview() }
        scroller.stop()
        rowViews.removeAll()
        offsetY = 0

        let entries = ClipboardStore.shared.allEntries
        emptyLabel.isHidden = !entries.isEmpty
        clearAllButton.isHidden = entries.isEmpty

        let pinCfg = UIImage.SymbolConfiguration(pointSize: 14, weight: .regular)
        let delCfg = UIImage.SymbolConfiguration(pointSize: 15, weight: .regular)

        for (idx, entry) in entries.enumerated() {
            let row = UIView()
            row.backgroundColor = .clear

            let textBtn = UIButton(type: .system)
            textBtn.setTitle(entry.text.replacingOccurrences(of: "\n", with: " "), for: .normal)
            textBtn.setTitleColor(.label, for: .normal)
            textBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: entry.pinned ? .medium : .regular)
            textBtn.titleLabel?.lineBreakMode = .byTruncatingTail
            textBtn.contentHorizontalAlignment = .left
            textBtn.tag = idx
            textBtn.addTarget(self, action: #selector(handleTapItem(_:)), for: .touchUpInside)
            row.addSubview(textBtn)

            let pinBtn = UIButton(type: .system)
            pinBtn.setImage(UIImage(systemName: entry.pinned ? "pin.fill" : "pin", withConfiguration: pinCfg), for: .normal)
            pinBtn.tintColor = entry.pinned ? .systemOrange : .tertiaryLabel
            pinBtn.tag = idx
            pinBtn.addTarget(self, action: #selector(handlePinItem(_:)), for: .touchUpInside)
            row.addSubview(pinBtn)

            let delBtn = UIButton(type: .system)
            delBtn.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: delCfg), for: .normal)
            delBtn.tintColor = .tertiaryLabel
            delBtn.tag = idx
            delBtn.addTarget(self, action: #selector(handleDeleteItem(_:)), for: .touchUpInside)
            row.addSubview(delBtn)

            let sep = UIView()
            sep.backgroundColor = UIColor.separator.withAlphaComponent(0.25)
            row.addSubview(sep)

            listContentView.addSubview(row)
            rowViews.append(row)
        }
        setNeedsLayout()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = bounds.width, h = bounds.height, headerH: CGFloat = 46
        headerBar.frame = CGRect(x: 0, y: 0, width: w, height: headerH)
        titleLabel.frame = CGRect(x: 16, y: 0, width: w - 140, height: headerH)
        closeButton.frame = CGRect(x: w - 64, y: 0, width: 56, height: headerH)
        clearAllButton.frame = CGRect(x: w - 120, y: 0, width: 52, height: headerH)
        headerDivider.frame = CGRect(x: 0, y: headerH - 0.5, width: w, height: 0.5)

        let listH = max(0, h - headerH)
        listClipView.frame = CGRect(x: 0, y: headerH, width: w, height: listH)
        emptyLabel.frame = listClipView.frame

        let rowH: CGFloat = 46
        for (i, row) in rowViews.enumerated() {
            row.frame = CGRect(x: 0, y: CGFloat(i) * rowH, width: w, height: rowH)
            if row.subviews.count >= 4 {
                row.subviews[0].frame = CGRect(x: 16, y: 0, width: max(0, w - 104), height: rowH)
                row.subviews[1].frame = CGRect(x: w - 84, y: 0, width: 40, height: rowH)
                row.subviews[2].frame = CGRect(x: w - 44, y: 0, width: 40, height: rowH)
                row.subviews[3].frame = CGRect(x: 16, y: rowH - 0.5, width: max(0, w - 32), height: 0.5)
            }
        }
        contentHeight = max(CGFloat(rowViews.count) * rowH + 8, listH)
        let minOffsetY = min(0, listH - contentHeight)
        offsetY = max(minOffsetY, min(0, offsetY))
        listContentView.frame = CGRect(x: 0, y: offsetY, width: w, height: contentHeight)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let minOffsetY = min(0, listClipView.bounds.height - contentHeight)
        switch gesture.state {
        case .began:
            scroller.stop()
        case .changed:
            let dy = gesture.translation(in: listClipView).y
            gesture.setTranslation(.zero, in: listClipView)
            offsetY += ((offsetY > 0 && dy > 0) || (offsetY < minOffsetY && dy < 0)) ? dy * 0.35 : dy
            listContentView.frame.origin.y = offsetY
        case .ended, .cancelled:
            velocityY = gesture.velocity(in: listClipView).y
            scroller.start { [weak self] dt in
                guard let self = self else { return false }
                let minOff = min(0, self.listClipView.bounds.height - self.contentHeight)
                if self.offsetY > 0 {
                    self.velocityY = 0
                    self.offsetY *= pow(0.0015, dt)
                    if abs(self.offsetY) < 0.5 { self.offsetY = 0; self.listContentView.frame.origin.y = 0; return false }
                    self.listContentView.frame.origin.y = self.offsetY
                    return true
                } else if self.offsetY < minOff {
                    self.velocityY = 0
                    self.offsetY = minOff - (minOff - self.offsetY) * pow(0.0015, dt)
                    if abs(minOff - self.offsetY) < 0.5 { self.offsetY = minOff; self.listContentView.frame.origin.y = minOff; return false }
                    self.listContentView.frame.origin.y = self.offsetY
                    return true
                } else {
                    self.offsetY += self.velocityY * dt
                    self.velocityY *= pow(0.035, dt)
                    if self.offsetY > 0 { self.offsetY = min(28, self.offsetY * 0.4); self.velocityY = 0 }
                    else if self.offsetY < minOff { self.offsetY = max(minOff - 28, minOff + (self.offsetY - minOff) * 0.4); self.velocityY = 0 }
                    self.listContentView.frame.origin.y = self.offsetY
                    return abs(self.velocityY) > 15 || self.offsetY > 0 || self.offsetY < minOff
                }
            }
        default: break
        }
    }

    @objc private func handleTapItem(_ sender: UIButton) {
        let entries = ClipboardStore.shared.allEntries
        guard sender.tag >= 0 && sender.tag < entries.count else { return }
        onSelectText?(entries[sender.tag].text)
    }

    @objc private func handlePinItem(_ sender: UIButton) {
        ClipboardStore.shared.togglePin(at: sender.tag)
        reload()
    }

    @objc private func handleDeleteItem(_ sender: UIButton) {
        ClipboardStore.shared.remove(at: sender.tag)
        reload()
    }

    @objc private func handleClearAll() {
        ClipboardStore.shared.clearUnpinnedOrAll()
        reload()
    }

    @objc private func handleClose() { onClose?() }
}

// MARK: - 展开态候选词网格面板（5 列铺满 + 物理惯性滑行/回弹 + 长按删词）
private final class ExpandedCandidateView: UIView, UIGestureRecognizerDelegate {
    var onSelectCandidate: ((Int) -> Void)?
    var onLongPressCandidate: ((Int) -> Void)?
    var onCollapse: (() -> Void)?
    var onBackspace: (() -> Void)?
    var onNeedMoreCandidates: (() -> Void)?

    private var allItems: [(index: Int, text: String)] = []
    private var activeSyllable: String? = nil
    private var singleCharOnly = false
    private var selectedStroke: Int? = nil
    private var selectedTone: Int? = nil

    private let gridClipView = UIView()
    private let gridContentView = UIView()
    private var gridButtons: [UIButton] = []
    private var rowSeparators: [UIView] = []
    private var offsetY: CGFloat = 0
    private var contentHeight: CGFloat = 0
    private var velocityY: CGFloat = 0
    private let scroller = InertialScroller()

    private let rightTabBar = UIView()
    private let rightDivider = UIView()
    private let collapseButton = UIButton(type: .system)
    private let allTabButton = UIButton(type: .system)
    private let singleTabButton = UIButton(type: .system)
    private let toneTabButton = UIButton(type: .system)

    // 声调横向直选浮条（方案 A：点「声调」弹出 [一声 | 二声 | 三声 | 四声 | 清除]，2 次点击直达任意声调）
    private let tonePopupContainer = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
    private var tonePopupButtons: [UIButton] = []
    private var isTonePopupVisible = false

    private let bottomBar = UIView()
    private let bottomTopDivider = UIView()
    private let strokeTitleLabel = UILabel()
    private var strokeButtons: [UIButton] = []
    private let backspaceButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(white: 0.0, alpha: 0.001)
        setupSubViews()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        if newWindow == nil { scroller.stop() }
    }

    private func setupSubViews() {
        let hitLayerBg = UIColor(white: 0.0, alpha: 0.001)
        gridClipView.clipsToBounds = true
        gridClipView.backgroundColor = hitLayerBg
        gridContentView.backgroundColor = hitLayerBg
        addSubview(gridClipView)
        gridClipView.addSubview(gridContentView)

        // 将纵向滚动手势提升至整个展开面板（含字间缝隙、末行空区及右侧标签空白区），仅避让底部首笔筛选栏
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleVerticalPan(_:)))
        pan.cancelsTouchesInView = true
        pan.delegate = self
        addGestureRecognizer(pan)

        rightTabBar.backgroundColor = hitLayerBg
        addSubview(rightTabBar)
        rightDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.22)
        rightTabBar.addSubview(rightDivider)

        let upCfg = UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        collapseButton.setImage(UIImage(systemName: "chevron.up", withConfiguration: upCfg), for: .normal)
        collapseButton.tintColor = .label
        collapseButton.addTarget(self, action: #selector(tapCollapse), for: .touchUpInside)
        rightTabBar.addSubview(collapseButton)

        configureTabButton(allTabButton, title: "全部", action: #selector(tapAllTab))
        configureTabButton(singleTabButton, title: "单字", action: #selector(tapSingleTab))
        configureTabButton(toneTabButton, title: "声调", action: #selector(tapToneTab))
        rightTabBar.addSubview(allTabButton)
        rightTabBar.addSubview(singleTabButton)
        rightTabBar.addSubview(toneTabButton)

        bottomBar.backgroundColor = .clear
        addSubview(bottomBar)
        bottomTopDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.25)
        bottomBar.addSubview(bottomTopDivider)

        strokeTitleLabel.text = "首笔"
        strokeTitleLabel.font = .systemFont(ofSize: 14)
        strokeTitleLabel.textColor = .secondaryLabel
        strokeTitleLabel.textAlignment = .center
        bottomBar.addSubview(strokeTitleLabel)

        for (i, sym) in ["一", "丨", "丿", "丶", "乛"].enumerated() {
            let btn = UIButton(type: .system)
            btn.setTitle(sym, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 18)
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

        tonePopupContainer.layer.cornerRadius = 12
        tonePopupContainer.layer.cornerCurve = .continuous
        tonePopupContainer.clipsToBounds = true
        tonePopupContainer.layer.borderWidth = 0.5
        tonePopupContainer.layer.borderColor = UIColor.separator.withAlphaComponent(0.35).cgColor
        tonePopupContainer.isHidden = true
        addSubview(tonePopupContainer)

        let toneChoices: [(title: String, tag: Int)] = [("一声", 1), ("二声", 2), ("三声", 3), ("四声", 4), ("清除", 0)]
        for item in toneChoices {
            let btn = UIButton(type: .system)
            btn.setTitle(item.title, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 13.5, weight: item.tag == 0 ? .regular : .medium)
            btn.layer.cornerRadius = 8
            btn.layer.cornerCurve = .continuous
            btn.tag = item.tag
            btn.addTarget(self, action: #selector(tapTonePopupOption(_:)), for: .touchUpInside)
            tonePopupContainer.contentView.addSubview(btn)
            tonePopupButtons.append(btn)
        }

        refreshTabAndStrokeAppearance()
    }

    private func configureTabButton(_ btn: UIButton, title: String, action: Selector) {
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        btn.layer.cornerRadius = 15
        btn.layer.cornerCurve = .continuous
        btn.addTarget(self, action: action, for: .touchUpInside)
    }

    func update(candidates: [String], activeSyllable: String? = nil, resetFilter: Bool = false, preserveOffset: Bool = false) {
        let savedOffset = preserveOffset ? offsetY : 0
        scroller.stop()
        allItems = candidates.enumerated().map { ($0.offset, $0.element) }
        self.activeSyllable = activeSyllable
        if resetFilter {
            singleCharOnly = false
            selectedStroke = nil
            selectedTone = nil
            setTonePopupVisible(false, animated: false)
            refreshTabAndStrokeAppearance()
        }
        rebuildGrid(initialOffsetY: savedOffset)
    }

    private func filteredItems() -> [(index: Int, text: String)] {
        let filterRare = KeyboardSettings.shared.filterRareExpandedCharsEnabled
        let syl = activeSyllable
        let isSingleSyl = (syl != nil && !(syl!.isEmpty))

        if selectedStroke == nil && selectedTone == nil && !singleCharOnly {
            guard filterRare && isSingleSyl else { return allItems }
            return allItems.filter { item in
                if item.text.count > 1 { return true }
                // 单音节展开态过滤非汉字（如数字 7）与非本音冷门古音字（如 qi 下的 枝/揭/乾/瀑）
                return CharToneLookup.shared.matchesSyllable(item.text, expectedPinyin: syl)
            }
        }
        return allItems.filter { item in
            guard CharToneLookup.isCJKChar(item.text) else { return false }
            if filterRare && isSingleSyl && !CharToneLookup.shared.matchesSyllable(item.text, expectedPinyin: syl) {
                return false
            }
            if let stroke = selectedStroke, FirstStrokeLookup.shared.stroke(for: item.text) != stroke {
                return false
            }
            if let tone = selectedTone, CharToneLookup.shared.tone(for: item.text, expectedPinyin: syl) != tone {
                return false
            }
            return true
        }
    }

    private func rebuildGrid(initialOffsetY: CGFloat = 0) {
        gridButtons.forEach { $0.removeFromSuperview() }
        gridButtons.removeAll()
        rowSeparators.forEach { $0.removeFromSuperview() }
        rowSeparators.removeAll()
        offsetY = initialOffsetY

        let items = filteredItems()
        let isAllMode = !singleCharOnly && selectedStroke == nil && selectedTone == nil
        let firstPillBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1.0, alpha: 0.18) : UIColor(white: 1.0, alpha: 0.96) }

        for (pos, item) in items.enumerated() {
            let btn = UIButton(type: .custom)
            btn.setTitle(item.text, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 20)
            btn.titleLabel?.adjustsFontSizeToFitWidth = true
            btn.titleLabel?.minimumScaleFactor = 0.75
            btn.setTitleColor(.label, for: .normal)
            btn.setTitleColor(UIColor.label.withAlphaComponent(0.45), for: .highlighted)
            btn.contentHorizontalAlignment = .center
            btn.tag = item.index
            btn.addTarget(self, action: #selector(tapGridCandidate(_:)), for: .touchUpInside)

            let lp = UILongPressGestureRecognizer(target: self, action: #selector(longPressGridCandidate(_:)))
            lp.minimumPressDuration = 0.40
            lp.cancelsTouchesInView = true
            btn.addGestureRecognizer(lp)

            if isAllMode && pos == 0 {
                btn.backgroundColor = firstPillBg
                btn.layer.cornerRadius = 11
                btn.layer.cornerCurve = .continuous
            }
            gridContentView.addSubview(btn)
            gridButtons.append(btn)
        }
        setNeedsLayout()
        layoutIfNeeded()
    }

    private func refreshTabAndStrokeAppearance() {
        let activeBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1.0, alpha: 0.20) : UIColor(white: 1.0, alpha: 0.92) }
        let isAllActive = !singleCharOnly && selectedStroke == nil && selectedTone == nil
        allTabButton.backgroundColor = isAllActive ? activeBg : .clear
        allTabButton.setTitleColor(isAllActive ? .label : .secondaryLabel, for: .normal)
        singleTabButton.backgroundColor = !isAllActive ? activeBg : .clear
        singleTabButton.setTitleColor(!isAllActive ? .label : .secondaryLabel, for: .normal)
        let toneTitles = [1: "一声", 2: "二声", 3: "三声", 4: "四声"]
        toneTabButton.setTitle(selectedTone.flatMap { toneTitles[$0] } ?? "声调", for: .normal)
        toneTabButton.backgroundColor = (selectedTone != nil) ? activeBg : .clear
        toneTabButton.setTitleColor((selectedTone != nil) ? .systemBlue : .secondaryLabel, for: .normal)
        for btn in strokeButtons { btn.backgroundColor = (selectedStroke == btn.tag) ? activeBg : .clear }
        for btn in tonePopupButtons {
            if btn.tag == 0 {
                btn.backgroundColor = .clear
                btn.setTitleColor(.secondaryLabel, for: .normal)
            } else {
                let isSel = (selectedTone == btn.tag)
                btn.backgroundColor = isSel ? .systemBlue : .clear
                btn.setTitleColor(isSel ? .white : .label, for: .normal)
            }
        }
    }

    private func columnSpan(for text: String) -> Int {
        if singleCharOnly || selectedStroke != nil || selectedTone != nil { return 1 }
        let len = text.count
        if len <= 2 { return 1 }
        if len <= 4 { return 2 }
        if len <= 6 { return 3 }
        return 6
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = bounds.width, h = bounds.height, bottomH: CGFloat = 42, rightW: CGFloat = 48, topH = max(0, h - bottomH)

        gridClipView.frame = CGRect(x: 0, y: 0, width: max(0, w - rightW), height: topH)
        rightTabBar.frame = CGRect(x: w - rightW, y: 0, width: rightW, height: topH)
        rightDivider.frame = CGRect(x: 0, y: 8, width: 0.5, height: max(0, topH - 16))
        bottomBar.frame = CGRect(x: 0, y: h - bottomH, width: w, height: bottomH)
        bottomTopDivider.frame = CGRect(x: 0, y: 0, width: w, height: 0.5)

        collapseButton.frame = CGRect(x: 0, y: 0, width: rightW, height: 48)
        let tabW: CGFloat = 42, tabH: CGFloat = 28, tabStartY = max(50, topH * 0.26)
        allTabButton.frame = CGRect(x: (rightW - tabW) * 0.5, y: tabStartY, width: tabW, height: tabH)
        singleTabButton.frame = CGRect(x: (rightW - tabW) * 0.5, y: tabStartY + tabH + 8, width: tabW, height: tabH)
        toneTabButton.frame = CGRect(x: (rightW - tabW) * 0.5, y: tabStartY + (tabH + 8) * 2, width: tabW, height: tabH)

        let titleW: CGFloat = 48, backW: CGFloat = 48
        strokeTitleLabel.frame = CGRect(x: 6, y: 0, width: titleW, height: bottomH)
        backspaceButton.frame = CGRect(x: w - backW - 4, y: 0, width: backW, height: bottomH)

        let strokeAreaX = titleW + 8, strokeAreaW = max(0, w - strokeAreaX - backW - 8)
        let eachW = strokeAreaW / CGFloat(max(1, strokeButtons.count))
        for (i, btn) in strokeButtons.enumerated() {
            btn.frame = CGRect(x: strokeAreaX + CGFloat(i) * eachW + 2, y: 5, width: max(20, eachW - 4), height: bottomH - 10)
        }

        rowSeparators.forEach { $0.removeFromSuperview() }
        rowSeparators.removeAll()

        let areaW = gridClipView.bounds.width, rowH: CGFloat = 41, maxCols = 6
        var rows: [[(btn: UIButton, span: Int)]] = []
        var currentRow: [(btn: UIButton, span: Int)] = []
        var currentSpan = 0

        for btn in gridButtons {
            let span = columnSpan(for: btn.title(for: .normal) ?? "")
            if currentSpan + span > maxCols && !currentRow.isEmpty {
                rows.append(currentRow); currentRow = []; currentSpan = 0
            }
            currentRow.append((btn, span)); currentSpan += span
        }
        if !currentRow.isEmpty { rows.append(currentRow) }

        let isAllMode = !singleCharOnly && selectedStroke == nil && selectedTone == nil
        for (rowIndex, row) in rows.enumerated() {
            let y = CGFloat(rowIndex) * rowH
            let totalSpan = row.reduce(0) { $0 + $1.span }
            let isLastRow = (rowIndex == rows.count - 1)
            let denom = CGFloat((!isLastRow || totalSpan >= maxCols) ? max(1, totalSpan) : maxCols)

            var x: CGFloat = 0
            for (colIndex, item) in row.enumerated() {
                let cellW = areaW * CGFloat(item.span) / denom
                if isAllMode && rowIndex == 0 && colIndex == 0 {
                    item.btn.frame = CGRect(x: x + 3, y: y + 3, width: max(20, cellW - 6), height: rowH - 6)
                } else {
                    item.btn.frame = CGRect(x: x, y: y, width: cellW, height: rowH)
                }
                x += cellW
            }

            if rowIndex < rows.count - 1 {
                let sep = UIView(frame: CGRect(x: 8, y: y + rowH - 0.5, width: max(0, areaW - 16), height: 0.5))
                sep.backgroundColor = UIColor.separator.withAlphaComponent(0.18)
                sep.isUserInteractionEnabled = false
                gridContentView.addSubview(sep)
                rowSeparators.append(sep)
            }
        }

        contentHeight = max(CGFloat(rows.count) * rowH + 8, gridClipView.bounds.height)
        let minOffsetY = min(0, gridClipView.bounds.height - contentHeight)
        offsetY = max(minOffsetY, min(0, offsetY))
        gridContentView.frame = CGRect(x: 0, y: offsetY, width: areaW, height: contentHeight)

        // 布局声调横向直选浮条：贴近右侧「声调」按钮正左侧，避开底部首笔栏
        let popupH: CGFloat = 38
        let popupW = min(268, max(210, w - rightW - 14))
        let popupX = max(8, w - rightW - popupW - 6)
        let idealY = toneTabButton.frame.midY - popupH * 0.5
        let popupY = max(8, min(topH - popupH - 6, idealY))
        tonePopupContainer.frame = CGRect(x: popupX, y: popupY, width: popupW, height: popupH)
        let innerPad: CGFloat = 4
        let btnGap: CGFloat = 3
        let count = CGFloat(max(1, tonePopupButtons.count))
        let eachBtnW = (popupW - innerPad * 2 - btnGap * (count - 1)) / count
        for (idx, btn) in tonePopupButtons.enumerated() {
            btn.frame = CGRect(x: innerPad + CGFloat(idx) * (eachBtnW + btnGap), y: 3, width: eachBtnW, height: popupH - 6)
        }
    }

    private func setTonePopupVisible(_ visible: Bool, animated: Bool = true) {
        isTonePopupVisible = visible
        if visible {
            bringSubviewToFront(tonePopupContainer)
            refreshTabAndStrokeAppearance()
            tonePopupContainer.isHidden = false
            if animated {
                tonePopupContainer.alpha = 0
                tonePopupContainer.transform = CGAffineTransform(translationX: 10, y: 0).scaledBy(x: 0.96, y: 0.96)
                UIView.animate(withDuration: 0.14) {
                    self.tonePopupContainer.alpha = 1
                    self.tonePopupContainer.transform = .identity
                }
            } else {
                tonePopupContainer.alpha = 1
                tonePopupContainer.transform = .identity
            }
        } else {
            if animated && !tonePopupContainer.isHidden {
                UIView.animate(withDuration: 0.10, animations: {
                    self.tonePopupContainer.alpha = 0
                }, completion: { _ in
                    if !self.isTonePopupVisible { self.tonePopupContainer.isHidden = true }
                })
            } else {
                tonePopupContainer.isHidden = true
            }
        }
    }

    @objc private func handleVerticalPan(_ gesture: UIPanGestureRecognizer) {
        let minOffsetY = min(0, gridClipView.bounds.height - contentHeight)
        switch gesture.state {
        case .began: scroller.stop(); if isTonePopupVisible { setTonePopupVisible(false) }
        case .changed:
            let dy = gesture.translation(in: gridClipView).y
            gesture.setTranslation(.zero, in: gridClipView)
            offsetY += ((offsetY > 0 && dy > 0) || (offsetY < minOffsetY && dy < 0)) ? dy * 0.35 : dy
            gridContentView.frame.origin.y = offsetY
            if offsetY <= minOffsetY + 120 { onNeedMoreCandidates?() }
        case .ended, .cancelled:
            velocityY = gesture.velocity(in: gridClipView).y
            scroller.start { [weak self] dt in
                guard let self = self else { return false }
                let minOff = min(0, self.gridClipView.bounds.height - self.contentHeight)
                if self.offsetY > 0 {
                    self.velocityY = 0
                    self.offsetY *= pow(0.0015, dt)
                    if abs(self.offsetY) < 0.5 { self.offsetY = 0; self.gridContentView.frame.origin.y = 0; return false }
                    self.gridContentView.frame.origin.y = self.offsetY
                    return true
                } else if self.offsetY < minOff {
                    self.velocityY = 0
                    self.offsetY = minOff - (minOff - self.offsetY) * pow(0.0015, dt)
                    if abs(minOff - self.offsetY) < 0.5 { self.offsetY = minOff; self.gridContentView.frame.origin.y = minOff; return false }
                    self.gridContentView.frame.origin.y = self.offsetY
                    return true
                } else {
                    self.offsetY += self.velocityY * dt
                    self.velocityY *= pow(0.035, dt)
                    if self.offsetY > 0 { self.offsetY = min(28, self.offsetY * 0.4); self.velocityY = 0 }
                    else if self.offsetY < minOff { self.offsetY = max(minOff - 28, minOff + (self.offsetY - minOff) * 0.4); self.velocityY = 0 }
                    self.gridContentView.frame.origin.y = self.offsetY
                    return abs(self.velocityY) > 15 || self.offsetY > 0 || self.offsetY < minOff
                }
            }
        default: break
        }
    }

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        if gestureRecognizer is UIPanGestureRecognizer {
            let pt = gestureRecognizer.location(in: self)
            // 底部首笔栏不拦截纵向滑动
            if bottomBar.frame.contains(pt) { return false }
        }
        return true
    }

    @objc private func tapAllTab() {
        if isTonePopupVisible { setTonePopupVisible(false) }
        singleCharOnly = false; selectedStroke = nil; selectedTone = nil; refreshTabAndStrokeAppearance(); rebuildGrid()
    }
    @objc private func tapSingleTab() {
        if isTonePopupVisible { setTonePopupVisible(false) }
        singleCharOnly = true; selectedStroke = nil; selectedTone = nil; refreshTabAndStrokeAppearance(); rebuildGrid()
        if filteredItems().count < 24 { onNeedMoreCandidates?() }
    }
    @objc private func tapToneTab() {
        setTonePopupVisible(!isTonePopupVisible, animated: true)
    }
    @objc private func tapTonePopupOption(_ sender: UIButton) {
        let tag = sender.tag
        if tag == 0 || selectedTone == tag {
            selectedTone = nil
        } else {
            selectedTone = tag
            singleCharOnly = true
        }
        setTonePopupVisible(false, animated: true)
        refreshTabAndStrokeAppearance()
        rebuildGrid()
        if filteredItems().count < 24 { onNeedMoreCandidates?() }
    }
    @objc private func tapStroke(_ sender: UIButton) {
        if isTonePopupVisible { setTonePopupVisible(false) }
        if selectedStroke == sender.tag { selectedStroke = nil } else { selectedStroke = sender.tag; singleCharOnly = true }
        refreshTabAndStrokeAppearance(); rebuildGrid()
        if filteredItems().count < 24 { onNeedMoreCandidates?() }
    }
    @objc private func tapGridCandidate(_ sender: UIButton) {
        if isTonePopupVisible { setTonePopupVisible(false); return }
        onSelectCandidate?(sender.tag)
    }
    @objc private func longPressGridCandidate(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began, let btn = gesture.view as? UIButton else { return }
        onLongPressCandidate?(btn.tag)
    }
    @objc private func tapCollapse() { onCollapse?() }
    @objc private func tapBackspace() { onBackspace?() }
}

// MARK: - 键盘面板与 Shift 状态
private enum KeyboardMode {
    case pinyin
    case numbers
    case symbols
    case numpad
}

private enum ShiftState {
    case off
    case single
    case locked
}

// MARK: - 边缘容错功能键（扩大 3~4pt 不可见命中区，填补底行/侧边键 6pt 缝隙并保留完整手势）
private final class TolerantFunctionButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        // 顶部不外扩（0pt），防止底行空格键向上抢占第 3 行 n/b/v/m 的偏下触控；仅保留左右 3pt 与底边 4pt 容错
        let expanded = CGRect(x: bounds.minX - 3, y: bounds.minY, width: bounds.width + 6, height: bounds.height + 4)
        return expanded.contains(point)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        applyDarkBorder()
    }

    func applyDarkBorder() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        layer.borderWidth = isDark ? 0.5 : 0
        layer.borderColor = isDark ? UIColor(white: 1.0, alpha: 0.08).cgColor : nil
        layer.shadowOpacity = isDark ? 0.14 : 0.04
        layer.shadowOffset = isDark ? CGSize(width: 0, height: 1) : CGSize(width: 0, height: 0.5)
        layer.shadowRadius = isDark ? 0.8 : 0.5
    }
}

// MARK: - iOS 原生圆角字母键帽（固化 shadowPath + 静态颜色零分配）
private final class KeyCapView: UIView {
    let titleLabel = UILabel()
    let swipeHintLabel = UILabel()
    var keyValue: String
    private var normalTitleBackup: String?

    private static let normalBgColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white }
    private static let highBgColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.50, alpha: 1) : UIColor(white: 0.90, alpha: 1) }
    private static let swipePreviewBgColor = UIColor.systemBlue.withAlphaComponent(0.22)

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
        titleLabel.textColor = .label
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(titleLabel)

        swipeHintLabel.font = .systemFont(ofSize: 9.5, weight: .medium)
        swipeHintLabel.textColor = .tertiaryLabel
        swipeHintLabel.textAlignment = .right
        swipeHintLabel.isHidden = true
        swipeHintLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(swipeHintLabel)

        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -0.5),
            swipeHintLabel.topAnchor.constraint(equalTo: topAnchor, constant: 2),
            swipeHintLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -3)
        ])
        backgroundColor = Self.normalBgColor
        applyDarkBorder()
    }

    func setSwipeHint(_ symbol: String?, visible: Bool) {
        if visible, let sym = symbol, !sym.isEmpty {
            swipeHintLabel.text = sym
            swipeHintLabel.isHidden = false
        } else {
            swipeHintLabel.text = nil
            swipeHintLabel.isHidden = true
        }
    }

    func setSwipeUpPreview(_ symbol: String?) {
        if let sym = symbol {
            if normalTitleBackup == nil { normalTitleBackup = titleLabel.text }
            titleLabel.text = sym
            titleLabel.textColor = .systemBlue
            backgroundColor = Self.swipePreviewBgColor
        } else {
            if let orig = normalTitleBackup {
                titleLabel.text = orig
                normalTitleBackup = nil
            }
            titleLabel.textColor = .label
            backgroundColor = Self.normalBgColor
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        applyDarkBorder()
    }

    private func applyDarkBorder() {
        let isDark = traitCollection.userInterfaceStyle == .dark
        layer.borderWidth = isDark ? 0.5 : 0
        layer.borderColor = isDark ? UIColor(white: 1.0, alpha: 0.09).cgColor : nil
        layer.shadowOpacity = isDark ? 0.14 : 0.04
        layer.shadowOffset = isDark ? CGSize(width: 0, height: 1) : CGSize(width: 0, height: 0.5)
        layer.shadowRadius = isDark ? 0.8 : 0.5
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layoutSubviews() {
        super.layoutSubviews()
        layer.shadowPath = UIBezierPath(roundedRect: bounds, cornerRadius: 8.5).cgPath
    }

    func updateAppearance(highlighted: Bool) {
        if !highlighted && normalTitleBackup != nil {
            setSwipeUpPreview(nil)
            return
        }
        backgroundColor = highlighted ? Self.highBgColor : Self.normalBgColor
    }
}

// MARK: - 按键上滑符号自定义编辑面板（无需弹窗，键盘扩展内直接逐键编辑 + 恢复默认）
private final class SwipeSymbolEditorOverlayView: UIView {
    var onChanged: (() -> Void)?
    var onClose: (() -> Void)?

    private var selectedLetter: String = "q"
    private let headerBar = UIView()
    private let titleLabel = UILabel()
    private let resetButton = UIButton(type: .system)
    private let closeButton = UIButton(type: .system)
    private let keysContainer = UIView()
    private var letterButtons: [String: UIButton] = [:]
    private let pickerScroll = UIScrollView()
    private let pickerStack = UIStackView()
    private let backdropBlur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterial))

    private let rows: [[String]] = [
        ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
        ["a", "s", "d", "f", "g", "h", "j", "k", "l"],
        ["z", "x", "c", "v", "b", "n", "m"]
    ]

    private let symbolPalette: [String] = [
        "清空", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0",
        "，", "。", "、", "？", "！", "：", "；", "“", "”", "（", "）",
        "【", "】", "《", "》", "—", "…", "·", "¥", "@", "#", "%", "&", "*",
        "-", "_", "/", "\\", "+", "=", "(", ")", ".", ",", "?", "!", ":", ";"
    ]

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        backdropBlur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        backdropBlur.frame = bounds
        addSubview(backdropBlur)
        setupUI()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupUI() {
        addSubview(headerBar)
        addSubview(keysContainer)
        addSubview(pickerScroll)

        titleLabel.font = .systemFont(ofSize: 13.5, weight: .semibold)
        titleLabel.textColor = .label
        headerBar.addSubview(titleLabel)

        resetButton.setTitle("恢复默认", for: .normal)
        resetButton.titleLabel?.font = .systemFont(ofSize: 13.5)
        resetButton.setTitleColor(.systemOrange, for: .normal)
        resetButton.addTarget(self, action: #selector(handleReset), for: .touchUpInside)
        headerBar.addSubview(resetButton)

        closeButton.setTitle("完成", for: .normal)
        closeButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .semibold)
        closeButton.addTarget(self, action: #selector(handleClose), for: .touchUpInside)
        headerBar.addSubview(closeButton)

        for row in rows {
            for letter in row {
                let btn = UIButton(type: .custom)
                btn.titleLabel?.numberOfLines = 2
                btn.titleLabel?.textAlignment = .center
                btn.layer.cornerRadius = 6
                btn.layer.cornerCurve = .continuous
                btn.accessibilityIdentifier = letter
                btn.addTarget(self, action: #selector(handleSelectLetter(_:)), for: .touchUpInside)
                keysContainer.addSubview(btn)
                letterButtons[letter] = btn
            }
        }

        pickerScroll.showsHorizontalScrollIndicator = false
        pickerStack.axis = .horizontal
        pickerStack.spacing = 6
        pickerStack.alignment = .center
        pickerStack.translatesAutoresizingMaskIntoConstraints = false
        pickerScroll.addSubview(pickerStack)
        NSLayoutConstraint.activate([
            pickerStack.leadingAnchor.constraint(equalTo: pickerScroll.contentLayoutGuide.leadingAnchor, constant: 10),
            pickerStack.trailingAnchor.constraint(equalTo: pickerScroll.contentLayoutGuide.trailingAnchor, constant: -10),
            pickerStack.topAnchor.constraint(equalTo: pickerScroll.contentLayoutGuide.topAnchor),
            pickerStack.bottomAnchor.constraint(equalTo: pickerScroll.contentLayoutGuide.bottomAnchor),
            pickerStack.heightAnchor.constraint(equalTo: pickerScroll.frameLayoutGuide.heightAnchor)
        ])

        let chipBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.30, alpha: 1) : .white }
        for sym in symbolPalette {
            let btn = UIButton(type: .system)
            btn.setTitle(sym, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: sym == "清空" ? 13 : 17, weight: .medium)
            btn.setTitleColor(sym == "清空" ? .systemRed : .label, for: .normal)
            btn.backgroundColor = chipBg
            btn.layer.cornerRadius = 7
            btn.layer.cornerCurve = .continuous
            btn.contentEdgeInsets = UIEdgeInsets(top: 5, left: 10, bottom: 5, right: 10)
            btn.addTarget(self, action: #selector(handlePickSymbol(_:)), for: .touchUpInside)
            pickerStack.addArrangedSubview(btn)
        }

        reload()
    }

    func reload() {
        let curSym = KeyboardSettings.shared.swipeUpSymbol(for: selectedLetter) ?? "无"
        titleLabel.text = "编辑上滑：\(selectedLetter.uppercased()) → \(curSym)"
        let normalBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.30, alpha: 0.95) : .white }
        for (letter, btn) in letterButtons {
            let sym = KeyboardSettings.shared.swipeUpSymbol(for: letter) ?? "·"
            let isSel = (letter == selectedLetter)
            let attr = NSMutableAttributedString(
                string: "\(sym)\n",
                attributes: [.font: UIFont.systemFont(ofSize: 11, weight: .semibold),
                             .foregroundColor: isSel ? UIColor.white : UIColor.systemBlue]
            )
            attr.append(NSAttributedString(
                string: letter.uppercased(),
                attributes: [.font: UIFont.systemFont(ofSize: 13, weight: .regular),
                             .foregroundColor: isSel ? UIColor.white : UIColor.label]
            ))
            btn.setAttributedTitle(attr, for: .normal)
            btn.backgroundColor = isSel ? .systemBlue : normalBg
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = bounds.width, h = bounds.height
        guard w > 0, h > 0 else { return }
        let headerH: CGFloat = 38
        let pickerH: CGFloat = 46
        headerBar.frame = CGRect(x: 0, y: 4, width: w, height: headerH)
        closeButton.frame = CGRect(x: w - 58, y: 0, width: 50, height: headerH)
        resetButton.frame = CGRect(x: w - 126, y: 0, width: 66, height: headerH)
        titleLabel.frame = CGRect(x: 12, y: 0, width: max(0, w - 140), height: headerH)

        let keysY = headerH + 6
        let keysH = max(80, h - keysY - pickerH - 8)
        keysContainer.frame = CGRect(x: 6, y: keysY, width: w - 12, height: keysH)
        pickerScroll.frame = CGRect(x: 0, y: h - pickerH - 4, width: w, height: pickerH)

        let gap: CGFloat = 4
        let rowH = (keysH - gap * 2) / 3.0
        let kw = (keysContainer.bounds.width - gap * 9) / 10.0
        for (rIdx, row) in rows.enumerated() {
            let rowW = CGFloat(row.count) * kw + CGFloat(row.count - 1) * gap
            let startX = (keysContainer.bounds.width - rowW) * 0.5
            let y = CGFloat(rIdx) * (rowH + gap)
            for (cIdx, letter) in row.enumerated() {
                letterButtons[letter]?.frame = CGRect(x: startX + CGFloat(cIdx) * (kw + gap), y: y, width: kw, height: rowH)
            }
        }
    }

    @objc private func handleSelectLetter(_ sender: UIButton) {
        guard let letter = sender.accessibilityIdentifier else { return }
        selectedLetter = letter
        reload()
    }

    @objc private func handlePickSymbol(_ sender: UIButton) {
        guard let title = sender.title(for: .normal) else { return }
        if title == "清空" {
            KeyboardSettings.shared.setSwipeUpSymbol(nil, for: selectedLetter)
        } else {
            KeyboardSettings.shared.setSwipeUpSymbol(title, for: selectedLetter)
        }
        reload()
        onChanged?()
    }

    @objc private func handleReset() {
        KeyboardSettings.shared.resetSwipeUpSymbolsToDefault()
        reload()
        onChanged?()
    }

    @objc private func handleClose() { onClose?() }
}

// MARK: - 主键盘控制器
final class CustomKeyboardViewController: UIInputViewController {

    private let rimeBridge = RimeBridge.shared()
    private let settings = KeyboardSettings.shared
    private static let sharedRimeQueue = DispatchQueue(label: "com.custom.ime.rimeQueue.shared", qos: .userInteractive)
    private var rimeQueue: DispatchQueue { Self.sharedRimeQueue }
    private let genLock = NSLock()
    private var latestGeneration: UInt64 = 0
    private var appliedGeneration: UInt64 = 0

    private let softFeedback = UIImpactFeedbackGenerator(style: .soft)
    private let rigidFeedback = UIImpactFeedbackGenerator(style: .rigid)
    private let mediumFeedback = UIImpactFeedbackGenerator(style: .medium)
    private let selectionFeedback = UISelectionFeedbackGenerator()

    private enum CandidateOrigin: Equatable {
        case rime(index: Int)
        case frontInjected(isSplitProbe: Bool, isUserPhrase: Bool, isEmojiOrShortcut: Bool)
    }

    private struct CandidateEntry {
        let text: String
        let origin: CandidateOrigin
    }

    private var displayEntries: [CandidateEntry] = []
    private var lastSelfEditTime: CFTimeInterval = 0
    private var lastKnownBeforeContext: String? = nil

    private var mode: KeyboardMode = .pinyin
    private var isEnglishMode = false
    private var isSecureField = false
    private var lastAppliedTraitsKey: String = ""
    private var shiftState: ShiftState = .off
    private var lastShiftTapTime: TimeInterval = 0
    private var lastPlainSpaceTime: TimeInterval = 0
    private var isCandidatesExpanded = false
    private var expandedFetchLimit: Int = 48
    private var isFetchingMoreExpanded = false
    private var lastCommittedWordForBigram: String = ""
    private var lastCommittedTimeForBigram: CFTimeInterval = 0

    private var currentPreedit: String = ""
    private var currentRawInput: String = ""
    private var lastSentMarkedPreedit: String = ""
    private var lastSentMarkedCaret: Int = -1
    private var currentLexiconMatches: [String] = []
    private var currentUserPhraseMatches: [String] = []
    private var currentDynamicShortcuts: [String] = []
    private var currentRimeCandidates: [String] = []
    private var currentCorrectedCandidates: [String] = []
    private var currentPromotedCorrections: [String] = []
    private var currentSecondaryCorrections: [String] = []
    private var currentSplitProbeCandidates: [String] = []
    private var currentSplitProbeSpacedPinyin: String? = nil
    private var currentEmojiMatches: [String] = []
    private var currentNextWordSuggestions: [String] = []
    private var postCommitEmojiSet: Set<String> = []
    private var activeSelectionTarget: String = ""
    private var selectionReplacementCandidates: [String] = []
    private var selectionLookupGeneration: UInt64 = 0
    private var displayCandidates: [String] = []

    // 误选上屏退格撤回拼音（可开关 + 可调秒数）
    private struct CommitUndoInfo {
        let committedText: String
        let insertedCount: Int
        let rawPinyin: String
        let timestamp: CFTimeInterval
    }
    private var lastCommitUndo: CommitUndoInfo?
    private var undoCommitHideTimer: Timer?

    // 用户自造词跟踪
    private var activeCompositionRaw: String = ""
    private var activeCompositionSpaced: String = ""
    private var activeSelectionSteps: Int = 0
    private var lastSingleCommitPinyin: String = ""
    private var lastSingleCommitWord: String = ""
    private var lastSingleCommitTime: TimeInterval = 0

    private var systemLexiconMap: [String: [String]] = [:]
    private var pendingPasteboardChangeCount: Int = -1
    private var pendingPasteBannerText: String?
    private var pendingPasteVerifiedCode: String?
    private var pasteboardPollTimer: Timer?

    // 删除键分段加速连删 + 上滑清空/下滑恢复 + 顶部撤销条
    private var backspaceTimer: Timer?
    private var backspaceTickCount: Int = 0
    private var backspaceStartPoint: CGPoint = .zero
    private var backspaceSwipeHandled = false
    private var backspaceSnapshotBefore: String = ""
    private var backspaceSnapshotAfter: String = ""
    private var lastClearedText: String?
    private var lastClearedTimestamp: CFTimeInterval = 0

    // 空格键触控板（方案五：底行全宽粗调音节 + 上滑进字母区锁定逐字母精调）
    private var isTrackpadMode = false
    private var trackpadFineMode = false
    private var trackpadStartPoint: CGPoint = .zero
    private var trackpadBottomRowTopY: CGFloat = 0
    private var trackpadLastPoint: CGPoint = .zero
    private var trackpadAccX: CGFloat = 0
    private var trackpadAccY: CGFloat = 0

    // 触控视觉追踪 + 全序列触点代价缓存
    private struct ActiveLetterTouch {
        var cap: KeyCapView
        var hit: PinyinTouchCorrector.HitResult
        let startKey: String
        let startPoint: CGPoint
        let startTime: CFTimeInterval
        var didGlideToOtherKey: Bool
        var swipeUpSymbol: String?
    }
    private var activeLetterTouches: [ObjectIdentifier: ActiveLetterTouch] = [:]
    private var touchEvidences: [PinyinTouchCorrector.TouchKeyEvidence] = []
    private var lastComposeShiftTapTime: CFTimeInterval = 0
    private var cachedLetterFrames: [String: CGRect] = [:]
    private var cachedLetterUnionRect: CGRect = .null

    private let numberPanelAutoReturnSymbols: Set<String> = ["。", "，", "、", "？", "！", "；", "）", "”"]
    // 成对括号/引号自动补全并居中光标；退格采用正常单字符删除（各删一次）
    private let autoPairMap: [String: String] = ["（": "（）", "“": "“”", "【": "【】", "《": "《》", "(": "()", "{": "{}"]

    // MARK: UI 容器与约束
    private var keyboardHeightConstraint: NSLayoutConstraint!
    private var containerLeadingConstraint: NSLayoutConstraint!
    private var containerTrailingConstraint: NSLayoutConstraint!
    private var clipboardLeadingConstraint: NSLayoutConstraint!
    private var clipboardTrailingConstraint: NSLayoutConstraint!
    private var candidateBarLeadingConstraint: NSLayoutConstraint!
    private var candidateBarTrailingConstraint: NSLayoutConstraint!
    private var undoCommitBannerWidthConstraint: NSLayoutConstraint!
    private let undoCommitDivider = UIView()

    private let standalonePreeditBar = UIView()
    private let standalonePreeditLabel = UILabel()
    private let standalonePreeditDivider = UIView()
    private var standalonePreeditHeightConstraint: NSLayoutConstraint!

    private let topBar = UIView()
    private let candidateBar = CandidateBarView()
    private let expandedCandidateView = ExpandedCandidateView()
    private let clipboardOverlay = ClipboardOverlayView()
    private let bigBangOverlay = BigBangOverlayView()
    private let numpadTopBar = UIView()
    private let undoClearBannerButton = UIButton(type: .system)
    private let undoCommitBannerButton = UIButton(type: .system)
    private var settingsBadgeDot: UIView?
    private var diagExportButton: UIButton?
    private var diagClearButton: UIButton?

    private let deleteConfirmBar = UIView()
    private let deleteConfirmLabel = UILabel()
    private var pendingDeleteWord: String?

    private let pasteBannerButton = UIButton(type: .custom)
    private let pastePreviewLabel = UILabel()
    private let pasteSubLabel = UILabel()
    private let pasteLeftDivider = UIView()
    private let pasteRightDivider = UIView()
    private let clipboardEntryButton = UIButton(type: .system)
    private let pasteBigBangButton = UIButton(type: .system)
    private let oneHandRestoreButton = UIButton(type: .system)

    private let keyboardContainer = UIView()
    private let pinyinPanel = UIView()
    private let numberPanel = UIView()
    private let symbolPanel = UIView()
    private let numpadPanel = UIView()

    private var letterKeyViews: [String: KeyCapView] = [:]
    private var shiftKeyButton: UIButton!
    private var returnKeyButtons: [UIButton] = []
    private var langToggleButtons: [UIButton] = []
    private var leftBottomNormalConstraints: [NSLayoutConstraint] = []
    private var leftBottomExpandedConstraints: [NSLayoutConstraint] = []
    private var spaceBadgeLabels: [UILabel] = []

    private var row1Caps: [KeyCapView] = []
    private var row2Caps: [KeyCapView] = []
    private var row3Caps: [KeyCapView] = []
    private var pinyinRow1View = UIView()
    private var pinyinRow2View = UIView()
    private var pinyinRow3View = UIView()
    private var pinyinBackspaceBtn: UIButton!

    private let swipeSymbolEditor = SwipeSymbolEditorOverlayView()
    private let settingsOverlay = UIView()
    private let settingsStatusLabel = UILabel()
    private var fuzzySwitchControl: UISwitch?
    private var oneHandSegment: UISegmentedControl?
    private var undoTimeoutLabel: UILabel?
    private var undoTimeoutSlider: UISlider?
    private var cursorSpeedLabel: UILabel?
    private var hapticIntensityLabel: UILabel?
    private var hapticIntensitySlider: UISlider?

    // MARK: - 生命周期
    override func loadView() {
        let iv = ClickableInputView(frame: .zero, inputViewStyle: .keyboard)
        iv.allowsSelfSizing = true
        self.inputView = iv
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        view.isMultipleTouchEnabled = true
        keyboardContainer.isMultipleTouchEnabled = true
        let letterHitBg = UIColor(white: 0.0, alpha: 0.001)
        pinyinPanel.isMultipleTouchEnabled = true
        pinyinPanel.backgroundColor = letterHitBg
        pinyinRow1View.isMultipleTouchEnabled = true
        pinyinRow1View.backgroundColor = letterHitBg
        pinyinRow2View.isMultipleTouchEnabled = true
        pinyinRow2View.backgroundColor = letterHitBg
        pinyinRow3View.isMultipleTouchEnabled = true
        pinyinRow3View.backgroundColor = letterHitBg

        setupKeyboardHeight()
        view.backgroundColor = .clear
        setupRimeEngine()
        loadSystemCustomPhrases()
        setupTopBar()
        setupKeyboardPanels()
        setupOneHandRestoreButton()
        setupExpandedOverlay()
        setupClipboardOverlay()
        setupBigBangOverlay()
        setupSettingsOverlay()
        setupSwipeSymbolEditorOverlay()
        refreshSwipeUpHints()
        setupDeleteConfirmBar()
        refreshReturnKeyAppearance()
        refreshLanguageUI()
        refreshShiftAppearance()
        refreshTopBarState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        isTrackpadMode = false; trackpadFineMode = false
        clearAllActiveLetterTouchesWithoutCommit()
        lastSentMarkedPreedit = ""
        lastSentMarkedCaret = -1
        clearCommitUndoState(refreshBar: false)
        clearSelectionReplacement(refreshBar: false)

        softFeedback.prepare()
        rigidFeedback.prepare()
        mediumFeedback.prepare()
        selectionFeedback.prepare()
        if settings.keySoundMode != 0 { KeyboardSoundEngine.shared.prepareIfNeeded() }
        adaptToInputTraitsIfNeeded(force: false)
        checkPasteboardOnAppear()
        startPasteboardPolling()
        refreshReturnKeyAppearance()
        updateEnglishAutoCapIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopPasteboardPolling()
        backspaceTimer?.invalidate()
        backspaceTimer = nil
        clearCommitUndoState(refreshBar: false)
        isTrackpadMode = false; trackpadFineMode = false
        clearAllActiveLetterTouchesWithoutCommit()

        UserPhraseStore.shared.flushToDisk()
        NextWordPredictor.shared.flushToDisk()
        AdaptiveKeyBiasStore.shared.flushToDisk()
        TouchDiagnosticLogger.shared.flush()
        KeyboardSoundEngine.shared.stopEngine()
        rimeQueue.async { [weak self] in
            self?.rimeBridge.clearComposition()
        }
    }

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        GlyphRenderabilityFilter.shared.clearCache()
        CharToneLookup.shared.clearCache()
        candidateBar.clearCache()
        UserPhraseStore.shared.flushToDisk()
        NextWordPredictor.shared.flushToDisk()
        AdaptiveKeyBiasStore.shared.flushToDisk()
        TouchDiagnosticLogger.shared.flush()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateAdaptiveLayoutMetrics()
        layoutPinyinRowsEqually()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        let before = textDocumentProxy.documentContextBeforeInput
        let after = textDocumentProxy.documentContextAfterInput
        let isExternalEvent = (CACurrentMediaTime() - lastSelfEditTime) > 0.18

        // v17 外部焦点突变保护：非键盘自身触发的上下文跳变（如微信发送、切聊天框、点正文移光标）立即清态并失效旧草稿
        if isExternalEvent {
            if lastClearedText != nil {
                lastClearedText = nil
                undoClearBannerButton.isHidden = true
            }
            let bothEmpty = (before?.isEmpty ?? true) && (after?.isEmpty ?? true)
            let jumpedToOtherContext = (lastKnownBeforeContext != nil && before != lastKnownBeforeContext && !(before ?? "").hasSuffix(currentPreedit))
            if bothEmpty || jumpedToOtherContext {
                if !currentNextWordSuggestions.isEmpty {
                    currentNextWordSuggestions = []
                    postCommitEmojiSet.removeAll()
                }
                if !currentPreedit.isEmpty && !hasPendingRimeOps {
                    AdaptiveKeyBiasStore.shared.clearPending()
                    clearComposingUI()
                }
                checkPasteboardOnAppear()
                refreshTopBarState()
            }
        }
        lastKnownBeforeContext = before
        adaptToInputTraitsIfNeeded(force: false)
        updateSelectionHomophoneIfNeeded()
        refreshReturnKeyAppearance()
        updateEnglishAutoCapIfNeeded()
    }

    // MARK: - 渲染合并与同步保护代数锁
    private func nextGeneration() -> UInt64 {
        genLock.lock()
        latestGeneration &+= 1
        let gen = latestGeneration
        genLock.unlock()
        return gen
    }

    private func isLatestGeneration(_ gen: UInt64) -> Bool {
        genLock.lock()
        let latest = (gen == latestGeneration)
        genLock.unlock()
        return latest
    }

    private var hasPendingRimeOps: Bool {
        genLock.lock()
        let pending = (latestGeneration != appliedGeneration)
        genLock.unlock()
        return pending
    }

    // MARK: - 跨进程 IPC 差量去重 setMarkedText / 独立拼音条渲染（v17.3 支持关闭内嵌拼音防小程序残码）
    private func updateStandalonePreeditDisplay(_ text: String, caret: Int) {
        guard !settings.inlinePreeditEnabled else {
            standalonePreeditLabel.attributedText = nil
            standalonePreeditLabel.text = ""
            standalonePreeditDivider.isHidden = true
            return
        }
        if text.isEmpty {
            standalonePreeditLabel.attributedText = nil
            standalonePreeditLabel.text = ""
            standalonePreeditDivider.isHidden = true
            return
        }
        let utf16Len = text.utf16.count
        let safeLoc = max(0, min(caret, utf16Len))
        let nsStr = text as NSString
        let left = nsStr.substring(to: safeLoc)
        let right = nsStr.substring(from: safeLoc)
        let attr = NSMutableAttributedString(
            string: left,
            attributes: [.font: UIFont.systemFont(ofSize: 13.5, weight: .medium), .foregroundColor: UIColor.label]
        )
        attr.append(NSAttributedString(
            string: "│",
            attributes: [.font: UIFont.systemFont(ofSize: 13.5, weight: .semibold), .foregroundColor: UIColor.systemBlue]
        ))
        attr.append(NSAttributedString(
            string: right,
            attributes: [.font: UIFont.systemFont(ofSize: 13.5, weight: .medium), .foregroundColor: UIColor.label]
        ))
        standalonePreeditLabel.attributedText = attr
        standalonePreeditDivider.isHidden = false
    }

    private func syncMarkedTextToHost(_ text: String, caret: Int) {
        if !settings.inlinePreeditEnabled {
            updateStandalonePreeditDisplay(text, caret: caret)
            if !lastSentMarkedPreedit.isEmpty {
                lastSelfEditTime = CACurrentMediaTime()
                lastSentMarkedPreedit = ""
                lastSentMarkedCaret = -1
                textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            }
            return
        }
        updateStandalonePreeditDisplay("", caret: 0)
        if text == lastSentMarkedPreedit && caret == lastSentMarkedCaret { return }
        lastSelfEditTime = CACurrentMediaTime()
        lastSentMarkedPreedit = text
        lastSentMarkedCaret = caret
        if text.isEmpty {
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
        } else {
            let safeLoc = max(0, min(caret, text.utf16.count))
            textDocumentProxy.setMarkedText(text, selectedRange: NSRange(location: safeLoc, length: 0))
        }
    }

    // MARK: - 盘古之白（中英/数字混排自动加空格）与英文句首大写
    private func isCJK(_ ch: Character) -> Bool {
        guard let v = ch.unicodeScalars.first?.value else { return false }
        return (0x4E00...0x9FFF).contains(v)
    }

    private func isASCIIAlnum(_ ch: Character) -> Bool {
        guard let v = ch.unicodeScalars.first?.value else { return false }
        return (0x30...0x39).contains(v) || (0x41...0x5A).contains(v) || (0x61...0x7A).contains(v)
    }

    @discardableResult
    private func insertTextWithPangu(_ text: String) -> Int {
        guard !text.isEmpty else { return 0 }
        lastSelfEditTime = CACurrentMediaTime()
        let hadMarked = !lastSentMarkedPreedit.isEmpty
        let markedSnapshot = lastSentMarkedPreedit
        // 提前同步置空本地缓存，避免后续状态复位重复发送空 setMarkedText
        lastSentMarkedPreedit = ""
        lastSentMarkedCaret = 0

        var finalText = text
        if settings.panguSpacingEnabled && !isSecureField,
           let first = text.first,
           var before = textDocumentProxy.documentContextBeforeInput {
            if hadMarked && before.hasSuffix(markedSnapshot) {
                before = String(before.dropLast(markedSnapshot.count))
            }
            if let prev = before.last {
                // 白名单：处于网址/邮箱/小数/路径片段时不插入盘古空格
                let inSpecialToken = before.hasSuffix("://") || before.hasSuffix("@") || before.hasSuffix("/") || before.hasSuffix(".")
                if !inSpecialToken && ((isCJK(prev) && isASCIIAlnum(first)) || (isASCIIAlnum(prev) && isCJK(first))) {
                    finalText = " " + text
                }
            }
        }

        if hadMarked {
            // v17.2.1 微信小程序受控输入框专项修复：
            // 实测部分小程序 <input> 忽略空串 setMarkedText("") 且 insertText 不会覆盖已有 markedText，
            // 但非空 setMarkedText 可稳定原地替换前一次高亮拼音；因此先以非空定稿词覆盖 markedText，再 unmarkText 定稿
            textDocumentProxy.setMarkedText(finalText, selectedRange: NSRange(location: finalText.utf16.count, length: 0))
            textDocumentProxy.unmarkText()
        } else {
            textDocumentProxy.insertText(finalText)
        }
        return finalText.count
    }

    private func updateEnglishAutoCapIfNeeded() {
        guard isEnglishMode, !isSecureField, settings.autoCapEnglishEnabled, shiftState == .off else { return }
        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        if before.isEmpty || before.hasSuffix(". ") || before.hasSuffix("! ") || before.hasSuffix("? ") || before.hasSuffix("\n") {
            shiftState = .single
            refreshShiftAppearance()
            refreshLetterKeyCase()
        }
    }

    // MARK: - 系统输入框场景自动感知
    private func adaptToInputTraitsIfNeeded(force: Bool) {
        let secure = textDocumentProxy.isSecureTextEntry ?? false
        let kbType = textDocumentProxy.keyboardType ?? .default
        let key = "\(secure)_\(kbType.rawValue)"
        guard force || key != lastAppliedTraitsKey else { return }
        lastAppliedTraitsKey = key

        isSecureField = secure
        if secure {
            clearComposingUI()
            currentNextWordSuggestions = []
            pendingPasteBannerText = nil
            pendingPasteVerifiedCode = nil
            setEnglishMode(true, commitComposing: false)
            switchMode(to: .pinyin)
            return
        }

        switch kbType {
        case .numberPad, .decimalPad, .phonePad:
            switchMode(to: .numpad)
        case .numbersAndPunctuation:
            switchMode(to: .numbers)
        case .URL, .emailAddress, .asciiCapable, .twitter, .webSearch:
            setEnglishMode(true, commitComposing: false)
            switchMode(to: .pinyin)
        default:
            setEnglishMode(false, commitComposing: false)
            switchMode(to: .pinyin)
        }
    }

    private func loadSystemCustomPhrases() {
        requestSupplementaryLexicon { [weak self] lexicon in
            var dict: [String: [String]] = [:]
            for entry in lexicon.entries {
                let key = entry.userInput.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                let text = entry.documentText
                guard !key.isEmpty, !text.isEmpty, key != text.lowercased() else { continue }
                dict[key, default: []].append(text)
            }
            DispatchQueue.main.async { self?.systemLexiconMap = dict }
        }
    }

    // MARK: - 高度、横屏自适应与单手模式
    private func setupKeyboardHeight() {
        keyboardHeightConstraint = view.heightAnchor.constraint(equalToConstant: 272)
        keyboardHeightConstraint.priority = .required - 1
        keyboardHeightConstraint.isActive = true
    }

    private func updateAdaptiveLayoutMetrics() {
        let w = view.bounds.width
        guard w > 0 else { return }

        let isLandscape = w > 500
        let extraPreeditH: CGFloat = settings.inlinePreeditEnabled ? 0 : 22
        if abs(standalonePreeditHeightConstraint.constant - extraPreeditH) > 0.5 {
            standalonePreeditHeightConstraint.constant = extraPreeditH
        }
        standalonePreeditBar.isHidden = settings.inlinePreeditEnabled
            || isCandidatesExpanded
            || !settingsOverlay.isHidden
            || !swipeSymbolEditor.isHidden
            || !clipboardOverlay.isHidden
            || !bigBangOverlay.isHidden

        let targetHeight: CGFloat = (isLandscape ? 204 : 272) + extraPreeditH
        if abs(keyboardHeightConstraint.constant - targetHeight) > 0.5 {
            keyboardHeightConstraint.constant = targetHeight
        }

        let oneHand = (isLandscape || mode == .numpad) ? 0 : settings.oneHandedMode
        let margin = floor(w * 0.17)
        let targetLeading: CGFloat = (oneHand == 2) ? margin : 6.5
        let targetTrailing: CGFloat = (oneHand == 1) ? -margin : -6.5

        if abs(containerLeadingConstraint.constant - targetLeading) > 0.5 ||
           abs(containerTrailingConstraint.constant - targetTrailing) > 0.5 {
            containerLeadingConstraint.constant = targetLeading
            containerTrailingConstraint.constant = targetTrailing
        }

        oneHandRestoreButton.isHidden = (oneHand == 0)
            || isCandidatesExpanded
            || !settingsOverlay.isHidden
            || !swipeSymbolEditor.isHidden
            || !clipboardOverlay.isHidden
            || !bigBangOverlay.isHidden
        if oneHand == 1 {
            oneHandRestoreButton.frame = CGRect(x: w - margin + 4, y: topBar.frame.maxY + 46, width: max(36, margin - 8), height: 48)
        } else if oneHand == 2 {
            oneHandRestoreButton.frame = CGRect(x: 4, y: topBar.frame.maxY + 46, width: max(36, margin - 8), height: 48)
        }
    }

    private func setupOneHandRestoreButton() {
        let cfg = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        oneHandRestoreButton.setImage(UIImage(systemName: "arrow.left.and.right", withConfiguration: cfg), for: .normal)
        oneHandRestoreButton.tintColor = .secondaryLabel
        oneHandRestoreButton.backgroundColor = functionKeyBackgroundColor()
        oneHandRestoreButton.layer.cornerRadius = 10
        oneHandRestoreButton.layer.cornerCurve = .continuous
        oneHandRestoreButton.isHidden = true
        oneHandRestoreButton.addTarget(self, action: #selector(handleExitOneHandMode), for: .touchUpInside)
        view.addSubview(oneHandRestoreButton)
    }

    @objc private func handleExitOneHandMode() {
        triggerFeedback()
        settings.oneHandedMode = 0
        oneHandSegment?.selectedSegmentIndex = 0
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }


    private var rimeUserDir: String {
        let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first
            ?? NSTemporaryDirectory()
        let userDir = (docDir as NSString).appendingPathComponent("RimeUser")
        try? FileManager.default.createDirectory(atPath: userDir, withIntermediateDirectories: true, attributes: nil)
        return userDir
    }

    private func ensureRimeInstallationYaml(userDir: String) {
        let syncDir = (userDir as NSString).appendingPathComponent("sync")
        try? FileManager.default.createDirectory(atPath: syncDir, withIntermediateDirectories: true, attributes: nil)
        let installPath = (userDir as NSString).appendingPathComponent("installation.yaml")
        if !FileManager.default.fileExists(atPath: installPath) {
            let content = """
            distribution_code_name: MyRimeKeyboard
            distribution_name: MyRimeKeyboard
            distribution_version: "1.3"
            installation_id: "MyRimeKeyboard-iOS"
            sync_dir: "\(syncDir)"
            """
            try? content.write(toFile: installPath, atomically: true, encoding: .utf8)
        }
    }

    private func setupRimeEngine() {
        let sharedDir = Bundle.main.path(forResource: "SharedSupport", ofType: nil)
            ?? (Bundle.main.bundlePath + "/SharedSupport")
        let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first
            ?? NSTemporaryDirectory()
        let userDir = (docDir as NSString).appendingPathComponent("RimeUser")
        try? FileManager.default.createDirectory(atPath: userDir, withIntermediateDirectories: true, attributes: nil)
        ensureRimeInstallationYaml(userDir: userDir)

        let schemaId = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            self.rimeBridge.start(withSharedDataDir: sharedDir, userDataDir: userDir)
            let ok = self.rimeBridge.selectSchema(schemaId)
            if !ok && schemaId != "rime_frost" {
                _ = self.rimeBridge.selectSchema("rime_frost")
                DispatchQueue.main.async {
                    self.settings.fuzzyPinyinEnabled = false
                    self.fuzzySwitchControl?.isOn = false
                }
            }
        }
    }

    // MARK: - 顶部栏（独立拼音条 + 候选栏 + 快捷粘贴/验证码 + 动态左右换位剪贴板 + 大爆炸展开箭头）
    private func setupTopBar() {
        standalonePreeditBar.backgroundColor = .clear
        standalonePreeditBar.clipsToBounds = true
        standalonePreeditBar.isHidden = settings.inlinePreeditEnabled
        standalonePreeditBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(standalonePreeditBar)

        standalonePreeditLabel.font = .systemFont(ofSize: 13.5, weight: .medium)
        standalonePreeditLabel.textColor = .label
        standalonePreeditLabel.lineBreakMode = .byTruncatingHead
        standalonePreeditLabel.translatesAutoresizingMaskIntoConstraints = false
        standalonePreeditBar.addSubview(standalonePreeditLabel)

        standalonePreeditDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.25)
        standalonePreeditDivider.isHidden = true
        standalonePreeditDivider.translatesAutoresizingMaskIntoConstraints = false
        standalonePreeditBar.addSubview(standalonePreeditDivider)

        standalonePreeditHeightConstraint = standalonePreeditBar.heightAnchor.constraint(equalToConstant: settings.inlinePreeditEnabled ? 0 : 22)

        topBar.backgroundColor = .clear
        topBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(topBar)

        candidateBar.translatesAutoresizingMaskIntoConstraints = false
        candidateBar.onSelectCandidate = { [weak self] idx in self?.selectCandidate(at: idx) }
        candidateBar.onLongPressCandidate = { [weak self] idx in self?.handleLongPressCandidate(at: idx) }
        candidateBar.onToggleExpand = { [weak self] in self?.toggleExpandedCandidates() }
        topBar.addSubview(candidateBar)

        pasteBannerButton.translatesAutoresizingMaskIntoConstraints = false
        pasteBannerButton.backgroundColor = UIColor(white: 0.0, alpha: 0.001)
        pasteBannerButton.layer.cornerRadius = 10
        pasteBannerButton.layer.cornerCurve = .continuous
        pasteBannerButton.addTarget(self, action: #selector(handlePasteBannerTouchDown), for: .touchDown)
        pasteBannerButton.addTarget(self, action: #selector(handlePasteBannerTouchCancel), for: [.touchUpOutside, .touchCancel, .touchDragExit])
        pasteBannerButton.addTarget(self, action: #selector(handlePasteBannerTap), for: .touchUpInside)
        pasteBannerButton.isHidden = true
        topBar.addSubview(pasteBannerButton)

        pasteLeftDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.32)
        pasteLeftDivider.isUserInteractionEnabled = false
        pasteLeftDivider.isHidden = true
        pasteLeftDivider.translatesAutoresizingMaskIntoConstraints = false
        topBar.addSubview(pasteLeftDivider)

        pasteRightDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.32)
        pasteRightDivider.isUserInteractionEnabled = false
        pasteRightDivider.isHidden = true
        pasteRightDivider.translatesAutoresizingMaskIntoConstraints = false
        topBar.addSubview(pasteRightDivider)

        pastePreviewLabel.font = .systemFont(ofSize: 15.5, weight: .medium)
        pastePreviewLabel.textColor = .label
        pastePreviewLabel.textAlignment = .center
        pastePreviewLabel.lineBreakMode = .byTruncatingTail

        pasteSubLabel.text = "轻点粘贴"
        pasteSubLabel.font = .systemFont(ofSize: 11)
        pasteSubLabel.textColor = .secondaryLabel
        pasteSubLabel.textAlignment = .center

        let pasteVStack = UIStackView(arrangedSubviews: [pastePreviewLabel, pasteSubLabel])
        pasteVStack.axis = .vertical
        pasteVStack.spacing = 1
        pasteVStack.alignment = .center
        pasteVStack.isUserInteractionEnabled = false
        pasteVStack.translatesAutoresizingMaskIntoConstraints = false
        pasteBannerButton.addSubview(pasteVStack)

        // 剪贴板入口（无快捷粘贴时在最右，有快捷粘贴时自动切换至最左）
        let clipCfg = UIImage.SymbolConfiguration(pointSize: 17, weight: .regular)
        clipboardEntryButton.setImage(UIImage(systemName: "doc.on.clipboard", withConfiguration: clipCfg), for: .normal)
        clipboardEntryButton.tintColor = UIColor.secondaryLabel.withAlphaComponent(0.65)
        clipboardEntryButton.translatesAutoresizingMaskIntoConstraints = false
        clipboardEntryButton.addTarget(self, action: #selector(handleOpenClipboard), for: .touchUpInside)
        topBar.addSubview(clipboardEntryButton)

        // 快捷粘贴右侧展开箭头（与候选栏一致的 chevron.down，点击进入文字大爆炸）
        let arrowCfg = UIImage.SymbolConfiguration(pointSize: 17, weight: .medium)
        pasteBigBangButton.setImage(UIImage(systemName: "chevron.down", withConfiguration: arrowCfg), for: .normal)
        pasteBigBangButton.tintColor = .label
        pasteBigBangButton.translatesAutoresizingMaskIntoConstraints = false
        pasteBigBangButton.isHidden = true
            pasteLeftDivider.isHidden = true
            pasteRightDivider.isHidden = true
        pasteBigBangButton.addTarget(self, action: #selector(handleOpenBigBang), for: .touchUpInside)
        topBar.addSubview(pasteBigBangButton)

        // 清空后顶部一键撤销恢复横幅
        undoClearBannerButton.setTitle("已清空全文 · 轻点撤销恢复", for: .normal)
        undoClearBannerButton.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        undoClearBannerButton.setTitleColor(.systemBlue, for: .normal)
        undoClearBannerButton.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1.0, alpha: 0.14) : UIColor(white: 1.0, alpha: 0.92) }
        undoClearBannerButton.layer.cornerRadius = 11
        undoClearBannerButton.layer.cornerCurve = .continuous
        undoClearBannerButton.isHidden = true
        undoClearBannerButton.translatesAutoresizingMaskIntoConstraints = false
        undoClearBannerButton.addTarget(self, action: #selector(handleUndoClearTap), for: .touchUpInside)
        topBar.addSubview(undoClearBannerButton)

        // v17.1 上屏后顶部右侧短暂出现的撤回拼音胶囊（不遮挡最左首位联想词，支持紧凑/标准双尺寸切换）
        undoCommitBannerButton.titleLabel?.font = .systemFont(ofSize: 13.5, weight: .medium)
        undoCommitBannerButton.setTitleColor(.systemBlue, for: .normal)
        undoCommitBannerButton.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 1.0, alpha: 0.16) : UIColor(white: 1.0, alpha: 0.94) }
        undoCommitBannerButton.layer.cornerRadius = 11
        undoCommitBannerButton.layer.cornerCurve = .continuous
        undoCommitBannerButton.layer.shadowColor = UIColor.black.cgColor
        undoCommitBannerButton.layer.shadowOpacity = 0.06
        undoCommitBannerButton.layer.shadowOffset = CGSize(width: 0, height: 0.5)
        undoCommitBannerButton.layer.shadowRadius = 1.2
        undoCommitBannerButton.isHidden = true
        undoCommitBannerButton.translatesAutoresizingMaskIntoConstraints = false
        undoCommitBannerButton.addTarget(self, action: #selector(handleUndoCommitAction), for: .touchUpInside)
        topBar.addSubview(undoCommitBannerButton)

        undoCommitDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.32)
        undoCommitDivider.isUserInteractionEnabled = false
        undoCommitDivider.isHidden = true
        undoCommitDivider.translatesAutoresizingMaskIntoConstraints = false
        topBar.addSubview(undoCommitDivider)

        // 九宫格数字键盘专属顶栏
        numpadTopBar.isHidden = true
        numpadTopBar.translatesAutoresizingMaskIntoConstraints = false
        let backPinyinBtn = UIButton(type: .system)
        backPinyinBtn.setTitle("返回拼音", for: .normal)
        backPinyinBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        backPinyinBtn.addTarget(self, action: #selector(switchToPinyin), for: .touchUpInside)
        backPinyinBtn.translatesAutoresizingMaskIntoConstraints = false

        let numTitleLbl = UILabel()
        numTitleLbl.text = "数字键盘"
        numTitleLbl.font = .systemFont(ofSize: 14, weight: .regular)
        numTitleLbl.textColor = .secondaryLabel
        numTitleLbl.translatesAutoresizingMaskIntoConstraints = false

        let numDoneBtn = UIButton(type: .system)
        numDoneBtn.setTitle("完成", for: .normal)
        numDoneBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        numDoneBtn.addTarget(self, action: #selector(handleReturnTap), for: .touchUpInside)
        numDoneBtn.translatesAutoresizingMaskIntoConstraints = false

        numpadTopBar.addSubview(backPinyinBtn)
        numpadTopBar.addSubview(numTitleLbl)
        numpadTopBar.addSubview(numDoneBtn)
        topBar.addSubview(numpadTopBar)

        clipboardLeadingConstraint = clipboardEntryButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor)
        clipboardTrailingConstraint = clipboardEntryButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor)
        clipboardTrailingConstraint.isActive = true
        candidateBarLeadingConstraint = candidateBar.leadingAnchor.constraint(equalTo: topBar.leadingAnchor)
        candidateBarTrailingConstraint = candidateBar.trailingAnchor.constraint(equalTo: topBar.trailingAnchor)
        undoCommitBannerWidthConstraint = undoCommitBannerButton.widthAnchor.constraint(equalToConstant: settings.undoCommitPillCompact ? 58 : 92)
        applyUndoCommitPillStyle()

        NSLayoutConstraint.activate([
            standalonePreeditBar.topAnchor.constraint(equalTo: view.topAnchor),
            standalonePreeditBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            standalonePreeditBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            standalonePreeditHeightConstraint,

            standalonePreeditLabel.leadingAnchor.constraint(equalTo: standalonePreeditBar.leadingAnchor, constant: 12),
            standalonePreeditLabel.trailingAnchor.constraint(equalTo: standalonePreeditBar.trailingAnchor, constant: -12),
            standalonePreeditLabel.centerYAnchor.constraint(equalTo: standalonePreeditBar.centerYAnchor),

            standalonePreeditDivider.leadingAnchor.constraint(equalTo: standalonePreeditBar.leadingAnchor, constant: 10),
            standalonePreeditDivider.trailingAnchor.constraint(equalTo: standalonePreeditBar.trailingAnchor, constant: -10),
            standalonePreeditDivider.bottomAnchor.constraint(equalTo: standalonePreeditBar.bottomAnchor),
            standalonePreeditDivider.heightAnchor.constraint(equalToConstant: 0.5),

            topBar.topAnchor.constraint(equalTo: standalonePreeditBar.bottomAnchor),
            topBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            topBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            topBar.heightAnchor.constraint(equalToConstant: 44),

            candidateBar.topAnchor.constraint(equalTo: topBar.topAnchor),
            candidateBar.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            candidateBarLeadingConstraint,
            candidateBarTrailingConstraint,

            pasteBannerButton.topAnchor.constraint(equalTo: topBar.topAnchor),
            pasteBannerButton.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            pasteBannerButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 52),
            pasteBannerButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -52),

            pasteLeftDivider.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 52),
            pasteLeftDivider.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            pasteLeftDivider.widthAnchor.constraint(equalToConstant: 0.5),
            pasteLeftDivider.heightAnchor.constraint(equalToConstant: 22),

            pasteRightDivider.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -52),
            pasteRightDivider.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            pasteRightDivider.widthAnchor.constraint(equalToConstant: 0.5),
            pasteRightDivider.heightAnchor.constraint(equalToConstant: 22),

            pasteVStack.centerXAnchor.constraint(equalTo: pasteBannerButton.centerXAnchor),
            pasteVStack.centerYAnchor.constraint(equalTo: pasteBannerButton.centerYAnchor),
            pasteVStack.leadingAnchor.constraint(greaterThanOrEqualTo: pasteBannerButton.leadingAnchor, constant: 4),
            pasteVStack.trailingAnchor.constraint(lessThanOrEqualTo: pasteBannerButton.trailingAnchor, constant: -4),

            clipboardEntryButton.topAnchor.constraint(equalTo: topBar.topAnchor),
            clipboardEntryButton.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            clipboardEntryButton.widthAnchor.constraint(equalToConstant: 52),

            pasteBigBangButton.topAnchor.constraint(equalTo: topBar.topAnchor),
            pasteBigBangButton.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            pasteBigBangButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor),
            pasteBigBangButton.widthAnchor.constraint(equalToConstant: 52),

            undoClearBannerButton.centerXAnchor.constraint(equalTo: topBar.centerXAnchor),
            undoClearBannerButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            undoClearBannerButton.heightAnchor.constraint(equalToConstant: 32),
            undoClearBannerButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 200),

            undoCommitBannerButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -8),
            undoCommitBannerButton.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            undoCommitBannerButton.heightAnchor.constraint(equalToConstant: 32),
            undoCommitBannerWidthConstraint,

            undoCommitDivider.trailingAnchor.constraint(equalTo: undoCommitBannerButton.leadingAnchor, constant: -5),
            undoCommitDivider.centerYAnchor.constraint(equalTo: topBar.centerYAnchor),
            undoCommitDivider.widthAnchor.constraint(equalToConstant: 0.5),
            undoCommitDivider.heightAnchor.constraint(equalToConstant: 20),


            numpadTopBar.topAnchor.constraint(equalTo: topBar.topAnchor),
            numpadTopBar.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            numpadTopBar.leadingAnchor.constraint(equalTo: topBar.leadingAnchor),
            numpadTopBar.trailingAnchor.constraint(equalTo: topBar.trailingAnchor),

            backPinyinBtn.leadingAnchor.constraint(equalTo: numpadTopBar.leadingAnchor, constant: 16),
            backPinyinBtn.centerYAnchor.constraint(equalTo: numpadTopBar.centerYAnchor),
            numTitleLbl.centerXAnchor.constraint(equalTo: numpadTopBar.centerXAnchor),
            numTitleLbl.centerYAnchor.constraint(equalTo: numpadTopBar.centerYAnchor),
            numDoneBtn.trailingAnchor.constraint(equalTo: numpadTopBar.trailingAnchor, constant: -16),
            numDoneBtn.centerYAnchor.constraint(equalTo: numpadTopBar.centerYAnchor)
        ])
    }

    @objc private func handleUndoClearTap() {
        restoreClearedText()
    }

    private func applyUndoCommitPillStyle() {
        let compact = settings.undoCommitPillCompact
        undoCommitBannerButton.setTitle(compact ? "↩ 撤回" : "↩ 撤回拼音", for: .normal)
        undoCommitBannerWidthConstraint?.constant = compact ? 58 : 92
    }

    // MARK: - 长按候选词删除确认条（同时支持删除自造词与 Rime 用户词典词条）
    private func setupDeleteConfirmBar() {
        deleteConfirmBar.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.16, alpha: 0.98) : UIColor(white: 0.97, alpha: 0.98) }
        deleteConfirmBar.isHidden = true
        deleteConfirmBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(deleteConfirmBar)

        deleteConfirmLabel.font = .systemFont(ofSize: 15, weight: .medium)
        deleteConfirmLabel.textColor = .label
        deleteConfirmLabel.lineBreakMode = .byTruncatingTail
        deleteConfirmLabel.translatesAutoresizingMaskIntoConstraints = false

        let cancelBtn = UIButton(type: .system)
        cancelBtn.setTitle("取消", for: .normal)
        cancelBtn.titleLabel?.font = .systemFont(ofSize: 15)
        cancelBtn.addTarget(self, action: #selector(handleCancelDeletePhrase), for: .touchUpInside)
        cancelBtn.translatesAutoresizingMaskIntoConstraints = false

        let confirmBtn = UIButton(type: .system)
        confirmBtn.setTitle("删除词条", for: .normal)
        confirmBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        confirmBtn.setTitleColor(.systemRed, for: .normal)
        confirmBtn.addTarget(self, action: #selector(handleConfirmDeletePhrase), for: .touchUpInside)
        confirmBtn.translatesAutoresizingMaskIntoConstraints = false

        deleteConfirmBar.addSubview(deleteConfirmLabel)
        deleteConfirmBar.addSubview(cancelBtn)
        deleteConfirmBar.addSubview(confirmBtn)

        NSLayoutConstraint.activate([
            deleteConfirmBar.topAnchor.constraint(equalTo: topBar.topAnchor),
            deleteConfirmBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            deleteConfirmBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            deleteConfirmBar.heightAnchor.constraint(equalToConstant: 44),
            deleteConfirmLabel.leadingAnchor.constraint(equalTo: deleteConfirmBar.leadingAnchor, constant: 16),
            deleteConfirmLabel.trailingAnchor.constraint(lessThanOrEqualTo: cancelBtn.leadingAnchor, constant: -10),
            deleteConfirmLabel.centerYAnchor.constraint(equalTo: deleteConfirmBar.centerYAnchor),
            confirmBtn.trailingAnchor.constraint(equalTo: deleteConfirmBar.trailingAnchor, constant: -14),
            confirmBtn.centerYAnchor.constraint(equalTo: deleteConfirmBar.centerYAnchor),
            cancelBtn.trailingAnchor.constraint(equalTo: confirmBtn.leadingAnchor, constant: -16),
            cancelBtn.centerYAnchor.constraint(equalTo: deleteConfirmBar.centerYAnchor)
        ])
    }

    private func handleLongPressCandidate(at index: Int) {
        guard !currentPreedit.isEmpty, index >= 0 && index < displayEntries.count else { return }
        let entry = displayEntries[index]
        if case .frontInjected(_, _, let isEmojiOrShortcut) = entry.origin, isEmojiOrShortcut { return }
        let word = entry.text

        if settings.hapticLevel > 0 {
            mediumFeedback.impactOccurred()
            mediumFeedback.prepare()
        }
        pendingDeleteWord = word
        deleteConfirmLabel.text = "删除词条「\(word)」？"
        deleteConfirmBar.isHidden = false
        view.bringSubviewToFront(deleteConfirmBar)
    }

    @objc private func handleCancelDeletePhrase() {
        pendingDeleteWord = nil
        deleteConfirmBar.isHidden = true
    }

    @objc private func handleConfirmDeletePhrase() {
        guard let word = pendingDeleteWord else { return }
        let rawKey = (currentRawInput.isEmpty ? (activeCompositionRaw.isEmpty ? currentPreedit : activeCompositionRaw) : currentRawInput)
        pendingDeleteWord = nil
        deleteConfirmBar.isHidden = true
        triggerFeedback(.delete)

        // 仅清理自造词并写入本地黑名单，不调用 librime delete_candidate，避免破坏原有词频记忆或触发候选词重排
        // 剩余候选词（第 3、第 4...）将严格保持原排序自动顺位前移
        UserPhraseStore.shared.remove(pinyin: rawKey, word: word)
        BlockedPhraseStore.shared.block(pinyin: rawKey, word: word)
        if !activeCompositionRaw.isEmpty && activeCompositionRaw != rawKey {
            BlockedPhraseStore.shared.block(pinyin: activeCompositionRaw, word: word)
        }

        rebuildDisplayCandidates()
        refreshTopBarState()
        if isCandidatesExpanded {
            expandedCandidateView.update(candidates: displayCandidates, activeSyllable: currentSingleSyllableForExpanded(), resetFilter: false)
        }
    }

    // MARK: - 展开态候选词网格 & 剪贴板 & 文字大爆炸覆盖层
    private func setupExpandedOverlay() {
        expandedCandidateView.isHidden = true
        expandedCandidateView.translatesAutoresizingMaskIntoConstraints = false
        expandedCandidateView.onSelectCandidate = { [weak self] idx in self?.selectCandidate(at: idx) }
        expandedCandidateView.onLongPressCandidate = { [weak self] idx in self?.handleLongPressCandidate(at: idx) }
        expandedCandidateView.onCollapse = { [weak self] in self?.toggleExpandedCandidates() }
        expandedCandidateView.onBackspace = { [weak self] in self?.triggerFeedback(.delete); self?.performBackspace() }
        expandedCandidateView.onNeedMoreCandidates = { [weak self] in self?.loadMoreExpandedCandidatesIfNeeded() }
        view.addSubview(expandedCandidateView)

        NSLayoutConstraint.activate([
            expandedCandidateView.topAnchor.constraint(equalTo: view.topAnchor),
            expandedCandidateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            expandedCandidateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            expandedCandidateView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupClipboardOverlay() {
        clipboardOverlay.isHidden = true
        clipboardOverlay.translatesAutoresizingMaskIntoConstraints = false
        clipboardOverlay.onSelectText = { [weak self] text in
            guard let self = self else { return }
            self.triggerFeedback()
            if text == self.pendingPasteBannerText {
                self.dismissPasteBannerIfNeeded()
            }
            self.textDocumentProxy.insertText(text)
            self.clipboardOverlay.isHidden = true
            self.updateAdaptiveLayoutMetrics()
        }
        clipboardOverlay.onClose = { [weak self] in
            self?.clipboardOverlay.isHidden = true
            self?.updateAdaptiveLayoutMetrics()
        }
        view.addSubview(clipboardOverlay)

        NSLayoutConstraint.activate([
            clipboardOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            clipboardOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            clipboardOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            clipboardOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func setBigBangVisible(_ visible: Bool) {
        bigBangOverlay.isHidden = !visible
        topBar.isHidden = visible || isCandidatesExpanded
        keyboardContainer.isHidden = visible || isCandidatesExpanded
        if visible {
            view.bringSubviewToFront(bigBangOverlay)
        }
        updateAdaptiveLayoutMetrics()
        if !visible {
            refreshTopBarState()
        }
    }

    private func setupBigBangOverlay() {
        bigBangOverlay.isHidden = true
        bigBangOverlay.translatesAutoresizingMaskIntoConstraints = false
        bigBangOverlay.onCopySelected = { [weak self] selectedText in
            guard let self = self else { return }
            self.triggerFeedback()
            if self.hasFullAccess {
                UIPasteboard.general.string = selectedText
                let newCount = UIPasteboard.general.changeCount
                ClipboardStore.shared.add(selectedText)
                self.pendingPasteBannerText = selectedText
                self.pendingPasteVerifiedCode = VerificationCodeDetector.extractCode(from: selectedText)
                self.pendingPasteboardChangeCount = newCount
                self.settings.lastSeenPasteboardChangeCount = newCount
                self.settings.lastSeenPasteboardTimestamp = Date().timeIntervalSince1970
            }
            self.setBigBangVisible(false)
        }
        bigBangOverlay.onInsertSelected = { [weak self] selectedText in
            guard let self = self else { return }
            self.triggerFeedback()
            self.textDocumentProxy.insertText(selectedText)
            self.dismissPasteBannerIfNeeded()
            self.setBigBangVisible(false)
        }
        bigBangOverlay.onSelectionTick = { [weak self] in
            guard let self = self, self.settings.hapticLevel > 0 else { return }
            self.selectionFeedback.selectionChanged()
            self.selectionFeedback.prepare()
        }
        bigBangOverlay.onClose = { [weak self] in
            self?.setBigBangVisible(false)
        }
        view.addSubview(bigBangOverlay)

        NSLayoutConstraint.activate([
            bigBangOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            bigBangOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bigBangOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bigBangOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    @objc private func handleOpenClipboard() {
        triggerFeedback()
        checkPasteboardOnAppear()
        clipboardOverlay.reload()
        clipboardOverlay.isHidden = false
        view.bringSubviewToFront(clipboardOverlay)
        updateAdaptiveLayoutMetrics()
    }

    @objc private func handleOpenBigBang() {
        guard let text = pendingPasteBannerText, !text.isEmpty else { return }
        triggerFeedback()
        bigBangOverlay.load(text: text)
        setBigBangVisible(true)
    }

    private func toggleExpandedCandidates() {
        flushAllActiveLetterTouches(reason: "expand_rollover")
        triggerFeedback()
        setExpandedCandidates(!isCandidatesExpanded)
    }

    private func currentSingleSyllableForExpanded() -> String? {
        let toks = PinyinTouchCorrector.preeditTokens(currentPreedit)
        if toks.count == 1 && toks[0].count >= 1 && toks[0].count <= 6 {
            return toks[0]
        }
        return nil
    }

    private func setExpandedCandidates(_ expanded: Bool) {
        isCandidatesExpanded = expanded
        candidateBar.setExpanded(expanded)
        topBar.isHidden = expanded
        expandedCandidateView.isHidden = !expanded
        keyboardContainer.isHidden = expanded
        deleteConfirmBar.isHidden = true
        updateAdaptiveLayoutMetrics()

        if expanded {
            if currentPreedit.isEmpty && !selectionReplacementCandidates.isEmpty {
                expandedCandidateView.update(candidates: selectionReplacementCandidates, activeSyllable: nil, resetFilter: true)
                return
            }
            expandedFetchLimit = 48
            isFetchingMoreExpanded = false
            let gen = nextGeneration()
            let initialLimit = expandedFetchLimit
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                let snap = self.rimeBridge.fetchSnapshot(initialLimit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen), self.isCandidatesExpanded else { return }
                    self.appliedGeneration = gen
                    self.currentPreedit = snap.preeditText
                    self.currentRawInput = snap.rawInput
                    self.currentRimeCandidates = snap.candidates
                    self.rebuildDisplayCandidates()
                    self.expandedCandidateView.update(candidates: self.displayCandidates, activeSyllable: self.currentSingleSyllableForExpanded(), resetFilter: true)
                }
            }
        } else {
            expandedFetchLimit = 48
            isFetchingMoreExpanded = false
            refreshTopBarState()
        }
    }


    private func loadMoreExpandedCandidatesIfNeeded() {
        guard isCandidatesExpanded, !isFetchingMoreExpanded, expandedFetchLimit < 180 else { return }
        guard currentRimeCandidates.count >= max(1, expandedFetchLimit - 4) else { return }
        isFetchingMoreExpanded = true
        let nextLimit = min(180, expandedFetchLimit + 72)
        let gen = nextGeneration()
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            let snap = self.rimeBridge.fetchSnapshot(nextLimit)
            DispatchQueue.main.async {
                self.isFetchingMoreExpanded = false
                guard self.isLatestGeneration(gen), self.isCandidatesExpanded else { return }
                self.appliedGeneration = gen
                self.expandedFetchLimit = nextLimit
                if snap.candidates.count > self.currentRimeCandidates.count {
                    self.currentRimeCandidates = snap.candidates
                    self.rebuildDisplayCandidates()
                    self.expandedCandidateView.update(candidates: self.displayCandidates, activeSyllable: self.currentSingleSyllableForExpanded(), resetFilter: false, preserveOffset: true)
                }
            }
        }
    }

    // MARK: - 四套键盘面板
    private func setupKeyboardPanels() {
        keyboardContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keyboardContainer)

        containerLeadingConstraint = keyboardContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 6.5)
        containerTrailingConstraint = keyboardContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -6.5)

        NSLayoutConstraint.activate([
            keyboardContainer.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 7),
            containerLeadingConstraint,
            containerTrailingConstraint,
            keyboardContainer.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -8)
        ])

        for panel in [pinyinPanel, numberPanel, symbolPanel, numpadPanel] {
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
        buildNumpadPanel()
        switchMode(to: .pinyin)
    }

    private func buildPinyinPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 11
        vStack.distribution = .fillEqually
        vStack.isMultipleTouchEnabled = true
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

        shiftKeyButton = makeFunctionButton(title: nil, symbolName: "shift", action: #selector(handleShiftTap)); shiftKeyButton.accessibilityIdentifier = "shift"
        pinyinBackspaceBtn = makeBackspaceButton()
        pinyinRow3View.addSubview(shiftKeyButton)
        pinyinRow3View.addSubview(pinyinBackspaceBtn)

        let row4 = makeBottomRow(leftTitle: "123", leftAction: #selector(switchToNumbers), showCustomBadge: true, enableSettingsLongPress: true)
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
        pinyinPanel.layoutIfNeeded()
        let totalW = pinyinRow1View.bounds.width, h1 = pinyinRow1View.bounds.height
        guard totalW > 0, h1 > 0 else { return }

        let gap: CGFloat = 6, keyW = (totalW - gap * 9) / 10.0
        for (i, cap) in row1Caps.enumerated() { cap.frame = CGRect(x: CGFloat(i) * (keyW + gap), y: 0, width: keyW, height: h1) }

        let h2 = pinyinRow2View.bounds.height, row2StartX = (totalW - (9 * keyW + 8 * gap)) * 0.5
        for (i, cap) in row2Caps.enumerated() { cap.frame = CGRect(x: row2StartX + CGFloat(i) * (keyW + gap), y: 0, width: keyW, height: h2) }

        let h3 = pinyinRow3View.bounds.height, row3StartX = (totalW - (7 * keyW + 6 * gap)) * 0.5
        for (i, cap) in row3Caps.enumerated() { cap.frame = CGRect(x: row3StartX + CGFloat(i) * (keyW + gap), y: 0, width: keyW, height: h3) }

        let sideBtnW = max(36, row3StartX - 14)
        shiftKeyButton.frame = CGRect(x: 0, y: 0, width: sideBtnW, height: h3)
        pinyinBackspaceBtn.frame = CGRect(x: totalW - sideBtnW, y: 0, width: sideBtnW, height: h3)
        rebuildCachedLetterFrames()
    }

    private func rebuildCachedLetterFrames() {
        var frames: [String: CGRect] = [:]
        frames.reserveCapacity(letterKeyViews.count)
        var unionRect = CGRect.null
        for (letter, cap) in letterKeyViews {
            let rect = cap.convert(cap.bounds, to: pinyinPanel)
            frames[letter] = rect
            unionRect = unionRect.union(rect)
        }
        cachedLetterFrames = frames
        cachedLetterUnionRect = CGRect(x: unionRect.minX - 18, y: unionRect.minY - 12, width: unionRect.width + 36, height: unionRect.height + 26)
    }

    private func buildNumpadPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 7
        vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        numpadPanel.addSubview(vStack)

        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: numpadPanel.topAnchor),
            vStack.bottomAnchor.constraint(equalTo: numpadPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: numpadPanel.leadingAnchor, constant: 2),
            vStack.trailingAnchor.constraint(equalTo: numpadPanel.trailingAnchor, constant: -2)
        ])

        let rows: [[(title: String, sub: String?, isBackspace: Bool)]] = [
            [("1", nil, false), ("2", "ABC", false), ("3", "DEF", false)],
            [("4", "GHI", false), ("5", "JKL", false), ("6", "MNO", false)],
            [("7", "PQRS", false), ("8", "TUV", false), ("9", "WXYZ", false)],
            [(".", nil, false), ("0", nil, false), ("", nil, true)]
        ]

        let keyBg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white }
        for rowData in rows {
            let hStack = UIStackView()
            hStack.axis = .horizontal
            hStack.spacing = 7
            hStack.distribution = .fillEqually
            for item in rowData {
                if item.isBackspace {
                    hStack.addArrangedSubview(makeBackspaceButton())
                } else {
                    let btn = UIButton(type: .system)
                    btn.backgroundColor = (item.title == ".") ? functionKeyBackgroundColor() : keyBg
                    btn.layer.cornerRadius = 8.5
                    btn.layer.cornerCurve = .continuous
                    btn.layer.shadowColor = UIColor.black.cgColor
                    btn.layer.shadowOpacity = 0.14
                    btn.layer.shadowOffset = CGSize(width: 0, height: 1)
                    btn.layer.shadowRadius = 0.8
                    btn.setTitle(item.title, for: .normal)
                    btn.setTitleColor(.label, for: .normal)
                    btn.titleLabel?.font = .systemFont(ofSize: 25, weight: .regular)
                    if let sub = item.sub {
                        btn.titleEdgeInsets = UIEdgeInsets(top: -10, left: 0, bottom: 0, right: 0)
                        let subLbl = UILabel()
                        subLbl.text = sub
                        subLbl.font = .systemFont(ofSize: 10, weight: .semibold)
                        subLbl.textColor = .secondaryLabel
                        subLbl.isUserInteractionEnabled = false
                        subLbl.translatesAutoresizingMaskIntoConstraints = false
                        btn.addSubview(subLbl)
                        NSLayoutConstraint.activate([
                            subLbl.centerXAnchor.constraint(equalTo: btn.centerXAnchor),
                            subLbl.bottomAnchor.constraint(equalTo: btn.bottomAnchor, constant: -4)
                        ])
                    }
                    btn.addTarget(self, action: #selector(handleNumpadKeyDown(_:)), for: .touchDown)
                    hStack.addArrangedSubview(btn)
                }
            }
            vStack.addArrangedSubview(hStack)
        }
    }

    @objc private func handleNumpadKeyDown(_ sender: UIButton) {
        guard let ch = sender.title(for: .normal), !ch.isEmpty else { return }
        insertDirectSymbol(ch, autoReturnToPinyin: false, triggerSound: true)
    }

    private func buildNumberPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical; vStack.spacing = 11; vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        numberPanel.addSubview(vStack)
        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: numberPanel.topAnchor), vStack.bottomAnchor.constraint(equalTo: numberPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: numberPanel.leadingAnchor), vStack.trailingAnchor.constraint(equalTo: numberPanel.trailingAnchor)
        ])

        vStack.addArrangedSubview(makeSymbolRow(["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"], fontSize: 23, weight: .regular))
        vStack.addArrangedSubview(makeSymbolRow(["-", "/", ":", ";", "（", "）", "¥", "@", "“", "”"], fontSize: 22.5, weight: .regular))

        let row3 = UIStackView()
        row3.axis = .horizontal; row3.spacing = 10
        let moreBtn = makeFunctionButton(title: "#+=", symbolName: nil, action: #selector(switchToSymbols)); moreBtn.accessibilityIdentifier = "123"
        let midRow = makeSymbolRow(["。", "，", "、", "？", "！", "."], fontSize: 22.5, weight: .regular)
        let backBtn = makeBackspaceButton()
        row3.addArrangedSubview(moreBtn); row3.addArrangedSubview(midRow); row3.addArrangedSubview(backBtn)
        moreBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.135).isActive = true
        backBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.135).isActive = true
        vStack.addArrangedSubview(row3)
        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showCustomBadge: true, enableSettingsLongPress: false))
    }

    private func buildSymbolPanel() {
        let vStack = UIStackView()
        vStack.axis = .vertical; vStack.spacing = 11; vStack.distribution = .fillEqually
        vStack.translatesAutoresizingMaskIntoConstraints = false
        symbolPanel.addSubview(vStack)
        NSLayoutConstraint.activate([
            vStack.topAnchor.constraint(equalTo: symbolPanel.topAnchor), vStack.bottomAnchor.constraint(equalTo: symbolPanel.bottomAnchor),
            vStack.leadingAnchor.constraint(equalTo: symbolPanel.leadingAnchor), vStack.trailingAnchor.constraint(equalTo: symbolPanel.trailingAnchor)
        ])

        vStack.addArrangedSubview(makeSymbolRow(["【", "】", "{", "}", "#", "%", "^", "*", "+", "="], fontSize: 22.5, weight: .regular))
        vStack.addArrangedSubview(makeSymbolRow(["_", "—", "\\", "|", "~", "《", "》", "$", "&", "·"], fontSize: 22.5, weight: .regular))

        let row3 = UIStackView()
        row3.axis = .horizontal; row3.spacing = 10
        let numBtn = makeFunctionButton(title: "123", symbolName: nil, action: #selector(switchToNumbers)); numBtn.accessibilityIdentifier = "123"
        // 对齐 iOS 原生中文符号面板第 3 行键序：… , ^_^ ? ! '
        let midRow = makeSymbolRow(["…", ",", "^_^", "?", "!", "'"], fontSize: 21.5, weight: .regular)
        let backBtn = makeBackspaceButton()
        row3.addArrangedSubview(numBtn); row3.addArrangedSubview(midRow); row3.addArrangedSubview(backBtn)
        numBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.135).isActive = true
        backBtn.widthAnchor.constraint(equalTo: row3.widthAnchor, multiplier: 0.135).isActive = true
        vStack.addArrangedSubview(row3)
        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showCustomBadge: true, enableSettingsLongPress: false))
    }

    private func makeSymbolRow(_ symbols: [String], fontSize: CGFloat, weight: UIFont.Weight) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal; stack.spacing = 6; stack.distribution = .fillEqually
        let bg = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white }
        for sym in symbols {
            let btn = TolerantFunctionButton(type: .system)
            btn.setTitle(sym, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: sym == "^_^" ? 17.5 : fontSize, weight: weight)
            btn.setTitleColor(.label, for: .normal)
            btn.backgroundColor = bg
            btn.layer.cornerRadius = 8.5; btn.layer.cornerCurve = .continuous
            btn.layer.shadowColor = UIColor.black.cgColor
            btn.applyDarkBorder()
            btn.addTarget(self, action: #selector(handleSymbolTouchDown), for: .touchDown)
            btn.addTarget(self, action: #selector(handleSymbolTap(_:)), for: .touchUpInside)
            stack.addArrangedSubview(btn)
        }
        return stack
    }

    @objc private func handleSymbolTouchDown() {
        triggerFeedback(.regular)
    }

    /// 底行布局对齐 iOS 原生键盘截图比例：123(12.5%) + 中(11.5%) + 空格(52%) + 确认/上屏箭头(24%)
    private func makeBottomRow(leftTitle: String, leftAction: Selector, showCustomBadge: Bool, enableSettingsLongPress: Bool) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal; row.spacing = 6

        let leftBtn = makeFunctionButton(title: leftTitle, symbolName: nil, action: leftAction); leftBtn.accessibilityIdentifier = "123"
        if enableSettingsLongPress {
            let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleOpenSettings(_:)))
            lp.minimumPressDuration = 0.45; lp.delaysTouchesBegan = false
            leftBtn.addGestureRecognizer(lp)

            // 诊断日志满额角标（降级至 123 右上角小圆点，不再抢占顶栏）
            let dot = UIView()
            dot.backgroundColor = .systemOrange
            dot.layer.cornerRadius = 3
            dot.isUserInteractionEnabled = false
            dot.isHidden = !TouchDiagnosticLogger.shared.shouldShowFullReminder
            dot.translatesAutoresizingMaskIntoConstraints = false
            leftBtn.addSubview(dot)
            NSLayoutConstraint.activate([
                dot.topAnchor.constraint(equalTo: leftBtn.topAnchor, constant: 5),
                dot.trailingAnchor.constraint(equalTo: leftBtn.trailingAnchor, constant: -5),
                dot.widthAnchor.constraint(equalToConstant: 6),
                dot.heightAnchor.constraint(equalToConstant: 6)
            ])
            settingsBadgeDot = dot
        }

        let langBtn = makeFunctionButton(title: "中", symbolName: nil, action: #selector(handleToggleLanguage)); langBtn.accessibilityIdentifier = "lang"
        let numpadLP = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPressLangToNumpad(_:)))
        numpadLP.minimumPressDuration = 0.45; numpadLP.delaysTouchesBegan = false
        langBtn.addGestureRecognizer(numpadLP)
        langToggleButtons.append(langBtn)

        let spaceBtn = TolerantFunctionButton(type: .system)
        spaceBtn.applyDarkBorder()
        spaceBtn.setTitle(showCustomBadge ? "" : "␣", for: .normal)
        spaceBtn.setTitleColor(.label, for: .normal)
        spaceBtn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white }
        spaceBtn.layer.cornerRadius = 8.5; spaceBtn.layer.cornerCurve = .continuous
        spaceBtn.layer.shadowColor = UIColor.black.cgColor; spaceBtn.layer.shadowOpacity = 0.14
        spaceBtn.layer.shadowOffset = CGSize(width: 0, height: 1); spaceBtn.layer.shadowRadius = 0.8
        spaceBtn.accessibilityIdentifier = "space"
        spaceBtn.addTarget(self, action: #selector(handleSpaceTap), for: .touchUpInside)
        spaceBtn.addTarget(self, action: #selector(handleFuncButtonTouchDown(_:)), for: .touchDown)
        spaceBtn.addTarget(self, action: #selector(handleFuncButtonTouchCancel(_:)), for: [.touchUpOutside, .touchCancel])

        if showCustomBadge {
            let badgeLabel = UILabel()
            badgeLabel.text = "ii."
            badgeLabel.font = .systemFont(ofSize: 12)
            badgeLabel.textColor = .tertiaryLabel
            badgeLabel.translatesAutoresizingMaskIntoConstraints = false
            spaceBtn.addSubview(badgeLabel)
            NSLayoutConstraint.activate([
                badgeLabel.trailingAnchor.constraint(equalTo: spaceBtn.trailingAnchor, constant: -9),
                badgeLabel.bottomAnchor.constraint(equalTo: spaceBtn.bottomAnchor, constant: -5)
            ])
            spaceBadgeLabels.append(badgeLabel)
        }

        let trackpadLP = UILongPressGestureRecognizer(target: self, action: #selector(handleSpaceTrackpad(_:)))
        trackpadLP.minimumPressDuration = 0.20; trackpadLP.allowableMovement = .greatestFiniteMagnitude; trackpadLP.delaysTouchesBegan = false
        spaceBtn.addGestureRecognizer(trackpadLP)

        let retBtn = makeFunctionButton(title: "换行", symbolName: nil, action: #selector(handleReturnTap)); retBtn.accessibilityIdentifier = "ret"
        returnKeyButtons.append(retBtn)

        row.addArrangedSubview(leftBtn); row.addArrangedSubview(langBtn); row.addArrangedSubview(spaceBtn); row.addArrangedSubview(retBtn)
        let normalLeftW = leftBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.125)
        let expandedLeftW = leftBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.24, constant: 6)
        leftBottomNormalConstraints.append(normalLeftW)
        leftBottomExpandedConstraints.append(expandedLeftW)
        if settings.hideLanguageKeyEnabled {
            langBtn.isHidden = true
            expandedLeftW.isActive = true
        } else {
            normalLeftW.isActive = true
        }
        langBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.115).isActive = true
        retBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.24).isActive = true
        return row
    }

    private func functionKeyBackgroundColor() -> UIColor {
        UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.25, alpha: 0.92) : .white }
    }

    private func makeFunctionButton(title: String?, symbolName: String?, action: Selector) -> UIButton {
        let btn = TolerantFunctionButton(type: .system)
        btn.applyDarkBorder()
        if let title = title { btn.setTitle(title, for: .normal); btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium) }
        if let symbolName = symbolName {
            let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: .regular)
            btn.setImage(UIImage(systemName: symbolName, withConfiguration: cfg), for: .normal)
        }
        btn.tintColor = .label; btn.setTitleColor(.label, for: .normal)
        btn.backgroundColor = functionKeyBackgroundColor()
        btn.layer.cornerRadius = 8.5; btn.layer.cornerCurve = .continuous
        btn.layer.shadowColor = UIColor.black.cgColor; btn.layer.shadowOpacity = 0.14
        btn.layer.shadowOffset = CGSize(width: 0, height: 1); btn.layer.shadowRadius = 0.8
        btn.addTarget(self, action: action, for: .touchUpInside)
        btn.addTarget(self, action: #selector(handleFuncButtonTouchDown(_:)), for: .touchDown)
        btn.addTarget(self, action: #selector(handleFuncButtonTouchCancel(_:)), for: [.touchUpOutside, .touchCancel])
        return btn
    }

    private func makeBackspaceButton() -> UIButton {
        let btn = makeFunctionButton(title: nil, symbolName: "delete.left", action: #selector(handleBackspaceTap)); btn.accessibilityIdentifier = "bksp"
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleBackspaceSwipeLeft(_:)))
        swipeLeft.direction = .left
        swipeLeft.cancelsTouchesInView = true
        btn.addGestureRecognizer(swipeLeft)

        let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleBackspaceLongPress(_:)))
        lp.minimumPressDuration = 0.45; lp.allowableMovement = .greatestFiniteMagnitude; lp.delaysTouchesBegan = false
        btn.addGestureRecognizer(lp)
        return btn
    }


    @objc private func handleFuncButtonTouchDown(_ sender: UIButton) {
        let name = sender.accessibilityIdentifier ?? sender.title(for: .normal) ?? "fn"
        TouchDiagnosticLogger.shared.markFunctionDown(name)
        // 全功能键按下瞬间零延迟触发清脆震动与音效，消除抬指才震的滞后感
        if name == "bksp" {
            triggerFeedback(.delete)
        } else if name == "space" {
            triggerFeedback(.regular)
        } else {
            triggerFeedback(.modifier)
        }
    }

    @objc private func handleFuncButtonTouchCancel(_ sender: UIButton) {
        let name = sender.accessibilityIdentifier ?? sender.title(for: .normal) ?? "fn"
        if TouchDiagnosticLogger.shared.markFunctionDropped(name, reason: "cancel_or_outside") {
            refreshTopBarState()
        }
    }

    // MARK: - 中/英状态切换 & 长按呼出九宫格
    @objc private func handleToggleLanguage() {
        TouchDiagnosticLogger.shared.markFunctionResolved("lang")
        if mode != .pinyin { switchMode(to: .pinyin) }
        setEnglishMode(!isEnglishMode, commitComposing: true)
    }

    @objc private func handleLongPressLangToNumpad(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        TouchDiagnosticLogger.shared.markFunctionResolved("lang")
        triggerFeedback(.modifier)
        switchMode(to: .numpad)
    }

    private func setEnglishMode(_ english: Bool, commitComposing: Bool) {
        if isEnglishMode == english { refreshLanguageUI(); return }
        isEnglishMode = english
        currentNextWordSuggestions = []
        clearSelectionReplacement(refreshBar: false)
        clearCommitUndoState(refreshBar: false)

        if english && commitComposing && (!currentPreedit.isEmpty || hasPendingRimeOps) {
            let gen = nextGeneration()
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                // 若已选定前半句汉字（如「蓝黄iphone」），优先取 preeditText 保留前半句汉字 + 后半段原英文，不再丢失已选中文
                let pre = self.rimeBridge.preeditText() ?? ""
                let hasPreCJK = pre.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
                let raw = (hasPreCJK ? pre : (self.rimeBridge.rawInput() ?? pre))
                    .replacingOccurrences(of: " ", with: "")
                    .replacingOccurrences(of: "'", with: "")
                self.rimeBridge.clearComposition()
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    if !raw.isEmpty {
                        self.insertTextWithPangu(raw)
                        self.resetComposingStateOnMain(clearMarkedText: false)
                    } else {
                        self.resetComposingStateOnMain(clearMarkedText: true)
                    }
                    self.updateEnglishAutoCapIfNeeded()
                }
            }
        } else {
            shiftState = .off
            if english { updateEnglishAutoCapIfNeeded() }
        }
        refreshLanguageUI()
        refreshShiftAppearance()
        refreshReturnKeyAppearance()
        refreshTopBarState()
    }

    private func refreshLanguageUI() {
        let langTitle = isEnglishMode ? "英" : "中"
        for btn in langToggleButtons { btn.setTitle(langTitle, for: .normal) }
        let badgeText = isEnglishMode ? "EN" : "ii."
        for lbl in spaceBadgeLabels { lbl.text = badgeText }
        refreshLetterKeyCase()
    }

    private func applyLanguageKeyVisibility() {
        let hide = settings.hideLanguageKeyEnabled
        for btn in langToggleButtons { btn.isHidden = hide }
        if hide {
            NSLayoutConstraint.deactivate(leftBottomNormalConstraints)
            NSLayoutConstraint.activate(leftBottomExpandedConstraints)
        } else {
            NSLayoutConstraint.deactivate(leftBottomExpandedConstraints)
            NSLayoutConstraint.activate(leftBottomNormalConstraints)
        }
        view.setNeedsLayout()
    }

    private func refreshLetterKeyCase() {
        let showUpper = !isEnglishMode || (shiftState != .off)
        for (lower, cap) in letterKeyViews {
            let target = showUpper ? lower.uppercased() : lower
            if cap.titleLabel.text != target { cap.titleLabel.text = target }
        }
    }

    // MARK: - 删除键分段加速 + 上滑清空/撤销横幅 + 下滑恢复
    @objc private func handleBackspaceLongPress(_ gesture: UILongPressGestureRecognizer) {
        let loc = gesture.location(in: view)
        switch gesture.state {
        case .began:
            TouchDiagnosticLogger.shared.markFunctionResolved("bksp")
            clearAllActiveLetterTouchesWithoutCommit()
            clearCommitUndoState(refreshBar: false)
            backspaceStartPoint = loc
            backspaceSwipeHandled = false
            backspaceTickCount = 0
            backspaceSnapshotBefore = textDocumentProxy.documentContextBeforeInput ?? ""
            backspaceSnapshotAfter = textDocumentProxy.documentContextAfterInput ?? ""

            backspaceTimer?.invalidate()
            backspaceTimer = Timer.scheduledTimer(withTimeInterval: 0.045, repeats: true) { [weak self] _ in
                guard let self = self, !self.backspaceSwipeHandled else { return }
                self.backspaceTickCount += 1
                let isFastPhase = self.backspaceTickCount > 22
                if !isFastPhase && (self.backspaceTickCount % 2 != 0) { return }
                let hasDeletable = !self.currentPreedit.isEmpty || !(self.textDocumentProxy.documentContextBeforeInput?.isEmpty ?? true)
                guard hasDeletable else { return }
                self.triggerFeedback(isFastPhase ? .deleteRepeat : .delete)
                self.performBackspace()
            }
        case .changed:
            guard !backspaceSwipeHandled else { return }
            let dx = loc.x - backspaceStartPoint.x
            let dy = loc.y - backspaceStartPoint.y
            // 适度收紧退格上下滑清空/恢复阈值：需纵向位移 >= 44pt 且明显主导横向位移，减少快打误触发
            if abs(dy) > abs(dx) * 1.5 {
                if dy <= -44 {
                    backspaceSwipeHandled = true; backspaceTimer?.invalidate(); backspaceTimer = nil
                    clearAllTextInInputBox()
                } else if dy >= 44 {
                    backspaceSwipeHandled = true; backspaceTimer?.invalidate(); backspaceTimer = nil
                    restoreClearedText()
                }
            }
        case .ended, .cancelled, .failed:
            backspaceTimer?.invalidate(); backspaceTimer = nil; backspaceSwipeHandled = false; backspaceTickCount = 0
        default: break
        }
    }

    private func clearAllTextInInputBox() {
        if settings.hapticLevel > 0 { mediumFeedback.impactOccurred(); mediumFeedback.prepare() }
        currentNextWordSuggestions = []
        lastCommittedWordForBigram = ""
        clearCommitUndoState(refreshBar: false)
        clearComposingUI()

        let liveBefore = textDocumentProxy.documentContextBeforeInput ?? ""
        let liveAfter = textDocumentProxy.documentContextAfterInput ?? ""
        let snapFull = backspaceSnapshotBefore + backspaceSnapshotAfter
        let liveFull = liveBefore + liveAfter
        let textToSave = snapFull.count >= liveFull.count ? snapFull : liveFull
        AdaptiveKeyBiasStore.shared.clearPending()
        if !textToSave.isEmpty {
            lastClearedText = textToSave
            lastClearedTimestamp = CACurrentMediaTime()
            undoClearBannerButton.isHidden = false
            refreshTopBarState()
        }

        lastSelfEditTime = CACurrentMediaTime()
        if !liveAfter.isEmpty { textDocumentProxy.adjustTextPosition(byCharacterOffset: liveAfter.utf16.count) }
        var guardCount = 0
        while let before = textDocumentProxy.documentContextBeforeInput, !before.isEmpty, guardCount < 500 {
            lastSelfEditTime = CACurrentMediaTime()
            textDocumentProxy.deleteBackward()
            guardCount += 1
        }
    }

    private func restoreClearedText() {
        guard let saved = lastClearedText, !saved.isEmpty,
              (CACurrentMediaTime() - lastClearedTimestamp) <= 15.0 else {
            lastClearedText = nil
            undoClearBannerButton.isHidden = true
            refreshTopBarState()
            return
        }
        triggerFeedback(.modifier)
        lastSelfEditTime = CACurrentMediaTime()
        textDocumentProxy.insertText(saved)
        lastClearedText = nil
        undoClearBannerButton.isHidden = true
        refreshTopBarState()
    }

    // MARK: - 空格键触控板（方案五：底行全宽 123~发送 整音节粗调 + 上滑进字母区锁定逐字母精调 + 防过冲/防绕回）
    @objc private func handleSpaceTrackpad(_ gesture: UILongPressGestureRecognizer) {
        let loc = gesture.location(in: view)
        switch gesture.state {
        case .began:
            TouchDiagnosticLogger.shared.markFunctionResolved("space")
            clearAllActiveLetterTouchesWithoutCommit()
            isTrackpadMode = true
            trackpadFineMode = false
            trackpadStartPoint = loc
            trackpadLastPoint = loc
            trackpadAccX = 0
            trackpadAccY = 0
            // 锁定最底下一整行（含 123 / 中英 / 空格 / 发送）的统一顶边 Y 坐标，确保左右横滑到 123 或发送区域时绝不误切精调档
            if let bottomRowView = gesture.view?.superview ?? gesture.view {
                trackpadBottomRowTopY = bottomRowView.convert(bottomRowView.bounds, to: view).minY
            } else {
                trackpadBottomRowTopY = loc.y - 20
            }
            if settings.hapticLevel > 0 {
                rigidFeedback.impactOccurred(intensity: 0.65)
                rigidFeedback.prepare()
                selectionFeedback.prepare()
            }
            setTrackpadVisualState(active: true, fineMode: false)
        case .changed:
            guard isTrackpadMode else { return }
            let dx = loc.x - trackpadLastPoint.x, dy = loc.y - trackpadLastPoint.y
            trackpadLastPoint = loc

            let isComposingSyllableMode = (!currentPreedit.isEmpty && settings.syllableCursorEnabled)

            // 细节一 & 三（防过冲 + 屏蔽底行全宽 + 锁档至松手）：先判定是否上滑越过整条底行进入字母区，再结算水平位移
            if isComposingSyllableMode && !trackpadFineMode {
                let aboveWholeBottomRow = (loc.y <= trackpadBottomRowTopY - 14.0)
                let movedUpEnough = (trackpadStartPoint.y - loc.y) >= 20.0
                if aboveWholeBottomRow && movedUpEnough {
                    trackpadFineMode = true
                    // 跨界瞬间清空未结算的粗调余量，彻底杜绝切档瞬间多跳一整节音节的过冲；正上滑原地切档，斜上滑随即沿水平方向微调
                    trackpadAccX = 0
                    trackpadAccY = 0
                    if settings.hapticLevel > 0 {
                        selectionFeedback.selectionChanged()
                        selectionFeedback.prepare()
                    }
                    setTrackpadVisualState(active: true, fineMode: true)
                    return
                }
                // 向上拉离底行但尚未过 14pt 迟滞线时，抑制粗调横向累加，防止斜上滑起手瞬间误甩一整节音节
                let pullingUpToSwitch = (loc.y < trackpadBottomRowTopY && dy < -1.5 && abs(dy) > abs(dx) * 0.85)
                if !pullingUpToSwitch {
                    trackpadAccX += dx
                }
            } else {
                trackpadAccX += dx
            }

            let stepPts = settings.cursorStepPoints
            if abs(trackpadAccX) >= stepPts {
                let steps = Int(trackpadAccX / stepPts)
                trackpadAccX -= CGFloat(steps) * stepPts
                moveCursorHorizontally(steps: steps, forceSingleChar: trackpadFineMode)
                if settings.hapticLevel > 0 {
                    selectionFeedback.selectionChanged()
                    selectionFeedback.prepare()
                }
            }

            // 仅在非拼写态（已上屏正文）启用纵向换行移动，拼写态纵向通道完全留给空间切档，不产生多余震动
            if currentPreedit.isEmpty {
                trackpadAccY += dy
                if abs(trackpadAccY) >= 24 {
                    let lines = Int(trackpadAccY / 24); trackpadAccY -= CGFloat(lines) * 24
                    moveCursorVertically(lines: lines)
                    if settings.hapticLevel > 0 {
                        selectionFeedback.selectionChanged()
                        selectionFeedback.prepare()
                    }
                }
            }
        case .ended, .cancelled, .failed:
            isTrackpadMode = false
            trackpadFineMode = false
            setTrackpadVisualState(active: false, fineMode: false)
        default: break
        }
    }

    private func setTrackpadVisualState(active: Bool, fineMode: Bool = false) {
        let targetAlpha: CGFloat = active ? (fineMode ? 0.22 : 0.35) : 1.0
        UIView.animate(withDuration: 0.14) {
            for cap in self.letterKeyViews.values { cap.titleLabel.alpha = targetAlpha }
        }
    }

    private func moveCursorHorizontally(steps: Int, forceSingleChar: Bool = false) {
        guard steps != 0 else { return }
        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? expandedFetchLimit : 18
        let useSyllableStep = settings.syllableCursorEnabled && !forceSingleChar
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                var effectiveSteps = steps
                // 整音节粗调（底行全宽区域）：按 preedit 空格边界定位，并剔除空格仅按真实字母数换算给 RimeBridge.moveCaret（杜绝跨空格多跳错位）
                if useSyllableStep {
                    let curSnap = self.rimeBridge.fetchSnapshot(1)
                    let pre = curSnap.preeditText
                    let utf16Arr = Array(pre.utf16)
                    let caret = max(0, min(curSnap.caretPosition, utf16Arr.count))
                    if utf16Arr.contains(32) { // ASCII space
                        var pos = caret
                        let repeatCount = min(4, abs(steps))
                        if steps < 0 {
                            for _ in 0..<repeatCount {
                                guard pos > 0 else { break }
                                while pos > 0 && utf16Arr[pos - 1] == 32 { pos -= 1 }
                                while pos > 0 && utf16Arr[pos - 1] != 32 { pos -= 1 }
                            }
                            let rawDelta = utf16Arr[pos..<caret].reduce(0) { $0 + ($1 == 32 ? 0 : 1) }
                            effectiveSteps = -rawDelta
                        } else {
                            for _ in 0..<repeatCount {
                                guard pos < utf16Arr.count else { break }
                                while pos < utf16Arr.count && utf16Arr[pos] == 32 { pos += 1 }
                                while pos < utf16Arr.count && utf16Arr[pos] != 32 { pos += 1 }
                            }
                            let rawDelta = utf16Arr[caret..<pos].reduce(0) { $0 + ($1 == 32 ? 0 : 1) }
                            effectiveSteps = rawDelta
                        }
                    }
                }
                if effectiveSteps == 0 {
                    DispatchQueue.main.async {
                        if self.isLatestGeneration(gen) { self.appliedGeneration = gen }
                    }
                    return
                }
                // 使用 RimeBridge.moveCaret(byOffset:) 严格钳制在 [0, totalLen]，彻底禁止右滑越界绕回开头
                let moved = self.rimeBridge.moveCaret(byOffset: effectiveSteps)
                guard self.isLatestGeneration(gen) else { return }
                if !moved {
                    DispatchQueue.main.async {
                        if self.isLatestGeneration(gen) { self.appliedGeneration = gen }
                    }
                    return
                }
                let snap = self.rimeBridge.fetchSnapshot(limit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    self.applyRimeSnapshot(snap)
                }
            } else {
                DispatchQueue.main.async {
                    self.appliedGeneration = gen
                    self.adjustHostCursorSafely(steps: steps)
                }
            }
        }
    }

    /// v17 按完整 Swift Character 的 UTF-16 码元长度步进，杜绝滑过复合 Emoji 时光标卡死或拆分字符
    private func adjustHostCursorSafely(steps: Int) {
        guard steps != 0 else { return }
        lastSelfEditTime = CACurrentMediaTime()
        if steps < 0 {
            let before = textDocumentProxy.documentContextBeforeInput ?? ""
            let chars = Array(before)
            let take = min(abs(steps), chars.count)
            let utf16Offset = chars.suffix(take).reduce(0) { $0 + $1.utf16.count }
            if utf16Offset > 0 { textDocumentProxy.adjustTextPosition(byCharacterOffset: -utf16Offset) }
        } else {
            let after = textDocumentProxy.documentContextAfterInput ?? ""
            let chars = Array(after)
            let take = min(steps, chars.count)
            let utf16Offset = chars.prefix(take).reduce(0) { $0 + $1.utf16.count }
            if utf16Offset > 0 { textDocumentProxy.adjustTextPosition(byCharacterOffset: utf16Offset) }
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
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: -max(1, before.distance(from: lastNL, to: before.endIndex)))
                } else {
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: -min(fallbackLineChars, before.count))
                }
            }
        } else {
            for _ in 0..<lines {
                let after = textDocumentProxy.documentContextAfterInput ?? ""
                guard !after.isEmpty else { break }
                if let nextNL = after.firstIndex(of: "\n") {
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: max(1, after.distance(from: after.startIndex, to: nextNL) + 1))
                } else {
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: min(fallbackLineChars, after.count))
                }
            }
        }
    }

    // MARK: - 拼音区触控状态机（苹果原生同款：抬指确认 + 双指 Rollover 滚动结算 + 滑移纠偏）
    private func clearAllActiveLetterTouchesWithoutCommit() {
        for (_, entry) in activeLetterTouches {
            entry.cap.updateAppearance(highlighted: false)
        }
        activeLetterTouches.removeAll()
    }

    private func commitActiveLetterTouch(for id: ObjectIdentifier, reason: String) {
        guard let entry = activeLetterTouches.removeValue(forKey: id) else { return }
        entry.cap.updateAppearance(highlighted: false)

        // 若本次触发了按键上滑数字/标点，直接上屏对应符号，不作为字母送入 Rime
        if let swipeSym = entry.swipeUpSymbol, !swipeSym.isEmpty {
            insertDirectSymbol(swipeSym)
            return
        }

        let hit = entry.hit
        let hitType: String
        let detail: String?
        if entry.didGlideToOtherKey {
            hitType = "GLIDE_COMMIT"
            detail = "from=\(entry.startKey)|\(reason)"
        } else {
            hitType = hit.isDirect ? "DIRECT" : "EDGE_SNAP"
            detail = (reason == "up") ? nil : reason
        }
        // v17 仅暂存干净样本（非滑移、非 Rollover、非密码框），待上屏确认后再缓慢吸收
        AdaptiveKeyBiasStore.shared.recordPendingHit(
            key: hit.primary,
            rawDx: hit.dx,
            rawDy: hit.dy,
            isDirect: hit.isDirect && !entry.didGlideToOtherKey,
            isRollover: (reason == "rollover"),
            isSecure: isSecureField
        )
        if !isSecureField && TouchDiagnosticLogger.shared.logLetterHit(
            type: hitType,
            key: hit.primary,
            fallback: hit.fallback,
            dx: hit.dx,
            dy: hit.dy,
            dynamicOn: !isEnglishMode && settings.dynamicHitboxEnabled,
            detail: detail
        ) {
            refreshTopBarState()
        }
        handleLetterInput(primary: hit.primary, fallback: hit.fallback, edgeMargin: hit.edgeMargin)
    }

    private func flushAllActiveLetterTouches(reason: String) {
        guard !activeLetterTouches.isEmpty else { return }
        let orderedIDs = activeLetterTouches
            .sorted { $0.value.startTime < $1.value.startTime }
            .map { $0.key }
        for id in orderedIDs {
            commitActiveLetterTouch(for: id, reason: reason)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, !isCandidatesExpanded,
              settingsOverlay.isHidden, swipeSymbolEditor.isHidden, clipboardOverlay.isHidden, bigBangOverlay.isHidden else { return }

        if cachedLetterFrames.isEmpty { rebuildCachedLetterFrames() }

        for touch in touches {
            let pt = touch.location(in: pinyinPanel)
            // 先拼入尚未抬起的上一指字母再算热区，确保双指 Rollover 时新键实时享有 0.74 音节延续加权（如 we -> n, ya -> n）
            let pendingPrefix: String = activeLetterTouches.isEmpty ? "" : activeLetterTouches
                .sorted { $0.value.startTime < $1.value.startTime }
                .map { $0.value.hit.primary }
                .joined()
            if let hit = resolveTouchInPinyinPanel(at: pt, pendingSuffix: pendingPrefix),
               let cap = letterKeyViews[hit.primary] {
                // 双指 Rollover 滚动结算：第二根手指按下瞬间，立即按先后顺序结算前一指，杜绝快打倒序与漏字
                if !activeLetterTouches.isEmpty {
                    flushAllActiveLetterTouches(reason: "rollover")
                }
                cap.updateAppearance(highlighted: true)
                triggerFeedback(.regular)
                activeLetterTouches[ObjectIdentifier(touch)] = ActiveLetterTouch(
                    cap: cap,
                    hit: hit,
                    startKey: hit.primary,
                    startPoint: pt,
                    startTime: CACurrentMediaTime(),
                    didGlideToOtherKey: false,
                    swipeUpSymbol: nil
                )
            } else if pinyinPanel.bounds.contains(pt),
                      !cachedLetterFrames.isEmpty {
                // 记录落在拼音面板内但处于字母热区之外（死区/缝隙）的触控，排除功能按钮区域
                let inShift = shiftKeyButton.convert(shiftKeyButton.bounds, to: pinyinPanel).contains(pt)
                let inBksp = pinyinBackspaceBtn.convert(pinyinBackspaceBtn.bounds, to: pinyinPanel).contains(pt)
                let inBottomRow = pt.y > pinyinRow3View.frame.maxY + 12
                if !inShift && !inBksp && !inBottomRow {
                    var nearestKey = "?"
                    var bestDistSq: CGFloat = .greatestFiniteMagnitude
                    var bestDx: CGFloat = 0, bestDy: CGFloat = 0
                    for (k, f) in cachedLetterFrames {
                        let dx = pt.x - f.midX, dy = pt.y - f.midY
                        let d2 = dx * dx + dy * dy
                        if d2 < bestDistSq { bestDistSq = d2; nearestKey = k; bestDx = dx; bestDy = dy }
                    }
                    if !isSecureField && TouchDiagnosticLogger.shared.logDeadZone(point: pt, nearestKey: nearestKey, dx: bestDx, dy: bestDy) {
                        refreshTopBarState()
                    }
                }
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, !activeLetterTouches.isEmpty else { return }

        for touch in touches {
            let id = ObjectIdentifier(touch)
            guard var entry = activeLetterTouches[id] else { continue }
            let pt = touch.location(in: pinyinPanel)

            let moveDx = pt.x - entry.startPoint.x
            let moveDy = pt.y - entry.startPoint.y

            // 1) 可选按键上滑输入数字/标点：纵向向上位移 >= 26pt 且纵向主导时触发实时预览，不与横向滚滑冲突
            if settings.swipeUpSymbolEnabled, !entry.didGlideToOtherKey,
               let mappedSym = settings.swipeUpSymbol(for: entry.startKey) {
                if moveDy <= -26.0 && abs(moveDy) >= abs(moveDx) * 1.35 {
                    if entry.swipeUpSymbol != mappedSym {
                        entry.swipeUpSymbol = mappedSym
                        entry.cap.setSwipeUpPreview(mappedSym)
                        if settings.hapticLevel > 0 {
                            selectionFeedback.selectionChanged()
                            selectionFeedback.prepare()
                        }
                        activeLetterTouches[id] = entry
                    }
                    continue
                } else if entry.swipeUpSymbol != nil && moveDy > -16.0 {
                    entry.swipeUpSymbol = nil
                    entry.cap.setSwipeUpPreview(nil)
                    entry.cap.updateAppearance(highlighted: true)
                    activeLetterTouches[id] = entry
                }
            }

            if entry.swipeUpSymbol != nil { continue }

            // 2) 防抬指滚滑锁死：只有位移 >= 18pt 且明确进入新键核心区（isDirect）才允许改写键位，彻底根治 from=n->b 与 from=o->i 误改
            let moveDistSq = moveDx * moveDx + moveDy * moveDy
            if moveDistSq >= 26.0 * 26.0,
               let newHit = resolveTouchInPinyinPanel(at: pt),
               newHit.isDirect,
               newHit.primary != entry.hit.primary,
               let newCap = letterKeyViews[newHit.primary] {
                entry.cap.updateAppearance(highlighted: false)
                newCap.updateAppearance(highlighted: true)
                entry.cap = newCap
                entry.hit = newHit
                entry.didGlideToOtherKey = true
                activeLetterTouches[id] = entry
            }
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        for touch in touches {
            let id = ObjectIdentifier(touch)
            if activeLetterTouches[id] != nil {
                commitActiveLetterTouch(for: id, reason: "up")
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        // v17 强力防连删失控：系统手势/来电打断时立即销毁退格定时器并复位触控板状态
        backspaceTimer?.invalidate()
        backspaceTimer = nil
        backspaceSwipeHandled = false
        backspaceTickCount = 0
        if isTrackpadMode {
            isTrackpadMode = false
            trackpadFineMode = false
            setTrackpadVisualState(active: false, fineMode: false)
        }
        let now = CACurrentMediaTime()
        for touch in touches {
            let id = ObjectIdentifier(touch)
            if let entry = activeLetterTouches.removeValue(forKey: id) {
                entry.cap.updateAppearance(highlighted: false)
                let holdMs = Int((now - entry.startTime) * 1000)
                if !isSecureField && TouchDiagnosticLogger.shared.logTouchCancel(
                    key: entry.hit.primary,
                    dx: entry.hit.dx,
                    dy: entry.hit.dy,
                    holdMs: holdMs
                ) {
                    refreshTopBarState()
                }
            }
        }
    }

    private func resolveTouchInPinyinPanel(at point: CGPoint, pendingSuffix: String = "") -> PinyinTouchCorrector.HitResult? {
        guard cachedLetterUnionRect.contains(point) else { return nil }
        let effectivePreedit = isEnglishMode ? "" : (currentPreedit + pendingSuffix)
        var ctxInitials: Set<Character> = []
        if !isEnglishMode && !isSecureField && settings.dynamicHitboxEnabled && effectivePreedit.isEmpty,
           let before = textDocumentProxy.documentContextBeforeInput, !before.isEmpty {
            ctxInitials = NextWordPredictor.shared.preferredInitials(after: before)
        }
        return PinyinTouchCorrector.resolveKey(
            at: point,
            keyFrames: cachedLetterFrames,
            currentPreedit: effectivePreedit,
            dynamicHitboxEnabled: !isEnglishMode && settings.dynamicHitboxEnabled,
            contextInitials: ctxInitials,
            isLandscape: view.bounds.width > 500
        )
    }

    // MARK: - 字母输入与后台队列异步 Rime 引擎
    private func handleLetterInput(primary: String, fallback: String?, edgeMargin: CGFloat = 10.0) {
        clearSelectionReplacement(refreshBar: false)
        undoClearBannerButton.isHidden = true
        deleteConfirmBar.isHidden = true
        currentNextWordSuggestions = []
        clearCommitUndoState(refreshBar: false)

        if isEnglishMode || isSecureField {
            let output = (shiftState != .off) ? primary.uppercased() : primary.lowercased()
            insertTextWithPangu(output)
            if shiftState == .single {
                shiftState = .off
                refreshShiftAppearance()
                refreshLetterKeyCase()
            }
            return
        }

        if currentPreedit.isEmpty && !hasPendingRimeOps && shiftState != .off {
            insertTextWithPangu(primary.uppercased())
            if shiftState == .single {
                shiftState = .off
                refreshShiftAppearance()
            }
            return
        }

        guard let ascii = primary.unicodeScalars.first?.value else { return }
        let altAscii = fallback?.unicodeScalars.first?.value
        let adjacentOn = settings.adjacentCorrectionEnabled
        let skipFirst = settings.skipFirstKeyCorrection
        let limit = isCandidatesExpanded ? expandedFetchLimit : 18
        let gen = nextGeneration()
        touchEvidences.append(PinyinTouchCorrector.TouchKeyEvidence(primary: primary, fallback: fallback, edgeMargin: edgeMargin))
        let evidenceSnapshot = touchEvidences

        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            let wasEmpty = !self.rimeBridge.isComposing()
            _ = self.rimeBridge.processKey(Int32(ascii), modifiers: 0)

            guard self.isLatestGeneration(gen) else { return }
            // 先抓取用户原始输入快照：无论是否触发纠错，输入框原码（如 vr / vx / yiu / juanf）永远不被篡改
            let snap = self.rimeBridge.fetchSnapshot(limit)
            var corrected: [String] = []
            var promoted: [String] = []
            var secondary: [String] = []
            var splitProbed: [String] = []
            var splitSpaced: String? = nil

            let rawNow = snap.rawInput
            let caretAtEnd = (snap.caretPosition >= snap.preeditText.utf16.count)
            let hasCJK: (String) -> Bool = { word in
                word.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
            }
            let hasSelectedChinesePrefix = snap.preeditText.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
            let origToks = PinyinTouchCorrector.preeditTokens(snap.preeditText)
            let unconfirmedTail = origToks.joined()

            var didMutateRime = false
            var tailMutatedLen = 0

            // 全串无损探测（无已选前缀时使用）
            func probeFullRaw(_ candidateRaw: String, maxCount: Int) -> RimeSnapshot {
                didMutateRime = true
                self.rimeBridge.clearComposition()
                for scalar in candidateRaw.unicodeScalars {
                    _ = self.rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
                }
                return self.rimeBridge.fetchSnapshot(maxCount)
            }

            // 尾部无损探测（有已选中文前缀时仅退格并重打未上屏尾码，绝不破坏已选前半句如「我想问你个」）
            func probeTailOnly(_ candidateTail: String, maxCount: Int) -> RimeSnapshot {
                let backCount = didMutateRime ? tailMutatedLen : unconfirmedTail.count
                for _ in 0..<backCount { _ = self.rimeBridge.processKey(0xFF08, modifiers: 0) }
                for scalar in candidateTail.unicodeScalars {
                    _ = self.rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
                }
                didMutateRime = true
                tailMutatedLen = candidateTail.count
                return self.rimeBridge.fetchSnapshot(maxCount)
            }

            func restoreIfNeeded() {
                guard didMutateRime else { return }
                if hasSelectedChinesePrefix {
                    for _ in 0..<tailMutatedLen { _ = self.rimeBridge.processKey(0xFF08, modifiers: 0) }
                    for scalar in unconfirmedTail.unicodeScalars {
                        _ = self.rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
                    }
                } else {
                    self.rimeBridge.clearComposition()
                    for scalar in rawNow.unicodeScalars {
                        _ = self.rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
                    }
                }
                didMutateRime = false
                tailMutatedLen = 0
            }

            if !rawNow.isEmpty && caretAtEnd {
                let rimeHasCJK = snap.candidates.contains(where: hasCJK)
                let looksEnglish = !hasSelectedChinesePrefix && PinyinTouchCorrector.looksLikeEnglishToken(rawNow)

                // A) u〔拆字〕空候选泛化恢复（方案 C：动态匹配合法声母 + u 邻键，用词组绑定度排序，输出前 4~5 词）
                if snap.preeditText.contains("〔拆字〕") && snap.candidates.isEmpty && !hasSelectedChinesePrefix {
                    let uCands = PinyinTouchCorrector.uRadicalRecoveryCandidates(rawInput: rawNow)
                    var scored: [(word: String, score: Int)] = []
                    var seenU = Set<String>()
                    for candRaw in uCands {
                        guard self.isLatestGeneration(gen) else { restoreIfNeeded(); return }
                        let pSnap = probeFullRaw(candRaw, maxCount: 4)
                        let cjkList = pSnap.candidates.filter(hasCJK)
                        guard let top = cjkList.first, seenU.insert(top).inserted else { continue }
                        let pToks = PinyinTouchCorrector.preeditTokens(pSnap.preeditText)
                        var sc = 0
                        if top.count == pToks.count { sc += 20 }
                        // 词组绑定加权：若次选出现跨越首字与后文的多字词典词（如「原地」「回家」），显著提权
                        if cjkList.dropFirst().contains(where: { $0.count >= 2 }) { sc += 30 }
                        if candRaw.hasPrefix("y") { sc += 6 }
                        scored.append((top, sc))
                    }
                    restoreIfNeeded()
                    scored.sort { $0.score > $1.score }
                    corrected = Array(scored.prefix(5).map { $0.word })
                } else if looksEnglish {
                    if !snap.candidates.contains(rawNow) {
                        secondary.append(rawNow)
                    }
                } else if !unconfirmedTail.isEmpty {
                    let origSegs = origToks.count

                    if adjacentOn {
                        // 1) 无中文候选时的尾音节单步纠错 / 末键邻键探测
                        if !rimeHasCJK && !hasSelectedChinesePrefix,
                           let fix = PinyinTouchCorrector.matchImpossibleSuffix(rawInput: rawNow, preeditText: snap.preeditText, skipFirstKey: skipFirst),
                           rawNow.count >= fix.deleteCount {
                            let candRaw = String(rawNow.dropLast(fix.deleteCount)) + fix.replacement
                            let pSnap = probeFullRaw(candRaw, maxCount: 8)
                            corrected = pSnap.candidates.filter(hasCJK)
                        } else if snap.candidates.isEmpty && !hasSelectedChinesePrefix, !(wasEmpty && skipFirst), let altCode = altAscii {
                            let candRaw = String(rawNow.dropLast()) + String(UnicodeScalar(altCode)!)
                            let pSnap = probeFullRaw(candRaw, maxCount: 8)
                            corrected = pSnap.candidates.filter(hasCJK)
                        }

                        // 2) 统一滑动窗口音节压缩引擎（v17：局部选词态禁止 0xFF08 退格重演，杜绝破坏已选前缀与历史编码）
                        let winFixes = hasSelectedChinesePrefix ? [] : PinyinTouchCorrector.unifiedWindowFixes(
                            tokens: origToks,
                            evidences: evidenceSnapshot,
                            skipFirstKey: skipFirst,
                            hasSelectedPrefix: false
                        )
                        if !winFixes.isEmpty {
                            var bestPromoteScore = 0
                            var bestPromoted: [String] = []
                            for wf in winFixes {
                                guard self.isLatestGeneration(gen) else { restoreIfNeeded(); return }
                                let pSnap = hasSelectedChinesePrefix
                                    ? probeTailOnly(wf.tailRaw, maxCount: 4)
                                    : probeFullRaw(wf.tailRaw, maxCount: 4)
                                let newToks = PinyinTouchCorrector.preeditTokens(pSnap.preeditText)
                                let segGain = origSegs - newToks.count
                                let cjkWords = pSnap.candidates.filter(hasCJK)
                                guard let topWord = cjkWords.first else { continue }

                                if !rimeHasCJK && corrected.isEmpty {
                                    corrected = Array(cjkWords.prefix(4))
                                    continue
                                }

                                // 强成词提权首位：消灭 >= 2 个碎片段 + 原路径破碎 + 命中完整音节对齐词且次选存在词典多字词
                                let hasPhraseSupport = (newToks.count <= 2 && topWord.count == newToks.count)
                                    || cjkWords.dropFirst().contains(where: { $0.count >= 2 })
                                if segGain >= 2 && wf.hasBrokenSource && topWord.count == newToks.count && hasPhraseSupport {
                                    let pScore = segGain * 20 + wf.priority
                                    if pScore > bestPromoteScore {
                                        bestPromoteScore = pScore
                                        bestPromoted = Array(cjkWords.prefix(2))
                                    }
                                } else if (segGain >= 1 || wf.hasBrokenSource),
                                          !snap.candidates.prefix(2).contains(topWord),
                                          !secondary.contains(topWord) {
                                    secondary.append(topWord)
                                    if secondary.count >= 4 { break }
                                }
                            }
                            if !bestPromoted.isEmpty { promoted = bestPromoted }
                        }

                        // 3) 鼻音韵尾防拆全拼优先探测（如 ni ba n hu zhao le m -> 你办护照了吗）
                        if promoted.isEmpty && !hasSelectedChinesePrefix && secondary.count < 4,
                           let nasalInfo = PinyinTouchCorrector.nasalSplitProbeInfo(tokens: origToks) {
                            guard self.isLatestGeneration(gen) else { restoreIfNeeded(); return }
                            let pHead = probeFullRaw(nasalInfo.prefixRaw, maxCount: 2)
                            let pTail = probeFullRaw(nasalInfo.suffixRaw, maxCount: 3)
                            if let headWord = pHead.candidates.first(where: hasCJK),
                               let tailWord = pTail.candidates.first(where: { hasCJK($0) && $0.count >= 2 }) {
                                let merged = headWord + tailWord
                                if !snap.candidates.prefix(2).contains(merged) && !secondary.contains(merged) {
                                    secondary.insert(merged, at: 0)
                                }
                            }
                        }
                    }

                    // 4) 零声母歧义串免分词探测（如 xian -> 西安, fangan -> 方案）
                    if promoted.isEmpty && !hasSelectedChinesePrefix && secondary.count < 4 {
                        let zeroFixes = PinyinTouchCorrector.zeroInitialSplitFixes(rawInput: rawNow, preeditText: snap.preeditText)
                        for candRaw in zeroFixes {
                            guard self.isLatestGeneration(gen) else { restoreIfNeeded(); return }
                            let pSnap = probeFullRaw(candRaw, maxCount: 3)
                            for w in pSnap.candidates where hasCJK(w) && w.count >= 2 {
                                if !snap.candidates.prefix(2).contains(w) && !secondary.contains(w) {
                                    secondary.append(w)
                                    if secondary.count >= 4 { break }
                                }
                            }
                        }
                    }

                    // 5) 单音节吞并分词探测（如 juanf -> 卷粉）
                    if promoted.isEmpty && !hasSelectedChinesePrefix,
                       let splitInfo = PinyinTouchCorrector.swallowedSplitProbeInfo(rawInput: rawNow, preeditText: snap.preeditText, topCandidate: snap.candidates.first),
                       let tailScalar = splitInfo.tailChar.unicodeScalars.first?.value {
                        guard self.isLatestGeneration(gen) else { restoreIfNeeded(); return }
                        restoreIfNeeded()
                        _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                        _ = self.rimeBridge.processKey(0x27, modifiers: 0)
                        _ = self.rimeBridge.processKey(Int32(tailScalar), modifiers: 0)
                        let probed = self.rimeBridge.fetchCandidates(8).filter { hasCJK($0) && $0.count >= 2 }
                        _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                        _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                        _ = self.rimeBridge.processKey(Int32(tailScalar), modifiers: 0)
                        if !probed.isEmpty {
                            splitProbed = Array(probed.prefix(4))
                            splitSpaced = splitInfo.spacedPinyin
                        }
                    }

                    // 全部探测完毕后仅执行一次无损还原，消除冗余重演
                    restoreIfNeeded()
                }
            }

            DispatchQueue.main.async {
                guard self.isLatestGeneration(gen) else { return }
                self.appliedGeneration = gen
                self.applyRimeSnapshot(
                    snap,
                    correctedCandidates: corrected,
                    promotedCorrections: promoted,
                    secondaryCorrections: secondary,
                    splitProbeCandidates: splitProbed,
                    splitProbeSpacedPinyin: splitSpaced
                )
            }
        }
    }

    @objc private func handleShiftTap() {
        TouchDiagnosticLogger.shared.markFunctionResolved("shift")
        flushAllActiveLetterTouches(reason: "fn_rollover")
        if !isEnglishMode && (!currentPreedit.isEmpty || hasPendingRimeOps) {
            let now = CACurrentMediaTime()
            let isDoubleTap = (now - lastComposeShiftTapTime) < 0.35
            lastComposeShiftTapTime = isDoubleTap ? 0 : now
            let gen = nextGeneration()
            let limit = isCandidatesExpanded ? expandedFetchLimit : 18
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                if self.rimeBridge.isComposing() {
                    if isDoubleTap {
                        // 拼写态 0.35s 内双击分词/Shift 键：直接将当前拼音转为首字母大写英文上屏（如 apple -> Apple）
                        let raw = (self.rimeBridge.rawInput() ?? self.rimeBridge.preeditText() ?? "")
                            .replacingOccurrences(of: " ", with: "")
                            .replacingOccurrences(of: "'", with: "")
                        self.rimeBridge.clearComposition()
                        let capWord = raw.isEmpty ? "" : (raw.prefix(1).uppercased() + raw.dropFirst())
                        DispatchQueue.main.async {
                            guard self.isLatestGeneration(gen) else { return }
                            self.appliedGeneration = gen
                            if !capWord.isEmpty {
                                self.insertTextWithPangu(capWord)
                                self.resetComposingStateOnMain(clearMarkedText: false)
                            } else {
                                self.resetComposingStateOnMain(clearMarkedText: true)
                            }
                        }
                        return
                    }
                    _ = self.rimeBridge.processKey(0x27, modifiers: 0)
                    guard self.isLatestGeneration(gen) else { return }
                    let snap = self.rimeBridge.fetchSnapshot(limit)
                    DispatchQueue.main.async {
                        guard self.isLatestGeneration(gen) else { return }
                        self.appliedGeneration = gen
                        self.applyRimeSnapshot(snap)
                    }
                } else {
                    DispatchQueue.main.async {
                        self.appliedGeneration = gen
                        self.toggleShiftStateOnMain()
                    }
                }
            }
            return
        }
        toggleShiftStateOnMain()
    }

    private func toggleShiftStateOnMain() {
        let now = CACurrentMediaTime()
        switch shiftState {
        case .locked: shiftState = .off
        case .single: shiftState = (now - lastShiftTapTime) < 0.35 ? .locked : .off
        case .off: shiftState = .single
        }
        lastShiftTapTime = now
        refreshShiftAppearance()
        refreshLetterKeyCase()
    }

    @objc private func handleSpaceTap() {
        TouchDiagnosticLogger.shared.markFunctionResolved("space")
        guard !isTrackpadMode else { return }
        flushAllActiveLetterTouches(reason: "fn_rollover")
        undoClearBannerButton.isHidden = true
        deleteConfirmBar.isHidden = true

        if !hasPendingRimeOps && !currentPreedit.isEmpty && !displayCandidates.isEmpty {
            selectCandidate(at: 0)
            return
        }

        currentNextWordSuggestions = []
        clearSelectionReplacement(refreshBar: false)
        clearCommitUndoState(refreshBar: false)

        if isEnglishMode || isSecureField {
            performPlainSpaceOrDoublePeriod()
            return
        }

        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? expandedFetchLimit : 18
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                let rawKey = (self.rimeBridge.rawInput() ?? "").lowercased()
                let blockedSet = BlockedPhraseStore.shared.blockedSet(for: rawKey)
                let userTop = (!self.isSecureField && !rawKey.isEmpty) ? UserPhraseStore.shared.matches(for: rawKey).first(where: { !blockedSet.contains($0) }) : nil
                if let customWord = userTop {
                    self.rimeBridge.clearComposition()
                    DispatchQueue.main.async {
                        guard self.isLatestGeneration(gen) else { return }
                        self.appliedGeneration = gen
                        let insertedCnt = self.insertTextWithPangu(customWord)
                        self.resetComposingStateOnMain(clearMarkedText: false)
                        self.recordCommitUndo(committedText: customWord, insertedCount: insertedCnt, rawPinyin: rawKey)
                        if !self.isSecureField {
                            self.recordBigramTransitionIfNeeded(newWord: customWord)
                            self.currentNextWordSuggestions = self.buildPostCommitSuggestions(after: customWord)
                        }
                        self.refreshTopBarState()
                    }
                } else {
                    let rawBeforeSelect = rawKey
                    let blocked = BlockedPhraseStore.shared.blockedSet(for: rawKey)
                    var targetIdx = 0
                    if !blocked.isEmpty {
                        let cands = self.rimeBridge.fetchCandidates(18)
                        if let validIdx = cands.firstIndex(where: { !blocked.contains($0) }) {
                            targetIdx = validIdx
                        }
                    }
                    _ = self.rimeBridge.selectCandidateGlobal(targetIdx)
                    let snap = self.rimeBridge.fetchSnapshot(limit)
                    DispatchQueue.main.async {
                        guard self.isLatestGeneration(gen) else { return }
                        self.appliedGeneration = gen
                        if self.activeCompositionRaw.isEmpty { self.activeCompositionRaw = rawBeforeSelect }
                        self.applyRimeSnapshot(snap)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.appliedGeneration = gen
                    self.lastSingleCommitWord = ""
                    self.performPlainSpaceOrDoublePeriod()
                }
            }
        }
    }

    private func performPlainSpaceOrDoublePeriod() {
        let now = CACurrentMediaTime()
        if settings.doubleSpacePeriodEnabled && !isSecureField && (now - lastPlainSpaceTime) < 0.35 {
            let before = textDocumentProxy.documentContextBeforeInput ?? ""
            if before.hasSuffix(" ") && before.count >= 2 {
                let prevChar = before[before.index(before.endIndex, offsetBy: -2)]
                let ignoreSet: Set<Character> = [" ", "\n", "。", ".", "，", ",", "？", "?", "！", "!", "；", ";", ":", "/", "@", "-", "_"]
                if !ignoreSet.contains(prevChar) {
                    lastSelfEditTime = CACurrentMediaTime()
                    textDocumentProxy.deleteBackward()
                    textDocumentProxy.insertText(isEnglishMode ? ". " : "。")
                    lastPlainSpaceTime = 0
                    updateEnglishAutoCapIfNeeded()
                    refreshTopBarState()
                    return
                }
            }
        }
        lastPlainSpaceTime = now
        lastSelfEditTime = now
        textDocumentProxy.insertText(" ")
        refreshTopBarState()
        if mode != .pinyin { switchMode(to: .pinyin) }
    }

    @objc private func handleReturnTap() {
        TouchDiagnosticLogger.shared.markFunctionResolved("ret")
        flushAllActiveLetterTouches(reason: "fn_rollover")
        undoClearBannerButton.isHidden = true
        deleteConfirmBar.isHidden = true
        currentNextWordSuggestions = []
        clearSelectionReplacement(refreshBar: false)
        clearCommitUndoState(refreshBar: false)

        if isEnglishMode || isSecureField || (currentPreedit.isEmpty && !hasPendingRimeOps) {
            lastSingleCommitWord = ""
            refreshTopBarState()
            textDocumentProxy.insertText("\n")
            updateEnglishAutoCapIfNeeded()
            return
        }

        let gen = nextGeneration()
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                // 若已选定前半句汉字（如「蓝黄iphone」），优先取 preeditText 保留前半句汉字 + 后半段原英文
                let pre = self.rimeBridge.preeditText() ?? ""
                let hasPreCJK = pre.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
                let raw = (hasPreCJK ? pre : (self.rimeBridge.rawInput() ?? pre))
                    .replacingOccurrences(of: " ", with: "")
                    .replacingOccurrences(of: "'", with: "")
                self.rimeBridge.clearComposition()
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    if !raw.isEmpty {
                        self.insertTextWithPangu(raw)
                        self.resetComposingStateOnMain(clearMarkedText: false)
                    } else {
                        self.resetComposingStateOnMain(clearMarkedText: true)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.appliedGeneration = gen
                    self.lastSingleCommitWord = ""
                    self.textDocumentProxy.insertText("\n")
                }
            }
        }
    }

    private func recordCommitUndo(committedText: String, insertedCount: Int, rawPinyin: String) {
        undoCommitHideTimer?.invalidate()
        undoCommitHideTimer = nil
        guard settings.undoCommitEnabled, !isSecureField, !isEnglishMode,
              !committedText.isEmpty, !rawPinyin.isEmpty else {
            self.lastCommitUndo = nil
            return
        }
        self.lastCommitUndo = CommitUndoInfo(
            committedText: committedText,
            insertedCount: insertedCount,
            rawPinyin: rawPinyin,
            timestamp: CACurrentMediaTime()
        )
        let timeout = settings.undoCommitTimeout
        undoCommitHideTimer = Timer.scheduledTimer(withTimeInterval: timeout, repeats: false) { [weak self] _ in
            self?.clearCommitUndoState(refreshBar: true)
        }
    }

    private func clearCommitUndoState(refreshBar: Bool) {
        undoCommitHideTimer?.invalidate()
        undoCommitHideTimer = nil
        let hadUndo = (self.lastCommitUndo != nil)
        self.lastCommitUndo = nil
        if refreshBar && hadUndo {
            refreshTopBarState()
        }
    }

    private func isCommitUndoActive() -> Bool {
        guard settings.undoCommitEnabled, !isEnglishMode, !isSecureField,
              mode != .numpad, undoClearBannerButton.isHidden,
              currentPreedit.isEmpty, displayCandidates.isEmpty,
              let undo = lastCommitUndo else { return false }
        return (CACurrentMediaTime() - undo.timestamp) <= settings.undoCommitTimeout
    }

    @objc private func handleBackspaceSwipeLeft(_ gesture: UISwipeGestureRecognizer) {
        guard gesture.state == .ended else { return }
        TouchDiagnosticLogger.shared.markFunctionResolved("bksp")
        clearAllActiveLetterTouchesWithoutCommit()
        handleUndoCommitAction()
    }

    @objc private func handleUndoCommitAction() {
        guard settings.undoCommitEnabled, !isEnglishMode, !isSecureField, currentPreedit.isEmpty,
              let undo = lastCommitUndo else { return }
        let elapsed = CACurrentMediaTime() - undo.timestamp
        clearCommitUndoState(refreshBar: false)
        guard elapsed <= settings.undoCommitTimeout else {
            refreshTopBarState()
            return
        }
        let before = textDocumentProxy.documentContextBeforeInput
        let contextMatches = (before == nil || before!.isEmpty || before!.hasSuffix(undo.committedText))
        guard contextMatches else {
            refreshTopBarState()
            return
        }

        triggerFeedback()
        currentNextWordSuggestions = []
        let delCount = max(undo.committedText.count, undo.insertedCount)
        for _ in 0..<delCount { textDocumentProxy.deleteBackward() }

        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? expandedFetchLimit : 18
        let cleanedRaw = undo.rawPinyin.replacingOccurrences(of: " ", with: "")
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            self.rimeBridge.clearComposition()
            for scalar in cleanedRaw.unicodeScalars {
                _ = self.rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
            }
            let snap = self.rimeBridge.fetchSnapshot(limit)
            DispatchQueue.main.async {
                guard self.isLatestGeneration(gen) else { return }
                self.appliedGeneration = gen
                self.applyRimeSnapshot(snap)
            }
        }
    }

    @objc private func handleBackspaceTap() {
        TouchDiagnosticLogger.shared.markFunctionResolved("bksp")
        flushAllActiveLetterTouches(reason: "fn_rollover")
        _ = TouchDiagnosticLogger.shared.recordBackspaceTap()
        undoClearBannerButton.isHidden = true
        deleteConfirmBar.isHidden = true
        // 单点退格永远只删 1 个字，并立即取消撤回胶囊，彻底避免「借词取字」误触
        clearCommitUndoState(refreshBar: false)
        performBackspace()
    }

    private func performBackspace() {
        currentNextWordSuggestions = []
        clearSelectionReplacement(refreshBar: false)
        clearCommitUndoState(refreshBar: false)
        AdaptiveKeyBiasStore.shared.discardLastPending()

        if isEnglishMode || isSecureField {
            lastSingleCommitWord = ""
            refreshTopBarState()
            lastSelfEditTime = CACurrentMediaTime()
            textDocumentProxy.deleteBackward()
            updateEnglishAutoCapIfNeeded()
            return
        }

        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? expandedFetchLimit : 18
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                DispatchQueue.main.async { [weak self] in
                    if self?.touchEvidences.isEmpty == false { self?.touchEvidences.removeLast() }
                }
                _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                guard self.isLatestGeneration(gen) else { return }
                let snap = self.rimeBridge.fetchSnapshot(limit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    self.applyRimeSnapshot(snap)
                }
            } else {
                DispatchQueue.main.async {
                    self.appliedGeneration = gen
                    self.lastSingleCommitWord = ""
                    self.refreshTopBarState()
                    // 正常单字符删除（包括自动补全的成对括号，左右各删一次）
                    self.lastSelfEditTime = CACurrentMediaTime()
                    self.textDocumentProxy.deleteBackward()
                }
            }
        }
    }

    @objc private func handleSymbolTap(_ sender: UIButton) {
        guard let sym = sender.title(for: .normal) else { return }
        insertDirectSymbol(sym, autoReturnToPinyin: true, triggerSound: false)
    }

    private func insertDirectSymbol(_ sym: String, autoReturnToPinyin: Bool = false, triggerSound: Bool = true) {
        clearSelectionReplacement(refreshBar: false)
        undoClearBannerButton.isHidden = true
        deleteConfirmBar.isHidden = true
        currentNextWordSuggestions = []
        clearCommitUndoState(refreshBar: false)
        if triggerSound { triggerFeedback(.regular) }
        lastSingleCommitWord = ""

        let insertFinalSymbol: () -> Void = { [weak self] in
            guard let self = self else { return }
            if self.settings.autoPairPunctuationEnabled, let pair = self.autoPairMap[sym] {
                self.textDocumentProxy.insertText(pair)
                self.textDocumentProxy.adjustTextPosition(byCharacterOffset: -1)
            } else {
                self.insertTextWithPangu(sym)
            }
            self.refreshTopBarState()
            if autoReturnToPinyin && (self.mode == .symbols || self.numberPanelAutoReturnSymbols.contains(sym)) {
                self.switchMode(to: .pinyin)
            }
        }

        if !currentPreedit.isEmpty || hasPendingRimeOps {
            let gen = nextGeneration()
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                var committedParts: [String] = []
                var guardLoops = 0
                // 串行提交完当前全部未上屏组合（防止长句仅提交前半段就插入标点造成串码）
                while self.rimeBridge.isComposing() && guardLoops < 8 {
                    guardLoops += 1
                    _ = self.rimeBridge.selectCandidateGlobal(0)
                    let snap = self.rimeBridge.fetchSnapshot(1)
                    if let c = snap.commitText, !c.isEmpty { committedParts.append(c) }
                    if snap.preeditText.isEmpty { break }
                }
                if self.rimeBridge.isComposing() {
                    let rem = (self.rimeBridge.preeditText() ?? "").replacingOccurrences(of: " ", with: "")
                    if !rem.isEmpty { committedParts.append(rem) }
                    self.rimeBridge.clearComposition()
                }
                let mergedCommit = committedParts.joined()
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    if !mergedCommit.isEmpty {
                        self.insertTextWithPangu(mergedCommit)
                        self.resetComposingStateOnMain(clearMarkedText: false)
                    } else {
                        self.resetComposingStateOnMain(clearMarkedText: true)
                    }
                    insertFinalSymbol()
                }
            }
        } else {
            insertFinalSymbol()
        }
    }

    // MARK: - 主线程应用 Rime 快照 + 自动记忆自造词 + 联想
    private func applyRimeSnapshot(
        _ snap: RimeSnapshot,
        correctedCandidates: [String] = [],
        promotedCorrections: [String] = [],
        secondaryCorrections: [String] = [],
        splitProbeCandidates: [String] = [],
        splitProbeSpacedPinyin: String? = nil
    ) {
        var committedWord: String? = nil
        let rawBeforeClear = activeCompositionRaw.isEmpty ? currentRawInput : activeCompositionRaw

        if let committed = snap.commitText, !committed.isEmpty {
            let insertedCnt = insertTextWithPangu(committed)
            committedWord = committed
            AdaptiveKeyBiasStore.shared.commitPending(isLandscape: view.bounds.width > 500)
            if !isSecureField && !rawBeforeClear.isEmpty {
                recordCommitUndo(committedText: committed, insertedCount: insertedCnt, rawPinyin: rawBeforeClear)
                handleCommittedPhraseLearning(committed: committed)
                recordBigramTransitionIfNeeded(newWord: committed)
            }
        }

        currentPreedit = snap.preeditText
        currentRawInput = snap.rawInput
        currentRimeCandidates = snap.candidates
        let hasSelectedPrefix = currentPreedit.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) }
        // v17 单一数据源：局部选词态强制清空整句纠错缓存，杜绝上轮整句词/纠错词污染剩余片段
        if hasSelectedPrefix {
            currentCorrectedCandidates = []
            currentPromotedCorrections = []
            currentSecondaryCorrections = []
            currentSplitProbeCandidates = []
            currentSplitProbeSpacedPinyin = nil
        } else {
            currentCorrectedCandidates = correctedCandidates
            currentPromotedCorrections = promotedCorrections
            currentSecondaryCorrections = secondaryCorrections
            currentSplitProbeCandidates = splitProbeCandidates
            currentSplitProbeSpacedPinyin = splitProbeSpacedPinyin
        }

        // v17 同步真实编码：未进入局部选词时无条件以 librime 实时 rawInput 覆盖，杜绝中段删字后残留旧快照导致“时光倒流”
        if !currentRawInput.isEmpty {
            if !hasSelectedPrefix || activeCompositionRaw.isEmpty {
                activeCompositionRaw = currentRawInput
                activeCompositionSpaced = currentPreedit
            }
        }

        rebuildDisplayCandidates()

        if currentPreedit.isEmpty {
            syncMarkedTextToHost("", caret: 0)
            activeCompositionRaw = ""
            activeCompositionSpaced = ""
            activeSelectionSteps = 0
            if isCandidatesExpanded { setExpandedCandidates(false) }
            if let word = committedWord, !isSecureField {
                currentNextWordSuggestions = buildPostCommitSuggestions(after: word)
            }
        } else {
            currentNextWordSuggestions = []
            syncMarkedTextToHost(currentPreedit, caret: snap.caretPosition)
            if isCandidatesExpanded {
                let shouldResetFilter = (activeSelectionSteps > 0)
                expandedCandidateView.update(candidates: displayCandidates, activeSyllable: currentSingleSyllableForExpanded(), resetFilter: shouldResetFilter)
            }
        }

        refreshTopBarState()
        refreshShiftAppearance()
        refreshReturnKeyAppearance()
    }


    private func recordBigramTransitionIfNeeded(newWord: String) {
        guard !isSecureField, !isEnglishMode, !newWord.isEmpty else { return }
        let now = CACurrentMediaTime()
        if !lastCommittedWordForBigram.isEmpty && (now - lastCommittedTimeForBigram) <= 8.0 {
            NextWordPredictor.shared.recordTransition(from: lastCommittedWordForBigram, to: newWord)
        }
        lastCommittedWordForBigram = newWord
        lastCommittedTimeForBigram = now
    }

    private func handleCommittedPhraseLearning(committed: String) {
        let now = CACurrentMediaTime()
        let rawToLearn = activeCompositionRaw.isEmpty ? currentRawInput : activeCompositionRaw
        let spacedToLearn = activeCompositionSpaced.isEmpty ? nil : activeCompositionSpaced

        if activeSelectionSteps >= 2 && committed.count >= 2 && !rawToLearn.isEmpty {
            UserPhraseStore.shared.record(pinyin: rawToLearn, spacedPinyin: spacedToLearn, word: committed)
            lastSingleCommitWord = ""; lastSingleCommitPinyin = ""
        } else if committed.count == 1 && !rawToLearn.isEmpty {
            if !lastSingleCommitWord.isEmpty && (now - lastSingleCommitTime) <= 5.0 {
                UserPhraseStore.shared.record(
                    pinyin: lastSingleCommitPinyin + rawToLearn,
                    spacedPinyin: "\(lastSingleCommitPinyin) \(rawToLearn)",
                    word: lastSingleCommitWord + committed
                )
                lastSingleCommitWord = ""; lastSingleCommitPinyin = ""
            } else {
                lastSingleCommitPinyin = rawToLearn; lastSingleCommitWord = committed; lastSingleCommitTime = now
            }
        } else {
            lastSingleCommitWord = ""; lastSingleCommitPinyin = ""
        }

        activeCompositionRaw = ""; activeCompositionSpaced = ""; activeSelectionSteps = 0
        touchEvidences.removeAll()
    }

    private func rebuildDisplayCandidates() {
        let rawKey = (currentRawInput.isEmpty ? currentPreedit : currentRawInput)
            .replacingOccurrences(of: " ", with: "").replacingOccurrences(of: "'", with: "").lowercased()

        let hasSelectedPrefix = currentPreedit.unicodeScalars.contains { $0.value >= 0x4E00 && $0.value <= 0x9FFF }
        // v17 局部选词态禁止整句快捷词/系统短语/自造词跨阶段混入，杜绝展开面板与横排栏脏残留
        currentLexiconMatches = (!rawKey.isEmpty && !hasSelectedPrefix) ? (systemLexiconMap[rawKey] ?? []) : []
        currentUserPhraseMatches = (!rawKey.isEmpty && !hasSelectedPrefix && !isSecureField) ? UserPhraseStore.shared.matches(for: rawKey) : []
        currentDynamicShortcuts = (!rawKey.isEmpty && !hasSelectedPrefix) ? DynamicShortcutProvider.matches(for: rawKey) : []

        let blocked = rawKey.isEmpty ? Set<String>() : BlockedPhraseStore.shared.blockedSet(for: rawKey)
        var seen = Set<String>()
        var entries: [CandidateEntry] = []
        entries.reserveCapacity(currentLexiconMatches.count + currentUserPhraseMatches.count + currentRimeCandidates.count + 6)

        let isValidGlyph: (String) -> Bool = { GlyphRenderabilityFilter.shared.isRenderable($0) }
        let rimeHasCJK = currentRimeCandidates.contains { $0.unicodeScalars.contains { (0x4E00...0x9FFF).contains($0.value) } }

        // 建立文本 -> Rime 真实 0-based 索引映射，确保任何重排/去重后点击与删词都能 100% 透传真实 rimeIndex
        var rimeIndexByText: [String: Int] = [:]
        rimeIndexByText.reserveCapacity(currentRimeCandidates.count)
        for (idx, word) in currentRimeCandidates.enumerated() {
            if rimeIndexByText[word] == nil { rimeIndexByText[word] = idx }
        }

        func appendInjected(_ word: String, isSplitProbe: Bool = false, isUserPhrase: Bool = false, isEmojiOrShortcut: Bool = false) {
            guard !blocked.contains(word), isValidGlyph(word), seen.insert(word).inserted else { return }
            if !isEmojiOrShortcut, let rIdx = rimeIndexByText[word] {
                entries.append(CandidateEntry(text: word, origin: .rime(index: rIdx)))
            } else {
                entries.append(CandidateEntry(text: word, origin: .frontInjected(isSplitProbe: isSplitProbe, isUserPhrase: isUserPhrase, isEmojiOrShortcut: isEmojiOrShortcut)))
            }
        }

        for item in currentLexiconMatches { appendInjected(item) }
        for item in currentUserPhraseMatches { appendInjected(item, isUserPhrase: true) }
        if !hasSelectedPrefix {
            for item in currentPromotedCorrections { appendInjected(item) }
            if !rimeHasCJK {
                for item in currentCorrectedCandidates { appendInjected(item) }
            }
        }
        for (rIdx, item) in currentRimeCandidates.enumerated() where !blocked.contains(item) && isValidGlyph(item) && seen.insert(item).inserted {
            entries.append(CandidateEntry(text: item, origin: .rime(index: rIdx)))
        }
        if !hasSelectedPrefix && rimeHasCJK {
            for item in currentCorrectedCandidates { appendInjected(item) }
        }

        // 备选纠错与单音节吞并分词探测统一插至第 2 位起（仅整句未局部选词时）
        if !hasSelectedPrefix {
            var secEntries: [CandidateEntry] = []
            for item in currentSecondaryCorrections where !blocked.contains(item) && isValidGlyph(item) && seen.insert(item).inserted {
                if let rIdx = rimeIndexByText[item] {
                    secEntries.append(CandidateEntry(text: item, origin: .rime(index: rIdx)))
                } else {
                    secEntries.append(CandidateEntry(text: item, origin: .frontInjected(isSplitProbe: false, isUserPhrase: false, isEmojiOrShortcut: false)))
                }
            }
            for item in currentSplitProbeCandidates where !blocked.contains(item) && isValidGlyph(item) && seen.insert(item).inserted {
                if let rIdx = rimeIndexByText[item] {
                    secEntries.append(CandidateEntry(text: item, origin: .rime(index: rIdx)))
                } else {
                    secEntries.append(CandidateEntry(text: item, origin: .frontInjected(isSplitProbe: true, isUserPhrase: false, isEmojiOrShortcut: false)))
                }
            }
            if !secEntries.isEmpty {
                entries.insert(contentsOf: secEntries, at: min(1, entries.count))
            }
        }

        if !currentDynamicShortcuts.isEmpty {
            let shortcutEntries = currentDynamicShortcuts
                .filter { seen.insert($0).inserted }
                .map { CandidateEntry(text: $0, origin: .frontInjected(isSplitProbe: false, isUserPhrase: false, isEmojiOrShortcut: true)) }
            if !shortcutEntries.isEmpty {
                entries.insert(contentsOf: shortcutEntries, at: min(1, entries.count))
            }
        }

        // 上下文 Bigram 轻量提权（保持条目携带的原始 rimeIndex 同步移动，绝不错位）
        if !hasSelectedPrefix && entries.count >= 2
            && !isSecureField && !isEnglishMode && settings.nextWordPredictionEnabled
            && !lastCommittedWordForBigram.isEmpty
            && (CACurrentMediaTime() - lastCommittedTimeForBigram) <= 8.0
            && currentLexiconMatches.isEmpty && currentUserPhraseMatches.isEmpty && currentPromotedCorrections.isEmpty {
            let ctxPreds = NextWordPredictor.shared.predictions(after: lastCommittedWordForBigram)
            if !ctxPreds.isEmpty {
                let searchLimit = min(8, entries.count)
                if searchLimit > 1, let hitIdx = (1..<searchLimit).first(where: { ctxPreds.contains(entries[$0].text) }) {
                    let moved = entries.remove(at: hitIdx)
                    entries.insert(moved, at: 0)
                }
            }
        }

        if !hasSelectedPrefix && settings.emojiSuggestionEnabled, let firstWord = entries.first?.text {
            currentEmojiMatches = Array(
                EmojiLookup.shared.emojis(for: firstWord, allowTailFallback: true, limit: 2)
                    .filter { !seen.contains($0) && isValidGlyph($0) }
                    .prefix(2)
            )
            if !currentEmojiMatches.isEmpty {
                let emojiEntries = currentEmojiMatches.map {
                    CandidateEntry(text: $0, origin: .frontInjected(isSplitProbe: false, isUserPhrase: false, isEmojiOrShortcut: true))
                }
                entries.insert(contentsOf: emojiEntries, at: min(1, entries.count))
            }
        } else {
            currentEmojiMatches = []
        }

        displayEntries = entries
        displayCandidates = entries.map { $0.text }
    }

    /// v17.1 上屏后联想词构建：保留二元文字联想，并在第 2 位（或无文字联想时的第 1 位）自动挂接关联 Emoji
    private func buildPostCommitSuggestions(after word: String) -> [String] {
        guard !isSecureField, !isEnglishMode, !word.isEmpty else {
            postCommitEmojiSet.removeAll()
            return []
        }
        var result: [String] = settings.nextWordPredictionEnabled
            ? NextWordPredictor.shared.predictions(after: word)
            : []
        if settings.emojiSuggestionEnabled {
            let emojis = EmojiLookup.shared.emojis(for: word, allowTailFallback: true, limit: 2)
                .filter { GlyphRenderabilityFilter.shared.isRenderable($0) && !result.contains($0) }
            postCommitEmojiSet = Set(emojis)
            if !emojis.isEmpty {
                let insertPos = min(1, result.count)
                result.insert(contentsOf: emojis, at: insertPos)
            }
        } else {
            postCommitEmojiSet.removeAll()
        }
        return result
    }

    private func resetComposingStateOnMain(clearMarkedText: Bool = true) {
        if clearMarkedText {
            syncMarkedTextToHost("", caret: 0)
        } else {
            lastSentMarkedPreedit = ""
            lastSentMarkedCaret = 0
        }
        currentPreedit = ""; currentRawInput = ""
        currentLexiconMatches = []; currentUserPhraseMatches = []; currentDynamicShortcuts = []
        currentRimeCandidates = []; currentCorrectedCandidates = []; currentPromotedCorrections = []
        currentSecondaryCorrections = []; currentSplitProbeCandidates = []; currentSplitProbeSpacedPinyin = nil
        currentEmojiMatches = []; displayEntries = []; displayCandidates = []
        activeCompositionRaw = ""; activeCompositionSpaced = ""; activeSelectionSteps = 0
        touchEvidences.removeAll()
        if isCandidatesExpanded { setExpandedCandidates(false) }
        refreshTopBarState()
        refreshShiftAppearance()
        refreshReturnKeyAppearance()
    }

    private func clearComposingUI() {
        let gen = nextGeneration()
        rimeQueue.async { [weak self] in
            self?.rimeBridge.clearComposition()
            DispatchQueue.main.async {
                guard let self = self, self.isLatestGeneration(gen) else { return }
                self.appliedGeneration = gen
                self.resetComposingStateOnMain()
            }
        }
    }

    // MARK: - v17.3 选区反查同音/近音替换（方案 A）
    private func clearSelectionReplacement(refreshBar: Bool) {
        let hadAny = !activeSelectionTarget.isEmpty || !selectionReplacementCandidates.isEmpty
        selectionLookupGeneration &+= 1
        activeSelectionTarget = ""
        selectionReplacementCandidates = []
        if refreshBar && hadAny {
            refreshTopBarState()
        }
    }

    private func updateSelectionHomophoneIfNeeded() {
        guard settings.selectionHomophoneEnabled,
              !isSecureField,
              !isEnglishMode,
              mode == .pinyin,
              currentPreedit.isEmpty,
              !hasPendingRimeOps,
              !isCandidatesExpanded else {
            if !selectionReplacementCandidates.isEmpty || !activeSelectionTarget.isEmpty {
                clearSelectionReplacement(refreshBar: currentPreedit.isEmpty)
            }
            return
        }

        let selected = textDocumentProxy.selectedText ?? ""
        guard SelectionHomophoneHelper.isEligibleChineseSelection(selected) else {
            clearSelectionReplacement(refreshBar: true)
            return
        }

        if selected == activeSelectionTarget && !selectionReplacementCandidates.isEmpty {
            return
        }

        activeSelectionTarget = selected
        selectionLookupGeneration &+= 1
        let lookupGen = selectionLookupGeneration
        let targetLen = selected.count
        let queries = SelectionHomophoneHelper.buildQueries(for: selected, fuzzyAlreadyEnabled: settings.fuzzyPinyinEnabled)
        guard !queries.isEmpty else {
            clearSelectionReplacement(refreshBar: true)
            return
        }

        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            guard !self.rimeBridge.isComposing() else { return }

            var exactLenMatches: [String] = []
            var otherLenMatches: [String] = []
            var seen = Set<String>([selected])

            for (qIdx, query) in queries.enumerated() {
                self.rimeBridge.clearComposition()
                for scalar in query.unicodeScalars {
                    _ = self.rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
                }
                let fetchLimit = (qIdx == 0) ? 28 : 10
                let snap = self.rimeBridge.fetchSnapshot(fetchLimit)
                for cand in snap.candidates {
                    guard cand.unicodeScalars.contains(where: { (0x4E00...0x9FFF).contains($0.value) }),
                          seen.insert(cand).inserted else { continue }
                    if cand.count == targetLen {
                        exactLenMatches.append(cand)
                    } else if qIdx == 0 && otherLenMatches.count < 8 {
                        otherLenMatches.append(cand)
                    }
                }
            }
            self.rimeBridge.clearComposition()

            let merged = Array((exactLenMatches + otherLenMatches).prefix(48))
            DispatchQueue.main.async {
                guard lookupGen == self.selectionLookupGeneration,
                      self.currentPreedit.isEmpty,
                      (self.textDocumentProxy.selectedText ?? "") == selected else { return }
                let renderable = merged.filter { GlyphRenderabilityFilter.shared.isRenderable($0) }
                self.selectionReplacementCandidates = renderable
                self.refreshTopBarState()
            }
        }
    }

    private func selectCandidate(at index: Int) {
        deleteConfirmBar.isHidden = true

        // v17.3 选区同音/近音原地替换：直接用 insertText 覆盖高亮选区，不污染 Bigram 词频
        if currentPreedit.isEmpty && !selectionReplacementCandidates.isEmpty {
            guard index >= 0 && index < selectionReplacementCandidates.count else { return }
            let replacement = selectionReplacementCandidates[index]
            clearSelectionReplacement(refreshBar: false)
            clearCommitUndoState(refreshBar: false)
            triggerFeedback()
            lastSelfEditTime = CACurrentMediaTime()
            textDocumentProxy.insertText(replacement)
            if isCandidatesExpanded { setExpandedCandidates(false) }
            refreshTopBarState()
            return
        }

        if currentPreedit.isEmpty && !currentNextWordSuggestions.isEmpty {
            guard index >= 0 && index < currentNextWordSuggestions.count else { return }
            clearCommitUndoState(refreshBar: false)
            triggerFeedback()
            let word = currentNextWordSuggestions[index]
            let isPostCommitEmoji = postCommitEmojiSet.contains(word)
            insertTextWithPangu(word)
            if isPostCommitEmoji {
                // 点选上屏后的关联 Emoji：不污染 Bigram 词频，点完自动收起联想栏
                currentNextWordSuggestions = []
                postCommitEmojiSet.removeAll()
            } else {
                if !isSecureField { recordBigramTransitionIfNeeded(newWord: word) }
                currentNextWordSuggestions = buildPostCommitSuggestions(after: word)
            }
            refreshTopBarState()
            return
        }

        guard index >= 0 && index < displayEntries.count else { return }
        triggerFeedback()

        let entry = displayEntries[index]
        let selectedWord = entry.text

        switch entry.origin {
        case .frontInjected(let isSplitProbeWord, let isUserPhrase, _):
            let selectedPrefixCJK: String = {
                var prefix = ""
                for ch in currentPreedit {
                    if ch.unicodeScalars.allSatisfy({ (0x4E00...0x9FFF).contains($0.value) }) {
                        prefix.append(ch)
                    } else if ch == " " || ch == "'" {
                        continue
                    } else {
                        break
                    }
                }
                return prefix
            }()
            let finalCommitWord = (!selectedPrefixCJK.isEmpty && !selectedWord.hasPrefix(selectedPrefixCJK))
                ? (selectedPrefixCJK + selectedWord)
                : selectedWord

            let rawKey = activeCompositionRaw.isEmpty ? currentRawInput : activeCompositionRaw
            if !isSecureField && !rawKey.isEmpty {
                if isSplitProbeWord {
                    UserPhraseStore.shared.record(pinyin: rawKey, spacedPinyin: currentSplitProbeSpacedPinyin, word: finalCommitWord)
                } else if isUserPhrase {
                    UserPhraseStore.shared.record(pinyin: rawKey, word: finalCommitWord)
                }
            }
            let gen = nextGeneration()
            rimeQueue.async { [weak self] in
                self?.rimeBridge.clearComposition()
                DispatchQueue.main.async {
                    guard let self = self, self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    let insertedCnt = self.insertTextWithPangu(finalCommitWord)
                    self.resetComposingStateOnMain(clearMarkedText: false)
                    AdaptiveKeyBiasStore.shared.commitPending(isLandscape: self.view.bounds.width > 500)
                    if !self.isSecureField && !rawKey.isEmpty {
                        self.recordCommitUndo(committedText: finalCommitWord, insertedCount: insertedCnt, rawPinyin: rawKey)
                    }
                    if !self.isSecureField {
                        self.recordBigramTransitionIfNeeded(newWord: finalCommitWord)
                        self.currentNextWordSuggestions = self.buildPostCommitSuggestions(after: finalCommitWord)
                    }
                    self.refreshTopBarState()
                }
            }

        case .rime(let rimeIndex):
            if activeCompositionRaw.isEmpty {
                activeCompositionRaw = currentRawInput
                activeCompositionSpaced = currentPreedit
            }
            activeSelectionSteps += 1

            let gen = nextGeneration()
            let limit = isCandidatesExpanded ? expandedFetchLimit : 18
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                _ = self.rimeBridge.selectCandidateGlobal(rimeIndex)
                let snap = self.rimeBridge.fetchSnapshot(limit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    // v17：严禁在局部选词后向 librime 发送 0xFF08 重演尾码；直接应用引擎真实快照并重置旧候选残留
                    self.applyRimeSnapshot(snap)
                }
            }
        }
    }

    private func refreshTopBarState() {
        settingsBadgeDot?.isHidden = !TouchDiagnosticLogger.shared.shouldShowFullReminder
        if isCandidatesExpanded {
            topBar.isHidden = true
            return
        }
        topBar.isHidden = false

        if mode == .numpad {
            numpadTopBar.isHidden = false
            candidateBar.isHidden = true
            pasteBannerButton.isHidden = true
            pasteBigBangButton.isHidden = true
            pasteLeftDivider.isHidden = true
            pasteRightDivider.isHidden = true
            clipboardEntryButton.isHidden = true
            undoClearBannerButton.isHidden = true
            undoCommitBannerButton.isHidden = true
            undoCommitDivider.isHidden = true
            candidateBarLeadingConstraint.constant = 0
            candidateBarTrailingConstraint.constant = 0
            return
        }
        numpadTopBar.isHidden = true

        let isComposing = !currentPreedit.isEmpty || !displayCandidates.isEmpty
        if isComposing {
            pasteBannerButton.isHidden = true
            pasteBigBangButton.isHidden = true
            pasteLeftDivider.isHidden = true
            pasteRightDivider.isHidden = true
            clipboardEntryButton.isHidden = true
            undoClearBannerButton.isHidden = true
            undoCommitBannerButton.isHidden = true
            undoCommitDivider.isHidden = true
            candidateBarLeadingConstraint.constant = 0
            candidateBarTrailingConstraint.constant = 0
            candidateBar.isHidden = false
            candidateBar.update(candidates: displayCandidates, showExpandArrow: true, highlightFirst: true)
        } else if !undoClearBannerButton.isHidden {
            candidateBar.isHidden = true
            pasteBannerButton.isHidden = true
            pasteBigBangButton.isHidden = true
            pasteLeftDivider.isHidden = true
            pasteRightDivider.isHidden = true
            clipboardEntryButton.isHidden = true
            undoCommitBannerButton.isHidden = true
            undoCommitDivider.isHidden = true
            candidateBarLeadingConstraint.constant = 0
            candidateBarTrailingConstraint.constant = 0
        } else if !selectionReplacementCandidates.isEmpty && !isSecureField && !isEnglishMode {
            pasteBannerButton.isHidden = true
            pasteBigBangButton.isHidden = true
            pasteLeftDivider.isHidden = true
            pasteRightDivider.isHidden = true
            clipboardEntryButton.isHidden = true
            undoCommitBannerButton.isHidden = true
            undoCommitDivider.isHidden = true
            candidateBarLeadingConstraint.constant = 0
            candidateBarTrailingConstraint.constant = 0
            candidateBar.isHidden = false
            candidateBar.update(candidates: selectionReplacementCandidates, showExpandArrow: true, highlightFirst: true)
        } else if !currentNextWordSuggestions.isEmpty && !isSecureField && !isEnglishMode {
            pasteBannerButton.isHidden = true
            pasteBigBangButton.isHidden = true
            pasteLeftDivider.isHidden = true
            pasteRightDivider.isHidden = true
            clipboardEntryButton.isHidden = true
            let showUndoPill = isCommitUndoActive()
            undoCommitBannerButton.isHidden = !showUndoPill
            undoCommitDivider.isHidden = !showUndoPill
            candidateBarLeadingConstraint.constant = 0
            let pillW: CGFloat = settings.undoCommitPillCompact ? 58 : 92
            candidateBarTrailingConstraint.constant = showUndoPill ? -(pillW + 16) : 0
            candidateBar.isHidden = false
            candidateBar.update(candidates: currentNextWordSuggestions, showExpandArrow: false, highlightFirst: false)
        } else {
            let showUndoPill = isCommitUndoActive()
            undoCommitBannerButton.isHidden = !showUndoPill
            undoCommitDivider.isHidden = true
            candidateBarLeadingConstraint.constant = 0
            candidateBarTrailingConstraint.constant = 0
            candidateBar.isHidden = true
            // 撤回胶囊短暂显示在右侧时临时让位剪贴板图标，避免重叠
            clipboardEntryButton.isHidden = isSecureField || showUndoPill
            updatePasteBannerVisibility()
            settingsBadgeDot?.isHidden = !TouchDiagnosticLogger.shared.shouldShowFullReminder
        }
    }

    private func refreshShiftAppearance() {
        let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: .regular)
        if !isEnglishMode && !currentPreedit.isEmpty {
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
        case .single:
            shiftKeyButton.setImage(UIImage(systemName: "shift.fill", withConfiguration: cfg), for: .normal)
            shiftKeyButton.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.55, alpha: 1) : .white }
        case .locked:
            shiftKeyButton.setImage(UIImage(systemName: "capslock.fill", withConfiguration: cfg), for: .normal)
            shiftKeyButton.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.55, alpha: 1) : .white }
        }
        shiftKeyButton.tintColor = .label
    }

    /// 拼音输入过程中，确认键切换为 iOS 原生蓝底白色向上箭头 (arrow.up)
    private func refreshReturnKeyAppearance() {
        let isPinyinComposing = !isEnglishMode && !isSecureField && (!currentPreedit.isEmpty || !displayCandidates.isEmpty)
        if isPinyinComposing {
            let cfg = UIImage.SymbolConfiguration(pointSize: 19, weight: .semibold)
            let arrowImg = UIImage(systemName: "arrow.up", withConfiguration: cfg)
            for btn in returnKeyButtons {
                btn.setTitle(nil, for: .normal)
                btn.setImage(arrowImg, for: .normal)
                btn.tintColor = .white
                btn.backgroundColor = .systemBlue
            }
            return
        }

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
            btn.setImage(nil, for: .normal)
            btn.setTitle(title, for: .normal)
            btn.backgroundColor = isBlue ? .systemBlue : functionKeyBackgroundColor()
            btn.setTitleColor(isBlue ? .white : .label, for: .normal)
            btn.tintColor = isBlue ? .white : .label
        }
    }

    // MARK: - 剪贴板实时感知（v17.2 持久化 TTL 保留 + 点一次即消 + 跨聊天不丢失 + 0.8s 轻量轮询适配 Lovox）
    private func effectiveQuickPasteTTL(isOTP: Bool) -> TimeInterval {
        let configured = settings.quickPasteRetentionSeconds
        return isOTP ? min(60.0, configured) : configured
    }

    private func startPasteboardPolling() {
        stopPasteboardPolling()
        let timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            guard self.hasFullAccess,
                  !self.isSecureField,
                  self.currentPreedit.isEmpty,
                  !self.isCandidatesExpanded,
                  self.settingsOverlay.isHidden,
                  self.swipeSymbolEditor.isHidden,
                  self.clipboardOverlay.isHidden,
                  self.bigBangOverlay.isHidden else { return }

            let count = UIPasteboard.general.changeCount
            // 1) 若当前已有待粘贴横幅，检查是否超过保留时长（默认 60 秒），超时自动消失（已保留在剪贴板历史中）
            if self.pendingPasteBannerText != nil && self.pendingPasteboardChangeCount == count {
                let firstSeen = self.settings.lastSeenPasteboardTimestamp
                let ttl = self.effectiveQuickPasteTTL(isOTP: self.pendingPasteVerifiedCode != nil)
                if firstSeen > 0 && (Date().timeIntervalSince1970 - firstSeen) >= ttl {
                    self.dismissPasteBannerIfNeeded()
                    self.refreshTopBarState()
                    return
                }
            }

            // 2) 后台检测到外部 App（如 Lovox）写入新文本：清掉旧联想并立即弹出快捷粘贴横幅
            if count != self.pendingPasteboardChangeCount && count != self.settings.lastDismissedPasteboardChangeCount {
                if !self.currentNextWordSuggestions.isEmpty {
                    self.currentNextWordSuggestions = []
                    self.postCommitEmojiSet.removeAll()
                }
                self.checkPasteboardOnAppear()
                self.refreshTopBarState()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        pasteboardPollTimer = timer
    }

    private func stopPasteboardPolling() {
        pasteboardPollTimer?.invalidate()
        pasteboardPollTimer = nil
    }

    private func checkPasteboardOnAppear() {
        guard hasFullAccess, !isSecureField else {
            pendingPasteBannerText = nil
            pendingPasteVerifiedCode = nil
            pendingPasteboardChangeCount = -1
            updatePasteBannerVisibility()
            return
        }
        let pb = UIPasteboard.general
        let count = pb.changeCount

        if count == settings.lastDismissedPasteboardChangeCount {
            pendingPasteBannerText = nil
            pendingPasteVerifiedCode = nil
            pendingPasteboardChangeCount = -1
            updatePasteBannerVisibility()
            return
        }

        let now = Date().timeIntervalSince1970
        let isBrandNewCount = (count != settings.lastSeenPasteboardChangeCount)
        if isBrandNewCount {
            settings.lastSeenPasteboardChangeCount = count
            settings.lastSeenPasteboardTimestamp = now
        }
        let elapsed = max(0, now - settings.lastSeenPasteboardTimestamp)

        // 若该条剪贴板已超过设定的快捷粘贴保留时长，则不再弹出顶栏横幅（但普通文本已保存在剪贴板历史中）
        if !isBrandNewCount && elapsed >= settings.quickPasteRetentionSeconds {
            settings.lastDismissedPasteboardChangeCount = count
            pendingPasteBannerText = nil
            pendingPasteVerifiedCode = nil
            pendingPasteboardChangeCount = -1
            updatePasteBannerVisibility()
            return
        }

        if count != pendingPasteboardChangeCount {
            // v17 剪贴板隐私防线：拦截 Bitwarden / 1Password / 系统钥匙串等密码管理器隐私标记
            let sensitiveUTIs: Set<String> = [
                "org.nspasteboard.ConcealedType",
                "org.nspasteboard.TransientType",
                "org.nspasteboard.AutoGeneratedType",
                "com.agilebits.onepassword"
            ]
            let hasSensitive = (pb.types(forItemSet: nil) ?? []).contains { itemTypes in
                itemTypes.contains { sensitiveUTIs.contains($0) }
            }
            if hasSensitive {
                pendingPasteBannerText = nil
                pendingPasteVerifiedCode = nil
                pendingPasteboardChangeCount = count
                settings.lastDismissedPasteboardChangeCount = count
                updatePasteBannerVisibility()
                return
            }

            if pb.hasStrings, let str = pb.string, !str.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                let otp = VerificationCodeDetector.extractCode(from: str)
                let ttl = effectiveQuickPasteTTL(isOTP: otp != nil)
                if !isBrandNewCount && elapsed >= ttl {
                    settings.lastDismissedPasteboardChangeCount = count
                    pendingPasteBannerText = nil
                    pendingPasteVerifiedCode = nil
                    pendingPasteboardChangeCount = -1
                    updatePasteBannerVisibility()
                    return
                }
                // 短信验证码仅作临时横幅展示，严禁写入 20 条持久化历史；普通文本自动保留在剪贴板历史中
                if otp == nil {
                    ClipboardStore.shared.add(str)
                }
                pendingPasteBannerText = str
                pendingPasteVerifiedCode = otp
                pendingPasteboardChangeCount = count
            } else {
                pendingPasteBannerText = nil
                pendingPasteVerifiedCode = nil
                pendingPasteboardChangeCount = -1
                settings.lastDismissedPasteboardChangeCount = count
            }
        }
        updatePasteBannerVisibility()
    }

    private func updatePasteBannerVisibility() {
        let shouldShow = !isSecureField
            && mode != .numpad
            && undoClearBannerButton.isHidden
            && currentPreedit.isEmpty
            && displayCandidates.isEmpty
            && currentNextWordSuggestions.isEmpty
            && (pendingPasteBannerText != nil)

        guard shouldShow, let text = pendingPasteBannerText else {
            pasteBannerButton.isHidden = true
            pasteBigBangButton.isHidden = true
            pasteLeftDivider.isHidden = true
            pasteRightDivider.isHidden = true
            // 无快捷粘贴时，剪贴板按钮回归最右侧
            if !clipboardTrailingConstraint.isActive {
                clipboardLeadingConstraint.isActive = false
                clipboardTrailingConstraint.isActive = true
                topBar.layoutIfNeeded()
            }
            return
        }

        if let code = pendingPasteVerifiedCode {
            pastePreviewLabel.text = "粘贴验证码：\(code)"
            pasteSubLabel.text = "轻点一键填入数字"
        } else {
            pastePreviewLabel.text = text.replacingOccurrences(of: "\n", with: " ")
            pasteSubLabel.text = "轻点粘贴"
        }

        pasteBannerButton.isHidden = false
        pasteBigBangButton.isHidden = false
        pasteLeftDivider.isHidden = false
        pasteRightDivider.isHidden = false
        // 有快捷粘贴时，剪贴板按钮自动移至最左侧，大爆炸展开箭头占最右侧
        if !clipboardLeadingConstraint.isActive {
            clipboardTrailingConstraint.isActive = false
            clipboardLeadingConstraint.isActive = true
            topBar.layoutIfNeeded()
        }
    }

    private func dismissPasteBannerIfNeeded() {
        guard pendingPasteBannerText != nil else { return }
        if pendingPasteboardChangeCount != -1 {
            settings.lastDismissedPasteboardChangeCount = pendingPasteboardChangeCount
        } else if hasFullAccess {
            settings.lastDismissedPasteboardChangeCount = UIPasteboard.general.changeCount
        }
        pendingPasteBannerText = nil
        pendingPasteVerifiedCode = nil
        pendingPasteboardChangeCount = -1
        updatePasteBannerVisibility()
    }

    @objc private func handlePasteBannerTouchDown() {
        pasteBannerButton.backgroundColor = UIColor.label.withAlphaComponent(0.06)
        triggerFeedback(.regular)
    }

    @objc private func handlePasteBannerTouchCancel() {
        pasteBannerButton.backgroundColor = UIColor(white: 0.0, alpha: 0.001)
    }

    @objc private func handlePasteBannerTap() {
        pasteBannerButton.backgroundColor = UIColor(white: 0.0, alpha: 0.001)
        guard let rawText = pendingPasteBannerText else { return }
        let toInsert = pendingPasteVerifiedCode ?? rawText
        textDocumentProxy.insertText(toInsert)
        dismissPasteBannerIfNeeded()
    }

    // MARK: - 面板切换
    private func switchMode(to newMode: KeyboardMode) {
        // v17 切换至数字/符号/九宫格前自动收口未上屏拼音，防止切回拼音后残码拼接
        if newMode != .pinyin && (!currentPreedit.isEmpty || hasPendingRimeOps) {
            let gen = nextGeneration()
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                let pre = (self.rimeBridge.preeditText() ?? "")
                    .replacingOccurrences(of: " ", with: "")
                    .replacingOccurrences(of: "'", with: "")
                self.rimeBridge.clearComposition()
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.appliedGeneration = gen
                    if !pre.isEmpty {
                        self.insertTextWithPangu(pre)
                        self.resetComposingStateOnMain(clearMarkedText: false)
                    } else {
                        self.resetComposingStateOnMain(clearMarkedText: true)
                    }
                }
            }
        }
        mode = newMode
        pinyinPanel.isHidden = (newMode != .pinyin)
        numberPanel.isHidden = (newMode != .numbers)
        symbolPanel.isHidden = (newMode != .symbols)
        numpadPanel.isHidden = (newMode != .numpad)
        updateAdaptiveLayoutMetrics()
        refreshTopBarState()
    }

    @objc private func switchToPinyin() { TouchDiagnosticLogger.shared.markFunctionResolved("123"); switchMode(to: .pinyin) }
    @objc private func switchToNumbers() { TouchDiagnosticLogger.shared.markFunctionResolved("123"); switchMode(to: .numbers) }
    @objc private func switchToSymbols() { TouchDiagnosticLogger.shared.markFunctionResolved("123"); switchMode(to: .symbols) }

    // MARK: - 内置设置面板（长按 123 呼出）
    private func setupSettingsOverlay() {
        settingsOverlay.backgroundColor = .clear
        let settingsBlur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterial))
        settingsBlur.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        settingsBlur.frame = settingsOverlay.bounds
        settingsOverlay.addSubview(settingsBlur)
        settingsOverlay.isHidden = true
        settingsOverlay.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(settingsOverlay)

        NSLayoutConstraint.activate([
            settingsOverlay.topAnchor.constraint(equalTo: view.topAnchor), settingsOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            settingsOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor), settingsOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        let header = UIStackView()
        header.axis = .horizontal; header.translatesAutoresizingMaskIntoConstraints = false
        let titleLbl = UILabel()
        titleLbl.text = "键盘设置（长按 123 呼出）"
        titleLbl.font = .systemFont(ofSize: 15, weight: .semibold)
        let closeBtn = UIButton(type: .system)
        closeBtn.setTitle("完成", for: .normal)
        closeBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        closeBtn.addTarget(self, action: #selector(closeSettings), for: .touchUpInside)
        header.addArrangedSubview(titleLbl); header.addArrangedSubview(closeBtn)
        settingsOverlay.addSubview(header)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        settingsOverlay.addSubview(scroll)

        let stack = UIStackView()
        stack.axis = .vertical; stack.spacing = 9; stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        let (fuzzyRow, fuzzySw) = makeToggleRow("模糊音（白霜模糊音方案）", isOn: settings.fuzzyPinyinEnabled, action: #selector(toggleFuzzy(_:)))
        fuzzySwitchControl = fuzzySw
        stack.addArrangedSubview(fuzzyRow)
        stack.addArrangedSubview(makeToggleRow("音节态动态热区（自适应偏置）", isOn: settings.dynamicHitboxEnabled, action: #selector(toggleDynamic(_:))).row)
        stack.addArrangedSubview(makeToggleRow("通用音节单步纠错（不改原码）", isOn: settings.adjacentCorrectionEnabled, action: #selector(toggleAdjacent(_:))).row)
        stack.addArrangedSubview(makeToggleRow("首键不参与纠错", isOn: settings.skipFirstKeyCorrection, action: #selector(toggleSkipFirst(_:))).row)
        stack.addArrangedSubview(makeToggleRow("双击空格自动出句号", isOn: settings.doubleSpacePeriodEnabled, action: #selector(toggleDoubleSpacePeriod(_:))).row)
        stack.addArrangedSubview(makeToggleRow("中英/数字混排自动空格（盘古之白）", isOn: settings.panguSpacingEnabled, action: #selector(togglePangu(_:))).row)
        stack.addArrangedSubview(makeToggleRow("成对括号自动补全并居中光标", isOn: settings.autoPairPunctuationEnabled, action: #selector(toggleAutoPair(_:))).row)
        stack.addArrangedSubview(makeToggleRow("英文句首自动大写", isOn: settings.autoCapEnglishEnabled, action: #selector(toggleAutoCapEnglish(_:))).row)
        stack.addArrangedSubview(makeToggleRow("Emoji 表情联想（候选第 2 位）", isOn: settings.emojiSuggestionEnabled, action: #selector(toggleEmoji(_:))).row)
        stack.addArrangedSubview(makeToggleRow("上屏后自学习二元联想", isOn: settings.nextWordPredictionEnabled, action: #selector(toggleNextWord(_:))).row)
        stack.addArrangedSubview(makeToggleRow("内嵌拼音（关闭改用顶栏独立拼音条）", isOn: settings.inlinePreeditEnabled, action: #selector(toggleInlinePreedit(_:))).row)
        stack.addArrangedSubview(makeToggleRow("选区反查同音/近音替换（1~6字）", isOn: settings.selectionHomophoneEnabled, action: #selector(toggleSelectionHomophone(_:))).row)

        // 退格撤回已上屏拼音：独立开关 + 时限滑块
        stack.addArrangedSubview(makeToggleRow("上屏撤回原拼音（气泡/退格左滑）", isOn: settings.undoCommitEnabled, action: #selector(toggleUndoCommit(_:))).row)
        let (undoRow, undoLbl, undoSl) = makeSliderRow(
            title: String(format: "撤回有效时限：%.1f 秒", settings.undoCommitTimeout),
            min: 0.5, max: 5.0, value: Float(settings.undoCommitTimeout),
            action: #selector(changeUndoCommitTimeout(_:))
        )
        undoTimeoutLabel = undoLbl
        undoTimeoutSlider = undoSl
        undoSl.isEnabled = settings.undoCommitEnabled
        stack.addArrangedSubview(undoRow)

        let undoSizeRow = UIStackView()
        undoSizeRow.axis = .horizontal; undoSizeRow.alignment = .center
        let undoSizeLbl = UILabel(); undoSizeLbl.text = "撤回气泡大小（右置）"; undoSizeLbl.font = .systemFont(ofSize: 14)
        let undoSizeSeg = UISegmentedControl(items: ["标准", "紧凑"])
        undoSizeSeg.selectedSegmentIndex = settings.undoCommitPillCompact ? 1 : 0
        undoSizeSeg.addTarget(self, action: #selector(changeUndoCommitPillSize(_:)), for: .valueChanged)
        undoSizeRow.addArrangedSubview(undoSizeLbl); undoSizeRow.addArrangedSubview(undoSizeSeg)
        stack.addArrangedSubview(undoSizeRow)

        // v17.2 快捷粘贴保留时长调节（未点粘贴前跨聊天保留，点一次即消且保留在剪贴板历史）
        let pasteTTLRow = UIStackView()
        pasteTTLRow.axis = .horizontal; pasteTTLRow.alignment = .center
        let pasteTTLLbl = UILabel(); pasteTTLLbl.text = "快捷粘贴保留"; pasteTTLLbl.font = .systemFont(ofSize: 14)
        let pasteTTLSeg = UISegmentedControl(items: ["30秒", "1分钟", "3分钟", "5分钟"])
        let curTTL = settings.quickPasteRetentionSeconds
        if curTTL <= 45 { pasteTTLSeg.selectedSegmentIndex = 0 }
        else if curTTL <= 120 { pasteTTLSeg.selectedSegmentIndex = 1 }
        else if curTTL <= 240 { pasteTTLSeg.selectedSegmentIndex = 2 }
        else { pasteTTLSeg.selectedSegmentIndex = 3 }
        pasteTTLSeg.addTarget(self, action: #selector(changeQuickPasteRetention(_:)), for: .valueChanged)
        pasteTTLRow.addArrangedSubview(pasteTTLLbl); pasteTTLRow.addArrangedSubview(pasteTTLSeg)
        stack.addArrangedSubview(pasteTTLRow)

        // 按键上滑输数字/标点开关 + 自定义编辑入口
        stack.addArrangedSubview(makeToggleRow("主面板按键上滑输数字/标点", isOn: settings.swipeUpSymbolEnabled, action: #selector(toggleSwipeUpSymbol(_:))).row)
        let editSwipeBtn = makeSettingsActionButton("编辑 26 键上滑对应符号", action: #selector(handleOpenSwipeSymbolEditor))
        stack.addArrangedSubview(editSwipeBtn)

        // 拼写态音节级光标步进开关
        stack.addArrangedSubview(makeToggleRow("拼写态空格按音节步进移光标", isOn: settings.syllableCursorEnabled, action: #selector(toggleSyllableCursor(_:))).row)
        stack.addArrangedSubview(makeToggleRow("展开面板过滤非本音/偏音字", isOn: settings.filterRareExpandedCharsEnabled, action: #selector(toggleFilterRareExpandedChars(_:))).row)

        // 按键音效四段式选择（纯官方系统通道：无正弦波失真）
        let soundRow = UIStackView()
        soundRow.axis = .horizontal; soundRow.alignment = .center
        let soundLbl = UILabel(); soundLbl.text = "按键音效"; soundLbl.font = .systemFont(ofSize: 14)
        let soundSeg = UISegmentedControl(items: ["关闭", "系统", "清脆", "沉稳"])
        soundSeg.selectedSegmentIndex = min(3, max(0, settings.keySoundMode))
        soundSeg.addTarget(self, action: #selector(changeKeySoundMode(_:)), for: .valueChanged)
        soundRow.addArrangedSubview(soundLbl); soundRow.addArrangedSubview(soundSeg)
        stack.addArrangedSubview(soundRow)

        // 光标滑动速度调节滑块
        let (speedRow, speedLbl, _) = makeSliderRow(
            title: String(format: "光标滑动速度：%.1f 档", settings.cursorMoveSpeed),
            min: 1.0, max: 5.0, value: settings.cursorMoveSpeed,
            action: #selector(changeCursorMoveSpeed(_:))
        )
        cursorSpeedLabel = speedLbl
        stack.addArrangedSubview(speedRow)

        // 震动风格与连续力度滑块（预览与实际打字 100% 统一）
        let hapticRow = UIStackView()
        hapticRow.axis = .horizontal; hapticRow.alignment = .center
        let hapticLbl = UILabel(); hapticLbl.text = "按键震动"; hapticLbl.font = .systemFont(ofSize: 14)
        let hapticSeg = UISegmentedControl(items: ["关闭", "柔和", "清脆"])
        hapticSeg.selectedSegmentIndex = min(2, max(0, settings.hapticStyle))
        hapticSeg.addTarget(self, action: #selector(changeHapticLevel(_:)), for: .valueChanged)
        hapticRow.addArrangedSubview(hapticLbl); hapticRow.addArrangedSubview(hapticSeg)
        stack.addArrangedSubview(hapticRow)

        let (hIntRow, hIntLbl, hIntSl) = makeSliderRow(
            title: String(format: "震动力度：%d%%", Int((settings.hapticIntensity * 100).rounded())),
            min: 0.25, max: 1.0, value: settings.hapticIntensity,
            action: #selector(changeHapticIntensity(_:))
        )
        hapticIntensityLabel = hIntLbl
        hapticIntensitySlider = hIntSl
        hIntSl.isEnabled = (settings.hapticStyle > 0)
        stack.addArrangedSubview(hIntRow)

        // 自适应触控偏移学习开关 + 重置 + 诊断采样开关
        stack.addArrangedSubview(makeToggleRow("自适应触控偏移（上屏确认缓慢学习）", isOn: settings.adaptiveBiasEnabled, action: #selector(toggleAdaptiveBias(_:))).row)
        stack.addArrangedSubview(makeSettingsActionButton("重置自适应触控学习数据", action: #selector(handleResetAdaptiveBias)))
        stack.addArrangedSubview(makeToggleRow("开启触控诊断采样（默认关闭防泄露）", isOn: settings.touchDiagEnabled, action: #selector(toggleTouchDiag(_:))).row)

        // 隐藏底行中/英切换键（123 向右补位，空格位置不变）
        stack.addArrangedSubview(makeToggleRow("隐藏底行「中/英」切换键", isOn: settings.hideLanguageKeyEnabled, action: #selector(toggleHideLanguageKey(_:))).row)

        // 单手模式分段选择
        let oneHandRow = UIStackView()
        oneHandRow.axis = .horizontal; oneHandRow.alignment = .center
        let oneHandLbl = UILabel(); oneHandLbl.text = "单手模式"; oneHandLbl.font = .systemFont(ofSize: 14)
        let seg = UISegmentedControl(items: ["关闭", "左手", "右手"])
        seg.selectedSegmentIndex = min(2, max(0, settings.oneHandedMode))
        seg.addTarget(self, action: #selector(changeOneHandMode(_:)), for: .valueChanged)
        oneHandSegment = seg
        oneHandRow.addArrangedSubview(oneHandLbl); oneHandRow.addArrangedSubview(seg)
        stack.addArrangedSubview(oneHandRow)

        // 触控诊断日志（满 1000 条提醒 + 一键复制导出 + 清空重测）
        let diagRow = UIStackView()
        diagRow.axis = .horizontal; diagRow.spacing = 8; diagRow.distribution = .fillEqually
        let expDiagBtn = makeSettingsActionButton("导出触控日志(0/1000)", action: #selector(handleExportTouchLog))
        let clrDiagBtn = makeSettingsActionButton("清空日志", action: #selector(handleClearTouchLog))
        clrDiagBtn.setTitleColor(.systemRed, for: .normal)
        diagExportButton = expDiagBtn
        diagClearButton = clrDiagBtn
        diagRow.addArrangedSubview(expDiagBtn)
        diagRow.addArrangedSubview(clrDiagBtn)
        stack.addArrangedSubview(diagRow)

        // Rime 原生 userdb.txt 双向无损同步与热重载
        let rimeActionRow = UIStackView()
        rimeActionRow.axis = .horizontal; rimeActionRow.spacing = 8; rimeActionRow.distribution = .fillEqually
        rimeActionRow.addArrangedSubview(makeSettingsActionButton("导出同步快照", action: #selector(handleExportRimeDict)))
        rimeActionRow.addArrangedSubview(makeSettingsActionButton("导入同步快照", action: #selector(handleImportRimeDict)))
        rimeActionRow.addArrangedSubview(makeSettingsActionButton("重载Rime引擎", action: #selector(handleRedeployRime)))
        stack.addArrangedSubview(rimeActionRow)

        settingsStatusLabel.font = .systemFont(ofSize: 12)
        settingsStatusLabel.textColor = .secondaryLabel
        settingsStatusLabel.textAlignment = .center
        settingsStatusLabel.numberOfLines = 2
        settingsStatusLabel.text = "长按候选词可删除词条；数字输入框自动切换九宫格"
        stack.addArrangedSubview(settingsStatusLabel)

        NSLayoutConstraint.activate([
            header.topAnchor.constraint(equalTo: settingsOverlay.topAnchor, constant: 10),
            header.leadingAnchor.constraint(equalTo: settingsOverlay.leadingAnchor, constant: 16),
            header.trailingAnchor.constraint(equalTo: settingsOverlay.trailingAnchor, constant: -16),
            header.heightAnchor.constraint(equalToConstant: 32),

            scroll.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 6),
            scroll.leadingAnchor.constraint(equalTo: settingsOverlay.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: settingsOverlay.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: settingsOverlay.bottomAnchor, constant: -6),

            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 4),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -16)
        ])
    }

    private func makeSettingsActionButton(_ title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        btn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.28, alpha: 1) : .white }
        btn.layer.cornerRadius = 8; btn.layer.cornerCurve = .continuous
        btn.heightAnchor.constraint(equalToConstant: 34).isActive = true
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }

    private func makeToggleRow(_ title: String, isOn: Bool, action: Selector) -> (row: UIStackView, toggle: UISwitch) {
        let row = UIStackView()
        row.axis = .horizontal; row.alignment = .center
        let lbl = UILabel(); lbl.text = title; lbl.font = .systemFont(ofSize: 14)
        let sw = UISwitch(); sw.isOn = isOn; sw.transform = CGAffineTransform(scaleX: 0.84, y: 0.84)
        sw.addTarget(self, action: action, for: .valueChanged)
        row.addArrangedSubview(lbl); row.addArrangedSubview(sw)
        return (row, sw)
    }

    private func makeSliderRow(title: String, min: Float, max: Float, value: Float, action: Selector) -> (row: UIStackView, label: UILabel, slider: UISlider) {
        let vStack = UIStackView()
        vStack.axis = .vertical
        vStack.spacing = 2
        let lbl = UILabel()
        lbl.text = title
        lbl.font = .systemFont(ofSize: 13)
        lbl.textColor = .secondaryLabel
        let slider = UISlider()
        slider.minimumValue = min
        slider.maximumValue = max
        slider.value = value
        slider.addTarget(self, action: action, for: .valueChanged)
        vStack.addArrangedSubview(lbl)
        vStack.addArrangedSubview(slider)
        return (vStack, lbl, slider)
    }

    @objc private func handleOpenSettings(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        TouchDiagnosticLogger.shared.markFunctionResolved("123")
        if settings.hapticLevel > 0 { rigidFeedback.impactOccurred(intensity: 0.65); rigidFeedback.prepare() }
        refreshDiagButtonTitle()
        settingsOverlay.isHidden = false
        view.bringSubviewToFront(settingsOverlay)
        updateAdaptiveLayoutMetrics()
    }

    @objc private func closeSettings() { settingsOverlay.isHidden = true; updateAdaptiveLayoutMetrics() }

    @objc private func toggleFuzzy(_ sender: UISwitch) {
        let targetOn = sender.isOn
        settings.fuzzyPinyinEnabled = targetOn
        let schemaId = targetOn ? "rime_frost_fuzzy" : "rime_frost"
        sender.isEnabled = false
        settingsStatusLabel.text = targetOn ? "正在释放内存并切换模糊音方案..." : "正在切回标准白霜拼音..."

        let gen = nextGeneration()
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            let ok = self.rimeBridge.redeploy(withSchema: schemaId)
            DispatchQueue.main.async {
                self.appliedGeneration = gen
                self.resetComposingStateOnMain()
                sender.isEnabled = true
                if ok {
                    self.settingsStatusLabel.text = targetOn ? "模糊音方案已生效" : "已切回标准白霜拼音"
                } else {
                    self.settings.fuzzyPinyinEnabled = false
                    sender.setOn(false, animated: true)
                    self.settingsStatusLabel.text = "词库包缺少 rime_frost_fuzzy，已自动回退标准方案"
                }
            }
        }
    }

    @objc private func toggleDynamic(_ sender: UISwitch) { settings.dynamicHitboxEnabled = sender.isOn }
    @objc private func toggleAdjacent(_ sender: UISwitch) { settings.adjacentCorrectionEnabled = sender.isOn }
    @objc private func toggleSkipFirst(_ sender: UISwitch) { settings.skipFirstKeyCorrection = sender.isOn }
    @objc private func toggleDoubleSpacePeriod(_ sender: UISwitch) { settings.doubleSpacePeriodEnabled = sender.isOn }
    @objc private func togglePangu(_ sender: UISwitch) { settings.panguSpacingEnabled = sender.isOn }
    @objc private func toggleAutoPair(_ sender: UISwitch) { settings.autoPairPunctuationEnabled = sender.isOn }
    @objc private func toggleAutoCapEnglish(_ sender: UISwitch) { settings.autoCapEnglishEnabled = sender.isOn }
    @objc private func toggleEmoji(_ sender: UISwitch) { settings.emojiSuggestionEnabled = sender.isOn }
    @objc private func toggleNextWord(_ sender: UISwitch) { settings.nextWordPredictionEnabled = sender.isOn }
    @objc private func toggleInlinePreedit(_ sender: UISwitch) {
        settings.inlinePreeditEnabled = sender.isOn
        clearComposingUI()
        updateStandalonePreeditDisplay("", caret: 0)
        updateAdaptiveLayoutMetrics()
        view.setNeedsLayout()
        settingsStatusLabel.text = sender.isOn
            ? "已开启内嵌拼音（原生高亮模式）"
            : "已切换顶栏独立拼音条（纯 insertText，免疫小程序残码）"
    }
    @objc private func toggleSelectionHomophone(_ sender: UISwitch) {
        settings.selectionHomophoneEnabled = sender.isOn
        if !sender.isOn { clearSelectionReplacement(refreshBar: true) }
        settingsStatusLabel.text = sender.isOn
            ? "已开启选区同音/近音替换（选中 1~6 个汉字自动触发）"
            : "已关闭选区同音/近音替换"
    }
    @objc private func toggleHideLanguageKey(_ sender: UISwitch) {
        settings.hideLanguageKeyEnabled = sender.isOn
        if sender.isOn && isEnglishMode && !isSecureField {
            setEnglishMode(false, commitComposing: true)
        }
        applyLanguageKeyVisibility()
    }

    @objc private func toggleUndoCommit(_ sender: UISwitch) {
        settings.undoCommitEnabled = sender.isOn
        undoTimeoutSlider?.isEnabled = sender.isOn
        if !sender.isOn { clearCommitUndoState(refreshBar: true) }
    }

    @objc private func changeUndoCommitTimeout(_ sender: UISlider) {
        let stepped = (Double(sender.value) * 10.0).rounded() / 10.0
        settings.undoCommitTimeout = stepped
        undoTimeoutLabel?.text = String(format: "撤回有效时限：%.1f 秒", stepped)
    }

    @objc private func changeUndoCommitPillSize(_ sender: UISegmentedControl) {
        settings.undoCommitPillCompact = (sender.selectedSegmentIndex == 1)
        applyUndoCommitPillStyle()
        refreshTopBarState()
        settingsStatusLabel.text = settings.undoCommitPillCompact
            ? "撤回气泡已切换为紧凑尺寸（右侧 58pt）"
            : "撤回气泡已切换为标准尺寸（右侧 92pt）"
    }

    @objc private func changeQuickPasteRetention(_ sender: UISegmentedControl) {
        let presets: [Double] = [30, 60, 180, 300]
        let names = ["30 秒", "1 分钟", "3 分钟", "5 分钟"]
        let idx = max(0, min(presets.count - 1, sender.selectedSegmentIndex))
        settings.quickPasteRetentionSeconds = presets[idx]
        settingsStatusLabel.text = "快捷粘贴横幅将保留 \(names[idx])（点一次后自动隐藏）"
    }

    private func setupSwipeSymbolEditorOverlay() {
        swipeSymbolEditor.isHidden = true
        swipeSymbolEditor.translatesAutoresizingMaskIntoConstraints = false
        swipeSymbolEditor.onChanged = { [weak self] in
            self?.refreshSwipeUpHints()
        }
        swipeSymbolEditor.onClose = { [weak self] in
            self?.swipeSymbolEditor.isHidden = true
            self?.updateAdaptiveLayoutMetrics()
        }
        view.addSubview(swipeSymbolEditor)
        NSLayoutConstraint.activate([
            swipeSymbolEditor.topAnchor.constraint(equalTo: view.topAnchor),
            swipeSymbolEditor.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            swipeSymbolEditor.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            swipeSymbolEditor.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func refreshSwipeUpHints() {
        let show = settings.swipeUpSymbolEnabled
        for (lower, cap) in letterKeyViews {
            cap.setSwipeHint(settings.swipeUpSymbol(for: lower), visible: show)
        }
    }

    @objc private func toggleSwipeUpSymbol(_ sender: UISwitch) {
        settings.swipeUpSymbolEnabled = sender.isOn
        refreshSwipeUpHints()
    }

    @objc private func handleOpenSwipeSymbolEditor() {
        triggerFeedback(.modifier)
        swipeSymbolEditor.reload()
        swipeSymbolEditor.isHidden = false
        view.bringSubviewToFront(swipeSymbolEditor)
        updateAdaptiveLayoutMetrics()
    }

    @objc private func toggleSyllableCursor(_ sender: UISwitch) {
        settings.syllableCursorEnabled = sender.isOn
    }

    @objc private func toggleFilterRareExpandedChars(_ sender: UISwitch) {
        settings.filterRareExpandedCharsEnabled = sender.isOn
    }

    @objc private func changeKeySoundMode(_ sender: UISegmentedControl) {
        settings.keySoundMode = sender.selectedSegmentIndex
        if settings.keySoundMode > 0 {
            KeyboardSoundEngine.shared.play(.regular, mode: settings.keySoundMode)
        }
    }

    @objc private func changeCursorMoveSpeed(_ sender: UISlider) {
        let stepped = (sender.value * 10.0).rounded() / 10.0
        settings.cursorMoveSpeed = stepped
        cursorSpeedLabel?.text = String(format: "光标滑动速度：%.1f 档", stepped)
    }

    @objc private func changeHapticLevel(_ sender: UISegmentedControl) {
        settings.hapticStyle = sender.selectedSegmentIndex
        hapticIntensitySlider?.isEnabled = (settings.hapticStyle > 0)
        if settings.hapticStyle > 0 {
            playHapticOnly(.regular)
        }
    }

    @objc private func changeHapticIntensity(_ sender: UISlider) {
        let stepped = (sender.value * 20.0).rounded() / 20.0
        settings.hapticIntensity = stepped
        hapticIntensityLabel?.text = String(format: "震动力度：%d%%", Int((stepped * 100).rounded()))
        if settings.hapticStyle > 0 {
            playHapticOnly(.regular)
        }
    }

    @objc private func toggleAdaptiveBias(_ sender: UISwitch) {
        settings.adaptiveBiasEnabled = sender.isOn
        settingsStatusLabel.text = sender.isOn ? "已开启自适应触控偏移学习" : "已暂停自适应触控偏移"
    }

    @objc private func handleResetAdaptiveBias() {
        triggerFeedback(.delete)
        AdaptiveKeyBiasStore.shared.resetAll()
        settingsStatusLabel.text = "自适应触控偏移已恢复 v17 初始基线"
    }

    @objc private func toggleTouchDiag(_ sender: UISwitch) {
        settings.touchDiagEnabled = sender.isOn
        settingsStatusLabel.text = sender.isOn ? "已开启触控诊断采样（密码框自动暂停）" : "已关闭触控诊断采样"
    }

    @objc private func changeOneHandMode(_ sender: UISegmentedControl) {
        settings.oneHandedMode = sender.selectedSegmentIndex
        view.setNeedsLayout(); view.layoutIfNeeded()
    }

    private func refreshDiagButtonTitle() {
        let c = TouchDiagnosticLogger.shared.count
        let maxC = TouchDiagnosticLogger.shared.maxEntries
        let isFull = TouchDiagnosticLogger.shared.shouldShowFullReminder
        diagExportButton?.setTitle("导出触控日志(\(c)/\(maxC))", for: .normal)
        diagExportButton?.setTitleColor(isFull ? .systemOrange : .systemBlue, for: .normal)
        settingsBadgeDot?.isHidden = !isFull
    }

    @objc private func handleExportTouchLog() {
        triggerFeedback(.modifier)
        let c = TouchDiagnosticLogger.shared.count
        let report = TouchDiagnosticLogger.shared.exportReportText()
        TouchDiagnosticLogger.shared.dismissFullReminder()
        // 同步写入独立剪贴板历史（支持 60,000 字符），即使系统剪贴板被新复制内容覆盖也可在剪贴板面板找回
        ClipboardStore.shared.add(report)
        if hasFullAccess {
            UIPasteboard.general.string = report
            settings.lastDismissedPasteboardChangeCount = UIPasteboard.general.changeCount
            settingsStatusLabel.text = "已复制 \(c) 条诊断日志并存入剪贴板历史，防覆盖丢失"
        } else {
            settingsStatusLabel.text = "已存入剪贴板历史；开启「允许完全访问」可同步至系统剪贴板"
        }
        refreshDiagButtonTitle()
    }

    @objc private func handleClearTouchLog() {
        triggerFeedback(.delete)
        // 清空前将非空诊断报告自动备份到沙盒文件防误清
        if TouchDiagnosticLogger.shared.count > 0 {
            let backupReport = TouchDiagnosticLogger.shared.exportReportText()
            let docDir = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first ?? NSTemporaryDirectory()
            let backupPath = (docDir as NSString).appendingPathComponent("last_touch_diag_report.txt")
            try? backupReport.write(toFile: backupPath, atomically: true, encoding: .utf8)
        }
        TouchDiagnosticLogger.shared.clearAll()
        refreshDiagButtonTitle()
        refreshTopBarState()
        settingsStatusLabel.text = "触控诊断日志已清空并本地备份 (0/1000)，可重新采样"
    }

    /// 导出 librime 原生 syncUserData() 生成的 *.userdb.txt 快照（供 HostApp 存入 iCloud/文件实现电脑无损双向合并）
    @objc private func handleExportRimeDict() {
        triggerFeedback(.modifier)
        UserPhraseStore.shared.flushToDisk()
        let userDir = rimeUserDir
        ensureRimeInstallationYaml(userDir: userDir)
        settingsStatusLabel.text = "正在执行 Rime 原生 userdb 同步导出..."

        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            self.rimeBridge.syncUserData()

            let syncRoot = (userDir as NSString).appendingPathComponent("sync")
            var foundSnapshot: (name: String, content: String)? = nil
            if let enumerator = FileManager.default.enumerator(atPath: syncRoot) {
                while let rel = enumerator.nextObject() as? String {
                    if rel.hasSuffix(".userdb.txt") && !rel.contains("DesktopImport") {
                        let fullPath = (syncRoot as NSString).appendingPathComponent(rel)
                        if let content = try? String(contentsOfFile: fullPath, encoding: .utf8), !content.isEmpty {
                            // 优先选择当前主方案或体积最大的 userdb.txt
                            if foundSnapshot == nil || content.count > foundSnapshot!.content.count {
                                foundSnapshot = ((rel as NSString).lastPathComponent, content)
                            }
                        }
                    }
                }
            }

            DispatchQueue.main.async {
                if let snap = foundSnapshot {
                    let rowCount = snap.content.split(whereSeparator: \.isNewline).filter { !$0.hasPrefix("#") && !$0.hasPrefix("@") }.count
                    if self.hasFullAccess {
                        UIPasteboard.general.string = snap.content
                        self.settings.lastDismissedPasteboardChangeCount = UIPasteboard.general.changeCount
                        self.settingsStatusLabel.text = "已复制原生 \(snap.name)（\(rowCount)条），可在宿主 App 存至 iCloud/文件"
                    } else {
                        self.settingsStatusLabel.text = "已生成 \(snap.name)，开启完全访问后可一键复制导出"
                    }
                } else {
                    let yaml = UserPhraseStore.shared.exportRimeDictText()
                    if self.hasFullAccess {
                        UIPasteboard.general.string = yaml
                        self.settings.lastDismissedPasteboardChangeCount = UIPasteboard.general.changeCount
                        self.settingsStatusLabel.text = "尚无 userdb 快照，已回退复制个人自造词表到剪贴板"
                    } else {
                        self.settingsStatusLabel.text = "已落盘至 RimeUser/custom_user_phrases.dict.yaml"
                    }
                }
            }
        }
    }

    /// 导入电脑端 userdb.txt 快照：写入独立设备目录 DesktopImport 并调用 librime syncUserData() 执行无损双向合并
    @objc private func handleImportRimeDict() {
        triggerFeedback(.modifier)
        guard hasFullAccess, let text = UIPasteboard.general.string, !text.isEmpty else {
            settingsStatusLabel.text = "请先在宿主 App 选取电脑的 userdb.txt（或复制词库）再点导入"
            return
        }

        let isNativeUserDb = text.contains("# Rime user dictionary") || text.contains("@/db_name")
        if isNativeUserDb {
            let userDir = rimeUserDir
            ensureRimeInstallationYaml(userDir: userDir)
            // 从快照头提取 db_name（如 rime_frost），缺失时默认 rime_frost
            var dbName = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
            for line in text.split(whereSeparator: \.isNewline).prefix(12) {
                if line.hasPrefix("@/db_name\t") {
                    let cols = line.split(separator: "\t")
                    if cols.count >= 2 && !cols[1].isEmpty { dbName = String(cols[1]) }
                    break
                }
            }

            let importDir = ((userDir as NSString).appendingPathComponent("sync") as NSString).appendingPathComponent("DesktopImport")
            try? FileManager.default.createDirectory(atPath: importDir, withIntermediateDirectories: true, attributes: nil)
            let filePath = (importDir as NSString).appendingPathComponent("\(dbName).userdb.txt")
            do {
                try text.write(toFile: filePath, atomically: true, encoding: .utf8)
            } catch {
                settingsStatusLabel.text = "写入临时同步文件失败：\(error.localizedDescription)"
                return
            }

            settingsStatusLabel.text = "正在调用 Rime 原生引擎无损合并 \(dbName).userdb.txt..."
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                self.rimeBridge.syncUserData()
                DispatchQueue.main.async {
                    self.settingsStatusLabel.text = "Rime 原生无损合并完成（已保留双端词频记忆，无权重冲突）"
                }
            }
        } else {
            let count = UserPhraseStore.shared.importRimeDictText(text)
            settingsStatusLabel.text = count > 0 ? "成功合并导入 \(count) 条 Rime 个人词条" : "未识别到有效的 userdb.txt 或「词条<TAB>拼音」格式"
        }
    }

    @objc private func handleRedeployRime() {
        triggerFeedback()
        settingsStatusLabel.text = "正在重新部署 Rime 引擎..."
        let schemaId = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
        let gen = nextGeneration()
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            _ = self.rimeBridge.redeploy(withSchema: schemaId)
            DispatchQueue.main.async {
                self.appliedGeneration = gen
                self.resetComposingStateOnMain()
                self.settingsStatusLabel.text = "Rime 引擎与用户目录已热重载完成"
            }
        }
    }

    private enum KeySoundStyle {
        case regular
        case delete
        case deleteRepeat
        case modifier
    }

    private func playHapticOnly(_ style: KeySoundStyle) {
        let hStyle = settings.hapticStyle
        guard hStyle > 0 else { return }
        let base = CGFloat(settings.hapticIntensity)
        let factor: CGFloat
        switch style {
        case .regular:      factor = 1.00
        case .modifier:     factor = 1.08
        case .delete:       factor = 0.92
        case .deleteRepeat: factor = 0.42 // 显著减轻长按连删震动
        }
        let intensity = max(0.18, min(1.0, base * factor))
        if hStyle == 1 {
            softFeedback.impactOccurred(intensity: intensity)
            softFeedback.prepare()
        } else {
            rigidFeedback.impactOccurred(intensity: intensity * 0.82)
            rigidFeedback.prepare()
        }
    }

    private func triggerFeedback(_ style: KeySoundStyle = .regular) {
        playHapticOnly(style)

        let soundMode = settings.keySoundMode
        if soundMode > 0 {
            let kind: KeyboardSoundEngine.SoundKind
            switch style {
            case .regular:      kind = .regular
            case .modifier:     kind = .modifier
            case .delete:       kind = .delete
            case .deleteRepeat: kind = .deleteRepeat
            }
            KeyboardSoundEngine.shared.play(kind, mode: soundMode)
        }
    }
}
