import SwiftUI

struct SymptomTrackingView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showingAdd = false
    @State private var error: String?
    @State private var selectedSymptom: Symptom?
    @State private var category: SymptomCategory?

    private var filtered: [Symptom] {
        store.data.symptoms.filter { category == nil || $0.category == category }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            FilterChip(title: "common.all", selected: category == nil) { category = nil }
                            ForEach(SymptomCategory.allCases) { item in FilterChip(title: Text(item.title), selected: category == item) { category = item } }
                        }.padding(.vertical, 4)
                    }
                    .listRowInsets(EdgeInsets()).listRowBackground(Color.clear)
                }
                Section("symptoms.my_symptoms") {
                    if filtered.isEmpty {
                        ContentUnavailableView("symptoms.empty", systemImage: "waveform.path", description: Text("symptoms.empty_detail"))
                    } else {
                        ForEach(filtered) { symptom in
                            Button { selectedSymptom = symptom } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: symptom.category.symbol).foregroundStyle(.tint).frame(width: 34, height: 34).background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 11))
                                    VStack(alignment: .leading, spacing: 3) { Text(symptom.name).foregroundStyle(.primary); Text(symptom.category.title).font(.caption).foregroundStyle(.secondary) }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                                }
                            }.buttonStyle(.plain)
                        }.onDelete(perform: delete)
                    }
                }
                Section("symptoms.catalog") {
                    ForEach(SymptomPresetCatalog.all.filter { preset in
                        !store.data.symptoms.contains(where: { $0.name == NSLocalizedString(preset.title, comment: "") })
                    }) { preset in
                        Button {
                            let title = NSLocalizedString(preset.title, comment: "")
                            let detail = NSLocalizedString(preset.detail, comment: "")
                            do { try store.addSymptom(name: title, category: preset.category, details: detail) } catch { self.error = error.localizedDescription }
                        } label: {
                            HStack {
                                Image(systemName: preset.category.symbol).foregroundStyle(.tint)
                                Text(LocalizedStringKey(preset.title)).foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "plus.circle").foregroundStyle(.tint)
                            }
                        }
                    }
                }
                if let error { Section { Text(error).foregroundStyle(.red) } }
                Section { Button { showingAdd = true } label: { Label("symptoms.add_custom", systemImage: "plus.circle.fill") } }
            }
            .navigationTitle("tab.symptoms")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { EditButton() } }
            .sheet(isPresented: $showingAdd) { AddSymptomView() }
            .sheet(item: $selectedSymptom) { symptom in SymptomDetailView(symptom: symptom) }
        }
    }

    private func delete(_ offsets: IndexSet) {
        for index in offsets { do { try store.deleteSymptom(filtered[index].id) } catch { self.error = error.localizedDescription } }
    }
}

struct FilterChip: View {
    let title: Text
    let selected: Bool
    let action: () -> Void
    init(title: LocalizedStringKey, selected: Bool, action: @escaping () -> Void) { self.title = Text(title); self.selected = selected; self.action = action }
    init(title: Text, selected: Bool, action: @escaping () -> Void) { self.title = title; self.selected = selected; self.action = action }
    var body: some View {
        Button(action: action) { title.font(.caption.weight(.semibold)).padding(.horizontal, 13).padding(.vertical, 8).background(selected ? Color.accentColor : AppColors.surface, in: Capsule()).foregroundStyle(selected ? Color.white : Color.primary) }.buttonStyle(.plain)
    }
}
