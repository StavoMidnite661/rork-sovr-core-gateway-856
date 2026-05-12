//
//  LedgerView.swift
//

import SwiftUI

struct LedgerView: View {
    @Environment(GatewayService.self) private var gw
    @State private var filter: AccountKind? = nil
    @State private var selected: LedgerAccount? = nil

    var filtered: [LedgerAccount] {
        guard let filter else { return gw.accounts }
        return gw.accounts.filter { $0.kind == filter }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        summary
                        filters
                        VStack(spacing: 10) {
                            ForEach(filtered) { acc in
                                Button { selected = acc } label: {
                                    AccountRow(account: acc)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Ledger")
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $selected) { acc in
                AccountDetailSheet(account: acc)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    private var summary: some View {
        HStack(spacing: 12) {
            denomSummary(.USD)
            denomSummary(.SVT)
            denomSummary(.USDC)
        }
    }

    private func denomSummary(_ d: Denomination) -> some View {
        let total = gw.accounts.filter { $0.denomination == d }
            .reduce(Int64(0)) { $0 + max(0, $1.balanceMinor) }
        let major = Double(total) / 100.0
        let f = NumberFormatter(); f.numberStyle = .decimal; f.maximumFractionDigits = 0
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Text(d.symbol)
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                Text(d.rawValue)
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .tracking(1)
            }
            .foregroundStyle(d.tint)
            Text(f.string(from: NSNumber(value: major)) ?? "0")
                .font(.system(size: 18, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .panel(padding: 12)
    }

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(label: "All", active: filter == nil) { filter = nil }
                ForEach(AccountKind.allCases) { kind in
                    FilterChip(label: kind.label, tint: kind.tint, active: filter == kind) {
                        filter = (filter == kind) ? nil : kind
                    }
                }
            }
        }
        .contentMargins(.horizontal, 0)
    }
}

private struct FilterChip: View {
    let label: String
    var tint: Color = Theme.emerald
    let active: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .tracking(0.8)
                .textCase(.uppercase)
                .foregroundStyle(active ? Theme.bg : tint)
                .padding(.horizontal, 12).padding(.vertical, 7)
                .background(active ? tint : tint.opacity(0.12), in: .rect(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(tint.opacity(active ? 0 : 0.35), lineWidth: 0.5)
                )
        }
        .buttonStyle(.plain)
    }
}

struct AccountRow: View {
    let account: LedgerAccount
    var body: some View {
        HStack(spacing: 12) {
            VStack(spacing: 4) {
                Rectangle().fill(account.kind.tint).frame(width: 3, height: 30)
                    .clipShape(.rect(cornerRadius: 2))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(account.name)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                HStack(spacing: 6) {
                    Text(account.code)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.textTertiary)
                    Pill(text: account.kind.label.uppercased(), tint: account.kind.tint)
                }
            }
            Spacer(minLength: 6)
            VStack(alignment: .trailing, spacing: 2) {
                Text(account.balanceFormatted)
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text(account.denomination.rawValue)
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(account.denomination.tint)
            }
        }
        .padding(12)
        .background(Theme.surface)
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.border, lineWidth: 1))
        .clipShape(.rect(cornerRadius: 14))
    }
}

private struct AccountDetailSheet: View {
    let account: LedgerAccount
    @Environment(GatewayService.self) private var gw

    var relatedTxns: [Transaction] {
        gw.transactions.filter { txn in
            txn.entries.contains { $0.accountId == account.id }
        }.prefix(20).map { $0 }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 8) {
                        Pill(text: account.kind.label.uppercased(), tint: account.kind.tint)
                        Text(account.balanceFormatted)
                            .font(Theme.displayLarge)
                            .foregroundStyle(account.denomination.tint)
                        Text(account.code)
                            .font(.system(size: 11, weight: .medium, design: .monospaced))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .panel()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Entries").sectionLabel()
                        if relatedTxns.isEmpty {
                            Text("No recent activity")
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(Theme.textTertiary)
                                .padding(.vertical, 12)
                        } else {
                            ForEach(relatedTxns) { txn in
                                TxnRow(txn: txn)
                                if txn.id != relatedTxns.last?.id {
                                    Divider().overlay(Theme.border)
                                }
                            }
                        }
                    }
                    .panel(padding: 14)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle(account.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }
}
