//
//  DashboardView.swift
//

import SwiftUI

struct DashboardView: View {
    @Environment(GatewayService.self) private var gw

    var body: some View {
        ZStack {
            StarfieldBackground()

            ScrollView {
                VStack(spacing: 14) {
                    header
                    kpiGrid
                    volumePanel
                    healthPanel
                    feedPanel
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    // MARK: Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    PulseDot(tint: gw.connected ? Theme.emerald : Theme.crimson)
                    Text(gw.connected ? "GATEWAY LIVE" : "OFFLINE")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .tracking(1.6)
                        .foregroundStyle(gw.connected ? Theme.emerald : Theme.crimson)
                }
                Text("SOVR Core")
                    .font(Theme.displayLarge)
                    .foregroundStyle(Theme.textPrimary)
                Text("The ledger does not lie.")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.textTertiary)
                    .tracking(0.6)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(Date(), style: .time)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundStyle(Theme.textSecondary)
                Text("UTC \(timezone)")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(.top, 12)
    }

    private var timezone: String {
        let s = TimeZone.current.abbreviation() ?? "—"
        return s
    }

    // MARK: KPI grid

    private var kpiGrid: some View {
        let cols = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]
        return LazyVGrid(columns: cols, spacing: 12) {
            KPICard(
                label: "Total Assets",
                value: usd(gw.totalAssetsUSD),
                sub: "USD across rails",
                tint: Theme.emerald, icon: "dollarsign.circle.fill",
                trend: 2.4
            )
            KPICard(
                label: "Sovereign Value",
                value: "Ƨ\(formattedMajor(gw.totalSVT))",
                sub: "SVT in circulation",
                tint: Theme.gold, icon: "seal.fill",
                trend: 0.8
            )
            KPICard(
                label: "Posted Today",
                value: "\(gw.postedToday)",
                sub: "Two-phase committed",
                tint: Theme.cyan, icon: "checkmark.seal.fill",
                trend: 12.1
            )
            KPICard(
                label: "Pending",
                value: "\(gw.pendingCount)",
                sub: "Awaiting commit",
                tint: Theme.amber, icon: "hourglass",
                trend: gw.pendingCount > 4 ? -3.2 : 1.1
            )
        }
    }

    // MARK: Volume panel

    private var volumePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Throughput · /min").sectionLabel()
                Spacer()
                Pill(text: "REAL-TIME", tint: Theme.emerald, icon: "dot.radiowaves.left.and.right")
            }
            HStack(alignment: .lastTextBaseline, spacing: 6) {
                Text("\(Int(gw.volumeSeries.last ?? 0))")
                    .font(Theme.display)
                    .foregroundStyle(Theme.textPrimary)
                Text("txn/min")
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.textTertiary)
                Spacer()
            }
            Sparkline(values: gw.volumeSeries, tint: Theme.emerald)
                .frame(height: 70)
        }
        .panel()
    }

    // MARK: Health

    private var healthPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("System Health").sectionLabel()
                Spacer()
                Pill(text: gw.health.chainVerified ? "VERIFIED" : "DRIFT",
                     tint: gw.health.chainVerified ? Theme.emerald : Theme.crimson,
                     icon: "checkmark.shield.fill")
            }
            VStack(spacing: 10) {
                healthRow("Double-entry integrity", value: gw.health.ledgerOk ? "OK" : "FAIL",
                          tint: gw.health.ledgerOk ? Theme.emerald : Theme.crimson)
                healthRow("Hash chain", value: "h=\(gw.chain.first?.height ?? 0)", tint: Theme.cyan)
                healthRow("p99 latency", value: "\(gw.health.p99LatencyMs)ms",
                          tint: gw.health.p99LatencyMs < 60 ? Theme.emerald : Theme.amber)
                healthRow("Nodes", value: "\(gw.health.nodesOnline)/\(gw.health.nodesTotal)",
                          tint: Theme.emerald)
                healthRow("Last seal", value: relativeTime(gw.health.lastSeal), tint: Theme.violet)
            }
        }
        .panel()
    }

    private func healthRow(_ label: String, value: String, tint: Color) -> some View {
        HStack {
            Circle().fill(tint).frame(width: 6, height: 6).shadow(color: tint.opacity(0.6), radius: 4)
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundStyle(tint)
        }
    }

    // MARK: Feed

    private var feedPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Live Transaction Feed").sectionLabel()
                Spacer()
                Pill(text: "STREAM", tint: Theme.cyan, icon: "waveform")
            }
            VStack(spacing: 0) {
                ForEach(Array(gw.transactions.prefix(8))) { txn in
                    TxnRow(txn: txn)
                    if txn.id != gw.transactions.prefix(8).last?.id {
                        Divider().overlay(Theme.border)
                    }
                }
            }
        }
        .panel(padding: 14)
    }

    // MARK: helpers

    private func usd(_ minor: Int64) -> String {
        let major = Double(minor) / 100.0
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        return "$\(f.string(from: NSNumber(value: major)) ?? "0")"
    }

    private func formattedMajor(_ minor: Int64) -> String {
        let major = Double(minor) / 100.0
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        return f.string(from: NSNumber(value: major)) ?? "0"
    }

    private func relativeTime(_ d: Date) -> String {
        let s = Int(-d.timeIntervalSinceNow)
        if s < 60 { return "\(s)s ago" }
        if s < 3600 { return "\(s / 60)m ago" }
        return "\(s / 3600)h ago"
    }
}

// MARK: - Transaction row

struct TxnRow: View {
    let txn: Transaction

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: txn.rail.icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(txn.state.tint)
                .frame(width: 32, height: 32)
                .background(txn.state.tint.opacity(0.12), in: .rect(cornerRadius: 9))
                .overlay(
                    RoundedRectangle(cornerRadius: 9).strokeBorder(txn.state.tint.opacity(0.3), lineWidth: 0.5)
                )

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(txn.memo)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Pill(text: txn.state.rawValue, tint: txn.state.tint)
                }
                HStack(spacing: 6) {
                    Text(txn.rail.label)
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Theme.textTertiary)
                    Text("·").foregroundStyle(Theme.textTertiary)
                    Text(txn.originApp)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.textTertiary)
                    Text("·").foregroundStyle(Theme.textTertiary)
                    HashChip(hash: txn.hash, tint: Theme.emerald.opacity(0.7))
                }
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 3) {
                Text(txn.amountFormatted)
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .foregroundStyle(txn.denomination.tint)
                Text(timeAgo(txn.createdAt))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(.vertical, 10)
        .transition(.move(edge: .top).combined(with: .opacity))
    }

    private func timeAgo(_ d: Date) -> String {
        let s = Int(-d.timeIntervalSinceNow)
        if s < 5 { return "now" }
        if s < 60 { return "\(s)s" }
        if s < 3600 { return "\(s / 60)m" }
        return "\(s / 3600)h"
    }
}
