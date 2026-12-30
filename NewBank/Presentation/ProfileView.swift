import SwiftUI

struct ProfileView: View {
    let model: HomeViewModel
    let viewModel: ProfileViewModel

    var body: some View {
        NavigationStack {
            List {
                CustomerStateView(model: model) { customer in
                    LabeledContent("Name", value: customer.name)
                    LabeledContent("Username", value: customer.username)
                    LabeledContent("Email", value: customer.email)
                }
                Button("Logout", role: .destructive) { viewModel.logout() }
            }
            .navigationTitle("Profile")
        }
    }
}
