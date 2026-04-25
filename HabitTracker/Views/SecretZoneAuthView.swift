import SwiftUI
import LocalAuthentication

struct SecretZoneAuthView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var isAuthenticated = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            Group {
                if isAuthenticated {
                    SecretZoneView()
                } else {
                    lockedView
                }
            }
            .navigationTitle("シークレットゾーン")
            .navigationBarTitleDisplayMode(.inline
            )
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var lockedView: some View {
        ZStack {
            Color(.systemBackground).ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.purple.opacity(0.3), .indigo.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 140, height: 140)

                    Image(systemName: "lock.shield.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .indigo],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }

                VStack(spacing: 12) {
                    Text("シークレットゾーン")
                        .font(.system(size: 24, weight: .bold, design: .rounded))

                    Text("Face ID でロックされています")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button {
                    authenticate()
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "faceid")
                            .font(.title2)
                        Text("認証する")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(
                        LinearGradient(
                            colors: [.purple, .indigo],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(16)
                    .shadow(color: .purple.opacity(0.4), radius: 12, x: 0, y: 6)
                }
                .padding(.horizontal, 40)

                Spacer()
            }
        }
        .alert("認証エラー", isPresented: $showError) {
            Button("OK", role: .cancel) {}
            Button("再試行") { authenticate() }
        } message: {
            Text(errorMessage)
        }
    }

    private func authenticate() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            let reason = "シークレットゾーンにアクセスするには生体認証が必要です"
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            isAuthenticated = true
                        }
                    } else {
                        errorMessage = authenticationError?.localizedDescription ?? "認証に失敗しました"
                        showError = true
                    }
                }
            }
        } else if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            // Fallback to passcode
            let reason = "シークレットゾーンにアクセスするにはパスコードが必要です"
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, authenticationError in
                DispatchQueue.main.async {
                    if success {
                        withAnimation(.easeInOut(duration: 0.4)) {
                            isAuthenticated = true
                        }
                    } else {
                        errorMessage = authenticationError?.localizedDescription ?? "認証に失敗しました"
                        showError = true
                    }
                }
            }
        } else {
            errorMessage = "この端末では生体認証が利用できません"
            showError = true
        }
    }
}
