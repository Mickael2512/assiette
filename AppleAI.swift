import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

/// IA Apple sur l'appareil (Foundation Models, iOS 26, iPhone 15 Pro et +).
/// Texte uniquement, gratuit et hors-ligne. Tout échec renvoie nil :
/// l'appelant bascule alors sur le relais Assiette, sans rien montrer.
enum AppleAI {
    static func json<T: Decodable>(_ t: T.Type, prompt: String) async -> T? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard case .available = SystemLanguageModel.default.availability else { return nil }
            do {
                let session = LanguageModelSession(
                    instructions: "Tu réponds uniquement en JSON valide, sans texte autour, dans la langue demandée par le prompt."
                )
                let response = try await session.respond(to: prompt)
                let text = response.content
                guard let a = text.firstIndex(of: "{"), let b = text.lastIndex(of: "}") else { return nil }
                return try JSONDecoder().decode(T.self, from: Data(text[a...b].utf8))
            } catch {
                return nil
            }
        }
        #endif
        return nil
    }
}
