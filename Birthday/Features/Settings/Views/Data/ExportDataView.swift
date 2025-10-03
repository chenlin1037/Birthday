//
// ExportDataView.swift
// Birthday
//
//  Created by luckly on 2025/8/22.
//

import SwiftUI
import UniformTypeIdentifiers

struct ExportDataView: View {
    // @StateObject private var eventStore = EventStore()
    @EnvironmentObject var eventStore: EventStore
    @EnvironmentObject var adaptiveManager: AdaptiveLayoutManager
    @State private var selectedFormat: ExportFormat = .txt
    @State private var isExporting = false
    @State private var showShareSheet = false
    @State private var exportURL: URL?
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    enum ExportFormat: String, CaseIterable {
        case txt = "TXT"
        case csv = "Excel (CSV)"
        
        var fileExtension: String {
            switch self {
            case .txt: return "txt"
            case .csv: return "csv"
            }
        }
        
        var utType: UTType {
            switch self {
            case .txt: return .plainText
            case .csv: return .commaSeparatedText
            }
        }
    }
    
    // MARK: - View Components
    @ViewBuilder
    private var headerSection: some View {
        VStack(spacing: adaptiveManager.spacing(12)) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: adaptiveManager.fontSize(40)))
                .foregroundColor(.blue)
            
            Text("export.data")
                .font(.system(size: adaptiveManager.fontSize(24), weight: .bold))
            
            Text("export.description")
                .font(.system(size: adaptiveManager.fontSize(16)))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, adaptiveManager.spacing(20))
    }
    
    @ViewBuilder
    private var dataSummarySection: some View {
        VStack(spacing: adaptiveManager.spacing(8)) {
            HStack {
                Text("data.summary")
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                Spacer()
            }
            
            HStack {
                Image(systemName: "person.2.fill")
                    .foregroundColor(.blue)
                Text(String(format: NSLocalizedString("data.friends_count", comment: ""), eventStore.events.count))
                    .font(.system(size: adaptiveManager.fontSize(16)))
                Spacer()
            }
        }
        .padding(.horizontal, adaptiveManager.spacing(20))
        .padding(.vertical, adaptiveManager.spacing(16))
        .background(
            RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
                .fill(Color.gray.opacity(0.1))
        )
    }
    
    @ViewBuilder
    private var formatSelectionSection: some View {
        VStack(spacing: adaptiveManager.spacing(12)) {
            HStack {
                Text("export.select_format")
                    .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                Spacer()
            }
            
            ForEach(ExportFormat.allCases, id: \.self) { format in
                HStack {
                    Image(systemName: selectedFormat == format ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(selectedFormat == format ? .blue : .gray)
                        .font(.system(size: adaptiveManager.fontSize(20)))
                    
                    VStack(alignment: .leading, spacing: adaptiveManager.spacing(4)) {
                        Text(format.rawValue)
                            .font(.system(size: adaptiveManager.fontSize(16), weight: .medium))
                        
                        Text(format == .txt ? "export.txt_description" : "export.csv_description")
                            .font(.system(size: adaptiveManager.fontSize(14)))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    selectedFormat = format
                }
                .padding(.vertical, adaptiveManager.spacing(12))
                .padding(.horizontal, adaptiveManager.spacing(16))
                .background(
                    RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(10))
                        .fill(selectedFormat == format ? Color.blue.opacity(0.2) : Color.clear)
                )
            }
        }
    }
    
    @ViewBuilder
    private var exportButtonSection: some View {
        VStack(spacing: adaptiveManager.spacing(8)) {
            Button(action: exportData) {
                HStack {
                    if isExporting {
                        ProgressView()
                            .scaleEffect(0.8)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "square.and.arrow.up")
                    }
                    
                    Text(isExporting ? "export.exporting" : "export.data")
                        .font(.system(size: adaptiveManager.fontSize(18), weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(width: adaptiveManager.width(280), height: adaptiveManager.height(50))
                .background(
                    RoundedRectangle(cornerRadius: adaptiveManager.cornerRadius(12))
                        .fill(eventStore.events.isEmpty ? Color.gray : Color.blue)
                )
            }
            .disabled(eventStore.events.isEmpty || isExporting)
            
            if eventStore.events.isEmpty {
                Text("export.no_data")
                    .font(.system(size: adaptiveManager.fontSize(14)))
                    .foregroundColor(.secondary)
            }
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: adaptiveManager.spacing(20)) {
                headerSection
                dataSummarySection
                formatSelectionSection
                
                Spacer()
                
                exportButtonSection
            }
            .padding(.horizontal, adaptiveManager.spacing(20))
            .navigationTitle("export.data")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = exportURL {
                ExportShareView(url: url)
            }
        }
        .alert("export.result", isPresented: $showAlert) {
            Button("common.ok", role: .cancel) { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func exportData() {
        guard !eventStore.events.isEmpty else { return }
        
        isExporting = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let content = generateExportContent()
                let url = try saveToFile(content: content)
                
                DispatchQueue.main.async {
                    self.exportURL = url
                    self.isExporting = false
                    self.showShareSheet = true
                }
            } catch {
                DispatchQueue.main.async {
                    self.isExporting = false
                    self.alertMessage = "\(NSLocalizedString("export.failed", comment: "")): \(error.localizedDescription)"
                    self.showAlert = true
                }
            }
        }
    }
    
    private func generateExportContent() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        switch selectedFormat {
        case .txt:
            return generateTXTContent(dateFormatter: dateFormatter)
        case .csv:
            return generateCSVContent(dateFormatter: dateFormatter)
        }
    }
    
    private func generateTXTContent(dateFormatter: DateFormatter) -> String {
        var content = "\(NSLocalizedString("export.birthday_data", comment: ""))\n"
        content += "\(NSLocalizedString("export.time", comment: "")): \(dateFormatter.string(from: Date()))\n"
        content += "\(NSLocalizedString("export.total_count", comment: "")): \(eventStore.events.count)\n"
        content += String(repeating: "=", count: 40) + "\n\n"
        
        let sortedEvents = eventStore.events.sorted { $0.name < $1.name }
        
        for (index, event) in sortedEvents.enumerated() {
            content += "\(index + 1). \(event.name)\n"
            content += "   \(NSLocalizedString("form.birthday", comment: "")): \(dateFormatter.string(from: event.birthdayDate))\n"
            if !event.note.isEmpty {
                content += "   \(NSLocalizedString("form.note", comment: "")): \(event.note)\n"
            }
            content += "\n"
        }
        
        return content
    }
    
    private func generateCSVContent(dateFormatter: DateFormatter) -> String {
        var content = "\(NSLocalizedString("form.name", comment: "")),\(NSLocalizedString("form.birthday", comment: "")),\(NSLocalizedString("form.note", comment: ""))\n"
        
        let sortedEvents = eventStore.events.sorted { $0.name < $1.name }
        
        for event in sortedEvents {
            let name = escapeCSVField(event.name)
            let birthday = dateFormatter.string(from: event.birthdayDate)
            let note = escapeCSVField(event.note)
            
            content += "\(name),\(birthday),\(note)\n"
        }
        
        return content
    }
    
    private func escapeCSVField(_ field: String) -> String {
        if field.contains(",") || field.contains("\"") || field.contains("\n") {
            return "\"\(field.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return field
    }
    
    private func saveToFile(content: String) throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let fileName = "\(NSLocalizedString("export.filename_prefix", comment: ""))_\(DateFormatter.fileNameFormatter.string(from: Date())).\(selectedFormat.fileExtension)"
        let fileURL = documentsPath.appendingPathComponent(fileName)
        
        try content.write(to: fileURL, atomically: true, encoding: .utf8)
        return fileURL
    }
}

// MARK: - ShareView
struct ExportShareView: View {
    let url: URL
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                
                Text("export.success")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("export.saved_to")
                    .foregroundColor(.secondary)
                
                Text(url.lastPathComponent)
                    .font(.caption)
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                
                // 分享按钮
                ShareLink(item: url) {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                        Text("common.share_file")
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                }
                
                Button("common.done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .navigationTitle("export.completed")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("common.done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - DateFormatter Extension
extension DateFormatter {
    static let fileNameFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        return formatter
    }()
}

#Preview {
    ExportDataView()
}
