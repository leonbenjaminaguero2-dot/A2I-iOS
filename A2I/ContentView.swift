import SwiftUI
import UniformTypeIdentifiers

struct APKReport: Identifiable {
    let id = UUID()
    let fileName: String
    let size: Int64
    let entries: [String]
    let dexCount: Int
    let nativeABIs: [String]
}

struct ContentView: View {
    @State private var showingImporter = false
    @State private var report: APKReport?
    @State private var errorMessage: String?
    @State private var showInstallHelp = false

    private let accent = Color(red: 0.30, green: 0.88, blue: 0.68)

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.055, blue: 0.09), .black],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer(minLength: 22)
                HStack(spacing: 12) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 23, weight: .bold))
                        .foregroundStyle(accent)
                        .frame(width: 54, height: 54)
                        .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 17))
                    VStack(alignment: .leading, spacing: 3) {
                        Text("A2I").font(.system(size: 34, weight: .black, design: .rounded))
                        Text("APK  →  IPA").font(.caption.weight(.semibold)).foregroundStyle(.white.opacity(0.55))
                    }
                    Spacer()
                    Text("BETA").font(.caption2.bold()).padding(.horizontal, 10).padding(.vertical, 6)
                        .background(accent.opacity(0.16), in: Capsule()).foregroundStyle(accent)
                }
                .padding(.horizontal, 25)

                Spacer()
                VStack(spacing: 15) {
                    Image(systemName: "doc.zipper")
                        .font(.system(size: 48, weight: .light))
                        .foregroundStyle(accent)
                    Text(report == nil ? "Importá tu APK" : "APK analizado")
                        .font(.title2.bold()).foregroundStyle(.white)
                    Text(report == nil
                         ? "A2I inspecciona el paquete y determina qué se necesita para crear un port iOS."
                         : "Ya revisamos la estructura del archivo. Mirá el diagnóstico antes de continuar.")
                        .font(.subheadline).multilineTextAlignment(.center)
                        .foregroundStyle(.white.opacity(0.62))
                    Button { showingImporter = true } label: {
                        Label(report == nil ? "Importar APK" : "Elegir otro APK", systemImage: "plus")
                            .font(.headline).foregroundStyle(.black)
                            .frame(maxWidth: .infinity).padding(.vertical, 17)
                            .background(accent, in: RoundedRectangle(cornerRadius: 17))
                    }
                    .padding(.top, 8)
                }
                .padding(24)
                .background(.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 26))
                .overlay(RoundedRectangle(cornerRadius: 26).stroke(.white.opacity(0.09)))
                .padding(.horizontal, 22)

                if let report {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(report.fileName).font(.headline).lineLimit(1)
                        Text(ByteCountFormatter.string(fromByteCount: report.size, countStyle: .file))
                            .font(.caption).foregroundStyle(.white.opacity(0.55))
                        Label("\(report.dexCount) archivos DEX", systemImage: "curlybraces")
                        Label(report.nativeABIs.isEmpty ? "Sin librerías nativas detectadas" : "ABI: " + report.nativeABIs.joined(separator: ", "),
                              systemImage: "cpu")
                        Text("Este análisis no convierte el APK. Para generar una app iOS ejecutable hace falta portar o reconstruir el código Android; un APK no se puede renombrar como IPA.")
                            .font(.caption).foregroundStyle(.orange.opacity(0.95))
                            .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                    }
                    .font(.subheadline).foregroundStyle(.white.opacity(0.85))
                    .padding(18).frame(maxWidth: .infinity, alignment: .leading)
                    .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 18))
                    .padding(.horizontal, 22)
                }
                if let errorMessage {
                    Text(errorMessage).font(.caption).foregroundStyle(.red).padding(.horizontal, 24)
                }
                Spacer()
                Button { showInstallHelp = true } label: {
                    Label("¿Y cómo se instala?", systemImage: "questionmark.circle")
                        .font(.subheadline.weight(.semibold)).foregroundStyle(.white.opacity(0.82))
                        .padding(.vertical, 12)
                }
                .padding(.bottom, 12)
            }
        }
        .preferredColorScheme(.dark)
        .fileImporter(isPresented: $showingImporter, allowedContentTypes: [UTType(filenameExtension: "apk") ?? .data],
                      allowsMultipleSelection: false) { result in
            do {
                guard let url = try result.get().first else { return }
                report = try APKInspector.inspect(url: url)
                errorMessage = nil
            } catch { errorMessage = "No se pudo analizar el archivo: \(error.localizedDescription)" }
        }
        .sheet(isPresented: $showInstallHelp) {
            NavigationStack {
                List {
                    Section("Instalación de A2I") {
                        Text("Cuando exista una compilación IPA válida, podrás importarla en SideStore y firmarla con tu Apple ID.")
                        Text("La firma permite instalar la app contenedora A2I; no transforma automáticamente el APK seleccionado en una app iOS.")
                    }
                    Section("Estado") {
                        Label("Importación y análisis básico: implementados", systemImage: "checkmark.circle.fill")
                        Label("Motor de portabilidad Android → iOS: pendiente", systemImage: "hammer")
                        Label("Generación de IPA: pendiente de integrar con el pipeline macOS", systemImage: "hourglass")
                    }
                }
                .navigationTitle("¿Y cómo se instala?")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Listo") { showInstallHelp = false } } }
            }
            .presentationDetents([.medium, .large])
        }
    }
}
