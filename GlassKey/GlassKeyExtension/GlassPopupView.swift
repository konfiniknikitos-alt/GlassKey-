import UIKit

enum GlassPopupContent {
    case characters([String])
    case themes([GlassTheme], current: GlassTheme)
}

final class GlassPopupView: UIView {
    let content: GlassPopupContent
    private(set) var selectedIndex: Int = 0

    private let containerView = UIView()
    private let blurView = UIVisualEffectView(effect: nil)
    private let tintView = UIView()
    private let borderLayer = CAGradientLayer()
    private let borderMask = CAShapeLayer()
    private let highlightPill = UIView()
    private let stackView = UIStackView()
    private var itemViews: [UIView] = []
    private let palette: GlassPalette

    init(content: GlassPopupContent, palette: GlassPalette) {
        self.content = content
        self.palette = palette
        super.init(frame: .zero)

        switch content {
        case .characters:
            selectedIndex = 0
        case .themes(let themes, let current):
            selectedIndex = themes.firstIndex(of: current) ?? 0
        }

        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var selectedCharacter: String? {
        guard case .characters(let chars) = content,
              selectedIndex >= 0, selectedIndex < chars.count else {
            return nil
        }
        return chars[selectedIndex]
    }

    var selectedTheme: GlassTheme? {
        guard case .themes(let themes, _) = content,
              selectedIndex >= 0, selectedIndex < themes.count else {
            return nil
        }
        return themes[selectedIndex]
    }

    private func setupView() {
        isUserInteractionEnabled = false

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.28
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 6)

        containerView.clipsToBounds = true
        containerView.layer.cornerRadius = 14
        containerView.layer.cornerCurve = .continuous
        addSubview(containerView)

        blurView.effect = UIBlurEffect(style: palette.popupBlurStyle)
        containerView.addSubview(blurView)

        tintView.backgroundColor = palette.popupTint
        containerView.addSubview(tintView)

        highlightPill.backgroundColor = palette.popupHighlight
        highlightPill.layer.cornerRadius = 10
        highlightPill.layer.cornerCurve = .continuous
        highlightPill.layer.borderWidth = 0.75
        highlightPill.layer.borderColor = palette.borderTop.withAlphaComponent(0.65).cgColor
        containerView.addSubview(highlightPill)

        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.alignment = .fill
        stackView.spacing = 2
        containerView.addSubview(stackView)

        borderLayer.startPoint = CGPoint(x: 0.5, y: 0.0)
        borderLayer.endPoint = CGPoint(x: 0.5, y: 1.0)
        borderLayer.colors = [palette.borderTop.cgColor, palette.borderBottom.cgColor]
        borderMask.fillColor = UIColor.clear.cgColor
        borderMask.strokeColor = UIColor.white.cgColor
        borderMask.lineWidth = 1.0
        borderLayer.mask = borderMask
        containerView.layer.addSublayer(borderLayer)

        switch content {
        case .characters(let chars):
            for ch in chars {
                let label = UILabel()
                label.text = ch
                label.textAlignment = .center
                label.font = .systemFont(ofSize: 21, weight: .regular)
                label.textColor = palette.textColor
                stackView.addArrangedSubview(label)
                itemViews.append(label)
            }

        case .themes(let themes, _):
            for theme in themes {
                let cell = UIView()
                let orb = UIView()
                orb.layer.cornerRadius = 11
                orb.clipsToBounds = true
                orb.layer.borderWidth = 1.0
                orb.layer.borderColor = UIColor.white.withAlphaComponent(0.75).cgColor
                orb.translatesAutoresizingMaskIntoConstraints = false

                let grad = CAGradientLayer()
                let pair = theme.swatchColors
                grad.colors = [pair.0.cgColor, pair.1.cgColor]
                grad.startPoint = CGPoint(x: 0.1, y: 0.0)
                grad.endPoint = CGPoint(x: 0.9, y: 1.0)
                grad.frame = CGRect(x: 0, y: 0, width: 22, height: 22)
                orb.layer.addSublayer(grad)

                let caption = UILabel()
                caption.text = theme.displayName
                caption.font = .systemFont(ofSize: 9.5, weight: .medium)
                caption.textColor = palette.textColor
                caption.textAlignment = .center
                caption.translatesAutoresizingMaskIntoConstraints = false

                cell.addSubview(orb)
                cell.addSubview(caption)

                NSLayoutConstraint.activate([
                    orb.widthAnchor.constraint(equalToConstant: 22),
                    orb.heightAnchor.constraint(equalToConstant: 22),
                    orb.centerXAnchor.constraint(equalTo: cell.centerXAnchor),
                    orb.topAnchor.constraint(equalTo: cell.topAnchor, constant: 6),
                    caption.topAnchor.constraint(equalTo: orb.bottomAnchor, constant: 3),
                    caption.leadingAnchor.constraint(equalTo: cell.leadingAnchor, constant: 2),
                    caption.trailingAnchor.constraint(equalTo: cell.trailingAnchor, constant: -2)
                ])

                stackView.addArrangedSubview(cell)
                itemViews.append(cell)
            }
        }
    }

    func idealSize() -> CGSize {
        switch content {
        case .characters(let chars):
            let itemWidth: CGFloat = 38
            let width = CGFloat(chars.count) * itemWidth + 12
            return CGSize(width: max(width, 76), height: 48)
        case .themes(let themes, _):
            let itemWidth: CGFloat = 58
            let width = CGFloat(themes.count) * itemWidth + 12
            return CGSize(width: width, height: 50)
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        containerView.frame = bounds
        blurView.frame = containerView.bounds
        tintView.frame = containerView.bounds
        stackView.frame = containerView.bounds.insetBy(dx: 5, dy: 4)

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        borderLayer.frame = containerView.bounds
        let rect = containerView.bounds.insetBy(dx: 0.5, dy: 0.5)
        borderMask.path = UIBezierPath(roundedRect: rect, cornerRadius: 13.5).cgPath
        CATransaction.commit()

        stackView.layoutIfNeeded()
        positionHighlightPill(animated: false)
    }

    func updateSelection(forPointInSuperview point: CGPoint) {
        guard !itemViews.isEmpty else { return }
        let localX = convert(point, from: superview).x - stackView.frame.minX
        let ratio = min(max(localX / max(stackView.frame.width, 1), 0), 0.999)
        let newIndex = Int(ratio * CGFloat(itemViews.count))
        if newIndex != selectedIndex {
            selectedIndex = newIndex
            positionHighlightPill(animated: true)
        }
    }

    private func positionHighlightPill(animated: Bool) {
        guard selectedIndex >= 0, selectedIndex < itemViews.count else { return }
        let target = stackView.convert(itemViews[selectedIndex].frame, to: containerView)
        if animated {
            UIView.animate(
                withDuration: 0.14,
                delay: 0,
                usingSpringWithDamping: 0.8,
                initialSpringVelocity: 0.6,
                options: [.allowUserInteraction]
            ) {
                self.highlightPill.frame = target
            }
        } else {
            highlightPill.frame = target
        }
    }

    func animateIn() {
        alpha = 0
        transform = CGAffineTransform(translationX: 0, y: 8).scaledBy(x: 0.88, y: 0.88)
        UIView.animate(
            withDuration: 0.18,
            delay: 0,
            usingSpringWithDamping: 0.78,
            initialSpringVelocity: 0.5,
            options: [.allowUserInteraction]
        ) {
            self.alpha = 1
            self.transform = .identity
        }
    }
}
