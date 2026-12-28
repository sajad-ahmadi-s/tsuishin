import AppKit
import ImageIO

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let source = NSImage(contentsOf: root.appendingPathComponent("assets/branding/app-icon.png"))!
var targets: [(String, Int)] = []
let folder = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
let manifest = try JSONSerialization.jsonObject(with: Data(contentsOf: root.appendingPathComponent("\(folder)/Contents.json"))) as! [String: Any]
for entry in manifest["images"] as! [[String: String]] {
    if let name = entry["filename"], let size = entry["size"], let scale = entry["scale"] {
        let points = Double(size.components(separatedBy: "x")[0])!
        let multiplier = Double(scale.replacingOccurrences(of: "x", with: ""))!
        targets.append(("\(folder)/\(name)", Int(points * multiplier)))
    }
}
for (density, size) in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)] {
    targets.append(("android/app/src/main/res/mipmap-\(density)/ic_launcher.png", size))
}
for (path, size) in targets {
    let context = CGContext(data: nil, width: size, height: size,
        bitsPerComponent: 8, bytesPerRow: size * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    var rect = CGRect(x: 0, y: 0, width: 1024, height: 1024)
    let image = source.cgImage(forProposedRect: &rect, context: nil, hints: nil)!
    context.interpolationQuality = .high
    context.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))
    let destination = CGImageDestinationCreateWithURL(root.appendingPathComponent(path) as CFURL,
        "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, context.makeImage()!, nil)
    CGImageDestinationFinalize(destination)
}
