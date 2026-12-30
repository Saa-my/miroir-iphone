import Foundation

public enum WindowGeometry {
    public static let minimumSide: Double = 260.0

    public static func fittedSize(
        for aspect: VideoAspect,
        within maxBounds: (width: Double, height: Double),
        maxFraction: Double = 0.82
    ) -> (width: Double, height: Double) {
        let clampedFraction = min(max(maxFraction, 0.1), 1.0)
        let availableWidth = max(minimumSide, maxBounds.width * clampedFraction)
        let availableHeight = max(minimumSide, maxBounds.height * clampedFraction)
        let ratio = aspect.ratio

        var width: Double
        var height: Double

        if availableWidth / availableHeight > ratio {
            height = availableHeight
            width = height * ratio
        } else {
            width = availableWidth
            height = width / ratio
        }

        if width < minimumSide {
            width = minimumSide
            height = min(max(width / ratio, minimumSide), max(availableHeight, minimumSide))
        }

        if height < minimumSide {
            height = minimumSide
            width = min(max(height * ratio, minimumSide), max(availableWidth, minimumSide))
        }

        return (width: width.rounded(), height: height.rounded())
    }
}
