//
//  CookiesDomainMatcherTests.swift
//
//  Copyright © 2026 DuckDuckGo. All rights reserved.
//

import XCTest
@testable import BrowserServicesKit

final class CookiesDomainMatcherTests: XCTestCase {

    func testMatchesExactDomain() {
        XCTAssertTrue(CookiesDomainMatcher.matches(cookieDomain: "example.com", allowedDomains: ["example.com"]))
    }

    func testMatchesDotPrefixedDomain() {
        XCTAssertTrue(CookiesDomainMatcher.matches(cookieDomain: ".example.com", allowedDomains: ["example.com"]))
    }

    func testMatchesSubdomainWhenCookieDomainIsDotPrefixed() {
        XCTAssertTrue(CookiesDomainMatcher.matches(cookieDomain: ".example.com", allowedDomains: ["docs.example.com"]))
    }

    func testDoesNotMatchUnrelatedDomain() {
        XCTAssertFalse(CookiesDomainMatcher.matches(cookieDomain: "facebook.com", allowedDomains: ["example.com"]))
    }
}
