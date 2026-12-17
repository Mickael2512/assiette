import UIKit
import AVFoundation

/// Extension de partage « Envoyer vers assiette » (façon Mela) :
/// récupère lien, légende, image ou vidéo partagés (Instagram, TikTok,
/// Facebook, YouTube, Safari…) et les dépose dans le groupe d'apps,
/// pour que l'app principale importe la recette. Lien ET légende sont
/// gardés ensemble : la légende contient souvent la recette quand la
/// page du réseau bloque l'accès. Une vidéo partagée en fichier donne
/// une image extraite ; le son n'est pas transcrit.
/// Sans groupe d'apps (sideload non configuré), le contenu texte est
/// copié dans le presse-papiers et l'utilisateur en est informé.
@objc(ShareViewController)
final class ShareViewController: UIViewController {
    private let groupID = "group.app.assiette.ios"
    private let fileName = "pending-recipe.json"
    private let imageName = "pending-recipe.jpg"

    private let messageLabel = UILabel()
    private var finished = false
    private var started = false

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

    private func save(url: String?, text: String?, image: UIImage?) {
        struct PendingShare: Codable { var url: String?; var text: String?; var imageFile: String?; var date: Date }
        if let dir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupID) {
            var imageFile: String?
            if let image, let data = resizedJPEG(image),
               (try? data.write(to: dir.appendingPathComponent(imageName), options: .atomic)) != nil {
                imageFile = imageName
            }
            let payload = PendingShare(url: url, text: text, imageFile: imageFile, date: Date())
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            if let data = try? encoder.encode(payload),
               (try? data.write(to: dir.appendingPathComponent(fileName), options: .atomic)) != nil {
                return finish(NSLocalizedString("Recette envoyée vers assiette.", comment: ""))
            }
        }
        // Repli : groupe d'apps indisponible (sideload non configuré).
        if let content = url ?? text {
            UIPasteboard.general.string = content
            finish(NSLocalizedString("Groupe d'apps indisponible : lien copié dans le presse-papiers. Collez-le dans assiette, onglet Recettes.", comment: ""))
        } else {
            finish(NSLocalizedString("Groupe d'apps indisponible : ouvrez assiette, onglet Recettes, puis Photo.", comment: ""))
        }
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
