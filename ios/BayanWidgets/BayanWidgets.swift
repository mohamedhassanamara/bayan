import SwiftUI
import WidgetKit

private let group = "group.app.bayan.bayan"
private let forest = Color(red: 0.098, green: 0.2, blue: 0.149)
private let cream = Color(red: 0.992, green: 0.973, blue: 0.918)
private let leaf = Color(red: 0.561, green: 0.796, blue: 0.647)

struct Prayer: Decodable { let n: String; let t: Double; var at: Date { Date(timeIntervalSince1970: t / 1000) } }
struct Words: Decodable { let next, goal, none, done, of: String }
struct Shared: Decodable {
  let ar: Bool, zone: String, prayers: [Prayer], day: String, done: Int, total: Int, streak: Int, next: String, streakText: String, l: Words

  static func read() -> Shared? {
    guard let s = UserDefaults(suiteName: group)?.string(forKey: "bayan"), let d = s.data(using: .utf8) else { return nil }
    return try? JSONDecoder().decode(Shared.self, from: d)
  }

  /// Normal digits in both languages, 12 or 24 hours as the phone is set.
  func clock(_ at: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: ar ? "ar@numbers=latn" : "en_US")
    f.timeZone = TimeZone(identifier: zone) ?? .current
    let h24 = !(DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: .current) ?? "").contains("a")
    f.dateFormat = h24 ? "HH:mm" : "h:mm a"
    return f.string(from: at)
  }

  var today: String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: Date())
  }
}

struct Entry: TimelineEntry { let date: Date; let data: Shared?; let next: Prayer? }

struct Provider: TimelineProvider {
  let byDay: Bool
  private func entry(_ at: Date, _ s: Shared?) -> Entry { Entry(date: at, data: s, next: s?.prayers.first { $0.at > at }) }
  func placeholder(in context: Context) -> Entry { entry(Date(), nil) }
  func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) { completion(entry(Date(), Shared.read())) }

  /// One entry at every coming prayer, so it stays right with the app closed.
  func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    let s = Shared.read(), now = Date()
    var turns = [now]
    if byDay {
      let start = Calendar.current.startOfDay(for: now)
      turns += (1...6).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) }
    } else {
      turns += (s?.prayers ?? []).map(\.at).filter { $0 > now }.dropLast()
    }
    completion(Timeline(entries: turns.map { entry($0, s) }, policy: .atEnd))
  }
}

private extension View {
  @ViewBuilder func ground(_ c: Color) -> some View {
    if #available(iOS 17.0, *) { containerBackground(c, for: .widget) } else { padding().frame(maxWidth: .infinity, maxHeight: .infinity).background(c) }
  }
}

struct NextPrayerView: View {
  @Environment(\.widgetFamily) var family
  let e: Entry
  var body: some View {
    Group {
      if let s = e.data, let p = e.next {
        if #available(iOS 16.0, *), family == .accessoryRectangular {
          VStack(alignment: .leading) {
            Text(p.n).font(.headline)
            Text(s.clock(p.at)).font(.title3.bold())
          }.frame(maxWidth: .infinity, alignment: .leading)
        } else if #available(iOS 16.0, *), family == .accessoryInline {
          Text("\(p.n) \(s.clock(p.at))")
        } else {
          VStack(alignment: .leading, spacing: 3) {
            Text(s.l.next).font(.footnote).foregroundColor(cream.opacity(0.85))
            Spacer(minLength: 0)
            Text(p.n).font(.headline).foregroundColor(cream)
            Text(s.clock(p.at)).font(.system(size: 30, weight: .bold, design: .rounded)).minimumScaleFactor(0.6).lineLimit(1).foregroundColor(cream)
            Text(p.at, style: .timer).environment(\.locale, Locale(identifier: "en_US")).font(.footnote.monospacedDigit()).foregroundColor(leaf)
          }.frame(maxWidth: .infinity, alignment: .leading)
        }
      } else {
        Text(e.data?.l.none ?? NSLocalizedString("none", comment: "")).font(.headline).foregroundColor(cream)
      }
    }
    .environment(\.layoutDirection, e.data?.ar == true ? .rightToLeft : .leftToRight)
    .widgetURL(URL(string: "bayan://open/prayer\(e.next == nil ? "/place" : "")?homeWidget"))
    .ground(forest)
  }
}

struct GoalView: View {
  @Environment(\.widgetFamily) var family
  let e: Entry
  var body: some View {
    let s = e.data, total = max(s?.total ?? 1, 1)
    // yesterday's work never shows as today's
    let sameDay = s.map { d in Calendar.current.isDateInToday(e.date) ? d.day == d.today : false } ?? false
    let done = sameDay ? (s?.done ?? 0) : 0, part = min(Double(done) / Double(total), 1)
    Group {
      if #available(iOS 16.0, *), family == .accessoryCircular {
        Gauge(value: part) { Text("\(done)") }.gaugeStyle(.accessoryCircularCapacity)
      } else {
        VStack(alignment: .leading, spacing: 5) {
          Text(s?.l.goal ?? NSLocalizedString("goal", comment: "")).font(.footnote).foregroundColor(.secondary)
          Spacer(minLength: 0)
          Text((s?.l.of ?? "{n} / {m}").replacingOccurrences(of: "{n}", with: "\(done)").replacingOccurrences(of: "{m}", with: "\(total)")).font(.system(size: 28, weight: .bold, design: .rounded)).minimumScaleFactor(0.6).lineLimit(1).foregroundColor(Color("Ink"))
          GeometryReader { g in
            ZStack(alignment: .leading) {
              Capsule().fill(Color("Track"))
              Capsule().fill(Color("Leaf")).frame(width: g.size.width * part)
            }
          }.frame(height: 8)
          Text(done >= total ? (s?.l.done ?? "") : (s?.next ?? "")).font(.footnote.weight(.semibold)).lineLimit(2).foregroundColor(Color("Ink"))
        }.frame(maxWidth: .infinity, alignment: .leading)
      }
    }
    .environment(\.layoutDirection, s?.ar == true ? .rightToLeft : .leftToRight)
    .widgetURL(URL(string: "bayan://open/home?homeWidget"))
    .ground(Color("Page"))
  }
}

struct NextPrayer: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "NextPrayer", provider: Provider(byDay: false)) { NextPrayerView(e: $0) }
      .configurationDisplayName(LocalizedStringKey("next")).description(LocalizedStringKey("nextAbout")).supportedFamilies(families)
  }
  private var families: [WidgetFamily] {
    if #available(iOS 16.0, *) { return [.systemSmall, .accessoryRectangular, .accessoryInline] }
    return [.systemSmall]
  }
}

struct TodayGoal: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "TodayGoal", provider: Provider(byDay: true)) { GoalView(e: $0) }
      .configurationDisplayName(LocalizedStringKey("goal")).description(LocalizedStringKey("goalAbout")).supportedFamilies(families)
  }
  private var families: [WidgetFamily] {
    if #available(iOS 16.0, *) { return [.systemSmall, .accessoryCircular] }
    return [.systemSmall]
  }
}

@main
struct BayanWidgets: WidgetBundle {
  var body: some Widget {
    NextPrayer()
    TodayGoal()
  }
}
