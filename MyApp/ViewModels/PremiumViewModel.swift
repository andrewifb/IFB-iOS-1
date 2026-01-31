//
//  PremiumViewModel.swift
//  MyApp
//
//  Stripe checkout and billing portal; premium status.
//

import Foundation
import SwiftUI
import FirebaseAuth

/// Deep-link return URL for Stripe (success or cancel). Register myapp://premium in Info URL schemes.
private let premiumReturnScheme = "myapp"
private let premiumReturnHost = "premium"

@MainActor
final class PremiumViewModel: ObservableObject {
    @Published var isCheckingOut = false
    @Published var errorMessage: String?
    @Published var isOpeningPortal = false

    private let apiService = APIService.shared

    /// Start Stripe Checkout for Premium. Opens checkout URL in Safari; user returns via myapp://premium?session_id=... or ?cancel=1.
    func startCheckout(userId: String, idToken: String?) async {
        isCheckingOut = true
        errorMessage = nil
        let returnUrl = "\(premiumReturnScheme)://\(premiumReturnHost)?session_id={CHECKOUT_SESSION_ID}"
        do {
            let checkoutURL = try await apiService.createPremiumCheckoutSession(
                userId: userId,
                returnUrl: returnUrl,
                idToken: idToken
            )
            await MainActor.run {
                UIApplication.shared.open(checkoutURL)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isCheckingOut = false
    }

    /// Open Stripe Customer Billing Portal (manage subscription, payment method).
    func openBillingPortal(userId: String, idToken: String?) async {
        isOpeningPortal = true
        errorMessage = nil
        let returnUrl = "\(premiumReturnScheme)://\(premiumReturnHost)"
        do {
            let portalURL = try await apiService.getStripeBillingPortalUrl(
                userId: userId,
                returnUrl: returnUrl,
                idToken: idToken
            )
            await MainActor.run {
                UIApplication.shared.open(portalURL)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isOpeningPortal = false
    }

    func clearError() {
        errorMessage = nil
    }
}
