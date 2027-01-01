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
fun TopologyScreen(gateway: GatewayService = GatewayService()) {
    val apps = gateway.apps

    Column(modifier = Modifier.padding(16), verticalArrangement = Arrangement.spacedBy(12)) {
        Text(text = "Network Topology", style = MaterialTheme.typography.h5, color = Color.White)

        if (apps.isEmpty) {
            Text(text = "No apps data", foregroundColor = Color(0x77FFFFFF))
        } else {
            val columns = listOf(
                GridItem(.flexible(), minWidth = 140.dp),
                GridItem(.flexible(), minWidth = 140.dp)
            )
            LazyVGrid(columns = columns, verticalSpacing = 12, horizontalSpacing = 12) {
                for (app in apps) {
                    Card(elevation = 2) {
                        Column(horizontalAlignment = Alignment.Start, verticalArrangement = Arrangement.Start, modifier = Modifier.padding(8)) {
                            HStack(alignment = Alignment.CenterVertically, spacing = 6) {
                                Image(placeholder = painterResource(id = android.R.drawable.ic_menu_info_details))
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(app.tint)
                                    .frame(width = 32, height = 32)
                                    .background(app.tint.opacity(0.12), inner = RoundedRectangle(cornerRadius = 9))
                                    .overlay(RoundedRectangle(cornerRadius = 9).stroke(app.tint.opacity(0.3), lineWidth = 0.5))

                                VStack(alignment = .leading, spacing: 2) {
                                    Text(text = app.displayName)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(Color.White)
                                    HStack(spacing: 4) {
                                        Text(text = "Sessions: ${app.activeSessions}")
                                            .font(.system(size: 10, weight: .semibold))
                                            .foregroundColor(Color(0x88FFFFFF))
                                        Text(text = "tx/min: ${app.txnPerMin.formatted("%.1f")}")
                                            .font(.system(size: 10, design: .monospaced))
                                            .foregroundColor(Color(0x88FFFFFF))
                                    }
                                }
                            }
                            Spacer(Modifier.height(4))
                            HStack {
                                Pill(text = app.health.tint.toString(), tint: app.health.tint)
                                Spacer()
                                Text(text = "v${app.version}")
                                    .font(.system(size: 10, weight: .semibold))
                                    .foregroundColor(Color(0x88FFFFFF))
                            }
                        }
                    }
                }
            }
        }
    }
    .background(Color(0xFF06080A))
}
