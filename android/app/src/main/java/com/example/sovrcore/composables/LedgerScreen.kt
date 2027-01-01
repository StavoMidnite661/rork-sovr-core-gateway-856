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
fun LedgerScreen(gateway: GatewayService = GatewayService()) {
    val accounts = gateway.accounts

    Column(modifier = Modifier.padding(16), verticalArrangement = Arrangement.spacedBy(12)) {
        Text(text = "Ledger Accounts", style = MaterialTheme.typography.h5, color = Color.White)

        if (accounts.isEmpty) {
            Text(text = "No accounts loaded", foregroundColor = Color(0x77FFFFFF))
        } else {
            val columns = listOf(
                GridItem(.flexible(), minWidth = 140.dp),
                GridItem(.flexible(), minWidth = 140.dp),
                GridItem(.flexible(), minWidth = 140.dp)
            )
            LazyVGrid(columns = columns, verticalSpacing = 12, horizontalSpacing = 12) {
                for (acct in accounts) {
                    Card(elevation = 2) {
                        Column(horizontalAlignment = Alignment.Start, verticalArrangement = Arrangement.Start, modifier = Modifier.padding(8)) {
                            HStack(alignment = Alignment.CenterVertically, spacing = 6) {
                                Image(placeholder = painterResource(id = android.R.drawable.ic_menu_info_details))
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(acct.kind.tint)
                                    .frame(width = 32, height = 32)
                                    .background(acct.kind.tint.opacity(0.12), inner = RoundedRectangle(cornerRadius = 9))
                                    .overlay(RoundedRectangle(cornerRadius = 9).stroke(acct.kind.tint.opacity(0.3), lineWidth = 0.5))

                                VStack(alignment = .leading, spacing: 2) {
                                    Text(text = acct.name)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(Color.White)
                                    HStack(spacing: 4) {
                                        Text(text = acct.code)
                                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                            .foregroundColor(Color(0x88FFFFFF))
                                        Text(text = acct.denomination.symbol)
                                            .font(.system(size: 10, weight: .medium, design: .monospaced))
                                            .foregroundColor(acct.denomination.tint)
                                    }
                                }
                            }
                            Spacer(Modifier.height(4))
                            HStack {
                                Text(text = "Balance: ${acct.balanceFormatted}")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(acct.denomination.tint)
                                Spacer()
                                Text(text = "\(acct.kind.label)")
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
