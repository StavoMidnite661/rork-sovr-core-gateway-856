//
//  GatewayService.swift
//  In-memory mock that mirrors the SOVR Core Gateway REST + WebSocket contract.
//  Replace the `seed*` / `tick` internals with real fetches against /v1/* when
//  the Node/Bun backend is up. The view layer doesn't change.
//

import Foundation
import SwiftUI
import CryptoKit
import Observation

@Observable
final class GatewayService {
    // Connection state
    var gatewayURL: String = "https://gateway.sovr.local/v1"
    var wsURL: String = "wss://gateway.sovr.local/v1/stream"
    var connected: Bool = true

    // Live data
    var accounts: [LedgerAccount] = []
    var transactions: [Transaction] = []
    var chain: [HashBlock] = []
    var apps: [ConnectedApp] = []
    var health: SystemHealth = SystemHealth(
        ledgerOk: true, chainVerified: true, pendingTxns: 0,
        p99LatencyMs: 18, nodesOnline: 6, nodesTotal: 6, lastSeal: Date()
    )

    // Sparkline for total ledger volume (last 60 ticks)
    var volumeSeries: [Double] = []

    private var ticker: Task<Void, Never>?

    init() {
        seed()
        startStream()
    }

    deinit { ticker?.cancel() }

    // MARK: - Derived

    var totalAssetsUSD: Int64 {
        accounts
            .filter { $0.kind == .asset && $0.denomination == .USD }
            .reduce(Int64(0)) { $0 + $1.balanceMinor }
    }

    var totalSVT: Int64 {
        accounts
            .filter { $0.denomination == .SVT }
            .reduce(Int64(0)) { $0 + $1.balanceMinor }
    }

    var postedToday: Int {
        let start = Calendar.current.startOfDay(for: Date())
        return transactions.filter { $0.state == .posted && $0.createdAt >= start }.count
    }

    var pendingCount: Int {
        transactions.filter { $0.state == .pending }.count
    }

    // MARK: - Seed

    private func seed() {
        accounts = [
            .init(id: "acc_cash_stripe", code: "1000.CASH.STRIPE", name: "Stripe Operating",
                  kind: .asset, denomination: .USD, balanceMinor: 4_287_412_00),
            .init(id: "acc_cash_bank", code: "1010.CASH.BANK", name: "FRB Settlement",
                  kind: .asset, denomination: .USD, balanceMinor: 12_904_220_00),
            .init(id: "acc_svt_treasury", code: "1100.SVT.TREASURY", name: "SVT Treasury",
                  kind: .asset, denomination: .SVT, balanceMinor: 8_421_000_00),
            .init(id: "acc_escrow_vendor", code: "1200.ESCROW.VENDOR", name: "Vendor Escrow Pool",
                  kind: .escrow, denomination: .USD, balanceMinor: 642_881_00),
            .init(id: "acc_private_credit", code: "1300.PC.OUTSTANDING", name: "Private Credit Issued",
                  kind: .asset, denomination: .USD, balanceMinor: 2_140_550_00),
            .init(id: "acc_liab_customer", code: "2000.LIAB.CUSTOMER", name: "Customer Float",
                  kind: .liability, denomination: .USD, balanceMinor: 4_120_330_00),
            .init(id: "acc_revenue_fees", code: "4000.REV.FEES", name: "Gateway Fees",
                  kind: .revenue, denomination: .USD, balanceMinor: 94_812_00),
            .init(id: "acc_equity", code: "3000.EQUITY", name: "Sovereign Equity",
                  kind: .equity, denomination: .USD, balanceMinor: 18_500_000_00),
        ]

        apps = [
            .init(id: "app_unifiedpay", slug: "unifiedpay-hub", displayName: "UnifiedPay Hub",
                  icon: "creditcard.viewfinder", tint: Theme.cyan, health: .healthy,
                  activeSessions: 1_284, txnPerMin: 42.3, lastHeartbeat: Date(), version: "2.4.1"),
            .init(id: "app_bridge", slug: "rork-sovr-bridge", displayName: "SOVR Bridge",
                  icon: "link.circle.fill", tint: Theme.emerald, health: .healthy,
                  activeSessions: 312, txnPerMin: 11.8, lastHeartbeat: Date(), version: "1.9.0"),
            .init(id: "app_basalt", slug: "basalt-console", displayName: "Basalt Console",
                  icon: "rectangle.stack.fill", tint: Theme.gold, health: .healthy,
                  activeSessions: 24, txnPerMin: 2.1, lastHeartbeat: Date(), version: "0.7.2"),
            .init(id: "app_vendor", slug: "vendor-oracle", displayName: "Vendor Oracle",
                  icon: "antenna.radiowaves.left.and.right", tint: Theme.violet, health: .degraded,
                  activeSessions: 87, txnPerMin: 6.4, lastHeartbeat: Date(), version: "1.2.0"),
            .init(id: "app_audit", slug: "audit-witness", displayName: "Audit Witness",
                  icon: "checkmark.seal.fill", tint: Theme.emerald, health: .healthy,
                  activeSessions: 4, txnPerMin: 0.3, lastHeartbeat: Date(), version: "1.0.4"),
            .init(id: "app_treasury", slug: "treasury-ops", displayName: "Treasury Ops",
                  icon: "building.columns.circle.fill", tint: Theme.amber, health: .healthy,
                  activeSessions: 9, txnPerMin: 0.8, lastHeartbeat: Date(), version: "3.1.0"),
        ]

        // Genesis chain
        var prev = String(repeating: "0", count: 64)
        for h in 0..<24 {
            let merkle = Self.sha256("merkle-\(h)-\(UUID().uuidString)")
            let block = HashBlock(
                id: "blk_\(h)",
                height: h,
                hash: Self.sha256("\(h)-\(prev)-\(merkle)"),
                prevHash: prev,
                txnCount: Int.random(in: 8...42),
                merkleRoot: merkle,
                sealedAt: Date().addingTimeInterval(-Double(24 - h) * 300),
                verified: true
            )
            chain.append(block)
            prev = block.hash
        }
        chain.reverse() // newest first

        // Seed a feed
        for _ in 0..<14 { transactions.append(generateTxn(prev: transactions.first?.hash ?? prev)) }
        transactions.sort { $0.createdAt > $1.createdAt }

        volumeSeries = (0..<60).map { _ in Double.random(in: 12...88) }
    }

    // MARK: - Stream (mock WebSocket)

    private func startStream() {
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(1400))
                await MainActor.run { self?.tick() }
            }
        }
    }

    private func tick() {
        // Push a new txn
        let prev = transactions.first?.hash ?? String(repeating: "0", count: 64)
        var newTxn = generateTxn(prev: prev)
        transactions.insert(newTxn, at: 0)
        if transactions.count > 80 { transactions.removeLast(transactions.count - 80) }

        // Apply to balances if posted
        if newTxn.state == .posted {
            for e in newTxn.entries {
                if let idx = accounts.firstIndex(where: { $0.id == e.accountId }) {
                    accounts[idx].balanceMinor += e.debitMinor - e.creditMinor
                }
            }
        }

        // Occasionally promote a pending → posted
        if Int.random(in: 0...3) == 0,
           let pIdx = transactions.firstIndex(where: { $0.state == .pending }) {
            let p = transactions[pIdx]
            let promoted = Transaction(
                id: p.id, hash: p.hash, prevHash: p.prevHash, state: .posted,
                rail: p.rail, denomination: p.denomination, amountMinor: p.amountMinor,
                memo: p.memo, originApp: p.originApp, createdAt: p.createdAt, entries: p.entries
            )
            transactions[pIdx] = promoted
        }

        // Volume series tick
        volumeSeries.append(Double.random(in: 18...96))
        if volumeSeries.count > 60 { volumeSeries.removeFirst() }

        // App heartbeats + tx/min jitter
        for i in apps.indices {
            apps[i].txnPerMin = max(0, apps[i].txnPerMin + Double.random(in: -1.2...1.4))
            apps[i].lastHeartbeat = Date()
            apps[i].activeSessions = max(0, apps[i].activeSessions + Int.random(in: -3...4))
        }

        // Health
        health.pendingTxns = pendingCount
        health.p99LatencyMs = max(8, min(140, health.p99LatencyMs + Int.random(in: -3...3)))
        if Int.random(in: 0...8) == 0 { sealBlock() }

        _ = newTxn // silence
    }

    private func sealBlock() {
        let h = (chain.first?.height ?? 0) + 1
        let prev = chain.first?.hash ?? String(repeating: "0", count: 64)
        let merkle = Self.sha256("merkle-\(h)-\(UUID().uuidString)")
        let block = HashBlock(
            id: "blk_\(h)", height: h,
            hash: Self.sha256("\(h)-\(prev)-\(merkle)"),
            prevHash: prev, txnCount: Int.random(in: 8...42),
            merkleRoot: merkle, sealedAt: Date(), verified: true
        )
        chain.insert(block, at: 0)
        if chain.count > 48 { chain.removeLast() }
        health.lastSeal = Date()
    }

    // MARK: - Txn factory

    private func generateTxn(prev: String) -> Transaction {
        let rails: [Rail] = [.stripe, .ach, .fednow, .onchain, .internal_, .svt]
        let rail = rails.randomElement()!
        let denom: Denomination = (rail == .svt) ? .SVT : (rail == .onchain ? .USDC : .USD)
        let amount = Int64.random(in: 250...842_000)
        let origins = ["unifiedpay-hub", "rork-sovr-bridge", "basalt-console", "vendor-oracle", "treasury-ops"]
        let memos = [
            "Card capture", "ACH credit", "FedNow instant", "SVT mint",
            "Vendor payout", "Treasury rebalance", "Private credit draw",
            "Escrow release", "Refund", "On-chain settle"
        ]

        let debitAcc = accounts.randomElement()!
        var creditAcc = accounts.randomElement()!
        while creditAcc.id == debitAcc.id { creditAcc = accounts.randomElement()! }

        let entries = [
            LedgerEntry(id: UUID().uuidString, accountId: debitAcc.id,
                        accountCode: debitAcc.code, debitMinor: amount, creditMinor: 0),
            LedgerEntry(id: UUID().uuidString, accountId: creditAcc.id,
                        accountCode: creditAcc.code, debitMinor: 0, creditMinor: amount),
        ]

        let id = "txn_\(UUID().uuidString.prefix(12).lowercased())"
        let canonical = "\(id)|\(rail.rawValue)|\(amount)|\(denom.rawValue)|\(prev)"
        let hash = Self.sha256(canonical)

        let state: TxnState = Int.random(in: 0...9) < 7 ? .posted
            : (Int.random(in: 0...3) == 0 ? .voided : .pending)

        return Transaction(
            id: id, hash: hash, prevHash: prev, state: state, rail: rail,
            denomination: denom, amountMinor: amount,
            memo: memos.randomElement()!,
            originApp: origins.randomElement()!,
            createdAt: Date(),
            entries: entries
        )
    }

    static func sha256(_ s: String) -> String {
        let data = Data(s.utf8)
        let digest = SHA256.hash(data: data)
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
