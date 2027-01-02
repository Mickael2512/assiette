import UIKit
import AVFoundation

/// Extension de partage « Envoyer vers assiette » (façon Mela) :
/// récupère lien, légende, image ou vidéo partagés (Instagram, TikTok,
/// Facebook, YouTube, Safari…) et les ajoute à la file d'attente du
/// groupe d'apps (pending-recipes.json) ; l'app principale importe à
/// sa prochaine ouverture. Lien ET légende sont gardés ensemble : la
/// légende contient souvent la recette quand la page du réseau bloque
/// l'accès. Une vidéo partagée en fichier donne une image extraite ;
/// le son n'est pas transcrit.
/// iOS ne permet pas à une extension de partage d'ouvrir son app
/// (NSExtensionContext.open est réservé aux extensions Today et
/// iMessage) : l'écran dit « Recette reçue », demande d'ouvrir
/// assiette pour terminer l'import, et précise pour les réseaux
/// sociaux que ingrédients et étapes doivent être écrits dans la
/// description. Bouton « J'ai compris », pas d'auto-fermeture.
/// Sans groupe d'apps (sideload non configuré), le contenu texte est
/// copié dans le presse-papiers et l'utilisateur en est informé.
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private let groupID = "group.app.assiette.ios"
    private let queueName = "pending-recipes.json"
    private let maxQueued = 50

    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let okButton = UIButton(type: .system)
    private var finished = false
    private var started = false

    override func viewDidLoad() {
        super.viewDidLoad()
        overrideUserInterfaceStyle = .light
        view.backgroundColor = UIColor(red: 1.0, green: 0.973, blue: 0.925, alpha: 1)
        titleLabel.textColor = UIColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 1)
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0
        titleLabel.isHidden = true
        messageLabel.textColor = UIColor(red: 0.10, green: 0.10, blue: 0.10, alpha: 1)
        messageLabel.text = NSLocalizedString("Envoi vers assiette…", comment: "")
        messageLabel.font = .preferredFont(forTextStyle: .body)
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0
        okButton.setTitle(NSLocalizedString("J'ai compris", comment: ""), for: .normal)
        okButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        okButton.setTitleColor(.white, for: .normal)
        okButton.backgroundColor = UIColor(red: 0.35, green: 0.62, blue: 0.32, alpha: 1)
        okButton.layer.cornerRadius = 26
        okButton.isHidden = true
        okButton.addTarget(self, action: #selector(close), for: .touchUpInside)
        let stack = UIStackView(arrangedSubviews: [titleLabel, messageLabel, okButton])
        stack.axis = .vertical
        stack.spacing = 18
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            okButton.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !started else { return }
        started = true
        collect()
    }

    private func collect() {
        guard let items = extensionContext?.inputItems as? [NSExtensionItem] else {
            return finish(NSLocalizedString("Rien à envoyer.", comment: ""))
        }
        let providers = items.flatMap { $0.attachments ?? [] }
        // Tout récupérer, pas seulement le premier type trouvé.
        loadFirst(providers, type: "public.url") { [weak self] urlValue in
            guard let self else { return }
            var url: String?
            if let u = urlValue as? URL { url = u.absoluteString }
            else if let s = urlValue as? String, s.lowercased().hasPrefix("http") { url = s }
            self.loadFirst(providers, type: "public.plain-text") { [weak self] textValue in
                guard let self else { return }
                var text = (textValue as? String)
                    ?? (textValue as? NSAttributedString)?.string
                if let t = text, t.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { text = nil }
                // La légende qui répète juste le lien n'apporte rien.
                if let t = text, let u = url, t.trimmingCharacters(in: .whitespacesAndNewlines) == u { text = nil }
                self.loadImage(providers) { [weak self] image in
                    guard let self else { return }
                    if url == nil && text == nil && image == nil {
                        self.finish(NSLocalizedString("Aucun lien, texte ni image trouvé.", comment: ""))
                    } else {
                        self.save(url: url, text: text, image: image)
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

    /// Image partagée (capture, carrousel) ou image extraite d'une
    /// vidéo partagée en fichier.
    private func loadImage(_ providers: [NSItemProvider], done: @escaping (UIImage?) -> Void) {
        loadFirst(providers, type: "public.image") { [weak self] value in
            guard let self else { return }
            if let img = value as? UIImage { return done(img) }
            if let data = value as? Data, let img = UIImage(data: data) { return done(img) }
            if let u = value as? URL, let data = try? Data(contentsOf: u), let img = UIImage(data: data) { return done(img) }
            self.loadFirst(providers, type: "public.movie") { value in
                guard let u = value as? URL else { return done(nil) }
                DispatchQueue.global(qos: .userInitiated).async {
                    let asset = AVURLAsset(url: u)
                    let gen = AVAssetImageGenerator(asset: asset)
                    gen.appliesPreferredTrackTransform = true
                    let seconds = CMTimeGetSeconds(asset.duration)
                    let at = CMTime(seconds: seconds.isFinite && seconds > 2 ? min(2, seconds / 2) : 0, preferredTimescale: 600)
                    let cg = try? gen.copyCGImage(at: at, actualTime: nil)
                    DispatchQueue.main.async { done(cg.map { UIImage(cgImage: $0) }) }
                }
            }
        }
    }

    private func resizedJPEG(_ image: UIImage) -> Data? {
        let maxSide: CGFloat = 1200
        let scale = min(1, maxSide / max(image.size.width, image.size.height))
        guard scale < 1 else { return image.jpegData(compressionQuality: 0.8) }
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: size)
        let small = renderer.image { _ in image.draw(in: CGRect(origin: .zero, size: size)) }
        return small.jpegData(compressionQuality: 0.8)
    }

    /// Domaines réseaux sociaux, miroir de SocialRecipeLink côté app :
    /// sert uniquement à afficher la mention « description ».
    private func isSocial(url: String?, text: String?) -> Bool {
        let domains = ["instagram.com", "tiktok.com", "facebook.com",
                       "fb.watch", "fb.com", "youtube.com", "youtu.be",
                       "x.com", "twitter.com", "threads.net", "snapchat.com"]
        func socialHost(_ s: String) -> Bool {
            guard let host = URL(string: s.trimmingCharacters(in: .whitespacesAndNewlines))?.host?.lowercased()
            else { return false }
            if host == "pinterest.com" || host.hasPrefix("pinterest.") || host.contains(".pinterest.") { return true }
            return domains.contains { host == $0 || host.hasSuffix("." + $0) }
        }
        if let url, socialHost(url) { return true }
        guard let text,
              let r = try? NSRegularExpression(pattern: "https?://[^\\s]+") else { return false }
        let ns = text as NSString
        return r.matches(in: text, range: NSRange(location: 0, length: ns.length))
            .contains { socialHost(ns.substring(with: $0.range)) }
    }

    private func save(url: String?, text: String?, image: UIImage?) {
        struct PendingShare: Codable {
            // id optionnel : un élément migré par l'app depuis l'ancien
            // fichier unique peut ne pas en avoir, il ne doit pas faire
            // échouer le décodage de toute la file.
            var id: String?; var url: String?; var text: String?
            var imageFile: String?; var date: Date
        }
        if let dir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            let queueFile = dir.appendingPathComponent(queueName)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            var queue = (try? Data(contentsOf: queueFile))
                .flatMap { try? decoder.decode([PendingShare].self, from: $0) } ?? []
            guard queue.count < maxQueued else {
                return finish(NSLocalizedString("Trop de recettes en attente. Ouvrez assiette pour terminer les imports en cours, puis partagez à nouveau.", comment: ""))
            }
            let id = UUID().uuidString
            var imageFile: String?
            if let image, let data = resizedJPEG(image) {
                let name = "pending-recipe-\(id).jpg"
                if (try? data.write(to: dir.appendingPathComponent(name), options: .atomic)) != nil {
                    imageFile = name
                }
            }
            queue.append(PendingShare(id: id, url: url, text: text,
                                      imageFile: imageFile, date: Date()))
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            if let data = try? encoder.encode(queue),
               (try? data.write(to: queueFile, options: .atomic)) != nil {
                var body = NSLocalizedString("Ouvrez assiette pour terminer l'import.", comment: "")
                if isSocial(url: url, text: text) {
                    body += "\n\n" + NSLocalizedString("Pour être importée, la recette doit contenir ses ingrédients et ses étapes écrits dans la description de la publication. Une recette seulement dite ou montrée dans la vidéo ne peut pas être récupérée.", comment: "")
                }
                return finish(body, title: NSLocalizedString("Recette reçue", comment: ""))
            }
            if let imageFile { try? FileManager.default.removeItem(at: dir.appendingPathComponent(imageFile)) }
        }
        // Repli : groupe d'apps indisponible (sideload non configuré).
        if let content = url ?? text {
            UIPasteboard.general.string = content
            finish(NSLocalizedString("Groupe d'apps indisponible : lien copié dans le presse-papiers. Collez-le dans assiette, onglet Recettes.", comment: ""))
        } else {
            finish(NSLocalizedString("Groupe d'apps indisponible : ouvrez assiette, onglet Recettes, puis Photo.", comment: ""))
        }
    }

    /// Affiche le résultat et attend le tap « J'ai compris » :
    /// pas d'auto-fermeture, l'utilisateur doit lire la marche à suivre.
    private func finish(_ message: String, title: String? = nil) {
        guard !finished else { return }
        finished = true
        titleLabel.text = title
        titleLabel.isHidden = title == nil
        messageLabel.text = message
        okButton.isHidden = false
    }

    @objc private func close() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}

