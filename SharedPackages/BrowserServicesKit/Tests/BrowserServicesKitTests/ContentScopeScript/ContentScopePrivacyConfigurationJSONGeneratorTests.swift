//
//  ContentScopePrivacyConfigurationJSONGeneratorTests.swift
//
//  Copyright © 2025 DuckDuckGo. All rights reserved.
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

import XCTest
@testable import BrowserServicesKit
import PrivacyConfig
import PrivacyConfigTestsUtils

final class ContentScopePrivacyConfigurationJSONGeneratorTests: XCTestCase {

    private func makeManager(features: [String: Any] = [:]) -> MockPrivacyConfigurationManager {
        var baseConfig: [String: Any] = [
            "version": 1,
            "features": features,
            "unprotectedTemporary": []
        ]

        let manager = MockPrivacyConfigurationManager(privacyConfig: MockPrivacyConfiguration())
        manager.currentConfigString = jsonString(from: baseConfig)
        return manager
    }

    private func cookieFeature(
        state: String = PrivacyConfigurationData.State.enabled,
        minSupportedVersion: String? = "0.0.0"
    ) -> [String: Any] {
        var feature: [String: Any] = [
            "state": state,
            "exceptions": []
        ]
        if let minSupportedVersion {
            feature["minSupportedVersion"] = minSupportedVersion
        }
        return feature
    }

    private func generatedJSON(from manager: MockPrivacyConfigurationManager) -> [String: Any]? {
        let generator = ContentScopePrivacyConfigurationJSONGenerator(featureFlagger: MockFeatureFlagger(), privacyConfigurationManager: manager)
        guard let data = generator.privacyConfiguration,
              let fragment = String(data: data, encoding: .utf8),
              let wrappedData = "{\(fragment)}".data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: wrappedData) as? [String: Any] else {
            return nil
        }
        return json
    }

    private func generatedFeatures(from manager: MockPrivacyConfigurationManager) -> [String: Any]? {
        guard let cookieConfig = generatedJSON(from: manager)?["cookie"] as? [String: Any] else {
            return nil
        }
        return cookieConfig["features"] as? [String: Any]
    }

    private func jsonString(from dict: [String: Any]) -> String {
        guard let data = try? JSONSerialization.data(withJSONObject: dict),
              let str = String(data: data, encoding: .utf8) else { return "{}" }
        return str
    }

    // MARK: - Autoconsent exclusion

    func testWhenAutoconsentPresentThenItIsExcludedFromOutput() {
        let features: [String: Any] = [
            "cookie": cookieFeature(),
            "autoconsent": ["state": "enabled", "exceptions": []],
            "contentBlocking": ["state": "enabled", "exceptions": []]
        ]
        let manager = makeManager(features: features)

        guard let outputFeatures = generatedFeatures(from: manager) else {
            XCTFail("Could not generate config")
            return
        }

        XCTAssertNil(outputFeatures["autoconsent"], "autoconsent must be excluded from C-S-S config")
        XCTAssertNotNil(outputFeatures["cookie"], "cookie feature must still be present")
        XCTAssertNotNil(outputFeatures["contentBlocking"], "other features must still be present")
    }

    // MARK: - trackerAllowlist excluded

    func testWhenTrackerAllowlistPresentThenItIsExcluded() {
        let features: [String: Any] = [
            "cookie": cookieFeature(),
            "contentBlocking": ["state": "enabled", "exceptions": []]
        ]
        let manager = makeManager(features: features)

        guard let outputFeatures = generatedFeatures(from: manager) else {
            XCTFail("Could not generate config")
            return
        }

        XCTAssertNil(outputFeatures["trackerAllowlist"], "trackerAllowlist must be excluded (not needed by isolated script)")
        XCTAssertNil(outputFeatures["autoconsent"])
    }

    // MARK: - Cookies KMP gating

    func testWhenCookieFeatureDisabledThenReturnsNil() {
        let manager = makeManager(features: [
            "cookie": cookieFeature(state: PrivacyConfigurationData.State.disabled, minSupportedVersion: nil)
        ])

        let generator = ContentScopePrivacyConfigurationJSONGenerator(featureFlagger: MockFeatureFlagger(), privacyConfigurationManager: manager)

        XCTAssertNil(generator.privacyConfiguration)
    }

    func testWhenCookieFeatureRequiresHigherVersionThenReturnsNil() {
        let manager = makeManager(features: [
            "cookie": cookieFeature(state: PrivacyConfigurationData.State.enabled, minSupportedVersion: "999.0.0")
        ])

        let generator = ContentScopePrivacyConfigurationJSONGenerator(featureFlagger: MockFeatureFlagger(), privacyConfigurationManager: manager)

        XCTAssertNil(generator.privacyConfiguration)
    }

    // MARK: - Nil on bad input

    func testWhenConfigIsInvalidThenReturnsNil() {
        let manager = MockPrivacyConfigurationManager(privacyConfig: MockPrivacyConfiguration())
        manager.currentConfigString = "not valid json"

        let generator = ContentScopePrivacyConfigurationJSONGenerator(featureFlagger: MockFeatureFlagger(), privacyConfigurationManager: manager)
        XCTAssertNil(generator.privacyConfiguration)
    }
}
