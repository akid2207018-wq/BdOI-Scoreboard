import SwiftUI

struct ProfileView: View {
    @Environment(AppSession.self) private var session
    @State private var showScoringRules = false
    @State private var showEditProfile = false
    @State private var seedStatusMessage: String?
    @State private var isSeeding = false

    var body: some View {
        NavigationStack {
            if let user = session.currentUser {
                List {
                    Section {
                        HStack(spacing: 14) {
                            AvatarView(initials: user.initials, hexColor: user.avatarColorHex, size: 58)
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(user.name)
                                        .font(.title3.weight(.bold))
                                    Label(user.role.displayName, systemImage: user.role.systemImage)
                                        .font(.caption2.weight(.semibold))
                                        .foregroundStyle(user.role == .coach ? .blue : .teal)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(
                                            (user.role == .coach ? Color.blue : Color.teal).opacity(0.14),
                                            in: Capsule()
                                        )
                                }
                                Text(user.email)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                if !user.institution.isEmpty {
                                    Text(user.institution)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }

                    if user.role == .camper {
                        Section("My Performance") {
                            NavigationLink {
                                CamperDetailView(camper: user)
                            } label: {
                                Label("View Performance History & Chart", systemImage: "chart.xyaxis.line")
                            }
                        }
                    }

                    if user.role == .coach {
                        Section("Coach Tools") {
                            Button {
                                Task { await seedSampleData() }
                            } label: {
                                HStack {
                                    Label("Load Sample BdOI Camp Data", systemImage: "tray.and.arrow.down.fill")
                                    Spacer()
                                    if isSeeding {
                                        ProgressView()
                                    }
                                }
                            }
                            .disabled(isSeeding)

                            if let seedStatusMessage {
                                Text(seedStatusMessage)
                                    .font(.caption)
                                    .foregroundStyle(.teal)
                            }
                        }
                    }

                    Section("Account & Camp") {
                        Button {
                            showEditProfile = true
                        } label: {
                            Label("Edit Profile", systemImage: "person.crop.circle")
                        }

                        Button {
                            showScoringRules = true
                        } label: {
                            Label("Scoring System Rules", systemImage: "list.number")
                        }
                    }

                    Section {
                        Button(role: .destructive) {
                            session.signOut()
                        } label: {
                            Label(
                                session.mode == .demo ? "Exit Demo Mode" : "Sign Out",
                                systemImage: "rectangle.portrait.and.arrow.right"
                            )
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .navigationTitle("Profile")
                .sheet(isPresented: $showScoringRules) {
                    ScoringRulesSheet()
                }
                .sheet(isPresented: $showEditProfile) {
                    EditProfileSheet(user: user)
                }
            }
        }
    }

    private func seedSampleData() async {
        isSeeding = true
        seedStatusMessage = nil
        defer { isSeeding = false }

        do {
            try await session.seedSampleData()
            seedStatusMessage = "Sample campers, 4 contests, and daily ranks loaded."
        } catch {
            seedStatusMessage = error.localizedDescription
        }
    }
}

private struct EditProfileSheet: View {
    @Environment(AppSession.self) private var session
    @Environment(\.dismiss) private var dismiss

    let user: Camper

    @State private var name = ""
    @State private var handle = ""
    @State private var institution = ""
    @State private var isSaving = false
    @State private var errorText: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile Info") {
                    TextField("Full Name", text: $name)
                    TextField("Handle", text: $handle)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField("School / Institution", text: $institution)
                }

                if let errorText {
                    Section {
                        Text(errorText)
                            .font(.footnote)
                            .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task { await save() }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSaving)
                }
            }
            .onAppear {
                name = user.name
                handle = user.handle
                institution = user.institution
            }
        }
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }
        do {
            try await session.updateProfile(name: name, handle: handle, institution: institution)
            dismiss()
        } catch {
            errorText = error.localizedDescription
        }
    }
}

#Preview {
    let session = AppSession(repository: InMemoryCampRepository())
    session.enterDemoMode(as: .coach)
    return ProfileView()
        .environment(session)
}
