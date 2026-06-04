//
//  ClientsListView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct ClientsListView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Client.name) private var clients: [Client]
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
        let q = search.lowercased()
        return clients.filter {
            $0.name.lowercased().contains(q) || ($0.email?.lowercased().contains(q) ?? false)
        }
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
                AddClientSheet()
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
            TextField("Search by name or email…", text: $search)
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
        let initials = client.name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map { String($0) }
            .joined()
            .uppercased()

        return HStack(spacing: 12) {
            Text(initials)
                .font(.subheadline.bold())
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(avatarColors[colorIndex % avatarColors.count])
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(client.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(palette.foreground)
                if let email = client.email, !email.isEmpty {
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

struct AddClientSheet: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var businesses: [BusinessProfile]

    @State private var name = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var hourlyRate = ""
    @State private var preferredPayment = ""

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Full Name *", text: $name)
                TextField("Email", text: $email)
                    #if os(iOS)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
                    #endif
                TextField("Phone", text: $phone)
                    #if os(iOS)
                    .keyboardType(.phonePad)
                    #endif
                TextField("Hourly Rate (\(currencySymbol))", text: $hourlyRate)
                    #if os(iOS)
                    .keyboardType(.decimalPad)
                    #endif
                Picker("Preferred Payment", selection: $preferredPayment) {
                    Text("None").tag("")
                    ForEach(PaymentMethods.options) { method in
                        Text(method.label).tag(method.id)
                    }
                }
            }
            .navigationTitle("New Client")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { save() }
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        let rate = Double(hourlyRate)
        let client = Client(
            name: name.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespaces).isEmpty ? nil : email.trimmingCharacters(in: .whitespaces),
            phone: phone.trimmingCharacters(in: .whitespaces).isEmpty ? nil : phone.trimmingCharacters(in: .whitespaces),
            preferredPaymentMethod: preferredPayment.isEmpty ? nil : preferredPayment,
            hourlyRate: rate
        )
        modelContext.insert(client)
        try? modelContext.save()
        dismiss()
    }
}
