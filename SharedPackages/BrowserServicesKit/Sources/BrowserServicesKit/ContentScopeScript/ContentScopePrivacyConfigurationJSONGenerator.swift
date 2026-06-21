//
//  ContentScopePrivacyConfigurationJSONGenerator.swift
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

import PrivacyConfig
import Foundation
import CookiesKMP
import Common

/// A protocol that defines an interface for generating a JSON representation of a the privacy configuration file.
/// It can be used to create customised configurations
public protocol CustomisedPrivacyConfigurationJSONGenerating {
    var privacyConfiguration: Data? { get }
}

/// A JSON generator for content scope privacy configuration.
public struct ContentScopePrivacyConfigurationJSONGenerator: CustomisedPrivacyConfigurationJSONGenerating {
    let featureFlagger: FeatureFlagger
    let privacyConfigurationManager: PrivacyConfigurationManaging
    let excludedFeatures: [String]

    public init(featureFlagger: FeatureFlagger,
                privacyConfigurationManager: PrivacyConfigurationManaging,
                excludedFeatures: [String] = [
                    PrivacyConfigurationData.CodingKeys.trackerAllowlist.rawValue,
                    PrivacyFeature.autoconsent.rawValue
                ]) {
        self.featureFlagger = featureFlagger
        self.privacyConfigurationManager = privacyConfigurationManager
        self.excludedFeatures = excludedFeatures
    }

    public var privacyConfiguration: Data? {
        guard let config = try? PrivacyConfigurationData(data: privacyConfigurationManager.currentConfig) else { return nil }
        guard shouldInjectCookiesConfig(from: config) else { return nil }

        let newConfig = PrivacyConfigurationData(features: config.features, unprotectedTemporary: config.unprotectedTemporary, trackerAllowlist: config.trackerAllowlist, version: config.version)
        guard let configData = try? newConfig.toJSONData(excludeFeatures: excludedFeatures),
              let configJson = String(data: configData, encoding: .utf8) else {
            return nil
        }

        let input = ConfigFormattingInput(featureName: .cookie, configJson: configJson)
        let formattedConfigJson = CookiesHostParityFacade.shared.formatConfig(input: input)
        return formattedConfigJson.data(using: .utf8)
    }

    private func shouldInjectCookiesConfig(from config: PrivacyConfigurationData) -> Bool {
        guard let input = toggleEvaluationInput(from: config) else { return false }
        return CookiesHostParityFacade.shared.evaluateToggle(input: input).isEnabled
    }

    private func toggleEvaluationInput(from config: PrivacyConfigurationData) -> ToggleEvaluationInput? {
        guard let cookieFeature = config.features["cookie"] else {
            return nil
        }

        let enabledInConfig: Bool
        switch cookieFeature.state {
        case PrivacyConfigurationData.State.enabled:
            enabledInConfig = true
        case PrivacyConfigurationData.State.internal:
            enabledInConfig = featureFlagger.internalUserDecider.isInternalUser
        default:
            enabledInConfig = false
        }

        return ToggleEvaluationInput(
            featureName: .cookie,
            defaultValue: false,
            appVersionCode: semanticVersionCode(AppVersion.shared.versionNumber),
            enabled: enabledInConfig,
            minSupportedVersion: semanticVersionCode(cookieFeature.minSupportedVersion)
        )
    }

    private func semanticVersionCode(_ version: String?) -> Int32 {
        let segments = (version ?? "")
            .split(separator: ".")
            .prefix(3)
            .map { Int($0) ?? 0 }

        let paddedSegments = segments + Array(repeating: 0, count: max(0, 3 - segments.count))
        return Int32((paddedSegments[0] * 1_000_000) + (paddedSegments[1] * 1_000) + paddedSegments[2])
    }

}
