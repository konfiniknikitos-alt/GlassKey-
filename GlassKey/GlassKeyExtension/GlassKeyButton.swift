import UIKit

protocol GlassKeyButtonDelegate: AnyObject {
    func keyButtonDidTouchDown(_ button: GlassKeyButton, at pointInButton: CGPoint, touch: UITouch)
    func keyButtonDidMoveTouch(_ button: GlassKeyButton, touch: UITouch)
    func keyButtonDidTouchUp(_ button: GlassKeyButton, touch: UITouch)
    func keyButtonDidCancelTouch(_ button: GlassKeyButton, touch: UITouch)
}

final class GlassKeyButton: UIView {
    let spec: KeySpec
    weak var delegate: GlassKeyButtonDelegate?

    private var palette: GlassPalette
    private var isKeyPressed = false
    private var activeTouch: UITouch?

    private let shadowView = UIView()
    private let glassBody = UIView()
    private let blurView = UIVisualEffectView(effect: nil)
    private let surfaceGradient = CAGradientLayer()
    private let refractionLayer = CAGradientLayer()
    private let topSpecularLine = CAGradientLayer()
    private let bloomLayer = CAGradientLayer()
    private let borderLayer = CAGradientLayer()
    private let borderMask = CAShapeLayer()
    private let titleLabel = UILabel()
    private let iconView = UIImageView()
    private let altDotView = UIView()

    private let cornerRadiusValue: CGFloat = 9.5

    init(spec: KeySpec, palette: GlassPalette) {
        self.spec = spec
        self.palette = palette
        super.init(frame: .zero)
        setupView()
        apply(palette: palette)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupView() {
        isMultipleTouchEnabled = false
        backgroundColor = .clear

        // Shadow container
        shadowView.backgroundColor = .clear
        shadowView.isUserInteractionEnabled = false
        shadowView.layer.shadowOffset = CGSize(width: 0, height: 2.5)
        shadowView.layer.shadowRadius = 4.5
        addSubview(shadowView)

        // Glass body with continuous Apple squircle corners
        glassBody.isUserInteractionEnabled = false
        glassBody.clipsToBounds = true
        glassBody.layer.cornerRadius = cornerRadiusValue
        glassBody.layer.cornerCurve = .continuous
        shadowView.addSubview(glassBody)

        // Real frosted glass blur
        blurView.isUserInteractionEnabled = false
        glassBody.addSubview(blurView)

        // Vertical liquid glass gradient fill
        surfaceGradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        surfaceGradient.endPoint = CGPoint(x: 0.5, y: 1.0)
        glassBody.layer.addSublayer(surfaceGradient)

        // Subtle diagonal optical refraction sheen
        refractionLayer.startPoint = CGPoint(x: 0.0, y: 0.0)
        refractionLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        refractionLayer.locations = [0.0, 0.42, 0.58, 1.0]
        glassBody.layer.addSublayer(refractionLayer)

        // Crisp 1pt top specular highlight
        topSpecularLine.startPoint = CGPoint(x: 0.0, y: 0.5)
        topSpecularLine.endPoint = CGPoint(x: 1.0, y: 0.5)
        topSpecularLine.locations = [0.0, 0.18, 0.5, 0.82, 1.0]
        glassBody.layer.addSublayer(topSpecularLine)

        // Radial specular bloom triggered on touch (visual feedback without haptics)
        bloomLayer.type = .radial
        bloomLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
        bloomLayer.endPoint = CGPoint(x: 1.25, y: 1.25)
        bloomLayer.opacity = 0.0
        glassBody.layer.addSublayer(bloomLayer)

        // Luminous glass rim border (bright top edge, soft bottom edge)
        borderLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        borderLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        borderMask.fillColor = UIColor.clear.cgColor
        borderMask.strokeColor = UIColor.white.cgColor
        borderMask.lineWidth = 1.0
        borderLayer.mask = borderMask
        glassBody.layer.addSublayer(borderLayer)

        // Label
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.72
        titleLabel.isUserInteractionEnabled = false
        titleLabel.text = spec.label
        glassBody.addSubview(titleLabel)

        // SF Symbol icon (for Shift, Backspace, Return, Globe)
        iconView.contentMode = .scaleAspectFit
        iconView.isUserInteractionEnabled = false
        if let iconName = spec.iconName {
            let weight: UIImage.SymbolWeight = spec.action == .shift && spec.isAccent ? .medium : .regular
            let pointSize: CGFloat = spec.action == .languageSwitch ? 17 : 18
            let config = UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight)
            iconView.image = UIImage(systemName: iconName, withConfiguration: config)
            iconView.isHidden = false
            titleLabel.isHidden = !spec.label.isEmpty ? false : true
        } else {
            iconView.isHidden = true
        }
        glassBody.addSubview(iconView)

        // Subtle crystal dot hinting long-press alternates / theme picker
        altDotView.isUserInteractionEnabled = false
        altDotView.layer.cornerRadius = 1.5
        altDotView.isHidden = !spec.showsAltHint
        glassBody.addSubview(altDotView)

        configureFont()
    }

    private func configureFont() {
        switch spec.action {
        case .character:
            titleLabel.font = .systemFont(ofSize: 21, weight: .light)
        case .space:
            titleLabel.font = .systemFont(ofSize: 13.5, weight: .regular)
        case .modeNumbers, .modeLetters, .modeSymbols, .languageSwitch:
            titleLabel.font = .systemFont(ofSize: 14.5, weight: .medium)
        case .returnKey:
            titleLabel.font = .systemFont(ofSize: 14.5, weight: .medium)
        default:
            titleLabel.font = .systemFont(ofSize: 16, weight: .regular)
        }
    }

    func apply(palette: GlassPalette) {
        self.palette = palette

        blurView.effect = UIBlurEffect(style: palette.blurStyle)

        let topColor: UIColor
        let bottomColor: UIColor
        if spec.isAccent {
            topColor = palette.accentFillTop
            bottomColor = palette.accentFillBottom
        } else if spec.isFunction {
            topColor = palette.funcFillTop
            bottomColor = palette.funcFillBottom
        } else {
            topColor = palette.keyFillTop
            bottomColor = palette.keyFillBottom
        }

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        surfaceGradient.colors = [topColor.cgColor, bottomColor.cgColor]

        refractionLayer.colors = [
            UIColor.white.withAlphaComponent(0.14).cgColor,
            UIColor.white.withAlphaComponent(0.02).cgColor,
            UIColor.clear.cgColor,
            UIColor.white.withAlphaComponent(0.06).cgColor
        ]

        topSpecularLine.colors = [
            UIColor.clear.cgColor,
            palette.borderTop.withAlphaComponent(0.55).cgColor,
            palette.borderTop.withAlphaComponent(0.85).cgColor,
            palette.borderTop.withAlphaComponent(0.55).cgColor,
            UIColor.clear.cgColor
        ]

        bloomLayer.colors = [
            palette.glowColor.cgColor,
            palette.glowColor.withAlphaComponent(0.24).cgColor,
            UIColor.clear.cgColor
        ]

        borderLayer.colors = [
            palette.borderTop.cgColor,
            palette.borderBottom.cgColor
        ]

        shadowView.layer.shadowColor = palette.shadowColor.cgColor
        shadowView.layer.shadowOpacity = palette.shadowOpacity

        CATransaction.commit()

        if spec.action == .space {
            titleLabel.textColor = palette.secondaryTextColor
        } else {
            titleLabel.textColor = palette.textColor
        }
        iconView.tintColor = palette.textColor
        altDotView.backgroundColor = palette.secondaryTextColor.withAlphaComponent(0.55)
    }

    func updateSpaceTrackpadVisual(active: Bool) {
        UIView.animate(withDuration: 0.16, delay: 0, options: [.curveEaseOut, .allowUserInteraction]) {
            self.titleLabel.text = active ? "←  курсор  →" : self.spec.label
            self.titleLabel.textColor = active ? self.palette.textColor : self.palette.secondaryTextColor
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let keyFrame = bounds
        shadowView.frame = keyFrame
        glassBody.frame = shadowView.bounds
        blurView.frame = glassBody.bounds

        CATransaction.begin()
        CATransaction.setDisableActions(true)

        surfaceGradient.frame = glassBody.bounds
        refractionLayer.frame = glassBody.bounds
        topSpecularLine.frame = CGRect(x: 6, y: 0.5, width: max(0, glassBody.bounds.width - 12), height: 1.0)
        bloomLayer.frame = glassBody.bounds
        borderLayer.frame = glassBody.bounds

        let strokeInset: CGFloat = 0.5
        let pathRect = glassBody.bounds.insetBy(dx: strokeInset, dy: strokeInset)
        let bezier = UIBezierPath(roundedRect: pathRect, cornerRadius: max(0, cornerRadiusValue - strokeInset))
        borderMask.path = bezier.cgPath
        shadowView.layer.shadowPath = UIBezierPath(roundedRect: shadowView.bounds, cornerRadius: cornerRadiusValue).cgPath

        CATransaction.commit()

        titleLabel.frame = glassBody.bounds.insetBy(dx: 3, dy: 2)
        let iconSide: CGFloat = min(22, glassBody.bounds.height * 0.52)
        iconView.frame = CGRect(
            x: (glassBody.bounds.width - iconSide) * 0.5,
            y: (glassBody.bounds.height - iconSide) * 0.5,
            width: iconSide,
            height: iconSide
        )
        altDotView.frame = CGRect(x: glassBody.bounds.width - 7.5, y: 4.5, width: 3, height: 3)
    }

    // MARK: - Visual Liquid Glass Touch Response (Zero Haptics)

    func setVisualPressed(_ pressed: Bool, touchPoint: CGPoint? = nil) {
        guard isKeyPressed != pressed else { return }
        isKeyPressed = pressed

        if pressed {
            let normalizedX: CGFloat
            let normalizedY: CGFloat
            if let pt = touchPoint, glassBody.bounds.width > 0, glassBody.bounds.height > 0 {
                normalizedX = min(max(pt.x / glassBody.bounds.width, 0.15), 0.85)
                normalizedY = min(max(pt.y / glassBody.bounds.height, 0.15), 0.85)
            } else {
                normalizedX = 0.5
                normalizedY = 0.5
            }

            CATransaction.begin()
            CATransaction.setDisableActions(true)
            bloomLayer.startPoint = CGPoint(x: normalizedX, y: normalizedY)
            bloomLayer.endPoint = CGPoint(x: normalizedX + 0.95, y: normalizedY + 1.1)
            bloomLayer.opacity = 1.0
            borderLayer.colors = [
                palette.borderPressed.cgColor,
                palette.borderTop.cgColor
            ]
            borderMask.lineWidth = 1.4
            CATransaction.commit()

            UIView.animate(
                withDuration: 0.08,
                delay: 0,
                options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState]
            ) {
                self.shadowView.transform = CGAffineTransform(scaleX: 0.935, y: 0.935)
            }
        } else {
            let fade = CABasicAnimation(keyPath: "opacity")
            fade.fromValue = bloomLayer.presentation()?.opacity ?? bloomLayer.opacity
            fade.toValue = 0.0
            fade.duration = 0.24
            fade.timingFunction = CAMediaTimingFunction(name: .easeOut)
            bloomLayer.opacity = 0.0
            bloomLayer.add(fade, forKey: "bloomFade")

            CATransaction.begin()
            CATransaction.setAnimationDuration(0.22)
            borderLayer.colors = [
                palette.borderTop.cgColor,
                palette.borderBottom.cgColor
            ]
            borderMask.lineWidth = 1.0
            CATransaction.commit()

            UIView.animate(
                withDuration: 0.26,
                delay: 0,
                usingSpringWithDamping: 0.68,
                initialSpringVelocity: 0.4,
                options: [.allowUserInteraction, .beginFromCurrentState]
            ) {
                self.shadowView.transform = .identity
            }
        }
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard activeTouch == nil, let touch = touches.first else { return }
        activeTouch = touch
        let pt = touch.location(in: self)
        setVisualPressed(true, touchPoint: pt)
        delegate?.keyButtonDidTouchDown(self, at: pt, touch: touch)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        delegate?.keyButtonDidMoveTouch(self, touch: touch)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        activeTouch = nil
        setVisualPressed(false)
        delegate?.keyButtonDidTouchUp(self, touch: touch)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        activeTouch = nil
        setVisualPressed(false)
        delegate?.keyButtonDidCancelTouch(self, touch: touch)
    }
}
