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

@Composable
fun SettingsScreen(gateway: GatewayService = GatewayService()) {
    Column(modifier = Modifier.padding(16), verticalArrangement = Arrangement.spacedBy(12)) {
        Text(text = "Settings", style = MaterialTheme.typography.h5, color = Color.White)

        // Connection settings
        SectionTitle("Gateway URL")
        OutlinedTextField(
            value = gateway.gatewayURL,
            onValueChange = { /* update */ },
            label = { Text("Gateway URL") },
            leadingIcon = Icon(Icons.Default.Wifi, contentDescription = null),
            modifier = Modifier.fillMaxWidth()
        )

        // WS URL
        OutlinedTextField(
            value = gateway.wsURL,
            onValueChange = { /* update */ },
            label = { Text("WebSocket URL") },
            leadingIcon = Icon(Icons.Default.Outline, contentDescription = null),
            modifier = Modifier.fillMaxWidth()
        )

        // Refresh button
        Button(onClick = { /* refresh data */ }) {
            Text(text = "Refresh Data")
                .foregroundColor(Color.White)
        }

        Spacer(Modifier.height(20))

        // About
        SectionTitle("About")
        Row(horizontalArrangement = Arrangement.SpaceBetween) {
            Text(text = "SOVR Core Gateway")
                .foregroundColor(Color(0xAAFFFFFF))
            Text(text = "v1.0.0")
                .foregroundColor(Color(0x77FFFFFF))
        }

        Spacer(Modifier.height(16))
        Button(onClick = { /* rate us */ }) {
            Text(text = "Rate App")
                .foregroundColor(Color.White)
        }
    }
    .background(Color(0xFF06080A))
}

@Composable
fun SectionTitle(_ title: String) {
    Text(text = title)
        .font(.system(size: 12, weight: .bold))
        .foregroundColor(Color(0x88FFFFFF))
        .padding(Modifier.padding(Bottom)) // fake underline
        .background(Box(Modifier.size(width = Double.MaxValue, height = 1.dp), Color(0x33FFFFFF)))
}
