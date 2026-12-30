import AppKit
import AVFoundation
import MirrorCore
import SwiftUI

struct PreviewLayerView: NSViewRepresentable {
    let previewLayer: AVCaptureVideoPreviewLayer
    let rotation: RotationTurns

    func makeNSView(context: Context) -> PreviewContainerView {
        PreviewContainerView(previewLayer: previewLayer, rotation: rotation)
    }

    func updateNSView(_ nsView: PreviewContainerView, context: Context) {
        nsView.update(previewLayer: previewLayer, rotation: rotation)
    }
}

final class PreviewContainerView: NSView {
    private var previewLayer: AVCaptureVideoPreviewLayer
    private var rotation: RotationTurns

    init(previewLayer: AVCaptureVideoPreviewLayer, rotation: RotationTurns) {
        self.previewLayer = previewLayer
        self.rotation = rotation
        super.init(frame: .zero)
        wantsLayer = true
        layer?.backgroundColor = DesignTokens.canvasNSColor.cgColor
        attachPreviewLayer()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func update(previewLayer: AVCaptureVideoPreviewLayer, rotation: RotationTurns) {
        if self.previewLayer !== previewLayer {
            self.previewLayer.removeFromSuperlayer()
            self.previewLayer = previewLayer
            attachPreviewLayer()
        }
        if self.rotation != rotation {
            self.rotation = rotation
            needsLayout = true
            layoutSubtreeIfNeeded()
        }
    }

    override func layout() {
        super.layout()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }

        let targetBounds = rotation.isQuarterTurn
            ? CGRect(x: 0, y: 0, width: bounds.height, height: bounds.width)
            : CGRect(x: 0, y: 0, width: bounds.width, height: bounds.height)
        let radians = -CGFloat(rotation.rawValue) * .pi / 180.0

        previewLayer.setAffineTransform(.identity)
        previewLayer.bounds = targetBounds
        previewLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
        previewLayer.setAffineTransform(CGAffineTransform(rotationAngle: radians))
    }

    private func attachPreviewLayer() {
        previewLayer.videoGravity = .resizeAspect
        previewLayer.backgroundColor = DesignTokens.canvasNSColor.cgColor
        if previewLayer.superlayer !== layer {
            previewLayer.removeFromSuperlayer()
            layer?.addSublayer(previewLayer)
        }
        needsLayout = true
    }
}
