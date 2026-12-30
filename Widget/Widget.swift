import ActivityKit
import SwiftUI
import WidgetKit

@main
struct SnowballBundle: WidgetBundle {
    var body: some Widget { SnowballLive() }
}

struct Snowball: View {
    var body: some View {
        Canvas { ctx, size in
            let rows = ["..1111..", ".111111.", "11111111", "11111112", "11111122", "11111222", ".112222.", "..2222.."]
            let p = size.width / 8
            for (y, row) in rows.enumerated() {
                for (x, c) in row.enumerated() where c != "." {
                    ctx.fill(Path(CGRect(x: CGFloat(x) * p, y: CGFloat(y) * p, width: p, height: p)),
                             with: .color(c == "1" ? .white : Color(red: 0.62, green: 0.75, blue: 0.85)))
                }
            }
        }.frame(width: 20, height: 20)
    }
}

struct Stone: View {
    let text: String
    var body: some View {
        Text(text).font(.system(size: 13, weight: .bold, design: .monospaced))
            .foregroundStyle(.white).lineLimit(1)
            .frame(maxWidth: .infinity, minHeight: 34)
            .background(Color(white: 0.42))
            .border(Color(white: 0.7), width: 2)
    }
}

struct Menu: View {
    let s: MenuAttributes.ContentState
    let colors: [Color] = [.white, .yellow, .green, .cyan, .purple]
    func act(_ t: String, _ a: String) -> some View {
        Button(intent: MenuIntent(a)) { Stone(text: t) }.buttonStyle(.plain)
    }
    func open(_ t: String, _ a: String) -> some View {
        Link(destination: URL(string: "snowball://" + a)!) { Stone(text: t) }
    }
    var body: some View {
        VStack(spacing: 4) {
            Text(s.title).font(.system(size: 22, weight: .heavy, design: .monospaced))
                .foregroundStyle(colors[s.color]).lineLimit(1)
            if let end = s.timerEnd, end > .now {
                Text(timerInterval: Date.now...end, countsDown: true)
                    .monospacedDigit().multilineTextAlignment(.center)
            } else {
                Text(s.sub).font(.caption).lineLimit(1)
            }
            HStack(spacing: 4) {
                if s.page == 0 {
                    open("主城", "home"); open("背包", "bag"); act("任务", "task")
                } else if s.page == 1 {
                    act("签到", "sign"); act("传送", "tp"); act("设置", "sound")
                } else {
                    act("骰子", "dice"); act("倒计时", "timer")
                }
                act("▶", "next")
            }
        }
    }
}

struct SnowballLive: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: MenuAttributes.self) { context in
            Menu(s: context.state).padding(12)
                .activityBackgroundTint(.black)
                .foregroundStyle(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.bottom) { Menu(s: context.state) }
            } compactLeading: {
                EmptyView()
            } compactTrailing: {
                Snowball()
            } minimal: {
                Snowball()
            }
        }
    }
}
