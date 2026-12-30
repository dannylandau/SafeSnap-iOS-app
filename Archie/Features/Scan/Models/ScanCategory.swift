//
//  ScanCategory.swift
//  Archie
//
//  Created by Marcin Grześkowiak on 02/08/2025.
//

import SwiftUI

struct ScanCategory: Identifiable, Hashable {
    let id = UUID()
    let iconName: String
    let title: String
    let tint: Color

    /// What Archie checks for: the same eight names and icons as the website.
    static let homeDefaults: [ScanCategory] = [
        ScanCategory(iconName: "check_toxicity", title: "Toxicity", tint: Color(red: 0.54, green: 0.76, blue: 0.49)),
        ScanCategory(iconName: "check_hazards", title: "Hazards", tint: Color(red: 0.70, green: 0.55, blue: 0.84)),
        ScanCategory(iconName: "check_fire", title: "Fire", tint: Color(red: 0.89, green: 0.73, blue: 0.50)),
        ScanCategory(iconName: "check_choking", title: "Choking", tint: Color(red: 0.97, green: 0.62, blue: 0.69)),
        ScanCategory(iconName: "check_pets", title: "Pets", tint: Color(red: 0.42, green: 0.77, blue: 0.45)),
        ScanCategory(iconName: "check_kids", title: "Kids", tint: Color(red: 0.43, green: 0.69, blue: 0.89)),
        ScanCategory(iconName: "check_allergens", title: "Allergens", tint: Color(red: 0.61, green: 0.76, blue: 0.90)),
        ScanCategory(iconName: "check_electrical", title: "Electrical", tint: Color(red: 0.88, green: 0.66, blue: 0.76))
    ]
}
