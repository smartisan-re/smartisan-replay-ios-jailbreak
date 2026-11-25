import QuartzCore

// MainPageAnimHelper / SlideBar: pause 1s, expand 1.5s, contract 1.5s.
func breathingAnimation(keyPath: String, from: CGFloat, to: CGFloat) -> CAKeyframeAnimation {
    let animation = CAKeyframeAnimation(keyPath: keyPath)
    animation.values = [from, from, to, from]
    animation.keyTimes = [0, 0.25, 0.625, 1]
    // Approximate Android's cosine interpolator; maximum progress error is below 0.0002.
    let easing = CAMediaTimingFunction(controlPoints: 0.36434, 0, 0.63566, 1)
    animation.timingFunctions = [CAMediaTimingFunction(name: .linear), easing, easing]
    animation.duration = 4
    animation.repeatCount = .infinity
    animation.calculationMode = .linear
    return animation
}
