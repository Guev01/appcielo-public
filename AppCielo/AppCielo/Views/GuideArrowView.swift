import SwiftUI

public struct GuideArrowView: View {
    @ObservedObject var viewModel: SkyViewModel

    public init(viewModel: SkyViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        if viewModel.hasGuidedTarget, let coord = viewModel.guidedTargetCoord() {
            GeometryReader { geometry in
                let size = geometry.size
                let projected = viewModel.project(coord, in: size)
                let isFocused = projected.angularDistanceDeg <= 6.0 && projected.isInFront
                let ringRadius = min(size.width, size.height) * 0.30

                ZStack {
                    if isFocused {
                        Circle()
                            .stroke(Color.green.opacity(0.85), lineWidth: 3)
                            .frame(width: 76, height: 76)
                            .position(x: size.width * 0.5, y: size.height * 0.5)
                    } else {
                        let arrowX = size.width * 0.5 + CGFloat(cos(projected.screenAngleRad)) * ringRadius
                        let arrowY = size.height * 0.5 + CGFloat(sin(projected.screenAngleRad)) * ringRadius

                        Image(systemName: "arrowtriangle.right.fill")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.cyan)
                            .shadow(color: .black.opacity(0.85), radius: 4, x: 0, y: 2)
                            .rotationEffect(.radians(projected.screenAngleRad))
                            .position(x: arrowX, y: arrowY)
                    }
                }
            }
        }
    }
}
