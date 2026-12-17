import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var folderURL: URL?
    @State private var packageFiles: [URL] = []
    @State private var outputText: String = "Select your Postal2 folder to inspect UE2 package headers."
    @State private var showingPicker = false

    private let supportedExtensions: Set<String> = ["u", "utx", "usx", "ukx", "uax", "fuk"]

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 12) {
                Button("Select Postal2 Folder") {
                    showingPicker = true
                }
                .buttonStyle(.borderedProminent)

                ScrollView {
                    Text(outputText)
                        .font(.system(.footnote, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 200)

                List(packageFiles, id: \.self) { fileURL in
                    Button(fileURL.lastPathComponent) {
                        inspect(fileURL)
                    }
                }
            }
            .padding()
            .navigationTitle("UE2 Inspector")
            .fileImporter(
                isPresented: $showingPicker,
                allowedContentTypes: [.folder],
                allowsMultipleSelection: false
            ) { result in
                guard case .success(let urls) = result, let picked = urls.first else { return }
                loadFolder(picked)
            }
        }
    }

    private func loadFolder(_ url: URL) {
        let accessed = url.startAccessingSecurityScopedResource()
        defer {
            if accessed { url.stopAccessingSecurityScopedResource() }
        }

        folderURL = url
        var found: [URL] = []
        if let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        ) {
            for case let item as URL in enumerator {
                if supportedExtensions.contains(item.pathExtension.lowercased()) {
                    found.append(item)
                }
            }
        }
        packageFiles = found.sorted { $0.lastPathComponent < $1.lastPathComponent }
        outputText = "Found \(packageFiles.count) UE2 package file(s). Tap any file to read its header."
    }

    private func inspect(_ fileURL: URL) {
        let rootAccessed = folderURL?.startAccessingSecurityScopedResource() ?? false
        let fileAccessed = fileURL.startAccessingSecurityScopedResource()
        defer {
            if fileAccessed { fileURL.stopAccessingSecurityScopedResource() }
            if rootAccessed { folderURL?.stopAccessingSecurityScopedResource() }
        }

        let info = UE2PackageBridge.inspectPackage(atPath: fileURL.path, maxNames: 40)
        let error = info["error"] as? String ?? ""
        if !error.isEmpty {
            outputText = "\(fileURL.lastPathComponent)\nError: \(error)"
            return
        }

        let sig = info["signature"] as? UInt32 ?? 0
        let ver = info["packageVersion"] as? UInt16 ?? 0
        let lic = info["licenseeVersion"] as? UInt16 ?? 0
        let namesCount = info["nameCount"] as? Int32 ?? 0
        let exportsCount = info["exportCount"] as? Int32 ?? 0
        let importsCount = info["importCount"] as? Int32 ?? 0
        let names = info["names"] as? [String] ?? []

        outputText = [
            "File: \(fileURL.lastPathComponent)",
            String(format: "Signature: 0x%08X", sig),
            "Version: \(ver) (Licensee: \(lic))",
            "Tables -> Names: \(namesCount), Exports: \(exportsCount), Imports: \(importsCount)",
            "Sample Names: " + names.prefix(15).joined(separator: ", ")
        ].joined(separator: "\n")
    }
}
