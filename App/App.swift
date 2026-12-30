import ActivityKit
import SwiftUI
import UniformTypeIdentifiers

@main
struct SnowballApp: App {
    var body: some Scene { WindowGroup { Home() } }
}

struct Home: View {
    @State private var tasks = Store.tasks
    @State private var newTask = ""
    @State private var picking: String?
    @State private var showPicker = false
    @State private var message = ""
    @State private var page = "home"

    var body: some View {
        NavigationStack {
            List {
                if page == "bag" {
                    Section("背包") { Text("雪球 × \(Store.snowballs)") }
                } else {
                    Section("主城") {
                        Text("连续签到 \(Store.streak) 天")
                        Button("显示灵动岛") { Task { await start() } }
                        if !message.isEmpty { Text(message) }
                    }
                }
                Section("任务") {
                    ForEach(tasks, id: \.self) { Text($0) }
                        .onDelete { tasks.remove(atOffsets: $0); Store.tasks = tasks }
                    TextField("新任务，回车添加", text: $newTask).onSubmit {
                        if !newTask.isEmpty, !tasks.contains(newTask) { tasks.append(newTask); Store.tasks = tasks }
                        newTask = ""
                    }
                }
                Section("音效") {
                    Button("导入按钮声 (wav)") { picking = "click"; showPicker = true }
                    Button("导入扔雪球声 (wav)") { picking = "throw"; showPicker = true }
                }
            }
            .navigationTitle(page == "bag" ? "背包" : "主城")
            .toolbar { Button(page == "bag" ? "回主城" : "背包") { page = page == "bag" ? "home" : "bag" } }
        }
        .fileImporter(isPresented: $showPicker, allowedContentTypes: [.wav]) { result in
            guard let src = try? result.get(), let name = picking else { return }
            let ok = src.startAccessingSecurityScopedResource()
            defer { if ok { src.stopAccessingSecurityScopedResource() } }
            if let data = try? Data(contentsOf: src) {
                try? data.write(to: Sound.url(name))
                message = "音效已导入"
            }
        }
        .onOpenURL { url in page = url.host() ?? "home"; tasks = Store.tasks }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in tasks = Store.tasks }
    }

    func start() async {
        for a in Activity<MenuAttributes>.activities { await a.end(nil, dismissalPolicy: .immediate) }
        do {
            _ = try Activity.request(attributes: MenuAttributes(),
                                     content: .init(state: .init(), staleDate: nil))
            message = "已开启，回到桌面长按灵动岛"
        } catch {
            message = "开启失败：\(error.localizedDescription)"
        }
    }
}
