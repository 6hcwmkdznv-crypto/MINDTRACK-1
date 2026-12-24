import SwiftUI

struct QuestionnairesView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showingBuilder = false
    @State private var selected: SelfQuestionnaire?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("questionnaires.title").font(AppTypography.section)
                        Text("questionnaires.disclaimer").font(.caption).foregroundStyle(.secondary)
                    }.padding(.vertical, 5)
                }
                Section("questionnaires.my_forms") {
                    if store.data.questionnaires.isEmpty {
                        ContentUnavailableView("questionnaires.empty", systemImage: "list.clipboard", description: Text("questionnaires.empty_detail"))
                    }
                    ForEach(store.data.questionnaires) { form in
                        Button { selected = form } label: {
                            HStack {
                                Image(systemName: "list.bullet.rectangle.portrait").foregroundStyle(.tint)
                                VStack(alignment: .leading) { Text(form.title).foregroundStyle(.primary); Text("\(form.questions.count) · \(form.createdAt.formatted(date: .abbreviated, time: .omitted))").font(.caption).foregroundStyle(.secondary) }
                                Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
                            }
                        }.buttonStyle(.plain)
                    }
                }
                Section { Button { showingBuilder = true } label: { Label("questionnaires.create", systemImage: "plus.circle.fill") } }
                Section("questionnaires.history") {
                    ForEach(store.data.questionnaireResults.sorted { $0.date > $1.date }.prefix(10)) { result in
                        VStack(alignment: .leading) {
                            Text(store.data.questionnaires.first(where: { $0.id == result.questionnaireID })?.title ?? "questionnaires.deleted_form")
                            Text(result.date.formatted(date: .abbreviated, time: .shortened)).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("tab.questionnaires")
            .sheet(isPresented: $showingBuilder) { QuestionnaireBuilderView() }
            .sheet(item: $selected) { form in QuestionnaireRunnerView(questionnaire: form) }
        }
    }
}

struct QuestionnaireBuilderView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var prompts: [String] = [""]
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("questionnaires.form_details") { TextField("questionnaires.title_placeholder", text: $title) }
                Section("questionnaires.questions") {
                    ForEach(prompts.indices, id: \.self) { index in
                        HStack {
                            TextField(String(format: NSLocalizedString("questionnaires.question_number", comment: ""), index + 1), text: $prompts[index], axis: .vertical)
                            if prompts.count > 1 { Button(role: .destructive) { prompts.remove(at: index) } label: { Image(systemName: "minus.circle") } }
                        }
                    }
                    Button { prompts.append("") } label: { Label("questionnaires.add_question", systemImage: "plus") }
                }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle("questionnaires.new_form")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("common.cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("common.save") { save() }.disabled(title.isEmpty || prompts.allSatisfy { $0.trimmingCharacters(in: .whitespaces).isEmpty }) }
            }
        }
    }
    private func save() {
        let questions = prompts.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }.map { SelfQuestion(prompt: $0) }
        do { try store.addQuestionnaire(SelfQuestionnaire(title: title, questions: questions)); dismiss() }
        catch { self.error = error.localizedDescription }
    }
}

struct QuestionnaireRunnerView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    let questionnaire: SelfQuestionnaire
    @State private var answers: [UUID: String] = [:]
    @State private var note = ""
    @State private var error: String?

    var body: some View {
        NavigationStack {
            Form {
                Section { Text("questionnaires.personal_observation_note").font(.caption).foregroundStyle(.secondary) }
                ForEach(Array(questionnaire.questions.enumerated()), id: \.element.id) { index, question in
                    Section("\(index + 1). \(question.prompt)") {
                        if question.kind == .scale {
                            Picker("questionnaires.answer", selection: binding(for: question.id)) {
                                Text("questionnaires.not_answered").tag("")
                                ForEach(0...10, id: \.self) { Text("\($0)").tag(String($0)) }
                            }.pickerStyle(.segmented)
                        } else {
                            TextField("questionnaires.answer_placeholder", text: binding(for: question.id), axis: .vertical).lineLimit(2...5)
                        }
                    }
                }
                Section("checkin.note") { TextEditor(text: $note).frame(minHeight: 70) }
                if let error { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle(questionnaire.title).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("common.cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("common.finish") { finish() } }
            }
        }
    }
    private func binding(for id: UUID) -> Binding<String> { Binding(get: { answers[id] ?? "" }, set: { answers[id] = $0 }) }
    private func finish() {
        let result = QuestionnaireResult(questionnaireID: questionnaire.id, answers: answers.mapValues { $0 }, note: note)
        do { try store.saveQuestionnaireResult(result); dismiss() } catch { self.error = error.localizedDescription }
    }
}
