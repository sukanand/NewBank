import Foundation

struct Customer: Equatable {
    let name: String
    let username: String
    let email: String
}

struct Account: Identifiable, Hashable {
    let id: String
    let type: String
    let lastFour: String
    let balance: Decimal
    var maskedNumber: String { "**** \(lastFour)" }
}

protocol CustomerRepository {
    func signedInCustomer() async throws -> Customer
}

protocol AccountRepository {
    func accounts() -> [Account]
}

enum LoginError: LocalizedError, Equatable {
    case emptyUsername, emptyPassword, invalidCredentials

    var errorDescription: String? {
        switch self {
        case .emptyUsername: "Enter your username."
        case .emptyPassword: "Enter your password."
        case .invalidCredentials: "Incorrect username or password."
        }
    }
}

struct LoginUseCase {
    func execute(username: String, password: String) throws {
        let user = username.trimmingCharacters(in: .whitespaces)
        guard !user.isEmpty else { throw LoginError.emptyUsername }
        guard !password.isEmpty else { throw LoginError.emptyPassword }
        // Mock credentials from the brief. A real app authenticates on a server.
        guard user == "testuser", password == "Password123" else { throw LoginError.invalidCredentials }
    }
}
