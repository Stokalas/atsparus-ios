//
//  Unit.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//

import Foundation

struct Unit: Identifiable {
    let number: Int
    let title: String
    let subtitle: String
    let lessons: [Lesson]

    var id: Int { number }
}
