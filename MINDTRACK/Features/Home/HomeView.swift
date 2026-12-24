import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showingCheckIn = false
    @State private var showingSettings = false
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    if let error = store.storageError {
                        Label(error, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote).foregroundStyle(.orange)
                            .padding().frame(maxWidth: .infinity, alignment: .leading)
                            .background(.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
                    }
                    checkInCard
                    quickStats
                    recentActivity
                    privacyCard
                }
                .padding(.horizontal, 18).padding(.top, 12).padding(.bottom, 30)
                .opacity(appeared ? 1 : 0).offset(y: appeared ? 0 : 12)
                .animation(.spring(response: 0.6, dampingFraction: 0.82), value: appeared)
            }
            .background(AppColors.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingSettings = true } label: { Image(systemName: "slider.horizontal.3") }
                }
            }
            .sheet(isPresented: $showingCheckIn) { DailyCheckInEditor() }
            .sheet(isPresented: $showingSettings) { NavigationStack { SettingsView() } }
            .onAppear { appeared = true }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)).capitalized)
                .font(.subheadline).foregroundStyle(AppColors.secondaryText)
            Text("home.greeting").font(AppTypography.largeTitle)
            Text("home.subtitle").font(.subheadline).foregroundStyle(AppColors.secondaryText)
        }
    }

    private var checkInCard: some View {
        Button { showingCheckIn = true } label: {
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("home.daily_checkin").font(.headline)
                    Text("home.daily_checkin_detail").font(.subheadline).foregroundStyle(.secondary)
                    Label("home.start_checkin", systemImage: "arrow.right")
                        .font(.subheadline.weight(.semibold)).padding(.top, 4)
                }
                Spacer(minLength: 0)
                Image(systemName: "sparkles")
                    .font(.system(size: 34, weight: .light))
                    .symbolEffect(.pulse, options: .repeating)
            }
            .foregroundStyle(.primary).padding(20)
            .background(LinearGradient(colors: [AppColors.lavender.opacity(0.55), AppColors.blue.opacity(0.24)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 25))
            .overlay(RoundedRectangle(cornerRadius: 25).stroke(.white.opacity(0.5), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private var quickStats: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("home.last_30_days").font(AppTypography.section)
            HStack(spacing: 10) {
                MetricTile(title: "stats.checkins", value: "\(store.summary.checkInCount)", symbol: "calendar", tint: AppColors.blue)
                MetricTile(title: "stats.symptom_entries", value: "\(store.summary.symptomEntryCount)", symbol: "waveform.path", tint: AppColors.lavender)
            }
        }
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("home.recent_activity").font(AppTypography.section)
            if store.data.checkIns.isEmpty && store.data.symptomEntries.isEmpty {
                ContentUnavailableView("home.no_activity", systemImage: "leaf", description: Text("home.no_activity_detail"))
                    .frame(maxWidth: .infinity).padding(.vertical, 8)
            } else {
                ForEach(store.data.checkIns.sorted { $0.date > $1.date }.prefix(3)) { item in
                    HStack {
                        Image(systemName: "sun.max.fill").foregroundStyle(AppColors.peach)
                        VStack(alignment: .leading) { Text("home.daily_checkin").font(.subheadline.weight(.medium)); Text(item.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary) }
                        Spacer()
                        Text("\(item.mood)/10").font(.headline.monospacedDigit())
                    }.padding(13).background(AppColors.surface, in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }

    private var privacyCard: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill").foregroundStyle(.green).font(.title3)
            VStack(alignment: .leading, spacing: 4) {
                Text("privacy.card_title").font(.subheadline.weight(.semibold))
                Text("privacy.card_detail").font(.caption).foregroundStyle(.secondary)
            }
        }.padding(15).frame(maxWidth: .infinity, alignment: .leading).background(AppColors.surface, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct MetricTile: View {
    let title: LocalizedStringKey
    let value: String
    let symbol: String
    let tint: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: symbol).font(.title3).foregroundStyle(tint)
            Text(value).font(AppTypography.metric).contentTransition(.numericText())
            Text(title).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16).background(AppColors.surface, in: RoundedRectangle(cornerRadius: 20))
    }
}
