import SwiftUI

struct MainTabView: View {
    @State private var model: HomeViewModel

    private let profile: ProfileViewModel

    init(model: HomeViewModel, profile: ProfileViewModel) {
        _model = State(initialValue: model)
        self.profile = profile
    }

    var body: some View {
        TabView {
            HomeView(model: model)
                .tabItem { Label("Home", systemImage: "house") }
            PlaceholderView(title: "Payments", icon: "arrow.left.arrow.right")
                .tabItem { Label("Payments", systemImage: "arrow.left.arrow.right") }
            PlaceholderView(title: "Cards", icon: "creditcard")
                .tabItem { Label("Cards", systemImage: "creditcard") }
            ProfileView(model: model, viewModel: profile)
                .tabItem { Label("Profile", systemImage: "person") }
        }
        .task { await model.loadIfNeeded() }
    }
}

struct PlaceholderView: View {
    let title: String
    let icon: String

    var body: some View {
        NavigationStack {
            ContentUnavailableView(title, systemImage: icon, description: Text("Coming soon"))
                .navigationTitle(title)
        }
    }
}
