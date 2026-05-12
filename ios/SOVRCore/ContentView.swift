//
//  ContentView.swift
//  Kept as a thin alias so previews & existing references still work.
//

import SwiftUI

struct ContentView: View {
    var body: some View { RootView() }
}

#Preview {
    RootView().environment(GatewayService()).preferredColorScheme(.dark)
}
