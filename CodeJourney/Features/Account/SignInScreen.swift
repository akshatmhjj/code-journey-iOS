import AuthenticationServices
import SwiftUI

/// Sign in with Apple. Shown as a sheet from the You tab. Signing in is optional; the app works without it.
struct SignInScreen: View {
    @Environment(AuthStore.self) private var auth
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dismiss) private var dismiss

    /// The original nonce for this attempt. Kept until Apple answers.
    @State private var nonce = AppleNonce.random()

    var body: some View {
        NavigationStack {
            ZStack {
                CJColor.canvas.ignoresSafeArea()

                VStack(alignment: .leading, spacing: CJSpace.l) {
                    Text("Sign in to sync")
                        .font(CJFont.largeTitle)
                        .foregroundStyle(CJColor.ink)

                    Text("Your path and skill progress follow you between devices. You can keep using Code Journey without signing in.")
                        .font(CJFont.body)
                        .foregroundStyle(CJColor.inkSecondary)

                    SignInWithAppleButton(.signIn) { request in
                        nonce = AppleNonce.random()
                        request.requestedScopes = [.email, .fullName]
                        request.nonce = AppleNonce.sha256(nonce)
                    } onCompletion: { result in
                        handle(result)
                    }
                    .signInWithAppleButtonStyle(colorScheme == .dark ? .white : .black)
                    .frame(height: CJLayout.buttonHeight)
                    .clipShape(RoundedRectangle(cornerRadius: CJRadius.button))
                    .disabled(auth.isWorking)

                    if auth.isWorking {
                        ProgressView()
                            .frame(maxWidth: .infinity, alignment: .center)
                    }

                    if let message = auth.errorMessage {
                        Text(message)
                            .font(CJFont.callout)
                            .foregroundStyle(CJColor.critical)
                    }

                    Spacer()
                }
                .padding(.horizontal, CJLayout.sideMargin)
                .padding(.top, CJSpace.xl)
            }
            .navigationTitle("Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private func handle(_ result: Result<ASAuthorization, Error>) {
        switch result {
        case .failure(let error):
            // The person closing the Apple sheet is not an error worth showing.
            if (error as? ASAuthorizationError)?.code == .canceled { return }
            auth.errorMessage = "Sign in did not work. Try again."
        case .success(let authorization):
            guard
                let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
                let tokenData = credential.identityToken,
                let idToken = String(data: tokenData, encoding: .utf8)
            else {
                auth.errorMessage = "Apple did not send a sign-in token. Try again."
                return
            }
            let original = nonce
            Task {
                await auth.signInWithApple(idToken: idToken, nonce: original)
                if auth.isSignedIn { dismiss() }
            }
        }
    }
}

#Preview {
    SignInScreen()
        .environment(AuthStore())
}
