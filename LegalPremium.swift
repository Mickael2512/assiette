import SwiftUI
import StoreKit

// MARK: - Consentement IA et avertissement santé

enum AIConsent {
    static var state: String { UserDefaults.standard.string(forKey: "aiConsent") ?? "unknown" }
    static var granted: Bool { state == "granted" }
    static func set(_ granted: Bool) {
        UserDefaults.standard.set(granted ? "granted" : "refused", forKey: "aiConsent")
    }
}

let healthDisclaimer = String(localized: "Les valeurs nutritionnelles affichées sont des estimations issues de bases de données publiques et, pour certaines fonctions, de l'intelligence artificielle. Elles peuvent différer des valeurs réelles. assiette ne remplace pas l'avis d'un médecin, d'un diététicien ou d'un autre professionnel de santé. En cas de pathologie, de grossesse, de trouble du comportement alimentaire ou de doute, demandez conseil à un professionnel.")

/// Écran présenté une fois, avant tout premier usage de l'IA.
struct ConsentView: View {
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Image(systemName: "sparkles").font(.inter(.largeTitle)).foregroundStyle(Palette.primary)
                    Text("Intelligence artificielle et santé").font(.inter(.title2, .bold))
                    Text("Certaines fonctions d'assiette utilisent l'intelligence artificielle : estimation d'un plat depuis une photo ou un texte, analyse de votre journée ou d'un repas, et aide à l'import de recettes.")
                    Text("Pour cela, le contenu que vous soumettez — photo de plat, texte décrivant un repas, texte ou photo de recette à importer, et pour l'analyse le résumé de votre journée ou de votre semaine avec vos objectifs — est envoyé, via notre serveur relais hébergé chez Cloudflare, à l'un des prestataires d'intelligence artificielle suivants, selon celui qui répond : Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (modèles Llama de Meta) et, s'il est activé, Groq. Ils le traitent uniquement pour produire la réponse. Sur iPhone compatible, le texte peut aussi être traité sur l'appareil par le modèle d'Apple, sans envoi. Ce contenu n'est pas utilisé à des fins publicitaires et n'est pas vendu. Selon le service qui répond, il peut être conservé temporairement par ce prestataire conformément à ses propres conditions, et certains services gratuits peuvent utiliser les données pour améliorer leurs modèles. N'envoyez pas d'informations sensibles ou identifiantes dans ces contenus.")
                    Text("Vous pouvez refuser : les fonctions d'intelligence artificielle seront alors désactivées, le reste de l'app (journal, bases alimentaires, recettes, suivi) fonctionne normalement. Vous pourrez changer d'avis à tout moment dans Réglages → Intelligence artificielle.")
                    Divider()
                    Text(healthDisclaimer).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    Button { AIConsent.set(true); dismiss() } label: {
                        Text("J'accepte").frame(maxWidth: .infinity)
                    }.buttonStyle(.borderedProminent).tint(Palette.primary)
                    Button { AIConsent.set(false); dismiss() } label: {
                        Text("Je refuse, désactiver l'IA").frame(maxWidth: .infinity)
                    }.buttonStyle(.bordered)
                }.padding(20).readableWidth()
            }.background(Palette.cream)
        }.interactiveDismissDisabled()
    }
}

// MARK: - Textes légaux

struct LegalTextView: View {
    let title: String
    let body_: String
    var body: some View {
        ScrollView {
            Text(body_).font(.inter(.body)).frame(maxWidth: 680, alignment: .leading)
                .frame(maxWidth: .infinity, alignment: .center).padding(20)
        }.background(Palette.cream).navigationTitle(title).navigationBarTitleDisplayMode(.inline)
    }
}

enum LegalTexts {
    static let privacyFR = """
    Politique de confidentialité — assiette
    Dernière mise à jour : 16 décembre 2026

    1. Qui sommes-nous
    assiette est une application de suivi alimentaire éditée par Mickaël Civet (ci-après « nous »). Contact : contact.affranchi.app@gmail.com.

    2. Données stockées sur votre appareil
    Votre profil (prénom, date de naissance, sexe, taille, poids, niveau d'activité, objectif), votre journal alimentaire, vos recettes, vos favoris et vos réglages sont stockés localement sur votre iPhone. Nous n'avons pas accès à ces données : il n'y a pas de compte assiette et aucun serveur ne conserve votre journal.

    3. Apple Santé (HealthKit)
    Si vous activez la synchronisation, assiette lit dans Apple Santé votre poids et votre activité (pas, distance, calories brûlées, exercices), et y écrit votre eau, vos pesées, votre taille et les nutriments de vos repas (calories, macros, fibres, vitamines et minéraux connus). Supprimer ou modifier une entrée du journal supprime aussi les échantillons Santé écrits par assiette pour cette entrée ; une pesée remplacée le même jour ne crée pas de doublon. Ces données restent dans l'app Santé d'Apple, sous votre contrôle. Elles ne sont jamais utilisées à des fins publicitaires ou marketing, jamais vendues, et jamais transmises à des tiers. Vous pouvez révoquer l'accès à tout moment dans Réglages iOS → Santé → Accès aux données.

    4. Intelligence artificielle
    Si vous y consentez, le contenu que vous soumettez aux fonctions d'IA (photo de plat, texte décrivant un repas, recette à importer, résumé de votre journée pour analyse) est transmis, via notre serveur relais hébergé chez Cloudflare, à l'un des prestataires d'intelligence artificielle suivants, selon celui qui répond : Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (modèles Llama de Meta) et, s'il est activé, Groq. Ils agissent comme sous-traitants techniques et le traitent uniquement pour générer la réponse demandée. Sur iPhone compatible, le texte peut aussi être traité sur l'appareil par le modèle d'Apple, sans envoi ; selon le prestataire qui répond, le contenu peut être conservé temporairement conformément à ses conditions, et certains services gratuits peuvent utiliser les données pour améliorer leurs modèles. N'envoyez pas d'informations sensibles ou identifiantes dans ces contenus. Vous pouvez retirer votre consentement à tout moment dans Réglages → Intelligence artificielle ; les fonctions d'IA seront alors désactivées.

    5. Bases alimentaires en ligne
    La recherche de produits de marque et le scan de code-barres interrogent Open Food Facts : seuls le terme recherché ou le code-barres sont transmis, sans identifiant de compte. Les bases génériques sont embarquées dans l'app et fonctionnent hors ligne (attributions et licences dans Réglages → Bases alimentaires).

    6. Recettes du web
    Le navigateur intégré affiche des sites de recettes tiers, soumis à leurs propres politiques de confidentialité et cookies. Les recettes que vous importez sont conservées localement, pour votre usage personnel.

    7. Ce que nous ne faisons pas
    Pas de compte, pas de publicité, pas de traqueurs, pas de vente de données, pas de profilage. L'abonnement Premium est géré par Apple : nous ne recevons ni vos coordonnées bancaires ni votre identité d'acheteur.

    8. Vos droits (RGPD)
    Vos données étant locales, vous en gardez la maîtrise : effacez le journal dans Réglages, ou supprimez l'app pour tout effacer. Pour toute question ou demande relative à vos données, écrivez à contact.affranchi.app@gmail.com. Vous pouvez aussi saisir la CNIL.

    9. Enfants
    assiette est réservée aux personnes de 16 ans et plus ; elle ne s'adresse pas aux enfants de moins de 16 ans.

    10. Modifications
    Cette politique peut évoluer ; la version en vigueur est celle affichée dans l'app et sur notre page de politique de confidentialité.
    """

    static let termsFR = """
    Conditions d'utilisation — assiette
    Dernière mise à jour : 16 décembre 2026

    1. Objet
    assiette est une application de suivi alimentaire : journal de repas, bases d'aliments, recettes personnelles, estimation assistée par intelligence artificielle et analyse nutritionnelle indicative.

    2. Avertissement santé
    \(healthDisclaimer)

    3. Exactitude des données
    Les valeurs proviennent de bases publiques (CIQUAL/ANSES, USDA, BLS, Open Food Facts) et d'estimations. Elles sont fournies à titre indicatif, sans garantie d'exactitude. Vérifiez les étiquettes des produits pour les informations officielles, notamment en cas d'allergie ou d'intolérance.

    4. Intelligence artificielle
    Les fonctions d'IA nécessitent votre consentement et une connexion internet. Leurs réponses sont générées automatiquement et peuvent contenir des erreurs. Vous restez responsable des décisions prises sur leur base.

    5. Recettes et contenus tiers
    Les recettes importées depuis le web le sont à votre initiative, pour votre collection personnelle. Vous vous engagez à respecter les droits des auteurs et éditeurs ; ne redistribuez pas les contenus importés. Les marques citées dans les bases d'aliments appartiennent à leurs détenteurs respectifs ; leur mention est descriptive.

    6. Abonnement Premium
    assiette premium est un abonnement à renouvellement automatique : en France, 1,99 € par mois ou 19,99 € par an, prix TTC susceptibles de varier selon le pays et la devise (le prix affiché dans l'app au moment de l'achat fait foi). Le paiement est débité de votre compte Apple à la confirmation. L'abonnement se renouvelle automatiquement sauf désactivation au moins 24 heures avant la fin de la période, dans les réglages de votre compte Apple. La gestion et la résiliation se font dans Réglages iOS → [votre nom] → Abonnements. Des codes d'offre peuvent donner droit à Premium pour une durée déterminée, selon les conditions de chaque code. La restauration des achats est disponible dans l'app. Les conditions de vente d'Apple s'appliquent.

    7. Responsabilité
    L'app est fournie « en l'état ». Dans les limites permises par la loi, nous ne saurons être tenus responsables des dommages résultant de l'utilisation des estimations ou analyses fournies.

    8. Propriété intellectuelle
    © 2026 Mickaël Civet / affranchi — tous droits réservés. Aucune licence open source n'est accordée pour le code, les textes, les visuels et l'identité d'assiette et d'affranchi. Les bases et contenus tiers restent soumis à leurs licences respectives.

    9. Droit applicable
    Les présentes conditions sont soumises au droit français. Contact : contact.affranchi.app@gmail.com.
    """

    static let privacyEN = """
    Privacy Policy — assiette
    Last updated: 16 December 2026

    assiette is a food-tracking app published by Mickaël Civet. Contact: contact.affranchi.app@gmail.com.

    Your profile, food journal, recipes and settings are stored locally on your iPhone. There is no assiette account and no server holding your journal.

    If you enable Apple Health sync, assiette reads your weight and activity (steps, distance, active calories, workouts) from Apple Health, and writes your water, weigh-ins, height and meal nutrients (calories, macros, fibre, known vitamins and minerals). Deleting or editing a journal entry also deletes the Health samples assiette wrote for that entry; a weigh-in replaced the same day does not create a duplicate. Health data is never used for advertising or marketing, never sold, and never shared with third parties.

    With your consent, content you submit to AI features (meal photo or text, recipe to import, day summary for analysis) is sent through our relay server, hosted by Cloudflare, to one of the following artificial-intelligence providers, depending on which one responds: Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (Meta Llama models) and, if enabled, Groq. They process it solely to generate the requested answer. On a compatible iPhone, text may also be processed on device by Apple's model, without being sent anywhere. Depending on the provider that responds, content may be retained temporarily under its terms, and some free services may use data to improve their models. Do not submit sensitive or identifying information. You can withdraw consent anytime in Settings → Artificial intelligence.

    Branded-product search and barcode scanning query Open Food Facts with only the search term or barcode. Generic databases (CIQUAL, USDA, BLS) are embedded and work offline. The built-in browser displays third-party recipe sites under their own privacy policies.

    No account, no ads, no trackers, no data sale. Premium subscriptions are handled by Apple; we never receive your payment details.

    Your data stays on your device: delete the journal in Settings or delete the app to erase everything. For any privacy request, contact contact.affranchi.app@gmail.com.

    assiette is intended for people aged 16 and over; it is not intended for children under 16.
    """

    static let termsEN = """
    Terms of Use — assiette
    Last updated: 16 December 2026

    assiette is a food-tracking app: meal journal, food databases, personal recipes, AI-assisted estimation and indicative nutrition analysis.

    Nutrition values are estimates from public databases and, for some features, artificial intelligence. They may differ from actual values. assiette does not replace advice from a doctor, dietitian or other health professional. If you have a medical condition, are pregnant, have an eating disorder or any doubt, seek professional advice.

    Values come from public databases (CIQUAL/ANSES, USDA, BLS, Open Food Facts) and estimates, provided without warranty of accuracy. Check product labels for official information, especially for allergies.

    AI features require your consent and an internet connection; their answers are generated automatically and may contain errors.

    Recipes imported from the web are imported at your initiative for your personal collection; respect authors' rights and do not redistribute imported content. Trademarks mentioned in food databases belong to their owners; mentions are descriptive.

    assiette premium is an auto-renewing subscription: in France, €1.99 per month or €19.99 per year, taxes included; prices may vary by country and currency (the price shown in the app at purchase prevails). Payment is charged to your Apple account at confirmation. It renews automatically unless cancelled at least 24 hours before the end of the period in your Apple account settings. Manage or cancel in iOS Settings → [your name] → Subscriptions. Offer codes may grant Premium for a set period, under each code's terms. Restore purchases is available in the app. Apple's terms of sale apply.

    © 2026 Mickaël Civet / affranchi — all rights reserved. No open-source licence is granted for the code, texts, visuals or identity of assiette and affranchi. Third-party databases and content remain subject to their respective licences.

    The app is provided "as is"; to the extent permitted by law we are not liable for damages arising from use of the estimates or analyses provided. French law applies. Contact: contact.affranchi.app@gmail.com.
    """

    static var isFrench: Bool { Locale.preferredLanguages.first?.hasPrefix("fr") ?? true }
    static var privacy: String { isFrench ? privacyFR : privacyEN }
    static var terms: String { isFrench ? termsFR : termsEN }
}

// MARK: - Déblocage développeur temporaire (À RETIRER avant soumission)

/// Interrupteur de test décidé le 15/12/2026 : appui long sur le numéro
/// de version dans Réglages. Active Premium localement, sans achat.
/// ⚠️ Point de contrôle bloquant : retirer ce déblocage (et ses usages)
/// avant toute soumission App Store — voir preparation-app-store.md.
enum DevPremium {
    static let key = "devPremiumUnlocked"
    static var isOn: Bool { UserDefaults.standard.bool(forKey: key) }
    /// Premium effectif : achat Apple réel OU déblocage de test.
    static var effective: Bool {
        isOn || UserDefaults.standard.bool(forKey: "isPremiumCached")
    }
}

// MARK: - Abonnement Premium (StoreKit 2)

@MainActor
@Observable
final class PremiumStore {
    static let monthlyID = "app.assiette.premium.monthly"
    static let yearlyID = "app.assiette.premium.yearly"
    // Pas de produit à vie (décision 16/12/2026) : codes sur l'annuel.
    static let allIDs = [monthlyID, yearlyID]
    var products: [Product] = []
    var isPremium = false
    var loadFailed = false
    var loading = true
    var busy = false
    var message = ""

    private var updatesTask: Task<Void, Never>?

    /// Écoute les mises à jour de transactions (renouvellement,
    /// remboursement, achat sur un autre appareil, code d'offre) et
    /// rafraîchit le statut. Les transactions non vérifiées sont
    /// ignorées pour le statut et terminées pour ne pas boucler.
    func startListening() {
        guard updatesTask == nil else { return }
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                switch result {
                case .verified(let t):
                    await t.finish()
                case .unverified(let t, _):
                    await t.finish()
                }
                await self?.refreshStatus()
            }
        }
    }

    func load() async {
        startListening()
        loading = true; defer { loading = false }
        do {
            products = try await Product.products(for: Self.allIDs)
                .sorted { $0.price < $1.price }
            loadFailed = products.isEmpty
        } catch { loadFailed = true }
        await refreshStatus()
    }

    func refreshStatus() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result,
               Self.allIDs.contains(t.productID),
               t.revocationDate == nil { active = true }
        }
        UserDefaults.standard.set(active, forKey: "isPremiumCached")
        isPremium = active || DevPremium.isOn
    }

    func buy(_ product: Product) async {
        busy = true; defer { busy = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(let t): await t.finish()
                case .unverified(let t, _):
                    await t.finish()
                    message = String(localized: "Achat non vérifié par Apple, Premium n'a pas été activé.")
                }
                await refreshStatus()
                message = isPremium ? "Merci ! Premium est actif." : ""
            case .userCancelled: break
            case .pending: message = "Achat en attente de validation."
            @unknown default: break
            }
        } catch { message = "Achat impossible pour le moment." }
    }

    func restore() async {
        busy = true; defer { busy = false }
        try? await AppStore.sync()
        await refreshStatus()
        message = isPremium ? "Achats restaurés, Premium est actif." : "Aucun achat Premium actif trouvé sur ce compte Apple."
    }
}

struct PaywallView: View {
    @State private var store = PremiumStore()
    @State private var showCodeRedemption = false
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Image(systemName: "crown.fill").font(.inter(.largeTitle)).foregroundStyle(Palette.amber)
                Text("assiette premium").font(.inter(.title2, .bold))
                Text("Le journal, la recherche, le code-barres et le suivi restent gratuits, avec 10 recettes incluses. Premium débloque : l'intelligence artificielle (estimation d'un plat par photo ou texte, analyse de votre journée et de vos repas, import de recettes assisté, portions intelligentes), les recettes illimitées et le résumé hebdomadaire détaillé.")
                if store.isPremium {
                    Label(DevPremium.isOn ? "Premium actif (mode test)" : "Premium actif sur ce compte Apple", systemImage: "checkmark.seal.fill")
                        .foregroundStyle(Palette.primary).font(.inter(.headline))
                } else if store.products.isEmpty {
                    // Produits non chargés (App Store Connect pas encore
                    // actif ou hors ligne) : prix affichés, réessai possible.
                    planRow(title: String(localized: "Mensuel — 1 mois"), price: String(localized: "En France : 1,99 € / mois"))
                    planRow(title: String(localized: "Annuel — 1 an"), price: String(localized: "En France : 19,99 € / an"))
                    if store.loading {
                        ProgressView("Chargement des offres…")
                    } else {
                        Text("Offres momentanément indisponibles.").font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        Button { Task { await store.load() } } label: {
                            Text("Réessayer").frame(maxWidth: .infinity)
                        }.buttonStyle(.bordered)
                    }
                } else {
                    ForEach(store.products, id: \.id) { p in
                        Button { Task { await store.buy(p) } } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(p.displayName).font(.inter(.headline))
                                    Text(p.description).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(p.displayPrice).font(.inter(.headline))
                                    Text(durationLabel(p)).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                                }
                            }.padding().frame(maxWidth: .infinity)
                                .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                        }.buttonStyle(.plain).disabled(store.busy)
                    }
                }
                Button { Task { await store.restore() } } label: {
                    Text("Restaurer mes achats").frame(maxWidth: .infinity)
                }.buttonStyle(.bordered).disabled(store.busy)
                // Codes d'offre Apple (1 mois, 3 mois…) créés dans
                // App Store Connect ; feuille de saisie système, iOS 16+.
                Button { showCodeRedemption = true } label: {
                    Text("Utiliser un code").frame(maxWidth: .infinity)
                }.buttonStyle(.bordered)
                if !store.message.isEmpty { Text(store.message).font(.inter(.footnote)) }
                Text("Abonnement à renouvellement automatique, au prix et pour la durée affichés ci-dessus (en France : 1,99 € pour 1 mois ou 19,99 € pour 1 an). Le paiement est débité de votre compte Apple à la confirmation. Renouvellement automatique sauf désactivation au moins 24 heures avant la fin de la période, dans Réglages iOS → [votre nom] → Abonnements.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                Link("Politique de confidentialité",
                     destination: URL(string: "https://affranchi.pages.dev/confidentialite.html")!)
                Link("Conditions d'utilisation",
                     destination: URL(string: "https://affranchi.pages.dev/conditions.html")!)
                NavigationLink("Lire la politique dans l'app") {
                    LegalTextView(title: "Confidentialité", body_: LegalTexts.privacy)
                }
                NavigationLink("Lire les conditions dans l'app") {
                    LegalTextView(title: "Conditions", body_: LegalTexts.terms)
                }
            }.padding(20).readableWidth()
        }.background(Palette.cream)
            .navigationTitle("Premium").navigationBarTitleDisplayMode(.inline)
            .task { await store.load() }
            .offerCodeRedemption(isPresented: $showCodeRedemption) { _ in
                Task { await store.refreshStatus() }
            }
    }

    /// Durée de l'abonnement chargé depuis Apple, affichée avec le prix.
    func durationLabel(_ p: Product) -> String {
        guard let period = p.subscription?.subscriptionPeriod else { return "" }
        let n = period.value
        switch period.unit {
        case .day: return String(localized: "pour \(n) jour")
        case .week: return String(localized: "pour \(n) semaine")
        case .month: return String(localized: "pour \(n) mois")
        case .year: return String(localized: "pour \(n) an")
        @unknown default: return ""
        }
    }

    func planRow(title: String, price: String) -> some View {
        HStack { Text(title).font(.inter(.headline)); Spacer(); Text(price).font(.inter(.headline)) }
            .padding().frame(maxWidth: .infinity)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
    }
}

/// Carte Premium discrète sur l'accueil : fermable, ne revient pas avant 7 jours.
struct PremiumCard: View {
    @AppStorage("premiumCardDismissedUntil") private var dismissedUntil = 0.0
    @AppStorage("isPremiumCached") private var isPremium = false
    @AppStorage(DevPremium.key) private var devPremium = false
    var body: some View {
        if !isPremium && !devPremium && Date().timeIntervalSince1970 > dismissedUntil {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "crown.fill").foregroundStyle(Palette.amber)
                VStack(alignment: .leading, spacing: 4) {
                    Text("assiette premium").font(.inter(.headline))
                    Text("Estimation IA par photo ou texte, analyse de vos journées, recettes illimitées : en France 1,99 €/mois ou 19,99 €/an.")
                        .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    NavigationLink("Découvrir Premium") { PaywallView() }
                        .font(.inter(.footnote, .semibold))
                }
                Spacer()
                Button {
                    dismissedUntil = Date().addingTimeInterval(7 * 24 * 3600).timeIntervalSince1970
                } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted)
                        .frame(minWidth: 44, minHeight: 44) }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Masquer la carte Premium")
            }
            .padding(16)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 20))
        }
    }
}







