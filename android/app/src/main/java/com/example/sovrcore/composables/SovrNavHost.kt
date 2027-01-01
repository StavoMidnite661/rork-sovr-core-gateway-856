package com.example.sovrcore.composables

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.navigation.NavController
import androidx.navigation.compose.NavHostController
import androidx.navigation.compose.composable
import androidx.navigation.compose.NavHost
import com.example.sovrcore.data.GatewayService
import com.example.sovrcore.model.*

@Composable
fun SovrNavHost(gateway: GatewayService = GatewayService()) {
    val navController = rememberNavController()

    Scaffold(
        bottomBar = {
            BottomNavigation(
                selectedIndex = navController.currentDestination?.route?.let { when (it) {
                    "dashboard" -> 0
                    "ledger" -> 1
                    "chain" -> 2
                    "topology" -> 3
                    "settings" -> 4
                    else -> 0
                } },
                onSelect = { index -> when (index) {
                    0 -> navController.navigate("dashboard") {
                        enterLeft()
                        exitRight()
                    }
                    1 -> navController.navigate("ledger") {
                        enterLeft()
                        exitRight()
                    }
                    2 -> navController.navigate("chain") {
                        enterLeft()
                        exitRight()
                    }
                    3 -> navController.navigate("topology") {
                        enterLeft()
                        exitRight()
                    }
                    4 -> navController.navigate("settings") {
                        enterLeft()
                        exitRight()
                    }
                } }
            ) {
                val labels = mapOf(
                    0 to "Dashboard",
                    1 to "Ledger",
                    2 to "Chain",
                    3 to "Topology",
                    4 to "Settings"
                )
                val content = mapOf(
                    0 to { DashboardScreen(gateway) },
                    1 to { LedgerScreen(gateway) },
                    2 to { ChainScreen(gateway) },
                    3 to { TopologyScreen(gateway) },
                    4 to { SettingsScreen(gateway) }
                )

                items(
                    items = labels.keys.toIntArray(),
                    content = { key ->
                        val label = labels[key]!!
                        Pill(text = label, tint = when (key) {
                            0 -> Color.Emerald
                            1 -> Color.Cyan
                            2 -> Color.Violet
                            3 -> Color.Amber
                            4 -> Color.Gold
                            else -> Color.White
                        })
                    }
                )
            }
        },
        sheet = { /* not used */ }
    ) { padding ->
        NavHost(navController, startDestination = "dashboard", identifiers = mapOf(
            "dashboard" to DashboardScreen(gateway).route,
            "ledger" to LedgerScreen(gateway).route,
            "chain" to ChainScreen(gateway).route,
            "topology" to TopologyScreen(gateway).route,
            "settings" to SettingsScreen(gateway).route
        ) composable("dashboard") { DashboardScreen(gateway) }
            .composable("ledger") { LedgerScreen(gateway) }
            .composable("chain") { ChainScreen(gateway) }
            .composable("topology") { TopologyScreen(gateway) }
            .composable("settings") { SettingsScreen(gateway) }
        )
    }
}
