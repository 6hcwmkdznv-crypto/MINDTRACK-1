import SwiftUI

struct RootView: View {
    @EnvironmentObject private var preferences: AppPreferences
    @EnvironmentObject private var store: AppDataStore
    @State private var showingStorageError = false

    var body: some View {
        TabView(selection: $preferences.selectedTab) {
            HomeView().tabItem { Label("tab.home", systemImage: "house.fill") }.tag(AppTab.home)
            SymptomTrackingView().tabItem { Label("tab.symptoms", systemImage: "waveform.path.ecg") }.tag(AppTab.symptoms)
            QuestionnairesView().tabItem { Label("tab.questionnaires", systemImage: "list.clipboard") }.tag(AppTab.questionnaires)
            MedicationsView().tabItem { Label("tab.medications", systemImage: "pills.fill") }.tag(AppTab.medications)
            StatisticsView().tabItem { Label("tab.statistics", systemImage: "chart.xyaxis.line") }.tag(AppTab.statistics)
        }
        .onAppear { showingStorageError = store.storageError != nil }
        .onChange(of: store.storageError) { _, value in showingStorageError = value != nil }
        .alert("MINDTRACK — storage issue", isPresented: $showingStorageError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(store.storageError ?? "")
        }
        .overlay(alignment: .top) {
            if preferences.showPrivacyBanner {
                HStack(spacing: 8) {
                    Image(systemName: "lock.fill")
                    Text("privacy.local_notice").font(.caption.weight(.medium))
                    Spacer()
                    Button { withAnimation { preferences.showPrivacyBanner = false } } label: {
                        Image(systemName: "xmark").font(.caption.weight(.bold))
                    }
                }
                .padding(12)
                .background(.regularMaterial, in: Capsule())
                .padding(.horizontal)
                .padding(.top, 6)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }
}

enum AppTab: Hashable { case home, symptoms, questionnaires, medications, statistics }
