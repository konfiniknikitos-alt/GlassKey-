import UIKit

enum KeyboardLanguage: String {
    case russian = "ru"
    case english = "en"

    private static let storageKey = "com.glasskey.selectedLanguage"

    static var saved: KeyboardLanguage {
        get {
            guard let raw = UserDefaults.standard.string(forKey: storageKey),
                  let lang = KeyboardLanguage(rawValue: raw) else {
                return .russian
            }
            return lang
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: storageKey)
        }
    }

    var toggled: KeyboardLanguage {
        self == .russian ? .english : .russian
    }

    var switchBadge: String {
        self == .russian ? "EN" : "RU"
    }

    var spaceTitle: String {
        self == .russian ? "пробел" : "space"
    }

    var lettersModeTitle: String {
        self == .russian ? "АБВ" : "ABC"
    }
}

enum KeyboardMode {
    case letters
    case numbers
    case symbols
}

enum ShiftState {
    case off
    case once
    case capsLock

    var isUppercased: Bool {
        self != .off
    }
}

enum KeyAction: Equatable {
    case character(String)
    case shift
    case backspace
    case modeNumbers
    case modeLetters
    case modeSymbols
    case languageSwitch
    case space
    case returnKey
}

struct KeySpec {
    let label: String
    let iconName: String?
    let action: KeyAction
    let weight: CGFloat
    let isFunction: Bool
    let isAccent: Bool
    let alternates: [String]
    let showsAltHint: Bool

    init(
        label: String,
        iconName: String? = nil,
        action: KeyAction,
        weight: CGFloat = 1.0,
        isFunction: Bool = false,
        isAccent: Bool = false,
        alternates: [String] = [],
        showsAltHint: Bool = false
    ) {
        self.label = label
        self.iconName = iconName
        self.action = action
        self.weight = weight
        self.isFunction = isFunction
        self.isAccent = isAccent
        self.alternates = alternates
        self.showsAltHint = showsAltHint
    }
}

struct KeyRowSpec {
    let keys: [KeySpec]
    let horizontalInsetFraction: CGFloat

    init(keys: [KeySpec], horizontalInsetFraction: CGFloat = 0.0) {
        self.keys = keys
        self.horizontalInsetFraction = horizontalInsetFraction
    }
}

enum KeyboardLayoutBuilder {
    private static let alternatesMap: [String: [String]] = [
        // Russian
        "е": ["е", "ё"],
        "ь": ["ь", "ъ"],
        "и": ["и", "й"],
        // English
        "a": ["a", "à", "á", "â", "ä", "æ"],
        "e": ["e", "è", "é", "ê", "ë"],
        "i": ["i", "ì", "í", "î", "ï"],
        "o": ["o", "ò", "ó", "ô", "ö", "ø"],
        "u": ["u", "ù", "ú", "û", "ü"],
        "n": ["n", "ñ"],
        "c": ["c", "ç"],
        "s": ["s", "ß"],
        // Punctuation & numbers
        ".": [".", ",", "?", "!", "…"],
        "-": ["-", "—", "–", "•"],
        "\"": ["\"", "«", "»", "„", "“"],
        "'": ["'", "’", "‘", "`"],
        "₽": ["₽", "$", "€", "£", "¥"],
        "$": ["$", "₽", "€", "£", "¥"],
        "0": ["0", "°"],
        "?": ["?", "¿"],
        "!": ["!", "¡"],
        "%": ["%", "‰"],
        "=": ["=", "≈", "≠"]
    ]

    private static let hintedKeys: Set<String> = ["е", "ь", "."]

    static func rows(
        language: KeyboardLanguage,
        mode: KeyboardMode,
        shift: ShiftState,
        returnTitle: String,
        needsSystemGlobe: Bool
    ) -> [KeyRowSpec] {
        switch mode {
        case .letters:
            return letterRows(
                language: language,
                shift: shift,
                returnTitle: returnTitle,
                needsSystemGlobe: needsSystemGlobe
            )
        case .numbers:
            return numberRows(
                language: language,
                returnTitle: returnTitle,
                needsSystemGlobe: needsSystemGlobe
            )
        case .symbols:
            return symbolRows(
                language: language,
                returnTitle: returnTitle,
                needsSystemGlobe: needsSystemGlobe
            )
        }
    }

    private static func makeCharKey(_ raw: String, uppercased: Bool, weight: CGFloat = 1.0) -> KeySpec {
        let display = uppercased ? raw.uppercased() : raw
        let baseAlts = alternatesMap[raw] ?? []
        let alts = uppercased ? baseAlts.map { $0.uppercased() } : baseAlts
        return KeySpec(
            label: display,
            action: .character(display),
            weight: weight,
            isFunction: false,
            alternates: alts,
            showsAltHint: hintedKeys.contains(raw)
        )
    }

    private static func shiftKey(state: ShiftState, weight: CGFloat) -> KeySpec {
        let icon: String
        switch state {
        case .off: icon = "shift"
        case .once: icon = "shift.fill"
        case .capsLock: icon = "capslock.fill"
        }
        return KeySpec(
            label: "",
            iconName: icon,
            action: .shift,
            weight: weight,
            isFunction: true,
            isAccent: state != .off
        )
    }

    private static func backspaceKey(weight: CGFloat) -> KeySpec {
        KeySpec(
            label: "",
            iconName: "delete.left",
            action: .backspace,
            weight: weight,
            isFunction: true
        )
    }

    private static func bottomRow(
        leftModeKey: KeySpec,
        language: KeyboardLanguage,
        returnTitle: String,
        needsSystemGlobe: Bool
    ) -> KeyRowSpec {
        let langKey = KeySpec(
            label: needsSystemGlobe ? "" : language.switchBadge,
            iconName: needsSystemGlobe ? "globe" : nil,
            action: .languageSwitch,
            weight: 1.15,
            isFunction: true
        )
        let spaceKey = KeySpec(
            label: language.spaceTitle,
            action: .space,
            weight: 4.55,
            isFunction: false
        )
        let periodKey = makeCharKey(".", uppercased: false, weight: 0.95)
        let returnKey = KeySpec(
            label: returnTitle,
            iconName: returnTitle.isEmpty ? "return" : nil,
            action: .returnKey,
            weight: 1.95,
            isFunction: true,
            isAccent: true
        )
        return KeyRowSpec(keys: [leftModeKey, langKey, spaceKey, periodKey, returnKey])
    }

    private static func letterRows(
        language: KeyboardLanguage,
        shift: ShiftState,
        returnTitle: String,
        needsSystemGlobe: Bool
    ) -> [KeyRowSpec] {
        let upper = shift.isUppercased
        let numbersKey = KeySpec(
            label: "123",
            action: .modeNumbers,
            weight: 1.40,
            isFunction: true,
            showsAltHint: true
        )

        switch language {
        case .russian:
            let r1 = ["й", "ц", "у", "к", "е", "н", "г", "ш", "щ", "з", "х"]
                .map { makeCharKey($0, uppercased: upper) }
            let r2 = ["ф", "ы", "в", "а", "п", "р", "о", "л", "д", "ж", "э"]
                .map { makeCharKey($0, uppercased: upper) }
            let r3Letters = ["я", "ч", "с", "м", "и", "т", "ь", "б", "ю"]
                .map { makeCharKey($0, uppercased: upper) }
            let r3 = [shiftKey(state: shift, weight: 1.32)] + r3Letters + [backspaceKey(weight: 1.32)]
            let r4 = bottomRow(
                leftModeKey: numbersKey,
                language: language,
                returnTitle: returnTitle,
                needsSystemGlobe: needsSystemGlobe
            )
            return [
                KeyRowSpec(keys: r1),
                KeyRowSpec(keys: r2),
                KeyRowSpec(keys: r3),
                r4
            ]

        case .english:
            let r1 = ["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"]
                .map { makeCharKey($0, uppercased: upper) }
            let r2 = ["a", "s", "d", "f", "g", "h", "j", "k", "l"]
                .map { makeCharKey($0, uppercased: upper) }
            let r3Letters = ["z", "x", "c", "v", "b", "n", "m"]
                .map { makeCharKey($0, uppercased: upper) }
            let r3 = [shiftKey(state: shift, weight: 1.42)] + r3Letters + [backspaceKey(weight: 1.42)]
            let r4 = bottomRow(
                leftModeKey: numbersKey,
                language: language,
                returnTitle: returnTitle,
                needsSystemGlobe: needsSystemGlobe
            )
            return [
                KeyRowSpec(keys: r1),
                KeyRowSpec(keys: r2, horizontalInsetFraction: 0.048),
                KeyRowSpec(keys: r3),
                r4
            ]
        }
    }

    private static func numberRows(
        language: KeyboardLanguage,
        returnTitle: String,
        needsSystemGlobe: Bool
    ) -> [KeyRowSpec] {
        let currency = language == .russian ? "₽" : "$"
        let r1 = ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"]
            .map { makeCharKey($0, uppercased: false) }
        let r2 = ["-", "/", ":", ";", "(", ")", currency, "&", "@", "\""]
            .map { makeCharKey($0, uppercased: false) }
        let symKey = KeySpec(label: "#+=", action: .modeSymbols, weight: 1.42, isFunction: true)
        let r3Mid = [".", ",", "?", "!", "'"]
            .map { makeCharKey($0, uppercased: false, weight: 1.38) }
        let r3 = [symKey] + r3Mid + [backspaceKey(weight: 1.42)]
        let lettersKey = KeySpec(
            label: language.lettersModeTitle,
            action: .modeLetters,
            weight: 1.40,
            isFunction: true,
            showsAltHint: true
        )
        let r4 = bottomRow(
            leftModeKey: lettersKey,
            language: language,
            returnTitle: returnTitle,
            needsSystemGlobe: needsSystemGlobe
        )
        return [
            KeyRowSpec(keys: r1),
            KeyRowSpec(keys: r2),
            KeyRowSpec(keys: r3),
            r4
        ]
    }

    private static func symbolRows(
        language: KeyboardLanguage,
        returnTitle: String,
        needsSystemGlobe: Bool
    ) -> [KeyRowSpec] {
        let r1 = ["[", "]", "{", "}", "#", "%", "^", "*", "+", "="]
            .map { makeCharKey($0, uppercased: false) }
        let r2 = ["_", "\\", "|", "~", "<", ">", "€", "£", "¥", "•"]
            .map { makeCharKey($0, uppercased: false) }
        let numKey = KeySpec(label: "123", action: .modeNumbers, weight: 1.42, isFunction: true)
        let r3Mid = [".", ",", "?", "!", "'"]
            .map { makeCharKey($0, uppercased: false, weight: 1.38) }
        let r3 = [numKey] + r3Mid + [backspaceKey(weight: 1.42)]
        let lettersKey = KeySpec(
            label: language.lettersModeTitle,
            action: .modeLetters,
            weight: 1.40,
            isFunction: true,
            showsAltHint: true
        )
        let r4 = bottomRow(
            leftModeKey: lettersKey,
            language: language,
            returnTitle: returnTitle,
            needsSystemGlobe: needsSystemGlobe
        )
        return [
            KeyRowSpec(keys: r1),
            KeyRowSpec(keys: r2),
            KeyRowSpec(keys: r3),
            r4
        ]
    }
}
