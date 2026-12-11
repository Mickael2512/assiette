===== AddFoodView.swift =====
import SwiftUI
import PhotosUI
import UIKit
import VisionKit

struct AddFoodView: View {
    let day: Date
    /// Repas présélectionné par la section d'où vient l'ajout, modifiable ici.
    @State private var meal: Meal
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var mode = 0
    @State private var text = ""
    @State private var busy = false
    @State private var err = ""
    @State private var cands: [Cand] = []
    @State private var hits: [OFFResult] = []
    @State private var picked: OFFResult?
    @State private var grams = "100"
    @State private var photo: PhotosPickerItem?
    @State private var scanning = false
    @State private var cam = false
    @State private var searchTask: Task<Void, Never>?
    @State private var aiFactors: [UUID: Double] = [:]
    @State private var showingCreateFood = false
    @State private var pendingAdd: Cand?
    @State private var showFastingAlert = false

    init(meal: Meal, day: Date) {
        self.day = day
        _meal = State(initialValue: meal)
    }

    /// Aliments déjà saisis, triés par fréquence puis par récence (5 maximum).
    var recents: [Cand] {
        struct R { var name: String; var count: Int; var last: Date; var detail: String; var m: Macros; var source: String }
        var dict: [String: R] = [:]
        for e in store.entries {
            if var r = dict[e.name] {
                r.count += 1; r.last = max(r.last, e.date); dict[e.name] = r
            } else {
                dict[e.name] = R(name: e.name, count: 1, last: e.date, detail: e.detail, m: e.m, source: e.source)
            }
        }
        return dict.values.sorted { ($0.count, $0.last) > ($1.count, $1.last) }.prefix(5)
            .map { Cand(name: $0.name, detail: $0.detail, m: $0.m, source: $0.source) }
    }

    func add(_ c: Cand) {
        // Avertissement doux si on ajoute un aliment hors fenêtre de repas
        // (seulement pour aujourd'hui : un repas passé ne concerne pas le
        // jeûne en cours). Non bloquant : on peut toujours ajouter.
        if Calendar.current.isDateInToday(day),
           let status = store.fasting.status(), !status.isEating {
            pendingAdd = c
            showFastingAlert = true
            return
        }
        confirmAdd(c)
    }
    func confirmAdd(_ c: Cand) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        store.add(Entry(date: day, meal: meal, name: c.name, detail: c.detail, m: c.m, source: c.source)); dismiss()
    }
    func run(_ job: @escaping () async throws -> Void) {
        busy = true; err = ""
        Task { do { try await job() } catch { err = error.localizedDescription }; busy = false }
    }
    func go() {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        run {
            if mode == 0 {
                async let off = (try? await FoodDB.search(q)) ?? []
                let us = await FoodDB.usdaIfEnabled(q)
                hits = Ciqual.search(q) + (await off) + us; cands = []; picked = nil
                if hits.isEmpty { err = "Aucun résultat dans Open Food Facts et CIQUAL." }
            } else { cands = try await AI.estimate(q, nil); hits = [] }
        }
    }
    func analyze(_ img: UIImage) {
        run { cands = try await AI.estimate(text, img); hits = [] }
    }
    func analyzeItem(_ item: PhotosPickerItem?) {
        guard let item else { return }
        run {
            guard let d = try await item.loadTransferable(type: Data.self), let img = UIImage(data: d) else { throw AIError.bad("Photo illisible.") }
            cands = try await AI.estimate(text, img); hits = []
        }
    }
    func lookup(_ code: String) {
        run {
            if let r = try await FoodDB.barcode(code) { hits = [r]; picked = r; cands = [] }
            else { err = "Produit introuvable dans Open Food Facts." }
        }
    }

    // MARK: - Aliments personnalisés et favoris

    /// Aliments perso filtrés par la recherche (tous si le champ est vide).
    var customMatches: [CustomFood] {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.customFoods }
        return store.customFoods.filter { $0.name.localizedCaseInsensitiveContains(q) }
    }

    /// Sous-titre d'un résultat : n'affiche que les parties non vides (« CIQUAL · 100 g : … »).
    func hitSubtitle(_ h: OFFResult) -> String {
        let head = [h.source, h.brand].filter { !$0.isEmpty }.joined(separator: " · ")
        return "\(head) · 100 g : \(h.per100.line)"
    }

    /// Étoile favori (pleine si déjà favori).
    func starButton(name: String, source: String, fav: FavFood) -> some View {
        Button { store.toggleFavorite(fav) } label: {
            Image(systemName: store.isFavorite(name: name, source: source) ? "star.fill" : "star")
                .foregroundStyle(store.isFavorite(name: name, source: source) ? .yellow : .secondary)
        }
        .buttonStyle(.plain)
    }

    /// Toucher un favori ouvre le sélecteur de quantité comme un résultat OFF
    /// quand sa portion s'exprime en grammes, sinon l'ajoute directement.
    func pickFavorite(_ f: FavFood) {
        if let g = gramsIn(f.detail), g > 0 {
            picked = OFFResult(name: f.name, brand: "", per100: f.m.scaled(100 / g), source: f.source)
            grams = "100"
        } else {
            add(Cand(name: f.name, detail: f.detail, m: f.m, source: f.source))
        }
    }

    /// Extrait les grammes d'une portion du type « 150 g » (nil sinon).
    func gramsIn(_ s: String) -> Double? {
        let t = s.trimmingCharacters(in: .whitespaces)
        guard t.hasSuffix("g") else { return nil }
        return Double(t.dropLast().trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: "."))
    }

    /// Détail d'une portion mise à l'échelle (« 150 g » × 1,5 → « 225 g »).
    func scaledDetail(_ detail: String, _ f: Double) -> String {
        guard f != 1, let g = gramsIn(detail) else { return detail }
        return "\(Int((g * f).rounded())) g"
    }

    var body: some View {
        NavigationStack {
            Form {
                mealPicker
                modePicker
                if mode == 1 { photoModeButtons } else { searchSection }
                statusRows
                quantitySection
                favoritesSection
                customFoodsSection
                recentsSection
                hitRows
                candidateRows
            }
            .navigationTitle(meal.title).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            .onChange(of: photo) { _, item in analyzeItem(item) }
            .onChange(of: text) { _, v in
                guard mode == 0 else { return }
                searchTask?.cancel()
                let q = v.trimmingCharacters(in: .whitespacesAndNewlines)
                guard q.count >= 3 else { hits = []; return }
                searchTask = Task {
                    try? await Task.sleep(nanoseconds: 450_000_000)
                    guard !Task.isCancelled else { return }
                    let off = (try? await FoodDB.search(q)) ?? []
                    if !Task.isCancelled { hits = Ciqual.search(q) + off; cands = []; picked = nil }
                }
            }
            .fullScreenCover(isPresented: $cam) { CameraView { analyze($0) }.ignoresSafeArea() }
            .fullScreenCover(isPresented: $scanning) { ScannerSheet { code in scanning = false; lookup(code) } }
            .sheet(isPresented: $showingCreateFood) { CustomFoodForm() }
            .alert("Tu es en période de jeûne", isPresented: $showFastingAlert) {
                Button("Ajouter quand même") { if let c = pendingAdd { confirmAdd(c) } }
                Button("Annuler", role: .cancel) { pendingAdd = nil }
            } message: {
                if let resume = store.fasting.status()?.resumeTime {
                    Text("Reprise de la fenêtre de repas à \(frDate(resume, "HH:mm")). Ajouter quand même ?")
                } else {
                    Text("Ajouter quand même ?")
                }
            }
        }
    }

    // MARK: - Sections extraites du body : le compilateur ne parvenait
    // plus à inférer le type de ce gros Form en un seul bloc
    // (« unable to type-check this expression in reasonable time »).
    // Comportement strictement identique, mêmes sections et même ordre.

    /// Sélecteur du repas (présélectionné par la section d'origine).
    @ViewBuilder private var mealPicker: some View {
        Picker("Repas", selection: $meal) {
            ForEach(Meal.allCases) { Text($0.shortTitle).tag($0) }
        }
        .pickerStyle(.segmented).listRowBackground(Color.clear)
    }

    /// Sélecteur du mode (recherche / photo / texte).
    @ViewBuilder private var modePicker: some View {
        Picker("", selection: $mode) { Text("Recherche").tag(0); Text("Photo").tag(1); Text("Texte").tag(2) }
            .pickerStyle(.segmented).listRowBackground(Color.clear)
    }

    /// Boutons photo quand le mode Photo est actif.
    @ViewBuilder private var photoModeButtons: some View {
        Button { cam = true } label: { Label("Prendre une photo du plat", systemImage: "camera.fill") }
        PhotosPicker(selection: $photo, matching: .images) { Label("Choisir dans la photothèque", systemImage: "photo") }
    }

    /// Champ de recherche + boutons Rechercher/Estimer, Scanner et Photo.
    @ViewBuilder private var searchSection: some View {
        Section {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                TextField(mode == 0 ? "Rechercher un aliment…" : "Ex. 2 œufs, 1 tranche de pain complet", text: $text)
                    .font(.system(.body, design: .rounded))
                    .onSubmit(go)
                if !text.isEmpty {
                    Button { text = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary) }
                }
            }
            Button(mode == 0 ? "Rechercher" : "Estimer", action: go).disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
            if mode == 0 {
                HStack {
                    Button { scanning = true } label: { Label("Scanner", systemImage: "barcode.viewfinder") }
                        .disabled(!DataScannerViewController.isSupported)
                    Spacer()
                    Button { cam = true } label: { Label("Photo", systemImage: "camera.fill") }
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
    }

    /// Indicateur de chargement et message d'erreur.
    @ViewBuilder private var statusRows: some View {
        if busy { HStack { ProgressView(); Text("Analyse…").foregroundStyle(.secondary) } }
        if !err.isEmpty { Text(err).foregroundStyle(.red) }
    }

    /// Sélecteur de quantité pour l'aliment choisi.
    @ViewBuilder private var quantitySection: some View {
        if let p = picked {
            Section("Quantité") {
                TextField("Grammes", text: $grams).keyboardType(.decimalPad)
                Button("Ajouter \(p.name)") {
                    let q = Double(grams.replacingOccurrences(of: ",", with: ".")) ?? 100
                    add(Cand(name: p.name, detail: "\(Int(q)) g", m: p.per100.scaled(q / 100), source: p.source))
                }
            }
        }
    }

    /// Favoris (quand aucune recherche n'est en cours).
    @ViewBuilder private var favoritesSection: some View {
        if mode == 0 && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !store.favorites.isEmpty {
            Section("Favoris") {
                ForEach(store.favorites) { f in
                    HStack {
                        Button { pickFavorite(f) } label: {
                            VStack(alignment: .leading) {
                                Text(f.name).font(.system(.body, design: .rounded).weight(.medium)).foregroundStyle(.primary)
                                Text("\(f.detail) · \(f.m.line)").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        Button { store.removeFavorite(f.id) } label: {
                            Image(systemName: "star.fill").foregroundStyle(.yellow)
                        }.buttonStyle(.plain)
                    }
                }
            }
        }
    }

    /// Aliments personnalisés + création.
    @ViewBuilder private var customFoodsSection: some View {
        if mode == 0 {
            Section("Mes aliments") {
                ForEach(customMatches) { cf in
                    HStack {
                        Button {
                            picked = OFFResult(name: cf.name, brand: "", per100: cf.per100, source: "Mes aliments")
                            grams = "100"
                        } label: {
                            VStack(alignment: .leading) {
                                Text(cf.name).font(.system(.body, design: .rounded)).foregroundStyle(.primary)
                                Text("Mes aliments · 100 g : \(cf.per100.line)").font(.caption).foregroundStyle(.secondary)
                            }
                        }
                        Spacer()
                        starButton(name: cf.name, source: "Mes aliments",
                                   fav: FavFood(name: cf.name, detail: "100 g", m: cf.per100, source: "Mes aliments"))
                    }
                }
                .onDelete { offsets in
                    for i in offsets { store.removeCustomFood(customMatches[i].id) }
                }
                if customMatches.isEmpty {
                    Text(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                         ? "Aucun aliment personnalisé pour l'instant."
                         : "Aucun aliment personnalisé ne correspond.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                Button { showingCreateFood = true } label: { Label("Créer un aliment", systemImage: "plus.circle") }
            }
        }
    }

    /// Aliments récents (5 maximum).
    @ViewBuilder private var recentsSection: some View {
        if mode == 0 && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !recents.isEmpty {
            Section("Récents") {
                ForEach(recents) { c in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(c.name).font(.system(.body, design: .rounded).weight(.medium))
                            Text("\(c.detail) · \(c.m.line)").font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        starButton(name: c.name, source: c.source,
                                   fav: FavFood(name: c.name, detail: c.detail, m: c.m, source: c.source))
                        Button("Ajouter") { add(c) }.buttonStyle(.borderedProminent)
                    }
                }
            }
        }
    }

    /// Résultats de recherche (CIQUAL / Open Food Facts / USDA).
    @ViewBuilder private var hitRows: some View {
        ForEach(hits) { h in
            HStack {
                Button { picked = h } label: {
                    VStack(alignment: .leading) {
                        Text(h.name).font(.system(.body, design: .rounded)).foregroundStyle(.primary)
                        Text(hitSubtitle(h)).font(.caption).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                starButton(name: h.name, source: h.source,
                           fav: FavFood(name: h.name, detail: "100 g", m: h.per100, source: h.source))
            }
        }
    }

    /// Candidats IA avec sélecteur de portion.
    @ViewBuilder private var candidateRows: some View {
        ForEach(cands) { c in
            let factor = aiFactors[c.id] ?? 1
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(c.name).font(.system(.body, design: .rounded).weight(.medium))
                        Text("\(scaledDetail(c.detail, factor)) · \(c.m.scaled(factor).line)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Ajouter") {
                        add(Cand(name: c.name, detail: scaledDetail(c.detail, factor),
                                 m: c.m.scaled(factor), source: c.source))
                    }.buttonStyle(.borderedProminent)
                }
                HStack(spacing: 6) {
                    Text("Portion").font(.caption).foregroundStyle(.secondary)
                    Picker("", selection: Binding(get: { aiFactors[c.id] ?? 1 }, set: { aiFactors[c.id] = $0 })) {
                        Text("×0,5").tag(0.5); Text("×1").tag(1.0); Text("×1,5").tag(1.5); Text("×2").tag(2.0)
                    }
                    .pickerStyle(.segmented)
                }
            }
        }
    }
}

/// Feuille de création d'un aliment personnalisé (valeurs pour 100 g).
struct CustomFoodForm: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var kcal = ""
    @State private var p = ""
    @State private var l = ""
    @State private var g = ""
    var valid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && (Double(kcal.replacingOccurrences(of: ",", with: ".")) ?? 0) > 0
    }
    func num(_ s: String) -> Double { Double(s.replacingOccurrences(of: ",", with: ".")) ?? 0 }
    var body: some View {
        NavigationStack {
            Form {
                Section("Aliment") { TextField("Nom (ex. sauce maison)", text: $name) }
                Section("Valeurs pour 100 g") {
                    TextField("Calories (kcal)", text: $kcal).keyboardType(.decimalPad)
                    TextField("Protéines (g)", text: $p).keyboardType(.decimalPad)
                    TextField("Lipides (g)", text: $l).keyboardType(.decimalPad)
                    TextField("Glucides (g)", text: $g).keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Nouvel aliment").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        store.addCustomFood(CustomFood(name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                                                       per100: Macros(kcal: num(kcal), p: num(p), l: num(l), g: num(g))))
                        dismiss()
                    }.disabled(!valid)
                }
            }
        }
    }
}

