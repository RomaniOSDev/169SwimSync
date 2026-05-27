//
//  AppExternalLinks.swift
//  169SwimSync
//

import StoreKit
import UIKit

enum AppExternalLinks {
    case privacyPolicy
    case termsOfService

    var urlString: String {
        switch self {
        case .privacyPolicy:
            return "https://www.termsfeed.com/live/fda3abb6-a22b-4cd3-8f33-5dfe4392825c"
        case .termsOfService:
            return "https://www.termsfeed.com/live/82a0d975-06fc-41e4-8946-0faf5c53a0e3"
        }
    }

    var url: URL? {
        URL(string: urlString)
    }

    var title: String {
        switch self {
        case .privacyPolicy:
            return "Privacy Policy"
        case .termsOfService:
            return "Terms of Service"
        }
    }

    var icon: String {
        switch self {
        case .privacyPolicy:
            return "hand.raised.fill"
        case .termsOfService:
            return "doc.text.fill"
        }
    }

    static func open(_ link: AppExternalLinks) {
        guard let url = link.url else { return }
        UIApplication.shared.open(url)
    }

    static func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
