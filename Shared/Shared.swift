import ActivityKit
import AppIntents
import AVFoundation
import Foundation

struct MenuAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var page = 0
        var title = "雪球菜单"
        var sub = "选择一个功能"
        var color = 0
        var soundOn = true
        var timerEnd: Date? = nil
        var pendingTask = false
    }
}

enum Store {
    static let d = UserDefaults.standard
    static var tasks: [String] {
        get { d.stringArray(forKey: "tasks") ?? ["喝水", "背单词"] }
        set { d.set(newValue, forKey: "tasks") }
    }
    static var streak: Int { d.integer(forKey: "streak") }
    static var snowballs: Int { d.integer(forKey: "balls") }
    static func checkIn() -> Bool {
        let cal = Calendar.current
        let last = d.object(forKey: "last") as? Date
        if let last, cal.isDateInToday(last) { return false }
        let keep = last.map { cal.isDateInYesterday($0) } ?? false
        d.set(keep ? streak + 1 : 1, forKey: "streak")
        d.set(snowballs + 16, forKey: "balls")
        d.set(Date(), forKey: "last")
        return true
    }
}

enum Sound {
    static var player: AVAudioPlayer?
    static func url(_ name: String) -> URL {
        URL.documentsDirectory.appending(path: name + ".wav")
    }
    // 没导入原版音效时用的合成占位音
    static func beep(_ freq: Double) -> Data {
        let rate = 22050, n = 1500
        var data = Data()
        func put<T: FixedWidthInteger>(_ v: T) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8)); put(UInt32(36 + n * 2))
        data.append(contentsOf: Array("WAVEfmt ".utf8)); put(UInt32(16)); put(UInt16(1)); put(UInt16(1))
        put(UInt32(rate)); put(UInt32(rate * 2)); put(UInt16(2)); put(UInt16(16))
        data.append(contentsOf: Array("data".utf8)); put(UInt32(n * 2))
        for i in 0..<n {
            let fade = 1 - Double(i) / Double(n)
            put(Int16(sin(Double(i) * 2 * .pi * freq / Double(rate)) * 9000 * fade))
        }
        return data
    }
    static func play(_ name: String) async {
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .mixWithOthers)
        try? AVAudioSession.sharedInstance().setActive(true)
        player = (try? AVAudioPlayer(contentsOf: url(name)))
            ?? (try? AVAudioPlayer(data: beep(name == "click" ? 900 : 450)))
        player?.play()
        try? await Task.sleep(for: .seconds(min(player?.duration ?? 0, 2)))
    }
}

struct MenuIntent: LiveActivityIntent, AudioPlaybackIntent {
    static var title: LocalizedStringResource = "雪球菜单操作"
    @Parameter(title: "动作") var action: String
    init() {}
    init(_ action: String) { self.action = action }

    func perform() async throws -> some IntentResult {
        for activity in Activity<MenuAttributes>.activities {
            var s = activity.content.state
            var confirm = false
            switch action {
            case "next":
                s.page = (s.page + 1) % 3
                (s.title, s.sub, s.color) = ("第 \(s.page + 1) 页", "选择一个功能", 0)
            case "sign":
                let ok = Store.checkIn()
                (s.title, s.sub, s.color) = (ok ? "签到成功" : "今天签过啦", "连续 \(Store.streak) 天 · 雪球 \(Store.snowballs)", 1)
            case "task":
                var list = Store.tasks
                if s.pendingTask, !list.isEmpty {
                    let done = list.removeFirst()
                    Store.tasks = list
                    (s.title, s.sub, s.color) = ("任务完成", done, 2)
                } else if let first = list.first {
                    confirm = true
                    (s.title, s.sub, s.color) = (first, "再点一次“任务”完成", 3)
                } else {
                    (s.title, s.sub, s.color) = ("全部完成", "打开 App 添加任务", 2)
                }
            case "tp":
                let place = ["雪原", "樱花林", "蘑菇岛", "下界", "末地", "海底神殿"].randomElement()!
                (s.title, s.sub, s.color) = ("传送成功", "你来到了\(place)", 4)
            case "sound":
                s.soundOn.toggle()
                (s.title, s.sub, s.color) = ("设置", s.soundOn ? "声音：开" : "声音：关", 0)
            case "dice":
                (s.title, s.sub, s.color) = ("\(Int.random(in: 1...6)) 点", "骰子已掷出", 1)
            case "timer":
                s.timerEnd = s.timerEnd == nil ? Date().addingTimeInterval(300) : nil
                (s.title, s.sub, s.color) = ("倒计时", s.timerEnd == nil ? "已取消" : "5 分钟", 3)
            default: break
            }
            s.pendingTask = confirm
            await activity.update(ActivityContent(state: s, staleDate: nil))
            if s.soundOn { await Sound.play(action == "next" ? "click" : "throw") }
        }
        return .result()
    }
}
