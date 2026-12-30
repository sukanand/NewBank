import Foundation
import Observation

@MainActor @Observable final class LoginViewModel {
    var username = ""
    var password = ""
    private(set) var errorMessage: String?

    private let login: LoginUseCase
    private let onSuccess: () -> Void

    init(login: LoginUseCase, onSuccess: @escaping () -> Void) {
        self.login = login
        self.onSuccess = onSuccess
    }

    func submit() {
        do {
            try login.execute(username: username, password: password)
            errorMessage = nil
            password = ""
            onSuccess()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

@MainActor @Observable final class HomeViewModel {
    enum State: Equatable {
        case idle, loading
        case loaded(Customer)
        case failed(String)
    }

    private(set) var state: State = .idle
    let accounts: [Account]
    private let customers: CustomerRepository

    init(customers: CustomerRepository, accounts: AccountRepository) {
        self.customers = customers
        self.accounts = accounts.accounts()
    }

    /// Fetches only if there is no data yet, so tab switches don't hit the network.
    func loadIfNeeded() async {
        switch state {
        case .loading, .loaded: return
        case .idle, .failed: await fetch(showSpinner: true)
        }
    }

    /// Pull to refresh.
    func refresh() async { await fetch(showSpinner: false) }

    private func fetch(showSpinner: Bool) async {
        if showSpinner { state = .loading }
        do {
            state = .loaded(try await customers.signedInCustomer())
        } catch {
            // A failed refresh keeps the data already on screen.
            if case .loaded = state { return }
            state = .failed(error.localizedDescription)
        }
    }
}

@MainActor @Observable final class SplashViewModel {
    private(set) var showName = false
    private var isFinished = false
    private let duration: Duration
    private let onFinish: () -> Void

    init(duration: Duration = .seconds(1.4), onFinish: @escaping () -> Void) {
        self.duration = duration
        self.onFinish = onFinish
    }

    func start() async {
        showName = true
        try? await Task.sleep(for: duration)
        finish()
    }

    /// Safe to call twice (tap to skip, then the timer).
    func finish() {
        guard !isFinished else { return }
        isFinished = true
        onFinish()
    }
}

@MainActor struct ProfileViewModel {
    private let onLogout: () -> Void

    init(onLogout: @escaping () -> Void) { self.onLogout = onLogout }

    func logout() { onLogout() }
}
