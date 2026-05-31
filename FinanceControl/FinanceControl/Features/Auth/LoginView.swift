import SwiftUI
import SwiftData

struct LoginView: View {
    @EnvironmentObject private var authService: AuthService
    @EnvironmentObject private var syncCoordinator: SyncCoordinator
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    private var isFormValid: Bool {
        !email.isEmpty && email.contains("@") && password.count >= 6
    }

    var body: some View {
        ZStack {
            Color.bgBase.ignoresSafeArea()

            VStack(spacing: 40) {
                Spacer()

                VStack(spacing: 8) {
                    Image(systemName: "chart.pie.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(Color.save)
                    Text("Bem-vindo de volta")
                        .font(.display)
                        .foregroundStyle(Color.textPrimary)
                    Text("Entre para sincronizar seus dados")
                        .font(.appBody)
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 16) {
                    fieldLabeled("E-mail") {
                        TextField("voce@email.com", text: $email)
                            .font(.appBody)
                            .foregroundStyle(Color.textPrimary)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .padding(14)
                            .background(Color.bgElevated)
                            .clipShape(RoundedRectangle(cornerRadius: .r12))
                    }

                    fieldLabeled("Senha") {
                        SecureField("Sua senha", text: $password)
                            .font(.appBody)
                            .foregroundStyle(Color.textPrimary)
                            .padding(14)
                            .background(Color.bgElevated)
                            .clipShape(RoundedRectangle(cornerRadius: .r12))
                    }
                }
                .padding(.horizontal, 24)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.appFootnote)
                        .foregroundStyle(Color.warn)
                        .padding(.horizontal, 24)
                        .multilineTextAlignment(.center)
                }

                PrimaryButton(title: isLoading ? "Entrando…" : "Entrar") {
                    guard !isLoading else { return }
                    isLoading = true
                    errorMessage = nil
                    Task {
                        defer { isLoading = false }
                        do {
                            let response = try await authService.login(
                                email: email,
                                password: password
                            )
                            applyProfile(response)
                        } catch {
                            errorMessage = error.localizedDescription
                        }
                    }
                }
                .disabled(!isFormValid || isLoading)
                .padding(.horizontal, 24)

                Spacer()
            }
        }
    }

    private func applyProfile(_ response: AuthResponse) {
        guard let profile = profiles.first else { return }
        profile.userName      = response.userName
        profile.email         = response.email
        profile.monthlyIncome = response.monthlyIncome
        profile.needsPct      = Double(truncating: response.needsPct as NSDecimalNumber)
        profile.wantsPct      = Double(truncating: response.wantsPct as NSDecimalNumber)
        profile.savePct       = Double(truncating: response.savePct as NSDecimalNumber)
        profile.hasOnboarded  = true
        try? context.save()
        Task { await syncCoordinator.syncNow(context: context) }
    }

    private func fieldLabeled<C: View>(_ label: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.appFootnote)
                .foregroundStyle(Color.textSecondary)
            content()
        }
    }
}
