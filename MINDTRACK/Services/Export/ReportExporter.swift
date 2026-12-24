import Foundation
import UIKit

struct ReportExporter {
    func makeCSV(from data: AppData) -> URL? {
        let formatter = ISO8601DateFormatter()
        var rows = ["date,mood,anxiety,energy,stress,sleep_hours,note"]
        for item in data.checkIns.sorted(by: { $0.date < $1.date }) {
            let fields = [formatter.string(from: item.date), String(item.mood), String(item.anxiety),
                          String(item.energy), String(item.stress), String(item.sleepHours), csvField(item.note)]
            rows.append(fields.joined(separator: ","))
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MINDTRACK-\(UUID().uuidString).csv")
        do { try ("\u{FEFF}" + rows.joined(separator: "\r\n")).write(to: url, atomically: true, encoding: .utf8); return url }
        catch { return nil }
    }

    private func csvField(_ value: String) -> String {
        let normalized = value.replacingOccurrences(of: "\r\n", with: " ")
            .replacingOccurrences(of: "\n", with: " ").replacingOccurrences(of: "\r", with: " ")
        let first = normalized.trimmingCharacters(in: .whitespacesAndNewlines).first
        let protected = (first == "=" || first == "+" || first == "-" || first == "@" || first == "\t") ? "'" + normalized : normalized
        return "\"" + protected.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    func makePDF(from data: AppData, days: Int = 30) -> URL? {
        let start = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .distantPast
        let checkIns = data.checkIns.filter { $0.date >= start }.sorted { $0.date < $1.date }
        let symptoms = data.symptomEntries.filter { $0.date >= start }.sorted { $0.date < $1.date }
        let intakes = data.medicationIntakes.filter { $0.recordedAt >= start }.sorted { $0.recordedAt < $1.recordedAt }
        let bounds = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: bounds)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("MINDTRACK-report-\(UUID().uuidString).pdf")
        do {
            try renderer.writePDF(to: url) { context in
                var y: CGFloat = 48
                func newPage() {
                    context.beginPage(); y = 48
                    let headerAttributes: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 8, weight: .medium), .foregroundColor: UIColor.secondaryLabel]
                    ("MINDTRACK · Personal self-observation report" as NSString).draw(at: CGPoint(x: 42, y: 22), withAttributes: headerAttributes)
                }
                func drawLine(_ text: String, size: CGFloat = 11, bold: Bool = false) {
                    let font = bold ? UIFont.boldSystemFont(ofSize: size) : UIFont.systemFont(ofSize: size)
                    let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: UIColor.label]
                    let maxWidth: CGFloat = 510
                    let words = text.split(whereSeparator: { $0.isWhitespace }).map(String.init)
                    var line = ""
                    let lineHeight = font.lineHeight + 3
                    for word in words {
                        let candidate = line.isEmpty ? word : line + " " + word
                        let width = (candidate as NSString).size(withAttributes: attributes).width
                        if width > maxWidth && !line.isEmpty {
                            if y + lineHeight > 794 { newPage() }
                            (line as NSString).draw(at: CGPoint(x: 42, y: y), withAttributes: attributes)
                            y += lineHeight; line = word
                        } else { line = candidate }
                    }
                    if !line.isEmpty {
                        if y + lineHeight > 794 { newPage() }
                        (line as NSString).draw(at: CGPoint(x: 42, y: y), withAttributes: attributes)
                        y += lineHeight
                    }
                }
                func section(_ title: String) {
                    if y > 750 { newPage() }
                    y += 12; drawLine(title, size: 16, bold: true); y += 3
                }
                newPage()
                drawLine("MINDTRACK", size: 25, bold: true)
                drawLine("Personal self-observation summary", size: 15)
                drawLine("Period: last \(days) days · Generated: \(Date.now.formatted())")
                drawLine("This report contains self-reported observations. It is not a diagnosis.", size: 10)
                section("Daily check-ins")
                if checkIns.isEmpty { drawLine("No entries in this period.") }
                for item in checkIns {
                    drawLine("\(item.date.formatted(date: .abbreviated, time: .omitted)): mood \(item.mood)/10, anxiety \(item.anxiety)/10, energy \(item.energy)/10, stress \(item.stress)/10, sleep \(item.sleepHours, format: .number.precision(.fractionLength(1))) h", size: 10)
                    if !item.note.isEmpty { drawLine("Note: \(item.note)", size: 9) }
                }
                section("Tracked symptoms")
                if symptoms.isEmpty { drawLine("No symptom entries in this period.") }
                for entry in symptoms {
                    let name = data.symptoms.first(where: { $0.id == entry.symptomID })?.name ?? "Unknown symptom"
                    drawLine("\(entry.date.formatted(date: .abbreviated, time: .shortened)): \(name), intensity \(entry.intensity)/10", size: 10)
                    if !entry.note.isEmpty { drawLine("Note: \(entry.note)", size: 9) }
                }
                section("Medication log")
                if intakes.isEmpty { drawLine("No medication log entries in this period.") }
                for item in intakes {
                    let name = data.medications.first(where: { $0.id == item.medicationID })?.name ?? "Unknown medication"
                    drawLine("\(item.recordedAt.formatted(date: .abbreviated, time: .shortened)): \(name) — \(item.wasTaken ? "marked taken" : "marked skipped")", size: 10)
                    if !item.note.isEmpty { drawLine("Note: \(item.note)", size: 9) }
                }
            }
            return url
        } catch { return nil }
    }
}
