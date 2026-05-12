//
//  LedgerModels.swift
//  Mirror the shape of the SOVR Core Gateway REST/WS API so swapping
//  the mock GatewayService for the real backend is a one-line change.
//

import Foundation
import SwiftUI

// MARK: - Account

enum AccountKind: String, Codable, CaseIterable, Identifiable {
    case asset, liability, equity, revenue, expense, escrow
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var tint: Color {
        switch self {
        case .asset: return Theme.emerald
        case .liability: return Theme.crimson
        case .equity: return Theme.gold
        case .revenue: return Theme.cyan
        case .expense: return Theme.amber
        case .escrow: return Theme.violet
        }
    }
}

enum Denomination: String, Codable, CaseIterable, Identifiable {
    case USD, SVT, USDC
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .USD: return "$"
        case .SVT: return "Ƨ"
        case .USDC: return "◈"
        }
    }
    var tint: Color {
        switch self {
        case .USD: return Theme.emerald
        case .SVT: return Theme.gold
        case .USDC: return Theme.cyan
        }
    }
}

struct LedgerAccount: Identifiable, Hashable {
    let id: String
    let code: String        // e.g. 1000.CASH.STRIPE
    let name: String
    let kind: AccountKind
    let denomination: Denomination
    var balanceMinor: Int64 // minor units (cents / micro-SVT)

    var balanceFormatted: String {
        let major = Double(balanceMinor) / 100.0
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return "\(denomination.symbol)\(f.string(from: NSNumber(value: major)) ?? "0.00")"
    }
}

// MARK: - Transaction (Two-Phase Commit)

enum TxnState: String, Codable {
    case pending = "PENDING"
    case posted = "POSTED"
    case voided = "VOIDED"

    var tint: Color {
        switch self {
        case .pending: return Theme.amber
        case .posted: return Theme.emerald
        case .voided: return Theme.crimson
        }
    }
}

enum Rail: String, Codable, CaseIterable {
    case stripe, ach, fednow, onchain, internal_ = "internal", svt

    var label: String {
        switch self {
        case .stripe: return "Stripe"
        case .ach: return "ACH"
        case .fednow: return "FedNow"
        case .onchain: return "On-Chain"
        case .internal_: return "Internal"
        case .svt: return "SVT Rail"
        }
    }
    var icon: String {
        switch self {
        case .stripe: return "creditcard.fill"
        case .ach: return "building.columns.fill"
        case .fednow: return "bolt.fill"
        case .onchain: return "link"
        case .internal_: return "arrow.left.arrow.right"
        case .svt: return "seal.fill"
        }
    }
}

struct LedgerEntry: Identifiable, Hashable {
    let id: String
    let accountId: String
    let accountCode: String
    let debitMinor: Int64
    let creditMinor: Int64
}

struct Transaction: Identifiable, Hashable {
    let id: String           // txn_01H...
    let hash: String         // SHA-256 of canonical entry
    let prevHash: String
    let state: TxnState
    let rail: Rail
    let denomination: Denomination
    let amountMinor: Int64
    let memo: String
    let originApp: String    // e.g. "unifiedpay-hub"
    let createdAt: Date
    let entries: [LedgerEntry]

    var amountFormatted: String {
        let major = Double(amountMinor) / 100.0
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return "\(denomination.symbol)\(f.string(from: NSNumber(value: major)) ?? "0.00")"
    }

    var balanced: Bool {
        let dr = entries.reduce(Int64(0)) { $0 + $1.debitMinor }
        let cr = entries.reduce(Int64(0)) { $0 + $1.creditMinor }
        return dr == cr && dr > 0
    }
}

// MARK: - Hash Chain block (audit trail)

struct HashBlock: Identifiable, Hashable {
    let id: String
    let height: Int
    let hash: String
    let prevHash: String
    let txnCount: Int
    let merkleRoot: String
    let sealedAt: Date
    let verified: Bool
}

// MARK: - Connected app / topology

enum AppHealth: String {
    case healthy, degraded, offline
    var tint: Color {
        switch self {
        case .healthy: return Theme.emerald
        case .degraded: return Theme.amber
        case .offline: return Theme.crimson
        }
    }
}

struct ConnectedApp: Identifiable, Hashable {
    let id: String
    let slug: String         // unifiedpay-hub
    let displayName: String
    let icon: String         // SF symbol
    let tint: Color
    var health: AppHealth
    var activeSessions: Int
    var txnPerMin: Double
    var lastHeartbeat: Date
    var version: String

    static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// MARK: - Health telemetry

struct SystemHealth {
    var ledgerOk: Bool
    var chainVerified: Bool
    var pendingTxns: Int
    var p99LatencyMs: Int
    var nodesOnline: Int
    var nodesTotal: Int
    var lastSeal: Date
}
