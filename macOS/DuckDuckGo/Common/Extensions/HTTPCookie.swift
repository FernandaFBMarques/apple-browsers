//
//  HTTPCookie.swift
//
//  Copyright © 2023 DuckDuckGo. All rights reserved.
//
//  Licensed under the Apache License, Version 2.0 (the "License");
//  you may not use this file except in compliance with the License.
//  You may obtain a copy of the License at
//
//  http://www.apache.org/licenses/LICENSE-2.0
//
//  Unless required by applicable law or agreed to in writing, software
//  distributed under the License is distributed on an "AS IS" BASIS,
//  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
//  See the License for the specific language governing permissions and
//  limitations under the License.
//

import Foundation
import BrowserServicesKit

extension HTTPCookie {

    func belongsTo(_ eTLDPlus1Domain: String) -> Bool {
        let normalizedCookieDomain = domain.lowercased()
        let normalizedETLDPlus1Domain = eTLDPlus1Domain.lowercased()
        let cookieDomain = normalizedCookieDomain.hasSuffix(".\(normalizedETLDPlus1Domain)")
            ? ".\(normalizedETLDPlus1Domain)"
            : normalizedCookieDomain

        return CookiesDomainMatcher.matches(cookieDomain: cookieDomain, allowedDomains: [normalizedETLDPlus1Domain])
    }

}
