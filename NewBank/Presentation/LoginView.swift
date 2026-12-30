import SwiftUI

struct LoginView: View {
    @State private var model: LoginViewModel

    init(model: LoginViewModel) { _model = State(initialValue: model) }

    var body: some View {
        Form {
            Section {
                Label("New Bank", systemImage: "building.columns.fill")
                    .font(.largeTitle.bold())
            }
            Section {
                TextField("Username", text: $model.username)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .textContentType(.username)
                    .accessibilityIdentifier("username")
                SecureField("Password", text: $model.password)
                    .accessibilityIdentifier("password")
                    .onSubmit { model.submit() }
            } footer: {
                if let message = model.errorMessage {
                    Text(message).foregroundStyle(.red)
                }
            }
            Button("Login") { model.submit() }
                .frame(maxWidth: .infinity)
        }
    }
}
