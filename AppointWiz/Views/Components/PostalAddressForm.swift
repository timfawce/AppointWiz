//
//  PostalAddressForm.swift
//  AppointWiz
//

import SwiftUI

struct PostalAddressForm: View {
    @Binding var address: PostalAddress
    var isEnabled: Bool = true

    var body: some View {
        Group {
            TextField("Address line 1", text: $address.line1)
                .textContentType(.streetAddressLine1)
            TextField("Address line 2 (optional)", text: $address.line2)
                .textContentType(.streetAddressLine2)
            TextField("City", text: $address.city)
                .textContentType(.addressCity)
            TextField("State / Province", text: $address.state)
                .textContentType(.addressState)
            TextField("Postal code", text: $address.postalCode)
                .textContentType(.postalCode)
            Picker("Country", selection: $address.countryCode) {
                ForEach(CountryOptions.all, id: \.code) { country in
                    Text(country.name).tag(country.code)
                }
            }
            #if os(iOS)
            .pickerStyle(.navigationLink)
            #endif
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.55)
    }
}
