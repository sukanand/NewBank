import Foundation

enum NetworkError: LocalizedError {
    case badResponse, noUsers

    var errorDescription: String? {
        switch self {
        case .badResponse: "The server returned an unexpected response."
        case .noUsers: "No customer was found."
        }
    }
}

private struct UserDTO: Decodable {
    let name: String
    let username: String
    let email: String
}

struct RemoteCustomerRepository: CustomerRepository {
    let api: APIClient

    func signedInCustomer() async throws -> Customer {
        let users = try await api.send(Endpoint<[UserDTO]>(path: "users"))
        guard let user = users.first else { throw NetworkError.noUsers }
        return Customer(name: user.name, username: user.username, email: user.email)
    }
}

struct MockAccountRepository: AccountRepository {
    func accounts() -> [Account] {
        [Account(id: "cur", type: "Current Account", lastFour: "1234", balance: 5250),
         Account(id: "sav", type: "Savings Account", lastFour: "5678", balance: 12750),
         Account(id: "cc", type: "Credit Card", lastFour: "9012", balance: 1200)]
    }
}
