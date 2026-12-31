import Foundation
import ZIPFoundation

enum APKInspector {
    static func inspect(url: URL) throws -> APKReport {
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }

        let values = try url.resourceValues(forKeys: [.fileSizeKey, .nameKey])
        let archive = try Archive(url: url, accessMode: .read)
        var names: [String] = []
        var abis = Set<String>()
        var dex = 0

        for entry in archive {
            let name = entry.path
            names.append(name)
            if name.hasSuffix(".dex") { dex += 1 }
            if name.hasPrefix("lib/") {
                let parts = name.split(separator: "/")
                if parts.count > 2 { abis.insert(String(parts[1])) }
            }
        }
        return APKReport(fileName: values.name ?? url.lastPathComponent,
                         size: Int64(values.fileSize ?? 0),
                         entries: names.sorted(), dexCount: dex,
                         nativeABIs: abis.sorted())
    }
}
