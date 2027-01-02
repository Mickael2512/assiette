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
    let title: LocalizedStringKey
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
    Dernière mise à jour : 19 décembre 2026

    1. Qui sommes-nous
    assiette est une application de suivi alimentaire éditée par affranchi, micro-entreprise de Mickaël Civet (ci-après « nous »). Contact : contact.affranchi.app@gmail.com.

    2. Données stockées sur votre appareil
    Votre profil (prénom, date de naissance, sexe, taille, poids, niveau d'activité, objectif), votre journal alimentaire, vos recettes, vos favoris et vos réglages sont stockés localement sur votre iPhone. Nous n'avons pas accès à ces données : il n'y a pas de compte assiette et aucun serveur ne conserve votre journal.

    3. Apple Santé (HealthKit)
    Si vous activez la synchronisation, assiette lit dans Apple Santé votre poids et votre activité (pas, distance, calories brûlées, exercices), et y écrit votre eau, vos pesées, votre taille et les nutriments de vos repas (calories, macros, fibres, vitamines et minéraux connus). Supprimer ou modifier une entrée du journal supprime aussi les échantillons Santé écrits par assiette pour cette entrée ; une pesée remplacée le même jour ne crée pas de doublon. Ces données restent dans l'app Santé d'Apple, sous votre contrôle. Elles ne sont jamais utilisées à des fins publicitaires ou marketing, jamais vendues, et jamais transmises à des tiers. Vous pouvez révoquer l'accès à tout moment dans Réglages iOS → Santé → Accès aux données.

    4. Intelligence artificielle
    Si vous y consentez, le contenu que vous soumettez aux fonctions d'IA (photo de plat, texte décrivant un repas, recette à importer, résumé de votre journée pour analyse) est transmis, via notre serveur relais hébergé chez Cloudflare, à l'un des prestataires d'intelligence artificielle suivants, selon celui qui répond : Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (modèles Llama de Meta) et, s'il est activé, Groq. Ils agissent comme sous-traitants techniques et le traitent uniquement pour générer la réponse demandée. Sur iPhone compatible, le texte peut aussi être traité sur l'appareil par le modèle d'Apple, sans envoi ; selon le prestataire qui répond, le contenu peut être conservé temporairement conformément à ses conditions, et certains services gratuits peuvent utiliser les données pour améliorer leurs modèles. N'envoyez pas d'informations sensibles ou identifiantes dans ces contenus. Vous pouvez retirer votre consentement à tout moment dans Réglages → Intelligence artificielle ; les fonctions d'IA seront alors désactivées.

    5. Bases alimentaires en ligne
    La recherche de produits de marque et le scan de code-barres interrogent Open Food Facts : seuls le terme recherché ou le code-barres sont transmis, sans identifiant de compte. Les bases génériques sont embarquées dans l'app et fonctionnent hors ligne (attributions et licences dans Réglages → Bases alimentaires).

    Corrections et nouveaux aliments : si vous corrigez les valeurs d'un produit ou créez un aliment personnalisé, il s'applique ou reste enregistré sur votre appareil. Vous pouvez en plus choisir, dans le formulaire concerné, de l'envoyer de façon anonyme pour vérification. Pour une correction, seuls le code-barres éventuel, le nom et la marque du produit, ses anciennes et nouvelles valeurs nutritionnelles, la portion éventuelle, votre langue et votre pays, et la version de l'app sont transmis. Pour un nouvel aliment, seuls son nom, sa marque éventuelle, sa catégorie, ses valeurs nutritionnelles, sa portion éventuelle, votre langue et votre pays, et la version de l'app sont transmis. Ces envois passent par notre serveur relais hébergé chez Cloudflare. Aucun compte, aucun identifiant d'appareil et aucune donnée de votre journal ne sont envoyés. Sans votre activation explicite dans le formulaire, rien n'est transmis. Chaque envoi est relu avant toute intégration éventuelle ; rien n'est publié automatiquement.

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
    © 2026 affranchi / Mickaël Civet — tous droits réservés. Aucune licence open source n'est accordée pour le code, les textes, les visuels et l'identité d'assiette et d'affranchi. Les bases et contenus tiers restent soumis à leurs licences respectives.

    9. Droit applicable
    Les présentes conditions sont soumises au droit français. Contact : contact.affranchi.app@gmail.com.
    """

    static let privacyEN = """
    Privacy Policy — assiette
    Last updated: December 19, 2026

    1. About Us
    assiette is a food tracking app published by affranchi, the sole proprietorship (micro-entreprise) of Mickaël Civet (hereinafter “we”). Contact: contact.affranchi.app@gmail.com.

    2. Data Stored on Your Device
    Your profile (first name, date of birth, gender, height, weight, activity level, goal), your food log, your recipes, your favorites, and your settings are stored locally on your iPhone. We do not have access to this data: there is no assiette account, and no server stores your food log.

    3. Apple Health (HealthKit)
    If you enable synchronization, assiette reads your weight and activity data (steps, distance, calories burned, exercises) from Apple Health, and writes your water intake, weigh-ins, height, and meal nutrients (calories, macros, fiber, known vitamins, and minerals) to it. Deleting or editing a log entry also deletes the Health entries written by assiette for that entry; a weight measurement replaced on the same day does not create a duplicate. This data remains in the Apple Health app, under your control. It is never used for advertising or marketing purposes, never sold, and never shared with third parties. You can revoke access at any time in iOS Settings → Health → Data Access.

    4. Artificial Intelligence
    If you consent, the content you submit to the AI features (photo of a dish, text describing a meal, recipe to import, summary of your day for analysis) is transmitted, via our relay server hosted by Cloudflare, to one of the following artificial intelligence providers, depending on which one responds: Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (Meta’s Llama models), and, if enabled, Groq. They act as technical processors and process the data solely to generate the requested response. On compatible iPhones, text may also be processed on the device using Apple’s model, without being sent anywhere; depending on which provider responds, the content may be temporarily stored in accordance with its terms of service, and some free services may use the data to improve their models. Do not include sensitive or personally identifiable information in this content. You can withdraw your consent at any time in Settings → Artificial Intelligence; AI features will then be disabled.

    5. Online Food Databases
    Searching for brand-name products and scanning barcodes query Open Food Facts: only the search term or the barcode is transmitted, without any account ID. Generic databases are built into the app and work offline (attributions and licenses in Settings → Food Databases).

    Corrections and New Foods: If you correct a product’s values or create a custom food, the changes are applied or saved on your device. You can also choose, in the relevant form, to submit them anonymously for verification. For a correction, only the barcode (if applicable), the product’s name and brand, its old and new nutritional values, the serving size (if applicable), your language and country, and the app version are transmitted. For a new food item, only its name, brand (if applicable), category, nutritional values, serving size (if applicable), your language and country, and the app version are transmitted. These submissions pass through our relay server hosted by Cloudflare. No account information, device identifiers, or log data are sent. Unless you explicitly enable it in the form, nothing is transmitted. Each submission is reviewed before any potential integration; nothing is published automatically.

    6. Recipes from the Web
    The built-in browser displays third-party recipe sites, which are subject to their own privacy and cookie policies. The recipes you import are stored locally for your personal use.

    7. What We Don’t Do
    No accounts, no ads, no trackers, no data sales, no profiling. The Premium subscription is managed by Apple: we do not receive your banking information or your buyer identity.

    8. Your Rights (GDPR)
    Since your data is stored locally, you retain control over it: clear the history in Settings, or delete the app to erase everything. For any questions or requests regarding your data, email contact.affranchi.app@gmail.com. You may also file a complaint with the CNIL.

    9. Children
    assiette is intended for people 16 years of age and older; it is not intended for children under 16.

    10. Changes
    This policy is subject to change; the current version is the one displayed in the app and on our privacy policy page.
    """

    static let termsEN = """
    Terms of Use — assiette
    Last updated: December 16, 2026

    1. Purpose
    assiette is a food tracking app that includes a meal log, food database, personal recipes, AI-powered estimates, and indicative nutritional analysis.

    2. Health Disclaimer
    The nutritional values displayed are estimates derived from public databases and, for certain features, from artificial intelligence. They may differ from actual values. assiette is not a substitute for the advice of a doctor, dietitian, or other healthcare professional. If you have a medical condition, are pregnant, have an eating disorder, or have any doubts, seek advice from a professional.

    3. Data Accuracy
    The values are sourced from public databases (CIQUAL/ANSES, USDA, BLS, Open Food Facts) and estimates. They are provided for informational purposes only, with no guarantee of accuracy. Check product labels for official information, especially if you have allergies or intolerances.

    4. Artificial Intelligence
    AI features require your consent and an internet connection. Their responses are generated automatically and may contain errors. You remain responsible for any decisions made based on them.

    5. Recipes and Third-Party Content
    Recipes imported from the web are done so at your initiative, for your personal collection. You agree to respect the rights of authors and publishers; do not redistribute imported content. The trademarks mentioned in the food databases belong to their respective owners; their mention is descriptive.

    6. Premium Subscription
    “assiette premium” is an automatically renewing subscription: in France, €1.99 per month or €19.99 per year, prices including tax, which may vary by country and currency (the price displayed in the app at the time of purchase is final). Payment is charged to your Apple account upon confirmation. The subscription renews automatically unless you disable it at least 24 hours before the end of the period in your Apple account settings. You can manage and cancel your subscription in iOS Settings → [your name] → Subscriptions. Promotional codes may grant access to Premium for a limited time, subject to the terms of each code. Purchase recovery is available within the app. Apple’s Terms and Conditions of Sale apply.

    7. Liability
    The app is provided “as is.” To the extent permitted by law, we shall not be liable for any damages resulting from the use of the estimates or analyses provided.

    8. Intellectual Property
    © 2026 affranchi / Mickaël Civet — all rights reserved. No open-source license is granted for the code, text, visuals, or the brand identities of assiette and affranchi. Third-party databases and content remain subject to their respective licenses.

    9. Governing Law
    These terms and conditions are governed by French law. Contact: contact.affranchi.app@gmail.com.
    """

    static let privacyES = """
    Política de privacidad — assiette
    Última actualización: 19 de diciembre de 2026

    1. Quiénes somos
    assiette es una aplicación de seguimiento alimentario publicada por affranchi, microempresa de Mickaël Civet (en adelante, «nosotros»). Contacto: contact.affranchi.app@gmail.com.

    2. Datos almacenados en tu dispositivo
    Tu perfil (nombre, fecha de nacimiento, sexo, altura, peso, nivel de actividad, objetivo), tu diario de alimentación, tus recetas, tus favoritos y tus ajustes se almacenan localmente en tu iPhone. No tenemos acceso a estos datos: no existe una cuenta de «assiette» y ningún servidor almacena tu diario.

    3. Apple Salud (HealthKit)
    Si activas la sincronización, assiette lee en Apple Salud tu peso y tu actividad (pasos, distancia, calorías quemadas, ejercicios), y registra allí tu consumo de agua, tus pesajes, tu altura y los nutrientes de tus comidas (calorías, macronutrientes, fibra, vitaminas y minerales conocidos). Si eliminas o modificas una entrada del diario, también se eliminan los registros de Salud que assiette haya introducido para esa entrada; una pesada sustituida el mismo día no crea un duplicado. Estos datos permanecen en la app Salud de Apple, bajo tu control. Nunca se utilizan con fines publicitarios o de marketing, nunca se venden y nunca se transmiten a terceros. Puedes revocar el acceso en cualquier momento en Ajustes de iOS → Salud → Acceso a los datos.

    4. Inteligencia artificial
    Si das tu consentimiento, el contenido que envías a las funciones de IA (foto de un plato, texto que describe una comida, receta para importar, resumen de tu día para su análisis) se transmite, a través de nuestro servidor de retransmisión alojado en Cloudflare, a uno de los siguientes proveedores de inteligencia artificial, según cuál responda: Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (modelos Llama de Meta) y, si está activado, Groq. Estos actúan como encargados del tratamiento técnico y procesan los datos únicamente para generar la respuesta solicitada. En un iPhone compatible, el texto también puede ser procesado en el propio dispositivo mediante el modelo de Apple, sin necesidad de enviarlo; dependiendo del proveedor que responda, el contenido puede almacenarse temporalmente de acuerdo con sus condiciones, y algunos servicios gratuitos pueden utilizar los datos para mejorar sus modelos. No envíes información sensible o identificativa en estos contenidos. Puedes retirar tu consentimiento en cualquier momento en Ajustes → Inteligencia artificial; las funciones de IA se desactivarán entonces.

    5. Bases de datos alimentarias en línea
    La búsqueda de productos de marca y el escaneo de códigos de barras consultan Open Food Facts: solo se transmiten el término buscado o el código de barras, sin ningún identificador de cuenta. Las bases de datos genéricas están integradas en la aplicación y funcionan sin conexión (atribuciones y licencias en Ajustes → Bases de datos alimentarias).

    Correcciones y nuevos alimentos: si corriges los valores de un producto o creas un alimento personalizado, los cambios se aplican o quedan guardados en tu dispositivo. Además, puedes elegir, en el formulario correspondiente, enviarlos de forma anónima para su verificación. En el caso de una corrección, solo se transmiten el código de barras (si lo hay), el nombre y la marca del producto, sus valores nutricionales antiguos y nuevos, la ración (si la hay), tu idioma y tu país, y la versión de la aplicación. En el caso de un nuevo alimento, solo se transmiten su nombre, su marca (si la hay), su categoría, sus valores nutricionales, su ración (si la hay), tu idioma y tu país, y la versión de la aplicación. Estos envíos pasan por nuestro servidor de retransmisión alojado en Cloudflare. No se envía ninguna cuenta, ningún identificador de dispositivo ni ningún dato de tu historial. Sin tu activación explícita en el formulario, no se transmite nada. Cada envío se revisa antes de su posible integración; nada se publica automáticamente.

    6. Recetas de la web
    El navegador integrado muestra sitios web de recetas de terceros, sujetos a sus propias políticas de privacidad y de cookies. Las recetas que importes se guardan localmente, para tu uso personal.

    7. Lo que no hacemos
    Sin cuenta, sin publicidad, sin rastreadores, sin venta de datos, sin elaboración de perfiles. La suscripción Premium la gestiona Apple: no recibimos ni tus datos bancarios ni tu identidad como comprador.

    8. Tus derechos (RGPD)
    Dado que tus datos se almacenan localmente, tú mantienes el control sobre ellos: borra el historial en Ajustes o elimina la aplicación para borrarlo todo. Para cualquier pregunta o solicitud relacionada con tus datos, escribe a contact.affranchi.app@gmail.com. También puedes recurrir a la CNIL.

    9. Menores
    «assiette» está reservada a personas mayores de 16 años; no está dirigida a menores de 16 años.

    10. Modificaciones
    Esta política puede sufrir cambios; la versión vigente es la que aparece en la aplicación y en nuestra página de política de privacidad.
    """

    static let termsES = """
    Condiciones de uso — assiette
    Última actualización: 16 de diciembre de 2026

    1. Objeto
    assiette es una aplicación para el seguimiento de la alimentación: diario de comidas, base de datos de alimentos, recetas personales, estimación asistida por inteligencia artificial y análisis nutricional orientativo.

    2. Advertencia sanitaria
    Los valores nutricionales que se muestran son estimaciones procedentes de bases de datos públicas y, en el caso de algunas funciones, de la inteligencia artificial. Pueden diferir de los valores reales. «assiette» no sustituye el consejo de un médico, un dietista u otro profesional sanitario. En caso de enfermedad, embarazo, trastorno alimentario o duda, consulte a un profesional.

    3. Exactitud de los datos
    Los valores proceden de bases de datos públicas (CIQUAL/ANSES, USDA, BLS, Open Food Facts) y de estimaciones. Se facilitan a título indicativo, sin garantía de exactitud. Comprueba las etiquetas de los productos para obtener la información oficial, especialmente en caso de alergia o intolerancia.

    4. Inteligencia artificial
    Las funciones de IA requieren tu consentimiento y una conexión a Internet. Sus respuestas se generan automáticamente y pueden contener errores. Tú sigues siendo responsable de las decisiones tomadas basándote en ellas.

    5. Recetas y contenidos de terceros
    Las recetas importadas de la web se hacen por iniciativa propia, para tu colección personal. Te comprometes a respetar los derechos de los autores y editores; no redistribuyas los contenidos importados. Las marcas citadas en las bases de datos de alimentos pertenecen a sus respectivos titulares; su mención es meramente descriptiva.

    6. Suscripción Premium
    «assiette premium» es una suscripción de renovación automática: en Francia, 1,99 € al mes o 19,99 € al año, precios con IVA incluido que pueden variar según el país y la moneda (prevalece el precio que aparece en la aplicación en el momento de la compra). El pago se cargará en tu cuenta de Apple tras la confirmación. La suscripción se renueva automáticamente, salvo que se desactive al menos 24 horas antes de que finalice el periodo, en los ajustes de tu cuenta de Apple. La gestión y la cancelación se realizan en Ajustes de iOS → [tu nombre] → Suscripciones. Los códigos promocionales pueden dar derecho a la suscripción Premium durante un periodo determinado, según las condiciones de cada código. La recuperación de compras está disponible en la aplicación. Se aplican las condiciones de venta de Apple.

    7. Responsabilidad
    La aplicación se proporciona «tal cual». En la medida en que lo permita la ley, no nos hacemos responsables de los daños derivados del uso de las estimaciones o análisis proporcionados.

    8. Propiedad intelectual
    © 2026 affranchi / Mickaël Civet — todos los derechos reservados. No se concede ninguna licencia de código abierto para el código, los textos, los elementos visuales ni la identidad de «assiette» y «affranchi». Las bases de datos y los contenidos de terceros siguen estando sujetos a sus respectivas licencias.

    9. Legislación aplicable
    Las presentes condiciones se rigen por la legislación francesa. Contacto: contact.affranchi.app@gmail.com.
    """

    static let privacyIT = """
    Informativa sulla privacy — assiette
    Ultimo aggiornamento: 19 dicembre 2026

    1. Chi siamo
    assiette è un’applicazione per il monitoraggio alimentare pubblicata da affranchi, microimpresa di Mickaël Civet (di seguito “noi”). Contatto: contact.affranchi.app@gmail.com.

    2. Dati memorizzati sul tuo dispositivo
    Il tuo profilo (nome, data di nascita, sesso, altezza, peso, livello di attività, obiettivo), il tuo diario alimentare, le tue ricette, i tuoi preferiti e le tue impostazioni sono memorizzati localmente sul tuo iPhone. Non abbiamo accesso a questi dati: non esiste un account assiette e nessun server conserva il tuo diario.

    3. Apple Salute (HealthKit)
    Se attivi la sincronizzazione, assiette legge da Apple Salute il tuo peso e la tua attività (passi, distanza, calorie bruciate, esercizi) e vi registra il tuo consumo di acqua, le tue pesate, la tua altezza e i nutrienti dei tuoi pasti (calorie, macronutrienti, fibre, vitamine e minerali noti). L'eliminazione o la modifica di una voce del diario comporta anche la cancellazione dei dati registrati da assiette in Apple Salute relativi a quella voce; una pesata sostituita nello stesso giorno non crea un duplicato. Questi dati rimangono nell’app Salute di Apple, sotto il tuo controllo. Non vengono mai utilizzati a fini pubblicitari o di marketing, non vengono mai venduti e non vengono mai trasmessi a terzi. Puoi revocare l’accesso in qualsiasi momento in Impostazioni iOS → Salute → Accesso ai dati.

    4. Intelligenza artificiale
    Se acconsentite, i contenuti che inviate alle funzioni di IA (foto di un piatto, testo che descrive un pasto, ricetta da importare, riepilogo della vostra giornata per l’analisi) vengono trasmessi, tramite il nostro server di inoltro ospitato su Cloudflare, a uno dei seguenti fornitori di intelligenza artificiale, a seconda di quale risponda: Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (modelli Llama di Meta) e, se attivato, Groq. Questi agiscono in qualità di responsabili del trattamento tecnici e trattano i dati esclusivamente per generare la risposta richiesta. Su iPhone compatibili, il testo può anche essere elaborato sul dispositivo stesso dal modello di Apple, senza essere inviato; a seconda del fornitore che risponde, il contenuto può essere conservato temporaneamente in conformità con i suoi termini e condizioni, e alcuni servizi gratuiti possono utilizzare i dati per migliorare i propri modelli. Non inviate informazioni sensibili o identificative in questi contenuti. Potete revocare il vostro consenso in qualsiasi momento in Impostazioni → Intelligenza artificiale; le funzioni di IA verranno quindi disattivate.

    5. Banche dati alimentari online
    La ricerca di prodotti di marca e la scansione dei codici a barre interrogano Open Food Facts: vengono trasmessi solo il termine cercato o il codice a barre, senza alcun identificativo dell’account. Le banche dati generiche sono integrate nell’app e funzionano offline (attribuzioni e licenze in Impostazioni → Banche dati alimentari).

    Correzioni e nuovi alimenti: se correggi i valori di un prodotto o crei un alimento personalizzato, la modifica viene applicata o rimane salvata sul tuo dispositivo. Inoltre, nel modulo corrispondente, puoi scegliere di inviarla in forma anonima per la verifica. In caso di correzione, vengono trasmessi solo l’eventuale codice a barre, il nome e la marca del prodotto, i suoi valori nutrizionali precedenti e attuali, l’eventuale porzione, la lingua e il paese dell’utente, nonché la versione dell’app. In caso di nuovo alimento, vengono trasmessi solo il nome, l’eventuale marca, la categoria, i valori nutrizionali, l’eventuale porzione, la lingua e il paese dell’utente, nonché la versione dell’app. Questi invii passano attraverso il nostro server di relay ospitato su Cloudflare. Non vengono inviati né account, né identificativi del dispositivo, né dati del tuo registro. Senza la tua esplicita attivazione nel modulo, non viene trasmesso nulla. Ogni invio viene rivisto prima di un’eventuale integrazione; nulla viene pubblicato automaticamente.

    6. Ricette dal web
    Il browser integrato mostra siti di ricette di terze parti, soggetti alle rispettive politiche sulla privacy e sui cookie. Le ricette che importi vengono conservate localmente, per tuo uso personale.

    7. Cosa non facciamo
    Nessun account, nessuna pubblicità, nessun tracker, nessuna vendita di dati, nessuna profilazione. L’abbonamento Premium è gestito da Apple: non riceviamo né i tuoi dati bancari né la tua identità di acquirente.

    8. I tuoi diritti (GDPR)
    Poiché i tuoi dati sono memorizzati localmente, ne mantieni il controllo: cancella la cronologia in Impostazioni oppure elimina l’app per cancellare tutto. Per qualsiasi domanda o richiesta relativa ai tuoi dati, scrivi a contact.affranchi.app@gmail.com. Puoi anche rivolgerti alla CNIL.

    9. Minori
    assiette è riservata alle persone di età pari o superiore a 16 anni; non è destinata ai minori di 16 anni.

    10. Modifiche
    La presente informativa può subire modifiche; la versione in vigore è quella pubblicata nell’app e sulla nostra pagina dedicata all’informativa sulla privacy.
    """

    static let termsIT = """
    Condizioni d'uso — assiette
    Ultimo aggiornamento: 16 dicembre 2026

    1. Oggetto
    assiette è un'applicazione per il monitoraggio alimentare: diario dei pasti, database degli alimenti, ricette personali, stima assistita dall'intelligenza artificiale e analisi nutrizionale indicativa.

    2. Avviso sanitario
    I valori nutrizionali visualizzati sono stime ricavate da banche dati pubbliche e, per alcune funzioni, dall’intelligenza artificiale. Possono differire dai valori reali. assiette non sostituisce il parere di un medico, di un dietista o di un altro professionista sanitario. In caso di patologie, gravidanza, disturbi alimentari o dubbi, si raccomanda di consultare un professionista.

    3. Accuratezza dei dati
    I valori provengono da banche dati pubbliche (CIQUAL/ANSES, USDA, BLS, Open Food Facts) e da stime. Sono forniti a titolo indicativo, senza alcuna garanzia di accuratezza. Verificate le etichette dei prodotti per le informazioni ufficiali, in particolare in caso di allergie o intolleranze.

    4. Intelligenza artificiale
    Le funzioni di IA richiedono il vostro consenso e una connessione a Internet. Le loro risposte sono generate automaticamente e possono contenere errori. Siete responsabili delle decisioni prese sulla base di tali risposte.

    5. Ricette e contenuti di terze parti
    Le ricette importate dal web lo sono su vostra iniziativa, per la vostra raccolta personale. Vi impegnate a rispettare i diritti d’autore e degli editori; non ridistribuite i contenuti importati. I marchi citati nei database alimentari appartengono ai rispettivi titolari; la loro menzione è di natura descrittiva.

    6. Abbonamento Premium
    «assiette premium» è un abbonamento a rinnovo automatico: in Francia, 1,99 € al mese o 19,99 € all’anno, prezzi IVA inclusa soggetti a variazioni a seconda del Paese e della valuta (fa fede il prezzo visualizzato nell’app al momento dell’acquisto). Il pagamento viene addebitato sul tuo account Apple al momento della conferma. L’abbonamento si rinnova automaticamente, salvo disattivazione almeno 24 ore prima della scadenza del periodo, nelle impostazioni del tuo account Apple. La gestione e la disdetta avvengono in Impostazioni iOS → [il tuo nome] → Abbonamenti. I codici promozionali possono dare diritto all’abbonamento Premium per un periodo determinato, in base alle condizioni di ciascun codice. Il ripristino degli acquisti è disponibile nell’app. Si applicano le condizioni di vendita di Apple.

    7. Responsabilità
    L’app viene fornita «così com’è». Nei limiti consentiti dalla legge, non potremo essere ritenuti responsabili per eventuali danni derivanti dall’utilizzo delle stime o delle analisi fornite.

    8. Proprietà intellettuale
    © 2026 affranchi / Mickaël Civet — tutti i diritti riservati. Non viene concessa alcuna licenza open source per il codice, i testi, le immagini e l’identità visiva di assiette e affranchi. Le basi di dati e i contenuti di terze parti rimangono soggetti alle rispettive licenze.

    9. Diritto applicabile
    Le presenti condizioni sono soggette al diritto francese. Contatto: contact.affranchi.app@gmail.com.
    """

    static let privacyDE = """
    Datenschutzerklärung – assiette
    Letzte Aktualisierung: 19. Dezember 2026

    1. Über uns
    assiette ist eine App zur Ernährungsüberwachung, die von affranchi, dem Kleinstunternehmen (micro-entreprise) von Mickaël Civet (im Folgenden „wir“), herausgegeben wird. Kontakt: contact.affranchi.app@gmail.com.

    2. Auf Ihrem Gerät gespeicherte Daten
    Ihr Profil (Vorname, Geburtsdatum, Geschlecht, Größe, Gewicht, Aktivitätsniveau, Ziel), Ihr Ernährungstagebuch, Ihre Rezepte, Ihre Favoriten und Ihre Einstellungen werden lokal auf Ihrem iPhone gespeichert. Wir haben keinen Zugriff auf diese Daten: Es gibt kein „assiette“-Konto und kein Server speichert Ihr Ernährungstagebuch.

    3. Apple Health (HealthKit)
    Wenn Sie die Synchronisierung aktivieren, liest „assiette“ Ihr Gewicht und Ihre Aktivität (Schritte, Distanz, Kalorienverbrauch, Übungen) aus Apple Health aus und schreibt dort Ihre Wasseraufnahme, Ihre Gewichtsmessungen, Ihre Körpergröße sowie die Nährwerte Ihrer Mahlzeiten (Kalorien, Makronährstoffe, Ballaststoffe, bekannte Vitamine und Mineralstoffe) ein. Das Löschen oder Bearbeiten eines Eintrags im Tagebuch löscht auch die von „assiette“ für diesen Eintrag in Apple Health geschriebenen Daten; eine am selben Tag ersetzte Gewichtsmessung erzeugt keinen Duplikat-Eintrag. Diese Daten verbleiben in der Apple Health-App und unterliegen Ihrer Kontrolle. Sie werden niemals für Werbe- oder Marketingzwecke verwendet, niemals verkauft und niemals an Dritte weitergegeben. Sie können den Zugriff jederzeit unter „iOS-Einstellungen“ → „Health“ → „Datenzugriff“ widerrufen.

    4. Künstliche Intelligenz
    Wenn Sie dem zustimmen, werden die Inhalte, die Sie an die KI-Funktionen übermitteln (Foto eines Gerichts, Text zur Beschreibung einer Mahlzeit, zu importierendes Rezept, Zusammenfassung Ihres Tages zur Analyse), über unseren bei Cloudflare gehosteten Relay-Server an einen der folgenden KI-Anbieter weitergeleitet, je nachdem, welcher darauf reagiert: Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (Llama-Modelle von Meta) und, sofern aktiviert, Groq. Diese agieren als technische Auftragsverarbeiter und verarbeiten die Daten ausschließlich zur Generierung der angeforderten Antwort. Auf kompatiblen iPhones kann der Text auch direkt auf dem Gerät durch das Apple-Modell verarbeitet werden, ohne dass er gesendet wird; je nach dem antwortenden Anbieter kann der Inhalt gemäß dessen Nutzungsbedingungen vorübergehend gespeichert werden, und bestimmte kostenlose Dienste können die Daten zur Verbesserung ihrer Modelle verwenden. Senden Sie keine sensiblen oder identifizierenden Informationen in diesen Inhalten. Sie können Ihre Einwilligung jederzeit unter „Einstellungen“ → „Künstliche Intelligenz“ widerrufen; die KI-Funktionen werden dann deaktiviert.

    5. Online-Lebensmitteldatenbanken
    Bei der Suche nach Markenprodukten und beim Scannen von Barcodes wird Open Food Facts abgefragt: Es werden lediglich der Suchbegriff oder der Barcode übermittelt, ohne dass eine Konto-ID weitergegeben wird. Die allgemeinen Datenbanken sind in der App integriert und funktionieren offline (Quellenangaben und Lizenzen unter „Einstellungen“ → „Lebensmitteldatenbanken“).

    Korrekturen und neue Lebensmittel: Wenn Sie die Werte eines Produkts korrigieren oder ein benutzerdefiniertes Lebensmittel anlegen, wird dies auf Ihrem Gerät übernommen bzw. gespeichert. Außerdem können Sie im entsprechenden Formular auswählen, ob Sie die Daten anonym zur Überprüfung einsenden möchten. Bei einer Korrektur werden lediglich der eventuelle Barcode, der Name und die Marke des Produkts, seine alten und neuen Nährwerte, die eventuelle Portionsgröße, Ihre Sprache und Ihr Land sowie die App-Version übermittelt. Bei einem neuen Lebensmittel werden lediglich dessen Name, die eventuelle Marke, die Kategorie, die Nährwerte, die eventuelle Portionsgröße, Ihre Sprache und Ihr Land sowie die App-Version übermittelt. Diese Übermittlungen laufen über unseren bei Cloudflare gehosteten Relay-Server. Es werden weder Konten noch Gerätekennungen noch Daten aus Ihrem Protokoll gesendet. Ohne Ihre ausdrückliche Aktivierung im Formular wird nichts übermittelt. Jede Übermittlung wird vor einer möglichen Integration überprüft; nichts wird automatisch veröffentlicht.

    6. Rezepte aus dem Internet
    Der integrierte Browser zeigt Rezeptseiten von Drittanbietern an, für die deren eigene Datenschutz- und Cookie-Richtlinien gelten. Die von Ihnen importierten Rezepte werden lokal für Ihren persönlichen Gebrauch gespeichert.

    7. Was wir nicht tun
    Kein Konto, keine Werbung, keine Tracker, kein Datenverkauf, kein Profiling. Das Premium-Abonnement wird von Apple verwaltet: Wir erhalten weder Ihre Bankdaten noch Ihre Käuferidentität.

    8. Ihre Rechte (DSGVO)
    Da Ihre Daten lokal gespeichert sind, behalten Sie die Kontrolle darüber: Löschen Sie das Protokoll unter „Einstellungen“ oder entfernen Sie die App, um alles zu löschen. Bei Fragen oder Anliegen bezüglich Ihrer Daten schreiben Sie bitte an contact.affranchi.app@gmail.com. Sie können sich auch an die CNIL wenden.

    9. Kinder
    „assiette“ ist Personen ab 16 Jahren vorbehalten; die App richtet sich nicht an Kinder unter 16 Jahren.

    10. Änderungen
    Diese Datenschutzerklärung kann sich ändern; maßgeblich ist die jeweils in der App und auf unserer Seite zur Datenschutzerklärung angezeigte Fassung.
    """

    static let termsDE = """
    Nutzungsbedingungen – assiette
    Letzte Aktualisierung: 16. Dezember 2026

    1. Gegenstand
    assiette ist eine App zur Ernährungsüberwachung: Ernährungstagebuch, Lebensmitteldatenbank, persönliche Rezepte, KI-gestützte Schätzungen und vorläufige Nährwertanalysen.

    2. Gesundheitshinweis
    Die angezeigten Nährwertangaben sind Schätzungen, die auf öffentlichen Datenbanken und – bei bestimmten Funktionen – auf künstlicher Intelligenz basieren. Sie können von den tatsächlichen Werten abweichen. „assiette“ ersetzt nicht die Beratung durch einen Arzt, einen Ernährungsberater oder einen anderen Gesundheitsfachmann. Bei Erkrankungen, Schwangerschaft, Essstörungen oder im Zweifelsfall sollten Sie sich von einem Fachmann beraten lassen.

    3. Richtigkeit der Daten
    Die Werte stammen aus öffentlichen Datenbanken (CIQUAL/ANSES, USDA, BLS, Open Food Facts) und Schätzungen. Sie dienen lediglich als Anhaltspunkt und ohne Gewähr für die Richtigkeit. Überprüfen Sie die Produktetiketten auf offizielle Angaben, insbesondere bei Allergien oder Unverträglichkeiten.

    4. Künstliche Intelligenz
    Die KI-Funktionen erfordern Ihre Zustimmung und eine Internetverbindung. Die Antworten werden automatisch generiert und können Fehler enthalten. Sie tragen die Verantwortung für die auf dieser Grundlage getroffenen Entscheidungen.

    5. Rezepte und Inhalte Dritter
    Die aus dem Internet importierten Rezepte werden auf Ihre Initiative hin für Ihre persönliche Sammlung gespeichert. Sie verpflichten sich, die Rechte der Autoren und Herausgeber zu respektieren; geben Sie die importierten Inhalte nicht weiter. Die in den Lebensmitteldatenbanken genannten Marken gehören ihren jeweiligen Inhabern; ihre Nennung dient lediglich der Beschreibung.

    6. Premium-Abonnement
    „assiette premium“ ist ein Abonnement mit automatischer Verlängerung: in Frankreich 1,99 € pro Monat oder 19,99 € pro Jahr, Preise inkl. MwSt., die je nach Land und Währung variieren können (maßgeblich ist der zum Zeitpunkt des Kaufs in der App angezeigte Preis). Der Betrag wird bei Bestätigung von Ihrem Apple-Konto abgebucht. Das Abonnement verlängert sich automatisch, sofern es nicht mindestens 24 Stunden vor Ablauf des Zeitraums in den Einstellungen Ihres Apple-Kontos deaktiviert wird. Die Verwaltung und Kündigung erfolgen unter „iOS-Einstellungen“ → [Ihr Name] → „Abonnements“. Mit Aktionscodes können Sie je nach den Bedingungen des jeweiligen Codes für einen bestimmten Zeitraum Zugang zu „Premium“ erhalten. Die Wiederherstellung von Käufen ist in der App möglich. Es gelten die Verkaufsbedingungen von Apple.

    7. Haftung
    Die App wird „wie besehen“ bereitgestellt. Soweit gesetzlich zulässig, übernehmen wir keine Haftung für Schäden, die sich aus der Nutzung der bereitgestellten Schätzungen oder Analysen ergeben.

    8. Geistiges Eigentum
    © 2026 affranchi / Mickaël Civet – alle Rechte vorbehalten. Für den Code, die Texte, die Grafiken sowie das Corporate Design von „assiette“ und „affranchi“ wird keine Open-Source-Lizenz gewährt. Datenbanken und Inhalte Dritter unterliegen weiterhin ihren jeweiligen Lizenzen.

    9. Anwendbares Recht
    Die vorliegenden Bedingungen unterliegen französischem Recht. Kontakt: contact.affranchi.app@gmail.com.
    """

    static let privacyRU = """
    Политика конфиденциальности — assiette
    Последнее обновление: 19 декабря 2026 г.

    1. О нас
    assiette — это приложение для отслеживания питания, опубликованное affranchi, микропредприятием Mickaël Civet (далее «мы»). Контакты: contact.affranchi.app@gmail.com.

    2. Данные, хранящиеся на вашем устройстве
    Ваш профиль (имя, дата рождения, пол, рост, вес, уровень активности, цель), дневник питания, рецепты, избранное и настройки хранятся локально на вашем iPhone. У нас нет доступа к этим данным: в приложении «assiette» нет учетных записей, и ни один сервер не хранит ваш дневник.

    3. Apple Health (HealthKit)
    Если вы включите синхронизацию, приложение «assiette» считывает из Apple Health ваш вес и данные об активности (шаги, расстояние, сожженные калории, упражнения) и записывает туда данные о потреблении воды, результатах взвешивания, росте и питательных веществах ваших блюд (калории, макроэлементы, клетчатка, известные витамины и минералы). Удаление или изменение записи в дневнике также удаляет записи в Apple Health, внесенные приложением «assiette» для этой записи; замена данных о весе в тот же день не приводит к появлению дубликатов. Эти данные остаются в приложении «Здоровье» от Apple под вашим контролем. Они никогда не используются в рекламных или маркетинговых целях, никогда не продаются и никогда не передаются третьим лицам. Вы можете отозвать доступ в любой момент в «Настройках» iOS → «Здоровье» → «Доступ к данным».

    4. Искусственный интеллект
    Если вы дадите на это согласие, контент, который вы предоставляете функциям ИИ (фотография блюда, текст с описанием еды, рецепт для импорта, краткое описание вашего дня для анализа), передается через наш промежуточный сервер, размещённый на Cloudflare, одному из следующих поставщиков услуг искусственного интеллекта, в зависимости от того, кто отвечает: Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (модели Llama от Meta) и, если эта функция включена, Groq. Они выступают в качестве технических подрядчиков и обрабатывают данные исключительно для генерации запрошенного ответа. На совместимых iPhone текст также может обрабатываться на самом устройстве с помощью модели Apple без отправки данных; в зависимости от поставщика, отвечающего на запрос, контент может временно сохраняться в соответствии с его условиями, а некоторые бесплатные сервисы могут использовать данные для улучшения своих моделей. Не отправляйте в таких сообщениях конфиденциальную или идентифицирующую информацию. Вы можете отозвать своё согласие в любое время в разделе «Настройки» → «Искусственный интеллект»; после этого функции ИИ будут отключены.

    5. Онлайн-базы данных о продуктах питания
    При поиске брендовых продуктов и сканировании штрих-кодов запрашивается база данных Open Food Facts: передаются только искомый термин или штрих-код, без идентификатора учетной записи. Общие базы данных встроены в приложение и работают в автономном режиме (указания об авторских правах и лицензии см. в разделе «Настройки» → «Базы данных о продуктах питания»).

    Исправления и новые продукты: если вы исправляете значения для какого-либо продукта или создаете собственный продукт, изменения вступают в силу или сохраняются на вашем устройстве. Кроме того, в соответствующей форме вы можете выбрать вариант отправки данных в анонимном виде для проверки. В случае исправления передаются только штрих-код (если есть), название и марка продукта, его прежние и новые пищевые ценности, размер порции (если указан), ваш язык и страна, а также версия приложения. В случае добавления нового продукта передаются только его название, марка (если есть), категория, пищевые ценности, размер порции (если указан), ваш язык и страна, а также версия приложения. Эти данные проходят через наш промежуточный сервер, размещенный на Cloudflare. Никакие учетные записи, идентификаторы устройств и данные из вашего журнала не отправляются. Без вашего явного подтверждения в форме ничего не передается. Каждая отправленная информация проверяется перед возможной интеграцией; ничего не публикуется автоматически.

    6. Рецепты из Интернета
    Встроенный браузер отображает сторонние сайты с рецептами, на которые распространяются их собственные политики конфиденциальности и правила использования файлов cookie. Импортированные вами рецепты хранятся локально для личного использования.

    7. Чего мы не делаем
    Никаких учетных записей, никакой рекламы, никаких трекеров, никакой продажи данных, никакого профилирования. Премиум-подписка управляется Apple: мы не получаем ни ваши банковские реквизиты, ни ваши данные как покупателя.

    8. Ваши права (GDPR)
    Поскольку ваши данные хранятся локально, вы сохраняете над ними полный контроль: удалите журнал в «Настройках» или удалите приложение, чтобы удалить всё. По любым вопросам или запросам, касающимся ваших данных, пишите на contact.affranchi.app@gmail.com. Вы также можете обратиться в CNIL.

    9. Дети
    Приложение «assiette» предназначено только для лиц в возрасте 16 лет и старше; оно не предназначено для детей младше 16 лет.

    10. Изменения
    Настоящая политика может изменяться; действующей версией является та, которая отображается в приложении и на нашей странице с политикой конфиденциальности.
    """

    static let termsRU = """
    Условия использования — assiette
    Последнее обновление: 16 декабря 2026 г.

    1. Предмет
    assiette — это приложение для отслеживания питания: дневник питания, база данных продуктов, личные рецепты, оценка с помощью искусственного интеллекта и ориентировочный анализ питательной ценности.

    2. Предупреждение о здоровье
    Отображаемые питательные значения являются приблизительными оценками, полученными из общедоступных баз данных, а для некоторых функций — с помощью искусственного интеллекта. Они могут отличаться от реальных значений. Приложение «assiette» не заменяет консультацию врача, диетолога или другого медицинского специалиста. В случае наличия заболеваний, беременности, нарушений пищевого поведения или возникновения сомнений обратитесь за консультацией к специалисту.

    3. Точность данных
    Данные взяты из общедоступных баз (CIQUAL/ANSES, USDA, BLS, Open Food Facts) и являются приблизительными. Они приводятся исключительно в информационных целях без гарантии точности. Проверяйте этикетки продуктов для получения официальной информации, особенно в случае аллергии или непереносимости.

    4. Искусственный интеллект
    Для использования функций ИИ требуется ваше согласие и подключение к Интернету. Ответы генерируются автоматически и могут содержать ошибки. Вы несете ответственность за решения, принятые на их основе.

    5. Рецепты и контент третьих лиц
    Рецепты, импортированные из Интернета, добавляются по вашей инициативе для вашей личной коллекции. Вы обязуетесь уважать права авторов и издателей; не распространяйте импортированный контент. Торговые марки, упомянутые в базах данных продуктов, принадлежат их соответствующим владельцам; их упоминание носит описательный характер.

    6. Премиум-подписка
    «assiette premium» — это подписка с автоматическим продлением: во Франции — 1,99 € в месяц или 19,99 € в год; цены указаны с учетом НДС и могут варьироваться в зависимости от страны и валюты (окончательная цена определяется по цене, указанной в приложении на момент покупки). Оплата списывается с вашего счёта Apple после подтверждения. Подписка продлевается автоматически, если её не отключить как минимум за 24 часа до окончания периода в настройках вашей учётной записи Apple. Управление и отмена подписки осуществляются в «Настройках» iOS → [ваше имя] → «Подписки». Промокоды могут давать право на пользование «Премиум» в течение определённого срока в соответствии с условиями каждого кода. Восстановление покупок доступно в приложении. Применяются условия продажи Apple.

    7. Ответственность
    Приложение предоставляется «как есть». В пределах, допускаемых законом, мы не несем ответственности за ущерб, возникший в результате использования предоставленных оценок или анализов.

    8. Интеллектуальная собственность
    © 2026 affranchi / Mickaël Civet — все права защищены. На код, тексты, визуальные элементы, а также фирменный стиль «assiette» и «affranchi» не предоставляется никаких лицензий с открытым исходным кодом. Базы данных и контент третьих лиц по-прежнему подпадают под действие их соответствующих лицензий.

    9. Применимое право
    Настоящие условия регулируются законодательством Франции. Контакт: contact.affranchi.app@gmail.com.
    """

    static let privacyZH = """
    隐私政策 — assiette
    最后更新：2026年12月19日

    1. 关于我们
    assiette 是一款由 affranchi（Mickaël Civet 的微型企业，以下简称“我们”）发布的饮食追踪应用。联系方式：contact.affranchi.app@gmail.com。

    2. 存储在您设备上的数据
    您的个人资料（姓名、出生日期、性别、身高、体重、活动水平、目标）、饮食日志、食谱、收藏夹和设置均本地存储在您的 iPhone 上。我们无法访问这些数据：assiette 没有账户系统，也没有任何服务器保存您的饮食日志。

    3. Apple 健康（HealthKit）
    如果您启用同步功能，assiette 会从 Apple 健康中读取您的体重和活动数据（步数、距离、消耗卡路里、锻炼情况），并将您的饮水量、称重记录、身高以及餐食中的营养成分（卡路里、宏量营养素、膳食纤维、已知的维生素和矿物质）写入其中；删除或修改日志条目时，assiette 写入 Apple 健康的该条目数据也会被删除； 同一天内替换的体重数据不会产生重复记录。这些数据将保留在 Apple 健康应用中，并由您掌控。它们绝不会被用于广告或营销目的，绝不会被出售，也绝不会被传输给第三方。您可随时在 iOS 设置 → 健康 → 数据访问中撤销访问权限。

    4. 人工智能
    如果您同意，您提交给 AI 功能的内容（菜肴照片、餐食描述文本、待导入的食谱、供分析的每日总结）将通过我们托管在 Cloudflare 上的中继服务器，传输给以下人工智能服务提供商之一（具体取决于响应方）：Google（Gemini）、 Z.ai（GLM）、Cloudflare Workers AI（Meta的Llama模型）以及（若已启用）Groq。这些服务商作为技术处理方，仅为生成您请求的回复而处理相关数据。在兼容的iPhone上，文本也可通过Apple的模型在设备上直接处理，无需发送； 根据响应的服务提供商，内容可能会根据其条款进行临时存储，某些免费服务可能会利用这些数据来改进其模型。请勿在这些内容中发送敏感信息或可识别身份的信息。您可随时在“设置”→“人工智能”中撤回同意；届时，AI功能将被禁用。

    5. 在线食品数据库
    搜索品牌产品和扫描条形码时会查询 Open Food Facts：仅传输搜索词或条形码，不包含账户标识符。通用数据库已内置于应用中，支持离线使用（归属信息和许可协议请参见“设置”→“食品数据库”）。

    修改和新增食品：如果您修改了某款产品的数值或创建了自定义食品，相关更改将立即生效或保存在您的设备上。此外，您还可以在相应的表单中选择以匿名方式提交该信息以供核验。对于修正操作，仅会传输（如有）条形码、产品名称和品牌、其原营养成分值和新营养成分值、（如有）份量、您的语言和国家/地区以及应用版本。对于新增食品，仅会传输其名称、（如有）品牌、类别、营养成分值、（如有）份量、您的语言和国家/地区以及应用版本。这些数据会通过托管在Cloudflare上的中继服务器进行传输。不会发送任何账户信息、设备标识符或您的日志数据。除非您在表单中明确勾选，否则不会发送任何信息。每次提交的数据在可能被整合前都会经过人工审核；没有任何内容会自动发布。

    6. 网络食谱
    内置浏览器会显示第三方食谱网站，这些网站受其自身的隐私政策和 Cookie 政策约束。您导入的食谱将保存在本地，仅供您个人使用。

    7. 我们不做的事
    无账户、无广告、无追踪器、不出售数据、不进行用户画像。高级订阅由 Apple 管理： 我们不会收到您的银行信息或购买者身份信息。

    8. 您的权利（GDPR）
    由于您的数据存储在本地，您完全掌控这些数据：可在“设置”中清除日志，或卸载应用以彻底删除所有数据。如对您的数据有任何疑问或请求，请发送邮件至 contact.affranchi.app@gmail.com。您也可以向法国国家信息与自由委员会（CNIL）投诉。

    9. 儿童
    assiette 仅限 16 岁及以上人士使用；不面向 16 岁以下儿童。

    10. 修改
    本政策可能会有所变更；以应用内及我们的隐私政策页面上显示的版本为准。
    """

    static let termsZH = """
    使用条款 — assiette
    最后更新：2026年12月16日

    1. 目的
    assiette 是一款饮食追踪应用：包含饮食日记、食物数据库、个人食谱、基于人工智能的估算功能以及参考性营养分析。

    2. 健康警示
    显示的营养数值是基于公共数据库以及（针对某些功能）人工智能生成的估算值。这些数值可能与实际值存在差异。“assiette”不能替代医生、营养师或其他医疗专业人员的建议。若患有疾病、处于怀孕期、存在饮食行为障碍或有任何疑虑，请咨询专业人士。

    3. 数据准确性
    数据来源于公共数据库（CIQUAL/ANSES、USDA、BLS、Open Food Facts）及估算值。这些数据仅供参考，不保证其准确性。请查阅产品标签以获取官方信息，尤其是在存在过敏或不耐受情况时。

    4. 人工智能
    使用AI功能需获得您的同意并保持网络连接。其生成的回答均为自动生成，可能存在错误。您需对基于这些回答做出的决策承担责任。

    5. 食谱与第三方内容
    从网络导入的食谱系由您主动操作，仅供个人收藏。您承诺尊重作者和出版商的权利；请勿重新分发已导入的内容。食品数据库中提及的品牌归各自所有者所有；其提及仅作描述之用。

    6. 高级订阅
    “assiette premium”是一项自动续订的订阅服务：在法国，每月1.99欧元或每年19.99欧元，含税价格可能因国家和货币而异（以购买时应用内显示的价格为准）。确认订阅后，款项将从您的 Apple 账户中扣除。除非您在订阅期结束前至少 24 小时通过 Apple 账户设置取消订阅，否则订阅将自动续订。您可在 iOS 设置 → [您的姓名] → 订阅中进行管理和取消。优惠码可根据各码的具体条款，授予您一定期限的 Premium 服务使用权。应用内支持恢复已购买内容。适用苹果公司的销售条款。

    7. 责任
    本应用按“原样”提供。在法律允许的范围内，对于因使用所提供的估算或分析而造成的任何损失，我们概不负责。

    8. 知识产权
    © 2026 affranchi / Mickaël Civet — 保留所有权利。对于代码、文本、视觉元素以及assiette和affranchi的品牌标识，均未授予任何开源许可。第三方数据库和内容仍受其各自许可条款的约束。

    9. 适用法律
    本条款受法国法律管辖。联系方式：contact.affranchi.app@gmail.com。
    """

    static let privacyJA = """
    プライバシーポリシー — assiette
    最終更新日：2026年12月19日

    1. 当社について
    assietteは、affranchi（Mickaël Civetの個人事業、以下「当社」）が提供する食事記録アプリです。連絡先：contact.affranchi.app@gmail.com。

    2. お使いの端末に保存されるデータ
    プロフィール（名前、生年月日、性別、身長、体重、活動レベル、目標）、食事記録、レシピ、お気に入り、設定は、お使いのiPhoneにローカルに保存されます。当社はこれらのデータにアクセスできません。「assiette」のアカウントは存在せず、食事記録を保存するサーバーもありません。

    3. Apple Health（HealthKit）
    同期を有効にすると、assietteはAppleヘルスから体重と活動量（歩数、距離、消費カロリー、エクササイズ）を読み取り、水分摂取量、体重測定値、身長、および食事の栄養素（カロリー、マクロ栄養素、食物繊維、既知のビタミン・ミネラル）を書き込みます。記録を削除または変更すると、その記録に対してassietteがAppleヘルスに書き込んだデータも削除されます。同じ日に体重測定値を更新しても、重複データは生成されません。これらのデータは、Appleの「ヘルス」アプリ内に保存され、ユーザーが管理できます。これらのデータは、広告やマーケティングの目的で使用されることはなく、販売されることも、第三者に提供されることもありません。iOSの「設定」→「ヘルス」→「データへのアクセス」から、いつでもアクセス権を取り消すことができます。

    4. 人工知能
    同意いただいた場合、AI機能に送信されたコンテンツ（料理の写真、食事の説明文、インポートするレシピ、分析用の1日のまとめなど）は、Cloudflareでホストされている当社のリレーサーバーを経由して、応答した以下のAIプロバイダーのいずれかに送信されます：Google（Gemini）、 Z.ai（GLM）、Cloudflare Workers AI（MetaのLlamaモデル）、および有効化されている場合はGroq。これらは技術的な委託業者として機能し、要求された応答を生成するためにのみデータを処理します。対応するiPhoneでは、テキストが送信されることなく、Appleのモデルによって端末上で処理される場合もあります。回答したプロバイダーによっては、その利用規約に従いコンテンツが一時的に保存される場合があり、一部の無料サービスではモデルの改善のためにデータが使用されることがあります。これらのコンテンツには、機密情報や個人を特定できる情報を送信しないでください。「設定」→「人工知能」からいつでも同意を撤回できます。撤回すると、AI機能は無効になります。

    5. オンライン食品データベース
    ブランド商品の検索やバーコードのスキャンでは、「Open Food Facts」に問い合わせが行われます。送信されるのは検索語またはバーコードのみであり、アカウントIDは送信されません。汎用データベースはアプリ内に組み込まれており、オフラインでも機能します（帰属表示およびライセンスについては、「設定」→「食品データベース」をご確認ください）。

    修正と新しい食品：商品の栄養成分値を修正したり、カスタム食品を作成したりした場合、その変更は端末に反映され、保存されます。さらに、該当するフォームで、確認のために匿名で送信するかどうかも選択できます。修正の場合、バーコード（ある場合）、商品の名称とブランド、旧栄養成分値と新栄養成分値、1食分（ある場合）、お使いの言語と国、およびアプリのバージョンだけが送信されます。新規食品登録の場合、食品名、ブランド（ある場合）、カテゴリー、栄養成分値、1食分（ある場合）、お使いの言語と国、およびアプリのバージョンだけが送信されます。これらの送信データは、Cloudflareでホストされている当社のリレーサーバーを経由します。アカウント情報、デバイスID、およびログデータは一切送信されません。フォーム内で明示的に有効化しない限り、何も送信されません。各送信データは、統合される前に必ず再確認されます。自動的に公開されることはありません。

    6. ウェブ上のレシピ
    内蔵ブラウザはサードパーティのレシピサイトを表示しますが、これらは各サイトのプライバシーポリシーおよびクッキーポリシーの対象となります。インポートしたレシピは、個人利用のためにローカルに保存されます。

    7. 当社が行わないこと
    アカウント不要、広告なし、トラッカーなし、データ販売なし、プロファイリングなし。プレミアムサブスクリプションはAppleによって管理されています： 弊社は、お客様の銀行情報や購入者情報を一切受け取りません。

    8. お客様の権利（GDPR）
    データはローカルに保存されるため、お客様が管理権を保持します。「設定」で履歴を削除するか、アプリをアンインストールしてすべてを削除してください。データに関するご質問やご要望は、contact.affranchi.app@gmail.com までご連絡ください。また、CNIL（フランスデータ保護機関）に申し立てることも可能です。

    9. お子様
    「assiette」は16歳以上の方のみを対象としており、16歳未満のお子様向けではありません。

    10. 変更
    本ポリシーは変更される場合があります。有効なバージョンは、アプリ内および当社のプライバシーポリシーページに掲載されているものです。
    """

    static let termsJA = """
    利用規約 — assiette
    最終更新日：2026年12月16日

    1. 目的
    assietteは、食事管理アプリです。食事日記、食品データベース、オリジナルレシピ、AIを活用した推定機能、および参考となる栄養分析機能を提供します。

    2. 健康に関する免責事項
    表示される栄養価は、公開データベースおよび一部の機能においては人工知能による推定値です。実際の値とは異なる場合があります。「assiette」は、医師、管理栄養士、その他の医療専門家の助言に代わるものではありません。疾患、妊娠、摂食障害がある場合、または疑問がある場合は、専門家に相談してください。

    3. データの正確性
    数値は公開データベース（CIQUAL/ANSES、USDA、BLS、Open Food Facts）および推定値に基づいています。これらはあくまで参考情報であり、その正確性を保証するものではありません。特にアレルギーや不耐症がある場合は、公式情報を確認するために製品のラベルをご確認ください。

    4. 人工知能
    AI機能の利用には、ユーザーの同意とインターネット接続が必要です。AIによる回答は自動的に生成されるものであり、誤りを含む可能性があります。AIに基づいて下された決定に関する責任は、ユーザー自身にあります。

    5. レシピおよび第三者コンテンツ
    ウェブからインポートされたレシピは、ユーザー自身の判断により、個人のコレクションとして保存されるものです。ユーザーは、著者および出版社の権利を尊重することに同意するものとします。インポートされたコンテンツを再配布しないでください。食材データベースに記載されている商標は、それぞれの所有者に帰属します。それらの記載は説明的なものです。

    6. プレミアムサブスクリプション
    「assiette premium」は自動更新されるサブスクリプションサービスです。フランスでは月額1.99ユーロ、または年額19.99ユーロ（税込）ですが、国や通貨によって価格は変動する可能性があります（購入時にアプリに表示される価格が正式な価格となります）。お支払いは、確認時にAppleアカウントから引き落とされます。サブスクリプションは、期間終了の少なくとも24時間前までにAppleアカウントの設定で無効化しない限り、自動的に更新されます。管理および解約は、iOSの「設定」→[お名前]→「サブスクリプション」で行えます。プロモーションコードを使用すると、各コードの条件に応じて、一定期間「Premium」を利用できる場合があります。購入の復元はアプリ内で行うことができます。Appleの販売規約が適用されます。

    7. 責任
    本アプリは「現状有姿」で提供されます。法律で認められる範囲内で、当社は、提供された推定値や分析の利用に起因する損害について一切の責任を負いません。

    8. 知的財産権
    © 2026 affranchi / Mickaël Civet — 全著作権所有。コード、テキスト、画像、および「assiette」および「affranchi」のブランドアイデンティティについては、いかなるオープンソースライセンスも付与されません。サードパーティのデータベースおよびコンテンツについては、それぞれのライセンスが適用されます。

    9. 準拠法
    本利用規約はフランス法に準拠します。お問い合わせ：contact.affranchi.app@gmail.com。
    """

    /// Langue des textes légaux : celle de l'appareil parmi les
    /// 8 langues d'assiette, anglais sinon. Versions complètes
    /// (pas des résumés) dans chaque langue, traduites depuis le FR.
    static var languageCode: String {
        for pref in Locale.preferredLanguages {
            let p = pref.lowercased()
            if p.hasPrefix("zh") { return "zh-Hans" }
            let base = String(p.prefix(2))
            if ["fr", "en", "es", "it", "de", "ru", "ja"].contains(base) { return base }
        }
        return "en"
    }
    static var privacy: String {
        switch languageCode {
        case "fr": return privacyFR
        case "es": return privacyES
        case "it": return privacyIT
        case "de": return privacyDE
        case "ru": return privacyRU
        case "zh-Hans": return privacyZH
        case "ja": return privacyJA
        default: return privacyEN
        }
    }
    static var terms: String {
        switch languageCode {
        case "fr": return termsFR
        case "es": return termsES
        case "it": return termsIT
        case "de": return termsDE
        case "ru": return termsRU
        case "zh-Hans": return termsZH
        case "ja": return termsJA
        default: return termsEN
        }
    }
}

// MARK: - Accès Premium

/// Premium effectif : uniquement un abonnement Apple actif (statut
/// mis en cache par PremiumStore après vérification StoreKit).
/// Le déblocage de test local a été retiré le 17/12/2026 avant
/// l'ouverture TestFlight externe ; l'ancienne clé est effacée.
enum PremiumAccess {
    /// Recettes incluses en gratuit. Au-delà, l'ajout demande
    /// Premium ; les recettes existantes restent toujours lisibles
    /// et cuisinables, même après la fin d'un abonnement avec
    /// 100 recettes : rien n'est supprimé ni verrouillé, l'ajout
    /// redevient possible en redescendant sous la limite.
    static let freeRecipeLimit = 10
    static func canAddRecipe(currentCount: Int) -> Bool {
        effective || currentCount < freeRecipeLimit
    }
    static var effective: Bool {
        UserDefaults.standard.removeObject(forKey: "devPremiumUnlocked")
        return UserDefaults.standard.bool(forKey: "isPremiumCached")
    }
}

/// Partage de recettes depuis les réseaux sociaux : fonction Premium
/// (décidé le 17/12/2026, comme l'import assisté). Détection par le
/// domaine du lien partagé ou collé ; l'import web classique et les
/// recettes manuelles restent dans le gratuit (limite 10 recettes).
enum SocialRecipeLink {
    static let domains = ["instagram.com", "tiktok.com", "facebook.com",
                          "fb.watch", "fb.com", "youtube.com", "youtu.be",
                          "x.com", "twitter.com", "threads.net",
                          "snapchat.com"]
    static func isSocial(urlString: String?) -> Bool {
        guard let urlString,
              let host = URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines))?.host?.lowercased()
        else { return false }
        if host == "pinterest.com" || host.hasPrefix("pinterest.") || host.contains(".pinterest.") { return true }
        return domains.contains { host == $0 || host.hasSuffix("." + $0) }
    }
    /// Lien social repéré dans un texte partagé (lien + légende mêlés).
    static func isSocial(inText text: String) -> Bool {
        guard let r = try? NSRegularExpression(pattern: "https?://[^\\s]+") else { return false }
        let ns = text as NSString
        return r.matches(in: text, range: NSRange(location: 0, length: ns.length))
            .contains { isSocial(urlString: ns.substring(with: $0.range)) }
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
        isPremium = active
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
                if isPremium { message = String(localized: "Merci ! Premium est actif.") }
            case .userCancelled: break
            case .pending: message = String(localized: "Achat en attente de validation.")
            @unknown default: break
            }
        } catch { message = String(localized: "Achat impossible pour le moment.") }
    }

    func restore() async {
        busy = true; defer { busy = false }
        do { try await AppStore.sync() } catch {
            message = String(localized: "Restauration impossible pour le moment, vérifiez votre connexion puis réessayez.")
            return
        }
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
                Text("Le journal, la recherche, le code-barres, le suivi et l'import de recettes depuis le web restent gratuits, avec 10 recettes incluses. Premium débloque : l'estimation d'un plat par photo ou texte, l'analyse de votre journée et de vos repas, l'import assisté (photo de livre, frigo, texte collé), le partage de recettes depuis les réseaux sociaux, les portions intelligentes, les recettes illimitées et le résumé hebdomadaire détaillé. Vos recettes restent lisibles et cuisinables même sans Premium.")
                if store.isPremium {
                    Label("Premium actif sur ce compte Apple", systemImage: "checkmark.seal.fill")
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
                                        .lineLimit(1).minimumScaleFactor(0.8)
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
                }.buttonStyle(.bordered).disabled(store.busy)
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
        // Titre et prix empilés : côte à côte, « En France : 1,99 € / mois »
        // passait sur deux lignes à côté de « Mensuel — 1 mois » (build 109).
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.inter(.headline))
            Text(price).font(.inter(.headline)).foregroundStyle(Palette.primary)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding().frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
    }
}

/// Carte Premium discrète sur l'accueil : fermable, ne revient pas avant 7 jours.
struct PremiumCard: View {
    @AppStorage("premiumCardDismissedUntil") private var dismissedUntil = 0.0
    @AppStorage("isPremiumCached") private var isPremium = false
    var body: some View {
        if !isPremium && Date().timeIntervalSince1970 > dismissedUntil {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "crown.fill").foregroundStyle(Palette.amber)
                VStack(alignment: .leading, spacing: 4) {
                    Text("assiette premium").font(.inter(.headline))
                    Text("Estimation par photo ou texte, analyse de vos journées, recettes des réseaux sociaux et illimitées : en France 1,99 €/mois ou 19,99 €/an.")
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


