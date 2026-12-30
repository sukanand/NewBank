import Foundation
import Observation

/// In-memory mock session. Nothing is persisted.
@Observable final class SessionStore {
    var isLoggedIn = false
}

/// Composition root: the only place that knows concrete types.
@MainActor struct AppContainer {
    let loginUseCase = LoginUseCase()
    private let api: APIClient = URLSessionAPIClient(
        baseURL: URL(string: "https://jsonplaceholder.typicode.com")!)

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(customers: RemoteCustomerRepository(api: api),
                      accounts: MockAccountRepository())
    }
}
