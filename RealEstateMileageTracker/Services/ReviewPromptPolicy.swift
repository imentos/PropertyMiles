import Foundation

struct ReviewPromptPolicy {
    private static let milestone = 20
    private static let countKey = "tripsLoggedCount"
    private static let pendingKey = "pendingReviewPrompt"
    private static let milestoneRequestedKey = "hasRequestedTripMilestoneReview"

    var defaults: UserDefaults = .standard

    func initializeTripCount(existingTripCount: Int) {
        guard defaults.object(forKey: Self.countKey) == nil else { return }
        setTripCount(existingTripCount)
    }

    func recordSavedTrip() {
        setTripCount(defaults.integer(forKey: Self.countKey) + 1)
    }

    private func setTripCount(_ count: Int) {
        defaults.set(count, forKey: Self.countKey)
        if count >= Self.milestone && !defaults.bool(forKey: Self.milestoneRequestedKey) {
            defaults.set(true, forKey: Self.pendingKey)
        }
    }

    func consumePendingMilestone() -> Bool {
        guard defaults.bool(forKey: Self.pendingKey),
              !defaults.bool(forKey: Self.milestoneRequestedKey) else { return false }
        // StoreKit does not report whether the prompt was displayed.
        defaults.set(true, forKey: Self.milestoneRequestedKey)
        defaults.set(false, forKey: Self.pendingKey)
        return true
    }
}
