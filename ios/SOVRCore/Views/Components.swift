//
//  Components.swift
//  Shared visual primitives for the operator console.
//

import SwiftUI

// MARK: - Pulse dot for live status

struct PulseDot: View {
    let tint: Color
    @State private var pulse = false
    var body: some View {
        ZStack {
            Circle().fill(tint.opacity(0.25))
                .frame(width: 18, height: 18)
                .scaleEffect(pulse ? 1.8 : 0.8)
                .opacity(pulse ? 0 : 0.9)
                .animation(.easeOut(duration: 1.6).repeatForever(autoreverses: false), value: pulse)
            Circle().fill(tint).frame(width: 8, height: 8)
                .shadow(color: tint.opacity(0.8), radius: 6)
        }
        .onAppear { pulse = true }
    }
}

// MARK: - KPI card

struct KPICard: View {
    let label: String
    let value: String
    let sub: String?
    let tint: Color
    let icon: String
    var trend: Double? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(tint)
                    .frame(width: 26, height: 26)
                    .background(tint.opacity(0.14), in: .rect(cornerRadius: 8))
                Spacer()
                if let trend {
                    HStack(spacing: 3) {
                        Image(systemName: trend >= 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 9, weight: .bold))
                        Text(String(format: "%.1f%%", abs(trend)))
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    }
                    .foregroundStyle(trend >= 0 ? Theme.emerald : Theme.crimson)
                }
            }
            Text(label).sectionLabel()
            Text(value)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            if let sub {
                Text(sub)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .panel()
    }
}

// MARK: - Sparkline

struct Sparkline: View {
    let values: [Double]
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            let maxV = (values.max() ?? 1)
            let minV = (values.min() ?? 0)
            let range = max(0.0001, maxV - minV)
            let w = geo.size.width
            let h = geo.size.height

            let points: [CGPoint] = values.enumerated().map { idx, v in
                let x = w * CGFloat(idx) / CGFloat(max(1, values.count - 1))
                let y = h - (CGFloat((v - minV) / range) * (h - 4)) - 2
                return CGPoint(x: x, y: y)
            }

            ZStack {
                // Fill
                Path { p in
                    guard let first = points.first else { return }
                    p.move(to: CGPoint(x: first.x, y: h))
                    p.addLine(to: first)
                    for pt in points.dropFirst() { p.addLine(to: pt) }
                    if let last = points.last { p.addLine(to: CGPoint(x: last.x, y: h)) }
                    p.closeSubpath()
                }
                .fill(LinearGradient(colors: [tint.opacity(0.35), tint.opacity(0.02)],
                                     startPoint: .top, endPoint: .bottom))

                // Stroke
                Path { p in
                    guard let first = points.first else { return }
                    p.move(to: first)
                    for pt in points.dropFirst() { p.addLine(to: pt) }
                }
                .stroke(tint, style: .init(lineWidth: 1.6, lineCap: .round, lineJoin: .round))
                .shadow(color: tint.opacity(0.6), radius: 4)
            }
        }
    }
}

// MARK: - Status pill

struct Pill: View {
    let text: String
    let tint: Color
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let icon {
                Image(systemName: icon).font(.system(size: 9, weight: .bold))
            }
            Text(text)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .tracking(0.8)
        }
        .padding(.horizontal, 7).padding(.vertical, 4)
        .foregroundStyle(tint)
        .background(tint.opacity(0.14), in: .rect(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(tint.opacity(0.35), lineWidth: 0.5))
    }
}

// MARK: - Truncated hash

struct HashChip: View {
    let hash: String
    var truncated: Bool = true
    var tint: Color = Theme.emerald

    var displayed: String {
        guard truncated, hash.count > 14 else { return hash }
        return "\(hash.prefix(8))…\(hash.suffix(6))"
    }

    var body: some View {
        Text(displayed)
            .font(.system(size: 11, design: .monospaced))
            .foregroundStyle(tint.opacity(0.9))
    }
}
