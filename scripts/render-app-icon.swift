#!/usr/bin/env swift
// Renders the 1024 px master of the app icon as a PNG.
//
// Usage: swift scripts/render-app-icon.swift <output.png>
//
// The icon is a rocket lifting off toward the top right, for a Mac that goes faster once
// it's optimized. It follows the app's visual language: a dark canvas lit by teal glows, a
// white hull with a nose cone, fins and window in the mint of FeatureTheme.systemJunk, and a flame
// in the warm colors of maintenance and large files that leaves a glowing trail and a few
// speed lines behind. The shapes are bold so the rocket still reads at 16 px.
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
    static let flameMagenta = Color(red: 1.00, green: 0.50, blue: 0.87)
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
    static func gradient(_ stops: [Gradient.Stop], from top: CGFloat, to bottom: CGFloat) -> LinearGradient {
        LinearGradient(stops: stops, startPoint: UnitPoint(x: 0.5, y: top / 300), endPoint: UnitPoint(x: 0.5, y: bottom / 300))
    }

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

/// A teardrop down the rocket's axis, `width` units wide at `top` and pointed at `tip`.
struct Flame: Shape {
    var top: CGFloat = 158
    let width: CGFloat
    let tip: CGFloat

    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        let half = width / 2
        let length = tip - top
        var path = Path()
        path.move(to: space.point(50 - half, top))
        path.addCurve(
            to: space.point(50, tip),
            control1: space.point(50 - half * 1.15, top + length * 0.45),
            control2: space.point(50 - half * 0.35, top + length * 0.8)
        )
        path.addCurve(
            to: space.point(50 + half, top),
            control1: space.point(50 + half * 0.35, top + length * 0.8),
            control2: space.point(50 + half * 1.15, top + length * 0.45)
        )
        path.addQuadCurve(to: space.point(50 - half, top), control: space.point(50, top - 8))
        path.closeSubpath()
        return path
    }
}

/// A rounded streak along the rocket's axis, from `top` down to `bottom`, centered on `x`.
struct Streak: Shape {
    let x: CGFloat
    let top: CGFloat
    let bottom: CGFloat
    let width: CGFloat

    func path(in rect: CGRect) -> Path {
        let space = RocketSpace(rect: rect)
        let topLeft = space.point(x - width / 2, top)
        let bottomRight = space.point(x + width / 2, bottom)
        let frame = CGRect(x: topLeft.x, y: topLeft.y, width: bottomRight.x - topLeft.x, height: bottomRight.y - topLeft.y)
        return Path(roundedRect: frame, cornerRadius: frame.width / 2)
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

/// The flame, the glowing trail it leaves and the speed lines beside it.
struct Exhaust: View {
    var body: some View {
        ZStack {
            trail
            speedLines
            Flame(width: 56, tip: 250).fill(IconColors.flameOrange.opacity(0.45)).blur(radius: 36)
            Flame(width: 40, tip: 236).fill(IconColors.flameOrange).blur(radius: 18)
            Flame(width: 30, tip: 226).fill(RocketSpace.gradient([IconColors.flameCore, IconColors.flameAmber, IconColors.flameOrange], from: 160, to: 226))
            Flame(width: 17, tip: 200).fill(RocketSpace.gradient([.white, IconColors.flameCore], from: 160, to: 200))
        }
    }

    private var trail: some View {
        Flame(top: 170, width: 34, tip: 285)
            .fill(RocketSpace.gradient(
                [
                    .init(color: IconColors.flameOrange.opacity(0.95), location: 0),
                    .init(color: IconColors.flameMagenta.opacity(0.55), location: 0.5),
                    .init(color: .clear, location: 1)
                ],
                from: 170,
                to: 275
            ))
            .blur(radius: 18)
    }

    private var speedLines: some View {
        ZStack {
            speedLine(x: 8, top: 158, bottom: 230)
            speedLine(x: 92, top: 176, bottom: 232)
        }
    }

    private func speedLine(x: CGFloat, top: CGFloat, bottom: CGFloat) -> some View {
        Streak(x: x, top: top, bottom: bottom, width: 8)
            .fill(RocketSpace.gradient([.white.opacity(0.8), IconColors.primary.opacity(0.45), .clear], from: top, to: bottom))
    }
}

/// Four-pointed star with concave sides.
struct Sparkle: Shape {
    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let pinch = radius * 0.16
        let tips = [
            CGPoint(x: center.x, y: center.y - radius),
            CGPoint(x: center.x + radius, y: center.y),
            CGPoint(x: center.x, y: center.y + radius),
            CGPoint(x: center.x - radius, y: center.y)
        ]
        let controls = [
            CGPoint(x: center.x + pinch, y: center.y - pinch),
            CGPoint(x: center.x + pinch, y: center.y + pinch),
            CGPoint(x: center.x - pinch, y: center.y + pinch),
            CGPoint(x: center.x - pinch, y: center.y - pinch)
        ]
        var path = Path()
        path.move(to: tips[0])
        for index in tips.indices {
            path.addQuadCurve(to: tips[(index + 1) % tips.count], control: controls[index])
        }
        path.closeSubpath()
        return path
    }
}

/// The rocket with its exhaust, tilted to fly toward the top right, and a few stars.
struct Mark: View {
    /// The size of the rocket's design space, 3.2 px per unit.
    private let size = CGSize(width: 320, height: 960)

    var body: some View {
        ZStack {
            star(size: 70, x: -250, y: -230)
            star(size: 40, x: -120, y: -300)
            star(size: 46, x: 270, y: 150)
            ZStack {
                Exhaust()
                Rocket().shadow(color: .black.opacity(0.35), radius: 16, x: 10, y: 0)
            }
            .frame(width: size.width, height: size.height)
            .rotationEffect(.degrees(45))
            .offset(x: -98, y: 98)
        }
    }

    private func star(size: CGFloat, x: CGFloat, y: CGFloat) -> some View {
        ZStack {
            Sparkle().fill(IconColors.primary).blur(radius: size * 0.2)
            Sparkle().fill(LinearGradient(colors: [.white, IconColors.primary], startPoint: .top, endPoint: .bottom))
        }
        .frame(width: size, height: size)
        .offset(x: x, y: y)
        .opacity(0.85)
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
