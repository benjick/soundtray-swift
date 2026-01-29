import SwiftUI

struct ProfileCreatorView: View {
    @Bindable var appState: AppState
    @State private var selectedProfileId: UUID?

    var selectedProfile: Binding<Profile>? {
        guard let id = selectedProfileId,
              let index = appState.config.profiles.firstIndex(where: { $0.id == id }) else {
            return nil
        }
        return $appState.config.profiles[index]
    }

    var body: some View {
        Group {
            if appState.config.profiles.isEmpty {
                emptyState
            } else {
                NavigationSplitView {
                    ProfileSidebar(
                        profiles: appState.config.profiles,
                        activeProfileId: appState.config.activeProfileId,
                        selectedProfileId: $selectedProfileId,
                        onNewProfile: createNewProfile
                    )
                    .frame(minWidth: 150)
                } detail: {
                    if let binding = selectedProfile {
                        ProfileEditor(
                            profile: binding,
                            isActive: appState.config.activeProfileId == selectedProfileId,
                            appState: appState,
                            onActivate: {
                                appState.setActiveProfile(selectedProfileId)
                                saveConfig()
                                NotificationCenter.default.post(name: .profileActivated, object: nil)
                            },
                            onDeactivate: {
                                appState.setActiveProfile(nil)
                                saveConfig()
                            },
                            onDelete: {
                                deleteSelectedProfile()
                            },
                            onSave: saveConfig
                        )
                    } else {
                        VStack {
                            Text("Select a profile")
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                }
            }
        }
        .frame(minWidth: 600, minHeight: 400)
        .onAppear {
            if selectedProfileId == nil, let first = appState.config.profiles.first {
                selectedProfileId = first.id
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "speaker.wave.2.circle")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)

            Text("No Profiles Yet")
                .font(.title2)
                .fontWeight(.medium)

            Text("Profiles let you quickly switch between\ndifferent audio device setups.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)

            Button(action: createNewProfile) {
                Label("Create Your First Profile", systemImage: "plus")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func createNewProfile() {
        let newProfile = Profile(name: "New Profile")
        appState.addProfile(newProfile)
        selectedProfileId = newProfile.id
        saveConfig()
    }

    private func deleteSelectedProfile() {
        guard let id = selectedProfileId else { return }
        appState.deleteProfile(id)
        selectedProfileId = appState.config.profiles.first?.id
        saveConfig()
    }

    private func saveConfig() {
        ConfigManager.shared.save(appState.config)

        // If we're editing the active profile, trigger auto-switch to apply changes
        if selectedProfileId == appState.config.activeProfileId {
            NotificationCenter.default.post(name: .profileActivated, object: nil)
        }
    }
}
