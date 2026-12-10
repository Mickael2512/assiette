import SwiftUI
import VisionKit

extension FoodDB {
    /// USDA n'est interrogé que si l'utilisateur a saisi sa propre clé dans Réglages.
    /// La clé de démo DEMO_KEY est inutilisable (quotas minuscules, souvent refusée).
    static var usdaEnabled: Bool {
        !(UserDefaults.standard.string(forKey: "usdaKey")?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    static func usdaIfEnabled(_ q: String) async -> [OFFResult] {
        guard usdaEnabled else { return [] }
        return (try? await usda(q)) ?? []
    }

    static func usda(_ q: String) async throws -> [OFFResult] {
        guard let key = UserDefaults.standard.string(forKey: "usdaKey")?.trimmingCharacters(in: .whitespacesAndNewlines), !key.isEmpty else { return [] }
        var c = URLComponents(string: "https://api.nal.usda.gov/fdc/v1/foods/search")!
        c.queryItems = [("query", q), ("pageSize", "12"), ("dataType", "Foundation,SR Legacy"), ("api_key", key)].map { URLQueryItem(name: $0.0, value: $0.1) }
        let (d, _) = try await URLSession.shared.data(from: c.url!)
        guard let j = try JSONSerialization.jsonObject(with: d) as? [String: Any], let fs = j["foods"] as? [[String: Any]] else { return [] }
        return fs.compactMap { f -> OFFResult? in
            guard let n = f["description"] as? String, let ns = f["foodNutrients"] as? [[String: Any]] else { return nil }
            func v(_ num: String) -> Double? { ns.first { ($0["nutrientNumber"] as? String) == num }.flatMap { ($0["value"] as? NSNumber)?.doubleValue } }
            guard let kcal = v("208") else { return nil }
            return OFFResult(name: n, brand: "", per100: Macros(kcal: kcal, p: v("203") ?? 0, l: v("204") ?? 0, g: v("205") ?? 0), source: "USDA")
        }
    }

    static func barcode(_ code: String) async throws -> OFFResult? {
        var r = URLRequest(url: URL(string: "https://world.openfoodfacts.org/api/v2/product/\(code).json?fields=product_name,brands,nutriments")!)
        r.setValue("Assiette/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        let (d, _) = try await URLSession.shared.data(for: r)
        guard let j = try JSONSerialization.jsonObject(with: d) as? [String: Any], let p = j["product"] as? [String: Any],
              let nu = p["nutriments"] as? [String: Any] else { return nil }
        func v(_ k: String) -> Double? { (nu[k] as? NSNumber)?.doubleValue ?? Double(nu[k] as? String ?? "") }
        // Repli : beaucoup de produits n'ont l'énergie qu'en kJ (1 kcal = 4,184 kJ).
        guard let kcal = v("energy-kcal_100g") ?? v("energy-kj_100g").map({ $0 / 4.184 }) ?? v("energy_100g").map({ $0 / 4.184 }) else { return nil }
        return OFFResult(name: p["product_name"] as? String ?? "Produit", brand: p["brands"] as? String ?? "",
                         per100: Macros(kcal: kcal, p: v("proteins_100g") ?? 0, l: v("fat_100g") ?? 0, g: v("carbohydrates_100g") ?? 0))
    }
}

enum Ciqual {
    static let file = URL.documentsDirectory.appending(path: "ciqual.csv")
    static var rows: [OFFResult] = []

    static func split(_ line: String, _ sep: Character) -> [String] {
        var out: [String] = [], cur = "", q = false
        for ch in line {
            if ch == "\"" { q.toggle() } else if ch == sep && !q { out.append(cur); cur = "" } else { cur.append(ch) }
        }
        out.append(cur); return out
    }
    static func num(_ s: String) -> Double {
        Double(s.replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: "<", with: "").trimmingCharacters(in: .whitespaces)) ?? 0
    }
    /// Vrai quand les lignes viennent d'un fichier importé manuellement (il prime sur la base embarquée).
    static var manualLoaded = false

    static func parse(_ t: String) -> [OFFResult] {
        let lines = t.split(whereSeparator: \.isNewline).map(String.init)
        guard let h = lines.first else { return [] }
        let sep: Character = h.contains(";") ? ";" : (h.contains("\t") ? "\t" : ",")
        let cols = split(h, sep).map { $0.lowercased() }
        func idx(_ f: (String) -> Bool) -> Int? { cols.firstIndex(where: f) }
        guard let n = idx({ $0.contains("alim_nom_fr") }),
              let k = idx({ $0.contains("kcal") && $0.contains("1169") }) ?? idx({ $0.contains("kcal") }),
              let p = idx({ $0.hasPrefix("prot") }), let l = idx({ $0.hasPrefix("lipides") }), let g = idx({ $0.hasPrefix("glucides") }) else { return [] }
        return lines.dropFirst().compactMap { ln -> OFFResult? in
            let c = split(ln, sep)
            guard c.count > max(n, k, p, l, g) else { return nil }
            return OFFResult(name: c[n], brand: "", per100: Macros(kcal: num(c[k]), p: num(c[p]), l: num(c[l]), g: num(c[g])), source: "CIQUAL")
        }
    }

    static func load() {
        rows = []
        manualLoaded = false
        // 1. Base embarquée : table CIQUAL 2025 (ANSES), 3 341 aliments, hors ligne,
        //    en deux fichiers (limite de taille d'un push via l'API GitHub).
        for name in ["ciqual-compact-1", "ciqual-compact-2"] {
            if let url = Bundle.main.url(forResource: name, withExtension: "csv"),
               let d = try? Data(contentsOf: url),
               let t = String(data: d, encoding: .utf8) ?? String(data: d, encoding: .isoLatin1) {
                rows += parse(t)
            }
        }
        // 2. Fichier importé manuellement : il prime et remplace la base embarquée.
        if let d = try? Data(contentsOf: file),
           let t = String(data: d, encoding: .utf8) ?? String(data: d, encoding: .isoLatin1) {
            let manual = parse(t)
            if !manual.isEmpty { rows = manual; manualLoaded = true }
        }
    }
    static func search(_ q: String) -> [OFFResult] {
        Array(rows.filter { $0.name.range(of: q, options: [.caseInsensitive, .diacriticInsensitive]) != nil }.prefix(15))
    }
    static func importFile(_ url: URL) throws {
        let ok = url.startAccessingSecurityScopedResource()
        defer { if ok { url.stopAccessingSecurityScopedResource() } }
        try? FileManager.default.removeItem(at: file)
        try FileManager.default.copyItem(at: url, to: file)
        load()
    }
}

struct BarcodeScanner: UIViewControllerRepresentable {
    var onCode: (String) -> Void
    func makeUIViewController(context: Context) -> DataScannerViewController {
        let v = DataScannerViewController(recognizedDataTypes: [.barcode()], qualityLevel: .balanced, recognizesMultipleItems: false,
                                          isHighFrameRateTrackingEnabled: false, isPinchToZoomEnabled: true, isGuidanceEnabled: true, isHighlightingEnabled: true)
        v.delegate = context.coordinator
        return v
    }
    func updateUIViewController(_ v: DataScannerViewController, context: Context) { if !v.isScanning { try? v.startScanning() } }
    func makeCoordinator() -> Coord { Coord(onCode) }
    final class Coord: NSObject, DataScannerViewControllerDelegate {
        let onCode: (String) -> Void
        var done = false
        init(_ f: @escaping (String) -> Void) { onCode = f }
        func dataScanner(_ s: DataScannerViewController, didAdd items: [RecognizedItem], allItems: [RecognizedItem]) {
            guard !done else { return }
            for case .barcode(let b) in items {
                if let p = b.payloadStringValue { done = true; onCode(p); break }
            }
        }
    }
}

struct ScannerSheet: View {
    var onCode: (String) -> Void
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            BarcodeScanner(onCode: onCode).ignoresSafeArea()
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
        }
    }
}

struct CameraView: UIViewControllerRepresentable {
    var onImage: (UIImage) -> Void
    @Environment(\.dismiss) var dismiss
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        p.delegate = context.coordinator
        return p
    }
    func updateUIViewController(_ v: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coord { Coord(self) }
    final class Coord: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let p: CameraView
        init(_ p: CameraView) { self.p = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let i = info[.originalImage] as? UIImage { p.onImage(i) }
            p.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { p.dismiss() }
    }
}
