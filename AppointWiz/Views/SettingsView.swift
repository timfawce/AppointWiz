//
//  SettingsView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData
import PhotosUI

struct SettingsView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Environment(ThemeManager.self) private var themeManager
    @Query private var businesses: [BusinessProfile]

    @State private var firstName = ""
    @State private var lastName = ""
    @State private var businessName = ""
    @State private var businessDescription = ""
    @State private var phone = ""
    @State private var email = ""
    @State private var address = ""
    @State private var website = ""
    @State private var currency = "HKD"
    @State private var phoneCountry = "HK"
    @State private var paymePhone = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var photoData: Data?
    @State private var showSeedConfirm = false
    @State private var seedMessage: String?
    @Query private var clients: [Client]

    private static let currencies: [(code: String, label: String)] = [
        ("HKD", "HK$ — Hong Kong Dollar"),
        ("USD", "$ — US Dollar"),
        ("EUR", "€ — Euro"),
        ("GBP", "£ — British Pound"),
        ("SGD", "S$ — Singapore Dollar"),
        ("AUD", "A$ — Australian Dollar"),
        ("CNY", "¥ — Chinese Yuan"),
    ]

    private static let phoneCountries: [(code: String, label: String)] = [
        ("HK", "🇭🇰 Hong Kong (+852)"),
        ("US", "🇺🇸 United States (+1)"),
        ("GB", "🇬🇧 United Kingdom (+44)"),
        ("AU", "🇦🇺 Australia (+61)"),
        ("CN", "🇨🇳 China (+86)"),
        ("SG", "🇸🇬 Singapore (+65)"),
        ("JP", "🇯🇵 Japan (+81)"),
    ]

    private var business: BusinessProfile {
        AppDataService.ensureBusiness(in: modelContext)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    profileSection
                    businessSection
                    contactSection
                    regionSection
                    paymentSection
                    appearanceSection
                    demoDataSection
                    Button("Save Changes", action: save)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(palette.primary)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(20)
            }
            .background(palette.background)
            .navigationTitle("Settings")
            .onAppear(perform: loadFromBusiness)
            .onChange(of: photoItem) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self) {
                        photoData = data
                    }
                }
            }
        }
    }

    private var profileSection: some View {
        VStack(spacing: 12) {
            SectionHeader(title: "Your Profile")
            PhotosPicker(selection: $photoItem, matching: .images) {
                Group {
                    if photoData != nil {
                        StoredImageView(data: photoData)
                    } else {
                        Text(profileInitials)
                            .font(.title.bold())
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(palette.primary)
                    }
                }
                .frame(width: 88, height: 88)
                .clipShape(Circle())
            }
            HStack {
                TextField("First name", text: $firstName)
                TextField("Last name", text: $lastName)
            }
        }
    }

    private var businessSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Business Profile")
            TextField("Business name", text: $businessName)
                .appTextFieldStyle()
            TextField("Description", text: $businessDescription, axis: .vertical)
                .appTextFieldStyle()
        }
    }

    private var contactSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Contact")
            TextField("Phone", text: $phone)
                #if os(iOS)
                .keyboardType(.phonePad)
                #endif
                .appTextFieldStyle()
            TextField("Email", text: $email)
                #if os(iOS)
                .keyboardType(.emailAddress)
                .textInputAutocapitalization(.never)
                #endif
                .appTextFieldStyle()
            TextField("Address", text: $address)
                .appTextFieldStyle()
            TextField("Website", text: $website)
                #if os(iOS)
                .textInputAutocapitalization(.never)
                .keyboardType(.URL)
                #endif
                .appTextFieldStyle()
        }
    }

    private var regionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Region & Currency")
            Picker("Currency", selection: $currency) {
                ForEach(Self.currencies, id: \.code) { item in
                    Text(item.label).tag(item.code)
                }
            }
            Picker("Phone country", selection: $phoneCountry) {
                ForEach(Self.phoneCountries, id: \.code) { item in
                    Text(item.label).tag(item.code)
                }
            }
        }
    }

    private var paymentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Payment")
            TextField("PayMe phone", text: $paymePhone)
                #if os(iOS)
                .keyboardType(.phonePad)
                #endif
                .appTextFieldStyle()
            Text("Used for PayMe payment requests sent via WhatsApp.")
                .font(.caption)
                .foregroundStyle(palette.mutedForeground)
        }
    }

    private var demoDataSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Sample data")
            Text("Adds 10 HK demo clients with payment preferences, hourly rates, and 3 appointments each for next week.")
                .font(.caption)
                .foregroundStyle(palette.mutedForeground)
            Button {
                if clients.isEmpty {
                    loadDemoData()
                } else {
                    showSeedConfirm = true
                }
            } label: {
                Text("Load demo clients & appointments")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(palette.muted)
                    .foregroundStyle(palette.foreground)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)
        }
        .alert("Load demo data?", isPresented: $showSeedConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Add demo data") { loadDemoData() }
        } message: {
            Text("This will add 10 more clients and 30 appointments. Existing data is kept.")
        }
        .alert("Demo data loaded", isPresented: Binding(
            get: { seedMessage != nil },
            set: { if !$0 { seedMessage = nil } }
        )) {
            Button("OK", role: .cancel) { seedMessage = nil }
        } message: {
            Text(seedMessage ?? "")
        }
    }

    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Appearance")
            HStack(spacing: 10) {
                ForEach(ThemePreference.allCases, id: \.self) { pref in
                    let active = themeManager.preference == pref
                    Button {
                        themeManager.preference = pref
                    } label: {
                        Text(pref.rawValue.capitalized)
                            .font(.subheadline.weight(.medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(active ? palette.primary : palette.card)
                            .foregroundStyle(active ? .white : palette.mutedForeground)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(palette.border, lineWidth: active ? 0 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var profileInitials: String {
        let parts = [firstName, lastName].compactMap { $0.isEmpty ? nil : String($0.prefix(1)).uppercased() }
        if !parts.isEmpty { return parts.joined() }
        return String(businessName.prefix(1)).uppercased()
    }

    private func loadFromBusiness() {
        let biz = business
        firstName = biz.firstName ?? ""
        lastName = biz.lastName ?? ""
        businessName = biz.name
        businessDescription = biz.businessDescription ?? ""
        phone = biz.phone ?? ""
        email = biz.email ?? ""
        address = biz.address ?? ""
        website = biz.website ?? ""
        currency = biz.currency
        phoneCountry = biz.phoneCountry
        paymePhone = biz.paymePhone ?? ""
        photoData = biz.photoData
    }

    private func loadDemoData() {
        do {
            let result = try SeedDataService.seedDemoData(in: modelContext)
            let week = SeedDataService.startOfNextCalendarWeek()
            let weekLabel = week.formatted(.dateTime.month(.abbreviated).day().year())
            seedMessage = "Added \(result.clients) clients and \(result.appointments) appointments starting week of \(weekLabel)."
        } catch {
            seedMessage = "Could not load demo data: \(error.localizedDescription)"
        }
    }

    private func save() {
        let biz = business
        biz.firstName = firstName.isEmpty ? nil : firstName
        biz.lastName = lastName.isEmpty ? nil : lastName
        biz.name = businessName.isEmpty ? "My Business" : businessName
        biz.businessDescription = businessDescription.isEmpty ? nil : businessDescription
        biz.phone = phone.isEmpty ? nil : phone
        biz.email = email.isEmpty ? nil : email
        biz.address = address.isEmpty ? nil : address
        biz.website = website.isEmpty ? nil : website
        biz.currency = currency
        biz.phoneCountry = phoneCountry
        biz.paymePhone = paymePhone.isEmpty ? nil : paymePhone
        biz.photoData = photoData
        try? modelContext.save()
    }
}
