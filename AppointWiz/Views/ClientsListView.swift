//
//  ClientsListView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct ClientsListView: View {
    @Environment(\.appPalette) private var palette
    @Query(sort: \Client.firstName) private var clients: [Client]
    @Query private var businesses: [BusinessProfile]

    @State private var search = ""
    @State private var showAddClient = false

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    private let avatarColors: [Color] = [
        Color(hex: "#E8956D"), Color(hex: "#5B8DB8"), Color(hex: "#9B7EBD"),
        Color(hex: "#D4A847"), Color(hex: "#6BAA8E"), Color(hex: "#C9626A"),
    ]

    private var filtered: [Client] {
        guard !search.trimmingCharacters(in: .whitespaces).isEmpty else { return clients }
        let q = search.trimmingCharacters(in: .whitespaces)
        return clients.filter { $0.matchesSearch(q) }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                searchBar
                List {
                    if filtered.isEmpty {
                        ContentUnavailableView(
                            search.isEmpty ? "No clients yet" : "No clients found",
                            systemImage: "person.2"
                        )
                    } else {
                        ForEach(Array(filtered.enumerated()), id: \.element.persistentModelID) { index, client in
                            NavigationLink(value: client) {
                                clientRow(client, colorIndex: index)
                            }
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(palette.background)
            .navigationDestination(for: Client.self) { client in
                ClientDetailView(client: client)
            }
            .sheet(isPresented: $showAddClient) {
                ClientEditorSheet(mode: .add)
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Clients")
                .font(.largeTitle.bold())
            Spacer()
            Button { showAddClient = true } label: {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(palette.primary)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(palette.mutedForeground)
            TextField("Search name, email, or phone…", text: $search)
                .textFieldStyle(.plain)
            if !search.isEmpty {
                Button { search = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(palette.mutedForeground)
                }
            }
        }
        .padding(10)
        .background(palette.muted)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
    }

    private func clientRow(_ client: Client, colorIndex: Int) -> some View {
        let summary = AppDataService.clientSummary(client)

        return HStack(spacing: 12) {
            ClientAvatarView(
                client: client,
                backgroundColor: avatarColors[colorIndex % avatarColors.count]
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(client.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.foreground)
                if let contact = client.primaryContactPhone, !contact.isEmpty {
                    Text(contact)
                        .font(.caption)
                        .foregroundStyle(palette.mutedForeground)
                } else if let email = client.email, !email.isEmpty {
                    Text(email)
                        .font(.caption)
                        .foregroundStyle(palette.mutedForeground)
                }
                if let pay = PaymentMethods.label(for: client.preferredPaymentMethod) {
                    Text(pay)
                        .font(.caption2)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 2)
                        .background(palette.primary.opacity(0.12))
                        .foregroundStyle(palette.primary)
                        .clipShape(Capsule())
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(AppFormatters.currency(summary.totalSpent, symbol: currencySymbol))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(palette.primary)
                Text("\(summary.totalAppointments) visits")
                    .font(.caption2)
                    .foregroundStyle(palette.mutedForeground)
            }
        }
        .appCard()
    }
}
