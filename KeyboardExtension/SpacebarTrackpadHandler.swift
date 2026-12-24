import UIKit

final class SpacebarTrackpadHandler {
    private let stepThreshold: CGFloat = 12.0
    private var accumulatedDeltaX: CGFloat = 0.0
    private let feedbackGenerator = UISelectionFeedbackGenerator()

    var isComposing: () -> Bool = { false }
    var onRimeKeyEvent: ((Int32) -> Void)?
    var onMoveSystemCursor: ((Int) -> Void)?

    private let rimeKeyLeft: Int32 = 0xff51
    private let rimeKeyRight: Int32 = 0xff53

    func handlePanGesture(_ gesture: UIPanGestureRecognizer, in view: UIView) {
        switch gesture.state {
        case .began:
            accumulatedDeltaX = 0.0
            feedbackGenerator.prepare()
        case .changed:
            let translation = gesture.translation(in: view)
            accumulatedDeltaX += translation.x
            gesture.setTranslation(.zero, in: view)

            let steps = Int(accumulatedDeltaX / stepThreshold)
            if steps != 0 {
                accumulatedDeltaX -= CGFloat(steps) * stepThreshold
                triggerCursorMove(steps: steps)
                feedbackGenerator.selectionChanged()
            }
        case .ended, .cancelled:
            accumulatedDeltaX = 0.0
        default:
            break
        }
    }

    private func triggerCursorMove(steps: Int) {
        if isComposing() {
            let key = steps > 0 ? rimeKeyRight : rimeKeyLeft
            for _ in 0..<abs(steps) {
                onRimeKeyEvent?(key)
            }
        } else {
            onMoveSystemCursor?(steps)
        }
    }
}
