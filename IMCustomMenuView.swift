//
//  IMCustomMenuView.swift
//  WarmTone
//
//  Created by zh.g on 2025/6/25.
//

import UIKit
import SnapKit

struct IMMenuAction {
    let title: String
    let icon: UIImage?
    let action: () -> Void
    
    init(title: String, icon: UIImage? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }
}

class IMCustomPopoverBackgroundView: UIPopoverBackgroundView {
    
    private var arrowView: UIView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupAppearance()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupAppearance() {
        backgroundColor = UIColor.clear
        layer.shadowColor = UIColor.black.withAlphaComponent(0.1).cgColor
        layer.shadowOpacity = 1
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 8
        
        arrowView = UIView()
        addSubview(arrowView)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        let arrowHeight = IMCustomPopoverBackgroundView.arrowHeight()
        let arrowBase = IMCustomPopoverBackgroundView.arrowBase()
        
        let arrowX = bounds.midX + arrowOffset - arrowBase/2
        
        switch arrowDirection {
        case .up:
            arrowView.frame = CGRect(
                x: arrowX,
                y: 0,
                width: arrowBase,
                height: arrowHeight
            )
            createTrianglePath(direction: .up)
            
        case .down:
            arrowView.frame = CGRect(
                x: arrowX,
                y: bounds.height - arrowHeight,
                width: arrowBase,
                height: arrowHeight
            )
            createTrianglePath(direction: .down)
            
        default:
            arrowView.isHidden = true
        }
    }
    
    private func createTrianglePath(direction: UIPopoverArrowDirection) {
        let shapeLayer = CAShapeLayer()
        let path = UIBezierPath()
        
        let arrowBase = IMCustomPopoverBackgroundView.arrowBase()
        let arrowHeight = IMCustomPopoverBackgroundView.arrowHeight()
        
        switch direction {
        case .up:
            path.move(to: CGPoint(x: arrowBase/2, y: 0))
            path.addLine(to: CGPoint(x: 0, y: arrowHeight))
            path.addLine(to: CGPoint(x: arrowBase, y: arrowHeight))
            path.close()
            
        case .down:
            path.move(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: arrowBase, y: 0))
            path.addLine(to: CGPoint(x: arrowBase/2, y: arrowHeight))
            path.close()
            
        default:
            break
        }
        
        shapeLayer.path = path.cgPath
        shapeLayer.fillColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 0.95).cgColor
        
        arrowView.layer.sublayers?.removeAll()
        arrowView.layer.addSublayer(shapeLayer)
        arrowView.isHidden = false
    }
    
    private var _arrowDirection: UIPopoverArrowDirection = .any
    override var arrowDirection: UIPopoverArrowDirection {
        get { return _arrowDirection }
        set {
            _arrowDirection = newValue
            setNeedsLayout()
        }
    }
    
    private var _arrowOffset: CGFloat = 0
    override var arrowOffset: CGFloat {
        get { return _arrowOffset }
        set {
            _arrowOffset = newValue
            setNeedsLayout()
        }
    }
    
    override class func arrowBase() -> CGFloat {
        return 12
    }
    
    override class func contentViewInsets() -> UIEdgeInsets {
        return UIEdgeInsets.zero
    }
    
    override class func arrowHeight() -> CGFloat {
        return 7
    }
    
    override class var wantsDefaultContentAppearance: Bool {
        return false
    }
}

class IMPopoverMenuView: UIViewController {
    
    private let containerView = UIView()
    private var actions: [IMMenuAction] = []
    
    private let maxItemsPerRow = 5
    private let minItemsPerRow = 1
    private let maxRows = 2
    private let itemSize = CGSize(width: 54, height: 60)
    private let itemSpacing: CGFloat = 1
    private let containerPadding: CGFloat = 0
    init(actions: [IMMenuAction]) {
        self.actions = actions
        super.init(nibName: nil, bundle: nil)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        if #available(iOS 13.0, *) {
            overrideUserInterfaceStyle = .dark
        }
        
        view.backgroundColor = UIColor(red: 0.2, green: 0.2, blue: 0.2, alpha: 0.95)
        view.layer.cornerRadius = 12
        
        containerView.backgroundColor = .clear
        view.addSubview(containerView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(containerPadding)
        }
        
        createMenuButtons()
        calculatePreferredContentSize()
    }
    
    private func createMenuButtons() {
        let maxItems = maxItemsPerRow * maxRows
        let displayActions = Array(actions.prefix(maxItems))
        let totalItems = displayActions.count
        
        let itemsPerRow = min(max(totalItems, minItemsPerRow), maxItemsPerRow)
        let rows = min(maxRows, (totalItems + itemsPerRow - 1) / itemsPerRow)
        
        for row in 0..<rows {
            let startIndex = row * itemsPerRow
            let endIndex = min(startIndex + itemsPerRow, totalItems)
            let rowActions = Array(displayActions[startIndex..<endIndex])
            
            let rowStackView = UIStackView()
            rowStackView.axis = .horizontal
            rowStackView.distribution = .fillEqually
            rowStackView.spacing = itemSpacing
            containerView.addSubview(rowStackView)
            
            rowStackView.snp.makeConstraints { make in
                make.top.equalToSuperview().offset(CGFloat(row) * (itemSize.height + itemSpacing))
                make.left.right.equalToSuperview()
                make.height.equalTo(itemSize.height)
            }
            
            for (index, action) in rowActions.enumerated() {
                let button = createMenuButton(action: action, globalIndex: startIndex + index)
                rowStackView.addArrangedSubview(button)
            }
            
            let remainingSlots = itemsPerRow - rowActions.count
            for _ in 0..<remainingSlots {
                let spacer = UIView()
                spacer.backgroundColor = .clear
                rowStackView.addArrangedSubview(spacer)
            }
        }
    }
    
    private func createMenuButton(action: IMMenuAction, globalIndex: Int) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = .clear
        
        let iconImageView = UIImageView()
        iconImageView.image = action.icon
        iconImageView.tintColor = .white
        iconImageView.contentMode = .scaleAspectFit
        button.addSubview(iconImageView)
        
        let titleLabel = UILabel()
        titleLabel.text = action.title
        titleLabel.textColor = .white
        titleLabel.font = UIFont.systemFont(ofSize: 12)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 1
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.8
        button.addSubview(titleLabel)
        
        iconImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(12)
            make.centerX.equalToSuperview()
            make.width.equalTo(16)
            make.height.equalTo(16)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(iconImageView.snp.bottom).offset(4)
            make.left.right.equalToSuperview().inset(2)
            make.bottom.lessThanOrEqualToSuperview().offset(-4)
        }
        button.addTarget(self, action: #selector(menuButtonTouchDown(_:)), for: .touchDown)
        button.addTarget(self, action: #selector(menuButtonTouchUp(_:)), for: [.touchUpInside, .touchUpOutside, .touchCancel])
        button.addTarget(self, action: #selector(menuButtonTapped(_:)), for: .touchUpInside)
        button.tag = globalIndex
        
        return button
    }
    
    private func calculatePreferredContentSize() {
        let totalItems = min(actions.count, maxItemsPerRow * maxRows)
        let itemsPerRow = min(max(totalItems, minItemsPerRow), maxItemsPerRow)
        let rows = min(maxRows, (totalItems + itemsPerRow - 1) / itemsPerRow)
        let cols = min(itemsPerRow, totalItems)
        
        let width = CGFloat(cols) * itemSize.width + CGFloat(cols - 1) * itemSpacing + containerPadding * 2
        let height = CGFloat(rows) * itemSize.height + CGFloat(rows - 1) * itemSpacing + containerPadding * 2
        
        preferredContentSize = CGSize(width: width, height: height)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        adjustArrowPosition()
    }
    
    private func adjustArrowPosition() {
        guard let popover = popoverPresentationController,
              let sourceView = popover.sourceView,
              let window = sourceView.window else { return }
        
        if let backgroundView = view.superview?.subviews.first(where: { $0 is IMCustomPopoverBackgroundView }) as? IMCustomPopoverBackgroundView {
            
            let sourceCenter = sourceView.convert(CGPoint(x: popover.sourceRect.midX, y: popover.sourceRect.midY), to: window)
            let popoverFrame = view.superview?.frame ?? .zero
            let popoverCenter = view.superview?.superview?.convert(CGPoint(x: popoverFrame.midX, y: popoverFrame.midY), to: window) ?? .zero
            let arrowOffset = sourceCenter.x - popoverCenter.x
            
            backgroundView.arrowOffset = arrowOffset
        }
    }
    
    @objc private func menuButtonTouchDown(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            sender.alpha = 0.7
        }
    }
    
    @objc private func menuButtonTouchUp(_ sender: UIButton) {
        UIView.animate(withDuration: 0.1) {
            sender.transform = .identity
            sender.alpha = 1.0
        }
    }
    
    @objc private func menuButtonTapped(_ sender: UIButton) {
        let index = sender.tag
        guard index < actions.count else { return }
        
        let action = actions[index]
        dismiss(animated: true) {
            action.action()
        }
    }
}

extension IMPopoverMenuView: UIPopoverPresentationControllerDelegate {
    
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    func presentationControllerShouldDismiss(_ presentationController: UIPresentationController) -> Bool {
        return true
    }
}

extension IMPopoverMenuView {
    
    static func show(from sourceView: UIView,
                     sourceRect: CGRect,
                     in presentingViewController: UIViewController,
                     actions: [IMMenuAction]) {
        guard !actions.isEmpty else { return }
        
        if presentingViewController.presentedViewController is IMPopoverMenuView {
            return
        }
        
        let menuController = IMPopoverMenuView(actions: actions)
        menuController.modalPresentationStyle = .popover
        
        if let popover = menuController.popoverPresentationController {
            popover.sourceView = sourceView
            popover.sourceRect = sourceRect
            popover.delegate = menuController
            popover.permittedArrowDirections = [.up, .down]
            popover.backgroundColor = UIColor.clear
            popover.popoverBackgroundViewClass = IMCustomPopoverBackgroundView.self
        }
        
        presentingViewController.present(menuController, animated: true)
    }
    
    static func show(from sourceView: UIView,
                     in presentingViewController: UIViewController,
                     actions: [IMMenuAction]) {
        show(from: sourceView,
             sourceRect: sourceView.bounds,
             in: presentingViewController,
             actions: actions)
    }
}

extension IMPopoverMenuView {
    static func createCopyAction(action: @escaping () -> Void) -> IMMenuAction {
        return IMMenuAction(title: "复制", icon: UIImage(named: .image_im_copy_icon), action: action)
    }
    
    static func createDeleteAction(action: @escaping () -> Void) -> IMMenuAction {
        return IMMenuAction(title: "删除", icon: UIImage(systemName: "trash"), action: action)
    }
    
    static func createRevokeAction(action: @escaping () -> Void) -> IMMenuAction {
        return IMMenuAction(title: "撤回", icon: UIImage(named: .image_im_trash_icon), action: action)
    }}
