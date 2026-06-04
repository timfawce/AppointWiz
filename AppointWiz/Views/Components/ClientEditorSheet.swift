//
//  ClientEditorSheet.swift
//  AppointWiz
//

import SwiftUI
import SwiftData
import PhotosUI

struct ClientEditorSheet: View {
    enum Mode {
        case add
        case edit(Client)
    }

    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var businesses: [BusinessProfile]

    let mode: Mode
    var onDeleted: (() -> Void)?

    @State private var firstName = ""
    @State private var surname = ""
    @State private var chineseName = ""
    @State private var email = ""
    @State private var mobile = ""
    @State private var homePhone = ""
    @State private var workPhone = ""
    @State private var homeAddress = PostalAddress()
    @State private var preferredSameAsHome = false
    @State private var preferredAddress = PostalAddress()
    @State private var emergencyFirstName = ""
    @State private var emergencySurname = ""
    @State private var emergencyChineseName = ""
    @State private var emergencyPhone = ""
    @State private var hourlyRate = ""
    @State private var preferredPayment = ""
    @State private var notes = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var showDeleteConfirm = false

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private var navigationTitle: String {
        isEditing ? "Edit Client" : "New Client"
    }

    private var canSave: Bool {
        !firstName.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                photoSection

                Section("Name") {
                    TextField("First Name *", text: $firstName)
                    TextField("Surname", text: $surname)
                    TextField("Chinese Name", text: $chineseName)
                }

                Section("Contact") {
                    TextField("Email", text: $email)
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        #endif
                    TextField("Mobile", text: $mobile)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                    TextField("Home Phone", text: $homePhone)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                    TextField("Work Phone", text: $workPhone)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                }

                Section("Address") {
                    PostalAddressForm(address: $homeAddress)
                }

                Section("Preferred location") {
                    Toggle("Same as above", isOn: $preferredSameAsHome)
                    if preferredSameAsHome {
                        Text("Uses the home address above for tutoring / session location.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        PostalAddressForm(address: $preferredAddress)
                    }
                }

                Section("Emergency contact") {
                    TextField("First Name", text: $emergencyFirstName)
                    TextField("Surname", text: $emergencySurname)
                    TextField("Chinese Name", text: $emergencyChineseName)
                    TextField("Phone", text: $emergencyPhone)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                }

                Section("Billing") {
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

                Section("Notes") {
                    TextField("Notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                if isEditing {
                    Section {
                        Button("Delete Client", role: .destructive) {
                            showDeleteConfirm = true
                        }
                    }
                }
            }
            .navigationTitle(navigationTitle)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Add") { save() }
                        .disabled(!canSave)
                }
            }
            .onAppear(perform: loadFields)
            .onChange(of: photoItem) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self) {
                        photoData = data
                    }
                }
            }
            .onChange(of: preferredSameAsHome) { _, same in
                if same { preferredAddress = homeAddress }
            }
            .onChange(of: homeAddress) { _, address in
                if preferredSameAsHome { preferredAddress = address }
            }
            .confirmationDialog(
                "Delete this client?",
                isPresented: $showDeleteConfirm,
                titleVisibility: .visible
            ) {
                Button("Delete Client", role: .destructive) { deleteClient() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("All appointments for this client will also be removed. This cannot be undone.")
            }
        }
    }

    private var photoSection: some View {
        Section {
            HStack {
                Spacer()
                PhotosPicker(selection: $photoItem, matching: .images) {
                    Group {
                        if photoData != nil {
                            StoredImageView(data: photoData)
                        } else {
                            Text(photoInitials)
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .background(palette.primary)
                        }
                    }
                    .frame(width: 88, height: 88)
                    .clipShape(Circle())
                    .overlay(alignment: .bottomTrailing) {
                        Image(systemName: "camera.fill")
                            .font(.caption)
                            .foregroundStyle(.white)
                            .padding(6)
                            .background(palette.primary)
                            .clipShape(Circle())
                            .offset(x: 4, y: 4)
                    }
                }
                Spacer()
            }
            .listRowBackground(Color.clear)

            if photoData != nil {
                Button("Remove Photo", role: .destructive) {
                    photoData = nil
                    photoItem = nil
                }
            }
        } header: {
            Text("Client Photo")
        } footer: {
            Text("Choose a photo from your library.")
        }
    }

    private var photoInitials: String {
        let parts = [firstName, surname].filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        if parts.isEmpty { return "?" }
        return parts.prefix(2).compactMap { $0.first }.map { String($0).uppercased() }.joined()
    }

    private func loadFields() {
        guard case .edit(let client) = mode else { return }
        firstName = client.firstName
        surname = client.surname ?? ""
        chineseName = client.chineseName ?? ""
        email = client.email ?? ""
        mobile = client.mobile ?? ""
        homePhone = client.homePhone ?? ""
        workPhone = client.workPhone ?? ""
        homeAddress = PostalAddress.home(from: client)
        preferredSameAsHome = client.preferredLocationSameAsHome
        preferredAddress = preferredSameAsHome ? homeAddress : PostalAddress.preferred(from: client)
        emergencyFirstName = client.emergencyFirstName ?? ""
        emergencySurname = client.emergencySurname ?? ""
        emergencyChineseName = client.emergencyChineseName ?? ""
        emergencyPhone = client.emergencyPhone ?? ""
        hourlyRate = client.hourlyRate.map { String($0) } ?? ""
        preferredPayment = client.preferredPaymentMethod ?? ""
        notes = client.notes ?? ""
        photoData = client.photoData
    }

    private func trimmed(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func optionalString(_ value: String) -> String? {
        PostalAddress.trimmedOptional(value)
    }

    private func applyFields(to client: Client) {
        client.firstName = trimmed(firstName)
        client.surname = optionalString(surname)
        client.chineseName = optionalString(chineseName)
        client.email = optionalString(email)
        client.mobile = optionalString(mobile)
        client.homePhone = optionalString(homePhone)
        client.workPhone = optionalString(workPhone)
        client.photoData = photoData
        client.notes = optionalString(notes)
        client.preferredPaymentMethod = preferredPayment.isEmpty ? nil : preferredPayment
        client.hourlyRate = Double(hourlyRate.trimmingCharacters(in: .whitespaces))

        homeAddress.applying(to: client, prefix: .home)
        client.preferredLocationSameAsHome = preferredSameAsHome
        if preferredSameAsHome {
            homeAddress.applying(to: client, prefix: .preferred)
        } else {
            preferredAddress.applying(to: client, prefix: .preferred)
        }

        client.emergencyFirstName = optionalString(emergencyFirstName)
        client.emergencySurname = optionalString(emergencySurname)
        client.emergencyChineseName = optionalString(emergencyChineseName)
        client.emergencyPhone = optionalString(emergencyPhone)
    }

    private func save() {
        switch mode {
        case .add:
            let client = Client(firstName: trimmed(firstName))
            applyFields(to: client)
            modelContext.insert(client)
        case .edit(let client):
            applyFields(to: client)
        }

        try? modelContext.save()
        dismiss()
    }

    private func deleteClient() {
        guard case .edit(let client) = mode else { return }
        modelContext.delete(client)
        try? modelContext.save()
        dismiss()
        onDeleted?()
    }
}
