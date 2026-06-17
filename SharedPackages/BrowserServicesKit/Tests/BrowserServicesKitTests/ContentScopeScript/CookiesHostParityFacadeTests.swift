//
//  CookiesHostParityFacadeTests.swift
//
//  Copyright © 2026 DuckDuckGo. All rights reserved.
//

import XCTest
import CookiesKMP
@testable import BrowserServicesKit

final class CookiesHostParityFacadeTests: XCTestCase {

    func testConfigFormattingFixturesMatchExpectedOutputs() {
        let fixtures = CookiesHostParityFacade.shared.configFormattingFixtures()

        XCTAssertFalse(fixtures.isEmpty)

        fixtures.forEach { fixture in
            let actual = CookiesHostParityFacade.shared.formatConfig(input: fixture.input)
            XCTAssertEqual(actual, fixture.expectedOutput, fixture.name)
        }
    }

    func testToggleEvaluationFixturesMatchExpectedOutputs() {
        let fixtures = CookiesHostParityFacade.shared.toggleEvaluationFixtures()

        XCTAssertFalse(fixtures.isEmpty)

        fixtures.forEach { fixture in
            let actual = CookiesHostParityFacade.shared.evaluateToggle(input: fixture.input)
            XCTAssertEqual(actual.isEnabled, fixture.expectedOutput.isEnabled, fixture.name)
        }
    }

    func testCookieMatchFixturesMatchExpectedOutputs() {
        let fixtures = CookiesHostParityFacade.shared.cookieMatchFixtures()

        XCTAssertFalse(fixtures.isEmpty)

        fixtures.forEach { fixture in
            let actual = CookiesHostParityFacade.shared.evaluateCookie(input: fixture.input)
            XCTAssertEqual(actual.hasExcludedCookieName, fixture.expectedOutput.hasExcludedCookieName, fixture.name)
            XCTAssertEqual(actual.matchesAllowedDomain, fixture.expectedOutput.matchesAllowedDomain, fixture.name)
        }
    }
}
