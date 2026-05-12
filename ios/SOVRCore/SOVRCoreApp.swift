//
//  SOVRCoreApp.swift
//  SOVR Core Gateway — Operator Console
//

import SwiftUI

@main
struct SOVRCoreApp: App {
    @State private var gateway = GatewayService()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(gateway)
                .preferredColorScheme(.dark)
                .tint(Theme.emerald)
        }
    }
}
