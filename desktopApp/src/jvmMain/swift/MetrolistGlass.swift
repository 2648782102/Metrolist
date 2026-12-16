import AppKit

@_cdecl("metrolist_glass_available")
public func metrolistGlassAvailable() -> Int32 {
    if #available(macOS 26.0, *) { return 1 }
    return 0
}

@_cdecl("metrolist_install_glass")
public func metrolistInstallGlass() {
    guard #available(macOS 26.0, *) else { return }
    if !Thread.isMainThread {
        DispatchQueue.main.async { metrolistInstallGlass() }
        return
    }
    let app = NSApplication.shared
    guard let window = app.keyWindow ?? app.windows.first(where: { $0.isVisible }),
          let content = window.contentView,
          let parent = content.superview else { return }
    if parent.subviews.contains(where: { $0 is NSGlassEffectView }) { return }
    let glass = NSGlassEffectView(frame: content.bounds)
    glass.style = .regular
    glass.cornerRadius = 12
    glass.tintColor = NSColor.controlAccentColor.withAlphaComponent(0.12)
    glass.autoresizingMask = [.width, .height]
    parent.addSubview(glass, positioned: .below, relativeTo: content)
    window.isOpaque = false
    window.backgroundColor = .clear
    content.wantsLayer = true
    content.layer?.backgroundColor = NSColor.clear.cgColor
}
