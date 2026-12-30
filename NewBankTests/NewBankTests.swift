import Testing
@testable import NewBank

private struct FakeCustomers: CustomerRepository {
    let result: Result<Customer, Error>
    func signedInCustomer() async throws -> Customer { try result.get() }
}

struct LoginTests {
    @Test func validCredentialsSucceed() throws {
        try LoginUseCase().execute(username: "testuser", password: "Password123")
    }

    @Test func wrongPasswordFails() {
        #expect(throws: LoginError.invalidCredentials) {
            try LoginUseCase().execute(username: "testuser", password: "nope")
        }
    }
}

@MainActor struct HomeViewModelTests {
    @Test func successProducesLoadedState() async {
        let customer = Customer(name: "A", username: "a", email: "a@b.com")
        let model = HomeViewModel(customers: FakeCustomers(result: .success(customer)),
                                  accounts: MockAccountRepository())
        await model.loadIfNeeded()
        #expect(model.state == .loaded(customer))
    }

    @Test func failureProducesErrorState() async {
        let model = HomeViewModel(customers: FakeCustomers(result: .failure(NetworkError.badResponse)),
                                  accounts: MockAccountRepository())
        await model.loadIfNeeded()
        #expect(model.state == .failed(NetworkError.badResponse.localizedDescription))
    }
}

@MainActor struct SplashViewModelTests {
    @Test func finishesOnlyOnce() async {
        var count = 0
        let model = SplashViewModel(duration: .zero) { count += 1 }
        model.finish()
        await model.start()
        #expect(count == 1)
    }
}
