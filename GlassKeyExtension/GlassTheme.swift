import UIKit

enum GlassTheme: String, CaseIterable {
    case crystalFrost = "crystal"
    case obsidian = "obsidian"
    case aurora = "aurora"
    case warmPearl = "pearl"

    private static let storageKey = "com.glasskey.selectedTheme"

    static var saved: GlassTheme {
        get {
            guard let raw = UserDefaults.standard.string(forKey: storageKey),
                  let theme = GlassTheme(rawValue: raw) else {
                return .crystalFrost
            }
            return theme
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: storageKey)
        }
    }

    var displayName: String {
        switch self {
        case .crystalFrost: return "Хрусталь"
        case .obsidian: return "Обсидиан"
        case .aurora: return "Сияние"
        case .warmPearl: return "Жемчуг"
        }
    }

    var swatchColors: (UIColor, UIColor) {
        switch self {
        case .crystalFrost:
            return (
                UIColor(red: 0.86, green: 0.93, blue: 1.0, alpha: 1.0),
                UIColor(red: 0.58, green: 0.72, blue: 0.88, alpha: 1.0)
            )
        case .obsidian:
            return (
                UIColor(red: 0.24, green: 0.26, blue: 0.30, alpha: 1.0),
                UIColor(red: 0.08, green: 0.09, blue: 0.12, alpha: 1.0)
            )
        case .aurora:
            return (
                UIColor(red: 0.48, green: 0.84, blue: 0.98, alpha: 1.0),
                UIColor(red: 0.62, green: 0.50, blue: 0.96, alpha: 1.0)
            )
        case .warmPearl:
            return (
                UIColor(red: 0.98, green: 0.93, blue: 0.86, alpha: 1.0),
                UIColor(red: 0.82, green: 0.74, blue: 0.68, alpha: 1.0)
            )
        }
    }

    func palette(isDark: Bool) -> GlassPalette {
        switch self {
        case .crystalFrost:
            if isDark {
                return GlassPalette(
                    blurStyle: .systemUltraThinMaterialDark,
                    backdropTint: UIColor(red: 0.07, green: 0.09, blue: 0.13, alpha: 0.22),
                    keyFillTop: UIColor(white: 1.0, alpha: 0.18),
                    keyFillBottom: UIColor(white: 1.0, alpha: 0.06),
                    funcFillTop: UIColor(red: 0.65, green: 0.78, blue: 0.95, alpha: 0.14),
                    funcFillBottom: UIColor(red: 0.50, green: 0.62, blue: 0.82, alpha: 0.05),
                    accentFillTop: UIColor(red: 0.68, green: 0.86, blue: 1.0, alpha: 0.42),
                    accentFillBottom: UIColor(red: 0.45, green: 0.72, blue: 0.98, alpha: 0.22),
                    borderTop: UIColor(white: 1.0, alpha: 0.42),
                    borderBottom: UIColor(white: 1.0, alpha: 0.10),
                    borderPressed: UIColor(red: 0.82, green: 0.94, blue: 1.0, alpha: 0.92),
                    glowColor: UIColor(red: 0.76, green: 0.92, blue: 1.0, alpha: 0.62),
                    textColor: UIColor(white: 0.98, alpha: 0.96),
                    secondaryTextColor: UIColor(white: 0.88, alpha: 0.55),
                    shadowColor: UIColor.black,
                    shadowOpacity: 0.28,
                    popupBlurStyle: .systemThinMaterialDark,
                    popupTint: UIColor(red: 0.12, green: 0.15, blue: 0.22, alpha: 0.48),
                    popupHighlight: UIColor(red: 0.70, green: 0.88, blue: 1.0, alpha: 0.34)
                )
            } else {
                return GlassPalette(
                    blurStyle: .systemUltraThinMaterialLight,
                    backdropTint: UIColor(red: 0.88, green: 0.92, blue: 0.98, alpha: 0.24),
                    keyFillTop: UIColor(white: 1.0, alpha: 0.72),
                    keyFillBottom: UIColor(white: 1.0, alpha: 0.36),
                    funcFillTop: UIColor(red: 0.82, green: 0.87, blue: 0.95, alpha: 0.52),
                    funcFillBottom: UIColor(red: 0.76, green: 0.82, blue: 0.92, alpha: 0.28),
                    accentFillTop: UIColor(red: 0.36, green: 0.64, blue: 0.98, alpha: 0.45),
                    accentFillBottom: UIColor(red: 0.25, green: 0.52, blue: 0.94, alpha: 0.26),
                    borderTop: UIColor(white: 1.0, alpha: 0.92),
                    borderBottom: UIColor(red: 0.55, green: 0.65, blue: 0.80, alpha: 0.22),
                    borderPressed: UIColor(red: 0.40, green: 0.72, blue: 1.0, alpha: 0.95),
                    glowColor: UIColor(red: 0.55, green: 0.80, blue: 1.0, alpha: 0.55),
                    textColor: UIColor(red: 0.08, green: 0.10, blue: 0.16, alpha: 0.94),
                    secondaryTextColor: UIColor(red: 0.14, green: 0.18, blue: 0.28, alpha: 0.48),
                    shadowColor: UIColor(red: 0.18, green: 0.25, blue: 0.38, alpha: 1.0),
                    shadowOpacity: 0.14,
                    popupBlurStyle: .systemThinMaterialLight,
                    popupTint: UIColor(white: 1.0, alpha: 0.64),
                    popupHighlight: UIColor(red: 0.35, green: 0.65, blue: 1.0, alpha: 0.28)
                )
            }

        case .obsidian:
            return GlassPalette(
                blurStyle: .systemUltraThinMaterialDark,
                backdropTint: UIColor(red: 0.02, green: 0.02, blue: 0.03, alpha: 0.56),
                keyFillTop: UIColor(white: 1.0, alpha: 0.12),
                keyFillBottom: UIColor(white: 1.0, alpha: 0.03),
                funcFillTop: UIColor(white: 1.0, alpha: 0.07),
                funcFillBottom: UIColor(white: 1.0, alpha: 0.02),
                accentFillTop: UIColor(white: 0.92, alpha: 0.32),
                accentFillBottom: UIColor(white: 0.75, alpha: 0.14),
                borderTop: UIColor(white: 1.0, alpha: 0.28),
                borderBottom: UIColor(white: 1.0, alpha: 0.06),
                borderPressed: UIColor(white: 1.0, alpha: 0.85),
                glowColor: UIColor(white: 0.96, alpha: 0.52),
                textColor: UIColor(white: 0.96, alpha: 0.95),
                secondaryTextColor: UIColor(white: 0.80, alpha: 0.45),
                shadowColor: UIColor.black,
                shadowOpacity: 0.42,
                popupBlurStyle: .systemThickMaterialDark,
                popupTint: UIColor(white: 0.06, alpha: 0.72),
                popupHighlight: UIColor(white: 1.0, alpha: 0.24)
            )

        case .aurora:
            if isDark {
                return GlassPalette(
                    blurStyle: .systemUltraThinMaterialDark,
                    backdropTint: UIColor(red: 0.06, green: 0.08, blue: 0.18, alpha: 0.38),
                    keyFillTop: UIColor(red: 0.56, green: 0.84, blue: 1.0, alpha: 0.19),
                    keyFillBottom: UIColor(red: 0.66, green: 0.52, blue: 0.98, alpha: 0.08),
                    funcFillTop: UIColor(red: 0.50, green: 0.46, blue: 0.92, alpha: 0.18),
                    funcFillBottom: UIColor(red: 0.36, green: 0.68, blue: 0.96, alpha: 0.07),
                    accentFillTop: UIColor(red: 0.46, green: 0.88, blue: 1.0, alpha: 0.45),
                    accentFillBottom: UIColor(red: 0.64, green: 0.50, blue: 1.0, alpha: 0.28),
                    borderTop: UIColor(red: 0.72, green: 0.94, blue: 1.0, alpha: 0.50),
                    borderBottom: UIColor(red: 0.74, green: 0.60, blue: 1.0, alpha: 0.16),
                    borderPressed: UIColor(red: 0.72, green: 0.96, blue: 1.0, alpha: 0.96),
                    glowColor: UIColor(red: 0.54, green: 0.88, blue: 1.0, alpha: 0.68),
                    textColor: UIColor(red: 0.96, green: 0.98, blue: 1.0, alpha: 0.98),
                    secondaryTextColor: UIColor(red: 0.78, green: 0.88, blue: 1.0, alpha: 0.55),
                    shadowColor: UIColor(red: 0.04, green: 0.06, blue: 0.18, alpha: 1.0),
                    shadowOpacity: 0.34,
                    popupBlurStyle: .systemThinMaterialDark,
                    popupTint: UIColor(red: 0.10, green: 0.12, blue: 0.26, alpha: 0.60),
                    popupHighlight: UIColor(red: 0.52, green: 0.86, blue: 1.0, alpha: 0.36)
                )
            } else {
                return GlassPalette(
                    blurStyle: .systemUltraThinMaterialLight,
                    backdropTint: UIColor(red: 0.86, green: 0.91, blue: 1.0, alpha: 0.30),
                    keyFillTop: UIColor(red: 0.95, green: 0.98, blue: 1.0, alpha: 0.72),
                    keyFillBottom: UIColor(red: 0.88, green: 0.86, blue: 1.0, alpha: 0.38),
                    funcFillTop: UIColor(red: 0.80, green: 0.86, blue: 0.98, alpha: 0.56),
                    funcFillBottom: UIColor(red: 0.84, green: 0.78, blue: 0.98, alpha: 0.32),
                    accentFillTop: UIColor(red: 0.42, green: 0.74, blue: 0.98, alpha: 0.48),
                    accentFillBottom: UIColor(red: 0.58, green: 0.48, blue: 0.96, alpha: 0.32),
                    borderTop: UIColor(white: 1.0, alpha: 0.94),
                    borderBottom: UIColor(red: 0.56, green: 0.58, blue: 0.92, alpha: 0.28),
                    borderPressed: UIColor(red: 0.46, green: 0.76, blue: 1.0, alpha: 0.96),
                    glowColor: UIColor(red: 0.54, green: 0.76, blue: 1.0, alpha: 0.58),
                    textColor: UIColor(red: 0.10, green: 0.12, blue: 0.24, alpha: 0.94),
                    secondaryTextColor: UIColor(red: 0.18, green: 0.22, blue: 0.40, alpha: 0.50),
                    shadowColor: UIColor(red: 0.20, green: 0.22, blue: 0.45, alpha: 1.0),
                    shadowOpacity: 0.16,
                    popupBlurStyle: .systemThinMaterialLight,
                    popupTint: UIColor(red: 0.94, green: 0.96, blue: 1.0, alpha: 0.72),
                    popupHighlight: UIColor(red: 0.46, green: 0.68, blue: 1.0, alpha: 0.30)
                )
            }

        case .warmPearl:
            if isDark {
                return GlassPalette(
                    blurStyle: .systemUltraThinMaterialDark,
                    backdropTint: UIColor(red: 0.12, green: 0.10, blue: 0.09, alpha: 0.36),
                    keyFillTop: UIColor(red: 1.0, green: 0.94, blue: 0.88, alpha: 0.18),
                    keyFillBottom: UIColor(red: 0.94, green: 0.84, blue: 0.74, alpha: 0.06),
                    funcFillTop: UIColor(red: 0.92, green: 0.82, blue: 0.72, alpha: 0.13),
                    funcFillBottom: UIColor(red: 0.82, green: 0.70, blue: 0.60, alpha: 0.04),
                    accentFillTop: UIColor(red: 0.98, green: 0.86, blue: 0.70, alpha: 0.40),
                    accentFillBottom: UIColor(red: 0.88, green: 0.72, blue: 0.56, alpha: 0.22),
                    borderTop: UIColor(red: 1.0, green: 0.96, blue: 0.90, alpha: 0.42),
                    borderBottom: UIColor(red: 1.0, green: 0.90, blue: 0.80, alpha: 0.10),
                    borderPressed: UIColor(red: 1.0, green: 0.92, blue: 0.80, alpha: 0.94),
                    glowColor: UIColor(red: 1.0, green: 0.88, blue: 0.72, alpha: 0.60),
                    textColor: UIColor(red: 0.99, green: 0.97, blue: 0.94, alpha: 0.96),
                    secondaryTextColor: UIColor(red: 0.92, green: 0.86, blue: 0.78, alpha: 0.52),
                    shadowColor: UIColor.black,
                    shadowOpacity: 0.32,
                    popupBlurStyle: .systemThinMaterialDark,
                    popupTint: UIColor(red: 0.18, green: 0.15, blue: 0.13, alpha: 0.64),
                    popupHighlight: UIColor(red: 0.98, green: 0.86, blue: 0.72, alpha: 0.32)
                )
            } else {
                return GlassPalette(
                    blurStyle: .systemUltraThinMaterialLight,
                    backdropTint: UIColor(red: 0.96, green: 0.93, blue: 0.89, alpha: 0.34),
                    keyFillTop: UIColor(red: 1.0, green: 0.99, blue: 0.97, alpha: 0.78),
                    keyFillBottom: UIColor(red: 0.96, green: 0.92, blue: 0.87, alpha: 0.42),
                    funcFillTop: UIColor(red: 0.92, green: 0.87, blue: 0.81, alpha: 0.58),
                    funcFillBottom: UIColor(red: 0.87, green: 0.81, blue: 0.75, alpha: 0.32),
                    accentFillTop: UIColor(red: 0.86, green: 0.68, blue: 0.50, alpha: 0.44),
                    accentFillBottom: UIColor(red: 0.76, green: 0.58, blue: 0.42, alpha: 0.26),
                    borderTop: UIColor(white: 1.0, alpha: 0.95),
                    borderBottom: UIColor(red: 0.74, green: 0.65, blue: 0.56, alpha: 0.24),
                    borderPressed: UIColor(red: 0.88, green: 0.70, blue: 0.52, alpha: 0.94),
                    glowColor: UIColor(red: 0.98, green: 0.82, blue: 0.62, alpha: 0.56),
                    textColor: UIColor(red: 0.18, green: 0.14, blue: 0.11, alpha: 0.94),
                    secondaryTextColor: UIColor(red: 0.28, green: 0.22, blue: 0.18, alpha: 0.50),
                    shadowColor: UIColor(red: 0.35, green: 0.26, blue: 0.18, alpha: 1.0),
                    shadowOpacity: 0.14,
                    popupBlurStyle: .systemThinMaterialLight,
                    popupTint: UIColor(red: 0.99, green: 0.96, blue: 0.92, alpha: 0.76),
                    popupHighlight: UIColor(red: 0.86, green: 0.68, blue: 0.50, alpha: 0.28)
                )
            }
        }
    }
}

struct GlassPalette {
    let blurStyle: UIBlurEffect.Style
    let backdropTint: UIColor
    let keyFillTop: UIColor
    let keyFillBottom: UIColor
    let funcFillTop: UIColor
    let funcFillBottom: UIColor
    let accentFillTop: UIColor
    let accentFillBottom: UIColor
    let borderTop: UIColor
    let borderBottom: UIColor
    let borderPressed: UIColor
    let glowColor: UIColor
    let textColor: UIColor
    let secondaryTextColor: UIColor
    let shadowColor: UIColor
    let shadowOpacity: Float
    let popupBlurStyle: UIBlurEffect.Style
    let popupTint: UIColor
    let popupHighlight: UIColor
}
