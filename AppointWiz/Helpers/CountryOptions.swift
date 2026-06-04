//
//  CountryOptions.swift
//  AppointWiz
//

import Foundation

enum CountryOptions {
    static let all: [(code: String, name: String)] = {
        Locale.isoRegionCodes
            .compactMap { code -> (String, String)? in
                guard let name = Locale.current.localizedString(forRegionCode: code) else { return nil }
                return (code, name)
            }
            .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }()

    static func name(for code: String?) -> String? {
        guard let code, !code.isEmpty else { return nil }
        return all.first(where: { $0.code == code })?.name
            ?? Locale.current.localizedString(forRegionCode: code)
    }

    static let defaultCode = "HK"
}
