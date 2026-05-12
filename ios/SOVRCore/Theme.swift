//
//  Theme.swift
//

import SwiftUI

enum Theme {
    // Obsidian operator-console palette
    static let bg = Color(red: 0.024, green: 0.031, blue: 0.039)        // #06080A
    static let surface = Color(red: 0.047, green: 0.059, blue: 0.075)   // #0C0F13
    static let surfaceElevated = Color(red: 0.067, green: 0.082, blue: 0.102) // #111521
    static let border = Color.white.opacity(0.06)
    static let borderStrong = Color.white.opacity(0.12)

    // Signal colors
    static let emerald = Color(red: 0.063, green: 0.878, blue: 0.627)   // #10E0A0 — mechanical truth
    static let emeraldDim = Color(red: 0.063, green: 0.878, blue: 0.627).opacity(0.18)
    static let gold = Color(red: 0.878, green: 0.702, blue: 0.255)      // #E0B341 — SVT / sovereign
    static let amber = Color(red: 0.984, green: 0.643, blue: 0.000)     // #FBA400
    static let crimson = Color(red: 0.996, green: 0.337, blue: 0.388)   // #FE5663
    static let violet = Color(red: 0.451, green: 0.376, blue: 0.996)    // #7360FE
    static let cyan = Color(red: 0.235, green: 0.886, blue: 0.961)      // #3CE2F5

    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.62)
    static let textTertiary = Color.white.opacity(0.38)

    static let mono = Font.system(.caption, design: .monospaced)
    static let monoLarge = Font.system(.subheadline, design: .monospaced).weight(.medium)
    static let display = Font.system(size: 34, weight: .bold, design: .rounded)
    static let displayLarge = Font.system(size: 44, weight: .heavy, design: .rounded)
}

extension View {
    func panel(padding: CGFloat = 16) -> some View {
        self
            .padding(padding)
            .background(Theme.surface)
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(Theme.border, lineWidth: 1)
            )
            .clipShape(.rect(cornerRadius: 16))
    }

    func sectionLabel() -> some View {
        self
            .font(.system(size: 11, weight: .bold, design: .monospaced))
            .tracking(1.6)
            .foregroundStyle(Theme.textTertiary)
            .textCase(.uppercase)
    }
}

struct StarfieldBackground: View {
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            // Subtle radial glow
            RadialGradient(
                colors: [Theme.emerald.opacity(0.10), .clear],
                center: .topLeading,
                startRadius: 20,
                endRadius: 420
            )
            .ignoresSafeArea()
            RadialGradient(
                colors: [Theme.gold.opacity(0.06), .clear],
                center: .bottomTrailing,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()
        }
    }
}
