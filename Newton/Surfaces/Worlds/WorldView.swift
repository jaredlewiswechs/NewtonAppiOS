// WorldView.swift
// Newton
//
// World container and selection interface.

import SwiftUI

/// Browse and switch between Newton worlds.
struct WorldView: View {
    @Environment(NewtonCore.self) private var core
    @State private var worldManager = WorldManager()
    @State private var selectedWorld: World?

    var body: some View {
        NavigationStack {
            List {
                Section("Default Worlds") {
                    ForEach(worldManager.worlds.filter(\.isDefault)) { world in
                        worldRow(world)
                    }
                }

                let customWorlds = worldManager.worlds.filter { !$0.isDefault }
                if !customWorlds.isEmpty {
                    Section("Custom Worlds") {
                        ForEach(customWorlds) { world in
                            worldRow(world)
                        }
                    }
                }
            }
            .navigationTitle("Worlds")
        }
    }

    private func worldRow(_ world: World) -> some View {
        HStack(spacing: NewtonTheme.Spacing.sm) {
            Image(systemName: world.icon)
                .font(.title2)
                .foregroundStyle(NewtonTheme.Colors.primary)
                .frame(width: 40, height: 40)
                .background(NewtonTheme.Colors.primary.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: NewtonTheme.CornerRadius.small))

            VStack(alignment: .leading, spacing: NewtonTheme.Spacing.xxs) {
                Text(world.name)
                    .font(NewtonTheme.Typography.headline)
                Text(world.description)
                    .font(NewtonTheme.Typography.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            if worldManager.activeWorld?.id == world.id {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(NewtonTheme.Colors.success)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            worldManager.switchTo(worldId: world.id)
            Haptics.selection()
        }
    }
}
