//
//  SampleCurriculum.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//

import Foundation

enum Curriculum {
    static let units: [Unit] = [
        Unit(
            number: 1,
            title: "Atpažink ir patikrink",
            subtitle: "Pastebėk skubinimą ir tikrink informaciją",
            lessons: [
                Lesson(
                    id: 1,
                    title: "Sustok prieš reaguodamas",
                    symbol: "hand.raised.fill",
                    kind: .lesson,
                    progress: 0,
                    isLocked: false,
                    horizontalOffset: -45
                ),
                Lesson(
                    id: 2,
                    title: "Siuntos pristatymas",
                    symbol: "shippingbox.fill",
                    kind: .story,
                    progress: 0,
                    isLocked: false,
                    horizontalOffset: 30
                ),
                Lesson(
                    id: 3,
                    title: "Patikrink pranešimą",
                    symbol: "envelope.fill",
                    kind: .lesson,
                    progress: 0,
                    isLocked: false,
                    horizontalOffset: 55
                ),
                Lesson(
                    id: 4,
                    title: "Banko įspėjimas",
                    symbol: "creditcard.fill",
                    kind: .story,
                    progress: 0,
                    isLocked: false,
                    horizontalOffset: -20
                )
            ]
        ),
        Unit(
            number: 2,
            title: "Saugiai veik ir reaguok",
            subtitle: "Apsaugok mokėjimus ir žinok, kur kreiptis",
            lessons: [
                Lesson(
                    id: 5,
                    title: "Saugus atsiskaitymas",
                    symbol: "checkmark.shield.fill",
                    kind: .lesson,
                    progress: 0,
                    isLocked: false,
                    horizontalOffset: -50
                ),
                Lesson(
                    id: 6,
                    title: "Sandoris skelbimų portale",
                    symbol: "bag.fill",
                    kind: .story,
                    progress: 0,
                    isLocked: false,
                    horizontalOffset: 35
                ),
                Lesson(
                    id: 7,
                    title: "Jei jau sureagavai",
                    symbol: "lifepreserver.fill",
                    kind: .lesson,
                    progress: 0,
                    isLocked: false,
                    horizontalOffset: 50
                )
            ]
        )
    ]

    static var stories: [Lesson] {
        units.flatMap(\.lessons).filter {
            $0.kind == .story
        }
    }
}
