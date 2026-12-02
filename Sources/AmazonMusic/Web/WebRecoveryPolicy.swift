import Foundation

/// Pure decision for the idle reload that sheds the SPA's accumulated heap. Constants live here only.
enum IdleReloadPolicy {
    static let maxPageAge: TimeInterval = 12 * 3600
    static let minPausedFor: TimeInterval = 10 * 60
    static let checkInterval: TimeInterval = 5 * 60
    static let checkTolerance: TimeInterval = 60

    static func shouldReload(pageAge: TimeInterval, pausedFor: TimeInterval, isPlaying: Bool) -> Bool {
        !isPlaying && pageAge > maxPageAge && pausedFor >= minPausedFor
    }
}

/// Guards against reload loops when the WebContent process keeps dying: more than `maxTerminations`
/// within `window` seconds stops auto-reloading. Clock is injected via the `now` parameter.
struct TerminationLoopGuard {
    static let maxTerminations = 3
    static let window: TimeInterval = 60

    private(set) var times: [Date] = []

    /// Records a termination at `now`; returns true if the page should be reloaded automatically.
    mutating func recordTermination(at now: Date) -> Bool {
        times.removeAll { now.timeIntervalSince($0) > Self.window }
        times.append(now)
        return times.count <= Self.maxTerminations
    }
}
