import SwiftUI

struct ProfileSidebar: View {
    let profiles: [Profile]
    let activeProfileId: UUID?
    @Binding var selectedProfileId: UUID?
    let onNewProfile: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("PROFILES")
                .font(.caption)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 8)

            List(selection: $selectedProfileId) {
                ForEach(profiles) { profile in
                    HStack {
                        if profile.id == activeProfileId {
                            Image(systemName: "checkmark")
                                .font(.caption)
                        }
                        Text(profile.name)
                            .lineLimit(1)
                        Spacer()
                    }
                    .tag(profile.id)
                    .padding(.vertical, 2)
                }
            }
            .listStyle(.sidebar)

            Divider()

            Button(action: onNewProfile) {
                Label("New Profile", systemImage: "plus")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            .padding()
        }
    }
}
