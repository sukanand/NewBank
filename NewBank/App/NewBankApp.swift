import SwiftUI

@main
struct NewBankApp: App {
    @State private var session = SessionStore()
    @State private var showSplash = true
    private let container = AppContainer()

    var body: some Scene {
        WindowGroup {
            Group {
                if session.isLoggedIn {
                    MainTabView(model: container.makeHomeViewModel(),
                                profile: ProfileViewModel { session.isLoggedIn = false })
                } else {
                    LoginView(model: LoginViewModel(login: container.loginUseCase) { session.isLoggedIn = true })
                }
            }
            .animation(.easeInOut, value: session.isLoggedIn)
            .overlay {
                if showSplash {
                    SplashView(model: SplashViewModel { withAnimation { showSplash = false } })
                        .transition(.opacity)
                }
            }
        }
    }
}
