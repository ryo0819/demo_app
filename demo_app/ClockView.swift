import SwiftUI

struct ClockView: View {
    let timeZones = ["Asia/Tokyo", "America/New_York", "Europe/London", "Europe/Vienna"]
    @State private var selectedZone = "Asia/Tokyo"
    @Environment(\.colorScheme) var colorScheme

    var body: some View {
        // 秒の切り替わりに合わせて更新する（表示を開いた瞬間を起点にすると最大1秒ずれる）
        TimelineView(.periodic(from: Self.startOfCurrentSecond(), by: 1.0)) { context in
            VStack(spacing: 20) {
                Picker("Select Country", selection: $selectedZone) {
                    ForEach(timeZones, id: \.self) { zone in
                        Text(zone).tag(zone)
                    }
                }
                .pickerStyle(.menu)
                .tint(colorScheme == .dark ? .white : .blue)

                Text(dateAndZoneString(date: context.date, identifier: selectedZone))
                    .font(.system(size: 25, design: .monospaced))
                    .foregroundColor(colorScheme == .dark ? .gray : .black)

                Text(timeString(date: context.date, identifier: selectedZone))
                    .font(.system(size: 60, weight: .bold, design: .monospaced))
                    .foregroundColor(colorScheme == .dark ? .green : .black)
            }
        }
    }

    private static func startOfCurrentSecond() -> Date {
        Date(timeIntervalSinceReferenceDate: Date().timeIntervalSinceReferenceDate.rounded(.down))
    }

    // 毎秒 DateFormatter を作り直さないよう使い回す
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        // 端末の暦が和暦などでも西暦で表示する（曜日は端末の言語のまま）
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "yyyy-MM-dd (EEEE)"
        return formatter
    }()

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        // 端末が12時間表示の設定でも「HH:mm:ss」の24時間表示を保つ
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()

    func dateAndZoneString(date: Date, identifier: String) -> String {
        Self.dateFormatter.timeZone = TimeZone(identifier: identifier)
        return Self.dateFormatter.string(from: date)
    }

    func timeString(date: Date, identifier: String) -> String {
        Self.timeFormatter.timeZone = TimeZone(identifier: identifier)
        return Self.timeFormatter.string(from: date)
    }
}

#Preview {
    ClockView()
}
