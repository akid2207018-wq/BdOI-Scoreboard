import SwiftUI

struct LoginView: View {
    @Environment(AppSession.self) private var session

    enum AuthMode: String, CaseIterable {
        case signIn = "Sign In"
        case signUp = "Create Account"
    }

    @State private var authMode: AuthMode = .signIn
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var handle = ""
    @State private var institution = ""
    @State private var role: UserRole = .camper
    @State private var showPassword = false
    @State private var localValidationError: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    headerView

                    Picker("Authentication Mode", selection: $authMode) {
                        ForEach(AuthMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)

                    VStack(spacing: 14) {
                        if authMode == .signUp {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("Account Role")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                Picker("Role", selection: $role) {
                                    ForEach(UserRole.allCases, id: \.self) { item in
                                        Label(item.displayName, systemImage: item.systemImage)
                                            .tag(item)
                                    }
                                }
                                .pickerStyle(.segmented)
                            }

                            inputField(
                                title: "Full Name",
                                placeholder: "e.g. Arafat Hossain",
                                text: $name,
                                systemImage: "person.fill",
                                capitalization: .words
                            )
                        }

                        inputField(
                            title: "Email",
                            placeholder: "you@bdoi.org",
                            text: $email,
                            systemImage: "envelope.fill",
                            keyboardType: .emailAddress,
                            capitalization: .never,
                            disableAutocorrection: true
                        )

                        passwordField

                        if authMode == .signUp && role == .camper {
                            inputField(
                                title: "Handle (Optional)",
                                placeholder: "e.g. arafat_ioi",
                                text: $handle,
                                systemImage: "at",
                                capitalization: .never,
                                disableAutocorrection: true
                            )

                            inputField(
                                title: "School / College (Optional)",
                                placeholder: "e.g. Notre Dame College",
                                text: $institution,
                                systemImage: "building.columns.fill",
                                capitalization: .words
                            )
                        }
                    }
                    .padding(18)
                    .background(.background.secondary, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

                    if let errorText = localValidationError ?? session.errorMessage {
                        Label(errorText, systemImage: "exclamationmark.triangle.fill")
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(Color.red.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    Button {
                        Task { await submit() }
                    } label: {
                        HStack {
                            if session.isAuthenticating {
                                ProgressView()
                                    .tint(.white)
                            }
                            Text(authMode == .signIn ? "Sign In" : "Create Account")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.teal)
                    .disabled(session.isAuthenticating)

                    demoSection
                }
                .padding(20)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var headerView: some View {
        VStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(LinearGradient(colors: [.teal, .blue], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(width: 68, height: 68)
                Image(systemName: "trophy.fill")
                    .font(.system(size: 30, weight: .semibold))
                    .foregroundStyle(.white)
            }

            Text("BdOI Camp Tracker")
                .font(.title2.weight(.bold))

            Text("Bangladesh Olympiad in Informatics\nTraining & Selection Scoreboard")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 12)
    }

    private var passwordField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Password")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Image(systemName: "lock.fill")
                    .foregroundStyle(.secondary)
                    .frame(width: 18)
                Group {
                    if showPassword {
                        TextField("Minimum 6 characters", text: $password)
                    } else {
                        SecureField("Minimum 6 characters", text: $password)
                    }
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                Button {
                    showPassword.toggle()
                } label: {
                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            .padding(12)
            .background(.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private func inputField(
        title: String,
        placeholder: String,
        text: Binding<String>,
        systemImage: String,
        keyboardType: UIKeyboardType = .default,
        capitalization: TextInputAutocapitalization = .sentences,
        disableAutocorrection: Bool = false
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .foregroundStyle(.secondary)
                    .frame(width: 18)
                TextField(placeholder, text: text)
                    .keyboardType(keyboardType)
                    .textInputAutocapitalization(capitalization)
                    .autocorrectionDisabled(disableAutocorrection)
            }
            .padding(12)
            .background(.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    private var demoSection: some View {
        VStack(spacing: 10) {
            HStack {
                Rectangle().frame(height: 1).foregroundStyle(.quaternary)
                Text("Offline Preview")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                Rectangle().frame(height: 1).foregroundStyle(.quaternary)
            }

            HStack(spacing: 12) {
                Button {
                    session.enterDemoMode(as: .camper)
                } label: {
                    Label("Camper Demo", systemImage: "graduationcap.fill")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .tint(.teal)

                Button {
                    session.enterDemoMode(as: .coach)
                } label: {
                    Label("Coach Demo", systemImage: "person.badge.shield.checkmark.fill")
                        .font(.subheadline.weight(.medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.bordered)
                .tint(.blue)
            }
        }
        .padding(.top, 4)
    }

    private func submit() async {
        localValidationError = nil
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            localValidationError = "Please enter a valid email address."
            return
        }
        guard password.count >= 6 else {
            localValidationError = "Password must be at least 6 characters."
            return
        }

        switch authMode {
        case .signIn:
            await session.signIn(email: cleanEmail, password: password)
        case .signUp:
            let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanName.isEmpty else {
                localValidationError = "Please enter your full name."
                return
            }
            await session.signUp(
                name: cleanName,
                email: cleanEmail,
                password: password,
                role: role,
                handle: handle,
                institution: institution
            )
        }
    }
}

#Preview {
    LoginView()
        .environment(AppSession(repository: InMemoryCampRepository()))
}
