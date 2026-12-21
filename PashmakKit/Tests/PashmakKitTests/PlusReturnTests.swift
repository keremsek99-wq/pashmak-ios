import XCTest
@testable import PashmakKit

final class PlusReturnTests: XCTestCase {
    func testUnlockResumesOriginalTargetOnceAfterDismissal() {
        var offer = PlusReturn<String>()
        offer.present("u3s0")
        offer.present("p01s4")
        XCTAssertTrue(offer.isPresented)
        offer.close(unlocked: true)
        XCTAssertFalse(offer.isPresented)
        offer.close(unlocked: false) // A subsequent system binding write.
        XCTAssertEqual(offer.take(hasPlus: true), "u3s0")
        XCTAssertNil(offer.take(hasPlus: true))
    }

    func testManualCloseWinsOverLateApprovalAndNextOfferCanOpen() {
        var offer = PlusReturn<String>()
        offer.present("u3s0")
        offer.close(unlocked: false)
        offer.close(unlocked: true)
        XCTAssertNil(offer.take(hasPlus: true))
        offer.present("p01s4")
        offer.close(unlocked: true)
        XCTAssertEqual(offer.take(hasPlus: true), "p01s4")
    }

    func testExpiredAccessDiscardsReturnEvenIfLaterRestored() {
        var offer = PlusReturn<String>()
        offer.present("p04s2")
        offer.close(unlocked: true)
        XCTAssertNil(offer.take(hasPlus: false))
        XCTAssertNil(offer.take(hasPlus: true))
    }

    func testAbsentOrInterruptedOfferDoesNotOpenAnItem() {
        var offer = PlusReturn<String>()
        offer.close(unlocked: true)
        XCTAssertNil(offer.take(hasPlus: true))
        offer.present("u3s0")
        XCTAssertNil(offer.take(hasPlus: true))
        XCTAssertFalse(offer.isPresented)
    }
}
