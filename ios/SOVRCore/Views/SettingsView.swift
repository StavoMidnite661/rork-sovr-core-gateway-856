//
//  SettingsView.swift
//  Gateway configuration & integration reference.
//

import SwiftUI

struct SettingsView: View {
    @Environment(GatewayService.self) private var gw
    @State private var showingSnippet = false

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        endpointPanel
                        authPanel
                        integrationPanel
                        aboutPanel
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Gateway")
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showingSnippet) {
                IntegrationSnippetSheet()
                    .presentationDetents([.large])
                    .presentationDragIndicator(.visible)
            }
        }
    }

    @ViewBuilder
    private var endpointPanel: some View {
        @Bindable var gwBinding = gw
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Endpoints").sectionLabel()
                Spacer()
                Pill(text: gw.connected ? "CONNECTED" : "OFFLINE",
                     tint: gw.connected ? Theme.emerald : Theme.crimson,
                     icon: "antenna.radiowaves.left.and.right")
            }
            field(label: "REST", binding: $gwBinding.gatewayURL, icon: "network")
            field(label: "WS  ", binding: $gwBinding.wsURL, icon: "waveform")
        }
        .panel()
    }

    private func field(label: String, binding: Binding<String>, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(Theme.emerald)
                .frame(width: 22)
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundStyle(Theme.textTertiary)
            TextField("", text: binding)
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(Theme.textPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
        }
        .padding(10)
        .background(Theme.surfaceElevated)
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Theme.border, lineWidth: 1))
        .clipShape(.rect(cornerRadius: 10))
    }

    private var authPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Authentication").sectionLabel()
            row("JWT + Device Trust", "Active", Theme.emerald, "key.fill")
            row("RBAC", "operator", Theme.cyan, "person.badge.shield.checkmark.fill")
            row("mTLS", "Optional", Theme.amber, "lock.shield.fill")
        }
        .panel()
    }

    private func row(_ label: String, _ value: String, _ tint: Color, _ icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon).foregroundStyle(tint).frame(width: 22)
            Text(label)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(tint)
        }
    }

    private var integrationPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ecosystem Integration").sectionLabel()
            Text("Any app — UnifiedPay Hub, SOVR Bridge, Basalt Console — speaks to Core through v1 REST and the stream channel. All writes go through the two-phase commit; nothing bypasses the ledger.")
                .font(.system(size: 12))
                .foregroundStyle(Theme.textSecondary)
                .lineSpacing(3)
            Button {
                showingSnippet = true
            } label: {
                HStack {
                    Image(systemName: "chevron.left.forwardslash.chevron.right")
                    Text("View client snippets")
                        .font(.system(size: 13, weight: .semibold))
                    Spacer()
                    Image(systemName: "arrow.up.right")
                }
                .foregroundStyle(Theme.bg)
                .padding(.horizontal, 14).padding(.vertical, 12)
                .background(Theme.emerald, in: .rect(cornerRadius: 10))
            }
            .buttonStyle(.plain)
        }
        .panel()
    }

    private var aboutPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("About").sectionLabel()
            HStack {
                Text("SOVR Core Gateway")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                Text("v1.0.0")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(Theme.textTertiary)
            }
            Text("The ledger does not lie. Double-entry, hash-chained, two-phase committed across every rail.")
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(Theme.textTertiary)
                .tracking(0.3)
        }
        .panel()
    }
}

private struct IntegrationSnippetSheet: View {
    let curl = """
    # Begin a transaction (two-phase commit, phase 1)
    curl -X POST $GATEWAY_URL/v1/txn/begin \\
      -H "Authorization: Bearer $JWT" \\
      -H "X-App-Slug: unifiedpay-hub" \\
      -H "Content-Type: application/json" \\
      -d '{
        "rail": "fednow",
        "denomination": "USD",
        "amountMinor": 12500,
        "memo": "Vendor payout #4421",
        "entries": [
          { "accountCode": "1010.CASH.BANK", "debitMinor": 12500 },
          { "accountCode": "2000.LIAB.CUSTOMER", "creditMinor": 12500 }
        ]
      }'
    # → returns { "id": "txn_…", "state": "PENDING", "hash": "…" }
    """

    let swiftClient = """
    // SOVRCoreClient.swift — drop this into any sibling app
    struct SOVRCoreClient {
        let base: URL
        let token: String
        let appSlug: String

        func beginTxn(_ body: BeginTxnRequest) async throws -> Transaction {
            var req = URLRequest(url: base.appending(path: "v1/txn/begin"))
            req.httpMethod = "POST"
            req.setValue("Bearer \\(token)", forHTTPHeaderField: "Authorization")
            req.setValue(appSlug, forHTTPHeaderField: "X-App-Slug")
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONEncoder().encode(body)
            let (data, _) = try await URLSession.shared.data(for: req)
            return try JSONDecoder().decode(Transaction.self, from: data)
        }
    }
    """

    let ws = """
    // WebSocket stream — subscribe to ledger events
    let url = URL(string: "wss://gateway.sovr.local/v1/stream")!
    let task = URLSession.shared.webSocketTask(with: url)
    task.resume()
    Task {
        while true {
            let msg = try await task.receive()
            // { "type": "txn.posted", "data": { ... } }
            // { "type": "block.sealed", "data": { ... } }
            // { "type": "app.heartbeat", "data": { ... } }
        }
    }
    """

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    snippet("REST · cURL", curl, tint: Theme.emerald)
                    snippet("Swift Client", swiftClient, tint: Theme.cyan)
                    snippet("WebSocket Stream", ws, tint: Theme.violet)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("Integration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func snippet(_ title: String, _ code: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title).sectionLabel()
                Spacer()
                Pill(text: "COPY READY", tint: tint, icon: "doc.on.doc")
            }
            Text(code)
                .font(.system(size: 11, design: .monospaced))
                .foregroundStyle(Theme.textPrimary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Theme.surfaceElevated)
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(tint.opacity(0.2), lineWidth: 0.5))
                .clipShape(.rect(cornerRadius: 10))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .panel()
    }
}
