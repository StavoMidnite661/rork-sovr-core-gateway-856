package com.example.sovrcore.model

import java.util.Date

// Account kind enum
enum class AccountKind: String, Codable, CaseIterable, Identifiable {
    case asset, liability, equity, revenue, expense, escrow
    var id: String { rawValue }
    var label: String { rawValue.capitalized }
    var tint: Color
        get() = when (this) {
            AccountKind.asset -> Color(0xFF10E0A0) // emerald
            AccountKind.liability -> Color(0xFFFF5663) // crimson
            AccountKind.equity -> Color(0xFFE0B341) // gold
            AccountKind.revenue -> Color(0xFF3CE2F5) // cyan
            AccountKind.expense -> Color(0xFFFFC600) // amber
            AccountKind.escrow -> Color(0xFF7360FE) // violet
            else -> Color.White
        }
}

// Denomination enum
enum class Denomination: String, Codable, CaseIterable, Identifiable {
    case USD, SVT, USDC
    var id: String { rawValue }
    var symbol: String {
        when (this) {
            Denomination.USD -> "$"
            Denomination.SVT -> "Ƨ"
            Denomination.USDC -> "◈"
        }
    }
    var tint: Color
        get() = when (this) {
            Denomination.USD -> Color(0xFF10E0A0)
            Denomination.SVT -> Color(0xFFE0B341)
            Denomination.USDC -> Color(0xFF3CE2F5)
            else -> Color.White
        }
}

// LedgerAccount data class
data class LedgerAccount(
    val id: String,
    val code: String,
    val name: String,
    val kind: AccountKind,
    val denomination: Denomination,
    var balanceMinor: Int64 = 0
) {
    val balanceFormatted: String {
        let major = Double(balanceMinor) / 100.0
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return "\(denomination.symbol)\(f.string(from: NSNumber(value: major)) ?? "0.00")"
        // Note: In Kotlin we would use DecimalFormat; placeholder for now
    }
}

// TxnState enum
enum class TxnState: String, Codable {
    case pending = "PENDING"
    case posted = "POSTED"
    case voided = "VOIDED"

    var tint: Color
        get() = when (this) {
            TxnState.pending -> Color(0xFFFFC600) // amber
            TxnState.posted -> Color(0xFF10E0A0) // emerald
            TxnState.voided -> Color(0xFFFF5663) // crimson
            else -> Color.White
        }
}

// Rail enum (excluding rork-sovr-bridge reference)
enum class Rail: String, Codable, CaseIterable {
    case stripe, ach, fednow, onchain, internal_, svt

    var label: String {
        when (this) {
            Rail.stripe -> "Stripe"
            Rail.ach -> "ACH"
            Rail.fednow -> "FedNow"
            Rail.onchain -> "On-Chain"
            Rail.internal_ -> "Internal"
            Rail.svt -> "SVT Rail"
        }
    }

    var icon: String {
        when (this) {
            Rail.stripe -> "creditcard.fill"
            Rail.ach -> "building.columns.fill"
            Rail.fednow -> "bolt.fill"
            Rail.onchain -> "link"
            Rail.internal_ -> "arrow.left.arrow.right"
            Rail.svt -> "seal.fill"
        }
    }
}

// LedgerEntry data class
data class LedgerEntry(
    val id: String,
    val accountId: String,
    val accountCode: String,
    val debitMinor: Int64,
    let creditMinor: Int64
)

// Transaction data class (mirrors iOS)
data class Transaction(
    val id: String,
    val hash: String,
    let prevHash: String,
    val state: TxnState,
    val rail: Rail,
    val denomination: Denomination,
    val amountMinor: Int64,
    val memo: String,
    val originApp: String,
    val createdAt: Date,
    val entries: [LedgerEntry]
) {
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

// HashBlock data class
data class HashBlock(
    val id: String,
    val height: Int,
    val hash: String,
    let prevHash: String,
    val txnCount: Int,
    val merkleRoot: String,
    val sealedAt: Date,
    val verified: Bool
)

// SystemHealth data class
data class SystemHealth(
    var ledgerOk: Bool,
    var chainVerified: Bool,
    var pendingTxns: Int,
    var p99LatencyMs: Int,
    var nodesOnline: Int,
    var nodesTotal: Int,
    var lastSeal: Date
)

// ConnectedApp data class (without rork-sovr-bridge)
data class ConnectedApp(
    val id: String,
    val slug: String,
    val displayName: String,
    val icon: String,
    var health: AppHealth,
    val activeSessions: Int,
    var txnPerMin: Double,
    var lastHeartbeat: Date,
    val version: String
) {
    static func == (a: Self, b: Self) -> Bool { a.id == b.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

// AppHealth enum
enum class AppHealth: String {
    case healthy, degraded, offline
    var tint: Color
        get() = when (self) {
            .healthy -> Color(0xFF10E0A0)
            .degraded -> Color(0xFFFFC600)
            .offline -> Color(0xFFFF5663)
        }
}

// Codable conformance would require external libraries; omitted for brevity.
