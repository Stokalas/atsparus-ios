//
//  AuthenticationView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 15/10/2026.
//


import SwiftUI
import GoogleSignIn
import GoogleSignInSwift

struct AuthenticationView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    
    @Environment(AuthSession.self) private var session
    @Environment(\.colorScheme) private var colorScheme

    @State private var repeatedPassword = ""
    @State private var isRegistering = false
    @State private var isSubmitting = false
    @State private var errorMessage: String?

    private var canSubmit: Bool {
        !isSubmitting && !session.isRestoring
            && !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !password.isEmpty
            && (!isRegistering || password == repeatedPassword)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    VStack(spacing: 12) {
                        Image(systemName: "lock.shield.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(AppPalette.accent)

                        Text("Atsparus")
                            .font(.largeTitle.bold())

                        Text(
                            isRegistering
                                ? "Sukurkite savo paskyrą."
                                : "Prisijunkite prie savo paskyros."
                        )
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .padding(.top, 40)
                    .padding(.bottom, 16)

                    VStack(spacing: 14) {
                        TextField("El. paštas", text: $email)
                            .keyboardType(.emailAddress)
                            .textContentType(.username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(18)
                            .background(
                                AppPalette.surface,
                                in: RoundedRectangle(cornerRadius: 16)
                            )

                        SecureField("Slaptažodis", text: $password)
                            .textContentType(isRegistering ? .newPassword : .password)
                            .padding(18)
                            .background(
                                AppPalette.surface,
                                in: RoundedRectangle(cornerRadius: 16)
                            )
                        
                        if isRegistering {
                            SecureField("Pakartokite slaptažodį", text: $repeatedPassword)
                                .textContentType(.newPassword)
                                .padding(18)
                                .background(
                                    AppPalette.surface,
                                    in: RoundedRectangle(cornerRadius: 16)
                                )
                        }
                    }
                    if let errorMessage {
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundStyle(AppPalette.warning)
                    }

                    Button {
                        Task { await authenticate() }
                    } label: {
                        HStack(spacing: 10) {
                            if isSubmitting {
                                ProgressView()
                                    .tint(.white)
                            }

                            Text(isRegistering ? "SUKURTI PASKYRĄ" : "PRISIJUNGTI")
                        }
                    }
                    .buttonStyle(LessonContinueButtonStyle())
                    .disabled(!canSubmit)
                    .opacity(canSubmit ? 1 : 0.5)
                    
                    Text("arba")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    GoogleSignInButton(
                        scheme: colorScheme == .dark ? .dark : .light,
                        style: .wide
                    ) {
                        Task {
                            await authenticateWithGoogle()
                        }
                    }
                    .disabled(isSubmitting || session.isRestoring)

                    Button(
                        isRegistering
                            ? "Jau turite paskyrą? Prisijungti"
                            : "Neturite paskyros? Registruotis"
                    ) {
                        isRegistering.toggle()
                        password = ""
                        repeatedPassword = ""
                        errorMessage = nil
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppPalette.accent)
                    .disabled(isSubmitting)
                }
                .padding(24)
                .frame(maxWidth: 450)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(AppPalette.background)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Uždaryti") {
                        dismiss()
                    }
                    .disabled(isSubmitting)
                }
            }
            .disabled(isSubmitting)
        }
        .tint(AppPalette.accent)
        .interactiveDismissDisabled(isSubmitting)
    }
    
    @MainActor
    private func authenticate() async {
        guard canSubmit else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            try await session.authenticate(
                email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                password: password,
                createAccount: isRegistering
            )

            password = ""
            repeatedPassword = ""
            dismiss()
        } catch {
            errorMessage = AuthSession.message(for: error)
        }
    }
    
    @MainActor
    private func authenticateWithGoogle() async {
        guard !isSubmitting, !session.isRestoring else { return }

        isSubmitting = true
        errorMessage = nil
        defer { isSubmitting = false }

        do {
            try await session.signInWithGoogle()

            password = ""
            repeatedPassword = ""
            dismiss()
        } catch {
            let nsError = error as NSError

            // Cancelling the Google window is not a login failure.
            if nsError.domain == kGIDSignInErrorDomain,
               nsError.code == GIDSignInError.canceled.rawValue {
                return
            }

            errorMessage = AuthSession.message(for: error)
        }
    }
}

#Preview {
    AuthenticationView()
        .environment(AuthSession())
}
