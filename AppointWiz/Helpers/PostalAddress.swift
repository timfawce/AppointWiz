//
//  PostalAddress.swift
//  AppointWiz
//

import Foundation

/// Credit-card-style postal address (line 1, line 2, city, region, postal code, country).
struct PostalAddress: Equatable {
    var line1: String = ""
    var line2: String = ""
    var city: String = ""
    var state: String = ""
    var postalCode: String = ""
    var countryCode: String = CountryOptions.defaultCode

    var isEmpty: Bool {
        !hasStreetOrCityContent
    }

    /// True when at least one street, city, region, or postal field is filled (country alone does not count).
    var hasStreetOrCityContent: Bool {
        [line1, line2, city, state, postalCode].contains {
            !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    /// Lines to show in the UI; omits country-only placeholders.
    func displayLines(includeCountry: Bool = true) -> [String] {
        guard hasStreetOrCityContent else { return [] }
        return formattedLines(includeCountry: includeCountry)
    }

    func formattedLines(includeCountry: Bool = true) -> [String] {
        var lines: [String] = []
        let l1 = line1.trimmingCharacters(in: .whitespacesAndNewlines)
        let l2 = line2.trimmingCharacters(in: .whitespacesAndNewlines)
        let c = city.trimmingCharacters(in: .whitespacesAndNewlines)
        let s = state.trimmingCharacters(in: .whitespacesAndNewlines)
        let z = postalCode.trimmingCharacters(in: .whitespacesAndNewlines)

        if !l1.isEmpty { lines.append(l1) }
        if !l2.isEmpty { lines.append(l2) }

        var cityLine = ""
        if !c.isEmpty { cityLine = c }
        if !s.isEmpty { cityLine = cityLine.isEmpty ? s : "\(cityLine), \(s)" }
        if !z.isEmpty { cityLine = cityLine.isEmpty ? z : "\(cityLine) \(z)" }
        if !cityLine.isEmpty { lines.append(cityLine) }

        if includeCountry, let country = CountryOptions.name(for: countryCode) {
            lines.append(country)
        }
        return lines
    }

    var formattedMultiline: String? {
        let lines = displayLines()
        return lines.isEmpty ? nil : lines.joined(separator: "\n")
    }

    static func trimmedOptional(_ value: String) -> String? {
        let t = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }

    func applying(to client: Client, prefix: AddressFieldPrefix) {
        switch prefix {
        case .home:
            client.addressLine1 = Self.trimmedOptional(line1)
            client.addressLine2 = Self.trimmedOptional(line2)
            client.addressCity = Self.trimmedOptional(city)
            client.addressState = Self.trimmedOptional(state)
            client.addressPostalCode = Self.trimmedOptional(postalCode)
            client.addressCountryCode = Self.trimmedOptional(countryCode) ?? CountryOptions.defaultCode
        case .preferred:
            client.preferredLine1 = Self.trimmedOptional(line1)
            client.preferredLine2 = Self.trimmedOptional(line2)
            client.preferredCity = Self.trimmedOptional(city)
            client.preferredState = Self.trimmedOptional(state)
            client.preferredPostalCode = Self.trimmedOptional(postalCode)
            client.preferredCountryCode = Self.trimmedOptional(countryCode) ?? CountryOptions.defaultCode
        }
    }

    static func home(from client: Client) -> PostalAddress {
        PostalAddress(
            line1: client.addressLine1 ?? "",
            line2: client.addressLine2 ?? "",
            city: client.addressCity ?? "",
            state: client.addressState ?? "",
            postalCode: client.addressPostalCode ?? "",
            countryCode: client.addressCountryCode ?? CountryOptions.defaultCode
        )
    }

    static func preferred(from client: Client) -> PostalAddress {
        PostalAddress(
            line1: client.preferredLine1 ?? "",
            line2: client.preferredLine2 ?? "",
            city: client.preferredCity ?? "",
            state: client.preferredState ?? "",
            postalCode: client.preferredPostalCode ?? "",
            countryCode: client.preferredCountryCode ?? CountryOptions.defaultCode
        )
    }
}

enum AddressFieldPrefix {
    case home
    case preferred
}
