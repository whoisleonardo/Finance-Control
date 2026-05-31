import SwiftUI
import SwiftData

struct OnboardingFlow: View {
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]
    @State private var page = 0
    @State private var userName = ""
    @State private var incomeDisplay = "0"

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.bgBase.ignoresSafeArea()

            TabView(selection: $page) {
                OnboardPage(
                    symbol: "chart.pie.fill", color: .needs,
                    headline: "Controle financeiro\nsimples e rápido",
                    bodyText: "Gerencie suas finanças com o método 50/30/20 e mantenha o controle do seu dinheiro."
                ) { nextPage() }.tag(0)

                OnboardPage(
                    symbol: "creditcard.fill", color: .wants,
                    headline: "Parcelas\nautomáticas",
                    bodyText: "Crie uma compra parcelada e o app distribui automaticamente nos próximos meses."
                ) { nextPage() }.tag(1)

                OnboardPage(
                    symbol: "arrow.triangle.2.circlepath", color: .save,
                    headline: "Sincronização\nautomática",
                    bodyText: "Seus dados ficam salvos localmente primeiro e sincronizados quando há conexão."
                ) { nextPage() }.tag(2)

                IncomeSetupPage(
                    userName: $userName,
                    incomeDisplay: $incomeDisplay,
                    onComplete: complete
                ).tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            DotsRow(count: 4, active: page)
                .padding(.bottom, 48)
        }
    }

    private func nextPage() {
        withAnimation { page = min(page + 1, 3) }
    }

    private func complete(_ response: AuthResponse) {
        guard let profile = profiles.first else { return }
        profile.monthlyIncome = response.monthlyIncome
        profile.userName = response.userName
        profile.email = response.email
        profile.needsPct = Double(truncating: response.needsPct as NSDecimalNumber)
        profile.wantsPct = Double(truncating: response.wantsPct as NSDecimalNumber)
        profile.savePct = Double(truncating: response.savePct as NSDecimalNumber)
        profile.hasOnboarded = true
        try? context.save()
    }
}

private struct DotsRow: View {
    let count: Int; let active: Int
    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { i in
                Capsule()
                    .fill(i == active ? Color.textPrimary : Color.textQuaternary)
                    .frame(width: i == active ? 22 : 6, height: 6)
                    .animation(.easeOut(duration: 0.2), value: active)
            }
        }
    }
}

private struct OnboardPage: View {
    let symbol: String; let color: Color
    let headline: String; let bodyText: String
    let onNext: () -> Void

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Image(systemName: symbol)
                .font(.system(size: 80))
                .foregroundStyle(color)
            VStack(spacing: 12) {
                Text(headline)
                    .font(.display)
                    .foregroundStyle(Color.textPrimary)
                    .multilineTextAlignment(.center)
                Text(bodyText)
                    .font(.appBody)
                    .foregroundStyle(Color.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Spacer()
            PrimaryButton(title: "Continuar", action: onNext)
                .padding(.horizontal, 24)
                .padding(.bottom, 80)
        }
    }
}

private struct IncomeSetupPage: View {
    @EnvironmentObject private var authService: AuthService
    @Binding var userName: String
    @Binding var incomeDisplay: String
    let onComplete: (AuthResponse) -> Void

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String? = nil
    @State private var showLogin = false
    @State private var isLoading = false

    private var incomeValue: Decimal {
        Decimal(string: incomeDisplay.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    private var isFormValid: Bool {
        incomeValue > 0
            && !email.isEmpty
            && email.contains("@")
            && password.count >= 6
    }

    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            Text("Defina sua renda")
                .font(.display)
                .foregroundStyle(Color.textPrimary)

            VStack(spacing: 16) {
                labeled("Seu nome") {
                    TextField("Rafael", text: $userName)
                        .font(.appBody)
                        .foregroundStyle(Color.textPrimary)
                        .padding(14)
                        .background(Color.bgElevated)
                        .clipShape(RoundedRectangle(cornerRadius: .r12))
                }

                labeled("E-mail") {
                    TextField("voce@email.com", text: $email)
                        .font(.appBody)
                        .foregroundStyle(Color.textPrimary)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .textInputAutocapitalization(.never)
                        .padding(14)
                        .background(Color.bgElevated)
                        .clipShape(RoundedRectangle(cornerRadius: .r12))
                }

                labeled("Senha") {
                    SecureField("Mínimo 6 caracteres", text: $password)
                        .font(.appBody)
                        .foregroundStyle(Color.textPrimary)
                        .padding(14)
                        .background(Color.bgElevated)
                        .clipShape(RoundedRectangle(cornerRadius: .r12))
                }

                labeled("Renda mensal") {
                    Text(Formatters.brl(incomeValue))
                        .font(.currency(size: 24))
                        .foregroundStyle(Color.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.bgElevated)
                        .clipShape(RoundedRectangle(cornerRadius: .r12))

                    CustomKeypad(display: $incomeDisplay)
                }
            }
            .padding(.horizontal, 24)

            if let errorMessage {
                Text(errorMessage)
                    .font(.appFootnote)
                    .foregroundStyle(Color.warn)
                    .padding(.horizontal, 24)
            }

            PrimaryButton(title: isLoading ? "Aguarde…" : "Começar") {
                guard !isLoading else { return }
                isLoading = true
                errorMessage = nil
                Task {
                    defer { isLoading = false }
                    do {
                        let income = incomeValue
                        let response = try await authService.register(
                            email: email,
                            password: password,
                            userName: userName.isEmpty ? "Usuário" : userName,
                            monthlyIncome: income
                        )
                        onComplete(response)
                    } catch {
                        errorMessage = error.localizedDescription
                    }
                }
            }
            .disabled(!isFormValid || isLoading)
            .padding(.horizontal, 24)

            Button("Já tenho conta? Entrar") {
                showLogin = true
            }
            .font(.appFootnote)
            .foregroundStyle(Color.textSecondary)

            Spacer()
        }
        .sheet(isPresented: $showLogin) {
            LoginSheet(isPresented: $showLogin, onLogin: onComplete)
        }
    }

    private func labeled<C: View>(_ label: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.appFootnote)
                .foregroundStyle(Color.textSecondary)
            content()
        }
    }
}

private struct LoginSheet: View {
    @EnvironmentObject private var authService: AuthService
    @Binding var isPresented: Bool
    let onLogin: (AuthResponse) -> Void

    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var isLoading = false

    private var isFormValid: Bool {
        !email.isEmpty && email.contains("@") && password.count >= 6
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.bgBase.ignoresSafeArea()

                VStack(spacing: 24) {
                    VStack(spacing: 16) {
                        fieldLabeled("E-mail") {
                            TextField("voce@email.com", text: $email)
                                .font(.appBody)
                                .foregroundStyle(Color.textPrimary)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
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
                    }

                    PrimaryButton(title: isLoading ? "Aguarde…" : "Entrar") {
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
                                onLogin(response)
                                isPresented = false
                            } catch {
                                errorMessage = error.localizedDescription
                            }
                        }
                    }
                    .disabled(!isFormValid || isLoading)
                    .padding(.horizontal, 24)

                    Spacer()
                }
                .padding(.top, 32)
            }
            .navigationTitle("Entrar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancelar") {
                        isPresented = false
                    }
                    .foregroundStyle(Color.textSecondary)
                }
            }
        }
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
