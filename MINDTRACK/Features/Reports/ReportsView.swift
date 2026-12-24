import SwiftUI
import UIKit

struct ReportsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var shareURL: URL?
    @State private var exportError = false
    private let exporter = ReportExporter()

    var body: some View {
        List {
            Section("reports.pdf_section") {
                Button { shareURL = exporter.makePDF(from: store.data, days: 30); exportError = shareURL == nil } label: {
                    Label("reports.export_pdf", systemImage: "doc.richtext").padding(.vertical, 4)
                }
            }
            Section("reports.csv_section") {
                Button { shareURL = exporter.makeCSV(from: store.data); exportError = shareURL == nil } label: {
                    Label("reports.export_csv", systemImage: "tablecells").padding(.vertical, 4)
                }
            }
            Section { Text("reports.privacy_note").font(.caption).foregroundStyle(.secondary) }
        }
        .navigationTitle("reports.title")
        .sheet(item: Binding(get: { shareURL.map(ShareItem.init) }, set: { shareURL = $0?.url })) { item in ShareSheet(items: [item.url]) }
        .alert("reports.export_error", isPresented: $exportError) { Button("common.ok", role: .cancel) {} }
    }
}

private struct ShareItem: Identifiable { let id = UUID(); let url: URL; init(_ url: URL) { self.url = url } }
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController { UIActivityViewController(activityItems: items, applicationActivities: nil) }
    func updateUIViewController(_ controller: UIActivityViewController, context: Context) {}
}
