import AppKit

// Renders the Once app icon: an indigo squircle with a dashed-circle glyph,
// echoing the menu-bar symbol. Run: swift generate_icon.swift <output-dir>

func makeIcon(size: CGFloat) -> Data {
    let px = Int(size)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ) else { fatalError("could not create bitmap rep") }
    rep.size = NSSize(width: size, height: size)

    NSGraphicsContext.saveGraphicsState()
    guard let gc = NSGraphicsContext(bitmapImageRep: rep) else { fatalError("no graphics context") }
    NSGraphicsContext.current = gc
    let ctx = gc.cgContext

    // Squircle background with a vertical indigo gradient.
    let margin = size * 0.06
    let rect = CGRect(x: margin, y: margin, width: size - 2 * margin, height: size - 2 * margin)
    let radius = rect.width * 0.2237
    let path = CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    let colors = [
        NSColor(calibratedRed: 0.42, green: 0.38, blue: 0.96, alpha: 1).cgColor,
        NSColor(calibratedRed: 0.28, green: 0.20, blue: 0.74, alpha: 1).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
        ctx.drawLinearGradient(grad, start: CGPoint(x: 0, y: size), end: CGPoint(x: 0, y: 0), options: [])
    }
    ctx.restoreGState()

    // Dashed focus ring.
    let r = size * 0.27
    let center = CGPoint(x: size / 2, y: size / 2)
    let circle = CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r)
    ctx.setStrokeColor(NSColor.white.cgColor)
    ctx.setLineWidth(max(1, size * 0.055))
    ctx.setLineCap(.round)
    let dash = size * 0.16
    ctx.setLineDash(phase: 0, lengths: [dash, dash * 0.7])
    ctx.addEllipse(in: circle)
    ctx.strokePath()

    NSGraphicsContext.restoreGraphicsState()

    guard let data = rep.representation(using: .png, properties: [:]) else {
        fatalError("could not encode PNG")
    }
    return data
}

let outDir = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "."
for size in [16, 32, 64, 128, 256, 512, 1024] {
    let data = makeIcon(size: CGFloat(size))
    let url = URL(fileURLWithPath: outDir).appendingPathComponent("Icon-\(size).png")
    try data.write(to: url)
    print("wrote Icon-\(size).png")
}
