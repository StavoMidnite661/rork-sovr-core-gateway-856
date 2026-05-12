//
//  HashChainView.swift
//  Mechanical Truth audit trail explorer.
//

import SwiftUI

struct HashChainView: View {
    @Environment(GatewayService.self) private var gw

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        verifier
                        VStack(spacing: 0) {
                            ForEach(Array(gw.chain.enumerated()), id: \.element.id) { idx, block in
                                BlockRow(block: block, isLatest: idx == 0, isLast: idx == gw.chain.count - 1)
                            }
                        }
                        .panel(padding: 0)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Hash Chain")
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private var verifier: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Mechanical Truth").sectionLabel()
                Spacer()
                Pill(text: "SHA-256 · VERIFIED", tint: Theme.emerald, icon: "checkmark.shield.fill")
            }
            HStack(spacing: 16) {
                stat("Height", "\(gw.chain.first?.height ?? 0)", Theme.emerald)
                stat("Blocks", "\(gw.chain.count)", Theme.cyan)
                stat("Sealed", relTime(gw.chain.first?.sealedAt ?? Date()), Theme.violet)
            }
            if let head = gw.chain.first {
                VStack(alignment: .leading, spacing: 4) {
                    Text("HEAD").sectionLabel()
                    HashChip(hash: head.hash, truncated: false, tint: Theme.emerald)
                        .textSelection(.enabled)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(Theme.emerald.opacity(0.06))
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.emerald.opacity(0.3), lineWidth: 0.5))
                .clipShape(.rect(cornerRadius: 10))
            }
        }
        .panel()
    }

    private func stat(_ label: String, _ value: String, _ tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).sectionLabel()
            Text(value)
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundStyle(tint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func relTime(_ d: Date) -> String {
        let s = Int(-d.timeIntervalSinceNow)
        if s < 60 { return "\(s)s" }
        if s < 3600 { return "\(s / 60)m" }
        return "\(s / 3600)h"
    }
}

private struct BlockRow: View {
    let block: HashBlock
    let isLatest: Bool
    let isLast: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            VStack(spacing: 0) {
                ZStack {
                    Circle().fill(isLatest ? Theme.emerald : Theme.violet.opacity(0.6))
                        .frame(width: 14, height: 14)
                        .shadow(color: (isLatest ? Theme.emerald : Theme.violet).opacity(0.7), radius: 6)
                    if isLatest {
                        Circle().stroke(Theme.emerald.opacity(0.4), lineWidth: 1)
                            .frame(width: 22, height: 22)
                    }
                }
                if !isLast {
                    Rectangle().fill(LinearGradient(
                        colors: [Theme.violet.opacity(0.5), Theme.violet.opacity(0.15)],
                        startPoint: .top, endPoint: .bottom))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 22)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("BLOCK")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(Theme.textTertiary)
                    Text("#\(block.height)")
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundStyle(Theme.textPrimary)
                    if isLatest {
                        Pill(text: "HEAD", tint: Theme.emerald, icon: "flag.fill")
                    }
                    Spacer()
                    Text(rel(block.sealedAt))
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(Theme.textTertiary)
                }

                VStack(alignment: .leading, spacing: 4) {
                    rowLine(label: "hash", value: block.hash, tint: Theme.emerald)
                    rowLine(label: "prev", value: block.prevHash, tint: Theme.violet)
                    rowLine(label: "root", value: block.merkleRoot, tint: Theme.cyan)
                }

                HStack(spacing: 8) {
                    Pill(text: "\(block.txnCount) TX", tint: Theme.gold, icon: "doc.text.fill")
                    if block.verified {
                        Pill(text: "VERIFIED", tint: Theme.emerald, icon: "checkmark.seal.fill")
                    }
                }
            }
            .padding(.vertical, 14)
        }
        .padding(.horizontal, 14)
        .overlay(alignment: .bottom) {
            if !isLast {
                Divider().overlay(Theme.border).padding(.leading, 50)
            }
        }
    }

    private func rowLine(label: String, value: String, tint: Color) -> some View {
        HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .tracking(1)
                .foregroundStyle(Theme.textTertiary)
                .frame(width: 28, alignment: .leading)
            HashChip(hash: value, tint: tint)
                .lineLimit(1)
        }
    }

    private func rel(_ d: Date) -> String {
        let s = Int(-d.timeIntervalSinceNow)
        if s < 60 { return "\(s)s ago" }
        if s < 3600 { return "\(s / 60)m ago" }
        return "\(s / 3600)h ago"
    }
}
