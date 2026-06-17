//
//  CookiesDomainMatcher.swift
//
//  Copyright © 2026 DuckDuckGo. All rights reserved.
//

import CookiesKMP

public enum CookiesDomainMatcher {

    public static func matches(cookieDomain: String, allowedDomains: [String]) -> Bool {
        let input = CookieMatchInput(
            cookieString: "",
            cookieDomain: cookieDomain,
            excludedCookieNames: [],
            allowedDomains: allowedDomains
        )

        return CookiesHostParityFacade.shared.evaluateCookie(input: input).matchesAllowedDomain
    }
}
