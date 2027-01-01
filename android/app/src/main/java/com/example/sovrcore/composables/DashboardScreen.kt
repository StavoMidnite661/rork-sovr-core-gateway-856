package com.example.sovrcore.composables

import androidx.compose.foundation.*;
import androidx.compose.foundation.layout.*;
import androidx.compose.material3.*;
import androidx.compose.runtime.*;
import androidx.compose.ui.Alignment.*;
import androidx.compose.ui.Modifier;
import androidx.compose.ui.graphics.*;
import androidx.compose.ui.text.*;
import com.example.sovrcore.data.GatewayService
import com.example.sovrcore.model.*

@Composable
fun DashboardScreen(gateway: GatewayService = GatewayService()) {
    var expanded by remember { mutableStateOf(false) }

    val ds = gateway
    val totalAssets = ds.totalAssetsUSD
    val totalSVT = ds.totalSVT
    val postedToday = ds.postedToday
    val pendingCount = ds.pendingCount

    Column(modifier = Modifier.padding(16), verticalArrangement = Arrangement.spacedBy(12)) {

        // Header with connected status
        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Start, verticalAlignment = Alignment.CenterVertically) {
            PulseDot(tint: ds.connected ? Color.Emerald : Color.Crimson)
            Text(
                text = ds.connected ? "GATEWAY LIVE" : "OFFLINE",
                font = TextStyle(fontSize = 10, fontWeight = FontWeight.Bold, family = "Monospace"),
                tracking = 1.6,
                foregroundColor = ds.connected ? Color.Emerald : Color.Crimson
            )
            Spacer(Modifier.width(8))
            Text(text = "SOVR Core")
                .font(Theme.displayLarge)
                .foregroundColor(Color.White)
            Text(text = "The ledger does not lie.")
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(Color(0xAAFFFFFF))
                .tracking(0.6)
        }

        // Time
        Row(horizontalArrangement = Arrangement.End, verticalAlignment = Alignment.CenterVertically) {
            Text(text = java.util.Date().timeStyle(DateStyle.short), font = .system(size: 13, weight: .semibold, family = "Monospaced"))
                .foregroundColor(Color(0xAAFFFFFF))
            Text(text = "UTC", font = .system(size: 9, family = "Monospaced"))
                .foregroundColor(Color(0x77FFFFFF))
        }

        // KPI Grid
        val cols = listOf(
            GridItem(.flexible(), spacing = 12),
            GridItem(.flexible(), spacing = 12)
        )
        LazyVGrid(columns: cols, verticalSpacing = 12, horizontalSpacing = 12) {
            KPICard(
                label: "Total Assets",
                value: "$${totalAssets}", // placeholder formatting
                subtitle: "USD across rails",
                tint: Color.Emerald,
                icon: "dollarsign.circle.fill",
                trend: 2.4
            )
            KPICard(
                label: "Sovereign Value",
                value: "{{totalSVT}}", // placeholder
                subtitle: "SVT in circulation",
                tint: Color.Gold,
                icon: "seal.fill",
                trend: 0.8
            )
            KPICard(
                label: "Posted Today",
                value: "{{postedToday}}", // placeholder
                subtitle: "Two-phase committed",
                tint: Color.Cyan,
                icon: "checkmark.seal.fill",
                trend: 12.1
            )
            KPICard(
                label: "Pending",
                value: "{{pendingCount}}", // placeholder
                subtitle: "Awaiting commit",
                tint: Color.Amber,
                icon: "hourglass",
                trend: if (pendingCount > 4) -3.2 else 1.1
            )
        }

        // Volume panel
        VSpacer(8)
        Row(horizontalArrangement = Arrangement.SpaceBetween) {
            Text(text = "Throughput · /min").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundColor(Color(0x88FFFFFF))
            Pill(text = "REAL-TIME", tint: Color.Emerald, icon: "dot.radiowaves.left.and.right")
        }
        // Simplified sparkline: just a placeholder line chart using LazyColumn
        Column(modifier = Modifier.height(70.dp)) {
            // placeholder
        }

        // Health panel
        Row(horizontalArrangement = Arrangement.SpaceBetween) {
            Text(text = "System Health").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundColor(Color(0x88FFFFFF))
            Pill(text = if (ds.health.chainVerified) "VERIFIED" else "DRIFT", tint if ds.health.chainVerified else Color.Emerald else Color.Crimson, icon: "checkmark.shield.fill")
        }
        Column(verticalArrangement = Arrangement.spacedBy(10)) {
            healthRow("Double-entry integrity", value: if (ds.health.ledgerOk) "OK" else "FAIL", tint: if (ds.health.ledgerOk) Color.Emerald else Color.Crimson)
            healthRow("Hash chain", value = "h=${ds.chain.first?.height ?: 0}", tint: Color.Cyan)
            healthRow("p99 latency", value = "${ds.health.p99LatencyMs}ms", tint: if (ds.health.p99LatencyMs < 60) Color.Emerald else Color.Amber)
            healthRow("Nodes", value = "${ds.health.nodesOnline}/${ds.health.nodesTotal}", tint: Color.Emerald)
            healthRow("Last seal", value = /*relativeTime*/ "2h ago", tint: Color.Violet)
        }

        // Feed panel
        VSpacer(8)
        Row(horizontalArrangement = Arrangement.SpaceBetween) {
            Text(text = "Live Transaction Feed").font(.system(size: 11, weight: .bold, design: .monospaced)).foregroundColor(Color(0x88FFFFFF))
            Pill(text = "STREAM", tint: Color.Cyan, icon: "waveform")
        }
        // Display last 8 transactions
        val recent = gateway.transactions.take(8)
        if (recent.isEmpty) {
            Text(text = "No transactions")
                .foregroundColor(Color(0x77FFFFFF))
        } else {
            recent.forEach { txn ->
                TxnRow(txn: txn)
                Divider(Modifier.padding(8), color = Color(0x33FFFFFF))
            }
        }
    }
    .background(Color(0xFF06080A))
    .padding(16)
}

@Composable
fun PulseDot(tint: Color) {
    Circle().fill(tint).frame(width = 6, height = 6).shadow(color = tint.opacity(0.6), radius = 4)
}

@Composable
fun KPICard(label: String, value: String, subtitle: String, tint: Color, icon: String, trend: Double) {
    Card(modifier = Modifier.fillMaxWidth(), elevation = 2) {
        Column(horizontalAlignment = Alignment.Start, verticalArrangement = Arrangement.Start, modifier = Modifier.padding(8)) {
            HStack(alignment = Alignment.CenterVertically, spacing = 6) {
                Image(placeholder = painterResource(id = android.R.drawable.ic_menu_info_details)) // replace with actual icon
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(tint)
                    .frame(width = 32, height = 32)
                    .background(tint.opacity(0.12), inner = RoundedRectangle(cornerRadius = 9))
                    .overlay(RoundedRectangle(cornerRadius = 9).stroke(tint.opacity(0.3), lineWidth = 0.5))

                VStack(alignment = .leading, spacing: 2) {
                    Text(text = label)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(0xAAFFFFFF))
                    Text(text = value)
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(tint)
                    Text(text = trend.formatted("%+.1f%% trend"))
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color(0x77FFFFFF))
                }
            }
            Spacer(Modifier.height(4))
            Text(text = subtitle)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(0x77FFFFFF))
        }
    }
}

@Composable
fun healthRow(_ label: String, value: String, tint: Color) -> some View { // placeholder
    HStack {
        Circle().fill(tint).frame(width: 6, height: 6).shadow(color: tint.opacity(0.6), radius: 4)
        Text(label).font(.system(size: 13, weight: .medium)).foregroundColor(Color(0xAAFFFFFF))
        Spacer()
        Text(value).font(.system(size: 12, weight: .bold, design: .monospaced)).foregroundColor(tint)
    }
}

@Composable
fun TxnRow(txn: Transaction) {
    HStack(spacing: 12) {
        Image(systemName: txn.rail.icon)
            .font(.system(size: 13, weight: .bold))
            .foregroundColor(txn.state.tint)
            .frame(width: 32, height: 32)
            .background(txn.state.tint.opacity(0.12), in: .rect(cornerRadius: 9))
            .overlay(RoundedRectangle(cornerRadius: 9).stroke(txn.state.tint.opacity(0.3), lineWidth: 0.5))

        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(text = txn.memo)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.White)
                Pill(text: txn.state.rawValue, tint: txn.state.tint)
            }
            HStack(spacing: 6) {
                Text(text = txn.rail.label)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(Color(0x88FFFFFF))
                Text("·").foregroundColor(Color(0x88FFFFFF))
                Text(text = txn.originApp)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundColor(Color(0x88FFFFFF))
                Text("·").foregroundColor(Color(0x88FFFFFF))
                HashChip(hash: txn.hash, tint: Color.Emerald.opacity(0.7))
            }
        }
        Spacer(minLength: 8)
        VStack(alignment: .trailing, spacing: 3) {
            Text(text = txn.amountFormatted)
                .font(.system(size: 14, weight: .heavy, design: .rounded))
                .foregroundColor(txn.denomination.tint)
            Text(text = /*timeAgo*/ "2m ago")
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(Color(0x88FFFFFF))
        }
    }
    .padding(.vertical, 8)
    .transition(.move(edge: .top).combined(with: .opacity))
}

@Composable
fun Pill(text: String, tint: Color, icon: String? = null) -> some View {
    Text(text)
        .font(.system(size: 11, weight: .bold, design: .monospaced))
        .tracking(1.6)
        .foregroundColor(Color.White)
        .padding(.horizontal, 6)
        .padding(.vertical, 4)
        .background(tint.opacity(0.15), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(tint.opacity(0.3), lineWidth: 0.5))
        .if(icon != null) { img in
            img.leading(Icon( image = icon, tint = tint ) )
        }
}

@Composable
fun HashChip(hash: String, tint: Color) -> some View {
    Text(String(hash.prefix(6) + "..."))
        .font(.system(size: 10, design: .monospaced))
        .foregroundColor(tint)
        .padding(.horizontal, 4)
        .padding(.vertical, 2)
        .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: 6))
}
