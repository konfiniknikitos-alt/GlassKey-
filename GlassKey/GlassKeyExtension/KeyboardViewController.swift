import UIKit

final class KeyboardViewController: UIInputViewController {
    private var theme: GlassTheme = GlassTheme.saved
    private var language: KeyboardLanguage = KeyboardLanguage.saved
    private var mode: KeyboardMode = .letters
    private var shiftState: ShiftState = .once

    private let backdropTintView = UIView()
    private let topEdgeHighlight = CAGradientLayer()
    private let keysContainer = UIView()
    private var rowButtons: [[GlassKeyButton]] = []
    private var currentRowSpecs: [KeyRowSpec] = []
    private var heightConstraint: NSLayoutConstraint?

    // Long-press & popup state
    private var longPressTimer: Timer?
    private weak var longPressButton: GlassKeyButton?
    private var activePopup: GlassPopupView?
    private var didTriggerLongPress = false

    // Backspace repeat state
    private var backspaceDelayTimer: Timer?
    private var backspaceRepeatTimer: Timer?
    private var backspaceRepeatCount = 0

    // Spacebar cursor trackpad & double-space period
    private var spaceTouchStartX: CGFloat = 0
    private var spaceLastCursorX: CGFloat = 0
    private var isSpaceTrackpadActive = false
    private var lastSpaceTapDate: Date?

    // Shift double-tap for Caps Lock
    private var lastShiftTapDate: Date?

    private var isDarkAppearance: Bool {
        if traitCollection.userInterfaceStyle == .dark {
            return true
        }
        if textDocumentProxy.keyboardAppearance == .dark {
            return true
        }
        return false
    }

    private var currentPalette: GlassPalette {
        theme.palette(isDark: isDarkAppearance)
    }

    private var keyboardHeight: CGFloat {
        let isLandscape = view.bounds.width > view.bounds.height && view.bounds.width > 480
        return isLandscape ? 174 : 222
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = .clear
        view.isMultipleTouchEnabled = true
        inputView?.allowsSelfSizing = true

        backdropTintView.isUserInteractionEnabled = false
        view.addSubview(backdropTintView)

        topEdgeHighlight.startPoint = CGPoint(x: 0.0, y: 0.5)
        topEdgeHighlight.endPoint = CGPoint(x: 1.0, y: 0.5)
        topEdgeHighlight.locations = [0.0, 0.25, 0.5, 0.75, 1.0]
        backdropTintView.layer.addSublayer(topEdgeHighlight)

        keysContainer.backgroundColor = .clear
        keysContainer.isMultipleTouchEnabled = true
        view.addSubview(keysContainer)

        let hc = view.heightAnchor.constraint(equalToConstant: 222)
        hc.priority = UILayoutPriority(999)
        hc.isActive = true
        heightConstraint = hc

        applyBackdropPalette()
        updateAutoShift()
        rebuildKeyboard()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateHeightConstraint()
        applyBackdropPalette()
        updateAutoShift()
        rebuildKeyboard()
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        updateHeightConstraint()
        backdropTintView.frame = view.bounds

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        topEdgeHighlight.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 0.75)
        CATransaction.commit()

        let safeBottom = view.safeAreaInsets.bottom
        let topPad: CGFloat = 7
        let bottomPad: CGFloat = max(4, safeBottom > 0 ? 2 : 6)
        let sidePad: CGFloat = 4
        keysContainer.frame = CGRect(
            x: sidePad,
            y: topPad,
            width: max(0, view.bounds.width - sidePad * 2),
            height: max(0, view.bounds.height - topPad - bottomPad)
        )
        layoutKeyRows()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        if previousTraitCollection?.userInterfaceStyle != traitCollection.userInterfaceStyle {
            refreshThemeVisuals()
        }
    }

    override func textDidChange(_ textInput: UITextInput?) {
        super.textDidChange(textInput)
        refreshThemeVisuals()
        let previousShift = shiftState
        updateAutoShift()
        if previousShift != shiftState && mode == .letters {
            rebuildKeyboard()
        }
    }

    // MARK: - Layout & Rendering

    private func updateHeightConstraint() {
        let target = keyboardHeight
        if heightConstraint?.constant != target {
            heightConstraint?.constant = target
        }
    }

    private func applyBackdropPalette() {
        let palette = currentPalette
        backdropTintView.backgroundColor = palette.backdropTint
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        topEdgeHighlight.colors = [
            UIColor.clear.cgColor,
            palette.borderTop.withAlphaComponent(0.35).cgColor,
            palette.borderTop.withAlphaComponent(0.75).cgColor,
            palette.borderTop.withAlphaComponent(0.35).cgColor,
            UIColor.clear.cgColor
        ]
        CATransaction.commit()
    }

    private func refreshThemeVisuals() {
        let palette = currentPalette
        applyBackdropPalette()
        for row in rowButtons {
            for btn in row {
                btn.apply(palette: palette)
            }
        }
    }

    private func rebuildKeyboard() {
        dismissPopup()
        cancelLongPress()
        stopBackspaceTimers()

        for row in rowButtons {
            for btn in row {
                btn.removeFromSuperview()
            }
        }
        rowButtons.removeAll()

        let palette = currentPalette
        currentRowSpecs = KeyboardLayoutBuilder.rows(
            language: language,
            mode: mode,
            shift: shiftState,
            returnTitle: localizedReturnTitle(),
            needsSystemGlobe: needsInputModeSwitchKey
        )

        for rowSpec in currentRowSpecs {
            var buttons: [GlassKeyButton] = []
            for keySpec in rowSpec.keys {
                let button = GlassKeyButton(spec: keySpec, palette: palette)
                button.delegate = self
                keysContainer.addSubview(button)
                buttons.append(button)
            }
            rowButtons.append(buttons)
        }

        layoutKeyRows()
    }

    private func layoutKeyRows() {
        let containerSize = keysContainer.bounds.size
        guard containerSize.width > 10, containerSize.height > 10, !rowButtons.isEmpty else { return }

        let rowCount = CGFloat(rowButtons.count)
        let rowSpacing: CGFloat = containerSize.height < 180 ? 6.0 : 8.5
        let keySpacing: CGFloat = (language == .russian && mode == .letters) ? 3.5 : 5.0

        let totalRowSpacing = rowSpacing * (rowCount - 1)
        let rowHeight = floor((containerSize.height - totalRowSpacing) / rowCount)

        for (rowIndex, buttons) in rowButtons.enumerated() {
            guard rowIndex < currentRowSpecs.count, !buttons.isEmpty else { continue }
            let rowSpec = currentRowSpecs[rowIndex]
            let inset = containerSize.width * rowSpec.horizontalInsetFraction
            let availableWidth = containerSize.width - inset * 2
            let totalWeight = rowSpec.keys.reduce(CGFloat(0)) { $0 + $1.weight }
            let totalKeySpacing = keySpacing * CGFloat(buttons.count - 1)
            let unitWidth = (availableWidth - totalKeySpacing) / max(totalWeight, 1)

            let y = CGFloat(rowIndex) * (rowHeight + rowSpacing)
            var x = inset

            for (idx, button) in buttons.enumerated() {
                let w = unitWidth * rowSpec.keys[idx].weight
                button.frame = CGRect(x: x, y: y, width: max(1, w), height: rowHeight)
                x += w + keySpacing
            }
        }
    }

    private func localizedReturnTitle() -> String {
        switch textDocumentProxy.returnKeyType ?? .default {
        case .search, .google, .yahoo:
            return language == .russian ? "Найти" : "Search"
        case .send:
            return language == .russian ? "Отпр." : "Send"
        case .go:
            return language == .russian ? "Перейти" : "Go"
        case .done:
            return language == .russian ? "Готово" : "Done"
        case .next:
            return language == .russian ? "Далее" : "Next"
        case .join:
            return language == .russian ? "Войти" : "Join"
        default:
            return ""
        }
    }

    // MARK: - Auto-Shift Logic

    private func updateAutoShift() {
        guard shiftState != .capsLock else { return }
        if textDocumentProxy.autocapitalizationType == .none {
            shiftState = .off
            return
        }
        if textDocumentProxy.autocapitalizationType == .allCharacters {
            shiftState = .once
            return
        }

        let before = textDocumentProxy.documentContextBeforeInput ?? ""
        if before.isEmpty || before.hasSuffix("\n") {
            shiftState = .once
        } else if before.hasSuffix(". ") || before.hasSuffix("! ") || before.hasSuffix("? ") {
            shiftState = .once
        } else if textDocumentProxy.autocapitalizationType == .words && before.hasSuffix(" ") {
            shiftState = .once
        } else {
            shiftState = .off
        }
    }

    // MARK: - Actions

    private func insertText(_ text: String) {
        textDocumentProxy.insertText(text)
        lastSpaceTapDate = nil

        if mode == .letters && shiftState == .once {
            shiftState = .off
            rebuildKeyboard()
        } else if mode != .letters && (text == "." || text == "!" || text == "?") {
            // Keep numbers/symbols mode until user taps space or ABC
        }
    }

    private func handleSpaceTap() {
        let now = Date()
        if let last = lastSpaceTapDate,
           now.timeIntervalSince(last) <= 0.34,
           let before = textDocumentProxy.documentContextBeforeInput,
           before.count >= 2,
           before.hasSuffix(" ") {
            let prevIndex = before.index(before.endIndex, offsetBy: -2)
            let prevChar = before[prevIndex]
            if prevChar.isLetter || prevChar.isNumber {
                textDocumentProxy.deleteBackward()
                textDocumentProxy.insertText(". ")
                lastSpaceTapDate = nil
                if mode != .letters {
                    mode = .letters
                }
                updateAutoShift()
                rebuildKeyboard()
                return
            }
        }

        textDocumentProxy.insertText(" ")
        lastSpaceTapDate = now

        if mode != .letters {
            mode = .letters
            updateAutoShift()
            rebuildKeyboard()
        } else {
            let oldShift = shiftState
            updateAutoShift()
            if oldShift != shiftState {
                rebuildKeyboard()
            }
        }
    }

    private func handleShiftTap() {
        let now = Date()
        if let last = lastShiftTapDate, now.timeIntervalSince(last) <= 0.32 {
            shiftState = (shiftState == .capsLock) ? .off : .capsLock
            lastShiftTapDate = nil
        } else {
            switch shiftState {
            case .off:
                shiftState = .once
            case .once, .capsLock:
                shiftState = .off
            }
            lastShiftTapDate = now
        }
        rebuildKeyboard()
    }

    private func performBackspace() {
        textDocumentProxy.deleteBackward()
        lastSpaceTapDate = nil
        if mode == .letters {
            let prev = shiftState
            updateAutoShift()
            if prev != shiftState {
                rebuildKeyboard()
            }
        }
    }

    private func handleReturnTap() {
        textDocumentProxy.insertText("\n")
        lastSpaceTapDate = nil
        if mode != .letters {
            mode = .letters
        }
        updateAutoShift()
        rebuildKeyboard()
    }

    private func handleLanguageToggle() {
        language = language.toggled
        KeyboardLanguage.saved = language
        if mode != .letters {
            mode = .letters
        }
        updateAutoShift()
        rebuildKeyboard()
    }

    // MARK: - Timers & Popups

    private func cancelLongPress() {
        longPressTimer?.invalidate()
        longPressTimer = nil
        longPressButton = nil
    }

    private func startBackspaceTimers() {
        stopBackspaceTimers()
        backspaceRepeatCount = 0
        backspaceDelayTimer = Timer.scheduledTimer(withTimeInterval: 0.36, repeats: false) { [weak self] _ in
            self?.beginBackspaceRepeat(interval: 0.095)
        }
    }

    private func beginBackspaceRepeat(interval: TimeInterval) {
        backspaceRepeatTimer?.invalidate()
        backspaceRepeatTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.backspaceRepeatCount += 1
            self.textDocumentProxy.deleteBackward()
            if self.backspaceRepeatCount == 12 {
                self.beginBackspaceRepeat(interval: 0.048)
            }
        }
    }

    private func stopBackspaceTimers() {
        backspaceDelayTimer?.invalidate()
        backspaceDelayTimer = nil
        backspaceRepeatTimer?.invalidate()
        backspaceRepeatTimer = nil
        backspaceRepeatCount = 0
    }

    private func showPopup(_ content: GlassPopupContent, anchoredTo button: GlassKeyButton) {
        dismissPopup()
        let popup = GlassPopupView(content: content, palette: currentPalette)
        let size = popup.idealSize()
        let buttonFrameInView = button.convert(button.bounds, to: view)

        var x = buttonFrameInView.midX - size.width * 0.5
        let horizontalMargin: CGFloat = 6
        x = max(horizontalMargin, min(x, view.bounds.width - size.width - horizontalMargin))

        var y = buttonFrameInView.minY - size.height - 8
        if y < 4 {
            y = 4
        }

        popup.frame = CGRect(x: x, y: y, width: size.width, height: size.height)
        view.addSubview(popup)
        popup.animateIn()
        activePopup = popup
    }

    private func dismissPopup() {
        activePopup?.removeFromSuperview()
        activePopup = nil
    }
}

// MARK: - GlassKeyButtonDelegate

extension KeyboardViewController: GlassKeyButtonDelegate {
    func keyButtonDidTouchDown(_ button: GlassKeyButton, at pointInButton: CGPoint, touch: UITouch) {
        didTriggerLongPress = false

        switch button.spec.action {
        case .backspace:
            performBackspace()
            startBackspaceTimers()

        case .space:
            let pt = touch.location(in: view)
            spaceTouchStartX = pt.x
            spaceLastCursorX = pt.x
            isSpaceTrackpadActive = false

        case .character:
            if !button.spec.alternates.isEmpty {
                cancelLongPress()
                longPressButton = button
                longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.34, repeats: false) { [weak self] _ in
                    guard let self = self, let target = self.longPressButton else { return }
                    self.didTriggerLongPress = true
                    self.showPopup(.characters(target.spec.alternates), anchoredTo: target)
                }
            }

        case .modeNumbers, .modeLetters:
            // Long-press on 123 / ABC opens the hidden Liquid Glass theme switcher
            cancelLongPress()
            longPressButton = button
            longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.38, repeats: false) { [weak self] _ in
                guard let self = self, let target = self.longPressButton else { return }
                self.didTriggerLongPress = true
                self.showPopup(.themes(GlassTheme.allCases, current: self.theme), anchoredTo: target)
            }

        case .languageSwitch:
            // Long-press on RU/EN switches to the next iOS system keyboard (Emoji / Apple)
            cancelLongPress()
            longPressButton = button
            longPressTimer = Timer.scheduledTimer(withTimeInterval: 0.42, repeats: false) { [weak self] _ in
                guard let self = self else { return }
                self.didTriggerLongPress = true
                self.advanceToNextInputMode()
            }

        default:
            break
        }
    }

    func keyButtonDidMoveTouch(_ button: GlassKeyButton, touch: UITouch) {
        let ptInView = touch.location(in: view)

        if button.spec.action == .space {
            let totalDelta = abs(ptInView.x - spaceTouchStartX)
            if !isSpaceTrackpadActive && totalDelta > 11 {
                isSpaceTrackpadActive = true
                button.updateSpaceTrackpadVisual(active: true)
                spaceLastCursorX = ptInView.x
            }
            if isSpaceTrackpadActive {
                let step: CGFloat = 9.0
                let delta = ptInView.x - spaceLastCursorX
                if abs(delta) >= step {
                    let steps = Int(delta / step)
                    textDocumentProxy.adjustTextPosition(byCharacterOffset: steps)
                    spaceLastCursorX += CGFloat(steps) * step
                }
            }
            return
        }

        if let popup = activePopup {
            popup.updateSelection(forPointInSuperview: ptInView)
        }
    }

    func keyButtonDidTouchUp(_ button: GlassKeyButton, touch: UITouch) {
        if longPressButton === button {
            cancelLongPress()
        }

        if button.spec.action == .backspace {
            stopBackspaceTimers()
            if mode == .letters {
                let prev = shiftState
                updateAutoShift()
                if prev != shiftState {
                    rebuildKeyboard()
                }
            }
            return
        }

        if button.spec.action == .space {
            if isSpaceTrackpadActive {
                isSpaceTrackpadActive = false
                button.updateSpaceTrackpadVisual(active: false)
            } else {
                handleSpaceTap()
            }
            return
        }

        if didTriggerLongPress {
            didTriggerLongPress = false
            if let popup = activePopup {
                switch popup.content {
                case .characters:
                    if let ch = popup.selectedCharacter {
                        insertText(ch)
                    }
                case .themes:
                    if let chosen = popup.selectedTheme {
                        theme = chosen
                        GlassTheme.saved = chosen
                        refreshThemeVisuals()
                    }
                }
                dismissPopup()
            }
            return
        }

        switch button.spec.action {
        case .character(let text):
            insertText(text)
        case .shift:
            handleShiftTap()
        case .modeNumbers:
            mode = .numbers
            rebuildKeyboard()
        case .modeLetters:
            mode = .letters
            updateAutoShift()
            rebuildKeyboard()
        case .modeSymbols:
            mode = .symbols
            rebuildKeyboard()
        case .languageSwitch:
            handleLanguageToggle()
        case .returnKey:
            handleReturnTap()
        case .backspace, .space:
            break
        }
    }

    func keyButtonDidCancelTouch(_ button: GlassKeyButton, touch: UITouch) {
        if longPressButton === button {
            cancelLongPress()
        }
        if button.spec.action == .backspace {
            stopBackspaceTimers()
        }
        if button.spec.action == .space && isSpaceTrackpadActive {
            isSpaceTrackpadActive = false
            button.updateSpaceTrackpadVisual(active: false)
        }
        didTriggerLongPress = false
        dismissPopup()
    }
}
