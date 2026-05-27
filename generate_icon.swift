#!/usr/bin/swift
import AppKit
import CoreGraphics
import Foundation

let outputDir = "\(FileManager.default.homeDirectoryForCurrentUser.path)/repos/caffeinate/Ristretto/Ristretto/Assets.xcassets/AppIcon.appiconset"

let iconSizes: [(name: String, px: Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024),
]

func renderIcon(size: Int) -> Data? {
    let s = CGFloat(size)
    let cs = CGColorSpaceCreateDeviceRGB()
    guard let ctx = CGContext(data: nil, width: size, height: size,
                              bitsPerComponent: 8, bytesPerRow: 0, space: cs,
                              bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
    else { return nil }

    func c(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
        CGColor(red: r, green: g, blue: b, alpha: a)
    }
    func grad(_ cols: [CGColor], _ locs: [CGFloat]) -> CGGradient {
        CGGradient(colorsSpace: cs, colors: cols as CFArray, locations: locs)!
    }

    // Layout
    let hcx = s * 0.38   // head center X (left-of-center to leave room for handle)
    let hcy = s * 0.50   // head center Y
    let hr  = s * 0.26   // outer rim radius
    let hri = s * 0.200  // inner basket radius
    let hx0 = hcx + hr * 0.70  // handle start (overlaps head for clean join)
    let hx1 = s * 0.92          // handle end
    let hh  = s * 0.13          // handle height

    // Background: deep espresso radial gradient
    ctx.drawRadialGradient(
        grad([c(0.10, 0.06, 0.03), c(0.40, 0.24, 0.10)], [0, 1]),
        startCenter: CGPoint(x: s*0.45, y: s*0.55), startRadius: 0,
        endCenter:   CGPoint(x: s*0.45, y: s*0.50), endRadius: s*0.80,
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

    // Handle
    let hrect = CGRect(x: hx0, y: hcy - hh/2, width: hx1 - hx0, height: hh)
    ctx.saveGState()
    ctx.addPath(CGPath(roundedRect: hrect, cornerWidth: hh/2, cornerHeight: hh/2, transform: nil))
    ctx.clip()
    ctx.drawLinearGradient(
        grad([c(0.90, 0.80, 0.64), c(0.60, 0.46, 0.28), c(0.38, 0.25, 0.12)], [0, 0.45, 1]),
        start: CGPoint(x: hx0, y: hcy + hh/2),
        end:   CGPoint(x: hx0, y: hcy - hh/2), options: [])
    ctx.restoreGState()

    // Head: outer metallic rim
    let headRect = CGRect(x: hcx - hr, y: hcy - hr, width: hr * 2, height: hr * 2)
    ctx.saveGState()
    ctx.addEllipse(in: headRect)
    ctx.clip()
    ctx.drawLinearGradient(
        grad([c(0.94, 0.84, 0.70), c(0.68, 0.54, 0.36), c(0.44, 0.30, 0.16)], [0, 0.5, 1]),
        start: CGPoint(x: hcx, y: hcy + hr),
        end:   CGPoint(x: hcx, y: hcy - hr), options: [])
    ctx.restoreGState()

    // Head: inner basket (recessed dark area)
    let basketRect = CGRect(x: hcx - hri, y: hcy - hri, width: hri * 2, height: hri * 2)
    ctx.saveGState()
    ctx.addEllipse(in: basketRect)
    ctx.clip()
    ctx.drawLinearGradient(
        grad([c(0.20, 0.11, 0.05), c(0.10, 0.05, 0.02)], [0, 1]),
        start: CGPoint(x: hcx, y: hcy + hri),
        end:   CGPoint(x: hcx, y: hcy - hri), options: [])
    ctx.restoreGState()

    // Holes in basket (visible at 64px and above)
    if size >= 64 {
        let holeR  = max(s * 0.018, 2.0)
        let sp     = s * 0.068
        ctx.setFillColor(c(0.70, 0.56, 0.38, 0.88))
        for row in -2...2 {
            for col in -2...2 {
                let cx = hcx + CGFloat(col) * sp
                let cy = hcy + CGFloat(row) * sp
                if hypot(cx - hcx, cy - hcy) < hri * 0.82 {
                    ctx.addEllipse(in: CGRect(x: cx - holeR, y: cy - holeR,
                                             width: holeR * 2, height: holeR * 2))
                }
            }
        }
        ctx.fillPath()
    }

    // Sheen: bright arc across the top of the rim (glass highlight)
    ctx.saveGState()
    ctx.addEllipse(in: headRect)
    ctx.clip()
    ctx.drawLinearGradient(
        grad([c(1, 1, 1, 0.38), c(1, 1, 1, 0)], [0, 1]),
        start: CGPoint(x: hcx, y: hcy + hr),
        end:   CGPoint(x: hcx, y: hcy + hr * 0.08), options: [])
    ctx.restoreGState()

    // Diagonal specular line (Tahoe-style depth)
    if size >= 32 {
        ctx.saveGState()
        ctx.addEllipse(in: headRect)
        ctx.clip()
        ctx.drawLinearGradient(
            grad([c(1, 1, 1, 0.20), c(1, 1, 1, 0)], [0, 1]),
            start: CGPoint(x: hcx - hr * 0.55, y: hcy + hr * 0.55),
            end:   CGPoint(x: hcx + hr * 0.20, y: hcy - hr * 0.20), options: [])
        ctx.restoreGState()
    }

    guard let img = ctx.makeImage() else { return nil }
    let ns = NSImage(cgImage: img, size: .init(width: size, height: size))
    guard let tiff = ns.tiffRepresentation, let bmp = NSBitmapImageRep(data: tiff) else { return nil }
    return bmp.representation(using: .png, properties: [:])
}

for (name, px) in iconSizes {
    let url = URL(fileURLWithPath: "\(outputDir)/\(name)")
    if let data = renderIcon(size: px) {
        try? data.write(to: url)
        print("✓ \(name) (\(px)×\(px))")
    } else {
        print("✗ \(name) — failed")
    }
}
