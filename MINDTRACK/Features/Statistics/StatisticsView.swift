import SwiftUI
import Charts

struct StatisticsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var period = 30

    private var filtered: [DailyCheckIn] {
        let start = Calendar.current.date(byAdding: .day, value: -period, to: .now) ?? .distantPast
        return store.data.checkIns.filter { $0.date >= start }.sorted { $0.date < $1.date }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Picker("stats.period", selection: $period) {
                        Text("stats.week").tag(7); Text("stats.month").tag(30); Text("stats.quarter").tag(90)
                    }.pickerStyle(.segmented)
                    HStack(spacing: 10) {
                        AverageCard(title: "checkin.mood", value: average(\.mood), symbol: "sun.max.fill", tint: AppColors.peach)
                        AverageCard(title: "checkin.anxiety", value: average(\.anxiety), symbol: "waveform.path", tint: AppColors.lavender)
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        Text("stats.mood_trend").font(AppTypography.section)
                        if filtered.isEmpty { ContentUnavailableView("stats.no_data", systemImage: "chart.xyaxis.line", description: Text("stats.no_data_detail")) }
                        else {
                            Chart(filtered) { item in
                                LineMark(x: .value("Date", item.date), y: .value("Mood", item.mood)).interpolationMethod(.catmullRom).foregroundStyle(Color.accentColor)
                                PointMark(x: .value("Date", item.date), y: .value("Mood", item.mood)).foregroundStyle(Color.accentColor)
                            }
                            .chartYScale(domain: 0...10).frame(height: 210)
                        }
                    }.padding(16).background(AppColors.surface, in: RoundedRectangle(cornerRadius: 22))
                    VStack(alignment: .leading, spacing: 12) {
                        Text("stats.energy_and_sleep").font(AppTypography.section)
                        if filtered.isEmpty { Text("stats.no_data_detail").font(.caption).foregroundStyle(.secondary) }
                        else {
                            Chart(filtered) { item in
                                BarMark(x: .value("Date", item.date, unit: .day), y: .value("Energy", item.energy)).foregroundStyle(AppColors.sage.gradient).position(by: .value("Metric", "Energy"))
                                LineMark(x: .value("Date", item.date), y: .value("Sleep", item.sleepHours)).foregroundStyle(AppColors.blue).position(by: .value("Metric", "Sleep"))
                            }.frame(height: 190)
                        }
                        Text("stats.correlation_disclaimer").font(.caption2).foregroundStyle(.secondary)
                    }.padding(16).background(AppColors.surface, in: RoundedRectangle(cornerRadius: 22))
                    NavigationLink { ReportsView() } label: { Label("reports.open", systemImage: "doc.text") }.buttonStyle(.borderedProminent)
                }.padding(18)
            }
            .background(AppColors.background)
            .navigationTitle("tab.statistics")
        }
    }

    private func average(_ keyPath: KeyPath<DailyCheckIn, Int>) -> String {
        guard !filtered.isEmpty else { return "—" }
        let value = Double(filtered.map { $0[keyPath: keyPath] }.reduce(0, +)) / Double(filtered.count)
        return value.formatted(.number.precision(.fractionLength(1)))
    }
}

struct AverageCard: View {
    let title: LocalizedStringKey
    let value: String
    let symbol: String
    let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: symbol).foregroundStyle(tint)
            Text(value).font(AppTypography.metric).contentTransition(.numericText())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(AppColors.surface, in: RoundedRectangle(cornerRadius: 20))
    }
}
