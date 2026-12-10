//
//  AuthSession.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 07/11/2026.
//


import FirebaseAuth
import FirebaseFirestore
import FirebaseFunctions
import Foundation
import Observation
import FirebaseCore
import GoogleSignIn
import UIKit

@MainActor
@Observable
final class AuthSession {
    private(set) var user: User?
    private(set) var isRestoring = true
    private(set) var isDeletingAccount = false

    var isSignedIn: Bool { user != nil }

    func observe() async {
        for await currentUser in Auth.auth().authStateChanges {
            guard !Task.isCancelled else { break }

            user = currentUser
            isRestoring = false
        }
    }

    func authenticate(
        email: String,
        password: String,
        createAccount: Bool
    ) async throws {
        let result: AuthDataResult

        if createAccount {
            result = try await Auth.auth().createUser(
                withEmail: email,
                password: password
            )
        } else {
            result = try await Auth.auth().signIn(
                withEmail: email,
                password: password
            )
        }

        user = result.user
    }

    func signOut() throws {
        try Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
        user = nil
    }

    /// Returns whether the app could also clear its local Firebase session and disk cache.
    func deleteAccount(progress: ProgressStore, reminders: LearningReminderStore) async throws -> Bool {
        guard let user, !isDeletingAccount else { throw AccountDeletionError.unavailable }
        isDeletingAccount = true
        defer { isDeletingAccount = false }

        let callable = Functions.functions(region: "europe-west1").httpsCallable("deleteAccount")
        callable.timeoutInterval = 130
        let result = try await callable.call()
        guard let data = result.data as? [String: Any], data["deleted"] as? Bool == true else {
            throw AccountDeletionError.unavailable
        }

        progress.removeLocalAccount(user.uid)
        reminders.removeLocalAccount(user.uid)

        var clearedLocally = true
        do {
            try signOut()
        } catch {
            GIDSignIn.sharedInstance.signOut()
            self.user = nil
            clearedLocally = false
        }

        do {
            let firestore = Firestore.firestore()
            try await firestore.terminate()
            try await firestore.clearPersistence()
        } catch {
            clearedLocally = false
        }

        return clearedLocally
    }

    static func accountDeletionMessage(for error: Error) -> String {
        let failure = error as NSError
        if failure.domain == FunctionsErrorDomain,
           failure.code == FunctionsErrorCode.unauthenticated.rawValue {
            return "Paskyrai ištrinti reikalinga galiojanti prisijungimo sesija."
        }
        return "Nepavyko patvirtinti paskyros ištrynimo. Patikrink interneto ryšį ir bandyk dar kartą."
    }

    private enum AccountDeletionError: Error {
        case unavailable
    }

    static func message(for error: Error) -> String {
        if error is GoogleLoginError {
            return "Nepavyko pradėti prisijungimo per „Google“. Pabandykite dar kartą."
        }
        let code = AuthErrorCode(rawValue: (error as NSError).code)

        switch code {
        case .invalidEmail:
            return "Įveskite tinkamą el. pašto adresą."
        case .invalidCredential, .wrongPassword, .userNotFound:
            return "Neteisingas el. paštas arba slaptažodis."
        case .emailAlreadyInUse:
            return "Šis el. pašto adresas jau naudojamas. Pabandykite prisijungti."
        case .weakPassword:
            return "Slaptažodis per silpnas. Pasirinkite ilgesnį ir sudėtingesnį."
        case .networkError:
            return "Nepavyko prisijungti prie serverio. Patikrinkite interneto ryšį."
        case .tooManyRequests:
            return "Per daug bandymų. Pabandykite vėliau."
        case .userDisabled:
            return "Ši paskyra išjungta."
        case .accountExistsWithDifferentCredential:
            return "Ši paskyra naudoja kitą prisijungimo būdą. Prisijunkite juo."
        default:
            return "Nepavyko atlikti veiksmo. Pabandykite dar kartą."
        }
    }
    
    private enum GoogleLoginError: Error {
        case unavailable
    }

    func signInWithGoogle() async throws {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }

        guard let clientID = FirebaseApp.app()?.options.clientID,
              var presenter = scene?.windows.first(where: \.isKeyWindow)?
                .rootViewController else {
            throw GoogleLoginError.unavailable
        }

        // Present above the authentication sheet.
        while let presented = presenter.presentedViewController {
            presenter = presented
        }

        GIDSignIn.sharedInstance.configuration = GIDConfiguration(
            clientID: clientID
        )

        let result = try await GIDSignIn.sharedInstance.signIn(
            withPresenting: presenter
        )

        guard let idToken = result.user.idToken?.tokenString else {
            throw GoogleLoginError.unavailable
        }

        let credential = GoogleAuthProvider.credential(
            withIDToken: idToken,
            accessToken: result.user.accessToken.tokenString
        )

        do {
            let authResult = try await Auth.auth().signIn(with: credential)
            user = authResult.user
        } catch {
            GIDSignIn.sharedInstance.signOut()
            throw error
        }
    }
}
