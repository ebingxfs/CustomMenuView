let content = UIViewController.current ?? UIViewController()
        var actions: [IMMenuAction] = []
        if onCopy != nil {
            actions.append(IMPopoverMenuView.createCopyAction {
                self.onCopy?()
            })
        }
        if onRevoke != nil {
            actions.append(IMPopoverMenuView.createRevokeAction {
                self.onRevoke?()
            })
        }
        if onDelete != nil {
            actions.append(IMPopoverMenuView.createDeleteAction {
                self.onDelete?()
            })
        }
        
        IMPopoverMenuView.show(from: self, in: content, actions: actions)
