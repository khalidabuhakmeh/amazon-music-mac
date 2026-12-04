import Foundation

/// Pure decision for the idle reload that sheds the SPA's accumulated heap. Constants live here only.
/// The page grows during long listening sessions (790 MB after 23 h) until SPA navigations stall on GC,
/// so an old page reloads at the first real pause. Never while playing: a reload would cut the track.
/// `minPausedFor` skips brief pause/resume taps; a short `checkInterval` catches pauses between long sessions.
enum IdleReloadPolicy {
    static let maxPageAge: TimeInterval = 6 * 3600
    static let minPausedFor: TimeInterval = 2 * 60
    static let checkInterval: TimeInterval = 30
    static let checkTolerance: TimeInterval = 10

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
