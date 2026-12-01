#!/usr/bin/env swift
// Renders the 1024 px master of the app icon as a PNG.
//
// Usage: swift scripts/render-app-icon.swift <output.png>
//
// The icon is a rocket at launch, pointing straight up, for a Mac that goes faster once it's
// optimized. It follows the app's visual language: a dark canvas lit by teal glows, a white
// hull with a nose cone, fins and window in the mint of FeatureTheme.systemJunk, and a flame
// in the warm colors of maintenance that pushes down into a cartoon cloud of smoke, lighting
// the puffs nearest to it. The rocket, the flame and a few big puffs are bold shapes with no
// stars around them, so at 16 px the icon still reads as a white rocket on a white cloud
// with an orange spark between them.
import AppKit
import SwiftUI

enum IconColors {
    static let primary = Color(red: 0.30, green: 0.87, blue: 0.62)
    static let secondary = Color(red: 0.00, green: 0.77, blue: 0.65)
    static let deepTeal = Color(red: 0.02, green: 0.50, blue: 0.56)
    static let canvasTop = Color(red: 0.13, green: 0.12, blue: 0.24)
    static let canvasBottom = Color(red: 0.05, green: 0.045, blue: 0.10)
    static let hullLight = Color.white
    static let hullShade = Color(red: 0.76, green: 0.80, blue: 0.86)
    static let window = Color(red: 0.07, green: 0.10, blue: 0.22)
    static let nozzle = Color(red: 0.26, green: 0.28, blue: 0.36)
    static let flameCore = Color(red: 1.00, green: 0.96, blue: 0.52)
    static let flameAmber = Color(red: 1.00, green: 0.75, blue: 0.25)
    static let flameOrange = Color(red: 1.00, green: 0.57, blue: 0.16)
    static let smokeLight = Color(red: 0.98, green: 0.98, blue: 1.00)
    static let smokeShade = Color(red: 0.80, green: 0.81, blue: 0.88)
    static let smokeFar = Color(red: 0.66, green: 0.68, blue: 0.78)
    static let smokeGlow = Color(red: 1.00, green: 0.70, blue: 0.38)
    static let brand = LinearGradient(colors: [primary, secondary], startPoint: .topLeading, endPoint: .bottomTrailing)
}

/// Maps the rocket's design space, 100 units wide and 300 tall with the rocket pointing up and
/// its exhaust below, onto the rect a shape draws in. Every part shares it, so they line up.
struct RocketSpace {
    let rect: CGRect

    private var unit: CGFloat { rect.width / 100 }

    func point(_ x: CGFloat, _ y: CGFloat, mirrored: Bool = false) -> CGPoint {
        CGPoint(x: rect.minX + (mirrored ? 100 - x : x) * unit, y: rect.minY + y * unit)
    }

    /// A gradient that runs down the rocket's axis from `top` to `bottom`, rather than across
    /// the whole design space as a shape's fill does.
    static func gradient(_ colors: [Color], from top: CGFloat, to bottom: CGFloat) -> LinearGradient {
        LinearGradient(colors: colors, startPoint: UnitPoint(x: 0.5, y: top / 300), endPoint: UnitPoint(x: 0.5, y: bottom / 300))
    }
}

/// The body: a pointed nose that swells into a round hull and tapers slightly toward the base.
struct Hull: Shape {
    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        var path = Path()
        path.move(to: space.point(50, 4))
        path.addCurve(to: space.point(78, 78), control1: space.point(67, 13), control2: space.point(78, 42))
        path.addCurve(to: space.point(69, 152), control1: space.point(78, 108), control2: space.point(74, 134))
        path.addQuadCurve(to: space.point(31, 152), control: space.point(50, 159))
        path.addCurve(to: space.point(22, 78), control1: space.point(26, 134), control2: space.point(22, 108))
        path.addCurve(to: space.point(50, 4), control1: space.point(22, 42), control2: space.point(33, 13))
        path.closeSubpath()
        return path
    }
}

/// A horizontal band of the design space, clipped to the hull to paint the nose cone.
struct Band: Shape {
    let top: CGFloat
    let bottom: CGFloat

    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        return Path(CGRect(origin: space.point(0, top), size: CGSize(
            width: rect.width,
            height: space.point(0, bottom).y - space.point(0, top).y
        )))
    }
}

/// The two swept-back side fins.
struct SideFins: Shape {
    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        var path = Path()
        for mirrored in [false, true] {
            path.move(to: space.point(74, 98, mirrored: mirrored))
            path.addQuadCurve(to: space.point(99, 152, mirrored: mirrored), control: space.point(98, 112, mirrored: mirrored))
            path.addLine(to: space.point(99, 174, mirrored: mirrored))
            path.addQuadCurve(to: space.point(62, 150, mirrored: mirrored), control: space.point(80, 152, mirrored: mirrored))
            path.closeSubpath()
        }
        return path
    }
}

/// The bell the flame comes out of.
struct Nozzle: Shape {
    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        var path = Path()
        path.move(to: space.point(37, 148))
        path.addLine(to: space.point(63, 148))
        path.addLine(to: space.point(60, 162))
        path.addLine(to: space.point(40, 162))
        path.closeSubpath()
        return path
    }
}

/// A circle in the design space.
struct Disc: Shape {
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat

    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        let center = space.point(x, y)
        let size = space.point(radius, 0).x - space.point(0, 0).x
        return Path(ellipseIn: CGRect(x: center.x - size, y: center.y - size, width: size * 2, height: size * 2))
    }
}

/// A teardrop down the rocket's axis: it leaves the nozzle narrower, swells to `width` units
/// and narrows to a point at `tip`.
struct Flame: Shape {
    let width: CGFloat
    let tip: CGFloat

    private let top: CGFloat = 158

    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        let half = width / 2
        let length = tip - top
        var path = Path()
        path.move(to: space.point(50 - half * 0.6, top))
        path.addCurve(
            to: space.point(50, tip),
            control1: space.point(50 - half * 1.25, top + length * 0.3),
            control2: space.point(50 - half * 0.55, top + length * 0.75)
        )
        path.addCurve(
            to: space.point(50 + half * 0.6, top),
            control1: space.point(50 + half * 0.55, top + length * 0.75),
            control2: space.point(50 + half * 1.25, top + length * 0.3)
        )
        path.addQuadCurve(to: space.point(50 - half * 0.6, top), control: space.point(50, top - 6))
        path.closeSubpath()
        return path
    }
}

/// The rocket itself, pointing up in its design space.
struct Rocket: View {
    var body: some View {
        ZStack {
            SideFins().fill(IconColors.brand)
            Nozzle().fill(LinearGradient(colors: [IconColors.nozzle, IconColors.window], startPoint: .leading, endPoint: .trailing))
            hull
            window
        }
    }

    private var hull: some View {
        ZStack {
            Hull().fill(LinearGradient(colors: [IconColors.hullLight, IconColors.hullShade], startPoint: .leading, endPoint: .trailing))
            Band(top: 0, bottom: 44).fill(IconColors.brand)
            Band(top: 44, bottom: 50).fill(IconColors.deepTeal.opacity(0.6))
            Band(top: 140, bottom: 160).fill(IconColors.brand)
        }
        .clipShape(Hull())
    }

    private var window: some View {
        ZStack {
            Disc(x: 50, y: 86, radius: 16).fill(IconColors.brand)
            Disc(x: 50, y: 86, radius: 11).fill(LinearGradient(colors: [IconColors.deepTeal, IconColors.window], startPoint: .topLeading, endPoint: .bottomTrailing))
            Disc(x: 46, y: 82, radius: 3.4).fill(.white.opacity(0.9))
        }
    }
}

/// The flame and its glow.
struct Exhaust: View {
    var body: some View {
        ZStack {
            Flame(width: 74, tip: 262).fill(IconColors.flameOrange.opacity(0.55)).blur(radius: 34)
            Flame(width: 50, tip: 250).fill(IconColors.flameOrange).blur(radius: 14)
            Flame(width: 42, tip: 244).fill(RocketSpace.gradient([IconColors.flameCore, IconColors.flameAmber, IconColors.flameOrange], from: 160, to: 230))
            Flame(width: 24, tip: 212).fill(RocketSpace.gradient([.white, IconColors.flameCore], from: 160, to: 212))
        }
    }
}

/// The rocket with its flame, upright and centered, a little above the middle of the icon.
struct Mark: View {
    /// The size of the rocket's design space, 2.7 px per unit.
    private let size = CGSize(width: 270, height: 810)

    var body: some View {
        ZStack {
            Exhaust()
            Rocket().shadow(color: .black.opacity(0.35), radius: 16, x: 8, y: 8)
        }
        .frame(width: size.width, height: size.height)
        .offset(y: 51)
    }
}

/// One round puff of smoke, in the 824 pt space of the icon's body.
struct Puff {
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat

    func circle(in rect: CGRect) -> CGRect {
        let scale = rect.width / 824
        return CGRect(
            x: rect.minX + (x - radius) * scale,
            y: rect.minY + (y - radius) * scale,
            width: radius * 2 * scale,
            height: radius * 2 * scale
        )
    }

    /// Lit from the top and shaded toward the bottom of this puff, not of the whole cloud.
    func shading(_ colors: [Color]) -> LinearGradient {
        LinearGradient(
            colors: colors,
            startPoint: UnitPoint(x: x / 824, y: (y - radius) / 824),
            endPoint: UnitPoint(x: x / 824, y: (y + radius) / 824)
        )
    }
}

/// A cloud made of overlapping puffs.
struct SmokeCloud: Shape {
    let puffs: [Puff]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for puff in puffs {
            path.addEllipse(in: puff.circle(in: rect))
        }
        return path
    }
}

/// The launch cloud: puffs that spread sideways from under the flame, bigger at the base and
/// toward the edges, with the flame's glow on the top of the nearest ones.
struct Smoke: View {
    /// The puffs behind, higher up and darker, which the front puffs overlap.
    private let back = [
        Puff(x: 120, y: 610, radius: 125),
        Puff(x: 704, y: 610, radius: 125),
        Puff(x: 270, y: 660, radius: 100),
        Puff(x: 554, y: 660, radius: 100)
    ]

    /// The puffs in front, from the one the flame pushes into out to the big ones at the base.
    private let front = [
        Puff(x: 412, y: 740, radius: 92),
        Puff(x: 40, y: 770, radius: 170),
        Puff(x: 784, y: 770, radius: 170),
        Puff(x: 240, y: 800, radius: 150),
        Puff(x: 584, y: 800, radius: 150),
        Puff(x: 412, y: 840, radius: 150)
    ]

    var body: some View {
        ZStack {
            puffs(back, colors: [IconColors.smokeLight, IconColors.smokeFar])
            puffs(front, colors: [IconColors.smokeLight, IconColors.smokeShade])
            RadialGradient(
                stops: [
                    .init(color: IconColors.flameAmber, location: 0),
                    .init(color: IconColors.smokeGlow.opacity(0.75), location: 0.35),
                    .init(color: IconColors.smokeGlow.opacity(0), location: 1)
                ],
                center: UnitPoint(x: 0.5, y: 650.0 / 824),
                startRadius: 0,
                endRadius: 190
            )
            .clipShape(SmokeCloud(puffs: back + front))
        }
    }

    private func puffs(_ puffs: [Puff], colors: [Color]) -> some View {
        ZStack {
            ForEach(puffs.indices, id: \.self) { index in
                SmokeCloud(puffs: [puffs[index]])
                    .fill(puffs[index].shading(colors))
                    .shadow(color: IconColors.canvasBottom.opacity(0.22), radius: 10, y: -6)
            }
        }
    }
}

/// Rounded square body on the standard macOS icon grid: 824 pt inside a 1024 pt canvas.
struct IconBody: View {
    private let shape = RoundedRectangle(cornerRadius: 185, style: .continuous)

    var body: some View {
        ZStack {
            LinearGradient(colors: [IconColors.canvasTop, IconColors.canvasBottom], startPoint: .top, endPoint: .bottom)
            glow(IconColors.secondary, at: .topTrailing, radius: 620, opacity: 0.35)
            glow(IconColors.deepTeal, at: .bottomLeading, radius: 600, opacity: 0.35)
            Mark()
            Smoke()
        }
        .frame(width: 824, height: 824)
        .clipShape(shape)
        .overlay(shape.strokeBorder(.white.opacity(0.12), lineWidth: 2))
        .shadow(color: .black.opacity(0.35), radius: 14, y: 10)
    }

    private func glow(_ color: Color, at center: UnitPoint, radius: CGFloat, opacity: Double) -> some View {
        RadialGradient(colors: [color.opacity(opacity), .clear], center: center, startRadius: 10, endRadius: radius)
    }
}

struct AppIcon: View {
    var body: some View {
        IconBody()
            .frame(width: 1024, height: 1024)
    }
}

@MainActor
func renderIcon(to url: URL) throws {
    let renderer = ImageRenderer(content: AppIcon())
    renderer.scale = 1
    guard let image = renderer.cgImage,
          let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    try data.write(to: url)
}

let arguments = CommandLine.arguments
guard arguments.count == 2 else {
    FileHandle.standardError.write(Data("Usage: render-app-icon.swift <output.png>\n".utf8))
    exit(1)
}
try MainActor.assumeIsolated {
    try renderIcon(to: URL(filePath: arguments[1]))
}
