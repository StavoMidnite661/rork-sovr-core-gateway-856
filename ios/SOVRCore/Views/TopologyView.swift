//
//  TopologyView.swift
//  Live ecosystem topology — the gateway at center, satellite apps in orbit.
//

import SwiftUI

struct TopologyView: View {
    @Environment(GatewayService.self) private var gw
    @State private var rotation: Double = 0
    @State private var selected: ConnectedApp? = nil

    var body: some View {
        NavigationStack {
            ZStack {
                StarfieldBackground()
                ScrollView {
                    VStack(spacing: 14) {
                        topologyMap
                        appList
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Topology")
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(item: $selected) { app in
                AppDetailSheet(app: app)
                    .presentationDetents([.medium])
                    .presentationDragIndicator(.visible)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 120).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }

    private var topologyMap: some View {
        ZStack {
            // Concentric rings
            ForEach([1.0, 0.72, 0.44], id: \.self) { scale in
                Circle()
                    .stroke(Theme.emerald.opacity(0.12), style: .init(lineWidth: 1, dash: [3, 4]))
                    .scaleEffect(scale)
            }

            // Connector lines + satellites
            GeometryReader { geo in
                let size = min(geo.size.width, geo.size.height)
                let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
                let radius = size * 0.38

                ForEach(Array(gw.apps.enumerated()), id: \.element.id) { idx, app in
                    let angle = (Double(idx) / Double(max(1, gw.apps.count))) * .pi * 2 + (rotation * .pi / 180)
                    let x = center.x + CGFloat(cos(angle)) * radius
                    let y = center.y + CGFloat(sin(angle)) * radius

                    Path { p in
                        p.move(to: center)
                        p.addLine(to: CGPoint(x: x, y: y))
                    }
                    .stroke(app.health.tint.opacity(0.35),
                            style: .init(lineWidth: 1, dash: [2, 3]))

                    SatelliteNode(app: app)
                        .position(x: x, y: y)
                        .onTapGesture { selected = app }
                }
            }

            // Center gateway node
            VStack(spacing: 4) {
                ZStack {
                    Circle().fill(Theme.emerald.opacity(0.12)).frame(width: 84, height: 84)
                    Circle().stroke(Theme.emerald.opacity(0.5), lineWidth: 1).frame(width: 84, height: 84)
                    Circle().fill(LinearGradient(
                        colors: [Theme.emerald, Theme.cyan.opacity(0.7)],
                        startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 56, height: 56)
                        .shadow(color: Theme.emerald.opacity(0.6), radius: 18)
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(Theme.bg)
                }
                Text("CORE")
                    .font(.system(size: 9, weight: .heavy, design: .monospaced))
                    .tracking(2)
                    .foregroundStyle(Theme.emerald)
            }
        }
        .frame(height: 340)
        .panel()
    }

    private var appList: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Connected Apps").sectionLabel()
                Spacer()
                Pill(text: "\(gw.apps.count) NODES", tint: Theme.cyan)
            }
            ForEach(gw.apps) { app in
                Button { selected = app } label: {
                    AppCard(app: app)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct SatelliteNode: View {
    let app: ConnectedApp
    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().fill(app.tint.opacity(0.15)).frame(width: 50, height: 50)
                Circle().stroke(app.tint.opacity(0.4), lineWidth: 1).frame(width: 50, height: 50)
                Image(systemName: app.icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(app.tint)
                Circle().fill(app.health.tint)
                    .frame(width: 8, height: 8)
                    .shadow(color: app.health.tint.opacity(0.7), radius: 4)
                    .offset(x: 18, y: -18)
            }
            Text(app.slug)
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .foregroundStyle(Theme.textSecondary)
                .lineLimit(1)
        }
    }
}

private struct AppCard: View {
    let app: ConnectedApp
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(app.tint.opacity(0.14))
                Image(systemName: app.icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(app.tint)
            }
            .frame(width: 44, height: 44)
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(app.tint.opacity(0.3), lineWidth: 0.5))

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(app.displayName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                    Pill(text: app.health.rawValue.uppercased(), tint: app.health.tint)
                }
                HStack(spacing: 6) {
                    Text(app.slug)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.textTertiary)
                    Text("· v\(app.version)")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            Spacer(minLength: 6)
            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.1f", app.txnPerMin))
                    .font(.system(size: 15, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.textPrimary)
                Text("tx/min")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(12)
        .background(Theme.surface)
        .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(Theme.border, lineWidth: 1))
        .clipShape(.rect(cornerRadius: 14))
    }
}

private struct AppDetailSheet: View {
    let app: ConnectedApp

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 12) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14).fill(app.tint.opacity(0.18))
                                Image(systemName: app.icon)
                                    .font(.system(size: 26, weight: .bold))
                                    .foregroundStyle(app.tint)
                            }
                            .frame(width: 60, height: 60)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(app.displayName).font(.title2.bold()).foregroundStyle(.white)
                                Text(app.slug).font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            Spacer()
                        }
                        HStack(spacing: 8) {
                            Pill(text: app.health.rawValue.uppercased(), tint: app.health.tint, icon: "dot.radiowaves.left.and.right")
                            Pill(text: "v\(app.version)", tint: Theme.cyan)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .panel()

                    HStack(spacing: 12) {
                        statCard("Sessions", "\(app.activeSessions)", Theme.emerald, "person.2.fill")
                        statCard("Txn/min", String(format: "%.1f", app.txnPerMin), Theme.gold, "waveform.path.ecg")
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Gateway Endpoint").sectionLabel()
                        VStack(alignment: .leading, spacing: 6) {
                            Text("POST  /v1/txn/begin")
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .foregroundStyle(Theme.emerald)
                            Text("X-App-Slug: \(app.slug)")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Theme.textSecondary)
                            Text("Authorization: Bearer <jwt>")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Theme.textSecondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .panel()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bg)
            .navigationTitle("Node")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Theme.surface, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    private func statCard(_ label: String, _ value: String, _ tint: Color, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon).foregroundStyle(tint)
            Text(label).sectionLabel()
            Text(value)
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .panel()
    }
}
