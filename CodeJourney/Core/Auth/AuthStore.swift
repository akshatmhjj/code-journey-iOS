import Foundation
import Observation
import Supabase

/// Who is signed in, and the sign-in and sign-out actions. Shared through the environment.
@Observable
final class AuthStore {
    private(set) var email: String?
    /// Changes when someone signs in or out, so screens can react with `.task(id:)`.
    private(set) var userID: UUID?
    private(set) var isSignedIn = false
    private(set) var isWorking = false
    var errorMessage: String?

    private var listenTask: Task<Void, Never>?

    init() {
        // Supabase keeps the session on the phone and sends a change each time it starts, signs in or out.
        listenTask = Task { [weak self] in
            for await (_, session) in SupabaseService.client.auth.authStateChanges {
                self?.apply(session)
            }
        }
    }

    /// Signs in with the identity token Apple gave the app. The nonce must be the original, not the hash.
    func signInWithApple(idToken: String, nonce: String) async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            try await SupabaseService.client.auth.signInWithIdToken(
                credentials: .init(provider: .apple, idToken: idToken, nonce: nonce)
            )
        } catch {
            errorMessage = "Sign in did not work. Try again. (\(error.localizedDescription))"
        }
    }

    func signOut() async {
        isWorking = true
        defer { isWorking = false }
        do {
            try await SupabaseService.client.auth.signOut()
        } catch {
            errorMessage = "Sign out did not work. Try again."
        }
    }

    private func apply(_ session: Session?) {
        isSignedIn = session != nil
        email = session?.user.email
        userID = session?.user.id
    }
}
