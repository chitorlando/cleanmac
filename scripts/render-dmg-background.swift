#!/usr/bin/env swift
// Draws the installer artwork at 1x/2x and a clearly separate layout preview.
// The real draggable icons and their labels are supplied by Finder, not painted.
import AppKit
import SwiftUI

struct DMGLayout: Decodable {
    let width, height, iconSize, iconY, appX, applicationsX: CGFloat
}

private let ink = Color(red: 0.08, green: 0.19, blue: 0.20)
private let muted = Color(red: 0.32, green: 0.43, blue: 0.43)
private let teal = Color(red: 0.08, green: 0.48, blue: 0.39)

struct InstallerArtwork: View {
    let layout: DMGLayout
    let appIcon: NSImage
    var preview = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.white
            Ellipse()
                .fill(Color(red: 0.73, green: 0.94, blue: 0.86).opacity(0.65))
                .frame(width: 520, height: 350)
                .blur(radius: 90)
                .position(x: 630, y: 140)
            Ellipse()
                .fill(Color(red: 0.75, green: 0.88, blue: 0.96).opacity(0.4))
                .frame(width: 420, height: 280)
                .blur(radius: 85)
                .position(x: 100, y: 280)

            HStack(spacing: 9) {
                Image(nsImage: appIcon).resizable().frame(width: 30, height: 30)
                Text("RocketMac").font(.system(size: 19, weight: .semibold))
                Spacer()
                Text("INSTALACIÓN / INSTALL")
                    .font(.system(size: 10, weight: .semibold)).tracking(1.2)
                    .foregroundStyle(teal)
            }
            .frame(width: layout.width - 96)
            .position(x: layout.width / 2, y: 44)

            VStack(spacing: 9) {
                Text("Instala RocketMac")
                    .font(.system(size: 32, weight: .semibold, design: .rounded))
                Text("1 · Arrastra la app a Aplicaciones.")
                    .font(.system(size: 15, weight: .medium))
                Text("1 · Drag the app into Applications.")
                    .font(.system(size: 13)).foregroundStyle(muted)
            }
            .position(x: layout.width / 2, y: 130)

            iconWell(at: layout.appX, destination: false)
            iconWell(at: layout.applicationsX, destination: true)

            VStack(spacing: 14) {
                Image(systemName: "arrow.right")
                    .font(.system(size: 40, weight: .ultraLight))
                Text("ARRASTRA / DRAG")
                    .font(.system(size: 9, weight: .semibold)).tracking(1.4)
            }
            .foregroundStyle(teal)
            .position(x: layout.width / 2, y: layout.iconY + 12)

            HStack(spacing: 16) {
                Text("2").font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(teal)
                    .frame(width: 32, height: 32)
                    .background(.white, in: Circle())
                VStack(alignment: .leading, spacing: 5) {
                    Text("Abre RocketMac desde Aplicaciones.")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Then open RocketMac from Applications.")
                        .font(.system(size: 12)).foregroundStyle(muted)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 18, weight: .light)).foregroundStyle(teal)
            }
            .padding(.horizontal, 22)
            .frame(width: layout.width - 96, height: 76)
            .background(Color(red: 0.91, green: 0.96, blue: 0.94), in: RoundedRectangle(cornerRadius: 19))
            .position(x: layout.width / 2, y: 432)

            Text("La app seguirá en esta ventana. Abre la copia en Aplicaciones. / The app stays here. Open the copy in Applications.")
                .font(.system(size: 11)).foregroundStyle(muted)
                .position(x: layout.width / 2, y: 495)
        }
        .foregroundStyle(ink)
        .frame(width: layout.width, height: layout.height)
        .clipped()
        .environment(\.colorScheme, .light)
    }

    private func iconWell(at x: CGFloat, destination: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 27)
                .fill(.white.opacity(destination ? 0.85 : 0.75))
                .shadow(color: ink.opacity(0.035), radius: 20, y: 8)
            RoundedRectangle(cornerRadius: 27)
                .strokeBorder(destination ? teal.opacity(0.27) : ink.opacity(0.08), lineWidth: 1)
            if preview {
                Image(nsImage: destination ? NSWorkspace.shared.icon(forFile: "/Applications") : appIcon)
                    .resizable().frame(width: layout.iconSize, height: layout.iconSize)
                    .offset(y: -17)
                Text(destination ? "Applications" : "RocketMac")
                    .font(.system(size: 14)).offset(y: 57)
            }
        }
        .frame(width: 202, height: 180)
        .position(x: x, y: layout.iconY + 17)
    }
}

@MainActor
func render(_ artwork: InstallerArtwork, scale: CGFloat) throws -> NSBitmapImageRep {
    let renderer = ImageRenderer(content: artwork)
    renderer.scale = scale
    guard let image = renderer.cgImage else { throw CocoaError(.fileWriteUnknown) }
    let bitmap = NSBitmapImageRep(cgImage: image)
    // Logical size is essential: Finder must not treat the Retina image as a
    // canvas twice the size of its window, which would introduce scrollbars.
    bitmap.size = NSSize(width: artwork.layout.width, height: artwork.layout.height)
    return bitmap
}

let args = CommandLine.arguments
guard args.count == 4 else {
    fatalError("Usage: render-dmg-background.swift layout.json AppIcon.icns output-directory")
}
let layout = try JSONDecoder().decode(DMGLayout.self, from: Data(contentsOf: URL(filePath: args[1])))
let output = URL(filePath: args[3], directoryHint: .isDirectory)
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
guard let icon = NSImage(contentsOfFile: args[2]) else { fatalError("Missing app icon") }
try MainActor.assumeIsolated {
    let artwork = InstallerArtwork(layout: layout, appIcon: icon)
    let retinaBackground = try render(artwork, scale: 2)
    guard let tiff = retinaBackground.representation(using: .tiff, properties: [:]) else {
        throw CocoaError(.fileWriteUnknown)
    }
    try tiff.write(to: output.appending(path: "background.tiff"))
    let preview = try render(InstallerArtwork(layout: layout, appIcon: icon, preview: true), scale: 2)
    try preview.representation(using: .png, properties: [:])!.write(to: output.appending(path: "layout-preview.png"))
}
