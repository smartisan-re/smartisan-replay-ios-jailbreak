import UIKit
import CoreText
import SmartisanReplayC

enum LockscreenResources {
    static func font(_ name: String, size: CGFloat) throws -> UIFont {
        let url = SmartisanReplayResourcesURL().appendingPathComponent("Fonts/\(name).otf")
        let data = try Data(contentsOf: url)
        let font = CGFont(CGDataProvider(data: data as CFData)!)!
        return CTFontCreateWithGraphicsFont(font, size, nil, nil) as UIFont
    }

    static func image(_ name: String) throws -> UIImage {
        let url = SmartisanReplayResourcesURL().appendingPathComponent("Images/LockScreen/\(name)@3x.png")
        return UIImage(data: try Data(contentsOf: url), scale: 3)!
    }
}
