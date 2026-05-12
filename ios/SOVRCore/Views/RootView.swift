//
//  RootView.swift
//

import SwiftUI

struct RootView: View {
    @State private var tab: Tab = .dashboard

    enum Tab: Hashable { case dashboard, ledger, chain, topology, settings }

    var body: some View {
        TabView(selection: $tab) {
            DashboardView()
                .tabItem { Label("Console", systemImage: "waveform.path.ecg") }
                .tag(Tab.dashboard)

            LedgerView()
                .tabItem { Label("Ledger", systemImage: "book.closed.fill") }
                .tag(Tab.ledger)

            HashChainView()
                .tabItem { Label("Chain", systemImage: "link") }
                .tag(Tab.chain)

            TopologyView()
                .tabItem { Label("Topology", systemImage: "point.3.connected.trianglepath.dotted") }
                .tag(Tab.topology)

            SettingsView()
                .tabItem { Label("Gateway", systemImage: "shield.lefthalf.filled") }
                .tag(Tab.settings)
        }
        .tint(Theme.emerald)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(Theme.surface)
            appearance.shadowColor = UIColor(Theme.border)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}
