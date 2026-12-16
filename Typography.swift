import SwiftUI
import UIKit
import CoreText

/// Typographie affranchi : Inter partout, titres et textes, comme sur le
/// site et les réseaux. Inter 4.1 (rsms/inter), licence SIL Open Font
/// License 1.1, texte complet dans Inter-LICENSE.txt embarqué.
/// Copyright (c) 2016 The Inter Project Authors (https://github.com/rsms/inter)
///
/// Les fichiers police binaires ne passent pas par l'outil de publication
/// du dépôt (texte UTF-8 uniquement) : les graisses sont donc embarquées
/// en base64 (InterFontData1/2.swift, subset latin + cyrillique couvrant
/// les langues de l'app hors chinois/japonais, qui retombent sur la
/// police système) et enregistrées au lancement. Si l'enregistrement
/// échoue, Font.custom retombe silencieusement sur la police système,
/// jamais de crash ni de texte invisible.
enum InterFont {
    private static var registered = false

    static func register() {
        guard !registered else { return }
        registered = true
        for encoded in [InterFontData.regular, InterFontData.medium,
                        InterFontData.semiBold, InterFontData.bold,
                        InterFontData.extraBold] {
            guard let data = Data(base64Encoded: encoded),
                  let provider = CGDataProvider(data: data as CFData),
                  let font = CGFont(provider) else { continue }
            var error: Unmanaged<CFError>?
            CTFontManagerRegisterGraphicsFont(font, &error)
        }
        // Barres de navigation et d'onglets (rendues par UIKit) :
        // UIFontMetrics fait suivre Dynamic Type à Inter, comme les
        // styles SwiftUI ci-dessous (relativeTo).
        if let f = scaled("Inter-SemiBold", size: 17, style: .headline) {
            UINavigationBar.appearance().titleTextAttributes = [.font: f]
        }
        if let f = scaled("Inter-ExtraBold", size: 34, style: .largeTitle) {
            UINavigationBar.appearance().largeTitleTextAttributes = [.font: f]
        }
        if let f = scaled("Inter-Medium", size: 10, style: .caption2) {
            UITabBarItem.appearance().setTitleTextAttributes([.font: f], for: .normal)
            UITabBarItem.appearance().setTitleTextAttributes([.font: f], for: .selected)
        }
    }

    private static func scaled(_ name: String, size: CGFloat,
                               style: UIFont.TextStyle) -> UIFont? {
        guard let font = UIFont(name: name, size: size) else { return nil }
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font)
    }

    static func name(for weight: Font.Weight) -> String {
        if weight == .medium { return "Inter-Medium" }
        if weight == .semibold { return "Inter-SemiBold" }
        if weight == .bold { return "Inter-Bold" }
        if weight == .heavy || weight == .black { return "Inter-ExtraBold" }
        return "Inter-Regular"
    }
}

extension Font {
    /// Token typographique partagé : même échelle que les styles système
    /// (Dynamic Type respecté via relativeTo), graisse par défaut selon
    /// le style, titres en gras comme l'identité affranchi.
    static func inter(_ style: Font.TextStyle, _ weight: Font.Weight? = nil) -> Font {
        let size: CGFloat
        let fallback: Font.Weight
        switch style {
        case .largeTitle: size = 34; fallback = .heavy
        case .title: size = 28; fallback = .bold
        case .title2: size = 22; fallback = .bold
        case .title3: size = 20; fallback = .semibold
        case .headline: size = 17; fallback = .semibold
        case .body: size = 17; fallback = .regular
        case .callout: size = 16; fallback = .regular
        case .subheadline: size = 15; fallback = .regular
        case .footnote: size = 13; fallback = .regular
        case .caption: size = 12; fallback = .regular
        case .caption2: size = 11; fallback = .regular
        @unknown default: size = 17; fallback = .regular
        }
        return .custom(InterFont.name(for: weight ?? fallback),
                       size: size, relativeTo: style)
    }

    /// Grands chiffres (kcal, minuteurs, poids) : taille fixe de départ,
    /// échelle Dynamic Type relative au largeTitle.
    static func inter(size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .custom(InterFont.name(for: weight), size: size, relativeTo: .largeTitle)
    }
}

extension View {
    /// Largeur de lecture plafonnée et centrée : sur les très grands
    /// écrans (iPhone Duo ouvert, 669 pt et plus), les textes et cartes
    /// ne s'étirent pas sur toute la largeur. Sans effet sur iPhone
    /// classique, plus étroit que le plafond.
    func readableWidth(_ maxWidth: CGFloat = 680) -> some View {
        frame(maxWidth: maxWidth)
            .frame(maxWidth: .infinity, alignment: .center)
    }
}
