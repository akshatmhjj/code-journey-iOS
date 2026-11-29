import SwiftUI

/// The You tab: account and app settings. Sign-in is optional, so the screen works without it.
struct SettingsScreen: View {
    @Environment(AuthStore.self) private var auth
    @State private var showingSignIn = false

    var body: some View {
        NavigationStack {
            ZStack {
                CJColor.canvas.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: CJSpace.l) {
                        CJSectionHeader(eyebrow: "Account", title: "You")

                        CJCard {
                            if auth.isSignedIn {
                                signedInContent
                            } else {
                                signedOutContent
                            }
                        }

                        if let message = auth.errorMessage {
                            Text(message)
                                .font(CJFont.callout)
                                .foregroundStyle(CJColor.critical)
                        }
                    }
                    .padding(.horizontal, CJLayout.sideMargin)
                    .padding(.vertical, CJSpace.l)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingSignIn) {
                SignInScreen()
            }
        }
    }

    private var signedOutContent: some View {
        VStack(alignment: .leading, spacing: CJSpace.s) {
            Text("Not signed in")
                .font(CJFont.headline)
                .foregroundStyle(CJColor.ink)
            Text("Sign in to keep your path and progress on every device.")
                .font(CJFont.callout)
                .foregroundStyle(CJColor.inkSecondary)
            Button("Sign in") { showingSignIn = true }
                .buttonStyle(CJButtonStyle(kind: .primary))
                .padding(.top, CJSpace.xs)
        }
    }

    private var signedInContent: some View {
        VStack(alignment: .leading, spacing: CJSpace.s) {
            Text("Signed in")
                .font(CJFont.headline)
                .foregroundStyle(CJColor.ink)
            if let email = auth.email {
                Text(email)
                    .font(CJFont.callout)
                    .foregroundStyle(CJColor.inkSecondary)
            }
            Button("Sign out") {
                Task { await auth.signOut() }
            }
            .buttonStyle(CJButtonStyle(kind: .secondary))
            .disabled(auth.isWorking)
            .padding(.top, CJSpace.xs)
        }
    }
}

#Preview {
    SettingsScreen()
        .environment(AuthStore())
}
