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
fun ChainScreen(gateway: GatewayService = GatewayService()) {
    val blocks = gateway.chain

    Column(modifier = Modifier.padding(16), verticalArrangement = Arrangement.spacedBy(8)) {
        Text(text = "Hash Chain (Audit Trail)", style = MaterialTheme.typography.h5, color = Color.White)

        if (blocks.isEmpty) {
            Text(text = "No chain data", foregroundColor = Color(0x77FFFFFF))
        } else {
            ScrollableColumn {
                ForEach(blocks) { block ->
                    Card(elevation = 1) {
                        Column(horizontalAlignment = Alignment.Start, verticalArrangement = Arrangement.Start, modifier = Modifier.padding(8)) {
                            HStack(alignment = Alignment.CenterVertically, spacing = 6) {
                                Text(text = "Block #${block.height}")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(Color.Emerald)
                                Spacer()
                                Text(text = "h=${block.height}")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(Color(0x88FFFFFF))
                            }
                            HStack(alignment = Alignment.CenterVertically, spacing = 6) {
                                Text(text = "Hash: ${block.hash.substring(0, 8)}…")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(Color.Cyan)
                                Spacer()
                                Text(text = "Verified: ${if (block.verified) "Yes" else "No"}")
                                    .font(.system(size: 10, weight: .medium))
                                    .foregroundColor(block.verified ? Color.Emerald : Color.Crimson)
                            }
                            Divider(Modifier.padding(4), color = Color(0x33FFFFFF))
                        }
                    }
                }
            }
        }
    }
    .background(Color(0xFF06080A))
}

@Composable
fun ScrollableColumn(content: @Composable () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .verticalScroll(rememberScrollState())
    ) {
        content()
    }
}
