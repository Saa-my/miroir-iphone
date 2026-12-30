import AppKit
import AVFoundation
import MirrorCore
import SwiftUI

struct PreviewLayerView: NSViewRepresentable {
    let displayLayer: AVSampleBufferDisplayLayer
    let rotation: RotationTurns

    func makeNSView(context: Context) -> PreviewContainerView {
        PreviewContainerView(displayLayer: displayLayer, rotation: rotation)
    }

    func updateNSView(_ nsView: PreviewContainerView, context: Context) {
        nsView.update(displayLayer: displayLayer, rotation: rotation)
    }
}

final class PreviewContainerView: NSView {
    private let rootLayer = CALayer()
    private var displayLayer: AVSampleBufferDisplayLayer
    private var rotation: RotationTurns

    init(displayLayer: AVSampleBufferDisplayLayer, rotation: RotationTurns) {
        self.displayLayer = displayLayer
        self.rotation = rotation
        super.init(frame: .zero)
        rootLayer.backgroundColor = DesignTokens.canvasNSColor.cgColor
        rootLayer.masksToBounds = true
        self.layer = rootLayer
        self.wantsLayer = true
        ensureDisplayLayerAttachedAndScaled()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func update(displayLayer: AVSampleBufferDisplayLayer, rotation: RotationTurns) {
        var layoutNeeded = false
        if self.displayLayer !== displayLayer {
            self.displayLayer.removeFromSuperlayer()
            self.displayLayer = displayLayer
            ensureDisplayLayerAttachedAndScaled()
            layoutNeeded = true
        }
        if self.rotation != rotation {
            self.rotation = rotation
            layoutNeeded = true
        }
        if layoutNeeded {
            needsLayout = true
            layoutSubtreeIfNeeded()
        }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        ensureDisplayLayerAttachedAndScaled()
        needsLayout = true
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }

        ensureDisplayLayerAttachedAndScaled()

        let targetBounds = rotation.isQuarterTurn
            ? CGRect(x: 0, y: 0, width: bounds.height, height: bounds.width)
            : CGRect(x: 0, y: 0, width: bounds.width, height: bounds.height)
        let radians = -CGFloat(rotation.rawValue) * .pi / 180.0

        displayLayer.setAffineTransform(.identity)
        displayLayer.bounds = targetBounds
        displayLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
        displayLayer.setAffineTransform(CGAffineTransform(rotationAngle: radians))
    }

    private func ensureDisplayLayerAttachedAndScaled() {
        let scale = window?.backingScaleFactor ?? NSScreen.main?.backingScaleFactor ?? 2.0
        rootLayer.contentsScale = scale
        displayLayer.contentsScale = scale
        displayLayer.videoGravity = .resizeAspect
        displayLayer.backgroundColor = CGColor(gray: 0, alpha: 0)
        if displayLayer.superlayer !== rootLayer {
            displayLayer.removeFromSuperlayer()
            rootLayer.addSublayer(displayLayer)
        }
    }
}
