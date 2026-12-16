import Foundation
import Security

/// Trousseau iOS, conservé uniquement pour la migration des anciennes clés (jamais en clair dans UserDefaults).
enum Keychain {
    private static let service = "app.assiette"
    

    static func get(account: String = "gemini") -> String? {
        let q: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var item: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &item) == errSecSuccess,
              let d = item as? Data else { return nil }
        return String(data: d, encoding: .utf8)
    }

    @discardableResult
    static func set(_ value: String, account: String = "gemini") -> Bool {
        let data = Data(value.utf8)
        let q: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        if SecItemCopyMatching(q as CFDictionary, nil) == errSecSuccess {
            return SecItemUpdate(q as CFDictionary, [kSecValueData as String: data] as CFDictionary) == errSecSuccess
        }
        var add = q
        add[kSecValueData as String] = data
        return SecItemAdd(add as CFDictionary, nil) == errSecSuccess
    }

    static func delete(account: String = "gemini") {
        let q: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(q as CFDictionary)
    }

    /// Migration, une seule fois : déplace la clé de UserDefaults vers le trousseau.
    /// La valeur UserDefaults n'est effacée qu'après relecture vérifiée du trousseau.
    static func migrateFromUserDefaultsIfNeeded() {
        let ud = UserDefaults.standard
        guard let old = ud.string(forKey: "geminiKey")?.trimmingCharacters(in: .whitespacesAndNewlines), !old.isEmpty else { return }
        guard set(old), get() == old else { return }
        ud.removeObject(forKey: "geminiKey")
    }
}

