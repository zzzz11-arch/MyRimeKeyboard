import UIKit
import QuartzCore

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
        static let oneHandedMode = "com.custom.ime.oneHandedMode"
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

    /// 0 = 关闭, 1 = 左手单手, 2 = 右手单手
    var oneHandedMode: Int {
        get { defaults.integer(forKey: Key.oneHandedMode) }
        set { defaults.set(newValue, forKey: Key.oneHandedMode) }
    }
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
        let key = raw
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()
        let cleanedWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard key.count >= 2, cleanedWord.count >= 2, cleanedWord.count <= 12 else { return }
        guard key.allSatisfy({ $0 >= "a" && $0 <= "z" }) else { return }
        guard cleanedWord.unicodeScalars.contains(where: { $0.value >= 0x4E00 && $0.value <= 0x9FFF }) else { return }

        let cleanedSpaced = spacedPinyin?
            .replacingOccurrences(of: "'", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        lock.lock()
        var list = table[key] ?? []
        let now = Date().timeIntervalSince1970
        if let idx = list.firstIndex(where: { $0.word == cleanedWord }) {
            list[idx].count += 1
            list[idx].updatedAt = now
            if let sp = cleanedSpaced, !sp.isEmpty {
                list[idx].spacedPinyin = sp
            }
        } else {
            list.append(Entry(word: cleanedWord, spacedPinyin: cleanedSpaced, count: 1, updatedAt: now))
        }
        list.sort {
            if $0.count != $1.count { return $0.count > $1.count }
            return $0.updatedAt > $1.updatedAt
        }
        if list.count > 10 { list = Array(list.prefix(10)) }
        table[key] = list

        if table.count > maxEntries {
            let sortedKeys = table.keys.sorted { k1, k2 in
                let t1 = table[k1]?.first?.updatedAt ?? 0
                let t2 = table[k2]?.first?.updatedAt ?? 0
                return t1 < t2
            }
            for k in sortedKeys.prefix(table.count - maxEntries) {
                table.removeValue(forKey: k)
            }
        }
        let snapshot = table
        lock.unlock()

        persistAsync(snapshot)
    }

    func remove(pinyin raw: String, word: String) {
        let key = raw
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()
        lock.lock()
        var changed = false
        if var list = table[key] {
            let before = list.count
            list.removeAll { $0.word == word }
            if list.count != before {
                changed = true
                if list.isEmpty {
                    table.removeValue(forKey: key)
                } else {
                    table[key] = list
                }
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

        if changed {
            persistAsync(snapshot)
        }
    }

    func matches(for raw: String) -> [String] {
        let key = raw
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()
        guard key.count >= 2 else { return [] }
        lock.lock()
        let result = (table[key] ?? []).map { $0.word }
        lock.unlock()
        return result
    }

    /// 导出标准 Rime `.dict.yaml` 文本（可直接导入电脑小狼毫 / 墨奇 / 元书）
    func exportRimeDictText() -> String {
        lock.lock()
        let snapshot = table
        lock.unlock()
        return buildRimeDictYAML(from: snapshot)
    }

    /// 从剪贴板导入标准 Rime 词库文本（格式：词条<TAB>拼音<TAB>权重）
    @discardableResult
    func importRimeDictText(_ text: String) -> Int {
        var imported = 0
        lock.lock()
        let now = Date().timeIntervalSince1970
        for rawLine in text.split(whereSeparator: \.isNewline) {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty || line.hasPrefix("#") || line.hasPrefix("---") || line.hasPrefix("...") || line.contains(":") {
                continue
            }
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

        if imported > 0 {
            persistAsync(snapshot)
        }
        return imported
    }

    func flushToDisk() {
        lock.lock()
        let snapshot = table
        lock.unlock()
        persistSync(snapshot)
    }

    private func buildRimeDictYAML(from snapshot: [String: [Entry]]) -> String {
        var lines: [String] = [
            "# Rime user dictionary exported by MyRimeKeyboard",
            "# Compatible with Weasel / Squirrel / Hamster / Fcitx5-Rime",
            "---",
            "name: custom_user_phrases",
            "version: \"1.0\"",
            "sort: by_weight",
            "..."
        ]
        var allRows: [(word: String, code: String, weight: Int)] = []
        for (key, entries) in snapshot {
            for e in entries {
                let code = (e.spacedPinyin?.isEmpty == false) ? e.spacedPinyin! : key
                allRows.append((e.word, code, e.count))
            }
        }
        allRows.sort {
            if $0.weight != $1.weight { return $0.weight > $1.weight }
            return $0.code < $1.code
        }
        for row in allRows {
            lines.append("\(row.word)\t\(row.code)\t\(row.weight)")
        }
        return lines.joined(separator: "\n") + "\n"
    }

    private func persistAsync(_ snapshot: [String: [Entry]]) {
        DispatchQueue.global(qos: .utility).async { [weak self] in
            self?.persistSync(snapshot)
        }
    }

    private func persistSync(_ snapshot: [String: [Entry]]) {
        if let data = try? JSONEncoder().encode(snapshot) {
            defaults.set(data, forKey: storageKey)
        }
        let yaml = buildRimeDictYAML(from: snapshot)
        try? yaml.write(toFile: rimeDictFilePath, atomically: true, encoding: .utf8)
    }
}

// MARK: - 轻量级离线高频联想词（选词上屏后即时预测下一词）
final class NextWordPredictor {
    static let shared = NextWordPredictor()

    private let map: [String: [String]] = [
        "谢谢": ["你", "啦", "大家", "老板", "哈", "呀"],
        "好的": ["没问题", "收到", "谢谢", "呢", "呀"],
        "收到": ["谢谢", "好的", "马上", "啦"],
        "不好意思": ["打扰了", "久等了", "哈", "呀"],
        "麻烦": ["你", "您", "帮", "看下", "发一下"],
        "马上": ["到", "好", "发", "看", "来", "回"],
        "已经": ["好了", "发了", "到了", "收到", "处理"],
        "可以": ["的", "吗", "呀", "了", "先"],
        "没有": ["问题", "啊", "关系", "收到", "呢"],
        "没问题": ["的", "收到", "哈", "呀"],
        "晚上": ["好", "见", "吃什么", "一起"],
        "早上": ["好", "见", "起"],
        "明天": ["见", "再说", "上午", "下午", "有空"],
        "今天": ["下午", "晚上", "天气", "有空", "有点"],
        "怎么": ["了", "样", "说", "办", "回事"],
        "什么": ["时候", "意思", "情况", "地方", "东西"],
        "为什么": ["会", "不", "要", "这样"],
        "我": ["的", "也", "是", "们", "在", "去", "想", "先"],
        "你": ["好", "的", "们", "看", "说", "在", "先"],
        "他": ["们", "的", "说", "在", "是"],
        "她": ["们", "的", "说", "在", "是"],
        "我们": ["一起", "先", "这边", "明天", "可以"],
        "你们": ["那边", "先", "什么时候", "可以"],
        "还是": ["算了", "可以", "要", "不行", "有点"],
        "但是": ["我", "现在", "有点", "还是", "没"],
        "不过": ["我", "现在", "还是", "也", "可以"],
        "所以": ["我", "还是", "先", "才", "就"],
        "因为": ["我", "现在", "今天", "太", "有点"],
        "如果": ["有", "没问题", "可以", "方便", "需要"],
        "现在": ["就", "在", "有点", "方便", "可以"],
        "确实": ["是", "有点", "不错", "挺好", "可以"],
        "感觉": ["还行", "不错", "有点", "挺好", "不太"],
        "哈哈": ["哈哈", "太搞笑了", "真的吗", "可以"]
    ]

    func predictions(after word: String) -> [String] {
        if let direct = map[word] { return direct }
        if word.count >= 2 {
            let suffix2 = String(word.suffix(2))
            if let hit = map[suffix2] { return hit }
        }
        if let last = word.last, let hit = map[String(last)] {
            return hit
        }
        return []
    }
}

// MARK: - 20 条本地剪贴板历史存储（键盘沙盒 UserDefaults，纯内存读取零 IPC）
final class ClipboardStore {
    static let shared = ClipboardStore()
    private let defaults = UserDefaults.standard
    private let storageKey = "com.custom.ime.clipboardHistory.v1"
    private let maxItems = 20
    private let maxCharsPerItem = 600

    private(set) var items: [String] = []

    private init() {
        items = defaults.stringArray(forKey: storageKey) ?? []
    }

    func add(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let stored = text.count > maxCharsPerItem ? String(text.prefix(maxCharsPerItem)) : text
        if let existingIdx = items.firstIndex(of: stored) {
            items.remove(at: existingIdx)
        }
        items.insert(stored, at: 0)
        if items.count > maxItems {
            items = Array(items.prefix(maxItems))
        }
        save()
    }

    func remove(at index: Int) {
        guard index >= 0 && index < items.count else { return }
        items.remove(at: index)
        save()
    }

    func clearAll() {
        items.removeAll()
        save()
    }

    private func save() {
        defaults.set(items, forKey: storageKey)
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

    func emojis(for word: String) -> [String] {
        return map[word] ?? []
    }

    private func loadExternalTableIfPresent() {
        let path = Bundle.main.path(forResource: "emoji", ofType: "txt", inDirectory: "SharedSupport")
            ?? (Bundle.main.bundlePath + "/SharedSupport/emoji.txt")
        guard let content = try? String(contentsOfFile: path, encoding: .utf8) else { return }
        for line in content.split(whereSeparator: \.isNewline) {
            let parts = line.split(separator: " ")
            guard parts.count >= 2 else { continue }
            let word = String(parts[0])
            let emoji = String(parts[1])
            var list = map[word] ?? []
            if !list.contains(emoji) {
                list.append(emoji)
                map[word] = list
            }
        }
    }

    private func loadStarterTable() {
        let entries: [([String], String)] = [
            (["火箭", "发射", "起飞"], "🚀"),
            (["火", "着火", "爆火", "热门", "红火"], "🔥"),
            (["太阳", "晴天", "阳光", "晴"], "☀️"),
            (["月亮", "赏月", "晚安"], "🌙"),
            (["星星", "星", "闪亮"], "⭐"),
            (["云", "多云", "白云"], "☁️"),
            (["雨", "下雨", "暴雨"], "🌧️"),
            (["雪", "下雪", "雪花"], "❄️"),
            (["闪电", "雷", "打雷"], "⚡"),
            (["彩虹"], "🌈"),
            (["水", "水滴", "流汗"], "💧"),
            (["花", "鲜花", "樱花"], "🌸"),
            (["玫瑰", "玫瑰花"], "🌹"),
            (["向日葵"], "🌻"),
            (["树", "大树"], "🌳"),
            (["圣诞节", "圣诞树", "圣诞"], "🎄"),
            (["哈哈", "哈哈哈", "笑", "开心", "高兴", "快乐"], "😄"),
            (["笑哭", "笑死", "破防"], "😂"),
            (["微笑", "呵呵"], "🙂"),
            (["偷笑", "坏笑", "嘿嘿"], "😏"),
            (["喜欢", "色", "花痴", "好看"], "😍"),
            (["亲亲", "么么哒", "吻"], "😘"),
            (["酷", "帅", "墨镜"], "😎"),
            (["害羞", "脸红"], "😳"),
            (["思考", "想想", "疑问"], "🤔"),
            (["无语", "沉默", "面无表情"], "😑"),
            (["汗", "尴尬", "擦汗"], "😅"),
            (["哭", "难过", "伤心", "呜呜", "大哭"], "😭"),
            (["生气", "愤怒", "气死", "滚"], "😡"),
            (["惊讶", "震惊", "卧槽", "天哪"], "😱"),
            (["睡觉", "困", "睡了", "犯困"], "😴"),
            (["生病", "发烧", "感冒"], "🤒"),
            (["口罩"], "😷"),
            (["吐", "恶心", "呕吐"], "🤮"),
            (["闭嘴", "嘘"], "🤫"),
            (["晕", "头晕"], "😵"),
            (["赞", "点赞", "棒", "厉害", "牛", "优秀", "强"], "👍"),
            (["踩", "差评", "不行"], "👎"),
            (["好的", "可以", "没问题"], "👌"),
            (["鼓掌", "掌声", "啪啪啪"], "👏"),
            (["拜托", "祈祷", "感谢", "谢谢", "保佑"], "🙏"),
            (["握手", "合作", "成交"], "🤝"),
            (["加油", "冲", "健身", "力量"], "💪"),
            (["耶", "胜利", "剪刀手"], "✌️"),
            (["再见", "拜拜", "挥手"], "👋"),
            (["爱心", "爱", "爱你", "心", "心动"], "❤️"),
            (["心碎"], "💔"),
            (["猫", "猫咪", "小猫", "布偶猫"], "🐱"),
            (["狗", "狗狗", "小狗", "汪"], "🐶"),
            (["猪", "小猪"], "🐷"),
            (["兔", "兔子", "小兔"], "🐰"),
            (["熊", "小熊"], "🐻"),
            (["熊猫"], "🐼"),
            (["牛", "小牛"], "🐮"),
            (["虎", "老虎"], "🐯"),
            (["龙"], "🐉"),
            (["蛇"], "🐍"),
            (["马"], "🐴"),
            (["羊"], "🐑"),
            (["猴", "猴子"], "🐵"),
            (["鸡"], "🐔"),
            (["鱼", "摸鱼"], "🐟"),
            (["鸟", "小鸟"], "🐦"),
            (["蝴蝶"], "🦋"),
            (["咖啡", "美式", "拿铁"], "☕"),
            (["茶", "喝茶", "绿茶"], "🍵"),
            (["奶茶"], "🧋"),
            (["啤酒", "喝酒"], "🍺"),
            (["干杯", "碰杯"], "🍻"),
            (["红酒"], "🍷"),
            (["蛋糕", "生日", "生日快乐"], "🎂"),
            (["苹果"], "🍎"),
            (["西瓜", "吃瓜"], "🍉"),
            (["草莓"], "🍓"),
            (["桃子", "桃"], "🍑"),
            (["香蕉"], "🍌"),
            (["葡萄"], "🍇"),
            (["橘子", "橙子"], "🍊"),
            (["柠檬", "酸"], "🍋"),
            (["汉堡"], "🍔"),
            (["披萨"], "🍕"),
            (["薯条"], "🍟"),
            (["面", "面条", "拉面", "米线"], "🍜"),
            (["饭", "米饭", "吃饭", "干饭"], "🍚"),
            (["饺子"], "🥟"),
            (["火锅"], "🍲"),
            (["冰淇淋", "雪糕"], "🍦"),
            (["巧克力"], "🍫"),
            (["糖", "糖果"], "🍬"),
            (["车", "汽车", "开车"], "🚗"),
            (["出租车", "打车"], "🚕"),
            (["公交", "公交车", "大巴"], "🚌"),
            (["火车", "高铁", "动车"], "🚄"),
            (["地铁"], "🚇"),
            (["飞机", "航班", "出差"], "✈️"),
            (["船", "轮船"], "🚢"),
            (["自行车", "骑车"], "🚲"),
            (["摩托车", "电驴", "电动车"], "🏍️"),
            (["家", "回家", "房子"], "🏠"),
            (["公司", "上班", "办公室"], "🏢"),
            (["医院"], "🏥"),
            (["学校"], "🏫"),
            (["酒店"], "🏨"),
            (["地球", "世界"], "🌍"),
            (["钱", "发财", "有钱", "赚钱"], "💰"),
            (["红包"], "🧧"),
            (["礼物", "送礼"], "🎁"),
            (["气球"], "🎈"),
            (["恭喜", "庆祝", "祝贺", "太好了"], "🎉"),
            (["烟花", "新年"], "🎆"),
            (["奖杯", "冠军"], "🏆"),
            (["金牌", "第一"], "🥇"),
            (["足球"], "⚽"),
            (["篮球"], "🏀"),
            (["羽毛球"], "🏸"),
            (["乒乓球"], "🏓"),
            (["游泳"], "🏊"),
            (["跑步"], "🏃"),
            (["游戏", "打游戏", "开黑"], "🎮"),
            (["音乐", "听歌"], "🎵"),
            (["唱歌", "演唱会"], "🎤"),
            (["电影", "看电影"], "🎬"),
            (["拍照", "相机"], "📷"),
            (["手机", "电话"], "📱"),
            (["电脑"], "💻"),
            (["邮件", "邮箱"], "📧"),
            (["书", "看书", "学习"], "📖"),
            (["日历", "日程"], "📅"),
            (["时间", "闹钟", "迟到"], "⏰"),
            (["钥匙"], "🔑"),
            (["锁", "密码"], "🔒"),
            (["想法", "灵感", "灯泡"], "💡"),
            (["垃圾"], "🗑️"),
            (["电池", "充电", "没电"], "🔋"),
            (["药", "吃药"], "💊"),
            (["眼镜"], "👓"),
            (["衣服"], "👕"),
            (["鞋", "鞋子"], "👟"),
            (["皇冠"], "👑"),
            (["钻石"], "💎"),
            (["戒指", "结婚"], "💍"),
            (["警告", "注意", "危险"], "⚠️"),
            (["禁止", "严禁"], "🚫"),
            (["对", "完成", "通过", "确认"], "✅"),
            (["错", "错误", "失败"], "❌"),
            (["问号"], "❓"),
            (["满分", "百分百"], "💯"),
            (["炸弹", "爆炸", "炸了"], "💣"),
            (["便便", "屎"], "💩"),
            (["鬼"], "👻"),
            (["机器人"], "🤖")
        ]

        for (words, emoji) in entries {
            for word in words {
                var list = map[word] ?? []
                if !list.contains(emoji) {
                    list.append(emoji)
                    map[word] = list
                }
            }
        }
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

// MARK: - 动态按键区与邻键纠错引擎（含不可能拼音后缀修正）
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

    private static let impossibleSuffixRules: [(bad: String, good: String)] = [
        ("shiu", "shou"),
        ("chiu", "chou"),
        ("zhiu", "zhou"),
        ("yiu", "you"),
        ("yoi", "you"),
        ("yuo", "you"),
        ("tiu", "tou"),
        ("giu", "gou"),
        ("kiu", "kou"),
        ("hiu", "hou"),
        ("riu", "rou"),
        ("fiu", "fou"),
        ("ziu", "zou"),
        ("ciu", "cou"),
        ("siu", "sou"),
        ("wiu", "wou"),
        ("obg", "ong"),
        ("abg", "ang"),
        ("ebg", "eng"),
        ("ibg", "ing")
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

        // 触点落在按键核心区内（仅内缩 2pt）直接锁定本键，杜绝快打漂移与邻键误抢
        var directKey: String? = nil
        for (letter, frame) in keyFrames {
            if frame.insetBy(dx: 2, dy: 2).contains(point) {
                directKey = letter.lowercased()
                break
            }
        }

        let cleaned = currentPreedit
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()
        let preferredNext: Set<Character> = cleaned.last.flatMap { validNextLetters[$0] } ?? []

        var scored: [(key: String, score: CGFloat, rawDist: CGFloat)] = []
        scored.reserveCapacity(keyFrames.count)
        for (letter, frame) in keyFrames {
            let lower = letter.lowercased()
            let dx = point.x - frame.midX
            let dy = point.y - frame.midY
            let rawDist = hypot(dx, dy)
            var score = rawDist
            if directKey == nil, dynamicHitboxEnabled, let ch = lower.first, preferredNext.contains(ch) {
                score *= 0.90
            }
            scored.append((lower, score, rawDist))
        }

        scored.sort { $0.score < $1.score }
        guard let best = scored.first else { return nil }

        let primaryKey = directKey ?? best.key
        let sampleWidth = keyFrames.values.first?.width ?? 34
        let fallbackItem = scored.first { $0.key != primaryKey && $0.rawDist <= sampleWidth * 1.35 }
        return HitResult(primary: primaryKey, fallback: fallbackItem?.key)
    }

    static func matchImpossibleSuffix(rawInput: String, skipFirstKey: Bool) -> (deleteCount: Int, replacement: String)? {
        let lower = rawInput.lowercased()
        for rule in impossibleSuffixRules {
            if lower.hasSuffix(rule.bad) {
                if skipFirstKey && lower.count == rule.bad.count && rule.bad.first != rule.good.first {
                    continue
                }
                return (rule.bad.count, rule.good)
            }
        }
        return nil
    }
}

// MARK: - 物理惯性滚动与边缘阻尼回弹控制器（零 UIScrollView 模糊）
private final class InertialScroller {
    private var displayLink: CADisplayLink?
    private var velocity: CGFloat = 0
    private var lastTimestamp: CFTimeInterval = 0
    private var onStep: ((CGFloat) -> Bool)?

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        velocity = 0
    }

    /// 开始惯性滑行与回弹。onStep 返回 true 表示继续动画，返回 false 表示结束。
    func start(initialVelocity: CGFloat, step: @escaping (CGFloat) -> Bool) {
        stop()
        velocity = initialVelocity
        onStep = step
        lastTimestamp = CACurrentMediaTime()
        let link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    @objc private func tick(_ link: CADisplayLink) {
        let now = link.timestamp
        let dt = CGFloat(min(0.033, max(0.004, now - lastTimestamp)))
        lastTimestamp = now
        let shouldContinue = onStep?(dt) ?? false
        if !shouldContinue {
            stop()
        }
    }

    deinit {
        stop()
    }
}

// MARK: - 顶部候选栏（按钮复用池 + 物理惯性滑行/回弹 + 长按删词）
private final class CandidateBarView: UIView {
    var onSelectCandidate: ((Int) -> Void)?
    var onLongPressCandidate: ((Int) -> Void)?
    var onToggleExpand: (() -> Void)?

    private let clipContainer = UIView()
    private let contentView = UIView()
    private let expandButton = UIButton(type: .system)
    private let dividerView = UIView()

    private var buttonPool: [UIButton] = []
    private var visibleCount: Int = 0
    private var offsetX: CGFloat = 0
    private var contentWidth: CGFloat = 0
    private var velocityX: CGFloat = 0
    private let scroller = InertialScroller()
    private var highlightFirstPill = true

    private let candidateFont = UIFont.systemFont(ofSize: 20, weight: .regular)
    private let arrowHitWidth: CGFloat = 48

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear

        clipContainer.clipsToBounds = true
        clipContainer.backgroundColor = .clear
        addSubview(clipContainer)
        clipContainer.addSubview(contentView)

        dividerView.backgroundColor = UIColor.separator.withAlphaComponent(0.32)
        addSubview(dividerView)

        expandButton.tintColor = .label
        expandButton.addTarget(self, action: #selector(handleExpandTap), for: .touchUpInside)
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
            lp.minimumPressDuration = 0.45
            btn.addGestureRecognizer(lp)

            contentView.addSubview(btn)
            buttonPool.append(btn)
        }
    }

    private func applyFirstButtonStyle() {
        guard let first = buttonPool.first else { return }
        if highlightFirstPill {
            first.backgroundColor = UIColor { trait in
                trait.userInterfaceStyle == .dark
                    ? UIColor(white: 1.0, alpha: 0.18)
                    : UIColor(white: 1.0, alpha: 0.96)
            }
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
        if candidates.count > buttonPool.count {
            ensurePoolSize(candidates.count)
        }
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
            if !self.isHidden {
                self.layoutIfNeeded()
            }
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let h = bounds.height
        let rightReserved: CGFloat = expandButton.isHidden ? 0 : arrowHitWidth
        clipContainer.frame = CGRect(x: 0, y: 0, width: max(0, bounds.width - rightReserved), height: h)
        dividerView.frame = CGRect(x: bounds.width - arrowHitWidth, y: 12, width: 0.5, height: max(0, h - 24))
        expandButton.frame = CGRect(x: bounds.width - arrowHitWidth, y: 0, width: arrowHitWidth, height: h)

        var x: CGFloat = 6
        for idx in 0..<visibleCount {
            let btn = buttonPool[idx]
            let title = btn.title(for: .normal) ?? ""
            let textW = ceil((title as NSString).size(withAttributes: [.font: candidateFont]).width)
            let isPill = (idx == 0 && highlightFirstPill)
            let btnH: CGFloat = isPill ? min(h - 8, 40) : min(h - 8, 38)
            let btnW: CGFloat = isPill ? max(40, textW + 16) : (textW + 16)
            btn.frame = CGRect(x: x, y: (h - btnH) * 0.5, width: btnW, height: btnH)
            x += btnW + 2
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
            // 越界施加阻尼橡皮筋阻力
            if (offsetX > 0 && dx > 0) || (offsetX < minOffset && dx < 0) {
                offsetX += dx * 0.35
            } else {
                offsetX += dx
            }
            contentView.frame.origin.x = offsetX
        case .ended, .cancelled:
            velocityX = gesture.velocity(in: clipContainer).x
            scroller.start(initialVelocity: velocityX) { [weak self] dt in
                guard let self = self else { return false }
                let minOff = min(0, self.clipContainer.bounds.width - self.contentWidth)
                if self.offsetX > 0 {
                    self.velocityX = 0
                    self.offsetX *= pow(0.0015, dt)
                    if abs(self.offsetX) < 0.5 {
                        self.offsetX = 0
                        self.contentView.frame.origin.x = 0
                        return false
                    }
                    self.contentView.frame.origin.x = self.offsetX
                    return true
                } else if self.offsetX < minOff {
                    self.velocityX = 0
                    let delta = minOff - self.offsetX
                    self.offsetX = minOff - delta * pow(0.0015, dt)
                    if abs(minOff - self.offsetX) < 0.5 {
                        self.offsetX = minOff
                        self.contentView.frame.origin.x = minOff
                        return false
                    }
                    self.contentView.frame.origin.x = self.offsetX
                    return true
                } else {
                    self.offsetX += self.velocityX * dt
                    self.velocityX *= pow(0.035, dt)
                    if self.offsetX > 0 {
                        self.offsetX = min(28, self.offsetX * 0.4)
                        self.velocityX = 0
                    } else if self.offsetX < minOff {
                        self.offsetX = max(minOff - 28, minOff + (self.offsetX - minOff) * 0.4)
                        self.velocityX = 0
                    }
                    self.contentView.frame.origin.x = self.offsetX
                    return abs(self.velocityX) > 15 || self.offsetX > 0 || self.offsetX < minOff
                }
            }
        default:
            break
        }
    }

    @objc private func handleTap(_ sender: UIButton) { onSelectCandidate?(sender.tag) }
    @objc private func handleLongPress(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began, let btn = gesture.view as? UIButton else { return }
        onLongPressCandidate?(btn.tag)
    }
    @objc private func handleExpandTap() { onToggleExpand?() }
}

// MARK: - 20 条本地剪贴板面板（纯 UIView 纵向滚动）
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

    private var rowViews: [UIView] = []
    private var offsetY: CGFloat = 0
    private var contentHeight: CGFloat = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(white: 0.14, alpha: 0.97)
                : UIColor(white: 0.96, alpha: 0.97)
        }
        setupViews()
    }

    required init?(coder: NSCoder) { fatalError() }

    private func setupViews() {
        addSubview(headerBar)
        addSubview(headerDivider)
        addSubview(listClipView)
        listClipView.addSubview(listContentView)
        addSubview(emptyLabel)

        titleLabel.text = "剪贴板（最多20条）"
        titleLabel.font = .systemFont(ofSize: 15, weight: .semibold)
        titleLabel.textColor = .label
        headerBar.addSubview(titleLabel)

        clearAllButton.setTitle("清空", for: .normal)
        clearAllButton.titleLabel?.font = .systemFont(ofSize: 15, weight: .regular)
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
        rowViews.removeAll()
        offsetY = 0

        let items = ClipboardStore.shared.items
        emptyLabel.isHidden = !items.isEmpty
        clearAllButton.isHidden = items.isEmpty

        for (idx, text) in items.enumerated() {
            let row = UIView()
            row.backgroundColor = .clear

            let textBtn = UIButton(type: .system)
            let preview = text.replacingOccurrences(of: "\n", with: " ")
            textBtn.setTitle(preview, for: .normal)
            textBtn.setTitleColor(.label, for: .normal)
            textBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .regular)
            textBtn.titleLabel?.lineBreakMode = .byTruncatingTail
            textBtn.contentHorizontalAlignment = .left
            textBtn.tag = idx
            textBtn.addTarget(self, action: #selector(handleTapItem(_:)), for: .touchUpInside)
            row.addSubview(textBtn)

            let delBtn = UIButton(type: .system)
            let cfg = UIImage.SymbolConfiguration(pointSize: 15, weight: .regular)
            delBtn.setImage(UIImage(systemName: "xmark.circle.fill", withConfiguration: cfg), for: .normal)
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
        let w = bounds.width
        let h = bounds.height
        let headerH: CGFloat = 46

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
            if row.subviews.count >= 3 {
                row.subviews[0].frame = CGRect(x: 16, y: 0, width: max(0, w - 68), height: rowH)
                row.subviews[1].frame = CGRect(x: w - 48, y: 0, width: 44, height: rowH)
                row.subviews[2].frame = CGRect(x: 16, y: rowH - 0.5, width: max(0, w - 32), height: 0.5)
            }
        }
        contentHeight = max(CGFloat(rowViews.count) * rowH + 8, listH)
        let minOffsetY = min(0, listH - contentHeight)
        offsetY = max(minOffsetY, min(0, offsetY))
        listContentView.frame = CGRect(x: 0, y: offsetY, width: w, height: contentHeight)
    }

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        guard contentHeight > listClipView.bounds.height else { return }
        let dy = gesture.translation(in: listClipView).y
        gesture.setTranslation(.zero, in: listClipView)
        let minOffsetY = listClipView.bounds.height - contentHeight
        offsetY = max(minOffsetY, min(0, offsetY + dy))
        listContentView.frame.origin.y = offsetY
    }

    @objc private func handleTapItem(_ sender: UIButton) {
        let items = ClipboardStore.shared.items
        guard sender.tag >= 0 && sender.tag < items.count else { return }
        onSelectText?(items[sender.tag])
    }

    @objc private func handleDeleteItem(_ sender: UIButton) {
        ClipboardStore.shared.remove(at: sender.tag)
        reload()
    }

    @objc private func handleClearAll() {
        ClipboardStore.shared.clearAll()
        reload()
    }

    @objc private func handleClose() { onClose?() }
}

// MARK: - 展开态候选词网格面板（5 列铺满 + 物理惯性滑行/回弹 + 长按删词）
private final class ExpandedCandidateView: UIView {
    var onSelectCandidate: ((Int) -> Void)?
    var onLongPressCandidate: ((Int) -> Void)?
    var onCollapse: (() -> Void)?
    var onBackspace: (() -> Void)?

    private var allItems: [(index: Int, text: String)] = []
    private var singleCharOnly = false
    private var selectedStroke: Int? = nil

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

    private let bottomBar = UIView()
    private let bottomTopDivider = UIView()
    private let strokeTitleLabel = UILabel()
    private var strokeButtons: [UIButton] = []
    private let backspaceButton = UIButton(type: .system)

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        setupSubViews()
    }

    required init?(coder: NSCoder) { fatalError() }

    override func willMove(toWindow newWindow: UIWindow?) {
        super.willMove(toWindow: newWindow)
        if newWindow == nil { scroller.stop() }
    }

    private func setupSubViews() {
        gridClipView.clipsToBounds = true
        gridClipView.backgroundColor = .clear
        addSubview(gridClipView)
        gridClipView.addSubview(gridContentView)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handleVerticalPan(_:)))
        pan.cancelsTouchesInView = true
        gridClipView.addGestureRecognizer(pan)

        rightTabBar.backgroundColor = .clear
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
        rightTabBar.addSubview(allTabButton)
        rightTabBar.addSubview(singleTabButton)

        bottomBar.backgroundColor = .clear
        addSubview(bottomBar)

        bottomTopDivider.backgroundColor = UIColor.separator.withAlphaComponent(0.25)
        bottomBar.addSubview(bottomTopDivider)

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
        scroller.stop()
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
        rowSeparators.forEach { $0.removeFromSuperview() }
        rowSeparators.removeAll()
        offsetY = 0

        let items = filteredItems()
        let isAllMode = !singleCharOnly && selectedStroke == nil
        let firstPillBg = UIColor { trait in
            trait.userInterfaceStyle == .dark
                ? UIColor(white: 1.0, alpha: 0.18)
                : UIColor(white: 1.0, alpha: 0.96)
        }

        for (pos, item) in items.enumerated() {
            let btn = UIButton(type: .custom)
            btn.setTitle(item.text, for: .normal)
            btn.titleLabel?.font = .systemFont(ofSize: 20, weight: .regular)
            btn.titleLabel?.adjustsFontSizeToFitWidth = true
            btn.titleLabel?.minimumScaleFactor = 0.75
            btn.setTitleColor(.label, for: .normal)
            btn.setTitleColor(UIColor.label.withAlphaComponent(0.45), for: .highlighted)
            btn.contentHorizontalAlignment = .center
            btn.tag = item.index
            btn.addTarget(self, action: #selector(tapGridCandidate(_:)), for: .touchUpInside)

            let lp = UILongPressGestureRecognizer(target: self, action: #selector(longPressGridCandidate(_:)))
            lp.minimumPressDuration = 0.45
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

    private func columnSpan(for text: String) -> Int {
        if singleCharOnly || selectedStroke != nil { return 1 }
        let len = text.count
        if len <= 2 { return 1 }
        if len <= 4 { return 2 }
        if len <= 6 { return 3 }
        return 5
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let w = bounds.width
        let h = bounds.height
        let bottomH: CGFloat = 44
        let rightW: CGFloat = 56
        let topH = max(0, h - bottomH)

        gridClipView.frame = CGRect(x: 0, y: 0, width: max(0, w - rightW), height: topH)
        rightTabBar.frame = CGRect(x: w - rightW, y: 0, width: rightW, height: topH)
        rightDivider.frame = CGRect(x: 0, y: 8, width: 0.5, height: max(0, topH - 16))
        bottomBar.frame = CGRect(x: 0, y: h - bottomH, width: w, height: bottomH)
        bottomTopDivider.frame = CGRect(x: 0, y: 0, width: w, height: 0.5)

        collapseButton.frame = CGRect(x: 0, y: 0, width: rightW, height: 48)
        let tabW: CGFloat = 44
        let tabH: CGFloat = 30
        let tabStartY = max(56, topH * 0.42)
        allTabButton.frame = CGRect(x: (rightW - tabW) * 0.5, y: tabStartY, width: tabW, height: tabH)
        singleTabButton.frame = CGRect(x: (rightW - tabW) * 0.5, y: tabStartY + tabH + 10, width: tabW, height: tabH)

        let titleW: CGFloat = 48
        let backW: CGFloat = 48
        strokeTitleLabel.frame = CGRect(x: 6, y: 0, width: titleW, height: bottomH)
        backspaceButton.frame = CGRect(x: w - backW - 4, y: 0, width: backW, height: bottomH)

        let strokeAreaX = titleW + 8
        let strokeAreaW = max(0, w - strokeAreaX - backW - 8)
        let eachW = strokeAreaW / CGFloat(max(1, strokeButtons.count))
        for (i, btn) in strokeButtons.enumerated() {
            btn.frame = CGRect(x: strokeAreaX + CGFloat(i) * eachW + 2, y: 5, width: max(20, eachW - 4), height: bottomH - 10)
        }

        rowSeparators.forEach { $0.removeFromSuperview() }
        rowSeparators.removeAll()

        let areaW = gridClipView.bounds.width
        let rowH: CGFloat = 45
        let maxCols = 5

        var rows: [[(btn: UIButton, span: Int)]] = []
        var currentRow: [(btn: UIButton, span: Int)] = []
        var currentSpan = 0

        for btn in gridButtons {
            let span = columnSpan(for: btn.title(for: .normal) ?? "")
            if currentSpan + span > maxCols && !currentRow.isEmpty {
                rows.append(currentRow)
                currentRow = []
                currentSpan = 0
            }
            currentRow.append((btn, span))
            currentSpan += span
        }
        if !currentRow.isEmpty {
            rows.append(currentRow)
        }

        let isAllMode = !singleCharOnly && selectedStroke == nil
        for (rowIndex, row) in rows.enumerated() {
            let y = CGFloat(rowIndex) * rowH
            let totalSpan = row.reduce(0) { $0 + $1.span }
            let isLastRow = (rowIndex == rows.count - 1)
            let denom = CGFloat((!isLastRow || totalSpan >= maxCols) ? max(1, totalSpan) : maxCols)

            var x: CGFloat = 0
            for (colIndex, item) in row.enumerated() {
                let cellW = areaW * CGFloat(item.span) / denom
                if isAllMode && rowIndex == 0 && colIndex == 0 {
                    item.btn.frame = CGRect(x: x + 6, y: y + 4, width: max(20, cellW - 12), height: rowH - 8)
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
    }

    @objc private func handleVerticalPan(_ gesture: UIPanGestureRecognizer) {
        let minOffsetY = min(0, gridClipView.bounds.height - contentHeight)
        switch gesture.state {
        case .began:
            scroller.stop()
        case .changed:
            let dy = gesture.translation(in: gridClipView).y
            gesture.setTranslation(.zero, in: gridClipView)
            if (offsetY > 0 && dy > 0) || (offsetY < minOffsetY && dy < 0) {
                offsetY += dy * 0.35
            } else {
                offsetY += dy
            }
            gridContentView.frame.origin.y = offsetY
        case .ended, .cancelled:
            velocityY = gesture.velocity(in: gridClipView).y
            scroller.start(initialVelocity: velocityY) { [weak self] dt in
                guard let self = self else { return false }
                let minOff = min(0, self.gridClipView.bounds.height - self.contentHeight)
                if self.offsetY > 0 {
                    self.velocityY = 0
                    self.offsetY *= pow(0.0015, dt)
                    if abs(self.offsetY) < 0.5 {
                        self.offsetY = 0
                        self.gridContentView.frame.origin.y = 0
                        return false
                    }
                    self.gridContentView.frame.origin.y = self.offsetY
                    return true
                } else if self.offsetY < minOff {
                    self.velocityY = 0
                    let delta = minOff - self.offsetY
                    self.offsetY = minOff - delta * pow(0.0015, dt)
                    if abs(minOff - self.offsetY) < 0.5 {
                        self.offsetY = minOff
                        self.gridContentView.frame.origin.y = minOff
                        return false
                    }
                    self.gridContentView.frame.origin.y = self.offsetY
                    return true
                } else {
                    self.offsetY += self.velocityY * dt
                    self.velocityY *= pow(0.035, dt)
                    if self.offsetY > 0 {
                        self.offsetY = min(28, self.offsetY * 0.4)
                        self.velocityY = 0
                    } else if self.offsetY < minOff {
                        self.offsetY = max(minOff - 28, minOff + (self.offsetY - minOff) * 0.4)
                        self.velocityY = 0
                    }
                    self.gridContentView.frame.origin.y = self.offsetY
                    return abs(self.velocityY) > 15 || self.offsetY > 0 || self.offsetY < minOff
                }
            }
        default:
            break
        }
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
    private let rimeQueue = DispatchQueue(label: "com.custom.ime.rimeQueue", qos: .userInteractive)
    private let genLock = NSLock()
    private var latestGeneration: UInt64 = 0

    private let impactFeedback = UIImpactFeedbackGenerator(style: .light)
    private let mediumFeedback = UIImpactFeedbackGenerator(style: .medium)
    private let selectionFeedback = UISelectionFeedbackGenerator()
    private let audioClickView = ClickableAudioView()

    private var mode: KeyboardMode = .pinyin
    private var isEnglishMode = false
    private var isSecureField = false
    private var lastAppliedTraitsKey: String = ""
    private var shiftState: ShiftState = .off
    private var lastShiftTapTime: TimeInterval = 0
    private var isCandidatesExpanded = false

    private var currentPreedit: String = ""
    private var currentRawInput: String = ""
    private var currentLexiconMatches: [String] = []
    private var currentUserPhraseMatches: [String] = []
    private var currentRimeCandidates: [String] = []
    private var currentEmojiMatches: [String] = []
    private var currentNextWordSuggestions: [String] = []
    private var displayCandidates: [String] = []

    // 用户自造词跟踪（跨步拆选 + 连续单字拼接）
    private var activeCompositionRaw: String = ""
    private var activeCompositionSpaced: String = ""
    private var activeSelectionSteps: Int = 0
    private var lastSingleCommitPinyin: String = ""
    private var lastSingleCommitWord: String = ""
    private var lastSingleCommitTime: TimeInterval = 0

    // iOS 系统自定义短语缓存
    private var systemLexiconMap: [String: [String]] = [:]

    // 单次粘贴框状态
    private var lastProcessedPasteboardChangeCount: Int = -1
    private var pendingPasteBannerText: String?

    // 删除键长按分段加速连删 + 上滑清空 / 下滑恢复
    private var backspaceTimer: Timer?
    private var backspaceTickCount: Int = 0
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

    // 触控视觉追踪（按下即刻提交，彻底杜绝丢键）
    private var highlightedTouches: [ObjectIdentifier: KeyCapView] = [:]
    private var cachedLetterFrames: [String: CGRect] = [:]
    private var cachedLetterUnionRect: CGRect = .null

    // 移除了英文句点 "."，输小数/版本号不再自动跳回拼音
    private let numberPanelAutoReturnSymbols: Set<String> = [
        "。", "，", "、", "？", "！", "；", "）", "”"
    ]

    // MARK: UI 容器与约束
    private var keyboardHeightConstraint: NSLayoutConstraint!
    private var containerLeadingConstraint: NSLayoutConstraint!
    private var containerTrailingConstraint: NSLayoutConstraint!

    private let topBar = UIView()
    private let candidateBar = CandidateBarView()
    private let expandedCandidateView = ExpandedCandidateView()
    private let clipboardOverlay = ClipboardOverlayView()

    // 长按删词确认条
    private let deleteConfirmBar = UIView()
    private let deleteConfirmLabel = UILabel()
    private var pendingDeleteWord: String?

    private let pasteBannerButton = UIButton(type: .system)
    private let pastePreviewLabel = UILabel()
    private let pasteSubLabel = UILabel()
    private let clipboardEntryButton = UIButton(type: .system)

    private let oneHandRestoreButton = UIButton(type: .system)

    private let keyboardContainer = UIView()
    private let pinyinPanel = UIView()
    private let numberPanel = UIView()
    private let symbolPanel = UIView()

    private var letterKeyViews: [String: KeyCapView] = [:]
    private var shiftKeyButton: UIButton!
    private var returnKeyButtons: [UIButton] = []
    private var langToggleButtons: [UIButton] = []
    private var spaceBadgeLabels: [UILabel] = []

    private var row1Caps: [KeyCapView] = []
    private var row2Caps: [KeyCapView] = []
    private var row3Caps: [KeyCapView] = []
    private var pinyinRow1View = UIView()
    private var pinyinRow2View = UIView()
    private var pinyinRow3View = UIView()
    private var pinyinBackspaceBtn: UIButton!

    private let settingsOverlay = UIView()
    private let settingsStatusLabel = UILabel()
    private var oneHandSegment: UISegmentedControl?

    // MARK: - 生命周期
    override func viewDidLoad() {
        super.viewDidLoad()
        audioClickView.frame = .zero
        view.addSubview(audioClickView)

        view.isMultipleTouchEnabled = true
        keyboardContainer.isMultipleTouchEnabled = true
        pinyinPanel.isMultipleTouchEnabled = true
        pinyinRow1View.isMultipleTouchEnabled = true
        pinyinRow2View.isMultipleTouchEnabled = true
        pinyinRow3View.isMultipleTouchEnabled = true

        setupKeyboardHeight()
        setupBaseAppearance()
        setupRimeEngine()
        loadSystemCustomPhrases()
        setupTopBar()
        setupKeyboardPanels()
        setupOneHandRestoreButton()
        setupExpandedOverlay()
        setupClipboardOverlay()
        setupSettingsOverlay()
        setupDeleteConfirmBar()
        refreshReturnKeyAppearance()
        refreshLanguageUI()
        refreshShiftAppearance()
        refreshTopBarState()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        impactFeedback.prepare()
        adaptToInputTraitsIfNeeded(force: false)
        checkPasteboardOnAppear()
        refreshReturnKeyAppearance()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 退后台主动触发 Rime 与本地自造词安全落盘，防止进程回收丢词频
        UserPhraseStore.shared.flushToDisk()
        rimeQueue.async { [weak self] in
            self?.rimeBridge.syncUserData()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateAdaptiveLayoutMetrics()
        layoutPinyinRowsEqually()
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        adaptToInputTraitsIfNeeded(force: false)
        refreshReturnKeyAppearance()
    }

    // MARK: - 渲染合并代数锁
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

    // MARK: - 系统输入框场景自动感知（密码 / 数字 / 网址邮箱）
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
            setEnglishMode(true, commitComposing: false)
            switchMode(to: .pinyin)
            return
        }

        switch kbType {
        case .numberPad, .decimalPad, .phonePad, .numbersAndPunctuation:
            switchMode(to: .numbers)
        case .URL, .emailAddress, .asciiCapable, .twitter, .webSearch:
            setEnglishMode(true, commitComposing: false)
            switchMode(to: .pinyin)
        default:
            setEnglishMode(false, commitComposing: false)
            switchMode(to: .pinyin)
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

    // MARK: - 高度、横屏自适应与单手模式布局
    private func setupKeyboardHeight() {
        keyboardHeightConstraint = view.heightAnchor.constraint(equalToConstant: 274)
        keyboardHeightConstraint.priority = .required - 1
        keyboardHeightConstraint.isActive = true
    }

    private func updateAdaptiveLayoutMetrics() {
        let w = view.bounds.width
        guard w > 0 else { return }

        let isLandscape = w > 500
        let targetHeight: CGFloat = isLandscape ? 204 : 274
        if abs(keyboardHeightConstraint.constant - targetHeight) > 0.5 {
            keyboardHeightConstraint.constant = targetHeight
        }

        let oneHand = isLandscape ? 0 : settings.oneHandedMode
        let margin = floor(w * 0.17)
        let targetLeading: CGFloat
        let targetTrailing: CGFloat
        switch oneHand {
        case 1: // 左手单手
            targetLeading = 4
            targetTrailing = -margin
        case 2: // 右手单手
            targetLeading = margin
            targetTrailing = -4
        default:
            targetLeading = 4
            targetTrailing = -4
        }

        if abs(containerLeadingConstraint.constant - targetLeading) > 0.5 ||
           abs(containerTrailingConstraint.constant - targetTrailing) > 0.5 {
            containerLeadingConstraint.constant = targetLeading
            containerTrailingConstraint.constant = targetTrailing
        }

        oneHandRestoreButton.isHidden = (oneHand == 0) || isCandidatesExpanded || !settingsOverlay.isHidden || !clipboardOverlay.isHidden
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

        let schemaId = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            self.rimeBridge.start(withSharedDataDir: sharedDir, userDataDir: userDir)
            _ = self.rimeBridge.selectSchema(schemaId)
        }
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
        candidateBar.onLongPressCandidate = { [weak self] idx in
            self?.handleLongPressCandidate(at: idx)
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

        let clipCfg = UIImage.SymbolConfiguration(pointSize: 17, weight: .regular)
        clipboardEntryButton.setImage(UIImage(systemName: "doc.on.clipboard", withConfiguration: clipCfg), for: .normal)
        clipboardEntryButton.tintColor = UIColor.secondaryLabel.withAlphaComponent(0.55)
        clipboardEntryButton.translatesAutoresizingMaskIntoConstraints = false
        clipboardEntryButton.addTarget(self, action: #selector(handleOpenClipboard), for: .touchUpInside)
        topBar.addSubview(clipboardEntryButton)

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
            pasteBannerButton.leadingAnchor.constraint(equalTo: topBar.leadingAnchor, constant: 56),
            pasteBannerButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor, constant: -56),

            pasteVStack.centerXAnchor.constraint(equalTo: pasteBannerButton.centerXAnchor),
            pasteVStack.centerYAnchor.constraint(equalTo: pasteBannerButton.centerYAnchor),
            pasteVStack.leadingAnchor.constraint(greaterThanOrEqualTo: pasteBannerButton.leadingAnchor, constant: 4),
            pasteVStack.trailingAnchor.constraint(lessThanOrEqualTo: pasteBannerButton.trailingAnchor, constant: -4),

            clipboardEntryButton.topAnchor.constraint(equalTo: topBar.topAnchor),
            clipboardEntryButton.bottomAnchor.constraint(equalTo: topBar.bottomAnchor),
            clipboardEntryButton.trailingAnchor.constraint(equalTo: topBar.trailingAnchor),
            clipboardEntryButton.widthAnchor.constraint(equalToConstant: 56)
        ])
    }

    // MARK: - 长按删除自造词确认条
    private func setupDeleteConfirmBar() {
        deleteConfirmBar.backgroundColor = UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(white: 0.16, alpha: 0.98) : UIColor(white: 0.97, alpha: 0.98)
        }
        deleteConfirmBar.isHidden = true
        deleteConfirmBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(deleteConfirmBar)

        deleteConfirmLabel.font = .systemFont(ofSize: 15, weight: .medium)
        deleteConfirmLabel.textColor = .label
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
            deleteConfirmBar.topAnchor.constraint(equalTo: view.topAnchor),
            deleteConfirmBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            deleteConfirmBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            deleteConfirmBar.heightAnchor.constraint(equalToConstant: 50),

            deleteConfirmLabel.leadingAnchor.constraint(equalTo: deleteConfirmBar.leadingAnchor, constant: 16),
            deleteConfirmLabel.centerYAnchor.constraint(equalTo: deleteConfirmBar.centerYAnchor),

            confirmBtn.trailingAnchor.constraint(equalTo: deleteConfirmBar.trailingAnchor, constant: -14),
            confirmBtn.centerYAnchor.constraint(equalTo: deleteConfirmBar.centerYAnchor),

            cancelBtn.trailingAnchor.constraint(equalTo: confirmBtn.leadingAnchor, constant: -16),
            cancelBtn.centerYAnchor.constraint(equalTo: deleteConfirmBar.centerYAnchor)
        ])
    }

    private func handleLongPressCandidate(at index: Int) {
        guard !currentPreedit.isEmpty, index >= 0 && index < displayCandidates.count else { return }
        let word = displayCandidates[index]
        guard currentUserPhraseMatches.contains(word) else { return }

        mediumFeedback.impactOccurred()
        pendingDeleteWord = word
        deleteConfirmLabel.text = "删除自造词「\(word)」？"
        deleteConfirmBar.isHidden = false
        view.bringSubviewToFront(deleteConfirmBar)
    }

    @objc private func handleCancelDeletePhrase() {
        pendingDeleteWord = nil
        deleteConfirmBar.isHidden = true
    }

    @objc private func handleConfirmDeletePhrase() {
        if let word = pendingDeleteWord {
            let rawKey = activeCompositionRaw.isEmpty ? currentRawInput : activeCompositionRaw
            UserPhraseStore.shared.remove(pinyin: rawKey, word: word)
            pendingDeleteWord = nil
            deleteConfirmBar.isHidden = true
            rebuildDisplayCandidates()
            refreshTopBarState()
            if isCandidatesExpanded {
                expandedCandidateView.update(candidates: displayCandidates, resetFilter: false)
            }
        }
    }

    // MARK: - 展开态候选词网格覆盖层
    private func setupExpandedOverlay() {
        expandedCandidateView.isHidden = true
        expandedCandidateView.translatesAutoresizingMaskIntoConstraints = false
        expandedCandidateView.onSelectCandidate = { [weak self] idx in
            self?.selectCandidate(at: idx)
        }
        expandedCandidateView.onLongPressCandidate = { [weak self] idx in
            self?.handleLongPressCandidate(at: idx)
        }
        expandedCandidateView.onCollapse = { [weak self] in
            self?.toggleExpandedCandidates()
        }
        expandedCandidateView.onBackspace = { [weak self] in
            self?.triggerFeedback()
            self?.performBackspace()
        }
        view.addSubview(expandedCandidateView)

        NSLayoutConstraint.activate([
            expandedCandidateView.topAnchor.constraint(equalTo: view.topAnchor),
            expandedCandidateView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            expandedCandidateView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            expandedCandidateView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    // MARK: - 20 条剪贴板历史覆盖层
    private func setupClipboardOverlay() {
        clipboardOverlay.isHidden = true
        clipboardOverlay.translatesAutoresizingMaskIntoConstraints = false
        clipboardOverlay.onSelectText = { [weak self] text in
            guard let self = self else { return }
            self.triggerFeedback()
            self.dismissPasteBannerIfNeeded()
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

    @objc private func handleOpenClipboard() {
        triggerFeedback()
        clipboardOverlay.reload()
        clipboardOverlay.isHidden = false
        updateAdaptiveLayoutMetrics()
    }

    private func toggleExpandedCandidates() {
        triggerFeedback()
        setExpandedCandidates(!isCandidatesExpanded)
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
            let gen = nextGeneration()
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                let snap = self.rimeBridge.fetchSnapshot(120)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen), self.isCandidatesExpanded else { return }
                    self.currentPreedit = snap.preeditText
                    self.currentRawInput = snap.rawInput
                    self.currentRimeCandidates = snap.candidates
                    self.rebuildDisplayCandidates()
                    self.expandedCandidateView.update(candidates: self.displayCandidates, resetFilter: true)
                }
            }
        } else {
            refreshTopBarState()
        }
    }

    // MARK: - 三套键盘面板
    private func setupKeyboardPanels() {
        keyboardContainer.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(keyboardContainer)

        containerLeadingConstraint = keyboardContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 4)
        containerTrailingConstraint = keyboardContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -4)

        NSLayoutConstraint.activate([
            keyboardContainer.topAnchor.constraint(equalTo: topBar.bottomAnchor, constant: 6),
            containerLeadingConstraint,
            containerTrailingConstraint,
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

        shiftKeyButton = makeFunctionButton(title: nil, symbolName: "shift", action: #selector(handleShiftTap))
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
        // 先强制完成 StackView 子行布局，保证后续坐标系转换 100% 精准
        pinyinPanel.layoutIfNeeded()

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

        let sideGap: CGFloat = 10
        let sideBtnW = max(36, row3StartX - sideGap)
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
        //  generous 外扩，确保第三行底部与行间缝隙绝不漏触
        cachedLetterUnionRect = unionRect.insetBy(dx: -12, dy: -10)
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

        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showCustomBadge: true, enableSettingsLongPress: false))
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

        vStack.addArrangedSubview(makeBottomRow(leftTitle: "拼音", leftAction: #selector(switchToPinyin), showCustomBadge: true, enableSettingsLongPress: false))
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

    // 底部行：123 + 中/英切换（参考图 2 原生 emoji 键位）+ 空格 + 发送/换行
    private func makeBottomRow(leftTitle: String, leftAction: Selector, showCustomBadge: Bool, enableSettingsLongPress: Bool) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 6

        let leftBtn = makeFunctionButton(title: leftTitle, symbolName: nil, action: leftAction)
        if enableSettingsLongPress {
            let lp = UILongPressGestureRecognizer(target: self, action: #selector(handleOpenSettings(_:)))
            lp.minimumPressDuration = 0.45
            lp.delaysTouchesBegan = false
            leftBtn.addGestureRecognizer(lp)
        }

        let langBtn = makeFunctionButton(title: "中", symbolName: nil, action: #selector(handleToggleLanguage))
        langBtn.titleLabel?.font = .systemFont(ofSize: 16, weight: .medium)
        langToggleButtons.append(langBtn)

        let spaceBtn = UIButton(type: .system)
        spaceBtn.setTitle(showCustomBadge ? "" : "␣", for: .normal)
        spaceBtn.setTitleColor(.label, for: .normal)
        spaceBtn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.36, alpha: 0.96) : .white }
        spaceBtn.layer.cornerRadius = 8.5
        spaceBtn.layer.cornerCurve = .continuous
        spaceBtn.layer.shadowColor = UIColor.black.cgColor
        spaceBtn.layer.shadowOpacity = 0.14
        spaceBtn.layer.shadowOffset = CGSize(width: 0, height: 1)
        spaceBtn.layer.shadowRadius = 0.8
        spaceBtn.addTarget(self, action: #selector(handleSpaceTap), for: .touchUpInside)

        if showCustomBadge {
            let badgeLabel = UILabel()
            badgeLabel.text = "ii."
            badgeLabel.font = .systemFont(ofSize: 12, weight: .regular)
            badgeLabel.textColor = .tertiaryLabel
            badgeLabel.translatesAutoresizingMaskIntoConstraints = false
            spaceBtn.addSubview(badgeLabel)
            NSLayoutConstraint.activate([
                badgeLabel.trailingAnchor.constraint(equalTo: spaceBtn.trailingAnchor, constant: -9),
                badgeLabel.bottomAnchor.constraint(equalTo: spaceBtn.bottomAnchor, constant: -5)
            ])
            spaceBadgeLabels.append(badgeLabel)
        }

        let trackpadLongPress = UILongPressGestureRecognizer(target: self, action: #selector(handleSpaceTrackpad(_:)))
        trackpadLongPress.minimumPressDuration = 0.22
        trackpadLongPress.allowableMovement = .greatestFiniteMagnitude
        trackpadLongPress.delaysTouchesBegan = false
        spaceBtn.addGestureRecognizer(trackpadLongPress)

        let retBtn = makeFunctionButton(title: "换行", symbolName: nil, action: #selector(handleReturnTap))
        returnKeyButtons.append(retBtn)

        row.addArrangedSubview(leftBtn)
        row.addArrangedSubview(langBtn)
        row.addArrangedSubview(spaceBtn)
        row.addArrangedSubview(retBtn)

        leftBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.14).isActive = true
        langBtn.widthAnchor.constraint(equalTo: row.widthAnchor, multiplier: 0.125).isActive = true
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
        lp.delaysTouchesBegan = false
        btn.addGestureRecognizer(lp)
        return btn
    }

    // MARK: - 独立中/英状态切换与小写英文直出
    @objc private func handleToggleLanguage() {
        triggerFeedback()
        if mode != .pinyin {
            switchMode(to: .pinyin)
        }
        setEnglishMode(!isEnglishMode, commitComposing: true)
    }

    private func setEnglishMode(_ english: Bool, commitComposing: Bool) {
        if isEnglishMode == english {
            refreshLanguageUI()
            return
        }
        isEnglishMode = english
        currentNextWordSuggestions = []

        if english && commitComposing && !currentPreedit.isEmpty {
            let raw = (currentRawInput.isEmpty ? currentPreedit : currentRawInput)
                .replacingOccurrences(of: " ", with: "")
            let gen = nextGeneration()
            rimeQueue.async { [weak self] in
                self?.rimeBridge.clearComposition()
                DispatchQueue.main.async {
                    guard let self = self, self.isLatestGeneration(gen) else { return }
                    self.resetComposingStateOnMain()
                    if !raw.isEmpty {
                        self.textDocumentProxy.insertText(raw)
                    }
                }
            }
        }

        if english {
            shiftState = .off
        }
        refreshLanguageUI()
        refreshShiftAppearance()
        refreshTopBarState()
    }

    private func refreshLanguageUI() {
        let langTitle = isEnglishMode ? "英" : "中"
        for btn in langToggleButtons {
            btn.setTitle(langTitle, for: .normal)
        }
        let badgeText = isEnglishMode ? "EN" : "ii."
        for lbl in spaceBadgeLabels {
            lbl.text = badgeText
        }
        refreshLetterKeyCase()
    }

    private func refreshLetterKeyCase() {
        // 中文拼音态保持大写键帽；英文直出态默认小写，按 Shift 时切大写
        let showUpper = !isEnglishMode || (shiftState != .off)
        for (lower, cap) in letterKeyViews {
            let target = showUpper ? lower.uppercased() : lower
            if cap.titleLabel.text != target {
                cap.titleLabel.text = target
            }
        }
    }

    // MARK: - 删除键长按分段加速连删（1秒后提速）+ 上滑清空 / 下滑恢复
    @objc private func handleBackspaceLongPress(_ gesture: UILongPressGestureRecognizer) {
        let loc = gesture.location(in: view)
        switch gesture.state {
        case .began:
            dismissPasteBannerIfNeeded()
            backspaceStartPoint = loc
            backspaceSwipeHandled = false
            backspaceTickCount = 0
            backspaceSnapshotBefore = textDocumentProxy.documentContextBeforeInput ?? ""
            backspaceSnapshotAfter = textDocumentProxy.documentContextAfterInput ?? ""
            mediumFeedback.prepare()

            backspaceTimer?.invalidate()
            backspaceTimer = Timer.scheduledTimer(withTimeInterval: 0.045, repeats: true) { [weak self] _ in
                guard let self = self, !self.backspaceSwipeHandled else { return }
                self.backspaceTickCount += 1
                // 前 1 秒每 2 拍删 1 次（90ms），1 秒后每拍删 1 次（45ms）加速
                if self.backspaceTickCount <= 22 && (self.backspaceTickCount % 2 != 0) {
                    return
                }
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
            backspaceTickCount = 0

        default:
            break
        }
    }

    private func clearAllTextInInputBox() {
        mediumFeedback.impactOccurred()
        currentNextWordSuggestions = []
        clearComposingUI()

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
        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? 120 : 12
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                let key: Int32 = steps < 0 ? 0xFF51 : 0xFF53
                for _ in 0..<abs(steps) {
                    _ = self.rimeBridge.processKey(key, modifiers: 0)
                }
                guard self.isLatestGeneration(gen) else { return }
                let snap = self.rimeBridge.fetchSnapshot(limit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.applyRimeSnapshot(snap)
                }
            } else {
                DispatchQueue.main.async {
                    self.textDocumentProxy.adjustTextPosition(byCharacterOffset: steps)
                }
            }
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

    // MARK: - 拼音区瞬时按下触发（Touch-Down Commit，彻底根治快打漏键与不跟手）
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard mode == .pinyin, !isTrackpadMode, !isCandidatesExpanded,
              settingsOverlay.isHidden, clipboardOverlay.isHidden else { return }

        if cachedLetterFrames.isEmpty { rebuildCachedLetterFrames() }

        for touch in touches {
            let pt = touch.location(in: pinyinPanel)
            guard let hit = resolveTouchInPinyinPanel(at: pt),
                  let cap = letterKeyViews[hit.primary] else { continue }

            cap.updateAppearance(highlighted: true)
            highlightedTouches[ObjectIdentifier(touch)] = cap

            // 按下即刻提交，彻底消除抬起延迟与系统手势取消导致的漏键
            triggerFeedback()
            handleLetterInput(primary: hit.primary, fallback: hit.fallback)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        for touch in touches {
            if let cap = highlightedTouches.removeValue(forKey: ObjectIdentifier(touch)) {
                cap.updateAppearance(highlighted: false)
            }
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        for touch in touches {
            if let cap = highlightedTouches.removeValue(forKey: ObjectIdentifier(touch)) {
                cap.updateAppearance(highlighted: false)
            }
        }
    }

    private func resolveTouchInPinyinPanel(at point: CGPoint) -> PinyinTouchCorrector.HitResult? {
        guard cachedLetterUnionRect.contains(point) else { return nil }
        return PinyinTouchCorrector.resolveKey(
            at: point,
            keyFrames: cachedLetterFrames,
            currentPreedit: isEnglishMode ? "" : currentPreedit,
            dynamicHitboxEnabled: !isEnglishMode && settings.dynamicHitboxEnabled
        )
    }

    // MARK: - 字母输入与后台队列异步 Rime 引擎
    private func handleLetterInput(primary: String, fallback: String?) {
        dismissPasteBannerIfNeeded()
        deleteConfirmBar.isHidden = true
        currentNextWordSuggestions = []

        // 英文直出态或密码框：绕过 Rime 直接输出
        if isEnglishMode || isSecureField {
            let output = (shiftState != .off) ? primary.uppercased() : primary.lowercased()
            textDocumentProxy.insertText(output)
            if shiftState == .single {
                shiftState = .off
                refreshShiftAppearance()
                refreshLetterKeyCase()
            }
            return
        }

        if currentPreedit.isEmpty && shiftState != .off {
            textDocumentProxy.insertText(primary.uppercased())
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
        let limit = isCandidatesExpanded ? 120 : 12
        let gen = nextGeneration()

        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            let wasEmpty = !self.rimeBridge.isComposing()
            _ = self.rimeBridge.processKey(Int32(ascii), modifiers: 0)

            // 1. 不可能拼音后缀实时修正（如 yiu -> you）
            if adjacentOn, let rawNow = self.rimeBridge.rawInput(), !rawNow.isEmpty {
                if let fix = PinyinTouchCorrector.matchImpossibleSuffix(rawInput: rawNow, skipFirstKey: skipFirst) {
                    for _ in 0..<fix.deleteCount {
                        _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                    }
                    for scalar in fix.replacement.unicodeScalars {
                        _ = self.rimeBridge.processKey(Int32(scalar.value), modifiers: 0)
                    }
                }
            }

            // 2. 渲染合并：若队列中已有后续按键，跳过中间态快照
            guard self.isLatestGeneration(gen) else { return }

            var snap = self.rimeBridge.fetchSnapshot(limit)

            // 3. 兜底邻键纠错
            if adjacentOn,
               snap.candidates.isEmpty,
               !(wasEmpty && skipFirst),
               let altCode = altAscii {
                _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                _ = self.rimeBridge.processKey(Int32(altCode), modifiers: 0)
                let altSnap = self.rimeBridge.fetchSnapshot(limit)
                if !altSnap.candidates.isEmpty {
                    snap = altSnap
                } else {
                    _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                    _ = self.rimeBridge.processKey(Int32(ascii), modifiers: 0)
                    snap = self.rimeBridge.fetchSnapshot(limit)
                }
            }

            DispatchQueue.main.async {
                guard self.isLatestGeneration(gen) else { return }
                self.applyRimeSnapshot(snap)
            }
        }
    }

    @objc private func handleShiftTap() {
        triggerFeedback()
        if !isEnglishMode && !currentPreedit.isEmpty {
            let gen = nextGeneration()
            let limit = isCandidatesExpanded ? 120 : 12
            rimeQueue.async { [weak self] in
                guard let self = self else { return }
                _ = self.rimeBridge.processKey(0x27, modifiers: 0)
                guard self.isLatestGeneration(gen) else { return }
                let snap = self.rimeBridge.fetchSnapshot(limit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.applyRimeSnapshot(snap)
                }
            }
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
        refreshLetterKeyCase()
    }

    @objc private func handleSpaceTap() {
        guard !isTrackpadMode else { return }
        dismissPasteBannerIfNeeded()
        deleteConfirmBar.isHidden = true
        triggerFeedback()

        if !currentPreedit.isEmpty && !displayCandidates.isEmpty {
            selectCandidate(at: 0)
            return
        }

        currentNextWordSuggestions = []
        refreshTopBarState()

        if isEnglishMode || isSecureField {
            textDocumentProxy.insertText(" ")
            if mode != .pinyin { switchMode(to: .pinyin) }
            return
        }

        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? 120 : 12
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                _ = self.rimeBridge.selectCandidateGlobal(0)
                let snap = self.rimeBridge.fetchSnapshot(limit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.applyRimeSnapshot(snap)
                }
            } else {
                DispatchQueue.main.async {
                    self.lastSingleCommitWord = ""
                    self.textDocumentProxy.insertText(" ")
                    if self.mode != .pinyin {
                        self.switchMode(to: .pinyin)
                    }
                }
            }
        }
    }

    @objc private func handleReturnTap() {
        dismissPasteBannerIfNeeded()
        deleteConfirmBar.isHidden = true
        currentNextWordSuggestions = []
        triggerFeedback()

        if isEnglishMode || isSecureField || currentPreedit.isEmpty {
            lastSingleCommitWord = ""
            refreshTopBarState()
            textDocumentProxy.insertText("\n")
            return
        }

        let gen = nextGeneration()
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                let raw = (self.rimeBridge.rawInput() ?? self.rimeBridge.preeditText() ?? "")
                    .replacingOccurrences(of: " ", with: "")
                self.rimeBridge.clearComposition()
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.resetComposingStateOnMain()
                    if !raw.isEmpty {
                        self.textDocumentProxy.insertText(raw)
                    }
                }
            } else {
                DispatchQueue.main.async {
                    self.lastSingleCommitWord = ""
                    self.textDocumentProxy.insertText("\n")
                }
            }
        }
    }

    @objc private func handleBackspaceTap() {
        dismissPasteBannerIfNeeded()
        deleteConfirmBar.isHidden = true
        triggerFeedback()
        performBackspace()
    }

    private func performBackspace() {
        currentNextWordSuggestions = []
        if isEnglishMode || isSecureField {
            lastSingleCommitWord = ""
            refreshTopBarState()
            textDocumentProxy.deleteBackward()
            return
        }

        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? 120 : 12
        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            if self.rimeBridge.isComposing() {
                _ = self.rimeBridge.processKey(0xFF08, modifiers: 0)
                guard self.isLatestGeneration(gen) else { return }
                let snap = self.rimeBridge.fetchSnapshot(limit)
                DispatchQueue.main.async {
                    guard self.isLatestGeneration(gen) else { return }
                    self.applyRimeSnapshot(snap)
                }
            } else {
                DispatchQueue.main.async {
                    self.lastSingleCommitWord = ""
                    self.refreshTopBarState()
                    self.textDocumentProxy.deleteBackward()
                }
            }
        }
    }

    @objc private func handleSymbolTap(_ sender: UIButton) {
        guard let sym = sender.title(for: .normal) else { return }
        dismissPasteBannerIfNeeded()
        deleteConfirmBar.isHidden = true
        currentNextWordSuggestions = []
        triggerFeedback()
        lastSingleCommitWord = ""

        if !currentPreedit.isEmpty && !displayCandidates.isEmpty {
            selectCandidate(at: 0)
            rimeQueue.async { [weak self] in
                DispatchQueue.main.async {
                    self?.textDocumentProxy.insertText(sym)
                    if let self = self, self.mode == .symbols || self.numberPanelAutoReturnSymbols.contains(sym) {
                        self.switchMode(to: .pinyin)
                    }
                }
            }
        } else {
            textDocumentProxy.insertText(sym)
            refreshTopBarState()
            if mode == .symbols || numberPanelAutoReturnSymbols.contains(sym) {
                switchMode(to: .pinyin)
            }
        }
    }

    // MARK: - 主线程应用 Rime 快照 + 自动记忆自造词 + 触发上屏后联想
    private func applyRimeSnapshot(_ snap: RimeSnapshot) {
        var committedWord: String? = nil
        if let committed = snap.commitText, !committed.isEmpty {
            textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
            textDocumentProxy.unmarkText()
            textDocumentProxy.insertText(committed)
            committedWord = committed
            if !isSecureField {
                handleCommittedPhraseLearning(committed: committed)
            }
        }

        let prevWasEmpty = currentPreedit.isEmpty
        currentPreedit = snap.preeditText
        currentRawInput = snap.rawInput
        currentRimeCandidates = snap.candidates

        if !currentRawInput.isEmpty && activeCompositionRaw.isEmpty {
            activeCompositionRaw = currentRawInput
            activeCompositionSpaced = currentPreedit
        } else if currentRawInput.count > activeCompositionRaw.count {
            activeCompositionRaw = currentRawInput
            activeCompositionSpaced = currentPreedit
        }

        rebuildDisplayCandidates()

        if currentPreedit.isEmpty {
            if !prevWasEmpty {
                textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
                textDocumentProxy.unmarkText()
            }
            activeCompositionRaw = ""
            activeCompositionSpaced = ""
            activeSelectionSteps = 0
            if isCandidatesExpanded {
                setExpandedCandidates(false)
            }
            if let word = committedWord, !isSecureField, settings.nextWordPredictionEnabled {
                currentNextWordSuggestions = NextWordPredictor.shared.predictions(after: word)
            }
        } else {
            currentNextWordSuggestions = []
            let safeLoc = max(0, min(snap.caretPosition, currentPreedit.utf16.count))
            textDocumentProxy.setMarkedText(currentPreedit, selectedRange: NSRange(location: safeLoc, length: 0))
            if isCandidatesExpanded {
                expandedCandidateView.update(candidates: displayCandidates, resetFilter: false)
            }
        }

        refreshTopBarState()
        refreshShiftAppearance()
    }

    private func handleCommittedPhraseLearning(committed: String) {
        let now = CACurrentMediaTime()
        let rawToLearn = activeCompositionRaw.isEmpty ? currentRawInput : activeCompositionRaw
        let spacedToLearn = activeCompositionSpaced.isEmpty ? nil : activeCompositionSpaced

        if activeSelectionSteps >= 2 && committed.count >= 2 && !rawToLearn.isEmpty {
            UserPhraseStore.shared.record(pinyin: rawToLearn, spacedPinyin: spacedToLearn, word: committed)
            lastSingleCommitWord = ""
            lastSingleCommitPinyin = ""
        } else if committed.count == 1 && !rawToLearn.isEmpty {
            if !lastSingleCommitWord.isEmpty && (now - lastSingleCommitTime) <= 5.0 {
                let combinedPinyin = lastSingleCommitPinyin + rawToLearn
                let combinedSpaced = "\(lastSingleCommitPinyin) \(rawToLearn)"
                let combinedWord = lastSingleCommitWord + committed
                UserPhraseStore.shared.record(pinyin: combinedPinyin, spacedPinyin: combinedSpaced, word: combinedWord)
                lastSingleCommitWord = ""
                lastSingleCommitPinyin = ""
            } else {
                lastSingleCommitPinyin = rawToLearn
                lastSingleCommitWord = committed
                lastSingleCommitTime = now
            }
        } else {
            lastSingleCommitWord = ""
            lastSingleCommitPinyin = ""
        }

        activeCompositionRaw = ""
        activeCompositionSpaced = ""
        activeSelectionSteps = 0
    }

    private func rebuildDisplayCandidates() {
        let rawKey = (currentRawInput.isEmpty ? currentPreedit : currentRawInput)
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "'", with: "")
            .lowercased()

        currentLexiconMatches = rawKey.isEmpty ? [] : (systemLexiconMap[rawKey] ?? [])
        let hasSelectedPrefix = currentPreedit.unicodeScalars.contains { $0.value >= 0x4E00 && $0.value <= 0x9FFF }
        currentUserPhraseMatches = (!rawKey.isEmpty && !hasSelectedPrefix && !isSecureField)
            ? UserPhraseStore.shared.matches(for: rawKey)
            : []

        var seen = Set<String>()
        var base: [String] = []
        base.reserveCapacity(currentLexiconMatches.count + currentUserPhraseMatches.count + currentRimeCandidates.count + 2)

        for item in currentLexiconMatches where seen.insert(item).inserted {
            base.append(item)
        }
        for item in currentUserPhraseMatches where seen.insert(item).inserted {
            base.append(item)
        }
        for item in currentRimeCandidates where seen.insert(item).inserted {
            base.append(item)
        }

        if settings.emojiSuggestionEnabled, let firstWord = base.first {
            let emojis = EmojiLookup.shared.emojis(for: firstWord)
            currentEmojiMatches = emojis.filter { !seen.contains($0) }
            if !currentEmojiMatches.isEmpty {
                base.insert(contentsOf: currentEmojiMatches, at: 1)
            }
        } else {
            currentEmojiMatches = []
        }

        displayCandidates = base
    }

    private func resetComposingStateOnMain() {
        textDocumentProxy.setMarkedText("", selectedRange: NSRange(location: 0, length: 0))
        textDocumentProxy.unmarkText()
        currentPreedit = ""
        currentRawInput = ""
        currentLexiconMatches = []
        currentUserPhraseMatches = []
        currentRimeCandidates = []
        currentEmojiMatches = []
        displayCandidates = []
        activeCompositionRaw = ""
        activeCompositionSpaced = ""
        activeSelectionSteps = 0
        if isCandidatesExpanded {
            setExpandedCandidates(false)
        }
        refreshTopBarState()
        refreshShiftAppearance()
    }

    private func clearComposingUI() {
        let gen = nextGeneration()
        rimeQueue.async { [weak self] in
            self?.rimeBridge.clearComposition()
            DispatchQueue.main.async {
                guard let self = self, self.isLatestGeneration(gen) else { return }
                self.resetComposingStateOnMain()
            }
        }
    }

    private func selectCandidate(at index: Int) {
        deleteConfirmBar.isHidden = true

        // 处于上屏后联想态
        if currentPreedit.isEmpty && !currentNextWordSuggestions.isEmpty {
            guard index >= 0 && index < currentNextWordSuggestions.count else { return }
            triggerFeedback()
            let word = currentNextWordSuggestions[index]
            textDocumentProxy.insertText(word)
            currentNextWordSuggestions = settings.nextWordPredictionEnabled
                ? NextWordPredictor.shared.predictions(after: word)
                : []
            refreshTopBarState()
            return
        }

        guard index >= 0 && index < displayCandidates.count else { return }
        triggerFeedback()

        let selectedWord = displayCandidates[index]
        let isLexicon = currentLexiconMatches.contains(selectedWord)
        let isUserPhrase = currentUserPhraseMatches.contains(selectedWord)
        let isEmoji = currentEmojiMatches.contains(selectedWord)

        if isLexicon || isUserPhrase || isEmoji {
            if isUserPhrase && !isSecureField {
                let rawKey = activeCompositionRaw.isEmpty ? currentRawInput : activeCompositionRaw
                UserPhraseStore.shared.record(pinyin: rawKey, word: selectedWord)
            }
            let gen = nextGeneration()
            rimeQueue.async { [weak self] in
                self?.rimeBridge.clearComposition()
                DispatchQueue.main.async {
                    guard let self = self, self.isLatestGeneration(gen) else { return }
                    self.resetComposingStateOnMain()
                    self.textDocumentProxy.insertText(selectedWord)
                    if !self.isSecureField && self.settings.nextWordPredictionEnabled {
                        self.currentNextWordSuggestions = NextWordPredictor.shared.predictions(after: selectedWord)
                        self.refreshTopBarState()
                    }
                }
            }
            return
        }

        if activeCompositionRaw.isEmpty {
            activeCompositionRaw = currentRawInput
            activeCompositionSpaced = currentPreedit
        }
        activeSelectionSteps += 1

        let rimeIndex = currentRimeCandidates.firstIndex(of: selectedWord) ?? 0
        let gen = nextGeneration()
        let limit = isCandidatesExpanded ? 120 : 12

        rimeQueue.async { [weak self] in
            guard let self = self else { return }
            _ = self.rimeBridge.selectCandidateGlobal(rimeIndex)
            let snap = self.rimeBridge.fetchSnapshot(limit)
            DispatchQueue.main.async {
                guard self.isLatestGeneration(gen) else { return }
                self.applyRimeSnapshot(snap)
            }
        }
    }

    private func refreshTopBarState() {
        if isCandidatesExpanded {
            topBar.isHidden = true
            return
        }
        topBar.isHidden = false
        let isComposing = !currentPreedit.isEmpty || !displayCandidates.isEmpty
        if isComposing {
            pasteBannerButton.isHidden = true
            clipboardEntryButton.isHidden = true
            candidateBar.isHidden = false
            candidateBar.update(candidates: displayCandidates, showExpandArrow: true, highlightFirst: true)
        } else if !currentNextWordSuggestions.isEmpty && !isSecureField && !isEnglishMode {
            pasteBannerButton.isHidden = true
            clipboardEntryButton.isHidden = true
            candidateBar.isHidden = false
            candidateBar.update(candidates: currentNextWordSuggestions, showExpandArrow: false, highlightFirst: false)
        } else {
            candidateBar.isHidden = true
            clipboardEntryButton.isHidden = isSecureField
            updatePasteBannerVisibility()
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

    // MARK: - 剪贴板单次采集
    private func checkPasteboardOnAppear() {
        guard hasFullAccess, !isSecureField else {
            pendingPasteBannerText = nil
            updatePasteBannerVisibility()
            return
        }
        let pb = UIPasteboard.general
        let count = pb.changeCount
        if count != lastProcessedPasteboardChangeCount {
            lastProcessedPasteboardChangeCount = count
            if pb.hasStrings, let str = pb.string, !str.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ClipboardStore.shared.add(str)
                pendingPasteBannerText = str
            } else {
                pendingPasteBannerText = nil
            }
        }
        updatePasteBannerVisibility()
    }

    private func updatePasteBannerVisibility() {
        guard !isSecureField, currentPreedit.isEmpty, displayCandidates.isEmpty,
              currentNextWordSuggestions.isEmpty, let text = pendingPasteBannerText else {
            pasteBannerButton.isHidden = true
            return
        }
        pastePreviewLabel.text = text.replacingOccurrences(of: "\n", with: " ")
        pasteBannerButton.isHidden = false
    }

    private func dismissPasteBannerIfNeeded() {
        guard pendingPasteBannerText != nil else { return }
        pendingPasteBannerText = nil
        pasteBannerButton.isHidden = true
    }

    @objc private func handlePasteBannerTap() {
        guard let text = pendingPasteBannerText else { return }
        triggerFeedback()
        textDocumentProxy.insertText(text)
        dismissPasteBannerIfNeeded()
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

    // MARK: - 内置设置面板（含单手模式 + Rime 个人词库导出/导入/热重载）
    private func setupSettingsOverlay() {
        settingsOverlay.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.14, alpha: 0.97) : UIColor(white: 0.96, alpha: 0.97) }
        settingsOverlay.isHidden = true
        settingsOverlay.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(settingsOverlay)

        NSLayoutConstraint.activate([
            settingsOverlay.topAnchor.constraint(equalTo: view.topAnchor),
            settingsOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            settingsOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            settingsOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])

        let header = UIStackView()
        header.axis = .horizontal
        header.translatesAutoresizingMaskIntoConstraints = false
        let titleLbl = UILabel()
        titleLbl.text = "键盘设置（长按 123 呼出）"
        titleLbl.font = .systemFont(ofSize: 15, weight: .semibold)
        let closeBtn = UIButton(type: .system)
        closeBtn.setTitle("完成", for: .normal)
        closeBtn.titleLabel?.font = .systemFont(ofSize: 15, weight: .medium)
        closeBtn.addTarget(self, action: #selector(closeSettings), for: .touchUpInside)
        header.addArrangedSubview(titleLbl)
        header.addArrangedSubview(closeBtn)
        settingsOverlay.addSubview(header)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        settingsOverlay.addSubview(scroll)

        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)

        stack.addArrangedSubview(makeToggleRow("模糊音（白霜拼音模糊音方案）", isOn: settings.fuzzyPinyinEnabled, action: #selector(toggleFuzzy(_:))))
        stack.addArrangedSubview(makeToggleRow("动态按键区（边缘合法拼音吸附）", isOn: settings.dynamicHitboxEnabled, action: #selector(toggleDynamic(_:))))
        stack.addArrangedSubview(makeToggleRow("邻键纠错（无候选/非法拼音修正）", isOn: settings.adjacentCorrectionEnabled, action: #selector(toggleAdjacent(_:))))
        stack.addArrangedSubview(makeToggleRow("首键不参与纠错", isOn: settings.skipFirstKeyCorrection, action: #selector(toggleSkipFirst(_:))))
        stack.addArrangedSubview(makeToggleRow("Emoji 表情联想（候选第 2 位）", isOn: settings.emojiSuggestionEnabled, action: #selector(toggleEmoji(_:))))
        stack.addArrangedSubview(makeToggleRow("上屏后高频联想", isOn: settings.nextWordPredictionEnabled, action: #selector(toggleNextWord(_:))))

        // 单手模式分段选择
        let oneHandRow = UIStackView()
        oneHandRow.axis = .horizontal
        oneHandRow.alignment = .center
        let oneHandLbl = UILabel()
        oneHandLbl.text = "单手模式"
        oneHandLbl.font = .systemFont(ofSize: 14)
        let seg = UISegmentedControl(items: ["关闭", "左手", "右手"])
        seg.selectedSegmentIndex = min(2, max(0, settings.oneHandedMode))
        seg.addTarget(self, action: #selector(changeOneHandMode(_:)), for: .valueChanged)
        oneHandSegment = seg
        oneHandRow.addArrangedSubview(oneHandLbl)
        oneHandRow.addArrangedSubview(seg)
        stack.addArrangedSubview(oneHandRow)

        // 兼容电脑 Rime 的个人词库同步与热重载按钮组
        let rimeActionRow = UIStackView()
        rimeActionRow.axis = .horizontal
        rimeActionRow.spacing = 8
        rimeActionRow.distribution = .fillEqually
        rimeActionRow.addArrangedSubview(makeSettingsActionButton("导出Rime词库", action: #selector(handleExportRimeDict)))
        rimeActionRow.addArrangedSubview(makeSettingsActionButton("导入Rime词库", action: #selector(handleImportRimeDict)))
        rimeActionRow.addArrangedSubview(makeSettingsActionButton("重载Rime引擎", action: #selector(handleRedeployRime)))
        stack.addArrangedSubview(rimeActionRow)

        settingsStatusLabel.font = .systemFont(ofSize: 12)
        settingsStatusLabel.textColor = .secondaryLabel
        settingsStatusLabel.textAlignment = .center
        settingsStatusLabel.text = "自造词自动保存为 RimeUser/custom_user_phrases.dict.yaml"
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
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -10),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -16)
        ])
    }

    private func makeSettingsActionButton(_ title: String, action: Selector) -> UIButton {
        let btn = UIButton(type: .system)
        btn.setTitle(title, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .medium)
        btn.backgroundColor = UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.28, alpha: 1) : .white }
        btn.layer.cornerRadius = 8
        btn.layer.cornerCurve = .continuous
        btn.heightAnchor.constraint(equalToConstant: 34).isActive = true
        btn.addTarget(self, action: action, for: .touchUpInside)
        return btn
    }

    private func makeToggleRow(_ title: String, isOn: Bool, action: Selector) -> UIStackView {
        let row = UIStackView()
        row.axis = .horizontal
        row.alignment = .center
        let lbl = UILabel()
        lbl.text = title
        lbl.font = .systemFont(ofSize: 14)
        let sw = UISwitch()
        sw.isOn = isOn
        sw.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
        sw.addTarget(self, action: action, for: .valueChanged)
        row.addArrangedSubview(lbl)
        row.addArrangedSubview(sw)
        return row
    }

    @objc private func handleOpenSettings(_ gesture: UILongPressGestureRecognizer) {
        guard gesture.state == .began else { return }
        impactFeedback.impactOccurred()
        settingsOverlay.isHidden = false
        updateAdaptiveLayoutMetrics()
    }

    @objc private func closeSettings() {
        settingsOverlay.isHidden = true
        updateAdaptiveLayoutMetrics()
    }

    @objc private func toggleFuzzy(_ sender: UISwitch) {
        settings.fuzzyPinyinEnabled = sender.isOn
        applyFuzzySchema()
    }

    @objc private func toggleDynamic(_ sender: UISwitch) { settings.dynamicHitboxEnabled = sender.isOn }
    @objc private func toggleAdjacent(_ sender: UISwitch) { settings.adjacentCorrectionEnabled = sender.isOn }
    @objc private func toggleSkipFirst(_ sender: UISwitch) { settings.skipFirstKeyCorrection = sender.isOn }
    @objc private func toggleEmoji(_ sender: UISwitch) { settings.emojiSuggestionEnabled = sender.isOn }
    @objc private func toggleNextWord(_ sender: UISwitch) { settings.nextWordPredictionEnabled = sender.isOn }

    @objc private func changeOneHandMode(_ sender: UISegmentedControl) {
        settings.oneHandedMode = sender.selectedSegmentIndex
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }

    @objc private func handleExportRimeDict() {
        triggerFeedback()
        UserPhraseStore.shared.flushToDisk()
        let yaml = UserPhraseStore.shared.exportRimeDictText()
        if hasFullAccess {
            UIPasteboard.general.string = yaml
            lastProcessedPasteboardChangeCount = UIPasteboard.general.changeCount
            settingsStatusLabel.text = "已复制标准 Rime 词库到剪贴板，可直接粘贴至电脑"
        } else {
            settingsStatusLabel.text = "已落盘至 RimeUser/custom_user_phrases.dict.yaml"
        }
    }

    @objc private func handleImportRimeDict() {
        triggerFeedback()
        guard hasFullAccess, let text = UIPasteboard.general.string, !text.isEmpty else {
            settingsStatusLabel.text = "请先复制电脑 Rime 词库内容并开启完全访问"
            return
        }
        let count = UserPhraseStore.shared.importRimeDictText(text)
        settingsStatusLabel.text = count > 0 ? "成功合并导入 \(count) 条 Rime 个人词条" : "未识别到有效的「词条<TAB>拼音」格式"
    }

    @objc private func handleRedeployRime() {
        triggerFeedback()
        settingsStatusLabel.text = "正在重新部署 Rime 词库..."
        let schemaId = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
        rimeQueue.async { [weak self] in
            self?.rimeBridge.redeploy(withSchema: schemaId)
            DispatchQueue.main.async {
                self?.settingsStatusLabel.text = "Rime 引擎与用户目录已热重载完成"
            }
        }
    }

    private func triggerFeedback() {
        impactFeedback.impactOccurred()
        UIDevice.current.playInputClick()
    }

    private func applyFuzzySchema() {
        let schemaId = settings.fuzzyPinyinEnabled ? "rime_frost_fuzzy" : "rime_frost"
        rimeQueue.async { [weak self] in
            _ = self?.rimeBridge.selectSchema(schemaId)
        }
    }
}
