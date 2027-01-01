import WidgetKit
import SwiftUI
import AppIntents

let store = UserDefaults(suiteName: "group.com.example.athar")

struct NextIntent: AppIntent {
    static var title: LocalizedStringResource = "التالي"
    @Parameter(title: "kind") var kind: String
    init() {}
    init(_ kind: String) { self.kind = kind }
    func perform() async throws -> some IntentResult {
        let i = store?.integer(forKey: "idx_\(kind)") ?? 0
        store?.set(i + 1, forKey: "idx_\(kind)")
        return .result()
    }
}

struct Entry: TimelineEntry {
    let date = Date()
    let title: String
    let text: String
    let photo: UIImage?
}

struct Provider: TimelineProvider {
    let kind: String
    let title: String
    func entry() -> Entry {
        let data = (store?.string(forKey: "list_\(kind)") ?? "[]").data(using: .utf8)!
        let list = (try? JSONDecoder().decode([String].self, from: data)) ?? []
        let i = store?.integer(forKey: "idx_\(kind)") ?? 0
        let name = store?.string(forKey: "name") ?? ""
        let photo = kind == "dua" ? store?.string(forKey: "photo").flatMap { Data(base64Encoded: $0) }.flatMap { UIImage(data: $0) } : nil
        return Entry(title: kind == "dua" && !name.isEmpty ? name : title,
                     text: list.isEmpty ? "افتح التطبيق أولاً" : list[i % list.count],
                     photo: photo)
    }
    func placeholder(in context: Context) -> Entry { entry() }
    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(entry()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        completion(Timeline(entries: [entry()], policy: .never))
    }
}

func make(_ id: String, _ kind: String, _ title: String) -> some WidgetConfiguration {
    StaticConfiguration(kind: id, provider: Provider(kind: kind, title: title)) { e in
        VStack(spacing: 6) {
            if let p = e.photo {
                Image(uiImage: p).resizable().scaledToFill().frame(width: 56, height: 56).clipShape(Circle())
            }
            Text(e.title).font(.caption).foregroundStyle(.yellow)
            Text(e.text).multilineTextAlignment(.center).minimumScaleFactor(0.5)
            Button("التالي", intent: NextIntent(kind)).font(.caption)
        }
        .foregroundStyle(.white)
        .containerBackground(Color(red: 0.06, green: 0.32, blue: 0.34), for: .widget)
    }
    .configurationDisplayName(title)
    .supportedFamilies([.systemMedium, .systemLarge])
}

struct AyahWidget: Widget { var body: some WidgetConfiguration { make("AyahWidget", "ayah", "آية") } }
struct DhikrWidget: Widget { var body: some WidgetConfiguration { make("DhikrWidget", "dhikr", "ذكر") } }
struct DuaWidget: Widget { var body: some WidgetConfiguration { make("DuaWidget", "dua", "دعاء") } }

@main
struct AtharBundle: WidgetBundle {
    var body: some Widget { AyahWidget(); DhikrWidget(); DuaWidget() }
}
