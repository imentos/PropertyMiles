import Foundation

@main
struct ReviewPromptChecks {
    static func main() {
        let suite = "LandMile.ReviewPromptChecks.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }
        let policy = ReviewPromptPolicy(defaults: defaults)

        policy.initializeTripCount(existingTripCount: 18)
        policy.recordSavedTrip()
        precondition(defaults.integer(forKey: "tripsLoggedCount") == 19)
        precondition(!policy.consumePendingMilestone())
        policy.recordSavedTrip()
        precondition(defaults.integer(forKey: "tripsLoggedCount") == 20)
        precondition(defaults.bool(forKey: "pendingReviewPrompt"))
        precondition(!defaults.bool(forKey: "hasRequestedTripMilestoneReview"))
        defaults.set(Date(), forKey: "lastReviewPromptDate") // An old cooldown must not block the milestone.

        let relaunched = ReviewPromptPolicy(defaults: UserDefaults(suiteName: suite)!)
        relaunched.initializeTripCount(existingTripCount: 5) // Deletions do not reset the lifetime count.
        precondition(defaults.integer(forKey: "tripsLoggedCount") == 20)
        precondition(relaunched.consumePendingMilestone())
        precondition(!defaults.bool(forKey: "pendingReviewPrompt"))
        precondition(defaults.bool(forKey: "hasRequestedTripMilestoneReview"))
        relaunched.recordSavedTrip()
        precondition(defaults.integer(forKey: "tripsLoggedCount") == 21)
        precondition(!relaunched.consumePendingMilestone())

        defaults.removePersistentDomain(forName: suite)
        policy.initializeTripCount(existingTripCount: 24)
        precondition(defaults.bool(forKey: "pendingReviewPrompt"))
        print("PASS: trip milestone, one-time persistence, existing history, and no custom cooldown")
    }
}
