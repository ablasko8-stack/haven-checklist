// Components/AppTheme.swift
// Centralised design tokens — colors, fonts, spacing.
// Change values here and they propagate everywhere.

import SwiftUI

enum AppTheme {

    // MARK: Colors
    static let background  = Color(hex: "#FDF6EC")
    static let cream       = Color(hex: "#FDF6EC")
    static let warmTan     = Color(hex: "#E8D5B7")
    static let softBrown   = Color(hex: "#C4956A")
    static let deepBrown   = Color(hex: "#7A5C3E")
    static let sage        = Color(hex: "#8FAF8A")
    static let darkSage    = Color(hex: "#5A7A55")
    static let sky         = Color(hex: "#A8C8E8")
    static let gold        = Color(hex: "#F0C060")
    static let textColor   = Color(hex: "#3A2E24")
    static let lightText   = Color(hex: "#7A6858")

    // MARK: Typography
    // "Baloo 2" for display/titles, "Nunito" for body.
    // Both are free Google Fonts — developer must add them to the Xcode project.
    // If they are not added, SF Rounded is a good fallback.

    static func titleFont(size: CGFloat) -> Font {
        Font.custom("Baloo2-ExtraBold", size: size)
    }

    static func bodyFont(size: CGFloat) -> Font {
        Font.custom("Nunito-Regular", size: size)
    }
}
