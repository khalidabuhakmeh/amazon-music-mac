import Foundation
import Testing
@testable import AmazonMusic

struct WebRecoveryPolicyTests {
    @Test func idleReloadRequiresAgePausedAndNotPlaying() {
        let old = IdleReloadPolicy.maxPageAge + 1
        let long = IdleReloadPolicy.minPausedFor
        #expect(IdleReloadPolicy.shouldReload(pageAge: old, pausedFor: long, isPlaying: false))
        #expect(!IdleReloadPolicy.shouldReload(pageAge: old, pausedFor: long, isPlaying: true))
        #expect(!IdleReloadPolicy.shouldReload(pageAge: IdleReloadPolicy.maxPageAge, pausedFor: long, isPlaying: false))
        #expect(!IdleReloadPolicy.shouldReload(pageAge: old, pausedFor: long - 1, isPlaying: false))
    }

    @Test func terminationGuardAllowsThreeThenStops() {
        var g = TerminationLoopGuard()
        let t0 = Date(timeIntervalSince1970: 1000)
        let r1 = g.recordTermination(at: t0)
        #expect(r1)
        let r2 = g.recordTermination(at: t0 + 10)
        #expect(r2)
        let r3 = g.recordTermination(at: t0 + 20)
        #expect(r3)
        let r4 = g.recordTermination(at: t0 + 30)
        #expect(!r4)
    }

    @Test func terminationGuardForgetsOldEvents() {
        var g = TerminationLoopGuard()
        let t0 = Date(timeIntervalSince1970: 1000)
        for i in 0..<4 { _ = g.recordTermination(at: t0 + Double(i)) }
        let r5 = g.recordTermination(at: t0 + 200)
        #expect(r5)
    }
}
