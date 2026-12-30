//
//  Release11Tests.swift
//  Archie
//
//  Version 1.1: pet safety on by default, home tiles that match the website, History scores on one scale.
//

import XCTest
import SwiftUI
import UIKit
@testable import Archie

final class Release11Tests: XCTestCase {

    // MARK: - Pet safety

    func test_petSafety_isOnByDefault_andASavedChoiceIsKept() {
        let keys = ["includeDogSafety", "includeCatSafety"]
        let saved = keys.map { UserDefaults.standard.object(forKey: $0) }
        defer { zip(keys, saved).forEach { UserDefaults.standard.set($1, forKey: $0) } }

        keys.forEach { UserDefaults.standard.removeObject(forKey: $0) }
        XCTAssertEqual(petToggles(), [true, true])

        UserDefaults.standard.set(false, forKey: "includeCatSafety")
        XCTAssertEqual(petToggles(), [true, false])
    }

    /// The two switches of a freshly made panel, dogs then cats.
    private func petToggles() -> [Bool] {
        Mirror(reflecting: PetSafetyPanel()).children.compactMap { ($0.value as? AppStorage<Bool>)?.wrappedValue }
    }

    // MARK: - Home tiles

    func test_homeTiles_matchTheWebsite_andEveryIconExists() {
        XCTAssertEqual(
            ScanCategory.homeDefaults.map(\.title),
            ["Toxicity", "Hazards", "Fire", "Choking", "Pets", "Kids", "Allergens", "Electrical"]
        )
        for category in ScanCategory.homeDefaults {
            XCTAssertNotNil(UIImage(named: category.iconName), "missing icon \(category.iconName)")
        }
    }

    func test_homeTiles_fitOnOneLineOnTheSmallestIPhone() {
        // iPhone SE: 375 pt wide, 24 pt margins, four tiles with 12 pt between them.
        let tile = (375.0 - 48.0 - 36.0) / 4.0
        let font = UIFont.preferredFont(
            forTextStyle: .caption1,
            compatibleWith: UITraitCollection(preferredContentSizeCategory: .large)
        )
        for category in ScanCategory.homeDefaults {
            let width = (category.title as NSString).size(withAttributes: [.font: font]).width
            XCTAssertLessThanOrEqual(width, tile, category.title)
        }
    }

    // MARK: - History score

    func test_historyScore_serverCardsAreAlreadyOutOfTen() {
        XCTAssertEqual(makeItem(child: 9, dog: 8, cat: 9, overall: 80, maxScore: 100, kidScore: 9).lowestScore10, 8)
        XCTAssertEqual(makeItem(child: 10, overall: 100, maxScore: 100, kidScore: 10).lowestScore10, 10)
    }

    func test_historyScore_showsTheLowest_soDangerForACatIsNeverGreen() {
        XCTAssertEqual(makeItem(child: 8, dog: 7, cat: 0, overall: 0, maxScore: 100, kidScore: 8).lowestScore10, 0)
    }

    func test_historyScore_overallStandingInForTheChild_isConvertedOnce() {
        XCTAssertEqual(makeItem(child: 80, overall: 80, maxScore: 100, kidScore: nil).lowestScore10, 8)
        XCTAssertEqual(makeItem(child: 10, overall: 10, maxScore: 100, kidScore: nil).lowestScore10, 1) // 10 of 100, not 10 of 10
        XCTAssertEqual(makeItem(child: 8, overall: 8, maxScore: 10, kidScore: nil).lowestScore10, 8) // saved before the server's change
    }

    func test_historyScore_olderScansWithoutAServerResult() {
        XCTAssertEqual(makeItem(child: 65, dog: 50, cat: 40).lowestScore10, 4)
        XCTAssertEqual(makeItem(child: 90, dog: 5).lowestScore10, 1) // one 0-100 score means they all are
        XCTAssertEqual(makeItem(child: 6, dog: 3).lowestScore10, 3)
    }

    // MARK: - Helpers

    private func makeItem(
        child: Int, dog: Int? = nil, cat: Int? = nil, overall: Int? = nil, maxScore: Int = 100, kidScore: Int? = nil
    ) -> ScanHistoryItem {
        let server = overall.map {
            ProductAnalysis(
                id: "test",
                name: "Item",
                safetyScore: SafetyScore(overall: $0, maxScore: maxScore),
                category: "Other",
                analysis: SafetyAnalysis(
                    kidSafety: KidSafety(status: .safe, score: kidScore),
                    petSafety: PetSafetyAnalysis(),
                    hygiene: HygieneAnalysis()
                )
            )
        }
        return ScanHistoryItem(
            imageFilename: nil,
            imageHash: "hash",
            userToggles: .init(includeDogs: dog != nil, includeCats: cat != nil, includeChildren: true),
            productName: "Item",
            productType: "Other",
            categoryName: "Other",
            brand: nil,
            confidence: 1,
            visionContextRef: nil,
            visionBestGuess: nil,
            visionWebEntities: [],
            analysis: SafetyAnalysisResponse(
                productName: "Item",
                productType: "Other",
                overallSafetyScore: overall ?? child,
                childSafetyScore: child,
                dogSafetyScore: dog,
                catSafetyScore: cat,
                modelConfidence: 1,
                recognitionConfidence: 1,
                generalSafety: .init(pros: [], cons: []),
                petSafety: .init(dogs: [], cats: []),
                hygieneWarnings: [],
                recalls: [],
                kidPros: [],
                kidCons: [],
                kidNarrative: ""
            ),
            model: "test",
            promptVersion: "test",
            productAnalysis: server,
            appVersion: "1.1"
        )
    }
}
