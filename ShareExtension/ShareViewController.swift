import UIKit

/// Extension de partage « Envoyer vers assiette » (façon Mela) :
/// récupère l'URL ou le texte partagé (Safari, Instagram…) et le dépose
/// en JSON dans le groupe d'apps, pour que l'app principale l'importe.
/// Sans groupe d'apps (sideload non configuré), le contenu est copié
/// dans le presse-papiers et l'utilisateur en est informé.
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private let groupID = "group.app.assiette.ios"
    private let fileName = "pending-recipe.json"

    private let messageLabel = UILabel()
    private var finished = false

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        view.backgroundColor = UIColor(red: 1.0, green: 0.973, blue: 0.925, alpha: 1)
        messageLabel.textColor = UIColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 1)
        messageLabel.text = NSLocalizedString("Envoi vers assiette…", comment: "")
        messageLabel.font = .preferredFont(forTextStyle: .headline)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(messageLabel)
        NSLayoutConstraint.activate([
            messageLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            messageLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            messageLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        collect()
    }

    private func collect() {
        guard let items = extensionContext?.inputItems as? [NSExtensionItem] else {
            return finish(NSLocalizedString("Rien à envoyer.", comment: ""))
        }
        let providers = items.flatMap { $0.attachments ?? [] }
        loadFirst(providers, type: "public.url") { [weak self] value in
            guard let self else { return }
            if let url = value as? URL {
                self.save(url: url.absoluteString, text: nil)
            } else if let string = value as? String, string.lowercased().hasPrefix("http") {
                self.save(url: string, text: nil)
            } else {
                self.loadFirst(providers, type: "public.plain-text") { [weak self] textValue in
                    guard let self else { return }
                    if let text = textValue as? String, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        self.save(url: nil, text: text)
                    } else {
                        self.finish(NSLocalizedString("Aucun lien ni texte trouvé.", comment: ""))
                    }
                }
            }
        }
    }

    /// Charge le premier élément du type demandé, ou nil si aucun.
    private func loadFirst(_ providers: [NSItemProvider], type: String, done: @escaping (NSSecureCoding?) -> Void) {
        guard let provider = providers.first(where: { $0.hasItemConformingToTypeIdentifier(type) }) else {
            done(nil)
            return
        }
        provider.loadItem(forTypeIdentifier: type, options: nil) { item, _ in
            DispatchQueue.main.async { done(item) }
        }
    }

    private func save(url: String?, text: String?) {
        struct PendingShare: Codable { var url: String?; var text: String?; var date: Date }
        let payload = PendingShare(url: url, text: text, date: Date())
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(payload) else {
            return finish("Envoi impossible, réessayez.")
        }
        if let dir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            let file = dir.appendingPathComponent(fileName)
            if (try? data.write(to: file, options: .atomic)) != nil {
                return finish(NSLocalizedString("Recette envoyée vers assiette.", comment: ""))
            }
        }
        // Repli : groupe d'apps indisponible (sideload non configuré).
        UIPasteboard.general.string = url ?? text
        finish(NSLocalizedString("Groupe d'apps indisponible : lien copié dans le presse-papiers. Collez-le dans assiette, onglet Recettes.", comment: ""))
    }

    private func finish(_ message: String) {
        guard !finished else { return }
        finished = true
        messageLabel.text = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) { [weak self] in
            self?.extensionContext?.completeRequest(returningItems: nil)
        }
    }
}

