# New Bank
A simplified retail banking app: splash, mock login, account summary and tab navigation.

## Build and run
- Requires Xcode 16+ and an iOS 17+ simulator or device.
- Open `NewBank.xcodeproj`, select the `NewBank` scheme and press Cmd+R. Run tests with Cmd+U.
- Login: `testuser` / `Password123`. On a device, set your signing team.
- There are no packages to resolve.

## Architecture: Clean Architecture with MVVM
| Folder | Contents |
|---|---|
| `Domain` | Entities, repository protocols, `LoginUseCase`. No UI or networking code. |
| `Data` | `RemoteCustomerRepository`, DTO, `MockAccountRepository` |
| `Presentation` | SwiftUI views and view models |
| `App` | Entry point, `AppContainer` (composition root), `SessionStore` |

Presentation -> Domain <- Data. Only the composition root builds the concrete dependencies.
These layers are folders in one target, so the boundaries are by convention, not enforced by the compiler.

## Technology choices
| Area | Choice | Why |
|---|---|---|
| Language | Swift (Swift 5 language mode) | Required platform language |
| UI | SwiftUI, with `UIImageView` for the GIF | Less code; state-driven UI |
| Networking | URLSession | One GET request doesn't justify Alamofire |
| Async work | async/await and `.task` | Readable; `.task` cancels with its view. Combine isn't needed |
| State | `@Observable`, `@State` | Simple observation without `@Published` |
| Navigation | `TabView`, `NavigationStack` | Native tab state and account detail navigation |
| Dependency injection | Initializer injection and protocols | Testable without a DI library |
| Testing | Swift Testing | Concise, with async support |
| Dependencies | Swift Package Manager available, none added | Apple frameworks cover the needs |

## Key decisions
- Home and Profile share one `HomeViewModel`, so switching tabs doesn't repeat the request.
- The first user returned by `GET /users` is the mock customer. Accounts and balances are mocked locally.
- The password is never persisted. The session lives in memory.
- Tests use a fake repository and never touch the network.
- The animated splash (about 1.4 s, tap to skip) is a deliberate delay.

## Tests
Valid login, wrong password, successful customer load and failed customer load.

## Optional add features
Logout, pull to refresh, retry, account details, mock session, system dark mode, accessibility labels.

## Limitations
- Mock authentication; the session is lost when the app closes.
- No offline cache, localisation or UI test.
- A failed pull to refresh keeps the old data without telling the user.
- Balances are fixed sample values in £ (British pounds).
