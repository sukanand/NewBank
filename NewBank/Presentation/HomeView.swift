import SwiftUI

struct HomeView: View {
    let model: HomeViewModel

    var body: some View {
        NavigationStack {
            List {
                Section { CustomerStateView(model: model) { customer in
                    VStack(alignment: .leading) {
                        Text("Welcome, \(customer.name)").font(.title2.bold())
                        Text("@\(customer.username)")
                        Text(customer.email).foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                } }
                Section("Accounts") {
                    ForEach(model.accounts) { account in
                        NavigationLink(value: account) { AccountRow(account: account) }
                    }
                }
            }
            .navigationTitle("Home")
            .navigationDestination(for: Account.self) { AccountDetailView(account: $0) }
            .refreshable { await model.refresh() }
        }
    }
}

/// Shared loading / error / content switch for Home and Profile.
struct CustomerStateView<Content: View>: View {
    let model: HomeViewModel
    @ViewBuilder let content: (Customer) -> Content

    var body: some View {
        switch model.state {
        case .idle, .loading:
            ProgressView("Loading…")
        case .loaded(let customer):
            content(customer)
        case .failed(let message):
            Text(message).foregroundStyle(.red)
            Button("Retry") { Task { await model.loadIfNeeded() } }
        }
    }
}

struct AccountRow: View {
    let account: Account

    var body: some View {
        VStack(alignment: .leading) {
            Text(account.type).font(.headline)
            Text(account.maskedNumber).foregroundStyle(.secondary)
            Text(account.balance, format: .currency(code: "GBP")).font(.title3)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(account.type), ending \(account.lastFour), balance \(account.balance.formatted(.currency(code: "GBP")))")
    }
}

struct AccountDetailView: View {
    let account: Account

    var body: some View {
        List {
            LabeledContent("Number", value: account.maskedNumber)
            LabeledContent("Available balance", value: account.balance.formatted(.currency(code: "GBP")))
        }
        .navigationTitle(account.type)
    }
}
